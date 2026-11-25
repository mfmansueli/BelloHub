# Agent notes: w4-journeys (the four unmapped journeys, docs only)

Worktree `.claude/worktrees/w4-journeys`, branch `flow/w4-journeys` (from flow-completeness 5de48fc0, fast-forwarded to
fe2a41c6 for the w3-entry merge before the audit was written). Docs only: no code changed, nothing built, no
xcodebuild, no strings added. Four read-only sub-audits (one per journey) traced app, web, server, e-mail and push;
every finding kept here was checked again in the code at fe2a41c6.

## Done (one commit per item)
| Item | Files | Commit |
|---|---|---|
| Stale rows of J1-J7 refreshed after wave 3 (HOME-01..04, ENTRY-01..04, D62-1, PRIV-01, PRIV-03, WORK-04, HOME-02 app side); J2 step 9 corrected: Mark completed stays on the iPhone, the server keeps "confirmed" | docs/flows/journeys.md | 9a3a6e6a |
| J8 A working day (15 steps), JOURNEY-02..05 | docs/flows/journeys.md | 5f8cc8ea |
| J9 A client who disappears (20 steps), JOURNEY-06..10 | docs/flows/journeys.md | 3d3f8b3a |
| J10 A reaction after a procedure (19 steps), JOURNEY-11..14, CLI-01 rest | docs/flows/journeys.md | 789d7665 |
| J11 Online reschedule and cancel (17 steps), JOURNEY-15..20 | docs/flows/journeys.md | bbd52316 |
| Stale rows of other maps listed, README journey list, backlog.md section, these notes | docs/flows/journeys.md, README.md, backlog.md, docs/agent-notes/w4-journeys.md | (this commit) |

Tests: none run (docs only; the rules allow reading tests to confirm behaviour, e.g. `AftercareMessageTests` pins the
dropped check-in line of JOURNEY-13).

## New rows (journeys.md and backlog.md)
P1: JOURNEY-02 (her "the client cancelled" e-mails the client that the professional cancelled), JOURNEY-06 (a client at
the no-show limit is told she is a new client), JOURNEY-15 (the web reads the late-cancel fields from the wrong place:
the warning never shows, the done screen always says it counts).
P2: JOURNEY-03 (local alerts and Apple Calendar stale while the app is closed: booking pushes do not wake it),
JOURNEY-04 (nothing closes the day; a close never reaches the server), JOURNEY-07 (no-show limit "You get an alert" /
"contacts you" with no code behind), JOURNEY-08 (win-back to a paused client; pause checked after the e-mail code),
JOURNEY-11 (check-in promises contact "today"), JOURNEY-12 (check-in "Irritated" shown as "Reports a reaction"),
JOURNEY-13 (aftercare before the booked end drops the check-in link without a word), JOURNEY-16 (reschedule request
outlives a cancel or move), JOURNEY-17 (no e-mail for the client's own move or cancel), JOURNEY-18 (her reminder still
counts as sent after the client's move).
P3: JOURNEY-05, JOURNEY-09, JOURNEY-10, JOURNEY-14, JOURNEY-19, JOURNEY-20 (copy).

## Decisions and assumptions
- Decided: no row duplicates an open id. Where an existing row covers a gap (CLI-01, CLI-07, CLI-21, HOME-06, HOME-07,
  WEB-05, WEB-06, WEB-09, WEB-10, WORK-16) the step links it; CLI-01 is reported as half done with what is left.
- Decided: stale rows in daily-work.md, clients.md, client-web.md and business-settings.md are listed in journeys.md
  ("Stale rows found on the way") instead of edited, because w4-work, w4-clients, w4-web and w4-settings own those files
  in this wave. Their owners (or the coordinator) can flip them with the commits named there.
- Decided: one shared row for the stale phone alerts of J8 and J11 (JOURNEY-03), and one copy row for the four
  journeys (JOURNEY-20).
- Assumption (JOURNEY-19, medium confidence): her own Accept shows as booking activity because the server bumps
  `updatedAt` and `didAnswer(request:)` marks nothing seen; worth a unit test before the fix.
- Assumption (JOURNEY-03): iOS background budgets may still delay a `content-available` wake; needs a device check.

## Keys for the copywriter
No key added, changed or removed (docs only). Texts found wrong or untrue, for the copywriter pass:
app `noShowPolicy.action.tell.subtitle`, `policy.rule.noShowPause`, `noShowPolicy.footer`, `appointment.message.noShow`,
`quickReplies.default.comeBack.text`, `treatmentFlow.saved.aftercare.message`, `alerts.mailbox.checkin.reaction`,
`alerts.mailbox.checkin.irritated`; web `bk10.reason.newClient`, `bk10.whyText`, `cl5.worried`, `cl5.reply.care`,
`cl5.reply.ok`, `cl5.reaction`, `cl5.closed.text`, `cl6.doneText.counts`, `bk9.late.knows`; e-mail `bookingCancelled`
when she records that the client cancelled (JOURNEY-02).

## For the owner (open)
None on money, legal or accounts. JOURNEY-17 adds e-mails per booking (inside the per-professional daily cap and the
five-link cap); JOURNEY-03 changes push payloads (ids only, no content), both within D31 and docs/06.

## What is left
- The fixes of JOURNEY-02..20 (wave 5 or the owners of each area).
- Device checks: background wake of booking pushes (JOURNEY-03), the two-iPhone check of ENTRY-05, StoreKit edge states.
