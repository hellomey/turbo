// Kaaval sweep: Razorpay webhook replay protection and body size cap, at the controller and store layer.
import { PayloadTooLargeException } from "@nestjs/common";
import { describe, expect, it, vi } from "vitest";
import { DomainError } from "@heymey/domain/shared";
import { BillingController, WEBHOOK_MAX_BODY_BYTES } from "../src/http/billing/billing.controller.js";
import { PgWebhookEventStore, normaliseEventId } from "../src/platform/webhook-events.js";

function setup(opts: { verifyFails?: boolean } = {}) {
  const seen = new Set<string>();
  const events = {
    seen: vi.fn(async (source: string, id: string) => seen.has(`${source}:${id}`)),
    record: vi.fn(async (source: string, id: string) => {
      const k = `${source}:${id}`;
      if (seen.has(k)) return false;
      seen.add(k);
      return true;
    }),
  };
  const billing = {
    webhook: vi.fn(async () => {
      if (opts.verifyFails) throw new DomainError("WEBHOOK_UNAUTHORIZED");
      return { ok: true as const };
    }),
  };
  const controller = new BillingController(billing as never, {} as never, events as never);
  const req = (body: string) => ({ rawBody: Buffer.from(body) }) as never;
  return { controller, billing, events, req, seen };
}

describe("Razorpay webhook replay", () => {
  it("handles an event once and acknowledges a replay without handling it again", async () => {
    const s = setup();
    expect(await s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_1")).toEqual({ ok: true });
    expect(await s.controller.webhook(s.req('{"event":"payment.captured"}'), "sig", "evt_1")).toEqual({ ok: true });
    expect(s.billing.webhook).toHaveBeenCalledTimes(1);
    expect(s.events.record).toHaveBeenCalledWith("razorpay", "evt_1");
  });

  it("a forged delivery never records its event id, so it cannot block the real one", async () => {
    const forged = setup({ verifyFails: true });
    await expect(forged.controller.webhook(forged.req("{}"), "bad", "evt_2")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    expect(forged.events.record).not.toHaveBeenCalled();
    expect(forged.seen.size).toBe(0);
  });

  it("an event that failed to process is not recorded, so Razorpay's retry runs again", async () => {
    const s = setup();
    s.billing.webhook.mockRejectedValueOnce(new Error("database down"));
    await expect(s.controller.webhook(s.req("{}"), "sig", "evt_3")).rejects.toThrow("database down");
    expect(s.events.record).not.toHaveBeenCalled();
    await expect(s.controller.webhook(s.req("{}"), "sig", "evt_3")).resolves.toEqual({ ok: true });
    expect(s.billing.webhook).toHaveBeenCalledTimes(2);
  });

  it("without a usable event id the event is still handled (the handlers repeat safely), and nothing is stored", async () => {
    const s = setup();
    for (const id of [undefined, "", "has spaces", "x".repeat(65), "evt/../1"]) {
      await s.controller.webhook(s.req("{}"), "sig", id);
    }
    expect(s.billing.webhook).toHaveBeenCalledTimes(5);
    expect(s.events.seen).not.toHaveBeenCalled();
    expect(s.events.record).not.toHaveBeenCalled();
  });

  it("still refuses a missing signature or body", async () => {
    const s = setup();
    await expect(s.controller.webhook(s.req("{}"), undefined, "evt_4")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    await expect(s.controller.webhook({} as never, "sig", "evt_4")).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    expect(s.billing.webhook).not.toHaveBeenCalled();
  });
});

describe("Razorpay webhook body size cap", () => {
  it("refuses a body over the cap before any signature or database work", async () => {
    const s = setup();
    const big = "x".repeat(WEBHOOK_MAX_BODY_BYTES + 1);
    await expect(s.controller.webhook(s.req(big), "sig", "evt_5")).rejects.toBeInstanceOf(PayloadTooLargeException);
    expect(s.billing.webhook).not.toHaveBeenCalled();
    expect(s.events.seen).not.toHaveBeenCalled();
  });

  it("accepts a body exactly at the cap", async () => {
    const s = setup();
    await expect(s.controller.webhook(s.req("x".repeat(WEBHOOK_MAX_BODY_BYTES)), "sig", "evt_6")).resolves.toEqual({ ok: true });
  });

  it("the cap is well under the API-wide limit and far above a real Razorpay event", () => {
    expect(WEBHOOK_MAX_BODY_BYTES).toBeLessThan(256 * 1024);
    expect(WEBHOOK_MAX_BODY_BYTES).toBeGreaterThanOrEqual(32 * 1024);
  });
});

describe("normaliseEventId", () => {
  it("keeps a plain id and drops anything else", () => {
    expect(normaliseEventId("evt_abc-123_X")).toBe("evt_abc-123_X");
    expect(normaliseEventId(undefined)).toBeNull();
    expect(normaliseEventId("a b")).toBeNull();
    expect(normaliseEventId("x".repeat(65))).toBeNull();
    expect(normaliseEventId("")).toBeNull();
  });
});

describe("PgWebhookEventStore", () => {
  it("records an id once: the unique key makes the second insert a no-op", async () => {
    const rows = new Set<string>();
    const prisma = {
      $queryRaw: vi.fn(async (strings: TemplateStringsArray, ...values: unknown[]) => {
        const sql = strings.join("?");
        if (sql.includes("INSERT")) {
          const key = `${values[0]}:${values[1]}`;
          if (rows.has(key)) return [];
          rows.add(key);
          return [{ eventId: values[1] }];
        }
        return rows.has(`${values[0]}:${values[1]}`) ? [{ one: 1 }] : [];
      }),
    };
    const store = new PgWebhookEventStore(prisma as never);
    expect(await store.seen("razorpay", "evt_1")).toBe(false);
    expect(await store.record("razorpay", "evt_1")).toBe(true);
    expect(await store.record("razorpay", "evt_1")).toBe(false);
    expect(await store.seen("razorpay", "evt_1")).toBe(true);
    const sql = (prisma.$queryRaw.mock.calls[1]![0] as TemplateStringsArray).join("?");
    expect(sql).toContain('ON CONFLICT ("source", "eventId") DO NOTHING');
  });
});
