# w5-qa4: QA-04a, the overnight Full run failures

Branch flow/w5-qa4 (from flow-completeness). Source: night Full run of 2026-11-27 22:45
(build/results/test-Full-ui-20261127-224527.xcresult and test-Full-unit-20261127-224527.xcresult in the main checkout).

## Findings (app bug or test bug)

| failure | cause | kind | fix |
|---|---|---|---|
| `StoreKitSubscriptionProviderTests/billingRetryWithoutGrace` (timed out waiting 30 s for payment issue) | 1. `SubscriptionService.refreshState` let overlapping store reads land in any order: the purchase's update and the renewal's update each start a read, and an older read finishing late put the active plan back with no later update to correct it. 2. A renewal that fails into billing retry (or grace) changes the status without a new transaction, so `Transaction.updates` does not always fire. | app bug + test bug | newest read wins (`readGeneration`), an older read is dropped before verifying (so it does not save a stale snapshot either); unit test `olderReadFinishingLateIsDropped` with `FakeSubscriptionProvider.holdNextRead()`; the two billing-retry StoreKit tests read the store again (`refreshed`, through `Wait.until`, no fixed sleep) as the app does on return to the foreground |
| `TreatmentPlanUITests.testCreateAPlanFromTheRecordAndBookSessionOne` "no open time in the next days" | ran at 23:13: today had no time left, and the helper looked for `newAppointment.day.N` chips that New appointment never shows (it has a date picker; chips are Reschedule's offered days). Passed by day only because day 0 had a time. | test bug, plus a UX gap | "Next day" text button under "No free times this day" in date-picker mode (`SchedulingTimeSection`, `<prefix>.nextDayButton`); the test taps it until a day has a time |
| `HealthUITests.testKeepAHealthFormAndRecordAPatchTest` label "…No reaction" yet failed | the edited row already existed with the old result, `waitToExist` returned at once and the label was read just before it changed (the failure message, read later, shows the new label) | test bug | poll the label |
| `HomeUITests.testPageNotOnlineCardOpensTheBookingPageAndLeavesOnceLive` "no button shareLink.goOnlineButton" | Save address is disabled while the address is checked; with SPD-1's fast waits the test tapped it during the check, nothing saved (screenshot: "Available", still "Save address") | test bug | `XCUIElement.waitToBeEnabled(timeout:)`, wait for Save to turn on |

Not involved: iCloud sync (LP-08) CloudKit log lines in the unit run are the no-account simulator's, harmless.

## Status

- done: ff641853 (the four fixes, strings, DESIGN.md, flows row, wave-5 row), 2c03e423 (line length), 0040922a
  (`HealthUITests.testNoteAConsentThenEditItToNotSigned` had the same stale-label read; it failed in the batch run).
- tests: `scripts/test.sh only BelloHubTests BelloHubUITests/TreatmentPlanUITests BelloHubUITests/HealthUITests
  BelloHubUITests/HomeUITests` 3490 of 3491 green (3479 unit incl. all StoreKit tests; the one failure above), then
  `only BelloHubUITests/HealthUITests` 3 of 3 green. flow-completeness had no new commits: merge is a no-op.
- left: the "Next day" path of the plan test only runs when today has no time left (late evening); the run at 00:28
  booked on today. The coordinator's next late Full run exercises it.

## Decisions

- QA4-1: "Next day" button under "No free times this day" in New appointment and Reschedule (date-picker mode only;
  with day chips she taps another chip). Small, reversible; the next step at night is one tap instead of the date
  picker (owner bar: next step always obvious).
- QA4-2: overlapping subscription reads: newest started read wins (not "last finished"), so a slow early read can never
  undo a later change.

## Keys for the copywriter

- added `scheduling.time.nextDay` "Next day" (batch Config/Locale/strings/w5-qa4.json, 12 hand-written localizations).
