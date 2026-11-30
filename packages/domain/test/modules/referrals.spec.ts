import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createReferralsModule, type ReferralRow, type ReferralStore } from "../../src/modules/referrals/index.js";

class FakeStore implements ReferralStore {
  codes = new Map<string, string>();
  rows: ReferralRow[] = [];
  async codeOf(userId: string) {
    return this.codes.get(userId) ?? null;
  }
  async saveCode(userId: string, code: string) {
    if ([...this.codes.values()].includes(code)) return false;
    if (!this.codes.has(userId)) this.codes.set(userId, code);
    return true;
  }
  async ownerOf(code: string) {
    return [...this.codes.entries()].find(([, c]) => c === code)?.[0] ?? null;
  }
  async create(r: { referrerId: string; inviteeId: string; code: string; claimedAt: Date }) {
    if (this.rows.some((x) => x.inviteeId === r.inviteeId)) return null;
    const row: ReferralRow = { id: `r${this.rows.length + 1}`, ...r, qualifiedAt: null, inviteeRewardedAt: null, referrerRewardedAt: null, referrerRewardMonth: null };
    this.rows.push(row);
    return row;
  }
  async byInvitee(id: string) {
    return this.rows.find((r) => r.inviteeId === id) ?? null;
  }
  async byReferrer(id: string) {
    return this.rows.filter((r) => r.referrerId === id);
  }
  async referrerRewardsIn(id: string, month: string) {
    return this.rows.filter((r) => r.referrerId === id && r.referrerRewardMonth === month && r.referrerRewardedAt).length;
  }
  async update(id: string, patch: Partial<ReferralRow>) {
    Object.assign(this.rows.find((r) => r.id === id)!, patch);
  }
}

const A = "0199f5a0-0000-7000-8000-00000000000a";
const B = "0199f5a0-0000-7000-8000-00000000000b";

function setup(opts: { days?: Record<string, number>; guests?: string[]; createdAt?: Date } = {}) {
  const store = new FakeStore();
  const days = { ...(opts.days ?? {}) };
  const points: { userId: string; referralId: string; amount: number }[] = [];
  const trophies: string[] = [];
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  let seq = 0;
  const api = createReferralsModule({
    store,
    clock,
    randomCode: () => `CODE${String(++seq).padStart(3, "2")}`,
    people: {
      account: async (id) => ({ isGuest: (opts.guests ?? []).includes(id), createdAt: opts.createdAt ?? new Date("2026-11-29T00:00:00Z") }),
    },
    activity: { studyDays: async (id) => days[id] ?? 0 },
    rewards: {
      awardPoints: async (a) => {
        if (points.some((p) => p.userId === a.userId && p.referralId === a.referralId)) return false;
        points.push(a);
        return true;
      },
      awardTrophy: async (u) => void trophies.push(u),
    },
  });
  return { api, store, days, points, trophies, clock };
}

describe("referrals", () => {
  it("gives each learner one stable invite code and link", async () => {
    const { api } = setup();
    const first = await api.mine(A);
    expect(first.code).toBe("CODE221");
    expect(first.link).toBe("https://heymey.app/try?ref=CODE221");
    expect((await api.mine(A)).code).toBe("CODE221");
    expect(first).toMatchObject({ joined: 0, qualified: 0, pointsEarned: 0, invitedBy: null, rewardPoints: 100, daysToQualify: 3 });
  });

  it("generated codes use no look-alike characters", async () => {
    const { generateInviteCode } = await import("../../src/modules/referrals/index.js");
    for (let i = 0; i < 200; i++) expect(generateInviteCode()).toMatch(/^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{7}$/);
  });

  it("claim: case-insensitive, once, not own code, not for guests, only in the first 14 days", async () => {
    const { api } = setup({ guests: [B] });
    const { code } = await api.mine(A);
    await expect(api.claim(A, code)).rejects.toMatchObject({ code: "REFERRAL_OWN_CODE" });
    await expect(api.claim(B, code)).rejects.toMatchObject({ code: "GUEST_NOT_ALLOWED" });
    await expect(api.claim("0199f5a0-0000-7000-8000-00000000000c", "NOPE234")).rejects.toMatchObject({ code: "REFERRAL_CODE_NOT_FOUND" });

    const s = setup();
    const c = (await s.api.mine(A)).code;
    expect(await s.api.claim(B, ` ${c.toLowerCase()} `)).toEqual({ claimed: true, status: "joined" });
    await expect(s.api.claim(B, c)).rejects.toMatchObject({ code: "REFERRAL_ALREADY_CLAIMED" });

    const old = setup({ createdAt: new Date("2026-11-01T00:00:00Z") });
    const oc = (await old.api.mine(A)).code;
    await expect(old.api.claim(B, oc)).rejects.toMatchObject({ code: "REFERRAL_CLAIM_CLOSED" });
  });

  it("two people cannot invite each other (no double reward for one friendship)", async () => {
    const s = setup();
    const a = (await s.api.mine(A)).code;
    const b = (await s.api.mine(B)).code;
    await s.api.claim(B, a);
    await expect(s.api.claim(A, b)).rejects.toMatchObject({ code: "REFERRAL_MUTUAL" });
  });

  it("pays 100 Points to both sides once the friend has studied on 3 days, once, plus the first_referral trophy", async () => {
    const s = setup({ days: { [B]: 2 } });
    const { code } = await s.api.mine(A);
    await s.api.claim(B, code);
    expect((await s.api.mine(A)).invites).toEqual([{ status: "studying", studyDays: 2, joinedAt: "2026-11-30T06:00:00.000Z" }]);
    expect(s.points).toEqual([]);

    s.days[B] = 3;
    const mine = await s.api.mine(A);
    expect(mine).toMatchObject({ joined: 1, qualified: 1, pointsEarned: 100 });
    expect(mine.invites[0]!.status).toBe("rewarded");
    expect((await s.api.mine(B)).invitedBy).toEqual({ status: "rewarded", studyDays: 3 });
    expect(s.points.map((p) => [p.userId, p.amount])).toEqual([[B, 100], [A, 100]]);
    expect(s.trophies).toEqual([A]);
  });

  it("a friend who already studied 3 days is rewarded on claim", async () => {
    const s = setup({ days: { [B]: 4 } });
    const { code } = await s.api.mine(A);
    expect(await s.api.claim(B, code)).toEqual({ claimed: true, status: "rewarded" });
  });

  it("the referrer is paid for at most 20 invites a month; the friend is always paid", async () => {
    const s = setup();
    const { code } = await s.api.mine(A);
    for (let i = 0; i < 21; i++) {
      const id = `0199f5a0-0000-7000-8000-${String(100 + i).padStart(12, "0")}`;
      s.days[id] = 3;
      await s.api.claim(id, code);
    }
    const mine = await s.api.mine(A);
    expect(mine.qualified).toBe(21);
    expect(mine.pointsEarned).toBe(2000);
    expect(s.points.filter((p) => p.userId === A)).toHaveLength(20);
    expect(s.points.filter((p) => p.userId !== A)).toHaveLength(21);
  });
});
