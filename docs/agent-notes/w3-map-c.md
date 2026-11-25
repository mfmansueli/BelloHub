# Agent notes: w3-map-c (flow map C, docs only)

Worktree `.claude/worktrees/w3-map-c`, branch `flow/w3-map-c` (from flow-completeness ca60a18, fast-forwarded to
af6afb8 for D66). Docs only: no code changed, nothing built, no xcodebuild, no strings added. Read the code of Main,
Welcome, Onboarding, Locked, OtherWorkspace, Account, Plan, Shared/Registration, Privacy, RecoveryKey, ExportAll, Home,
Alerts, Inbox, Models/Notifications, Managers (Session, Push, Mailbox, Vault, Persistence, Clients, Account) and the
server's push and deletion code.

## Done (one commit per item)
| Item | File | Commit |
|---|---|---|
| 1 + 3. Entry and account, Privacy | docs/flows/entry-and-account.md (gates, Welcome, setup, Locked, other workspace, storage unavailable, sign in again, delete account, the paywall as a flow, 7.7 Privacy, 7.9 Backup key, 7.8 Export all) | 5d0fc63 |
| 2. Home, Alerts, inbox, notifications | docs/flows/home-and-alerts.md (2.1, 2.4, 2.9, 2.10, 2.11, the notification table with where each tap lands); daily-work.md header points to it | 8da9b73 |
| 4. Journeys | docs/flows/journeys.md (J1-J7); README file table and journey list; 24 new rows in backlog.md | 8b0f9cf |

New backlog rows (also in each area file): ENTRY-01..09, PRIV-01..05, HOME-01..09, JOURNEY-01.
P1: ENTRY-03 (delete account says nothing about the Apple subscription), HOME-01 (first-day Home has no step to put
the page online), HOME-02 (mailbox alerts ring only while the app is unlocked). P2: 13. P3: 8.

## Decisions and assumptions
- Home and Alerts got their own file (home-and-alerts.md) instead of a section in daily-work.md, so w3-work's edits to
  daily-work rows do not collide; README's file table says so. Privacy went into entry-and-account.md (business-settings.md
  had left it out of scope).
- Account (7.1) and Plan (7.3) stay mapped in business-settings.md; entry-and-account.md links SET-07, SET-12 and adds
  only the gates, deletion and the paywall as a flow (one table across New client, Import, online, known client, Plan).
- Audit findings already fixed are listed with their commits at the top of each file; the ones still open became rows
  that cite the audit id (no duplicates of SET-, CLI-, WORK-, WEB- rows: those are linked).
- Turning the Face ID lock off without Face ID is kept as it is (reversible, ruler 4 / D63), so ENTRY-ACCOUNT-20's
  second half became no row.
- D66 applied: check-ins ring while their switch is on (D66-3), which is what makes HOME-02 a P1: the decided behaviour
  is not delivered when the app is closed or locked.

## For the owner
- HOME-02 (❓): docs/06 §3.5 makes the mailbox push silent; the app can only post "Check-in received" / "Health form
  received" after it opens the item, which needs the app running and unlocked. Recommendation: the server sends a
  visible generic alert for a new mailbox item ("Something new from a client", loc-key only, no name, nothing from the
  sealed content), held by the server-side quiet hours w3-server is adding; the silent wake-up stays for the sync. Safe
  default until then: keep as is (nothing leaks; the card waits in Alerts).

## Keys for the copywriter
No key added or changed (docs only). Copy issues found, for the copywriter pass (rows ENTRY-09, PRIV-01, PRIV-02, PRIV-05):
`privacy.where.icloud` + `.subtitle` (say the iPhone backup carries the sealed records), `privacy.where.phone.subtitle`
("recordings"), `privacy.hideNames` + `.subtitle` (it only affects Apple Calendar), `onb.permissions.notifications.text`
("if you prefer": names are never on the lock screen), `locked.title` and `onb.ready.title` (full stop in a title),
`account.signOut.subtitle`, `home.empty.message` (promises bookings while the page may be offline), `alerts.subtitle`
(does not name requests or client messages). For w3-legal: the legal texts should say the same as PRIV-01.

## Wave 3/4 proposal (for the coordinator's plan.md)
- Wave 3, app only and small: ENTRY-03 (subscription line + Manage in the delete sheet), HOME-01 (Home card "Put your
  page online" / "Share your link") with ENTRY-01 (Ready card), ENTRY-02 (ask for notifications at Go online), HOME-04
  (Decline confirmation, Open visit / Message after an answer), HOME-03 (mailbox items in the badge, data-request alert),
  ENTRY-06/07/08, PRIV-03, and the copy rows (ENTRY-09, PRIV-01, PRIV-02, PRIV-05) in the copywriter pass.
- Wave 3 server (w3-server, if the owner says yes to HOME-02): visible generic mailbox push; ENTRY-04 (cancel e-mails
  before the account cascade).
- Wave 4: HOME-05 (offers and suggestions kept until they expire), HOME-06, HOME-07, HOME-08, HOME-09, PRIV-04 (Export
  all complete), ENTRY-05 ("welcome back" on a second setup, with a two-iPhone check), JOURNEY-01 (tell the client the
  data request is done).

## Left
- The four journeys still listed in README (a working day, a client who disappears, a reaction after a procedure,
  online reschedule and cancel), StoreKit edge states, the second-setup check of ENTRY-05, visual checks.
- clients.md still shows CLI-10 (data request card) as open; flow-mailbox fixed it (b509ce8). Not edited here
  (clients.md belongs to w3-work's area); the coordinator may mark it.
