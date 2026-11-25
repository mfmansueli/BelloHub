# flow-lighter

Slice: make Bello Hub lighter to use without weakening the protection. Branch `flow/lighter` (from flow-completeness).

## Progress

- [-] 1. Client form: dropped by the owner (2026-11-25), reverted
- [x] 2. Lock: 5 min grace, no lock during setup
- [x] 3. Recovery key off the everyday path (owner decision 2026-11-25, replaces the "one gentle reminder" task)
- [ ] 4. Three failing UI tests
- [ ] 5. Inventory of confirmationDialog / alert

## 1. Client form (reverted)

- Done in c498a25 (one entry per field, "Will be saved as" footnote), then the owner corrected (2026-11-25): KEEP the
  confirm phone / confirm email double entry, it makes sure she typed the client's contact correctly. Reverted
  completely in the next commit (code, tests, UI tests, strings, catalog); the branch has the double entry exactly as on
  flow-completeness.

## 2. Lock

- `LockPolicy.defaultGraceSeconds` 60 -> 300. A stored choice is kept (`normalizedGrace` only replaces unknown values).
- Root cause of the lock during onboarding: `AppLockService.sceneDidLeave/sceneDidReturn` ran in every stage, so being
  away longer than the grace period during setup called `keyManager.lock()` (keys cleared). Now RootView sends the scene
  changes through `RootViewModel.sceneDidLeave/sceneDidReturn`, and `sceneDidLeave` starts the grace period only for a
  set-up workspace. During setup the keys are never cleared by time.
- RootGate kept as is (lock wins over onboarding): during setup a lock can now only come from a missing key with data
  (`requireRestore`) or a Keychain error (`lockNow`), both of which need Locked. be44c23 kept (`clearForSignOut` on
  sign-out); RootViewModelTests.signOutFromLockedThenNewSetup still passes.
- Face ID still starts by itself on Locked (unchanged).
- Tests: AppLockServiceTests.graceSetting (default 300, stored 60 and 0 kept), .defaultGraceIsFiveMinutes;
  RootViewModelTests.noLockDuringSetup, .lockAfterSetup; RootGateTests wording. Fast: 2652 passed. UI: LockUITests,
  OnboardingUITests, OtherWorkspaceUITests: 11 passed.
- Docs: docs/06 section 4.4 (grace options, default, no time lock during setup).

## 3. Recovery key off the everyday path (D61)

Owner decision relayed by the coordinator (2026-11-25) replaced the "one gentle reminder" version of this task.
- Removed: `HomeRecoveryKeyCard`, `RecoveryKeyReminder` (+ tests), `RecoveryKeyStatus`, the More "key not saved"
  subtitle, Privacy's "Not saved yet / Saved on" line (`PrivacySummary.recoveryLine`), the "I saved it" switch and button
  and the done notice of 7.9 (`RecoveryKeyViewModel.confirmSaved`), `RecoveryKeyService.status/markSaved/showsReminder/
  snoozeReminder` and its `defaults`/`now` parameters, `DefaultsKey.recoveryKeySavedAt` and
  `recoveryKeyReminderSnoozedUntil` (also out of `clearedOnAccountDeletion`; an old install keeps a harmless stale
  date in UserDefaults; the app is not released yet).
- No automatic prompt after the first record existed in the code (searched): nothing to remove.
- Privacy: new last-but-one section "Advanced" with the neutral row "Backup key (optional)" / "Only needed if iCloud
  Keychain is off or you change Apple ID" (identifier unchanged: `privacy.recoveryKeyRow`). PrivacyViewModel no longer
  takes RecoveryKeyService.
- 7.9 screen: title "Backup key", intro "You don't need to do anything...", reveal behind Face ID, Save to Files, Print,
  "When you need it". Kept the reveal (Face ID every time) and the restore sheet.
- Locked with `keyMissing`: Unlock stays the main action (it reads the Keychain again); the note now says the key usually
  arrives on its own; "Use my 12-word backup key" moved below it as a tertiary button.
- Docs: D61 in docs/02-DECISIONS.md; docs/06 §4.2 (the "prompt once / persistent hint" rule replaced), §4.3 table (also
  fixed "records arrive with CloudKit": they come with the iPhone backup, no CloudKit copy yet), threat table; DESIGN.md
  (7.7, 7.9, inventory, navigation tree, states; Home card row removed).
- Strings for the copywriter (all twelve authored localizations drafted; es-419/en-GB derived). "Recovery key" is now
  "Backup key" everywhere she reads it (pt-BR chave de backup, pt-PT chave de reserva, es-MX clave de respaldo, es clave
  de reserva, it chiave di backup, fr clé de secours, de Backup-Schlüssel, tr yedek anahtar, id kunci cadangan, hi बैकअप
  कुंजी, ar المفتاح الاحتياطي). Arabic drafts use neutral address where the old text was feminine.
  - New (Config/Locale/strings/flow-lighter.json): privacy.section.advanced, privacy.recoveryKey.subtitle.
  - Changed values: privacy.recoveryKey, privacy.where.icloud.subtitle, recoveryKey.title, recoveryKey.subtitle,
    recoveryKey.words.revealedNote, recoveryKey.print.subtitle, recoveryKey.why.title, recoveryKey.why.message,
    recoveryKey.reason, recoveryKey.file.heading, recoveryKey.file.warning, help.topic.recoveryKey.question,
    help.topic.recoveryKey.answer, help.topic.whereData.answer, locked.error.keyMissing.message, locked.noWords,
    locked.restoreKey, restoreKey.subtitle, restoreKey.field.
  - Removed (--prune): home.recoveryKey.title/.message/.action/.later, more.row.privacy.keyNotSaved,
    privacy.recoveryKey.notSaved, privacy.recoveryKey.savedOn, recoveryKey.confirm.title/.subtitle/.action,
    recoveryKey.done.title/.message.
- Tests: RecoveryKeyServiceTests and RecoveryKeyViewModelTests updated (no status), PrivacyViewModelTests (no recovery
  line), AccountServiceTests; UI: AccountUITests.testTheBackupKeyIsOptionalAndRevealsBehindFaceID (replaces
  testRevealingAndConfirmingTheRecoveryKey), AccountAuditUITests and LocalizationScreenshotUITests scroll to the row.
