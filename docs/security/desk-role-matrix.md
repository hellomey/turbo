# Desk role matrix: Admin-only routes

The full, enforced matrix is `apps/api/test/desk-role-matrix.spec.ts` (its `EXPECTED` table). It runs every `auth: "desk"` route
through its real controller once per staff role, so a new Desk route fails the test until its roles are written down and
reviewed. This page lists the routes only Admin may call, which is the part founders and reviewers ask about most.

Every route checks the role on the server before it reads the query or body. Hiding a sidebar item is never security.

| Route | Admin only | What it returns or does |
| --- | --- | --- |
| `GET /v1/desk/admin/staff` | yes | Everyone with a Desk role |
| `POST /v1/desk/admin/staff/grant`, `/revoke`, `/status`, `/reset-authenticator` | yes | Staff changes, audited |
| `GET`, `POST /v1/desk/admin/role-permissions` | yes | Role definitions, audited with before and after |
| `GET /v1/desk/admin/audit`, `/audit/export` | yes | Audit log; the export is itself audited |
| `GET /v1/desk/admin/email-usage` | yes | Emails and codes sent per provider (Brevo, SMTP), quota used and left, split by purpose, code abuse numbers, last 20 failures as error codes. Counts only: never an address, a code or a key. `Cache-Control: private, no-store`. Reading it is not audited, like the other Admin reads. |

Support, Moderator, Reviewer, Publisher, Creator, Ops, Finance and Institution admin are refused on `email-usage`
(`FORBIDDEN`) and the handler never reaches the data. See `docs/security/otp-abuse.md` section 11.
