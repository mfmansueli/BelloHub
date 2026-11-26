# w4-home (wave 4): Home, Alerts, Inbox, Privacy, Export, entry

Branch `flow/w4-home` (merged `flow-completeness` at da158c22, after HOME-05). Not pushed, nothing deployed. Stopped
early on the owner's usage limit (coordinator, 2026-11-26); the slice restarts from these notes.

## Done

| Item | Commit | Tests |
|---|---|---|
| HOME-05: hold key of a suggested time and of a waitlist offer survives leaving the screen | 0fbadc6d | `InboxSnapshotOffersTests` (new), `WaitlistViewModelTests.offerSurvivesLeaving/offerAgain`, `BookingRequestSuggestionTests.suggestionSurvivesLeaving`; run green (`only`, 22 tests) |
| HOME-08: every open time, the person's own service, Offer a time for people no open time fits, Home "Today" row | 789d675d | `WaitlistBoardTests.everyOpenTime/ownService`, `WaitlistViewModelTests.offersOwnService/choosesTime/chosenTimeTaken`, `HomePendingTests.waitlistRow`: **written, not run** (the `only` run sat in the xcodebuild queue behind w4-clients and was stopped). First thing on restart: `scripts/test.sh only BelloHubTests/WaitlistViewModelTests BelloHubTests/WaitlistBoardTests BelloHubTests/HomePendingTests BelloHubTests/BookingRequestSuggestionTests BelloHubTests/HomeViewModelTests`, then `fast`. SwiftLint clean on the touched folders. |

How it works: `HeldOffer` (Models/Inbox) is kept in `InboxSnapshot.offers` (per-user cache, hand-written decoder so
an older cache still opens) by `BookingSyncService+Offers` (offer/suggest moved out of the main file, which now has
`changeSnapshot`). Expired holds are dropped on every sync. `WaitlistBoard` now has `openTimes` and `matches`
(`openTime` = the first, kept for callers).

## Resumed 2026-11-26 ~02:00 (second session)

| Item | Commit | Tests |
|---|---|---|
| HOME-05 fix: the Alerts booking request card was deleted by the HOME-05 edit (build error) | f698bcd3 | build |
| HOME-08 strings: en-GB "waiting list", inline title measured | f4ba2796 | check-strings --final |
| HOME-06 + JOURNEY-16 app part | 905592a0 | RescheduleRequestViewModelTests, InboxRequestPhaseTests, RequestedTimeCheckTests, RescheduleRequestOutlivedTests |
| HOME-07 activity cards act | 41c4c131 | BookingActivityFollowUpTests |
| HOME-09 small hand-offs | a13554ed | InboxAlertsTests.singleRequestRoute |
| JOURNEY-12 check-in words | 9535a6d2 | CheckinWordsTests |
| PRIV-04 Export all holds the whole account | e5f0d567 | DataExportServiceTests.holdsTheWholeAccount, HealthAnswerSummaryTests |
| JOURNEY-01 data request round trip | 8f20ff80 | DataRequestDeadlineTests, MailboxServiceTests (dataRequestRoundTrip, checkinIsNotLogged), MailboxFlowUITests.testADeletionRequestLeadsToTheExport |

In progress: ENTRY-05, then StoreKit edge states, JOURNEY-03. Tests queued (only run of the HOME-05..09 suites), fast
after it.

## In progress when stopped (first session, done since: JOURNEY-01 8f20ff80)

Nothing half-done in the tree. I was reading for JOURNEY-01 (data request round trip; MailboxRequestCard,
MailboxService). Plan sketched: a deadline line on the data-request card ("Received …, answer by …": LGPD 15 days in
BR, one month elsewhere, D71), after Export / Delete a "Tell <name>" message (MessageService with the typed phone, so it
works after the client is deleted; booking facts only), the deletion no longer closes the card by itself, then Mark as
handled. The progress (exported / deleted / told, dates only, item ids) would live in MailboxService, persisted under a
DefaultsKey. Not started in code.

## Left from the list

- HOME-06 (reschedule request whose time is taken: Choose another time = Reschedule of the linked visit, a free/busy
  line). Server finding: `rescheduleRequests/{bookingId}` (doc id = booking id); setting it to `cancelled` hides it on
  the client's page (`getBooking.ts` shows only pending/declined), so `moveBookingByOwner` can close it in its
  transaction without the decline e-mail. Overlaps JOURNEY-16 (server part may be another slice's: check first).
- HOME-07 (activity cards act: late → Reply, cancelled → Offer the time to the waitlist), HOME-09 (one request opens
  itself, reach-out rows act, Home pull-to-refresh syncs inbox and mailbox, the two Back paths of Language and region,
  "Not verified"/expiry on the request card), PRIV-04, ENTRY-05, JOURNEY-01, StoreKit edge states.
- From the coordinator (journeys audit): JOURNEY-03 (content-available on booking pushes, background sync and re-plan,
  device check), JOURNEY-12 (check-in card quotes the option the client tapped), JOURNEY-16 app part (Accept/Decline of a
  request whose visit was canceled or moved say so and clear it; the app can also treat a request whose booking start
  differs from `currentStart` as closed), JOURNEY-20 Home/Alerts items (none of the listed keys sits in Home/Alerts as
  far as I read: `appointment.message.noShow` is the NoShow sheet, the others are web/quick replies; confirm).
- Rows: HOME-05/08 updated in home-and-alerts.md and backlog.md; journeys.md J7-row references unchanged. DESIGN.md
  paragraph "Home and Alerts, wave 4 (w4-home)" not written yet (UI changed: Alerts suggestion card, 2.10 held
  suggestion, 2.9 more open times / Offer a time sheet, Home waitlist row).

## Decisions (small, reversible)

- An offered person whose hold this iPhone does not know (expired, or made on another device) reads "Offered" with
  "Offer again"; the app never claims the offer ended.
- Suggested times still held are listed on Alerts (Requests section, no badge: nothing waits for her) until they expire.
- A waitlist offer carries the person's own service when they named one; the server decides whether it fits.
- People no open time fits get "Offer a time" only when they named a service (the server needs one).
- Home "Today" shows the waitlist row only when an open time fits someone not offered yet.

## Keys for the copywriter (all new, in Config/Locale/strings/w4-home.json; merged, check-strings --final passed)

`waitlist.offerAgain`, `bookingRequest.suggest.inFlight.title`, `bookingRequest.suggest.inFlight.message`,
`bookingRequest.suggest.sendAgain`, `alerts.suggestion.title`, `alerts.suggestion.message`,
`waitlist.section.moreTimes`, `waitlist.fitsAt`, `waitlist.chooseTime.action`, `waitlist.chooseTime.title`,
`waitlist.chooseTime.message`, `waitlist.chooseTime.taken`, `home.today.waitlist`, `home.today.waitlist.subtitle`.
Reused unchanged: `waitlist.offer`, `waitlist.offered`, `home.next.open`, `bookingRequest.suggest.when`,
`common.close`. Not reviewed by the copywriter yet.

## Shared files touched

`Models/Inbox/InboxSnapshot.swift` (new `offers` field, decoder), `Models/Inbox/WaitlistBoard.swift`,
`Managers/Inbox/BookingSyncService.swift` (+`changeSnapshot`, offer/suggest moved to `+Offers`; `offer` now takes
`serviceName`), `BelloHubTests/Fakes/FakeInboxRepository.swift` (holds expire 3 h after TestClock.now).

## Questions (money, legal, account)

None.
