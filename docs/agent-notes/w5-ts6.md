# w5-ts6 (wave 5, R3): toast T6, entry, setup, root and the seal cleanup

Branch flow/w5-ts6, from flow-completeness (03c58347), merged with flow-completeness 9ccd67cf (TS-05) before the first
build. Scope: TS-06 (docs/plans/toasts.md 2.2 rows E01 to E17, 1.16 the seal and the result steps, 4.3 rows into the
backlog). Owned: Screens/Main, Welcome, SignIn, Onboarding, Shared/AppleSignIn, Locked.

## Done

| Row | What | Where |
|---|---|---|
| E04 | Send again: "Code sent again" (done); a failure stays the inline error. `resendAsync` for tests | SignIn/SignInViewModel |
| E07 | A profession turned off that drops service picks: "Services removed with it" + Undo (the draft as it was; after another change, the profession and the dropped picks still offered) | OnboardingViewModel.toggle |
| E09 | A refused custom service: the sheet stays open, problem toast over it (`onAdd` returns Bool; sheet is a toast host) | CustomServiceSheet, ServicesStepView |
| E10 | Remove her own service: "Service removed" + Undo (back at its index); Undo announced "Restored" | OnboardingViewModel |
| E11 | Go to Home failure: problem toast + Try again (inline notice kept). Booking-page part (WhatsApp, address) that did not save, swallowed before: a toast on Home with Open (More, Booking page), carried by `RootViewModel.noteBookingSetupNotSaved` / `takeBookingSetupNotice` across the stage change that clears toasts | OnboardingViewModel(+BookingSetup), RootViewModel, RootView |
| E12 | Storage unavailable Try again that fails: "Couldn't open your records" (`onRetry` returns whether the vault opened) | StorageUnavailableView, RootView |
| E13 | Write to support with no mail app: problem toast; one owner `SupportContact.mailFailedText`, reusing TS-05's key `toast.locked.mailFailed` (Locked uses it too) | Models/Common/SupportContact |
| E14 | Sign in again: "Signed in again" via `showOnReturn`; the sheet is a toast host | Main/Support/SessionExpiredSheet |
| E16 | Sign-out dialogs (Account, Locked) add "N changes haven't been sent yet. Signing out now deletes them." (plural) when her queued changes have not reached the server. `OutboundQueue.unsentChangeCount(userID:)` reads the live queue, or the saved one while locked (the queue stops at lock); `OutboundAction.Kind.isHerChange` leaves out device bookkeeping (push token register/unregister, registration reservations); words in `Models/Account/SignOutWarning` | Managers/Inbox/OutboundQueue, BookingSyncService, Locked, Account |
| seal | `ConfirmationSealModifier` deleted (no use was left after T2-T5); `ConfirmationCue` keeps only `inlineDrawDuration` (`sealHold`, `fires`, `sealStyle` were dead) | DesignSystem/Motion |
| result steps | `View.announcesScreen(_:)` (DesignSystem/Accessibility, UIKit screen-changed with the title) on the 12 `SuccessSeal` places: visit Saved, Booking confirmation, Reschedule, Cancel, No-show, Block time done and removed, Incident, Export ready and shared, Import result, Ready, Account deleted | those views |
| docs | DESIGN.md (Motion "Confirmations", new "Toasts on entry, setup and the root"), docs/09-MOTION.md 8.3, docs/08-DESIGN-SYSTEM.md custom list, docs/flows/entry-and-account.md and business-settings.md rows, backlog section "Toasts §4.3", wave-5 TS-06 row, plan.md, toasts.md status | |

Rows with no toast by the plan (E01, E02, E03, E05, E06, E08, E15, E17) are unchanged. E05 (progress saved with
`try?`) is a backlog row (TS43-E05, P3).

## Tests

- New: `OnboardingToastTests` (E07 Undo both ways, no toast when nothing dropped, E10 Undo in place, E09, E11 failure
  and no notice when nothing to store, feedback kinds), `UnsentChangesTests` (count live, while locked, zero after
  sign-out; bookkeeping not counted; dialog words), `SignInViewModelTests.resendToast`,
  `RootViewModelTests.bookingSetupNoticeOnce`; `ConfirmationCueTests` trimmed, `AccessibilityMotionTests` pop test reads
  `allowsMovement`. UI: `OnboardingUITests.testRemovingHerOwnServiceCanBeUndone` (`-uiToastHold`).
- Runs: see "Test runs" below.

## Decisions (small, reversible; D66 rule)

1. E04 is a done toast (the plan's kind), not sent: `sent` means a client was told.
2. E07 Undo restores the whole draft only when nothing changed since; otherwise it re-adds the profession and the
   dropped picks still offered, so a later change is never undone with it.
3. E11 keeps the inline notice (it says why: space) and adds the toast (the notice may be below the fold). The
   booking-page half is a needsAttention toast with Open on Home, shown after the stage change's `clear()`.
4. E13 reuses TS-05's "Couldn't open a mail app" (`toast.locked.mailFailed`) instead of a second key.
5. E16 counts only her own changes; device bookkeeping (push token, registration reservations) would be a false alarm.
   The plan's `RootViewModelTests` check moved to `UnsentChangesTests`: the dialogs read the count from the inbox
   service, not from RootViewModel.
6. `announcesScreen` posts UIKit's screen-changed: SwiftUI's `AccessibilityNotification` has no such case.
7. Account deleted sheet (TS-05's folder) got the one-line announcement too: TS-05 was merged by then.

## Touched outside my folders (one line each)

- Screens/Account/AccountContentView.swift: the sign-out message reads `SignOutWarning` (E16).
- Screens/Account/Sheets/AccountDeletedSheet.swift, Calendar, Appointments, Records, Treatment, Clients/Import result
  views: `.announcesScreen` on their `SuccessSeal` (toasts.md 5 T6 lists them).
- Managers/Inbox/OutboundQueue.swift, BookingSyncService.swift; Models/Inbox/OutboundAction+SignOut.swift (new).
- Models/Common/SupportContact.swift (mailFailedText).

## Left

- Copywriter and translator passes on the keys below (T7).
- None of the plan's T6 rows is open.

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-ts6.json, English drafted after T7a's voice rules (docs/agent-notes/w5-t7a.md:
done = thing + participle, problem = "Couldn't <verb> <object>", "your booking page", fr typographic apostrophe), 12
localizations hand-written, needs_review):
- toast.signIn.codeSentAgain "Code sent again"
- toast.storage.stillClosed "Couldn't open your records"
- toast.session.signedInAgain "Signed in again"
- signOut.unsentChanges (plural) one "%lld change hasn't been sent yet. Signing out now deletes it." / other "%lld
  changes haven't been sent yet. Signing out now deletes them." (a dialog line, not a toast)
- toast.onboarding.servicesTakenOff "Services removed with it", .serviceRemoved "Service removed", .putBack "Restored"
  (VoiceOver only), .serviceNotAdded "Couldn't add the service", .finishFailed "Couldn't finish the setup",
  .bookingSetupNotSaved "Couldn't save your booking page details"

Changed: none (`toast.locked.mailFailed` "Couldn't open a mail app" is reused by Storage unavailable, its text
unchanged). Removed: none.

## Test runs

- c2805d78 merge of flow-completeness 9ccd67cf (TS-05; one conflict in Locked/LockedView.swift: TS-05's mail toast kept,
  my unsent count added; its key reused through `SupportContact.mailFailedText`).
- First fast run (built while files were being edited) failed to compile on the moved `storeBookingSetup`; second fast
  run: 3382 passed, 3 failed (my three E07 tests assumed the second profession's service is picked by itself; it is
  not, only the first profession's is). Tests fixed.
- Merge of flow-completeness 22a613ba (T7a toast voice, no conflict); keys redrafted to T7a's rules; merge-strings and
  `check-strings --final` green (3278 keys); SwiftLint clean over BelloHub, BelloHubTests, BelloHubUITests (three
  line lengths from T7a's merge fixed: RecordToast, AlertsToastLine, FollowUpsViewModel).
- On that head: `scripts/test.sh only BelloHubTests BelloHubUITests/OnboardingUITests BelloHubUITests/LockUITests
  BelloHubUITests/AppleSignInUITests`: the unit tests ran, 3385 passed, 0 failed ("Test run with 3385 tests in 539
  suites passed"); xcodebuild then hung and the watchdog stopped it before the UI classes. Two reruns of only the three
  UI classes failed before any test: "The test runner failed to initialize for UI testing (Timed out waiting for AX
  loaded notification)", the shared simulator's environment, as TS-03 met. Left for the coordinator's wave-end run:
  OnboardingUITests (with the new testRemovingHerOwnServiceCanBeUndone), LockUITests, AppleSignInUITests.
- Merge of flow-completeness f39f50a8 (AX-F1, no conflict); merge-strings and `check-strings --final` green (3277 keys);
  SwiftLint clean; `scripts/test.sh fast` on the merged head: 3399 passed, 0 failed, no warning reported.
