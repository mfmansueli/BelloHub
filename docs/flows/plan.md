# Implementation plan for the flow maps

Living file: one line per wave, updated when a wave is merged. The items and their state live in the area maps
(clients.md, client-web.md, daily-work.md, business-settings.md) and backlog.md; this file says who does what and when.
Tests (owner, 2026-11-25): inside a wave each agent runs `fast` and `only` the UI tests of what it touched. A wave ends
with: copywriter pass on its strings, merge into flow-completeness, `fast` + `smoke` on the merged head, deploy to dev
(bello-hub), install on the test iPhone "Mansuelli iPhone 15 Pro" (`scripts/run-device.sh "Mansuelli iPhone 15 Pro"`)
for the checks on a real device. `full` and `check-warnings.sh` run once, after the last wave.

Count on 2026-11-25: 101 items (maps A and B: CLI 25, WEB 20, WORK 28, SET 25; backlog COPY 3).
P0 1, P1 17, P2 53, P3 30. The 13 "decision" rows were all answered by the owner in D62.

| Wave | What | Items | State |
|---|---|---|---|
| 1 | Copy and safety texts, D61 free-allowance gate online, D63 lighter security, human task list | COPY-01..03, gate, lighter | merged, deployed |
| 2 | flow/mailbox: client messages become actions (check-in, health form, data request, aftercare, records-owed route, reaction follow-up) | audit HOME-INBOX-02/16, CLIENTS-HEALTH-03/04/09, RECORDS-TREATMENT-03/10/14, CLI-01 | merged 3a1d081 |
| 2 | flow/work: daily work | WORK-02, 03, 05, 06, CLI-03, CLI-05, then every P1/P2 of daily-work and clients with no decision | merged 8672722 (also D62-2 CLI-02, D62-7 WORK-07, D62-8 WORK-08) |
| 2 | flow/settings: business settings | SET-02, 03, 04, then every P2/P3 of business-settings with no decision | merged 4e10e08 |
| 2 | flow/web: server and booking page, D62 1/4/6/8/10/12 | WEB-01..04, 07, 08, 13, 15, SET-01, 05, 10, WORK-08 | merged ca53e44, deployed |
| 2 | Wave 2 end: smoke 6 failures fixed (d96b13c app: History and Change history keep their rows' identifiers; 9c3da8a, 8181fd6 tests), fast 2745/0, installed on Mansuelli iPhone 15 Pro 2026-11-25 | | done |
| 2 | flow/legal: operator in the app's legal texts, support and reply-to address that receive mail | H17-operator | merged 87a9e17, deployed |
| 3 | D62 decisions not yet built: e-mail optional with confirm (2), complete export (3), hide portal and "Share with clients" (5), booked visit editable until completed (7), hide AI switches that do nothing (11), hide the Team row (13) | CLI-02 and the rows each decision answers | done in wave 2: 2 and 7 by flow/work, 3 by flow/mailbox, 5, 11 and 13 by flow/settings (3500a6b); only the SET-25 "Import clients" row is left (wave 3 settings) |
| 3 | Legal texts, new version: the records stay on her iPhone (no iCloud copy while CloudKit is off), no SMS verification in v1 (e-mail), no online health form (D60); then the app, the web and the Appolium /bello pages render it | legal/ 2026-11 | next |
| 3 | D65 market priority in data: regions.json `wave` (US, GB, IE, AU, NZ, ZA = 1, BR = 2, the rest = 3, SA/AE 4 kept for residency) and RegionCatalogTests; check the English fallback for an unknown region | D65 | next |
| 3 | From flow/settings: server-side notification choices (a callable that saves them; notifyOwner.ts respects them and quiet hours) so the hidden New bookings / Cancellations switches come back; SET-18 policy loop, SET-19 Instagram link, SET-21 day-off delete confirmation, SET-12 time zone shown, SET-25 Import clients row; e2e check of the published WhatsApp buttons | SET-02, 12, 18, 19, 21, 25 | next |
| 3 | From flow/web: the "She confirmed" button (AppointmentService.markClientConfirmed), a "Send health form" action (ClientLinkService.formLink) on the client and the appointment, the personal link on the pending-request page (WEB-08 first half), a warning when she changes her booking address, health-form link for clients with hand-added visits only; owner may tune VERIFIED_REQUEST_HOURS (48 h) and MOVED_SLUG_DAYS (365) | WORK-08, WEB-08, WEB-15 | next |
| 3 | From the flow/settings copy review: hide "Sign-in phone" when she signed in with Apple and has no phone; ask her WhatsApp for clients in Business setup (D62-1 says setup; Apple sign-in gives no phone to prefill); ar bookingSettings.requirements.workplaceOptional masculine command | D62-1 | next |
| 3 | From flow/mailbox: server check-in link for ended/completed bookings and hand-added visits (mintManageLink, check whether flow/web 6a000bc already covers it), getFormContext returning checkIn.available for the web check-in page, docs/06 §8 wording on the service's standard aftercare text in messages (owner) | RECORDS-TREATMENT-03 | next |
| 3 | From flow/work: open and edit saved patch-test rows (CLI-05 second half); WORK-03 Follow up toggle and opening incident rows; edit form for add-ons and guests; server: markNoShow "unmark", restoreBookingByOwner (undo cancel of a link visit), updateBookingByOwner (service change of a server-known visit); owner may tune the 15-minute undo window | CLI-05, WORK-03, WORK-06, WORK-07 | next |
| 3 | From the flow/mailbox copy review: drop the app's general aftercare advice when a service has none (clientText.aftercareGeneral is procedure advice from the app; organizer, never clinical); for a visit with no check-in link drop the "tell me how you feel" line; pt-BR alerts.mailbox.checkin.title "Retorno…" clashes with the follow-up word ("Check-in depois do atendimento"); pt-BR "prontuário" left in incident.* and recordHistory.* (COPY_PENDING); owner to confirm every check-in now rings while "Client check-ins" is on, held by quiet hours | RECORDS-TREATMENT-03, COPY-02 | next |
| 3 | From the flow/work copy review: a tapped undo after its 15 minutes says "This can only be undone right after the change" instead of the generic save error; prune the unused incident.needsSymptom key; the client page still says no-show after her undo until the server can restore the booking | WORK-06 | next |
| 3 | What wave 2 leaves: P3 rows of clients, daily-work and client-web, and every "left" line in the wave-2 notes | | next |
| 3 | Map C: entry and account, Home, Alerts, Privacy, journeys.md; its items enter this plan | | next |
| 3 | From map C (docs/flows/entry-and-account.md, home-and-alerts.md, journeys.md): w3-entry (new slice) HOME-01, HOME-02 app side, HOME-03, HOME-04, ENTRY-02, ENTRY-06, ENTRY-08, PRIV-01, PRIV-02, PRIV-03, PRIV-05, ENTRY-09; w3-settings ENTRY-01, ENTRY-03, ENTRY-07; w3-server HOME-02 (D67) and ENTRY-04; w3-legal PRIV-01 facts | map C | running |
| 4 | From map C: HOME-05..09, PRIV-04 (complete Export all), ENTRY-05 (reinstall or new iPhone without a backup, two-iPhone check), JOURNEY-01 (data request round trip), the four unmapped journeys (a working day, a client who disappears, a reaction after a procedure, online reschedule and cancel), StoreKit edge states | map C | after 3 |
| 4 | From w3-settings: SET-14 catalog editors ask before dropping unsaved changes and deleting a service says how many future visits use it; SET-15 add-ons (30) and credentials (20) caps said, not cut silently; SET-20 Help answers link to their screens; SET-23 catalog quick answers removable; one owner for the 365-day address redirect (app AddressChangeRule.redirectDays and server MOVED_SLUG_DAYS: a check that keeps them equal) | SET-14, 15, 20, 23 | after 3 |
| 4 | Rows of maps A and B that no wave has taken yet (2026-11-25 check: no commit names them). First check each row against the code and mark the stale ones (CLI-01 was fixed by flow/mailbox in wave 2, the row still says open). Clients: CLI-04 duplicate "Open existing client", CLI-06..20 (one-client export, Health form row, photo viewer, data-request buttons, silent archive, delete with upcoming visits, paywall retry, incident follow-up, camera/scan for consent, list retry, editable knowledge, "Save and book", New client in the picker, record's next action). Daily work: WORK-04 send aftercare after finalizing, WORK-09..17 and 19 (waitlist after cancel/block, finalized record lost on failed edit, photo tiles, calendar reload, blocks editable and long holidays, block-time cancel default, pre-visit check lines, Book from a return keeps the service, photo reminder, quick answer save errors). Client web: WEB-05, 06, 09..12. Settings: SET-06 closing hours over booked visits, SET-07 paywall continues the interrupted action, SET-08 link in messages while the page is offline, SET-13 copy list. Plus the P3 rows w3-work left: WORK-20 sync-problem badge, WORK-21 This week rows, WORK-22 Reschedule details, CLI-21 general message with quick replies, CLI-24 row swipe actions, CLI-25 copy; WORK-15 second half ("No consent" / "No patch test" lines become actions); D70 reaction notes editable for 24 hours (with the incident.lockNote copy); the rest of CLI-25 copy in clients.md | CLI, WORK, WEB, SET rows | after 3 |
| 4 | Treatment plans (D62-9): create a plan on the client, visits linked to it, progress and the rebook reminder | WORK-01 | after 3 |
| 5 | Toasts (D76, plan `docs/plans/toasts.md`): one opaque pill at the top that answers her own actions (done, sent, waiting, problem, working), says it to VoiceOver, carries at most one button (Undo only where it is true), never names a client; replaces `.confirmationSeal`, keeps the result steps; fixes the 8 false successes and the silent failures it lists. Slices: T1 contract first, then T2 daily work, T3 clients, T4 inbox/home/alerts, T5 settings, T6 entry and seal cleanup in parallel (5 agents), then T7 copy and wave end | docs/plans/toasts.md, D76 | after 4, before the launch-readiness row |
| 5 | Launch readiness, code side: a rare WebKit e2e timeout on the code-verification step (CSP style-src-elem inline, 2 in ~230 runs, seen by w3-webcal; find the inline style or the race); records synced to her private iCloud (D2; CloudKit is off today, so the records live only on the iPhone and in her iPhone backup) after H2 schema and H3 two-iPhone checks; the production Firebase project wired once it exists (H-list item 10); Sign in with Apple live once its key exists (item 6); StoreKit products checked against App Store Connect (items 1-2); final `full` + `check-warnings.sh` | D2, docs/14 | after 4 |
| 6 | After launch, as app updates (D69, docs/12 §9): first Siri and Shortcuts (App Intents, behind the app lock), the brief before the visit, message drafts in her voice, reading a foreign client's message (Translation); then the voice record (docs/12 §1-§7) together with scanning paper records; then booking page texts on Private Cloud Compute (no client data), asking the records, product label and lot | AI-D, C, E, H; A, B; F, G, I | after launch |

What only the owner can do (docs/14-HUMAN-TASKS.md, "What is left for you") runs in parallel and gates the launch, not the waves.

Wave 3 slices (2026-11-25), one worktree each under .claude/worktrees/, branch flow/w3-<name>:
- w3-server: firebase/functions + web, and the app call sites of each new server call (notification choices and quiet
  hours on the server, check-in link after the visit, getFormContext checkIn.available, markNoShow unmark,
  restoreBookingByOwner, updateBookingByOwner, personal link on the pending-request page, health-form link for clients
  with hand-added visits only, e2e of the published WhatsApp buttons).
- w3-work: daily work, clients and records in the app (patch-test rows, WORK-03, add-ons and guests in the edit form,
  undo after its window, Send health form action, aftercare without the app's general advice, no check-in line without
  a link, pt-BR leftovers, P3 rows of clients and daily-work).
- w3-settings: settings, setup and account (sign-in phone row, WhatsApp in Business setup, SET-05 warning, SET-12, 18,
  19, 21, 25, D65 regions.json wave values, ar leftover, P3 rows of business-settings).
- w3-legal: legal texts version 2026-11 written by the copywriter, facts checked against the code.
- w3-map-c: audit of entry and account, Home, Alerts, Privacy and journeys.md (docs only); merged, 24 rows.
- w3-entry: Home, Alerts badge, booking request answers, notification permission, Locked, Storage unavailable, Privacy (map C rows).

Wave 4 slices (2026-11-26, started while wave 3 closes, owner: "pode ativar mais agents"), one worktree each under
.claude/worktrees/, branch flow/w4-<name>:
- w4-clients: CLI-04, 06..09, 11..13, 15..21, 24, the rest of CLI-25, WORK-11 (photo viewer), D70.
- w4-work: WORK-04, 09, 10, 12..17, 19..22, 28.
- w4-web: WEB-05, 06, 09..12, 14, 16..20.
- w4-settings: SET-06, 07, 08, 13, 14, 15 rest, 20, 23, one owner for the 365-day redirect.
- w4-plans: treatment plans (WORK-01, WORK-18).
- w4-journeys: the four unmapped journeys (docs only), JOURNEY-02 and on: merged.
- Copy follow-ups (end of wave 4): Swift defaultValues out of date with the catalog (`exportRecord.summary.consent` "ConsentRecord signed", `newAppointment.booked.title`, British "Cancelled"/"cancelling" in `calendar.visit.status.cancelled`, `alerts.activity.cancelled`, `cancelAppointment.who.client`, `alerts.activity.moved`); a check that each defaultValue equals the catalog en; fr "Plan de soins" vs "Programme de soins" (translator).
- w4-plans: merged 2026-11-26; done 2026-11-26 (WORK-01 treatment plans, WORK-18 decided). Left: plans in Export all (PRIV-04); the local "returns due" notification and the client list's "due" filter don't read plans; Edit appointment can't link a visit to a plan.
- w4-work: merged 2026-11-26. Left: JOURNEY-04 her close of a visit doesn't reach the server (the client page reads "Completed" from the clock); JOURNEY-19 "from → to" on the activity card and moved-then-confirmed order.
- w4-settings: merged 2026-11-26. Left: SET-14 waitlist count on service delete, a form question of her own (SET-23), a UI test for SET-06, an Alerts item when a client at the no-show limit books (JOURNEY-07); pt-BR/pt-PT feminine "clientes" in help.topic.freeRegistrations.answer and help.topic.whereData.question (s10-account.json) plus a LANG-01 rule for them (translator).
- w4-home (after flow/w3-entry is merged): HOME-05..09, PRIV-04, ENTRY-05, JOURNEY-01, StoreKit edge states.
