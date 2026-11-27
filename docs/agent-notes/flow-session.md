# Agent notes: flow/session (entry, account, notification routing)

Worktree: .claude/worktrees/flow-session, branch flow/session (from flow-completeness c27cc66).
Items in order: ENTRY-ACCOUNT-02, 03+D-B, 08, 09, 10, 07, 04+14+D-C, then theme T1 (notification routing).

## ENTRY-ACCOUNT-02 · resumed setup installs the vault keys
- RootViewModel.start: a signed-in session without a finished setup now calls `keyManager.prepare(createIfMissing: false)`.
  A missing key is created again only while the vault has no client; with clients it goes to Locked with
  `failure == .keyMissing` (restore with the 12 words) through the new `AppLockService.requireRestore()`.
- `try?` around prepare is gone: a Keychain error locks (`lockNow`), and Locked's Unlock reads the key again.
- RootGate: the lock now wins over the onboarding. Found while fixing: leaving the app for longer than the grace period
  during the onboarding ran `keyManager.lock()` (keys cleared) while the setup stayed on screen, the same symptom as
  02. RootGateTests changed accordingly (the old test asserted "setup even if locked").
- RootViewModel takes `vault` (VaultService) for the emptiness check.
- Tests: BelloHubTests/Screens/Main/RootViewModelTests.swift (new; resumed setup with seed, without seed and no data,
  without seed and data, first sign-in).
- ASSUMPTION-1: a resumed setup whose key is missing and whose vault has no client may start a new key (nothing sealed
  can be lost); with any client it must restore.

## ENTRY-ACCOUNT-03 + D-B · another Apple ID is stopped
- New `DefaultsKey.workspaceOwnerUserID` (claimed when the onboarding gets its key, on resume and on completeSetup;
  cleared with the account's settings). Owner = that key, or `setupCompletedUserID` on older installs.
- `RootGate` takes `workspaceOwnerID`; a signed-in user who is not the owner gets the new `RootStage.otherWorkspace`
  before setup, lock or app. RootViewModel.start/didSignIn read no key and load nothing in that stage.
- New screen Screens/OtherWorkspace/ (View + VM): "Sign in with another Apple ID" (= sign out to Welcome) or "Erase it
  and start fresh" (confirmation dialog) -> `AccountService.eraseWorkspaceOnThisIPhone()` (vault + account defaults,
  not the server account) -> `RootViewModel.didEraseOtherWorkspace()` (fresh setup, she becomes the owner).
- Strings: Config/Locale/strings/flow-session.json (new batch for this slice).
- Tests: RootGateTests.otherWorkspace, RootViewModelTests (blocked on sign-in, blocked on cold launch, after erase,
  owner signs back in), OtherWorkspaceViewModelTests (erase, failure).
- ASSUMPTION-2: the export is done by the owner (sign in with the original Apple ID, More > Privacy > Export). The
  blocking screen does not offer ExportAll: exporting from the second Apple ID would hand the first professional's
  clinical data to someone else. The screen says how to keep a copy before erasing.
- ASSUMPTION-3: erasing from the second Apple ID keeps the Keychain seed (it is an iCloud Keychain item; deleting or
  replacing it from here could remove the key of the owner's other iPhone). The new workspace reuses the seed, so her
  12 words are the same as the previous owner's. Per-user seed accounts (audit option "L") remain the full fix.
- ASSUMPTION-4: German strings use "du" for the professional, as the whole catalog does and check-strings --final
  enforces (docs/07 §1); the brief's "Sie" applies to client web pages only.
- ASSUMPTION-5: no device-owner Face ID before the erase: deleting the app erases the same vault anyway, so a Face ID
  check would add friction without protection; the confirmation dialog is the gate.
- Not done: no UI test for this screen yet (UITestSeeding has no launch option to pre-seed another owner).

## ENTRY-ACCOUNT-08 · a way out of Locked
- LockedView takes `onSignOut`; a tertiary "Can't open it?" opens a confirmation dialog: Write to support (mailto,
  the address is in the dialog message so it can be read without Mail), Sign out (RootViewModel.signOut: vault, seed
  and owner kept), Cancel. With `.keyMissing`, a footer explains that without the 12 words nobody can open them.
- `SupportContact` (Models/Common) now owns the support address and mailto link (Help and Locked use it; moved out of
  HelpTopics).
- Tests: RootViewModelTests.signOutFromLockedKeepsData. No UI test (the dialog is native; covered by the VM path).
- ASSUMPTION-6: no "start a new workspace" from Locked (destructive, owner question in the audit); the way out keeps
  data. After sign-out, another Apple ID meets the D-B screen, which can erase.

## ENTRY-ACCOUNT-09 · deleting the account ends the session
- AccountViewModel signs out right after the wipe (no longer on Done). `AccountService.completedDeletion` carries the
  outcome; RootView shows `AccountDeletedSheet` over Welcome (same ids deleteAccount.doneTitle/doneButton, so
  AccountUITests still apply). DeleteAccountSheet's done state is only a progress view now and cannot be swiped.
- `DefaultsKey.deletedAccountUserID` is written after the wipe; `SessionService.restore` signs that user out on the
  next launch (app killed before the session ended). Removed at sign-out.
- Tests: AccountViewModelTests.deletion (signs out at once), AccountServiceTests.cascade (completedDeletion + marker),
  SessionServiceTests.restoreAfterDeletion / restoreOtherThanDeleted.

## ENTRY-ACCOUNT-10 · session expired
- `SessionService.isExpired` / `showsExpiryPrompt`: set when the provider cannot refresh the token (non-network error)
  or when the server answers 401 (URLSessionCallableClient and URLSessionFirestoreClient call the new
  `IDTokenProviding.tokenWasRejected()`, which SessionIDTokenProvider forwards to `session.markExpired()`).
- `AuthProvider.sessionCanExpire` (default true; LocalDevAuthProvider false, its token is always refused).
- RootView presents `SessionExpiredSheet` over MainView: Apple button (same AppleSignInViewModel as Welcome), "Not now"
  (pauses 15 min; the next refusal after that brings it back). Signing in clears it; a different Apple ID meets D-B.
- Tests: SessionServiceTests.expiry / noExpiry, URLSessionCallableClientTests.rejectedTokenReported.
- ASSUMPTION-7: the inline "sign in again" error texts stay as they are; the sheet is the action they point to.

## ENTRY-ACCOUNT-07 · sign-out unregisters the push token first
- `OutboundQueue.performNow(_:timeout:)` sends one write directly (race with a timeout). `PushService.unregisterBeforeSignOut(userID:)`
  uses it with 4 s and forgets the token on success. RootViewModel takes `beforeSignOut` (RootView passes the push
  call) and runs it while the session still exists. The queued fallback in `clearForSignOut` stays.
- Tests: PushServiceTests.unregisterBeforeSignOut, RootViewModelTests.signOutUnregistersFirst.
- COORDINATOR (backend): registerDevice should remove the same FCM token from other uids (audit 07 server part), so a (done in wave 5, w5-jserver 9624cc3b)
  sign-out that happened offline, or the D-B erase, cannot keep the old account's pushes coming.

## ENTRY-ACCOUNT-04 + 14 + D-C · honest copy and a recovery-key reminder
- Rewrote every app string that claimed an iCloud copy (values only, keys kept): privacy.where.icloud(+subtitle) now
  "Not in iCloud / your export and your 12 words are your backup", more.signOut.confirmMessage,
  account.delete.offer.message, account.delete.done.server, help.topic.whereData.answer, help.topic.recoveryKey.answer,
  recoveryKey.subtitle, recoveryKey.done.message, noShowPolicy.footer, catalog.sample.footer (in their own batches,
  s10-account, s3-shell, s5-booking, s1-design-system). VaultService.live's cloudKitContainerID path is untouched.
  No onboarding string claimed iCloud.
- Home reminder: `HomeRecoveryKeyCard` + pure `RecoveryKeyReminder` (Models/Vault) + RecoveryKeyService
  `showsReminder(clientCount:)` / `snoozeReminder()` (DefaultsKey.recoveryKeyReminderSnoozedUntil, cleared with the account).
- Tests: RecoveryKeyReminderTests, RecoveryKeyServiceTests.reminder.
- ASSUMPTION-8: the card appears from the first client and "Later" snoozes 7 days; only "I saved it" on the Recovery key
  screen ends it.
- COORDINATOR: docs (D2, docs/06 §4.3, legal texts if any) still describe a CloudKit copy; I did not edit docs/ or legal/.

## Theme T1 · every notification tap opens its item (ENTRY-ACCOUNT-01, HOME-INBOX-01, CROSS-SYSTEM-02, RECORDS-TREATMENT-10)
- Models/Notifications/NotificationRoute: pure route from a payload. Server: kind/id/event (booking+event "request" ->
  bookingRequest; other booking events, bookingLate, bookingConfirmed -> booking(id); rescheduleRequest(bookingID);
  waitlist; mailbox -> alerts). Local: `local` + `id` (nextVisit -> appointment; birthday -> followUps(.birthdays);
  dailySummary -> calendarToday; remindersReady -> followUps(.reminders); recordsToWrite -> recordsOwed (Alerts);
  healthForm -> client).
- Payloads: PlannedNotification.targetID/userInfo (UserNotificationScheduler sets content.userInfo), NotificationPlanner
  sets targetID for nextVisit; ImmediateNotifying got a userInfo overload (default drops it) used by MailboxService's
  "Health form received" (client id).
- Managers/Push/NotificationTapService (singleton for AppDelegate): keeps the tapped route; AppDelegate no longer turns
  a local tap into a mailbox sync. MainView (exists only signed-in and unlocked) takes it in `.task(id:)` (waits up to
  2 s for the digest), so cold-start and locked taps are delivered after unlock. Cleared at sign-out (RootView).
- Screens/Main/Support/NotificationDestination: route + Lookup (pending request ids, reschedule bookingId->id, visits
  by bookingID) -> tab + one screen. MainNavigation now has homePath/clientsPath/calendarPath/alertsPath
  (NavigationPath) and `open(_:)`; MainView binds the stacks; ClientsTabView's path lives in MainNavigation.
- HOW TO ADD A ROUTE: case in NotificationRoute (+ parsing), case in NotificationDestination.resolve; a screen the tab
  can already push needs nothing else.
- Tests: NotificationRouteTests, NotificationDestinationTests.
- ASSUMPTION-9: a booking not yet on the iPhone when tapped opens Alerts (the sync the push started brings it there);
  the daily summary opens the Calendar tab at its root (CalendarView keeps its own day); birthdays open the follow-up
  queue on Birthdays (one notification can cover several clients).
- Not done: no UI test drives a real notification tap (XCUITest cannot tap a local notification reliably); the routing
  is covered by unit tests.

## UI tests (coordinator request)
- OtherWorkspaceUITests (D-B: Locked -> Can't open it? -> sign out -> Apple stub = another account -> blocked -> erase
  -> onboarding), LockUITests.testCantOpenItSignsOutAndTheSameAccountGetsBackIn, SessionExpiredUITests,
  NotificationTapUITests. New DEBUG launch arguments: -uiNotificationTap <kind>, -uiSessionExpired
  (SupportFiles/SessionUITestSeeding). UISmoke uses skippedTests, so the new classes are in it with no plan edit.
- Bug found by the OtherWorkspace UI test and fixed: a lock left from the previous session (sign-out from Locked) put
  the next professional's onboarding behind Locked, since the lock now wins over the setup. `AppLockService.clearForSignOut`
  runs in RootViewModel.signOut; RootViewModelTests.signOutFromLockedThenNewSetup.
- UI runs: HomeUITests, AccountUITests, LockUITests, OnboardingUITests, InterfaceLanguageUITests, MoreUITests: all
  passed except AccountUITests.testPlanScreenAndPaywall (paywall did not show after the 11th client) and
  MoreUITests.testManagingTagsAndRecordFields (expects "7 fields on", the app shows 8). Neither touches code of this
  slice as far as I can tell; NOT verified on the base commit (coordinator: please check on flow-completeness).

## Final state (2026-11-25)
- Fast: passed (whole plan). check-warnings: zero warnings (simulator, device, Release, test targets).
- New UI tests: all 4 classes pass (OtherWorkspace after the lock fix).
- Left: per-user seed accounts (ASSUMPTION-3), backend de-dup of FCM tokens across uids (07), docs/legal CloudKit
  wording (04), the two UI failures above to check on base.
