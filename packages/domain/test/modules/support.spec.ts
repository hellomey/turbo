import { describe, expect, it } from "vitest";
import { createSupportModule, maskEmail, median, type MessageRow, type SupportStore, type TicketRow } from "../../src/modules/support/index.js";

const USER = "00000000-0000-7000-8000-000000000001";
const OTHER = "00000000-0000-7000-8000-000000000002";
const AGENT = { userId: "00000000-0000-7000-8000-000000000009", role: "SUPPORT_AGENT" };

function setup() {
  const tickets = new Map<string, TicketRow>();
  const messages = new Map<string, MessageRow[]>();
  const audit: string[] = [];
  let n = 0;
  let clock = new Date("2026-11-29T10:00:00Z");
  const store: SupportStore = {
    create: async (i, at) => {
      const id = `t${++n}`;
      const t: TicketRow = {
        id,
        number: 1400 + n,
        userId: i.userId,
        subject: i.subject,
        category: i.category,
        priority: i.priority,
        status: "waiting_on_us",
        assigneeId: null,
        firstReplyAt: null,
        solvedAt: null,
        createdAt: at,
        updatedAt: at,
      };
      tickets.set(id, t);
      messages.set(id, [{ id: `m${n}`, authorId: i.userId, kind: "user", body: i.body, createdAt: at }]);
      return t;
    },
    get: async (id) => tickets.get(id) ?? null,
    messages: async (id, notes) => (messages.get(id) ?? []).filter((m) => notes || m.kind !== "note"),
    addMessage: async (id, by, kind, body, at) => void messages.get(id)?.push({ id: `m${++n}`, authorId: by, kind, body, createdAt: at }),
    update: async (id, patch) => void tickets.set(id, { ...(tickets.get(id) as TicketRow), ...patch }),
    inbox: async () => ({ items: [...tickets.values()], total: tickets.size }),
    counts: async () => ({
      open: 1,
      waitingOnUs: 1,
      waitingOnUser: 0,
      solvedThisWeek: 0,
      mine: 0,
      unassigned: 1,
      byCategory: { billing: 1 },
      firstReplyMinutes: [10, 30, 20],
    }),
    mine: async (u) => [...tickets.values()].filter((t) => t.userId === u),
    replies: async () => [],
    saveReply: async (id, i) => ({ id: id ?? "r1", ...i, usageCount: 0, updatedAt: clock }),
    deleteReply: async (id) => id === "r1",
    useReply: async () => {},
  };
  const support = createSupportModule({
    store,
    audit: { record: async (e) => void audit.push(e.action), recordIn: async () => {} },
    people: { person: async () => ({ displayName: "Kumar", email: "kumar@example.com", joinedAt: clock }) },
    now: () => clock,
  });
  return { support, tickets, audit, tick: (m: number) => (clock = new Date(clock.getTime() + m * 60000)) };
}

describe("Support (BOLT-0128)", () => {
  it("billing tickets start high; others normal", async () => {
    const { support } = setup();
    expect((await support.open(USER, { subject: "Payment failed", category: "billing", body: "Charged twice" })).priority).toBe("high");
    expect((await support.open(USER, { subject: "Typo in Q5", category: "content_mistake", body: "Spelling" })).priority).toBe("normal");
  });

  it("a staff reply sets first reply, assigns, and waits on the user; a user reply reopens", async () => {
    const { support, tickets, tick } = setup();
    const t = await support.open(USER, { subject: "Locked out", category: "account", body: "Cannot sign in" });
    tick(18);
    await support.reply(AGENT, t.id, { body: "Try the email code again.", note: false, solve: true });
    expect(tickets.get(t.id)).toMatchObject({ status: "solved", assigneeId: AGENT.userId });
    expect(tickets.get(t.id)?.firstReplyAt?.toISOString()).toBe("2026-11-29T10:18:00.000Z");
    await support.userReply(USER, t.id, "Still locked");
    expect(tickets.get(t.id)).toMatchObject({ status: "waiting_on_us", solvedAt: null });
  });

  it("internal notes are hidden from the user", async () => {
    const { support } = setup();
    const t = await support.open(USER, { subject: "Coupon", category: "billing", body: "Did not apply" });
    await support.reply(AGENT, t.id, { body: "Check Razorpay test log", note: true, solve: false });
    expect((await support.myTicket(USER, t.id)).messages.map((m) => m.kind)).toEqual(["user"]);
    expect((await support.ticket(t.id)).messages.map((m) => m.kind)).toEqual(["user", "note"]);
  });

  it("users only see their own tickets", async () => {
    const { support } = setup();
    const t = await support.open(USER, { subject: "Mock result", category: "technical", body: "Blank" });
    await expect(support.myTicket(OTHER, t.id)).rejects.toMatchObject({ code: "TICKET_NOT_FOUND" });
  });

  it("emails are masked; revealing one is audited", async () => {
    const { support, audit } = setup();
    const t = await support.open(USER, { subject: "Refund", category: "billing", body: "Please refund" });
    expect((await support.ticket(t.id)).user.maskedEmail).toBe("k•••@example.com");
    expect(await support.revealEmail(AGENT, t.id)).toEqual({ email: "kumar@example.com" });
    expect(audit).toContain("support.reveal_email");
  });

  it("summary reports the median first reply", async () => {
    const { support } = setup();
    expect((await support.summary(AGENT.userId)).medianFirstReplyMinutes).toBe(20);
    expect(median([])).toBeNull();
    expect(maskEmail(null)).toBeNull();
  });
});
