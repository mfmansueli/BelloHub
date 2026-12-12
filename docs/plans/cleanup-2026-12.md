# Cleanup plan, December 2026

Review only. Nothing in the code was changed. Written 2026-12-07 on `plan/cleanup` (tip `ed6ee1f3c`, the merge of flow/forms).
The owner authorizes the cleanup day on Wednesday. This file is the work list for that day.

**Status 2026-12-12 (W7b, feat/w7b):** re-run on the post-canvas tree with Periphery 3.8 (with and without tests) and a
full catalog scan. Done: A2 (154 keys), A4, A5, A6 (the "unused" half; the assign-only half stays, see the W7b report),
A7 in part (waitlist matcher, the app's cancellation decision, price totals, FittingGrid, FieldAnswerRules' editing
copy), A9 (22 types split). Not done here: A7's remaining list, A8 (test helpers), A10 (efficiency), and anything under
W6's files until W6 merges.

**Status 2026-12-12 (W7c, feat/w7c):** Periphery 3.8 re-run on the W7b index (with and without tests), every item
checked with `rg`. Done: A7 rest (about 90 members: motion helpers, service and repository halves, model rules,
FormImportRules' line rule and FormImportWords, the knowledge list leftovers, AddChoicesSheet's flat init, the health
form's `/m/<token>/form` link chain), A8 (21 helpers), A10 (gates side by side in test.sh, 140 s to 76 s; one date
formatter per export), the CustomFormRules limits enforced (`cappingWords`), the three signer-line keys pruned.
Kept on purpose (C): test seams (`init(repository:)`, `stopListening`, `settle`, `setFails…`, the async halves
of button actions, `changesSettled`), contrast and WCAG oracles (`HeroPalette.worstGlow`,
`WelcomeLoopPalette.lightestSkin`, `MistPalette.coverage`, `UnreadPulse.totalDuration` with
`Motion.ambientInformationBudget`, `WelcomeLoopTrack.isSeamless`, `VaultFileProtection.isProtected`,
`PhoneCallingCodes.metadataVersion`), B4 AI code, `KeyRotationPlan` (step-6 devices and keys canvas),
`SyncStatusService.setOffline` (nothing reports the network yet: wiring it is a feature, not cleanup),
`BookingReadiness.canGoOnline` (its test proves it agrees with the publish blocker), `ComponentSnapshot.knownIssue`.
Left for the owning lanes (each needs a screen or a model change): the rest of the appendix list (view-model
conveniences such as `toggleAddOn`, `dismissShare`, `ShareLinkViewModel.checkAddress`, `RecordTemplateViewModel`
field helpers, `SavedWordsViewModel` lookups), `ProfessionalProfile.vocabulary` (`VocabularyTerm`, never filled),
`ConsentCopyViewModel.printer` (`DocumentPrinting` is never called), A10's catalog cache and per-call formatters
(Swift 6 isolation needs a build to verify), and the server cold-start check.

## How the review was done

- **Swift dead code:** Periphery 3.8 read the index store of today's flow/forms build (same tree as this branch).
  No build was run. Three scans: with the test targets, without them (finds code only tests keep alive), and without
  keeping previews (finds code only previews keep alive: 1 item). Every item below was then checked with `rg`.
  Periphery is wrong about one pattern: a private `@State` used only through `$binding` (DisclosureGroup) is
  reported unused. Those 10 items were dropped: `name` (CatalogComponentsSection.swift), `isOpen` (HabitsCard.swift), `isExpanded` (FormImportLeftOutSection.swift), `agendaSheet` (BookingRequestContentView.swift), `isExpanded` (VisitChangeHistoryCard.swift), `showsLeftBehind` (SendQueueContentView.swift), `categories` (ServiceEditorSheet.swift), `isExpanded` (ServiceTimingSection.swift), `showsMore` (TagEditorSheet.swift), `deleteRequest` (TreatmentFlowHost.swift).
- **Strings:** every key of `Localizable.xcstrings` (4,495) searched as a literal in the app, then by its dynamic
  prefix (`help.topic.\(id)`, `regionPhrase.\(code)`), then in the server (push `loc-key`), tests and scripts.
- **Web and server:** `tsc --noEmit --noUnusedLocals --noUnusedParameters` (clean on both), an export-use scan over
  `web/src` and `firebase/functions/src`, every exported function checked against the app and the web.
- **Architecture:** file length, top-level types per file, `ObservableObject`/Combine, `nonisolated(unsafe)`,
  singletons, SDK and framework imports by layer, services built in Screens, loose `UserDefaults` keys.
- **Process:** every `scripts/check-*.sh` run and timed (all pass, about 20 s in a row), SwiftLint (clean),
  test plans and the durations baseline read.

## Summary

The code is in good shape. No file passes 400 lines (only the generated BIP-39 word list). No `ObservableObject`,
`@Published` or Combine. No `nonisolated(unsafe)`. Firebase is imported only in three Managers files. SwiftLint and
both TypeScript projects are clean. Every `DefaultsKey` case is read. Every web i18n key is used.
What is left is the residue of fast redesigns: functions and strings the new screens no longer call.

| Area | A (apply) | B (owner) | C (keep) | Verify inside A |
|---|---|---|---|---|
| iOS app: dead types and files | 8 files + 3 tokens/structs | 0 | 0 | 1 (`Palette.systemBlue`) |
| iOS app: dead members and wrappers | 84 members | 0 | 0 | 4 |
| iOS app: unused view locals and stored values | 18 + 29 | 0 | 0 | 29 |
| iOS app: production code only tests call | 172 (verify each) | 0 | 28 test seams | 172 |
| iOS app: unused parameters | 0 | 0 | 31 | 0 |
| iOS app: product questions | 0 | 2 (form limits, AI scaffolding) | 0 | 0 |
| Strings (app catalog) | 31 keys (434 texts) | 0 | 50 dynamic or server keys | 3 |
| Bundled legal texts | 112 old-version files (about 1.4 MB) | 0 | every version in legal/ | 0 |
| Architecture (one type per file) | 17 app + 20 test files | 0 | private helper types | 0 |
| Efficiency | 4 | 0 | 1 | 2 |
| Test targets | 35 unused helpers | 0 | 4 waits that prove "nothing happens" | 0 |
| Web (web/) | 9 dead exports | 0 | portal routes (D62) | 14 test-only exports |
| Server (firebase/) | 5 dead helpers | 2 (portal, D59 functions) | 5 | 0 |
| Scripts, plans, docs, repo | 1 (AGENTS.md) | 1 (handoff files) | 6 | 0 |
| **Total** | **13 commits (A1-A13)** | **5 questions** | **see C list** | |

## A list: safe and invisible, applied in this order

Rules for the day: one worktree, one commit per block, `scripts/test.sh fast` after each Swift commit (commit first,
then test, fix in a follow-up commit). Before deleting any symbol, `rg -w <name>` again over BelloHub, both test
targets, scripts, web and firebase. Items marked **verify** go only if that check is clean; if not, they move to C.

### A1. AGENTS.md matches CLAUDE.md (10 min)
- **What:** `AGENTS.md` is an old copy of `CLAUDE.md` (last synced 2026-11-27). It lacks the component-snapshot rule
  (section 6) and the whole "Disk space" section (section 7). Copy CLAUDE.md over it.
- **Why safe:** documentation only. Agents that read AGENTS.md get today's rules.
- **Proof:** `diff AGENTS.md CLAUDE.md` is empty.

### A2. Dead strings out of the catalog (45 min)
- **What:** 31 keys no code names, in 14 batch files. Remove their rows from `Config/Locale/strings/*.json`, then
  `scripts/merge-strings.py --prune`. No batch file becomes empty.
  - Alerts: `alerts.reachOut.message`, `alerts.section.reachOut` (routine-a, s6-home).
  - Documents and consents: `clientRecord.documents.add.consent.detail`, `clientRecord.documents.add.patchTest.detail`,
    `clientRecord.documents.waiting`, `consent.document.addFile`, `consent.document.addPhoto`, `consent.document.hint`,
    `consent.document.scan`, `consent.title.new`, `consent.title.newForm`, `health.consent.add`, `health.minor.title`.
  - Forms: `formBuilder.questions.count`, `formBuilder.section.questions`, `formBuilder.useTemplate`,
    `formSend.create.detail`, `formSend.create.title`, `forms.create`, `forms.empty.message`, `forms.empty.title`,
    `forms.template.use`.
  - Services: `services.badge.aftercare`, `services.badge.contraindications`, `services.badge.followUp`,
    `services.badge.patchTest`, `services.badge.photos`, `services.link.categories.subtitle`, `services.section.yours`.
  - Other: `tags.row.count`, `visitForm.required`.
- **Verify (3 keys used outside the app code):** `health.minor.title` is sample text in
  `BelloHubTests/DesignSystem/InlineNoticeSnapshotTests.swift:26` (point it at a live key).
  `tags.row.count` is the plural fixture of `scripts/import-strings.py` self-test (lines 123, 131: pick another live
  plural). `visitForm.required` is in `scripts/check-strings.py` SAME_WORDS (line 429) and
  `Config/Locale/overrides/en-GB.json:53` (drop both entries).
- **Why safe:** a key no code reads is never shown. The copywriter is not needed: no visible text changes.
- **Proof:** `check-strings.sh --self-test` and `--final`, `import-strings.sh --self-test`,
  `check-localization-sources.sh`, `derive-locales.py --check`, Fast (the catalog-completeness tests).

### A3. Bundle only the newest legal text (40 min)
- **What:** `BelloHub/Resources/Legal/` holds 141 files: five versions (2026-10, 2026-10-2, 2026-11, 2026-12,
  2026-12-2) of the terms and of the privacy policy in 14 localizations. `BundleLegalNoticeLibrary` only has
  `latest(_:localization:)`: it reads the newest and nothing else. 112 files (about 1.4 MB of the app) are never read.
  Change `scripts/sync-legal-resources.py` to copy only the newest version per document and localization (and
  `--check` to expect exactly that), run it, commit.
- **Why safe:** the screen shows the same file as today. `legal/` keeps every version (that is the history, C).
- **Proof:** `check-legal-resources.sh`, `check-legal-status.sh`, `LegalNoticeTests`, `LegalTextValuesTests`,
  `PrivacyViewModelTests` (they read the real bundle), Fast. Docs: update the bundled-texts count in
  `docs/13-TESTING-QUALITY.md` (it says 56).

### A4. Dead types and files in the app (40 min)
- `Models/Client/ClientSensitiveFields.swift`, `Models/Client/HealthFormSensitiveFields.swift`,
  `Models/Record/IncidentSensitiveFields.swift`, `Models/Record/RecordCorrectionSensitiveFields.swift`,
  `Models/Record/TreatmentRecordSensitiveFields.swift`: written in S2 (2026-10-08) as "the part sealed by the
  repository"; `git log -S"SensitiveFields("` shows no caller ever. The vault seals fields another way. They mislead
  a privacy reader. Also fix the doc comment in `Screens/Clients/Support/KnowledgeSection.swift:9` that names one.
- `Screens/Forms/Components/FormTemplateMenuItems.swift`: the template menu of 2026-12-03, replaced by the template
  strip and NewFormSheet. No caller.
- `DesignSystem/Styles/View+CardEndTextButtons.swift` and `DesignSystem/Styles/View+HeroRaised.swift`: no caller since
  the hero (D186) and client-card changes. Remove their rows from DESIGN.md (lines about `.heroRaised` and
  `.textButtonsAtCardEnd()`).
- Tokens with no reader: `Typography.tabLabel`, `Typography.displayTracking` (DESIGN.md table row too).
- `Managers/Booking/RemoteBookingRepository.swift`: private struct `Acknowledged`.
- `Managers/Business/RecordPhotosUITestSeeding.swift`: `newestSessionID` (DEBUG seeding, no test reads it).
- **Verify:** `Palette.systemBlue`: no app reader (the tests use UIKit's own `.systemBlue`). Check
  `AccentColorTests` and the App.xcconfig comment first; if the accent-colour test pins it, keep it.
- **Why safe:** nothing calls them; the compiler proves it.
- **Proof:** build, Fast, `check-warnings.sh` at the end of the day.

### A5. Dead members and superseded wrappers (1 h 30)
84 members no code calls (Periphery with the test targets, then `rg`). Main groups:
- **Replaced by a newer path:** `TreatmentFlowViewModel+Review`: `accept`, `drop`, `edit(_:to:)`, `acceptAll`,
  `reopen`, `pendingCount` (the review cards use `setUse` since VISIT-1, 2026-11-30). `PublishingService.goOnline()`
  (screens call `goOnlineAsync`; update the two doc comments that name it).
- **The unused half of a "button / async" pair:** `PersonalizationViewModel.load/add/move/archive/restore/delete`,
  `EditAppointmentViewModel.load/toggleAddOn`, `AISettingsViewModel.load`, `BookingRequestViewModel.load`,
  `ConsentEditorViewModel.save`, `ServicesViewModel.move(from:to:)`, `PlanViewModel.dismissNotice`,
  `BlockTimeViewModel.dismissSaveError`, `RescheduleViewModel.dismissSaveError`, `AccountService.dismissError`.
- **Protocol members no one calls** (remove from the protocol, the real type and the fakes): `SavedOptionStoring.names(in:)`,
  `SavedOptionStoring.add(_:to:)`, `OptionRepository.save(_:)` (+ InMemory and SwiftData conformers),
  `PhoneParsing.versions()` (JSPhoneEngine keeps its own for `prepare()`).
- **Verify (look at the feature first):** `AppointmentService.reportLate` (+ `AppointmentTransitions.late`, test-only):
  "Running late" now sends a message; confirm nothing should mark the visit. `MailboxService.markImportsSeen` and
  `AlertsViewModel.markImportsSeen`: confirm the "seen" state of imported forms is set another way.
- Full list (each re-checked with `rg` before deletion):

- `DesignSystem/Tokens/Palette.swift`: `systemBlue`
- `DesignSystem/Tokens/Typography.swift`: `tabLabel`, `displayTracking`
- `Managers/Account/AccountService.swift`: `dismissError()`
- `Managers/Agenda/AppointmentService.swift`: `reportLate(id:byMinutes:now:)`
- `Managers/Booking/PublishingService.swift`: `goOnline()`
- `Managers/Booking/RemoteBookingRepository.swift`: `Acknowledged`
- `Managers/Business/RecordPhotosUITestSeeding.swift`: `newestSessionID`
- `Managers/Forms/FormsService.swift`: `template(_:localization:)`
- `Managers/Mailbox/MailboxService.swift`: `markImportsSeen()`
- `Managers/Options/SavedOptionStoring.swift`: `names(in:)`, `add(_:to:)`
- `Managers/Persistence/InMemoryClientRecordRepository+Options.swift`: `save(_:)`
- `Managers/Persistence/OptionRepository.swift`: `save(_:)`
- `Managers/Subscription/UITestSubscriptionProvider.swift`: `init(hasPlan:products:locale:)`
- `Managers/Vault/VaultKeyHolder.swift`: `isUnlocked`
- `Models/Agenda/AppointmentRecords.swift`: `empty`
- `Models/Agenda/PreVisitChecklist.swift`: `consentSignedAt`
- `Models/Client/ClientImportResult.swift`: `total`
- `Models/FollowUps/RecordPending.swift`: `unwrittenCount`
- `Models/Forms/CustomFormRules.swift`: `detailsLimit`, `questionLimit`, `optionLimit`, `indicatorNameLimit`, `rangeNameLimit`, `rangeNoteLimit`
- `Models/Forms/FormRequestRules.swift`: `maxPhotoSide`
- `Models/Health/ContraindicationStatus.swift`: `hasWarnings`
- `Models/Phone/PhoneParsing.swift`: `versions()`
- `Models/Professions/SuggestedField.swift`: `init(key:name:on:tags:)`
- `Models/Record/ClientTimeline.swift`: `linesAfterLastVisit`
- `Models/Record/ConsentSignature.swift`: `maxSelfieSide`
- `Models/SendQueue/SendQueue.swift`: `item(_:)`
- `Screens/AISettings/AISettingsViewModel.swift`: `load()`
- `Screens/Alerts/AlertsViewModel.swift`: `calendar`, `markImportsSeen()`
- `Screens/Appointments/AppointmentViewModel.swift`: `thumbnail(for:)`, `stopListening()`
- `Screens/Appointments/Edit/EditAppointmentViewModel.swift`: `load()`, `toggleAddOn(_:)`
- `Screens/Appointments/NoShow/NoShowMarkViewModel.swift`: `reachesLimit`
- `Screens/BookingSettings/BookingSettingsViewModel.swift`: `locationSummary`, `hasCompleteWorkplace`, `showsSkeleton`
- `Screens/BookingSettings/ShareLink/ShareLinkViewModel.swift`: `useSuggestion(_:)`
- `Screens/Calendar/BlockTime/BlockTimeViewModel.swift`: `dismissSaveError()`
- `Screens/Calendar/CalendarViewModel.swift`: `appointment(id:)`
- `Screens/Calendar/Reschedule/RescheduleViewModel.swift`: `dismissSaveError()`
- `Screens/Clients/Form/ClientMergeViewModel.swift`: `tagsByID`
- `Screens/Clients/Profile/ClientProfileViewModel.swift`: `continueRequest(for:)`
- `Screens/Clients/Support/KnowledgeSection+Title.swift`: `newTitle`
- `Screens/Clients/Support/ToastService+ClientForm.swift`: `showOnReturn(_:action:)`
- `Screens/Forms/Builder/FormBuilderViewModel.swift`: `isUsed`
- `Screens/Forms/Consent/ConsentEditorViewModel.swift`: `save()`
- `Screens/Inbox/BookingRequest/BookingRequestViewModel.swift`: `load()`
- `Screens/Personalization/PersonalizationViewModel.swift`: `load()`, `add(_:to:)`, `move(in:from:to:)`, `archive(_:)`, `restore(_:)`, `delete(_:)`
- `Screens/Plan/PlanViewModel.swift`: `dismissNotice()`
- `Screens/Plan/Support/PlanPresentation.swift`: `isActive`
- `Screens/Records/Support/Formatters+Record.swift`: `monthYear(_:)`
- `Screens/SendQueue/OneByOne/SendOneByOneViewModel.swift`: `isFinished`
- `Screens/Services/ServicesViewModel.swift`: `move(from:to:)`
- `Screens/Shared/Avatar/Framing/Support/AvatarFraming.swift`: `canZoomIn`
- `Screens/Shared/Choice/ChoiceRow.swift`: `init(title:value:placeholder:isListRow:)`
- `Screens/Shared/Options/OptionCheckList.swift`: `saving(to:context:sheetTitle:identifier:onChosen:)`, `init(title:options:selection:label:identifier:newOption:)`
- `Screens/Shared/TimeZoneNotice/Support/TimeZoneNoticeText.swift`: `headline`
- `Screens/Treatment/Form/TreatmentOptionEditing.swift`: `hasTemplateOptions`
- `Screens/Treatment/Support/TreatmentDraft.swift`: `setLines(_:for:)`
- `Screens/Treatment/Support/VisitLine.swift`: `written`
- `Screens/Treatment/TreatmentFlowViewModel+Formatting.swift`: `visitSubtitle`
- `Screens/Treatment/TreatmentFlowViewModel+Review.swift`: `pendingCount`, `accept(_:)`, `drop(_:)`, `edit(_:to:)`, `acceptAll()`, `reopen(_:)`
- `Screens/Welcome/Support/WelcomeLoopCaptionMotion.swift`: `Key`
- `Screens/Welcome/Support/WelcomeLoopGeometry.swift`: `mirrored(_:isRightToLeft:)`
- `Screens/Welcome/Support/WelcomeLoopTracks.swift`: `Geometry`

- **Why safe:** no caller; removing a function cannot change what runs.
- **Proof:** build, Fast. For the protocol changes also the fakes' tests in the same run.

### A6. Unused view locals and init values (1 h)
- **Environment reads and computed vars nothing reads** (18): removing them also stops redraws on a change of that
  value (`locale`, `layoutDirection`, `controlSize`, `isOnMist`, `dismiss`, `profile`, `motion`, `policy`).

- `Screens/Account/Sheets/DeleteAccountSheet.swift`: `dismiss`
- `Screens/Alerts/AlertsContentView.swift`: `profile`
- `Screens/Availability/Sheets/ClosingHoursReviewSheet.swift`: `locale`
- `Screens/Calendar/NewAppointment/NewAppointmentClientSection.swift`: `locale`
- `Screens/Calendar/Week/WeekGridView.swift`: `window`
- `Screens/Forms/Builder/FormBuilderAddTiles.swift`: `locale`
- `Screens/Forms/FormsLibraryList.swift`: `locale`
- `Screens/Forms/Import/FormImportReviewView.swift`: `locale`
- `Screens/Forms/Review/Cards/FormAnswersLine.swift`: `locale`
- `Screens/Forms/Review/Cards/FormResultCard.swift`: `locale`
- `Screens/Plan/PlanContentView.swift`: `locale`
- `Screens/Privacy/PrivacyView.swift`: `profile`
- `Screens/Records/Components/BeforeAfterCompareView.swift`: `layoutDirection`
- `Screens/Shared/Options/OptionCheckList.swift`: `controlSize`, `isOnMist`
- `Screens/Shared/PhotoPost/PhotoPostPreview.swift`: `locale`
- `Screens/Treatment/Steps/Camera/CameraOverlayRow.swift`: `motion`
- `Screens/Welcome/Loop/WelcomeLoopScene.swift`: `policy`

- **Verify: values a view or model stores but never reads** (29, Periphery "assign only"). Some are real leftovers
  (a `formatters` or `number` passed to a card and never used, `SetupView.onFinished`, `HomeOfferSection.onOpenBookingPage`,
  `ClientFileViewModel.visits`); some are keys compared as a whole (`HomeSummaryKey`, the discard snapshot in
  `NewAppointmentViewModel+Discard`, `MainView.TapTrigger`) and must stay. Remove only the first kind, and the
  argument at every call site:

- `Screens/Alerts/Support/BookingAttentionAlerts.swift`: `reason`
- `Screens/Appointments/RunningLate/RunningLateViewModel.swift`: `setup`
- `Screens/BookingSettings/ShareLink/ShareLinkViewModel.swift`: `booking`
- `Screens/BookingSettings/Support/SlotPreview.swift`: `minutes`
- `Screens/Calendar/NewAppointment/BookingConfirmationView.swift`: `visitType`
- `Screens/Calendar/NewAppointment/NewAppointmentViewModel+Discard.swift`: `clientID`, `serviceID`, `start`, `addOnIDs`, `guestNames`, `visitType`, `sessionPlanID`
- `Screens/Calendar/Week/WeekAgendaList.swift`: `now`
- `Screens/Clients/Import/Steps/ImportSourcesView.swift`: `term`
- `Screens/Clients/Support/ClientRecordNextStep.swift`: `secondary`
- `Screens/Clients/Support/ClientsFixtures.swift`: `beatriz`, `archived`
- `Screens/Forms/Builder/Requests/FormRequestEditorSheet.swift`: `number`
- `Screens/Forms/Rows/FormQuestionCard.swift`: `number`
- `Screens/Health/Sheets/ClientFileViewModel.swift`: `visits`
- `Screens/Home/Offers/HomeOfferSection.swift`: `onOpenBookingPage`
- `Screens/Home/Support/HomeSummaryKey.swift`: `visit`, `marks`
- `Screens/Main/MainView.swift`: `route`, `isLocked`
- `Screens/Onboarding/SetupView.swift`: `onFinished`
- `Screens/Records/Support/RecordExportContent.swift`: `options`
- `Screens/Records/Visit/VisitPhotosCard.swift`: `formatters`
- `Screens/Services/Sheets/PackageEditorSheet.swift`: `formatters`

- **Why safe:** no reader. A removed `@Environment` read can only mean fewer redraws.
- **Proof:** build, Fast, and the snapshot suites of the touched cards and rows
  (`scripts/test.sh only <Suite>` for each `*SnapshotTests` that renders them).

### A7. Production code that only tests call (1 h 30, verify each)
172 members, types and rules are called by tests but by no app code. Each one is either dead (then it goes with its
test) or a rule a screen should use and does not (then it is a bug, and it moves to B). Check each in that light.
Notable ones:
- `Models/Agenda/WaitlistEntry.swift` + `WaitlistMatcher.swift` (+ `WaitlistMatcherTests`): the waitlist now comes
  from the server (`WaitlistBoard`).
- `Models/Policy/CancellationDecision.swift`, `CancellationEvaluator.decide/graceDeadline/cancel/reschedule`,
  `CancelNotice.isLate/countsAgainstClient`: the server decides cancellations (web); the app copy is a second owner
  of one rule (CLAUDE.md section 9.6). Keep only what `Appointment` and `CancelNotice` really call.
- `Models/Business/PriceTotal.swift`, `Pricing.Item`, `Pricing.total(of:)`.
- `Screens/Shared/Client/BeforeVisit/AboutClientHeader.swift`: the visit form header of D163, replaced by the bar of
  D172. Only `AppointmentSnapshotTests` draws it: remove the view and that test case.
- `FormsAccess`: `init(state:)`, `canRead`, `canExport`, `canPreview`, `canUseHealthForm`, `opensReadOnly`.
- Motion helpers no view uses: `ToastMotion.exit/settlesBy/shakeDelay`, `UnreadPulse.totalDuration/isPulsing`,
  `MotionChange.animatesValue/isNone`, `Motion.sheet`, `Motion.ambientInformationBudget`.
- Full list in the appendix "Code only tests call".
- **Keep (C, test seams):** convenience inits (`init(repository:)`), `stopListening()` on view models (their
  `TaskBag` cancels on deinit; the tests use the reset), `setFails…` switches of the in-memory repository.
- **Proof:** build, Fast; the removed tests are listed in the commit message.

### A8. Test targets: unused helpers (30 min)
35 helpers no test calls, for example `FakeInboxRepository.setAttempts/setApprovalOutcome`,
`FakeCalendarEventWriter.addForeign`, `FakeDiagnosticsSource.deliver`, `ComponentSnapshot.knownIssue`, the private
`tickContacts/skippedRowCount/launchSignedIn` of `ContactsImportUITests`, `XCUIApplication+Boards.marina/renata/marinaVisit`,
and the unused `@testable import BelloHub` of `AssistiveAccessTests`.

- `BelloHubTests/Fakes/FakeCalendarEventWriter.swift`: `addForeign(_:)`
- `BelloHubTests/Fakes/FakeDiagnosticsSource.swift`: `deliver(_:)`
- `BelloHubTests/Fakes/FakeFormDraftModel.swift`: `locale`
- `BelloHubTests/Fakes/FakeImportFileReader.swift`: `text`
- `BelloHubTests/Fakes/FakeInboxRepository.swift`: `setAttempts(_:)`, `setApprovalOutcome(_:)`, `uid`
- `BelloHubTests/Fakes/FakePhoneParsing.swift`: `versions()`
- `BelloHubTests/Fakes/FakeRecordStructuring.swift`: `locale`
- `BelloHubTests/Fakes/FakeRegistrationAllowanceStore.swift`: `saves`
- `BelloHubTests/Fakes/FakeVoiceCapture.swift`: `locale`
- `BelloHubTests/Models/Agenda/WaitlistMatcherTests.swift`: `entries`
- `BelloHubTests/Models/Messages/BuiltInQuickReplyTests.swift`: `words`
- `BelloHubTests/Screens/Calendar/BlockTimeViewModelTests.swift`: `world`
- `BelloHubTests/Screens/Calendar/CalendarRotorEntriesTests.swift`: `layout(appointments:day:)`
- `BelloHubTests/Screens/RecordTemplate/RecordTemplateViewModelToastTests.swift`: `storedOn(_:_:)`
- `BelloHubTests/Screens/Services/ServiceRulesTests.swift`: `brazil`, `arabic`
- `BelloHubTests/Screens/Shared/Choice/SegmentedChoiceRowTests.swift`: `width`, `size`, `localization`
- `BelloHubTests/Support/Phone/CountingPhones.swift`: `versions()`
- `BelloHubTests/Support/Snapshot/ComponentSnapshot.swift`: `knownIssue(_:because:)`
- `BelloHubUITests/ContactsImportUITests.swift`: `tickContacts(_:count:)`, `skippedRowCount(_:)`, `launchSignedIn()`
- `BelloHubUITests/DocumentsKeptFilterUITests.swift`: `sentPhotoID`
- `BelloHubUITests/Support/Accessibility/AuditIssueFilter.swift`: `screen`
- `BelloHubUITests/Support/Accessibility/AuditedElement.swift`: `name`
- `BelloHubUITests/Support/XCUIApplication+Boards.swift`: `marina`, `renata`, `marinaVisit`

- **Proof:** build of both test targets (`scripts/test.sh fast` builds them), UISmoke compiles.

### A9. One top-level type per file (1 h)
17 app files hold more than one non-private type. Split each into `<Type>.swift` in the same folder:
`Models/Import/CSVParser.swift` (4 types), `Managers/Documents/ConsentDocumentReading.swift` (3),
`DesignSystem/Components/Notices/NoticePriority.swift` (3), `Managers/Treatment/RecordStructuring.swift` (a protocol
and its implementation: CLAUDE.md asks for two files), `Models/Agenda/Appointment.swift` (`ManualBookingSyncIssue`),
`Screens/Shared/Treatment/RecordRoute.swift` (`RecordSheet`), `Screens/Calendar/Support/FreeWindows.swift`,
`SchedulingWarningEngine.swift`, `CalendarPreviewHost.swift`, `Models/Import/ImportCandidate.swift`,
`ImportColumnMapping.swift`, `Managers/Treatment/StructuredRecordDraft.swift`, `PhotoProcessing.swift`,
`Managers/Booking/PublishingSource.swift`, `Managers/Import/ContactsImporting.swift`, `ImportFileReading.swift`,
`DesignSystem/Catalog/CatalogChoices.swift`. And 20 test files with two or three suites or helpers
(`OnboardingRulesTests` has three suites, `VaultMigrationTests` three types).
- **Why safe:** moving a type between files does not change the module. Synchronized folders pick the files up.
- **Proof:** build, Fast. Private helper types (modifiers, preview items) stay: they belong to their file.

### A10. Efficiency (1 h 30)
- **Bundled catalogs decoded again and again.** `ProfessionCatalog.loadBundled` (a 50-60 KB JSON per language),
  `RegionCatalog.loadBundled` and `ServiceCatalog.loadBundled` read and decode the file at every call: 27 call sites,
  several inside a view's computed property that runs on every redraw (`AccountContentView.professionText`,
  `SettingsSubtitles.headline`, `IntegrationsView`, `RecordTemplateContentView`, `FormBuilderContentView`,
  `AgendaBusinessContext`). Add one cache in `Managers/Locale/` (one decoded catalog per localization, main actor)
  and route the three `loadBundled` functions through it. Same data, read once.
- **Formatters built per call:** `Formatters+RecentMoment.relativeDay` (DateFormatter), `Formatters+Relative.daysAgo`
  (RelativeDateTimeFormatter), `Formatters.isolatingLatinSymbol` (NumberFormatter, right-to-left only) and
  `ExportBundleBuilder` (one ISO8601DateFormatter per photo in a loop). Keep one per locale/time zone. **Verify** with
  the existing Formatters tests in every localization that the output is byte-identical.
- **test.sh gates in parallel:** the 16 cheap gates run one after another before every Fast run (about 20 s; check-strings
  6.5 s, check-privacy 3 s). Run them as background jobs and wait for all (about 7 s). Same failures, same messages.
- **Verify (server cold start):** `app/createDeps.ts` imports `@apple/app-store-server-library` for every function,
  but only `appStoreNotifications` and `syncPlan` use it. A dynamic import in `AppleAppStoreVerifier` would shorten
  every cold start. Measure first (emulator start time); apply only if it shows.
- **Proof:** Fast, `FormattersTests`, the catalog tests, `time scripts/test.sh fast --no-build` before and after.

### A11. Web dead exports (20 min)
Exported and used nowhere, not even in tests: `api/types.ts CancelResponse`, `api/errors.ts asApiError`,
`app/context.tsx useProfessional` and `useOptionalProfessional`, `app/booking/priceText.ts bookedPriceText`,
`components/Legal.tsx inlineString`, `crypto/envelope.ts SealablePayload`, `lib/datetime.ts isValidTimeZone`,
`routes/form/requests/requestRules.ts PHOTO_LONGEST_SIDE`.
- **Verify (14 exports only tests call, nothing in their own file):** `needsAuthorization`, `overFormLimit`,
  `failedIds`, `asksForItems`, `acceptsFile`, `placeholdersOf`, `digitsOnly`, `dayBounds`, `stripIsolates`,
  `cancelMode`, `rescheduleMode`, `MAX_QR_BYTES`, `AUTHORED_LOCALE_IDS`, `stepNumber`. Remove one only when no
  page needs the rule its test pins; otherwise keep it exported for the test (C).
- **Proof:** `npm run typecheck`, `npm run lint`, `npm test`, `npm run build` (size check). No deploy needed:
  it rides the next hosting deploy.

### A12. Server dead helpers (20 min)
`lib/serviceOptions.ts hasOptions` (no reader) and `optionsPrice` (tests only), `lib/time.ts startOfLocalDay`,
`lib/keyring.ts isKnownKey`, `contracts/common.ts BookingVerification`.
- **Proof:** `npm run typecheck`, `npm run lint`, `scripts/test-firebase.sh unit`. No behaviour change; rides the
  next functions deploy (no deploy on the cleanup day).

### A13. Last pass (1 h, mostly waiting)
`scripts/check-warnings.sh` (clean simulator, device and Release builds), `scripts/test.sh smoke`, web quick suite,
`scripts/test-firebase.sh unit`, `scripts/clean-worktrees.sh`. `test.sh full` overnight. Update `docs/PROGRESS.md`.

**Estimate for the day:** about 11 hours of work including the test runs (A1 0:10, A2 0:45, A3 0:40, A4 0:40,
A5 1:30, A6 1:00, A7 1:30, A8 0:30, A9 1:00, A10 1:30, A11 0:20, A12 0:20, A13 1:00), plus Full overnight. Builds
queue on the Mac-wide lock, so a second agent helps only for A11 and A12 (web and server need no xcodebuild).

## B list: questions for the owner

No finding changes what a user sees. These five need a yes or no because they touch the product or your files:

1. **Form builder limits (possible bug, a UX change):** the server refuses a question over 240 characters, an
   answer over 120 and details over 400 (`firebase/functions/src/config/limits.ts` FORM). The app declares the same
   limits (`CustomFormRules.questionLimit/optionLimit/detailsLimit`) but no field enforces them, so a long question
   would make the form link fail. Stop typing at the limit with a counter, like the web? (Fix, not cleanup; same day if yes.)
2. **Hidden client portal (D62-5):** `publishPortal` (server), `getPortal` and the web portal routes stay hidden in
   v1 and no app code calls `publishPortal`. Keep them for later (today's default) or remove them until the portal returns?
3. **Old server functions (D59):** `reserveRegistration`, `reserveRegistrations` and `syncPlan` are unused by the
   app since 2026-10-12. D59 says "remove after v1". Only a build from before 2026-10-12 still calls them, and the
   app is not in the App Store yet. Remove now (needs a functions deploy that deletes them), or keep until after v1?
4. **AI and voice scaffolding:** the review cards, the AI settings switches hidden by D62-11, and the `locale`
   parameters of `VoiceCapturing`, `RecordStructuring` and `FormDraftModel` wait for the AI work. Keep (default)?
5. **Your handoff files:** `PROMPT.md` (the first prompt of 2026-10-08) and `repo-patch/CLAUDE.md.edits.md` (edits
   applied in S0). Delete, or move to `docs/archive/`?

## C list: keep on purpose (nobody removes these)

- **Read by older data or older builds:** `OutboundAction.reserveRegistrations` (an old queued action is decoded,
  then dropped); `DefaultsKey.legacySubscriptionSnapshot` (removed at launch) and the `setupCompletedUserID` fallback;
  `BookingImporter` `legacyManualOffer` (visits from older builds); `FormLink` keys "an older app ignores".
- **Server entry points and pushes:** every export of `firebase/functions/src/index.ts` (deployed functions, triggers,
  jobs); the `push.*` catalog keys (the server sends them as `loc-key`, `PushSender.ts`); `DATA_REGION`,
  `USE_CASE_NAMES`, `BOOKING_PUSH_EVENTS` (exported for the contract tests); `WhatsAppCloudProvider` (no WhatsApp
  API until a company exists, then it is the provider).
- **Dynamic string keys:** `help.topic.<id>.question/answer/link` (`HelpTopics`), `regionPhrase.<code>` (`RegionPhrase`).
- **Legal history:** every version under `legal/` (the app bundle keeps only the newest after A3).
- **Prototype canvases and captures:** `design/prototype/` (66 MB) and `design/screenshots/`: every canvas is kept.
- **Notes and plans:** `docs/agent-notes/` (153 files), `docs/plans/`, `docs/review/`, `docs/flows/`: the history the
  owner and agents read.
- **Hooks used by hand, not by tests:** `-devLogin` (owner's iPhone without the server), `-uiPhoneEngineMeasure`
  (phone engine timing on a device), `-uiReduceTransparency` and `-catalogDark` (documented in DESIGN.md);
  `SetupPreviewView` (DEBUG review of the setup); `scripts/check-prototype-rows.py` (w8 plan rows);
  `scripts/deploy-hosting-dev.sh` (a shim the runbooks name; it calls `deploy-firebase.sh hosting`).
- **Test seams:** convenience inits, view-model `stopListening()`, the in-memory repository's failure switches (28):

- `Managers/AI/AIPreferencesStoring.swift`: `save(_:)`
- `Managers/AI/UserDefaultsAIPreferencesStore.swift`: `save(_:)`
- `Managers/Agenda/AppointmentService.swift`: `init(repository:)`
- `Managers/Agenda/TimeBlockService.swift`: `init(repository:)`
- `Managers/Booking/BookingSetupService.swift`: `init(repository:now:)`
- `Managers/Business/ProfileService.swift`: `init(repository:)`
- `Managers/Forms/FormResponseService.swift`: `init(source:now:)`
- `Managers/Persistence/ClientRepository.swift`: `save(_:)`
- `Managers/Persistence/InMemoryClientRecordRepository+Photos.swift`: `setFailsPhotoWrites(_:)`
- `Managers/Persistence/InMemoryClientRecordRepository.swift`: `setFailsClientWrites(_:)`, `save(_:)`
- `Managers/Persistence/SwiftDataClientRecordRepository+Clients.swift`: `save(_:)`
- `Managers/Persistence/SwiftDataClientRecordRepository+Options.swift`: `save(_:)`
- `Managers/Push/PushEvent.swift`: `init(kind:id:wasOpened:alerted:bookingEvent:)`
- `Managers/Subscription/SubscriptionService.swift`: `stop()`
- `Managers/Sync/SyncStatusService.swift`: `stopListening()`, `setOffline(_:)`
- `Models/Booking/Publishing/InboxPublicKey.swift`: `init(keyId:pub:)`
- `Models/Business/VocabularyTerm.swift`: `init(id:text:kind:)`
- `Models/Forms/FormsAccess.swift`: `init(state:)`
- `Models/Inbox/BookingAttempt.swift`: `init(id:client:cause:serviceName:startsAt:attempts:firstAt:lastAt:)`
- `Models/Plan/RegistrationClaim.swift`: `init(clientID:phone:)`, `init(_:)`
- `Screens/Calendar/BlockList/BlockListViewModel.swift`: `stopListening()`
- `Screens/Calendar/CalendarViewModel.swift`: `stopListening()`
- `Screens/Clients/ClientsViewModel.swift`: `stopListening()`
- `Screens/Clients/Profile/ClientProfileViewModel.swift`: `stopListening()`
- `Screens/Shared/Avatar/Framing/Support/AvatarFraming.swift`: `init(magnification:anchor:translation:)`

- **Parameters kept for a protocol's shape or the AI work** (31): `locale` on the voice, structuring and form-draft
  protocols, `uid` on `InboxRepository`, `name` on the fixture importers.
- **Singletons with a reason:** `AppDependencies.shared` (built once; RootView is re-created), `PushBridge`,
  `NotificationTapService` (reached from the AppDelegate), `DiagnosticsService`, `JSPhoneEngine` (one JavaScript
  context), `OrientationLock`.
- **Composition root:** `Screens/Main/Support/AppDependencies.swift` builds the URLSession clients and reads
  `UserDefaults.standard`: it is where the services are made, not a view doing IO.
- **Fixed waits in tests that prove nothing happens:** `ToastCatalogUITests` (7 s), `WelcomeLoopUITests` (2 s),
  `PushServiceTests`, `PublishingServiceTests` (CLAUDE.md section 6 allows them).
- **AccentColor asset:** set by `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME` in `Config/App.xcconfig`.
- **Calendar keeps listening while its tab is hidden:** tabs keep their state by design; it stops at sign-out and lock
  (`RootView`).

## Appendix: code only tests call (A7, verify each)

- `DesignSystem/Components/EmptyState/EmptyStateAction.swift`: `share(_:text:id:)`
- `DesignSystem/Components/SegmentGridLayout.swift`: `fits(cellWidths:columns:spacing:in:)`
- `DesignSystem/Motion/MotionChange.swift`: `animatesValue(from:to:policy:)`, `isNone`
- `DesignSystem/Motion/ToastMotion.swift`: `shakeDelay`, `exit(policy:)`, `settlesBy`
- `DesignSystem/Motion/UnreadPulse.swift`: `totalDuration(policy:)`, `isPulsing(elapsed:policy:)`
- `DesignSystem/Tokens/HeroPalette.swift`: `worstGlow`
- `DesignSystem/Tokens/MistPalette.swift`: `coverage(at:radius:)`
- `DesignSystem/Tokens/Motion.swift`: `sheet`, `ambientInformationBudget`
- `DesignSystem/Tokens/StatusPalette.swift`: `info`, `all`
- `DesignSystem/Tokens/SwipePalette.swift`: `label`
- `DesignSystem/Tokens/TagColor.swift`: `wash`, `washText`
- `DesignSystem/Tokens/WelcomeLoopPalette.swift`: `lightestSkin`
- `Managers/Booking/BookingSetupService.swift`: `saveQuickReplies(_:)`
- `Managers/Feedback/ToastService.swift`: `endWorking(_:)`
- `Managers/Inbox/BookingSyncService+RefusedMoves.swift`: `keepCurrentTime(appointmentID:)`
- `Managers/Mailbox/MailboxService+DataRequests.swift`: `deletionWaits(itemID:)`
- `Managers/Persistence/BusinessRepository.swift`: `deleteTag(id:)`
- `Managers/Persistence/ClientRepository.swift`: `mergeClient(keeping:merging:)`
- `Managers/Persistence/InMemoryClientRecordRepository.swift`: `deleteTag(id:)`
- `Managers/Persistence/SwiftDataClientRecordRepository+Business.swift`: `deleteTag(id:)`
- `Managers/Persistence/VaultFileProtection.swift`: `isProtected(_:)`
- `Managers/Server/ServerError.swift`: `isTransient`
- `Managers/Vault/RecoveryPhrase.swift`: `displayText`
- `Managers/Vault/SecretBox.swift`: `seal(_:using:authenticating:nonce:)`
- `Managers/Vault/VaultFieldCodec.swift`: `sealed(_:model:id:field:)`, `opened(_:from:model:id:field:)`
- `Models/Agenda/AppointmentTransitions.swift`: `late(_:byMinutes:now:)`
- `Models/Agenda/ConsentStatus.swift`: `signedAt`
- `Models/Agenda/FreeSlotsCalculator.swift`: `slots(for:)`
- `Models/Agenda/WaitlistEntry.swift`: `WaitlistEntry`
- `Models/Agenda/WaitlistMatcher.swift`: `WaitlistMatcher`
- `Models/Booking/BookingPause.swift`: `normalized(_:now:timeZone:)`
- `Models/Booking/BookingReadiness.swift`: `state(of:)`, `canGoOnline`
- `Models/Business/ClientTerm.swift`: `titleSingular(in:)`
- `Models/Business/PriceTotal.swift`: `PriceTotal`
- `Models/Business/Pricing.swift`: `Item`, `total(of:)`
- `Models/Business/RecordTemplate.swift`: `enabledKeys(for:)`, `fieldCounts(for:)`
- `Models/Business/ServiceCategoryBlocks.swift`: `lowestPrice(of:)`
- `Models/Business/ServiceOptionRules.swift`: `price(_:chosen:)`
- `Models/Client/ImportantToKnow.swift`: `nothing`
- `Models/FollowUps/RecordPending.swift`: `draftCount`
- `Models/Forms/FormComparison.swift`: `change`
- `Models/Forms/FormRequestRules.swift`: `asksForItems(_:)`
- `Models/Forms/FormResponseRules.swift`: `isComplete(_:for:)`
- `Models/Forms/FormReviewRules.swift`: `previousCompatible(of:form:among:version:)`
- `Models/Forms/FormTemplateLibrary.swift`: `template(_:)`
- `Models/Forms/FormsAccess.swift`: `canRead`, `canExport`, `canPreview`, `canUseHealthForm`, `opensReadOnly`
- `Models/Health/ContraindicationReport.swift`: `none`
- `Models/Health/PatchTestStatus.swift`: `needsAttention`
- `Models/Inbox/BookingImporter.swift`: `isEmpty`
- `Models/Inbox/ConsentSignaturePayload.swift`: `linkID`
- `Models/Inbox/DataRequestProgress.swift`: `deletionWaits(pending:)`
- `Models/Inbox/WaitlistBoard.swift`: `openTime(in:now:)`
- `Models/Legal/LegalTextRenderer.swift`: `hidden`, `placeholders(in:)`
- `Models/Locale/Formatters+Availability.swift`: `time(minutes:use24Hour:)`
- `Models/Locale/PhoneFormatter.swift`: `national(_:)`
- `Models/Locale/RegionCatalog.swift`: `preset(matchingInternationalDigits:)`, `presets(inWave:)`
- `Models/Messages/BuiltInQuickReply.swift`: `previousText(in:)`
- `Models/Messages/ClientSendPlan.swift`: `remembered(_:)`
- `Models/Messages/QuickReplyRenderer.swift`: `words(in:)`
- `Models/Phone/PhoneCallingCodes.swift`: `metadataVersion`
- `Models/Plan/RegistrationQuota.swift`: `isFreeAllowanceUsed`
- `Models/Plan/SubscriptionState.swift`: `period`
- `Models/Policy/CancellationDecision.swift`: `CancellationDecision`
- `Models/Policy/CancellationEvaluator.swift`: `decide(policy:startsAt:now:rescheduleCount:)`, `graceDeadline(policy:startsAt:)`, `cancel(policy:inside:)`, `reschedule(policy:inside:rescheduleCount:)`
- `Models/Policy/CancellationPolicy.swift`: `graceRange`
- `Models/Policy/NoShowEvaluator.swift`: `actionToApply(policy:status:)`
- `Models/Policy/PolicyRuleText.swift`: `pausedNotice(until:timeZone:)`
- `Models/Professions/ProfessionCatalog.swift`: `professions`
- `Models/Professions/ProfessionEntry.swift`: `category(_:)`
- `Models/Record/BeforeVisitSummary.swift`: `briefAlerts`
- `Models/Record/ClientTimeline.swift`: `drafts`
- `Models/Record/TreatmentRecord.swift`: `finalize(at:)`
- `Models/SendQueue/SendQueue.swift`: `all`
- `Models/SendQueue/SendQueueWorkdays.swift`: `always(calendar:)`
- `Models/Vault/KeyRotationPlan.swift`: `retiring(_:)`, `canOpen(generation:)`
- `Screens/AISettings/AISettingsViewModel.swift`: `voiceEnabled`, `aiEnabled`, `deleteRecordings`, `update(_:)`
- `Screens/Alerts/Support/BookingAttentionAlerts.swift`: `count`
- `Screens/Appointments/Message/MessageClientViewModel.swift`: `dismissShare()`
- `Screens/Appointments/RunningLate/RunningLateViewModel.swift`: `dismissShare()`
- `Screens/Appointments/Support/AppointmentEditRules.swift`: `edited(_:service:note:)`, `changes(_:service:note:)`
- `Screens/Appointments/Support/CancelNotice.swift`: `isLate`, `countsAgainstClient`
- `Screens/Appointments/Support/NoShowProjection.swift`: `reachesLimit`
- `Screens/BookingSettings/ShareLink/ShareLinkViewModel.swift`: `status`, `updateDraft(_:)`, `checkAddress(_:)`
- `Screens/BookingSettings/Support/BookingSetupEditor.swift`: `changesSettled()`
- `Screens/Calendar/CalendarViewModel.swift`: `isLoading`, `weekDays`
- `Screens/Calendar/NewAppointment/NewAppointmentViewModel.swift`: `dismissSaveError()`, `toggleAddOn(_:)`
- `Screens/Calendar/Support/CalendarDays.swift`: `weekday(of:)`
- `Screens/Calendar/Support/DayBriefText.swift`: `line(_:)`
- `Screens/Calendar/Support/OpenTimes.swift`: `fitCount(on:_:)`
- `Screens/Calendar/WeekGlance/WeekGlanceViewModel.swift`: `hasLoaded`
- `Screens/Clients/Form/ClientFormViewModel.swift`: `setArchivedAsync(_:)`
- `Screens/Clients/Knowledge/ClientKnowledgeViewModel.swift`: `edit(_:at:in:)`, `remove(at:from:)`, `move(from:to:in:)`
- `Screens/Clients/Support/ClientProfileSnapshot.swift`: `plan`
- `Screens/Clients/Support/KnowledgeChoice.swift`: `options(saved:entries:)`, `chosen(among:entries:)`, `saved(_:in:)`
- `Screens/Clients/Support/KnowledgeListRules.swift`: `removing(_:from:)`, `moving(_:to:in:)`
- `Screens/Forms/Builder/FormBuilderViewModel+Editing.swift`: `use(_:)`
- `Screens/Forms/Builder/FormBuilderViewModel.swift`: `hasChanges`
- `Screens/Forms/Test/FormTestRun.swift`: `hasEnded`
- `Screens/Health/ClientHealthViewModel.swift`: `healthForms`, `otherConsents`, `startHealthForm()`
- `Screens/Health/Support/ConsentRecordRules.swift`: `hasSigned(_:in:)`, `latestSignedDate(in:)`
- `Screens/Health/Support/PatchTestRules.swift`: `isReadyToRead(_:now:)`
- `Screens/Inbox/Waitlist/WaitlistViewModel.swift`: `dismissError()`
- `Screens/Onboarding/OnboardingViewModel.swift`: `region`
- `Screens/Onboarding/Support/OnboardingServiceList.swift`: `row(_:)`
- `Screens/Onboarding/Support/OnboardingSuggestions.swift`: `pluralNames(for:in:formatter:)`
- `Screens/Personalization/PersonalizationViewModel.swift`: `active(in:)`, `archived(in:)`, `names(in:)`, `rename(_:to:)`, `archiveAsync(_:)`, `restoreAsync(_:)`
- `Screens/Plan/Support/PlanAllowance.swift`: `fraction`
- `Screens/Products/ProductsViewModel.swift`: `setSharedAsync(_:for:)`
- `Screens/Products/Support/ProductRules.swift`: `setting(_:shared:)`
- `Screens/QuickReplies/QuickRepliesViewModel.swift`: `reply(id:)`
- `Screens/RecordTemplate/RecordTemplateViewModel.swift`: `clientTerm`, `customFields(for:)`, `counts(for:)`, `addField(_:place:)`
- `Screens/RecordTemplate/Support/RecordFieldIssue.swift`: `Part`, `part`
- `Screens/Records/Support/PhotoMemoryCache.swift`: `thumbnail(_:)`
- `Screens/Services/ServicesViewModel.swift`: `moveAsync(from:to:)`
- `Screens/Shared/Agenda/Digest/AgendaDigest.swift`: `leftToday`, `remindersToSend`, `client(_:)`
- `Screens/Shared/Client/BeforeVisit/AboutClientHeader.swift`: `AboutClientHeader`
- `Screens/Shared/Toast/Support/ToastFeedback.swift`: `haptic(for:)`
- `Screens/Treatment/Support/VisitLine.swift`: `entryID(ofField:)`
- `Screens/Treatment/TreatmentFlowViewModel+FramingReference.swift`: `framingReference(for:)`
- `Screens/Welcome/Support/WelcomeLoopSchedule.swift`: `realLength`, `captionBeat(at:)`, `stillDuration(of:speed:)`
- `Screens/Welcome/Support/WelcomeLoopTrack.swift`: `isSeamless`
