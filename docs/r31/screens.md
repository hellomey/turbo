# R31 screen sweep

Partial audit by code search (no device run). CI is final.

## Fixed in this bolt
| Screen | Problem | Fix |
| --- | --- | --- |
| Share sheet (post, doubt) | `PendingChatShareRepository` was a stub: "No chats yet", Send always failed | Real `ApiChatShareRepository` over `POST /v1/chats/share` (squads and one-to-one chats). After sending: success toast and an "Open chat" action that opens the squad chat or the direct thread. |
| PYQ Vault | No way to ask for a missing paper | "Request this paper" card and sheet. No dedicated API route exists, so it opens a support ticket (category `other`) that staff see in Desk Support. Has "Not now". |
| Activity | Follow requests were one tap away on another screen | Follow requests strip at the top (first 3, Accept and Reject, "See all"). Grouping Today, This week, Earlier already existed. |
| Help ticket thread | Replies could not carry photos | Reply composer uses the same photo field (up to 3), sent as `imageIds`. |
| Avatars | Remote avatars popped in | `HmAvatars.prefetch` warms Flutter's image cache; initials fallback (never "?") already existed. No new dependency. |

## Checked, already fine
- Study Map "Lesson coming soon" is an honest state with a toast, not a dead tap.
- Passkey sign-in on unsupported devices shows plain copy.
- Public profile has follower and following counts, one shared follow-state provider, posts grid and suggested accounts.
- Own profile shows follower counts.

## Not done (needs a follow-up bolt)
- Reposts tab on profiles: the profile API returns `recentPosts` only; no reposts list route found.
- Reply and mention notifications: depends on the notices API kinds; not checked against the server.
- Whole-app audit of every route for overflow at 200% text, large empty space and app bar consistency.
- Goldens for the changed screens (no PNGs can be generated here).
- DiceBear fallback: initials tile is the fallback.
