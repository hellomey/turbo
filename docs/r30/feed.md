# r30 feed, profiles and avatars

Branch `feat/r30-feed`. This file records what shipped, what the design is for what did not, and why.

## Shipped

- **Follow state, one source of truth.** `followStatesProvider` (Riverpod, keyed by user id) in
  `dart/hm_features/lib/src/social/application/follow_state_provider.dart`. Search results, suggested accounts and the
  public profile all read and write it, so a tap shows everywhere at once. The tap shows Following straight away; the
  server's answer then settles it (Following for a public account, Requested for a private one); a failure rolls back and
  the caller shows a calm toast. A server value from a list only fills people the learner has not acted on this session.
- **Undo repost.** `DELETE /v1/posts/{postId}/repost` (`unrepost`). Hides the learner's own repost, lowers the count on
  the original through the existing `hide` path, and is safe when there is nothing to undo. Tapping Repost again calls it.
- **Share sheet.** Tapping Share (or Share in the three-dot menu) opens an in-app sheet: squads and mates to send to, plus
  Share via (system share sheet with a `heymey.app/try?src=share&post=<id>` link). The sheet works for any `ShareObject`
  (`post`, `doubt`, others), so doubts reuse it. It talks to a `ShareToChatRepository` interface; the adapter
  `PendingChatShareRepository` is a named TODO until `POST /v1/chats/share` (feat/r30-chat) is merged, and shows a calm
  empty state until then.
- **Post menu.** Share, Save or Remove from saved, Delete post (author), Report post, View profile.
- **Avatars.** See below.
- **SQL 044.** See below.

## Avatars: cause and fix

Avatars are not fetched from DiceBear. The 28 catalogue pictures are bundled WebP assets (`Image.asset`, decoded at the
display size with `cacheWidth`), so they cost no network requests. Findings:

- The "?" came from `HmAvatar.initials`, which returned `?` for an empty name. Rows where the author name had not arrived,
  or was blank, drew a question mark on a flat tile. It now returns `H` and the tile colour is deterministic
  (`HmAvatar.tileColour`, a hash of the name, or the avatar key when there is no name), so the same person is always the
  same colour.
- Catalogue pictures added in Desk are fetched with `Image.network`, which keeps only the in-memory image cache and shows
  nothing while loading. A `frameBuilder` now shows the initials badge until the first frame arrives, so a list never
  shows a blank circle.
- Request count: bundled avatars, 0 per list. Remote ones, 1 per distinct picture per app run (the memory cache is keyed by
  URL and size), instead of one per row.

Not done: a disk cache (the project has no `cached_network_image`, and adding a dependency was out of scope) and prefetch
for visible lists. Both are small follow-ups if remote avatars become common.

## SQL 044: public by default

`UserSocial` has no row for an account that never touched social settings, and the app reads a missing row as public. The
column default is already `false`. A row is only written when the learner saves a bio or flips a privacy switch, and the
client sends only the field that changed. There is no "chosen" marker and `updatedAt` defaults to the insert time, so a
row that deliberately chose private cannot be told apart from anything else. `044_public_by_default.sql` therefore changes
no existing account. It pins the column default to public and prints a read-only preview of private and public counts.
Re-run 012 afterwards as usual.

## Boost post: design (not built)

A boost lets an author spend Sparks for a larger reach on one post for N hours.

Firewall fit (CLAUDE.md section 5): Sparks are only bought and are never won, so a boost is a spend and creates no reward.
It must not make anything worth money: no cash-out, no transfer, no refund to Sparks except one case below.

- Ledger: a double-entry debit from the learner's Sparks wallet to a `boost_spend` sink account, one idempotent entry keyed
  by the request's `Idempotency-Key`. Uses the economy wallet module; no new balance logic in feed.
- Table `PostBoost` (postId, authorId, sparks, startsAt, endsAt, ledgerEntryId, refundedAt). One live boost per post.
- Ranking: For you multiplies the post's score by a server-side factor, capped (proposal 1.5x to 3x by tier, final numbers
  need a founder decision), only inside `[startsAt, endsAt]`. The client never sends a multiplier.
- Label: a "Boosted" tag on the card while live. Boost never changes moderation: reports, hides and the word filter work as
  for any post, and a boosted post under review stops being boosted.
- Refund: only if moderation removes the post. The refund is a reversing ledger entry, written by the moderation hook.
- Endpoints (not yet in the contract): `POST /v1/posts/{postId}/boost` and `GET /v1/posts/{postId}/boost`.
- Prices (Sparks per hour and tier) are a founder decision for the 19:00 list. Recommendation: three fixed tiers (6, 24
  and 72 hours) and no custom amounts.
- Tests to write first: debit is one balanced entry and idempotent; insufficient Sparks fails without a boost row; ranking
  factor is capped and expires; moderation removal refunds once; `pnpm firewall:check` stays green with the new route.

## Not done in this branch

- Boost (design above), Edit post with an "edited" mark, notifications screen redesign and the notification rows with
  grouping and mark-read, profile redesign (cover, highlights, Reposts tab, expandable suggestions), the own-profile tap
  through to the public view with Edit profile, followers and following next to the level on my profile.
- Reason: the existing public profile already has counts that open lists, Follow and Message buttons, a suggested row and a
  posts grid, and the follow bug was fixed at its root. The rest needs backend rows and screens that did not fit this
  bolt.

## Tests

- `packages/domain/test/modules/feed-unrepost.spec.ts` (new).
- `dart/hm_features/test/follow_state_provider_test.dart` (new). `release21_shell_test.dart` now expects `H` for an empty
  name.
- No golden is added or changed.
