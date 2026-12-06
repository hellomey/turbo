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
  unrepost: "feed_write",
  editPost: "feed_write",
  boostPost: "feed_write",
  addComment: "feed_write",
  addReply: "feed_write",
  likeComment: "feed_write",
  likePost: "feed_write",
  reactToPost: "feed_write",
  createPostUpload: "feed_write",
  // Impressions record who viewed a post: no behavioural data about minors.
  recordPostViews: "no_behavioural_analytics",
  // First-party product analytics: adults with consent only.
  ingestAnalyticsEvents: "no_behavioural_analytics",
  followPerson: "feed_write",
  search: "no_name_search",
  getPublicProfile: "no_public_profile",
  listFollowers: "no_public_profile",
  listFollowing: "no_public_profile",
  // Direct messages, follow requests and suggestions: adults only (CLAUDE.md rule 3).
  listDirectChats: "no_direct_messages",
  openDirectChat: "no_direct_messages",
  listDirectMessages: "no_direct_messages",
  sendDirectMessage: "no_direct_messages",
  markDirectChatRead: "no_direct_messages",
  updateDirectChat: "no_direct_messages",
  deleteDirectChat: "no_direct_messages",
  reportDirectMessage: "no_direct_messages",
  createDirectChatImageUpload: "no_direct_messages",
  pinDirectMessage: "no_direct_messages",
  reactToDirectMessage: "no_direct_messages",
  starDirectMessage: "no_direct_messages",
  deleteDirectMessage: "no_direct_messages",
  listSuggestedPeople: "no_discovery",
  getMySocialSettings: "no_public_profile",
  putMySocialSettings: "no_public_profile",
  listFollowRequests: "no_public_profile",
  getFollowRequestCount: "no_public_profile",
  answerFollowRequest: "no_public_profile",
  // Chat presence, receipts and sharing into chats (r30): adults only, like direct messages.
  getChatPrivacy: "no_public_profile",
  setChatPrivacy: "no_public_profile",
  getChatPresence: "no_public_profile",
  shareToChat: "feed_write",
  // The Expo result is posted to the public feed.
  shareExpoResult: "feed_write",
  // Nearby discovery and public groups.
  discoverSquads: "no_discovery",
  // Searching groups by name is discovery too, and a join request to a private group by id skips the invite-only rule.
  searchSquads: "no_discovery",
  requestJoinSquad: "group_invite_only",
  createSquad: "no_group_creation",
  // Money: a guardian pays, never the minor.
  createOrder: "no_payments",
  verifyPayment: "no_payments",
  verifyPlayPurchase: "no_payments",
  createInvoiceLink: "no_payments",
  createSubscription: "no_payments",
  verifySubscription: "no_payments",
  cancelSubscription: "no_payments",
  requestSelfRefund: "no_payments",
  // Referrals: no claim and no code to share.
  claimReferral: "no_referrals",
  getMyReferral: "no_referrals",
  // Rankings and public leaderboards.
  getWeeklyLeaderboard: "no_rankings",
  putLeaderboardOptIn: "no_rankings",
  getMyStatewideRank: "no_rankings",
  rankings: "no_rankings",
  // Cam study rooms (ADR 0016): adults only, so no live video or audio with strangers.
  listRooms: "no_cam_rooms",
  createRoom: "no_cam_rooms",
  joinRoom: "no_cam_rooms",
  getRoom: "no_cam_rooms",
  listRoomSignals: "no_cam_rooms",
  sendRoomSignal: "no_cam_rooms",
  leaveRoom: "no_cam_rooms",
  closeRoom: "no_cam_rooms",
  removeRoomPeer: "no_cam_rooms",
  reportRoom: "no_cam_rooms",
} as const;

export type MinorBlockedOperation = keyof typeof MINOR_BLOCKED_OPERATIONS;

export function isMinorBlocked(operationId: string | undefined): operationId is MinorBlockedOperation {
  return operationId !== undefined && Object.hasOwn(MINOR_BLOCKED_OPERATIONS, operationId);
}
