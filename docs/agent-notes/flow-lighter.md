# flow-lighter

Slice: make Bello Hub lighter to use without weakening the protection. Branch `flow/lighter` (from flow-completeness).

## Progress

- [-] 1. Client form: dropped by the owner (2026-11-25), reverted
- [x] 2. Lock: 5 min grace, no lock during setup
- [x] 3. Recovery key off the everyday path (owner decision 2026-11-25, replaces the "one gentle reminder" task)
- [x] 4. Three failing UI tests
- [x] 5. Inventory of confirmationDialog / alert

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

## 4. The three UI tests that failed on flow-completeness

- HomeUITests.testRecordsToFollowUpAndRegisterVisitOpenTheVisitForm: **app bug**. Register visit did nothing even
  without the visit form before it (diagnosed with a throwaway UI test: the sheet never presented). The Home hero card
  (`HeroCard` -> `HeroSurface`) offsets its rose glow about 80 pt past the card's top edge; `.clipShape` clips the
  drawing but not hit testing, so the invisible glow took the taps on the lower part of the "Register visit" button
  sitting just above the card (the button's centre was inside it). Fix: `HeroSurface(...).allowsHitTesting(false)`
  in DesignSystem/Components/HeroCard.swift (the surface is decoration). The same applies to any hero card on another
  screen. Not unit-testable (hit testing); covered by the HomeUITests test, now passing.
- AccountUITests.testPlanScreenAndPaywall: **stale test**. It typed only a name; since 33d22d4 (owner, 2026-10-13) a
  new client needs phone and e-mail, each confirmed, so Save stopped at validation and never reached the registration
  gate. The test now fills both with their confirmations; the paywall appears on the 11th client as designed.
- MoreUITests.testManagingTagsAndRecordFields: **stale test**. 10eb672 (visit form specialized by niche) changed the
  esthetician catalog to eight fields, all on (it was seven of eight). Expectations now "8 fields on" at the start and
  "7 fields on" at the end (two switched off, one of her own added).
- Run: those three plus all of HomeUITests: 9 passed.

## 5. Inventory: every confirmationDialog and .alert in BelloHub/Screens (no code changed)

33 call sites: 22 confirmation dialogs (8 more screens go through the shared `deletionDialog`) and 11 alerts.
KEEP = guards something irreversible (or is not a guard at all); CANDIDATE = could become an undo, an inline notice,
or disappear. The deep review decides.

### Confirmation dialogs

| # | Where | What it guards | Verdict |
|---|---|---|---|
| 1 | Account/AccountContentView (`more.signOut.confirm*`) | Sign out | CANDIDATE: data stays on the iPhone and she signs back in with Apple; could disappear |
| 2 | Appointments/AppointmentContentView (`appointment.register.*`) | After completing a visit: write the record now or later | CANDIDATE: not a guard, a next-step prompt; could be an inline "Write the record" action |
| 3 | Appointments/BeforeYouStart/BeforeYouStartContentView (same keys) | Same prompt from Before you start | CANDIDATE: same as 2 |
| 4 | Appointments/NoShow/NoShowHistoryContentView (`noShowHistory.reset.*`) | Reset the client's no-show count | CANDIDATE: undo (keep the old count for a few seconds) |
| 5 | BookingSettings/BookingSettingsContentView (`publish.stop.*`) | Take the booking page offline | KEEP for now: clients lose the page at once; republishing restores it, so an undo is possible |
| 6 | BookingSettings/Workplace/WorkplaceView (`workplace.remove.*`) | Remove the work address | CANDIDATE: undo |
| 7 | Calendar/CalendarContentView (`calendar.block.remove.*`) | Remove a time block | CANDIDATE: undo (re-creatable) |
| 8 | Clients/Form/ClientDeleteDataRow (`clientEdit.deleteData.*`) | Delete all of a client's data (records, photos) | KEEP: irreversible, clinical data |
| 9 | Clients/Form/ClientEditView, archive (`clientEdit.archive.*`) | Archive a client | CANDIDATE: undo; archived clients can be restored |
| 10 | Clients/Form/ClientEditView, discard (`clientForm.discard.*`) | Leave the edit with unsaved changes | KEEP (protects typing); could become autosave later |
| 11 | Clients/Form/ClientMergeSheet (`clientMerge.confirm`) | Merge two client profiles | KEEP: irreversible |
| 12 | Clients/Form/NewClientView (`clientForm.discard.*`) | Leave the new-client form with typing in it | KEEP (protects typing) |
| 13 | Clients/Knowledge/ClientKnowledgeView (`clientForm.discard.*`) | Leave Client knowledge with unsaved changes | KEEP (protects typing); could autosave |
| 14 | Health/Sheets/ConsentRecordSheet (`consent.delete*`) | Delete a consent/health-form record and its document | KEEP: sealed document, irreversible |
| 15 | Locked/LockedView (`locked.help.*`) | "Can't open it?": write to support or sign out | KEEP: a menu, not a guard |
| 16 | OtherWorkspace/OtherWorkspaceView (`otherWorkspace.erase.*`) | Erase another Apple ID's workspace from this iPhone | KEEP: irreversible |
| 17 | QuickReplies/Sheets/QuickReplyEditorSheet (`quickReplies.editor.delete*`) | Delete a quick reply | CANDIDATE: undo |
| 18 | Records/Visit/VisitDetailContentView (`visitDetail.linkBooking.*`) | Pick which booking a record belongs to | KEEP: a picker, not a guard |
| 19 | RecordTemplate/Sheets/FieldDeletionDialog (`fieldEditor.delete.*`) | Delete one of her own record fields | KEEP: records written with it lose the field's place (check what happens to stored values before changing) |
| 20 | Shared/Confirmation/DeletionDialog (generic, used by 8 screens below) | Delete an item by name | per call site |
| 20a-b | Services/ServicesContentView, Services/Sheets/ServiceEditorSheet (`services.delete.*`) | Delete a service | CANDIDATE: undo; bookings keep their own snapshot |
| 20c-d | Services/AddOns/AddOnsContentView, AddOns/Sheets/AddOnEditorSheet (`addOns.delete.*`) | Delete an add-on | CANDIDATE: undo |
| 20e-f | Products/ProductsContentView, Products/Sheets/ProductEditorSheet (`products.delete.*`) | Delete a product (records keep their own words) | CANDIDATE: undo |
| 20g-h | Credentials/CredentialsContentView, Credentials/Sheets/CredentialEditorSheet (`credentials.delete.*`) | Delete a credential (and its photo) | KEEP or undo: the certificate photo is gone for good |
| 21 | Tags/Sheets/TagDeletionDialog (`tags.delete.*`) | Delete a tag (removed from every client) | KEEP: the clients' assignments cannot be rebuilt; an undo would have to restore them |
| 22 | Treatment/TreatmentFlowHost (`visitForm.leave.*`) | Leaving a visit form with a draft: keep, delete or stay | CANDIDATE: keep the draft silently (it is already saved) and offer Delete on the draft itself |

### Alerts

| # | Where | What it is | Verdict |
|---|---|---|---|
| 1 | Appointments/AppointmentContentView (`appointment.error.actionTitle`) | An action on the visit failed | CANDIDATE: inline ErrorNotice |
| 2 | Calendar/CalendarContentView (`calendar.block.remove.failed`) | Removing a block failed | CANDIDATE: inline notice |
| 3 | Clients/Form/ClientDeleteDataRow (`clientEdit.deleteData.error`) | Deleting her data failed | KEEP: she must know the data is still there |
| 4 | Clients/Form/ClientEditView (`clientForm.error.title`) | Saving the client failed | CANDIDATE: inline ErrorNotice |
| 5 | Clients/Form/ClientMergeSheet (`clientForm.error.title`) | Merge failed, nothing changed | CANDIDATE: inline notice |
| 6 | Clients/Form/ClientTagPicker (`onb.tags.newTitle`) | Text input for a new tag | KEEP: input, not a guard (could be an inline field) |
| 7 | Clients/Form/NewClientView (`clientForm.error.title`) | Saving the new client failed | CANDIDATE: inline ErrorNotice |
| 8 | Clients/Knowledge/ClientKnowledgeView (`clientForm.error.title`) | Saving Client knowledge failed | CANDIDATE: inline notice |
| 9 | Clients/Profile/ClientProfileView (`clientProfile.call.failed*`) | The phone could not start a call | CANDIDATE: inline notice |
| 10 | Personalization/PersonalizationView (`personalization.rename*`) | Text input to rename a word | KEEP: input, not a guard |
| 11 | Personalization/PersonalizationView (`personalization.error.title`) | Saving the wording failed | CANDIDATE: inline notice |

Not counted: the account deletion sheet (Account), the paywall sheet, the restore sheet on Locked (sheets, not dialogs).

## Final checks (2026-11-25)

- scripts/check-warnings.sh: zero warnings on simulator, device, Release and the test targets.
- scripts/test.sh fast: Result: Passed: 2644 passed, 0 failed, 0 skipped, 0 expected failures in 116 s
- UI: AccountUITests.testPlanScreenAndPaywall, MoreUITests.testManagingTagsAndRecordFields and all of HomeUITests: 9 passed.
