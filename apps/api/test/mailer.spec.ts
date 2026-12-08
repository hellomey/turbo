import { describe, expect, it, vi } from "vitest";
import { httpOtpMailer } from "../src/platform/mailer.js";

const base = {
  EMAIL_PROVIDER: "smtp" as const,
  EMAIL_FALLBACK_PROVIDER: "brevo" as const,
  SMTP_HOST: "smtp.gmail.com",
  SMTP_PORT: 465,
  SMTP_SECURE: true,
  EMAIL_FROM: "sender@example.com",
  EMAIL_FROM_NAME: "HeyMey",
};
const msg = { otpId: "o1", to: "user@example.com", code: "123456", purpose: "login" as const };

describe("httpOtpMailer", () => {
  it("falls back to Brevo when the SMTP primary cannot send", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    // No SMTP_USER/SMTP_PASS: the primary fails before any network call.
    await httpOtpMailer({ ...base, BREVO_API_KEY: "k" }, fetchImpl as unknown as typeof fetch).send(msg);
    expect(fetchImpl).toHaveBeenCalledTimes(1);
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(url).toBe("https://api.brevo.com/v3/smtp/email");
    const body = JSON.parse(init.body);
    expect(body.textContent).toContain("123456");
    expect(body.htmlContent).toContain(">123456<");
  });

  it("sends the HTML and plain-text parts through Resend too", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 200 }));
    await httpOtpMailer({ ...base, EMAIL_PROVIDER: "resend" as const, EMAIL_FALLBACK_PROVIDER: "none" as const, RESEND_API_KEY: "k" }, fetchImpl as unknown as typeof fetch).send(msg);
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(url).toBe("https://api.resend.com/emails");
    const body = JSON.parse(init.body);
    expect(body.text).toContain("123456");
    expect(body.html).toContain(">123456<");
  });

  it("fails visibly, without leaking the address, when every provider fails", async () => {
    const fetchImpl = vi.fn(async () => new Response("no", { status: 500 }));
    const err = await httpOtpMailer({ ...base, BREVO_API_KEY: "k" }, fetchImpl as unknown as typeof fetch)
      .send(msg)
      .catch((e: Error) => e);
    expect((err as Error).message).toContain("every provider failed");
    expect((err as Error).message).not.toContain("user@example.com");
  });

  it("does not fall back when the fallback is none", async () => {
    const fetchImpl = vi.fn();
    await expect(httpOtpMailer({ ...base, EMAIL_FALLBACK_PROVIDER: "none" }, fetchImpl as unknown as typeof fetch).send(msg)).rejects.toThrow();
    expect(fetchImpl).not.toHaveBeenCalled();
  });
});

describe("daily quota chain (r24: Brevo 300, then Gmail SMTP 500)", () => {
  const chain = { ...base, EMAIL_PROVIDER: "brevo" as const, EMAIL_FALLBACK_PROVIDER: "smtp" as const, BREVO_API_KEY: "k", BREVO_DAILY_LIMIT: 300, SMTP_DAILY_LIMIT: 500, RESEND_DAILY_LIMIT: 100 };
  /** In-memory stand-in for the Postgres counter: reserves one send if the provider is under its limit today. */
  const counter = (start: Record<string, number> = {}) => {
    const sent: Record<string, number> = { ...start };
    return { sent, reserve: vi.fn(async (p: string, limit: number) => ((sent[p] ?? 0) < limit ? ((sent[p] = (sent[p] ?? 0) + 1), true) : false)) };
  };

  it("counts each Brevo send against Brevo's daily limit", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    const q = counter();
    await httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, q).send(msg);
    expect(q.reserve).toHaveBeenCalledWith("brevo", 300);
    expect(q.sent).toEqual({ brevo: 1 });
  });

  it("skips Brevo without calling it once its 300 are used, and moves to SMTP", async () => {
    const fetchImpl = vi.fn();
    const q = counter({ brevo: 300 });
    // SMTP has no credentials here, so it fails after its reservation; the point is that Brevo was never called.
    await expect(httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, q).send(msg)).rejects.toThrow(/every provider failed/);
    expect(fetchImpl).not.toHaveBeenCalled();
    expect(q.reserve).toHaveBeenCalledWith("smtp", 500);
  });

  it("answers EMAIL_QUOTA_EXHAUSTED with the other sign-in options when every provider is at its limit", async () => {
    const fetchImpl = vi.fn();
    const err = await httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, counter({ brevo: 300, smtp: 500 }))
      .send(msg)
      .catch((e: unknown) => e);
    expect(err).toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED", details: { alternatives: ["google", "passkey"] } });
    expect(fetchImpl).not.toHaveBeenCalled();
  });
});

describe("failed sends do not use up the daily quota", () => {
  it("gives the slot back when the provider answers with an error, and names the provider's error code", async () => {
    const used: string[] = [];
    const released: string[] = [];
    const quota = {
      reserve: async (p: string) => (used.push(p), true),
      release: async (p: string) => void released.push(p),
    };
    const fetchImpl = vi.fn(async () => new Response(JSON.stringify({ code: "unauthorized", message: "Key not found for user@example.com" }), { status: 401 }));
    const logs: string[] = [];
    const { httpPlainMailer } = await import("../src/platform/mailer.js");
    const mailer = httpPlainMailer(
      { ...base, EMAIL_PROVIDER: "brevo" as const, EMAIL_FALLBACK_PROVIDER: "none" as const, BREVO_API_KEY: "bad" },
      fetchImpl as unknown as typeof fetch,
      quota as never,
      (l) => logs.push(l),
    );
    await expect(mailer.send({ to: "user@example.com", subject: "s", text: "t" })).rejects.toThrow(/brevo responded 401 \(unauthorized\)/);
    expect(used).toEqual(["brevo"]);
    expect(released).toEqual(["brevo"]);
    expect(logs.join(" ")).toContain("401");
    expect(logs.join(" ")).not.toContain("user@example.com");
  });
});
