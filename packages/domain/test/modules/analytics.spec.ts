import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createAnalyticsModule, engagementCards, sanitizeEvent, type AnalyticsRepository, type DailyRow, type EventRow } from "../../src/modules/analytics/index.js";

const NOW = new Date("2026-12-01T06:30:00.000Z"); // 12:00 IST
const U = "0199f5a0-0000-7000-8000-000000000001";

describe("event sanitising (no personal data)", () => {
  it("keeps a known event with short code props", () => {
    expect(sanitizeEvent({ name: "lesson_complete", at: NOW.toISOString(), props: { topic_level: "core", minutes: 12, offline: false } }, NOW)).toEqual({
      name: "lesson_complete",
      at: NOW,
      props: { topic_level: "core", minutes: 12, offline: false },
    });
  });

  it("drops unknown event names", () => {
    expect(sanitizeEvent({ name: "keystroke", at: NOW.toISOString() }, NOW)).toBeNull();
  });

  it("strips keys and values that could carry personal data", () => {
    const e = sanitizeEvent({ name: "screen_view", at: NOW.toISOString(), props: { email: "a@b.in", screen: "today", note: "call 9876543210", q: "x@y.com", name: "Kavi" } }, NOW);
    expect(e?.props).toEqual({ screen: "today" });
  });

  it("clamps a phone clock in the future or far past to server time", () => {
    expect(sanitizeEvent({ name: "app_open", at: "2030-01-01T00:00:00Z" }, NOW)?.at).toEqual(NOW);
    expect(sanitizeEvent({ name: "app_open", at: "2020-01-01T00:00:00Z" }, NOW)).toBeNull();
  });

  it("keeps at most 8 props", () => {
    const props = Object.fromEntries(Array.from({ length: 12 }, (_, i) => [`k${i}`, i]));
    expect(Object.keys(sanitizeEvent({ name: "app_open", at: NOW.toISOString(), props }, NOW)?.props ?? {})).toHaveLength(8);
  });
});

function memRepo() {
  const events: EventRow[] = [];
  const repo: AnalyticsRepository = {
    insert: async (rows) => void events.push(...rows),
    rollup: async () => 0,
    daily: async () => [],
    purge: async () => ({ events: 0, activeDays: 0 }),
    forgetUser: async (u) => {
      const n = events.length;
      events.splice(0, n, ...events.filter((e) => e.userId !== u));
      return n - events.length;
    },
  };
  return { repo, events };
}

describe("ingest", () => {
  const body = { events: [{ name: "app_open", at: NOW.toISOString() }, { name: "nope", at: NOW.toISOString() }] };

  it("needs analytics consent and an adult account", async () => {
    const m = memRepo();
    const api = createAnalyticsModule({ repository: m.repo, clock: new FakeClock(NOW), consent: { analyticsGranted: async () => false } });
    expect(await api.ingest(U, { minor: false }, body)).toEqual({ accepted: 0, dropped: 2 });
    expect(await api.ingest(U, { minor: true }, body)).toEqual({ accepted: 0, dropped: 2 });
    expect(m.events).toEqual([]);
  });

  it("stores the known events with their IST day", async () => {
    const m = memRepo();
    const api = createAnalyticsModule({ repository: m.repo, clock: new FakeClock(NOW), consent: { analyticsGranted: async () => true } });
    expect(await api.ingest(U, { minor: false }, body)).toEqual({ accepted: 1, dropped: 1 });
    expect(m.events).toEqual([expect.objectContaining({ userId: U, name: "app_open", istDay: "2026-12-01" })]);
  });
});

describe("Desk engagement cards", () => {
  const rows: DailyRow[] = [
    { istDay: "2026-11-30", metric: "dau", key: "", value: 40 },
    { istDay: "2026-12-01", metric: "dau", key: "", value: 60 },
    { istDay: "2026-12-01", metric: "wau", key: "", value: 120 },
    { istDay: "2026-12-01", metric: "sessions", key: "", value: 150 },
    { istDay: "2026-12-01", metric: "cohort_size", key: "2026-11-30", value: 10 },
    { istDay: "2026-12-01", metric: "ret_d1", key: "2026-11-30", value: 4 },
    { istDay: "2026-12-01", metric: "users:onboarding_done", key: "", value: 6 },
    { istDay: "2026-12-01", metric: "users:onboarding_step", key: "", value: 10 },
    { istDay: "2026-12-01", metric: "funnel:onboarding", key: "exam", value: 10 },
    { istDay: "2026-12-01", metric: "funnel:onboarding", key: "goal", value: 7 },
    { istDay: "2026-12-01", metric: "users:lesson_complete", key: "", value: 30 },
    { istDay: "2026-12-01", metric: "feature:focus", key: "", value: 12 },
  ];
  const cards = engagementCards(rows, ["2026-11-30", "2026-12-01"], [{ templateKey: "nudge.recall_due", sent: 20, opened: 5 }]);
  const card = (k: string) => cards.find((c) => c.key === k)?.data as Record<string, unknown>;

  it("active learners per day and the latest WAU", () => {
    expect(card("engagement_active")).toMatchObject({ dau: [40, 60], wau: 120, sessionsPerActive: 2.5 });
  });

  it("retention as a rate per cohort, null when no cohort yet", () => {
    expect(card("engagement_retention")).toMatchObject({ d1: 0.4, d3: null, d7: null, d30: null });
  });

  it("onboarding completion, funnel and core actions", () => {
    expect(card("engagement_onboarding")).toMatchObject({ started: 10, completed: 6, rate: 0.6, steps: [{ step: "exam", users: 10 }, { step: "goal", users: 7 }] });
    expect(card("engagement_core_actions")).toMatchObject({ lesson_complete: 30, practice_done: 0 });
    expect(card("engagement_features")).toMatchObject({ focus: 12 });
  });

  it("open rate per template", () => {
    expect(card("engagement_notifications")).toEqual({ templates: [{ templateKey: "nudge.recall_due", sent: 20, opened: 5, openRate: 0.25 }] });
  });
});
