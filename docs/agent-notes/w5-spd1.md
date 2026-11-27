# w5-spd1: Full test run under an hour, small result bundles (SPD-1)

Branch flow/w5-spd1 (from flow-completeness). Scope: docs/plans/wave-5.md SPD-1 (added 2026-11-27).

## State

- Done: (1) durations read, 30 slowest below, the 14 GB bundle deleted; (2) the "killed runners" explained and the
  check fixed; (3) waits (fast poll helper, launch helper, the 60 s context-menu test moved); (4) Audit plan and
  `scripts/test.sh audit`; (5) attachments only on failure, as screenshots; (6, coordinator's extra item) live
  progress in every run. Docs: CLAUDE.md, AGENTS.md, docs/13, docs/00.
- Tests: `only` ServicesUITests, BookingSetupUITests, PhotoFramingUITests 10/10 green and the Audit routing checked
  (IPadCompatibilityUITests went to the Audit plan); `fast` 3478/3478 green before and after the progress change, and again after merging flow-completeness (5c668013, aud2's batch, no conflict; the progress lines showed up as designed).
- Not done: the measured Full run. It queued 70 minutes behind aud1's and aud2's audit runs and never started; the
  coordinator stopped it and runs the new Full after the merge. On the same tests, one simulator, the new waits took
  311 s against 452 s in the last Full (ServicesUITests 63 s vs 113, PhotoFraming 37 vs 85, BookingSetup 211 vs 299).
  Expected Full: unit ~2.5 min + functional UI 47 min by the old durations / 2 clones, minus the ~2,400 s of
  one-second waits (≈ 30 min UI); bundle: the 10-test run was 8.5 MB.

## (1) The Full UI run of 2026-11-27 (test-Full-ui-20261127-150810.xcresult)

271 UI tests, 225 passed, 30 failed, 16 skipped, 14,603 s wall on 2 clones; 27,955 s of test time. The bundle was 8.9 GB
on disk when read (14 GB reported by the coordinator): 30 QuickTime screen recordings, one per failed test (8.7 GB),
the rest screenshots and UI hierarchies. Deleted after reading (durations kept in this file).

Where the time went: the audit-type suites (every `*AuditUITests`, `LocalizationScreenshotUITests`,
`CommonTasksAccessibilityUITests`, `LargerTextUITests`) took 22,100 s of the 27,955 s; the 209 functional tests 5,828 s.
Inside the functional tests, from the xcresult activities:
- 1,796 `waitForExistence` calls; XCTest checks once a second, so a wait for an element already on screen still took
  ~1.05 s: 1,384 s of the 5,828 s.
- 785 hittable waits (`tapButton`'s `XCTNSPredicateExpectation`), the same one-second step: ~800 s.
- 199 launches at ~5.4 s each, of which 1 s was the "Not Now" dictation sheet check that almost never finds a sheet:
  204 s.
- 2 waits of 60 s ("App animations complete notification not received"), both in
  `ServicesUITests.testMovingAServiceWithTheLongPressMenuKeepsTheOrder` (148 s): the open context menu never lets the
  app idle, once for the press and once for the tap on Move down.

| # | Test | s | Result |
|---|---|---|---|
| 1 | LocalizationScreenshotUITests/testKeyScreensInEveryLocalization() | 1984 | Passed |
| 2 | AccountAuditUITests/testAccountScreensAtLargestSize() | 1444 | Passed |
| 3 | ClientsAuditUITests/testClientsAtLargestSize() | 971 | Passed |
| 4 | RecordAuditUITests/testRecordScreensAtLargestSize() | 917 | Failed |
| 5 | AccountAuditUITests/testAccountScreensAtDefaultSize() | 802 | Passed |
| 6 | ServicesAuditUITests/testCatalogAtDefaultSize() | 750 | Failed |
| 7 | ClientsAuditUITests/testClientsAtDefaultSize() | 720 | Passed |
| 8 | ServicesAuditUITests/testCatalogAtLargestSize() | 712 | Failed |
| 9 | RecordAuditUITests/testRecordScreensAtDefaultSize() | 655 | Failed |
| 10 | BookingSetupAuditUITests/testAvailabilityAtLargestSize() | 559 | Passed |
| 11 | HealthAuditUITests/testHealthAtLargestSize() | 549 | Failed |
| 12 | BookingSetupAuditUITests/testPoliciesAndQuickRepliesAtLargestSize() | 506 | Passed |
| 13 | BookingSetupAuditUITests/testBookingPageAtLargestSize() | 499 | Failed |
| 14 | TreatmentFlowAuditUITests/testFlowAtLargestSize() | 493 | Failed |
| 15 | ImportAuditUITests/testImportAtLargestSize() | 481 | Failed |
| 16 | MoreAuditUITests/testMoreScreensAtLargestSize() | 477 | Failed |
| 17 | HomeAuditUITests/testHomeAtLargestSize() | 476 | Failed |
| 18 | AppointmentAuditUITests/testVisitScreensAtLargestSize() | 475 | Failed |
| 19 | TreatmentFlowAuditUITests/testFlowAtDefaultSize() | 447 | Failed |
| 20 | BookingSetupAuditUITests/testPoliciesAndQuickRepliesAtDefaultSize() | 426 | Failed |
| 21 | MoreAuditUITests/testMoreScreensAtDefaultSize() | 424 | Failed |
| 22 | CommonTasksAccessibilityUITests/testRescheduleCancelAndNoShow() | 413 | Passed |
| 23 | DesignCatalogAuditUITests/testNoClippedTextAtDefaultSize() | 410 | Failed |
| 24 | DesignCatalogAuditUITests/testNoClippedTextAtLargestSize() | 410 | Failed |
| 25 | ImportAuditUITests/testImportAtDefaultSize() | 408 | Failed |
| 26 | HomeAuditUITests/testHomeAtDefaultSize() | 378 | Failed |
| 27 | BookingSetupAuditUITests/testAvailabilityAtDefaultSize() | 357 | Passed |
| 28 | BookingSetupAuditUITests/testBookingPageAtDefaultSize() | 343 | Failed |
| 29 | CommonTasksAccessibilityUITests/testAClientAddedFoundAndEdited() | 340 | Passed |
| 30 | HealthAuditUITests/testHealthAtDefaultSize() | 333 | Failed |

## (2) "Test runners killed past their time allowance" (2 on clone 1, 4 on clone 2)

Not time-outs, and no test was lost: all 271 tests of the target are in the bundle (271 `func test` in BelloHubUITests).
The log has no "Restarting after unexpected exit, crash, or test timeout" line (the line xcodebuild prints for a crash
or a time-out). Each new runner pid starts right after a test that stopped on a hard failure (a tap on an element that
was not there, with `continueAfterFailure = false`): ServicesAuditUITests.testCatalogAtLargestSize (de AX5
contraindications row), MoreAuditUITests.testMoreScreensAtLargestSize (no fieldEditor.kindPicker), and
CalendarAuditUITests at both sizes (no menu item calendar.visit.menu.reschedule). Xcode starts a fresh runner on that
clone after such a test; tests that failed with soft audit findings and ran to their end (Import, Health, Design
Catalog...) left the runner alone. The old `relaunches()` in scripts/lib.sh counted pids and called every second pid a
time-out. Fixed: it now fails only on the "Restarting after ..." line (which it also catches without parallel clones,
where the old check saw nothing), and prints a note naming the failed test after which a runner was restarted (a
warning if that test had passed). The three tests themselves are audit findings for aud1/aud2 (the app's Calendar
long-press menu, the More field editor's kind picker, the de AX5 contraindications row); they now run in the Audit plan.

## (3) Waits

- `BelloHubUITests/Support/XCUIElement+Wait.swift`: `waitToExist(timeout:)`, `waitToVanish(timeout:)`,
  `waitToBeHittable(timeout:)` and `XCUIElement.poll(timeout:_:)`: look at once, then every 0.25 s. Every
  `.waitForExistence(timeout:` (890) and `.waitForNonExistence(timeout:` (18) in the UI tests replaced by sed; the
  `XCTNSPredicateExpectation` waits of tapButton, waitUntilGone, flipSwitch, PhotoFraming, TreatmentPlan, Appointment,
  BookingSetup and Publish now poll. Left as they were: the inverted expectations in BookingStatusUITests (they prove
  something does not happen, so they wait the whole time on purpose) and two `expectation(for:)` in BookingStatus and
  Home. SwiftLint custom rule `slow_ui_wait` flags a new `waitFor(Non)Existence(timeout:` in BelloHubUITests.
  Merge note: a branch that adds `waitForExistence` lines gets the lint warning; the fix is the same sed:
  `sed -i '' -e 's/\.waitForExistence(timeout:/.waitToExist(timeout:/g' -e 's/\.waitForNonExistence(timeout:/.waitToVanish(timeout:/g'`.
- Launch helper: the Springboard "Not Now" check is one `exists` (the sheet is up by the time launch() returns).
  Animations stay off through `launchedForUITests` (`-uiTesting`), unchanged.
- Relaunches: the 16 tests that launch twice or more relaunch on purpose (a relaunch is what they test, or a second
  launch with other arguments); none could reuse the first launch.
- The long-press reorder test moved to the Audit plan (decision below).

## (4) Plans

- `Config/TestPlans/Audit.xctestplan` (new, in the scheme and the project): every `*AuditUITests`,
  `CommonTasksAccessibilityUITests`, `LargerTextUITests`, `LocalizationScreenshotUITests`, `IPadCompatibilityUITests`
  and `ServicesUITests/testMovingAServiceWithTheLongPressMenuKeepsTheOrder()`, with the env Full had
  (`BELLO_A11Y=1`, `AUDIT_PLAN_LOCALES=en`).
- `Full.xctestplan`: unit + UI target skipping exactly that list; UISmoke also skips AccessibilityAuditUITests,
  IPadCompatibilityUITests and the reorder test.
- `scripts/test.sh audit` (2 clones); `only` sends ids of the Audit plan to it (alone, or after the others without
  building again). `scripts/check-project-settings.sh` fails when Full's skipped list and Audit's selected list differ
  or an `*AuditUITests` file is outside Audit.
- `relaunches()` fixed (see 2).

## (5) Attachments

Every plan: `systemAttachmentLifetime` and `userAttachmentLifetime` `deleteOnSuccess`,
`preferredScreenCaptureFormat` `screenshots` (no screen recordings, which were 8.7 of the 8.9 GB). Attachments a test
marks `.keepAlways` (iPad pass, device check, AccessibilitySettings, contacts import) are still kept.

## (6) Live progress (coordinator, 2026-11-27)

`scripts/test-progress.py`, called from `run_xcodebuild` in scripts/lib.sh, so every mode has it:
- at the start: "Tests: N to run (U unit, I UI on 2 clones), expected about T from the last runs' durations". The
  selection is read from the test plan (selected and skipped tests), `-only-testing` and `-skip-testing`; tests are
  counted from the sources (`func test…` in an XCTestCase file, each `@Test`; 3478 for Fast, 208 UI tests for Full,
  63 for Audit). The time comes from `build/logs/durations.json` (written after every run of the checkout) or, until
  there is one, `Config/TestPlans/durations-baseline.json` (the 2026-11-27 Full run; it still has the one-second waits,
  so it overestimates).
- while it runs: `build/logs/progress.txt` every 15 s and a "Progress:" line in the output every 5 minutes:
  "<done>/<total> tests, <failed> failed, <elapsed> elapsed, ETA <time>", counted from the XCTest "Test Case … passed/
  failed (… seconds)" lines (with or without clones) and the Swift Testing ✔/✘/➜ lines.
- at the end: each test's duration recorded for the next estimate. A problem in the script never stops a run.

## Decisions

- D-spd1-1: the long-press reorder test (WCAG 2.5.7) runs in Audit, not Full or UISmoke: the system context menu keeps
  the app from idling, so XCTest waits 60 s twice and there is no public API to shorten it; the reorder rule itself is
  covered by `ReorderActions` in every list and the Audit run at wave end.
- D-spd1-2: `LargerTextUITests` and `CommonTasksAccessibilityUITests` go with the audits (the owner's speed rules name
  them as accessibility audit suites); `AccessibilityAuditRulesTests` (pure, 1 s), `AccessibilitySettingsUITests` and
  `HealthMinorUITests` stay in Full.
- D-spd1-3: the relaunch check fails only on a crash or time-out line; a runner restarted after a failed test is a note.
- D-spd1-4: the measured Full was not run (coordinator's call: it blocked the queue); the estimate above stands in.

## Keys for the copywriter

None (no visible string added, changed or removed).
