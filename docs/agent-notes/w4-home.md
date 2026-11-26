# w4-home (wave 4): Home, Alerts, Inbox, Privacy, Export, entry

Branch `flow/w4-home` (merged `flow-completeness` at da158c22, bc32c5a0 and 1d79a155). Not pushed, nothing deployed
(the JOURNEY-03 server change needs a functions deploy to take effect).

## Done

| Item | Commit | Tests |
|---|---|---|
| HOME-05: hold key of a suggested time and of a waitlist offer survives leaving the screen | 0fbadc6d | `InboxSnapshotOffersTests` (new), `WaitlistViewModelTests.offerSurvivesLeaving/offerAgain`, `BookingRequestSuggestionTests.suggestionSurvivesLeaving`; run green (`only`, 22 tests) |
| HOME-08: every open time, the person's own service, Offer a time for people no open time fits, Home "Today" row | 789d675d | `WaitlistBoardTests.everyOpenTime/ownService`, `WaitlistViewModelTests.offersOwnService/choosesTime/chosenTimeTaken`, `HomePendingTests.waitlistRow`; green in `fast` (2875, then 2923 after the merge) once the tests used the fixed clock (5bcd86d7) |

How it works: `HeldOffer` (Models/Inbox) is kept in `InboxSnapshot.offers` (per-user cache, hand-written decoder so
an older cache still opens) by `BookingSyncService+Offers` (offer/suggest moved out of the main file, which now has
`changeSnapshot`). Expired holds are dropped on every sync. `WaitlistBoard` now has `openTimes` and `matches`
(`openTime` = the first, kept for callers).

## Resumed 2026-11-26 ~02:00 (second session)

Merged `flow-completeness` again at bc32c5a0 (clean) and before the final run (w4-work, w4-settings): conflicts in
`WaitlistBoard` (my open times and the person's service kept, w4-work's `freed` time put first and `freedTime(by:)`),
`SettingsSubtitles` (`.revoked` reads as no plan, with w4-settings' registration counter), `NavigationTitleFitTests`,
`sync-server-contract.sh` (limits.json and checkin-words.json both copied), DESIGN.md (both wave-4 sections) and the
flow rows (each slice's own rows kept). The JOURNEY-03 planner test moved to `OutdatedVisitAlertsTests` (type body
length after the merge).

| Item | Commit | Tests |
|---|---|---|
| HOME-05 fix: the Alerts booking request card was deleted by the HOME-05 edit (build error) | f698bcd3 | build |
| HOME-08 strings: en-GB "waiting list", inline title measured | f4ba2796 | check-strings --final, NavigationTitleFitTests |
| HOME-06 + JOURNEY-16 app part | 905592a0 | RescheduleRequestViewModelTests, InboxRequestPhaseTests, RequestedTimeCheckTests, RescheduleRequestOutlivedTests |
| HOME-07 activity cards act | 41c4c131 | BookingActivityFollowUpTests, BookingActivityTests |
| HOME-09 small hand-offs | a13554ed | InboxAlertsTests.singleRequestRoute, HomeViewModelTests |
| JOURNEY-12 check-in words | 9535a6d2 | CheckinWordsTests |
| PRIV-04 Export all holds the whole account | e5f0d567 | DataExportServiceTests.holdsTheWholeAccount, HealthAnswerSummaryTests |
| JOURNEY-01 data request round trip | 8f20ff80 | DataRequestDeadlineTests, MailboxServiceTests (dataRequestRoundTrip, checkinIsNotLogged), MailboxFlowUITests.testADeletionRequestLeadsToTheExport |
| ENTRY-05 welcome back on a reinstall / new iPhone | 451219dd | OnboardingReturningTests, OnboardingUITests.testAReturningProfessionalIsWelcomedBack |
| StoreKit edge states (pending, Ask to Buy, refund, grace, billing retry) | 9461b028 | EntitlementRulesTests (revoked, paymentIssue), SubscriptionServiceTests.pendingSurvivesARelaunch, PlanViewModelTests (pendingOutlivesTheScreen, paymentIssueCannotBuy), PlanPresentationTests.lapsedStates, PlanStatesUITests (new) |
| JOURNEY-03 booking pushes wake the app | 35c25c72 | firebase unit (messaging, notificationPrefs: 1042 passed) + static; PushEventTests.bookingEvent, OutdatedVisitAlertsTests.nextVisitCarriesTheBooking |
| JOURNEY-20 Home/Alerts items | none | none of its keys is in Home/Alerts: `appointment.message.noShow` is the No-show sheet (daily work), `bk10.*` and `cl*` are web, quick replies are settings |
| Rows and DESIGN.md | 1eb12bb2 | docs/flows backlog, home-and-alerts, entry-and-account, journeys; DESIGN.md "Home and Alerts, wave 4" |

## D73 / D74 (2026-11-26, third session)

| Item | Commit | Tests |
|---|---|---|
| D73: the answer-by date only where the deadline is verified (BR 15 days; EU/EEA and UK one month); elsewhere "Received … · answer as soon as you can" | cb97d9ac | `DataRequestDeadlineTests` (BR, EU countries, NO/IS/LI/GB, TR/ID/US/MX/SA/IN, nil/unknown), MailboxFlowUITests (BR seed reads "answer by") |
| D74: Tell {name} after a deletion only once the server confirmed it; while queued, "Data deleted from this iPhone · deletion finishes when you're back online" | cb97d9ac | `DataRequestProgressTests` (new), `MailboxDataRequestTests.tellWaitsForTheServerDeletion` (fake inbox server unreachable, then back), `MailboxFlowUITests.testADeletionRequestLeadsToTheExport` (no Tell after the export alone; Tell after the deletion) |

How it works: the business country is `ProfessionalProfile.regionCode` (onboarding / Language and Region; the
workplace address country defaults to it). `DataRequestDeadline.due` returns nil outside BR and
`oneMonthRegions` (EU 27, IS, LI, NO, GB). `ClientDataDeletionService.deleteClientData` now returns the ids of the
queued `deleteClientServerData` actions; the card's deletion row passes them to `MailboxService.noteDeletion`, kept in
`DataRequestProgress.serverDeletionIDs` (optional: an older progress still reads, with nothing to wait for).
`deletionWaits` / `canTell(isDeletion:pending:)` compare them with `OutboundQueue.pending` (observed, so the card
updates when the queue empties, also after a relaunch). A copy request is told after the export; a deletion request
no longer after the export alone (its text says the data was deleted). The Privacy list (answered requests) never
showed a due date, so it needed no change.

Runs: `check-strings --final` passed (2979 keys); `fast` 2989 passed; `only BelloHubUITests/MailboxFlowUITests` 5
passed. SwiftLint clean on the touched folders (the data request tests moved to `MailboxDataRequestTests` to keep
`MailboxServiceTests` under the type body length).

Small decisions: the deletion line replaces "Data deleted {day}" while it waits (one line, not two); a server
deletion the server refuses for good is dropped by the queue like any other write (D30), so the card then treats it
as finished (only an invalid request can be refused: a bad phone or ids); "UK" is not an ISO code and gets no date.

### Test runs (2026-11-26)

| Run | Result | Fixed after |
|---|---|---|
| `only` HOME-05..09 suites (before the merge) | build error: `UITestSubscriptionProvider` designated init delegating | b206470e (convenience init) |
| `fast` | 2870 passed, 5 failed: the check-in test read web/src from the simulator (no access), the export test listed 4 files, a refund read `.none`, the waitlist model used the wall clock | 5bcd86d7 (`sync-server-contract.sh` copies the page's cl5 words to `checkin-words.json` in the test bundle; expectations follow PRIV-04 and `.revoked`; the fixed clock), f8cda9d4 |
| `fast` | 2875 passed | |
| `only` MailboxFlowUITests OnboardingUITests PlanStatesUITests AccountUITests (plan, privacy) InboxUITests HomeUITests MailboxAlertsUITests | 33 passed, 1 failed (restore link not found: the stack's id replaced the link's) | 25bf45a0, e4fd3186; re-run passed |
| merge of flow-completeness (w4-work, w4-settings) | | 1d79a155 |
| `fast` after the merge | 2923 passed | |
| `scripts/test-firebase.sh unit` after the merge | 1048 passed, static checks passed | |
| `only` InboxUITests HomeUITests PlanStatesUITests AccountUITests.testPlanScreenAndPaywall MailboxFlowUITests.testADeletionRequestLeadsToTheExport | 19 passed, 1 failed: the D61 test still tapped Close after a purchase; since w4-settings the paywall closes by itself | 24f6cdc3; re-run passed |

Not run: full, smoke, check-warnings (coordinator's), firebase emulator, web (nothing in web/ changed). SwiftLint clean
on BelloHub, BelloHubTests and BelloHubUITests. `fast` prints "unknown key blockTime.done.message /
reschedule.done.back / reschedule.message.subtitle / reschedule.message.title, skipped" from w4-work's keys (not this
slice's).

### How the new pieces work

- JOURNEY-01: `DataRequestProgress` (exported / deleted / told dates) and `AnsweredDataRequest` (id, kind, received,
  answered) are kept per user in `MailboxService`'s store (`MailboxService+Store`, `+DataRequests`; ids and dates
  only). `DataRequestDeadline` is 15 days for a business in BR (LGPD art. 19), one month elsewhere (GDPR 12(3)).
  "Tell {name}" opens WhatsApp to the number the client typed with `clientText.dataRequest.copy` / `.deleted` (no
  data in it: she attaches the file). The deletion row no longer closes the card.
- ENTRY-05: `PublishingService.setupAccount` calls `ensureAccount` (idempotent; countryCode is stored but unused
  server-side) as About you appears; `AccountInfo.isReturning` = a slug or registrations. The notice links Apple's
  "Restore from a backup" article; the setup stores her existing slug in the booking setup so Booking page shows her
  link. Her old page stays live until she goes online from the new iPhone. UI tests: `-uiOnline returning`.
- StoreKit: `SubscriptionState` gained `.paymentIssue` (billing retry with no grace) and `.revoked`
  (`EntitlementRules.lapse`), and `canSubscribe`; `PendingPurchase` keeps a pending purchase 24 h
  (`DefaultsKey.planPendingPurchaseAt`, cleared on account deletion and when a plan is proven). `-uiPlan
  pending|grace|paymentIssue|revoked` scripts the store (`UITestSubscriptionProvider.Scenario`).
- JOURNEY-03: `wakesApp(message)` adds `content-available` to booking new / moved / cancelled (no `alerted`, which
  stays the mailbox's). A next-visit local alert carries `bookingId`; `AppDelegate` runs
  `OutdatedVisitAlertRemover` for a moved / cancelled booking push before posting the event, so the alert at the old
  time goes even while the app is locked (the vault, the re-plan and Apple Calendar wait for the unlocked sync; a
  suspended app in the `.app` stage syncs and re-plans at once).

## Left

- Device checks: JOURNEY-03 background delivery (a suspended app and a terminated one; Low Power Mode; iOS's budget
  for background pushes); ENTRY-05 with two iPhones on one Apple ID (both publishing); StoreKit in Xcode's
  Transaction Manager or a sandbox account (Ask to Buy approve/decline, refund while the paywall is open, billing
  retry with and without grace).
- No SKTestSession tests: the provider (`StoreKitSubscriptionProvider`) is still covered only by the pure rules and
  the scripted store.
- `firebase` emulator tests were not run (only the pure payload changed; unit + static green).
- FollowUps "requests" row (`FollowUpsContentView`) still only switches tabs (daily work's screen).
- JOURNEY-16 server part (closing the request when the client cancels or moves on the web) is not in this slice.

## Decisions (small, reversible)

- An offered person whose hold this iPhone does not know (expired, or made on another device) reads "Offered" with
  "Offer again"; the app never claims the offer ended.
- Suggested times still held are listed on Alerts (Requests section, no badge: nothing waits for her) until they expire.
- A waitlist offer carries the person's own service when they named one; the server decides whether it fits.
- People no open time fits get "Offer a time" only when they named a service (the server needs one).
- Home "Today" shows the waitlist row only when an open time fits someone not offered yet.
- A taken time's primary answer is Choose another time (Reschedule of her visit; the server's `moveBookingByOwner`
  closes the request); a refused answer to a reschedule request reads "request closed", not an error.
- A cancel's activity card offers "Offer the time" only when the waitlist has an open-time match, else Message.
- The check-in card quotes the web's option words ("Feeling: “Irritated”") instead of judging them.
- Export all leaves out signatures and scanned pages, as the one-client export does, and says what it holds.
- Reach-out rows on Home do the queue's main action for that row.
- Data requests: the deadline is 15 days for a business in Brazil, one month elsewhere (a reminder, not legal advice);
  Tell {name} uses WhatsApp to the typed number (works after the client is deleted); the steps are dates only.
- ENTRY-05: the server is asked once as About you appears; offline it says nothing. Her address is kept; the old page
  is not touched until she goes online.
- StoreKit: billing retry offers Update payment (Manage subscription) and no purchase; a refund offers the plans
  again; a pending purchase is remembered for 24 hours (Apple's request lifetime).
- JOURNEY-03: a booking request does not wake the app (it changes nothing on her day until she answers).

## Keys for the copywriter (Config/Locale/strings/w4-home.json; merged, check-strings --final passed)

First session (new): `waitlist.offerAgain`, `bookingRequest.suggest.inFlight.title`,
`bookingRequest.suggest.inFlight.message`, `bookingRequest.suggest.sendAgain`, `alerts.suggestion.title`,
`alerts.suggestion.message`, `waitlist.section.moreTimes`, `waitlist.fitsAt`, `waitlist.chooseTime.action`,
`waitlist.chooseTime.title`, `waitlist.chooseTime.message`, `waitlist.chooseTime.taken`, `home.today.waitlist`,
`home.today.waitlist.subtitle`. Reused unchanged: `waitlist.offer`, `waitlist.offered`, `home.next.open`,
`bookingRequest.suggest.when`, `common.close`.

Second session, new (w4-home.json): `rescheduleRequest.chooseOther`, `rescheduleRequest.calendar.free`, `rescheduleRequest.calendar.otherVisit`, `rescheduleRequest.calendar.blocked`, `rescheduleRequest.closed.title`, `rescheduleRequest.closed.message`, `alerts.activity.reply`, `alerts.activity.message`, `alerts.activity.offerTime`, `alerts.request.unverified`, `alerts.request.expires`, `export.csv.actionTaken`, `export.csv.active`, `export.csv.answer`, `export.csv.area`, `export.csv.brand`, `export.csv.category`, `export.csv.channel`, `export.csv.consent`, `export.csv.contraindications`, `export.csv.credential`, `export.csv.filledBy`, `export.csv.followUp`, `export.csv.institution`, `export.csv.messageKind`, `export.csv.minor`, `export.csv.observed`, `export.csv.price`, `export.csv.product`, `export.csv.question`, `export.csv.registration`, `export.csv.severity`, `export.csv.signed`, `export.csv.symptoms`, `export.csv.year`, `export.include.health`, `export.include.health.subtitle`, `export.include.business`, `export.include.business.subtitle`, `alerts.mailbox.request.deadline`, `alerts.mailbox.request.exported`, `alerts.mailbox.request.deleted`, `alerts.mailbox.request.told`, `alerts.mailbox.request.tell`, `clientText.dataRequest.copy`, `clientText.dataRequest.deleted`, `privacy.answeredRequests.title`, `privacy.answeredRequests.row`, `onb.welcomeBack.title`, `onb.welcomeBack.message`, `onb.welcomeBack.messageWithLink`, `onb.welcomeBack.restore`, `plan.status.paymentIssue`, `plan.status.paymentIssue.subtitle`, `plan.status.revoked`, `plan.status.revoked.subtitle`, `plan.updatePayment`, `more.row.plan.paymentIssue`.

Changed in their owner batches: `rescheduleRequest.slotTaken.message` (s8-inbox.json),
`alerts.mailbox.checkin.good` / `.okay` / `.irritated` / `.reaction` (s8-inbox-unopened.json: the web's option
words), `export.subtitle` (s10-account.json: says what Export all holds); en-GB override `home.today.waitlist`
("waiting list"). Removed: none. Client-facing (polite address, CLIENT_FACING): `clientText.dataRequest.copy`,
`clientText.dataRequest.deleted`. For the translator: `plan.status.grace.subtitle` [ar] (s10-account, not mine) uses
the feminine imperative "حدّثي"; the rule is no gendered command in Arabic. Copywriter pass done 2026-11-26 (90fbd18d: check-in "Skin", welcome back without "other iPhone", the data copy message says the file follows, Export all wording, glossary terms, the Arabic grace subtitle); check-strings --final and fast (2923) passed.

## Keys for the copywriter (D73/D74)

New in w4-home.json (English plus the 12 hand-written localizations; merged, check-strings --final passed):
`alerts.mailbox.request.received` ("Received %@ · answer as soon as you can"), `alerts.mailbox.request.deletionWaits`
("Deletion finishes once you go online"). Comments changed only (values unchanged): `alerts.mailbox.request.deadline`
(where the date shows, D73), `alerts.mailbox.request.tell` (after a confirmed deletion, D74).

Copywriter pass (2026-11-26): `deletionWaits` is now "Data deleted from this iPhone · deletion finishes when you're back online" in every
localization: "go online" is the app's words for putting the booking page live ("Go online", "Entrar no ar"), so the
line now names the connection, as `syncNotice.offline` does, and first says what is already done. `received` keeps
the English; pt, es and it now say "o quanto antes" / "cuanto antes" / "al più presto" (the earlier "assim que puder"
read as "whenever you get a chance", which suggests no deadline). The four comments say when each line shows and
what it must not say. The open D74 gap (a deletion refused for good read as done) is closed: see "D74 failure" below.

## D74 failure: a deletion the server refused for good (2026-11-26, fourth session)

Merged `flow-completeness` (w4-web, w4-clients) at 21de4005: conflict in `ClientDataDeletionService` (kept w4-clients'
`appointments(of:)` for CLI-12 and my `deleteClientData` returning the queued ids).

| Item | Commit | Tests |
|---|---|---|
| A refused server deletion stays tracked: "Data deleted from this iPhone · the booking server could not delete it" + Try again; Tell only once every deletion is confirmed | see git log (D74 failure) | `DataRequestProgressTests` (failedRetriedConfirmed, refusalOutweighsWait, progressWithoutFailuresReads), `MailboxDataRequestTests` (refusedDeletionIsTriedAgain: fake server refuses, relaunch, retry, confirmed; handledLetsTheRefusedDeletionGo), `MailboxFlowUITests.testARefusedDeletionCanBeTriedAgain` (`-uiInbox mailboxRefusesDeletion`) |

How it works: `MailboxService` observes the queue's outcomes while listening (started right after
`BookingSyncService` starts the queue, so no outcome is missed). A `.failed` `deleteClientServerData` whose id is in a
request's `serverDeletionIDs` is noted in `DataRequestProgress.failedDeletionIDs` (optional: a progress saved before
still reads, none refused) and handed back to `OutboundQueue.keepRefused`, which keeps the action (with its phone and
booking ids, as the pending ones are kept) under `outboundQueue.refused.<uid>`, cleared at sign-out. The mailbox store
keeps ids only, as before. `DataRequestProgress.deletion(pending:)` is `.notDeleted / .waiting / .failed /
.confirmed` (a refusal outweighs a wait); `canTell` needs `.confirmed`. Try again calls
`MailboxService.retryDeletion` → `OutboundQueue.retryRefused` (same ids back in the queue, attempts reset), so the
card waits for the server again. Mark as handled lets a kept refusal go (`discardRefused`). A deletion from the edit
screen (no request) is not kept: nothing would show it.

## Keys for the copywriter (D74 failure)

New in w4-home.json (English plus the 12 hand-written localizations; merged, check-strings --final passed):
`alerts.mailbox.request.deletionFailed` ("Data deleted from this iPhone · the booking server could not delete it", in place of
"Data deleted {day}" once the server refused for good; must not blame her connection), `alerts.mailbox.request.retryDeletion`
("Try again", the button under it).

Runs: `check-strings --final` passed (3013 keys); `fast` 3022 passed, no warnings; `only
BelloHubUITests/MailboxFlowUITests` 6 passed.

## Shared files touched

`Models/Inbox/InboxSnapshot.swift` (new `offers` field, decoder), `Models/Inbox/WaitlistBoard.swift`,
`Managers/Inbox/BookingSyncService.swift` (+`changeSnapshot`, offer/suggest moved to `+Offers`; `offer` now takes
`serviceName`; `closedRequests`, `didFailAnswer`), `BelloHubTests/Fakes/FakeInboxRepository.swift` (holds expire 3 h
after TestClock.now), `Models/Inbox/RescheduleRequest.swift` (`isOutlived`), `InboxSnapshot.swift`
(`pendingReschedules`), `Models/Export/*` and `Managers/Export/DataExportService.swift` (PRIV-04),
`HealthAnswerSummary` moved from Screens/Health/Support to Models/Health, `NavigationTitleFitTests`
(`waitlist.chooseTime.title`), `TimeZoneNoticeContent`, `Managers/Mailbox/MailboxService.swift` (+Store,
+DataRequests, `pendingWriteIDs`), `Managers/Clients/ClientDataDeletionService.swift` (returns the queued ids),
`Screens/Clients/Form/ClientDeleteDataRow.swift` (`onDeleted` takes them; `ClientEditView` ignores them), `Managers/Inbox/OutboundQueue.swift` (`refused`, `keepRefused` / `retryRefused` / `discardRefused`, D74), `UITestInboxRepository` (`mailboxRefusesDeletion`), `Managers/Booking/PublishingService.swift` (`setupAccount`), `UITestBookingRepository`
(`init(slug:)`), `AppDependencies` (`-uiOnline returning`, `-uiPlan` scenarios, subscription defaults),
`LaunchOptions` docs, `DefaultsKey` (`planPendingPurchaseAt`), `Models/Plan/*`, `Managers/Subscription/*`,
`Screens/Plan/*`, `SettingsSubtitles`, `FakeSubscriptionProvider`, `Models/Notifications/PlannedNotification` /
`NotificationPlanner` (`bookingID`), `Managers/Push/PushEvent`, `SupportFiles/AppDelegate`,
`firebase/functions/src/push/PushSender.ts` / `fcmMessage.ts` + unit tests, `firebase/functions/API.md` section 7.

## Questions (money, legal, account)

None.
