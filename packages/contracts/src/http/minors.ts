/**
 * What an approved under-18 account (a "minor") cannot do. The API platform enforces this list on every request,
 * so the contract and the enforcement cannot disagree (apps/api/src/platform/platform.guard.ts). Hiding a button is
 * never the control. Plan v2 section 3; CLAUDE.md rule 3.
 *
 * Squads need a finer rule (a minor may join only with an invite code, and may not create or discover squads); that
 * is checked in the squads module, with `discoverSquads` and `createSquad` blocked here.
 */
export const MINOR_BLOCKED_OPERATIONS = {
  // Feed: read-only. No posting, commenting, reposting, sharing, liking or following. No name search. No public profile.
  createPost: "feed_write",
  sharePost: "feed_write",
  repost: "feed_write",
  addComment: "feed_write",
  likePost: "feed_write",
  followPerson: "feed_write",
  search: "no_name_search",
  getPublicProfile: "no_public_profile",
  // Nearby discovery and public groups.
  discoverSquads: "no_discovery",
  createSquad: "no_group_creation",
  // Money: a guardian pays, never the minor.
  createOrder: "no_payments",
  verifyPayment: "no_payments",
  createInvoiceLink: "no_payments",
  createSubscription: "no_payments",
  verifySubscription: "no_payments",
  cancelSubscription: "no_payments",
  // Referrals: no claim and no code to share.
  claimReferral: "no_referrals",
  getMyReferral: "no_referrals",
  // Rankings and public leaderboards.
  getWeeklyLeaderboard: "no_rankings",
  putLeaderboardOptIn: "no_rankings",
  getMyStatewideRank: "no_rankings",
  rankings: "no_rankings",
} as const;

export type MinorBlockedOperation = keyof typeof MINOR_BLOCKED_OPERATIONS;

export function isMinorBlocked(operationId: string | undefined): operationId is MinorBlockedOperation {
  return operationId !== undefined && Object.hasOwn(MINOR_BLOCKED_OPERATIONS, operationId);
}
