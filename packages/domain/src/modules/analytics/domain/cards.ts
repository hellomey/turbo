import { CORE_ACTIONS } from "./events.js";

export interface DailyRow {
  istDay: string;
  metric: string;
  key: string;
  value: number;
}

export interface EngagementCard {
  key: string;
  ok: boolean;
  reason: string | null;
  data: Record<string, unknown> | null;
}

const rate = (num: number, den: number) => (den > 0 ? Math.round((num / den) * 1000) / 1000 : null);

/**
 * Desk Growth engagement cards from the daily rollup (aggregates only). Every rate is null until it has a base.
 * `days` is the IST day list of the range, oldest first.
 */
export function engagementCards(rows: readonly DailyRow[], days: readonly string[], opens: readonly { templateKey: string; sent: number; opened: number }[]): EngagementCard[] {
  const inRange = new Set(days);
  const r = rows.filter((x) => inRange.has(x.istDay));
  const sum = (metric: string) => r.filter((x) => x.metric === metric).reduce((a, x) => a + x.value, 0);
  const on = (metric: string, day: string) => r.find((x) => x.metric === metric && x.istDay === day && x.key === "")?.value ?? 0;
  const last = days[days.length - 1] ?? "";

  const cohortSize = new Map(rows.filter((x) => x.metric === "cohort_size").map((x) => [x.key, x.value]));
  const retention = (n: number) => {
    const ret = r.filter((x) => x.metric === `ret_d${n}`);
    return rate(
      ret.reduce((a, x) => a + x.value, 0),
      ret.reduce((a, x) => a + (cohortSize.get(x.key) ?? 0), 0),
    );
  };

  const byKey = (metric: string) => {
    const m = new Map<string, number>();
    for (const x of r.filter((y) => y.metric === metric)) m.set(x.key, (m.get(x.key) ?? 0) + x.value);
    return [...m.entries()].sort((a, b) => b[1] - a[1]);
  };
  const features: Record<string, number> = {};
  for (const x of r.filter((y) => y.metric.startsWith("feature:"))) {
    const f = x.metric.slice("feature:".length);
    features[f] = (features[f] ?? 0) + x.value;
  }

  const started = sum("users:onboarding_step");
  const completed = sum("users:onboarding_done");
  const card = (key: string, data: Record<string, unknown>): EngagementCard => ({ key, ok: true, reason: null, data });
  return [
    card("engagement_active", { dau: days.map((d) => on("dau", d)), wau: on("wau", last), sessionsPerActive: rate(on("sessions", last), on("dau", last)) }),
    card("engagement_retention", { d1: retention(1), d3: retention(3), d7: retention(7), d30: retention(30) }),
    card("engagement_onboarding", { started, completed, rate: rate(completed, started), steps: byKey("funnel:onboarding").map(([step, users]) => ({ step, users })) }),
    card("engagement_core_actions", Object.fromEntries(CORE_ACTIONS.map((a) => [a, sum(`users:${a}`)]))),
    card("engagement_features", features),
    card("engagement_notifications", { templates: opens.map((o) => ({ ...o, openRate: rate(o.opened, o.sent) })) }),
  ];
}
