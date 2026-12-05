# iPhone app: phone map

Source: worktree w6-photos, branch flow/w8-fix, read at commit e81d4897. HEAD moved to c7691b1f at the end (see section 8). Read only. No build, no test run.
Paths start at BelloHub/ unless they say BelloHubTests/ or BelloHubUITests/.
Results marked "read" were worked out from the code by reading it. They were not run.
"E164" means the stored form: plus sign and ASCII digits, like +5511912345678.

## 0. The ten facts that matter most

1. Two separate fields, one component. Only setup uses PhoneNumberField (Screens/Onboarding/Steps/AboutStepView.swift:54). Settings, new client and edit client use a plain BelloTextField with no country. The comment in Screens/Shared/Fields/PhoneNumberField.swift:8-11 says Booking page uses it too. That is false.
2. NEW, P0. Setup: a typed number has no country of its own. She types on About you, then picks another Country on the next step, and the same text is read in the new country (OnboardingViewModel.swift:170-177, 195-199). PT "912345678" then Spain: +351912345678 becomes +34912345678 (read). The check runs only when leaving About you (:119). If the new country refuses the length, the number is dropped with no word (:212-218).
3. NEW, P0. The app's own Copy makes the bug. The record's phone row is selectable (Screens/Clients/Profile/Info/ClientInfoSection.swift:55,107-110) and its text has U+2066 and U+2069 around it (Managers/Locale/PhoneFormatter+Bundle.swift:14-19). Pasted in a BR field, "+33 6 12 34 56 78" becomes +5533612345678 (read). The plus is no longer the first character, so PhoneNormalizer.swift:30 reads it as national. Whether iOS keeps the marks in a manual copy: not checked.
4. NEW, P0. The confirmation can pass for two different numbers. ClientFormRules.swift:62-64 compares raw digits. BR: "+11912345678" (US) and "11912345678" (BR mobile) have the same digits, so it passes and saves the US number.
5. NEW, P0. An extra zero changes the country. BR "0011912345678" is read as 00 + country 1 = +11912345678, a US number (PhoneNormalizer.swift:30-31).
6. NEW. With no number saved (the normal case with Apple sign-in) the settings field opens with "+", not empty: PhoneFormatter.international("") returns "+" (PhoneFormatter.swift:14-18, called at ClientWhatsAppViewModel.swift:37-38). No test covers it.
7. NEW. ClientWhatsApp.valid accepts "+0123456789" (Models/Booking/ClientWhatsApp.swift:41-46). The audit says the server refuses a first digit 0. Then the whole page would fail to publish, not only the number. Server side: not checked here.
8. All record matching uses exact stored strings or ASCII digits. If a number was stored wrong before (JP +8109012345678), the fixed engine gives +819012345678. A new booking then makes a NEW client and a new registration. No automatic repair is allowed. This needs a written policy (section 6).
9. The link tests protect the cleaning we must remove: BelloHubTests/Managers/Clients/PhoneLauncherTests.swift:15 and BelloHubTests/Models/Messages/MessageLinksTests.swift:58-61. They must change on purpose.
10. The only Swift package is Firebase (project.pbxproj:420-429). There is no phone library today.

## 1. Every producer and consumer

### 1a. Engine and data

| Place | What | Kind | Today | Must change | Rule to keep | Tests |
|---|---|---|---|---|---|---|
| Models/Locale/PhoneNormalizer.swift:23-35 | text to E164 | producer | Trims, keeps all ASCII digits, drops every other character. "+" first or "00" first = international | Strict parse of the whole text. Safe marks, fullwidth plus, plain tel:+ only. Refuse text, ramal, ext, comma, second plus. Size limit on input | Canonical is ASCII. 00 stays only where the country's metadata says so | PhoneNormalizerTests (122 lines): 27 national cases, 00, trunk, digit scripts, failures |
| PhoneNormalizer.swift:44-55 | international check | producer | 8 to 15 digits. Unknown code is kept as typed. No first-digit check. Drops one trunk digit after the code | Real calling codes, real patterns | "+44 07700" keeps working (:74 test) | unknownCountry test keeps +31; must stay |
| PhoneNormalizer.swift:57-70 | national check | producer | One length table, one trunk digit, min 6 | Metadata | IT zero stays | same |
| PhoneNormalizer.swift:12-17 | Failure cases | producer | empty, tooShort, tooLong, implausibleLength | Add unknownCode, unsupportedText (extension), invalid. "abc" is .empty today and then says "too short" | Messages never quote the number | rejections test |
| PhoneNormalizer.swift:38-40 | whatsAppDigits | link | No app code calls it, only its test | Delete | | PhoneNormalizerTests:116-121 |
| Models/Locale/PhoneFormatter.swift:14-30 | E164 to shown text | display | 24 countries; others in groups of 3 ("+316 123 456 78"). "" gives "+" | Metadata format. Never "+" for empty | Digits never change | PhoneFormatterTests:37-49 expects groups of 3 and will change |
| Managers/Locale/PhoneFormatter+Bundle.swift:14-19 | PhoneFormatter.shown | display | Whole E164 only, else as typed. Wrapped LTR | Keep. Add a second plain form with no marks for copy | Rule 14 of scripts/check-ui-patterns.py:269-274 | PhoneFormatterTests:51 |
| Models/Locale/DigitNormalizer.swift:13-39 | digit scripts | producer | 4 scripts. No fullwidth plus | Do NOT touch. Prices and codes use it. Put plus and marks in the phone layer | D124 | not listed |
| Models/Locale/RegionCatalog.swift:25-29 | code to preset | producer | Longest prefix. +1 is always US | Keep for business use only. New phone-country lookup | Business presets are not phone countries | RegionCatalogTests:175-179 |
| RegionCatalog.swift:51-53 | presetsForPicker | producer | 24, by wave | Stop using in phone menus. Keep for business country (WorkplaceStepView:25, LanguageRegionViewModel:53) | | RegionCatalogTests:101 |
| Models/Locale/RegionPreset.swift:15-22 | calling code, trunk, patterns, lengths | data | Phone and business data mixed | Business preset keeps callingCode only as the suggested country | regions.json is also read by web/scripts/gen-regions.ts, firebase/scripts/sms-regions.mjs, scripts/check-professions.py | RegionCatalogTests |
| Models/Locale/BidiIsolate.swift:17-32 | marks | display | strip() removes 3 marks only, not U+2069's cousins 200E, 200F, 202A-202E | Phone layer must accept the wider list at the edges | LTR numbers | BidiIsolateTests |

### 1b. Entry screens

| Place | What | Kind | Today | Must change | Rule | Tests |
|---|---|---|---|---|---|---|
| Screens/Shared/Fields/PhoneNumberField.swift:38-49 | field | producer | Raw text, .phonePad, .telephoneNumber. Not forced LTR. No wrapped prompt at large text | New field (section 5) | 52 pt, sunken, fieldBorder | no unit or snapshot test |
| Screens/Shared/Fields/CallingCodeMenu.swift:20-40 | country menu | producer | Menu of 24 with flag, name, code | Searchable sheet with all countries | D108: long list = ChoiceListView | PrototypeShots only |
| Screens/Shared/Fields/PhoneFailureText.swift:11-17 | error words | display | 2 sentences | Owner of all phone error words | | none |
| Screens/Clients/Form/ClientFormFields.swift:96-101 | copy of those words | display | Duplicate | Delete, use PhoneFailureText | one owner | ClientFormViewModelTests:65 |
| Screens/SignIn/SignInView.swift:291-296 | third copy | display | Duplicate | Delete | hidden stays hidden | SignInViewModelTests |
| Screens/Onboarding/OnboardingViewModel.swift:160-218 | setup WhatsApp | producer | See fact 2 | Country fixed when she types | D62-1, D115, optional | OnboardingWhatsAppTests (9 tests); none changes country after typing |
| Screens/Onboarding/OnboardingViewModel+BookingSetup.swift:19 | stores the choice | producer | Writes only if not nil | Invalid text at the end must not vanish silently | optional | OnboardingWhatsAppTests:86 |
| Models/Booking/ClientWhatsApp.swift:33-38 | setupChoice | compare | Exact compare with sign-in phone | Compare canonical results | nil = open, "" = none | :33 |
| Screens/BookingSettings/ClientWhatsApp/ClientWhatsAppViewModel.swift:37-38,56-79 | settings | producer | National text read in business country. Field rewritten after save | Own country. Untouched number is accepted as it is | D62-1 | ClientWhatsAppViewModelTests (5), ToastTests |
| Screens/Clients/Support/ClientFormRules.swift:51-80 | form issues | compare | Raw digits compare at :62 | Compare two parsed results | D62-2: new needs phone twice, edit may clear | ClientFormRulesTests |
| ClientFormRules.swift:38-43 | no region ("ZZ") | producer | Only + numbers pass | Country control starts with no country; ask for one | never guess | :80 |
| ClientFormRules.swift:136-145 | edit draft | display | International text in phone AND confirm | National text + country, or keep E164 for odd ones | prefill both | :149 |
| ClientFormRules.swift:161-170 | isDirty | compare | Compares text | Compare phone value, not text | | ClientFormViewModelTests:173, ClientEditViewModelTests:26 |
| ClientFormRules.swift:179-184 | keep the stored number | compare | Text equals displayPhone(stored) | Use an explicit "untouched" flag, not text equality | odd old numbers stay | :167 |
| Screens/Clients/Form/ClientFormViewModel.swift:118-122,267,279 | duplicate notice | compare | Text equality | Compare canonical value | | :137 |
| ClientFormViewModel.swift:265,291-295 | other owner check on edit | compare | Runs on EVERY edit, even if phone did not change | See section 6, Q6 | two people may share a phone | ClientEditViewModelTests:61 |
| Screens/Clients/Form/ClientEditBookingSection.swift:64 | "no phone" note | compare | Reads draftPhone text only if empty | Pass isEmpty, not text | | testStoppingOnlineBookingWithoutAPhone... |
| ClientEditBookingSection.swift:62,75 | switch for saved phone | consumer | Uses original.phoneE164 | None | exact string is the queue key | |
| Screens/SignIn/SignInViewModel.swift:72 | hidden sign-in | producer | Normalizer | Reuse engine only | FirebaseAuthProvider.swift:17 false | SignInViewModelTests |
| SignInView.swift:124-151 | own TextField, 56 pt | producer | Not the shared field | Optional reuse | keep the two ids below | many UI tests type +14155552671 here |
| Managers/Session/LocalDevAuthProvider.swift:37,45 | debug sign-in | compare | "+" and 9 chars. id = digits | None | test accounts depend on it | |
| SignInRules.swift:17 | 6-digit code | not a phone | digitsOnly | Do not touch | keeps zeros | |

### 1c. Import

| Place | What | Kind | Today | Must change | Rule | Tests |
|---|---|---|---|---|---|---|
| Managers/Import/ContactCandidateMapper.swift:37-45 | contact numbers | producer | Raw CNPhoneNumber text, pauses included | Pass raw; parser refuses | picker only, no permission | no test of pauses found |
| Models/Import/ImportPhoneRules.swift:20-30 | pick | producer | First mobile valid, else first valid | Same order, strict parser. Unsupported text on a mobile must not silently give another number (Q8) | row stays visible | ImportPhoneRulesTests:18-41 |
| ImportPhoneRules.swift:34-37 | split a cell | producer | Splits on slash, ;, bar, comma, newline | "11 3123-4567,9" must not lose ",9" in silence | test :45 needs commas to split | :45 |
| ImportPhoneRules.swift:41-46 | looksLikePhone | search | 7 to 15 digits; isNumber allows other digits | Keep loose: it only finds the column. Parenthesis with + stays | | :67 |
| Models/Import/ImportColumnMapper.swift:138,155 | find column | search | same | None, except recheck if a cell is sci notation | | ImportColumnMapperTests |
| Screens/Clients/Import/Support/ImportClientMapper.swift:33-38 | to Client | producer | .invalid row | New reason(s) for the row | never dropped | ImportClientMapperTests:107-131 |
| Models/Import/ImportRowIssue.swift:15-24 | reason words | display | One phone reason | Add "extension" and "spreadsheet changed the number" reasons | 14 languages | snapshot: none |
| Screens/Clients/Import/ImportClientsViewModel.swift:321-324 | preview phone | display | international, LTR | Use shown() | | :283 |
| ImportClientsViewModel.swift:197 | parses off the main actor | producer | Task.detached | Engine must be Sendable and fast (2,000 row test, SpreadsheetTests:175) | | |
| Import/Rows/ImportSkippedRow.swift:37-48 | bad row | display | Name and reason; phone not shown | Reason must help. Do not add PII to logs | | |
| Screens/Clients/Import/Support/ImportRegion.swift:10-15 | region of import | producer | Business, else device | Keep | | ImportRegionTests |

### 1d. Compare, identity, server

| Place | What | Kind | Today | Must change | Rule | Tests |
|---|---|---|---|---|---|---|
| Models/Client/ClientDuplicateRules.swift:13-50 | duplicates | compare | Exact string, spaces trimmed | No change to the rule | names never compared | ClientDuplicateRulesTests (12) |
| Managers/Clients/ClientRegistrationService.swift:91-114 | save gate | compare | Same phone, other id = duplicate, nothing saved. Edit always writes | Skip is not allowed here; stop no-change saves in the form | D42 | ClientEditViewModelTests:41 |
| ClientRegistrationService.swift:189-193 | stop switch | compare | sendOnlineBooking on save | None | old/new number rule | |
| Models/Client/OnlineBookingSwitch.swift:15-27 | switch diff | compare | Exact. Old phone released, new phone stopped | None. It is safe only if the stored string is not rewritten | | OnlineBookingSwitchTests |
| Models/Inbox/OnlineBookingSendState.swift:22-28 | state | compare | text empty check | take Bool | | |
| Managers/Inbox/BookingSyncService+OnlineBooking.swift:12-45 | queue and failures by phone | compare | Exact string key | None | idempotent retries | |
| Models/Inbox/OutboundAction.swift:18-52,108,112 | queued phones | consumer | Saved on disk with the phone | Must replay the saved string as it is. Never reformat | ids, order key "contact:<phone>" | OutboundQueue tests |
| Managers/Inbox/RemoteInboxRepository.swift:143-174,272,282,326,354-369 | server calls | producer | Sends stored string | None | server hashes it | |
| Managers/Inbox/BookingSyncService+LinkVisits.swift:90-94 | no-show phone | consumer | Booking's phone, else client's | None | | LinkVisitChangeTests |
| Models/Inbox/BookingImporter.swift:43-46,112-123,219 | booking to client | compare | Exact string, trimmed. First client wins | None. Risk in fact 8 | D82, D42 | BookingImporterTests |
| Models/Inbox/UnprovenBookings.swift:41-43,57 | question | compare | ASCII digits only, plus ignored | Use one canonical compare. Same results for canonical values | D82 | UnprovenBookingsTests |
| Models/Inbox/MailboxClientMatcher.swift:51-79 | sealed items | compare | ASCII digits only, "+" ignored | "5511981234410" equals "+5511981234410" today. Decide on purpose (Q7). Text like "+55 11 98123-4410 ext" also equals | D82, SEC-03, SEC-04; never by ending | MailboxClientMatcherTests:64-107; :82 and :104 need the formatted text to match |
| Managers/Mailbox/MailboxClientResolver.swift:18-34 | feeds it | compare | typed phone from sealed item | None | | |
| Models/Inbox/MailboxMessage.swift:58 | typed phone of a data request | consumer | Free text | Keep as text; show LTR | hint only | |
| Screens/Alerts/Cards/MailboxRequestCard.swift:34,116,141-171,206 | Tell button | link | Uses number on file, or typed if it agreed. Typed text can then go to wa.me through digit cleaning | Link only from a strictly canonical string | SEC-04 | MailboxAlertsTests |
| Screens/Alerts/AlertsViewModel.swift:136-148; BookingActivity.swift:70; BookingAttemptAlert.swift:17 | client by phone | compare | Exact string | None | | BookingActivityTests |
| Models/Plan/HeldNewClients.swift:46-57 | held requests | compare | Trim, exact | None | D61 | HeldNewClientsTests |
| Screens/Inbox/Support/CancelsOftenLookup.swift:13-32 | chip | compare | Removes whitespace, exact | None | | CancelsOftenLookupTests |
| Screens/Inbox/BookingRequest/BookingRequestViewModel.swift:127-143,301 | request | compare | Trim, exact | None | D61, D82 | BookingRequestViewModelTests |
| Models/Client/ClientMerger.swift:25,39 | merge | compare | Trimmed exact text | None | asks, never guesses | ClientMergerConflictsTests |
| Models/Client/ClientSearch.swift:40-61 | search | search | Partial digits. "+", "-", "(", ")", "." allowed | Keep. Two words "98123 4410" are matched one by one | search is not identity | ClientSearchTests:45-58 |
| Models/Plan/RegistrationClaim.swift:14-21 | old queue item | consumer | Trim. Dropped unsent (OutboundAction:33-35) | None | | |
| Models/Inbox/ClientServerDeletionPlan.swift:14-23; Managers/Clients/ClientDataDeletionService.swift:64 | delete on server | producer | Trim, exact | None | D30, D74 | ClientServerDeletionPlanTests |
| Models/Booking/ManualBookingRegistrationRule.swift:13-16 | send manual visit | compare | Any text that is not empty | Maybe "canonical"; a bad old phone fails on the server today | agenda works without server | ManualBookingRegistrationRuleTests |
| Managers/Messaging/ClientLinkService.swift:109-128; Screens/Main/Support/InboxServices.swift:115-160; NewAppointmentViewModel.swift:237 | manual booking | producer | Sends phoneE164 or "" | None | D-E | |
| Managers/Booking/VaultPublishingSource.swift:60; Models/Booking/Publishing/PublishPayloads.swift:92-94 | page number | producer | ClientWhatsApp.published | Stricter valid (first digit 1-9) | | PublishWhatsAppPayloadTests:33 |
| Models/Agenda/RemindersReady.swift:23-28; Models/FollowUps/FollowUpQueue.swift:136 | can be reached | compare | Not empty | None | | RemindersReadyTests |

### 1e. Links

| Place | What | Today | Must change | Tests |
|---|---|---|---|---|
| Models/Messages/MessageLinks.swift:22-26 | digits(ofE164) | "+" first, then digitsOnly, 8 to 15 | Accept only ^\+[1-9][0-9]{min-1..14}$ | MessageLinksTests:38-61 |
| MessageLinks.swift:29-40 | wa.me, sms: | from digits | same | :12-56 |
| Managers/Clients/PhoneLauncher.swift:12-23 | tel: | same cleaning | Same single check as above | PhoneLauncherTests |
| Models/Messages/MessageDispatchPlan.swift:32-42 | WhatsApp, SMS, share | share always works | None | MessageDispatchPlanTests |
| Managers/Messaging/MessageService.swift:50-53 | all messages | via plan | None | |
| Callers of digits(): MessageClientViewModel.swift:75; ClientMessageViewModel.swift:72; RequestNextSteps.swift:32; MailboxRequestCard.swift:171 | show the button or not | follows | None | RequestNextStepsTests |
| Callers of telURL: ClientProfileViewModel.swift:81; ClientsViewModel.swift:135 | show Call | follows | None | ClientProfileViewModelTests, ClientsViewModelTests:236 |
| Senders: NewAppointmentViewModel+Messages.swift:58; WaitlistViewModel.swift:277; RunningLateViewModel.swift:121; NoShowMarkViewModel.swift:138; CancelAppointmentViewModel.swift:133; MessageClientViewModel.swift:220; BlockTimeViewModel+Tell.swift:33; ClientMessageViewModel.swift:200 | pass phoneE164 | None | their VM tests |
| BookingConfirmationView.swift:191,226 | shows Message if phone not nil | Not a link check | Use digits() so a bad number does not show a dead button | BookingConfirmationTextTests |

### 1f. Display, copy, export, hints

| Place | Today | Must change |
|---|---|---|
| Profile/Info/ClientInfoSection.swift:54-56 | shown(), selectable | Copy must give a clean number. D138: stays here |
| Profile/ClientProfileHero.swift:175-177 | phone is only a hint of Message and Call | Keep (D138). Hint holds bidi marks; clean with SpokenLabel |
| Form/ClientMergeConflictsView.swift:77 | shown() | None |
| Alerts/Cards/MailboxRequestCard.swift:206; BookingRequestContentView.swift:241 | shown() in a sentence | None |
| Account/AccountContentView.swift:251-256 | own formatter, no LTR marks | Use shown() |
| BookingSettings/Cards/ClientWhatsAppSection.swift:39-40 | own formatter, loads the bundle each draw, no LTR marks | Use shown() |
| Onboarding/Steps/ReadyStepView.swift:44-49 | own formatter, no LTR marks | Use shown() |
| SignInView.swift:169 | LTR marks | Hidden |
| LanguageRegion/Support/LocalePreview.swift:48 | sample from preset lengths | Use a metadata example, or it may show a fake number |
| Models/Export/ExportBundleBuilder.swift:27 and CSVTable.swift:33-38 | Raw E164; CSV guard lets + and digits pass | None. Round trip must stay |
| Client list row (Clients/Rows/ClientRow.swift) | No phone is drawn. D138's "list row keeps its own line" is the visits line | None |
| Calendar events, notifications, AI, diagnostics | Searched Managers/Calendar, Models/Integrations, Notifications, AI, Diagnostics, PDFRecordExporter: no telephone use found | Keep it so |
| Support/FormLinkShareSheet.swift:34 | Only the name of the share app, no phone | None |
| DEBUG seeds | +55 11 9..., +1415555NNNN, +55119NNNNNNNN | Check them against the pinned metadata |

## 2. Entry screens in detail

### Setup, About you, WhatsApp
- State: OnboardingViewModel.draft.clientWhatsApp (raw text, nil = untouched) and clientWhatsAppRegionCode. View only binds (AboutStepView:54-62).
- Country: her choice, else sign-in phone's, else business country (OnboardingViewModel:170-177).
- Dirty: none. Draft saved on every key (draft didSet :21-23, :316-319) as JSON in UserDefaults, per user (OnboardingProgressStore). Cleared at the end. The raw phone is in UserDefaults while setup is open.
- Errors: only on Continue (:119, :202-209). Cleared on typing. Other fields do not block.
- Focus: private to the field. No focus on the bad field.
- Keyboard: no toolbar. Scroll to dismiss (OnboardingStepLayout:52).
- Ids: onboarding.about.whatsAppField and .countryMenu. The error text has no id.
- Tests: OnboardingWhatsAppTests; AppleSignInUITests:68-94 (reads placeholder as empty value, types "12", replaces with "+5511977771234"); PrototypeShots+Entry:14.
- Progress from an older build has text and no country. New fields must be optional (see the note at OnboardingDraft:53).

### Settings, WhatsApp for clients
- State: ClientWhatsAppViewModel.number (text). Editor is shared and saves at once.
- Dirty: none. Leaving loses typed text with no question.
- Save: disabled only while saving. BookingSetupEditor.apply:39 skips when equal.
- Focus, keyboard toolbar: none. No scrollDismissesKeyboard on this screen (ClientWhatsAppView:22-46).
- Error under the field. Ids: clientWhatsApp.numberField, saveButton, hideButton, hiddenNotice, saveError.
- Tests: ClientWhatsAppViewModelTests, ToastTests, ClientWhatsAppUITests, PrototypeShots+MoreBusiness:102.

### New client (sheet; 3 doors: ClientsTabView:106, NewAppointmentContent:252, ClientPickerList:116)
- State: ClientFormViewModel.draft (a value). Country = business country.
- Dirty: draft compared with an empty ClientFormDraft (VM:95). Closing asks; swipe down is blocked when dirty (NewClientView:97).
- Draft is not saved to disk.
- Errors after the first Save (showsValidation, VM:38,248). Phone error and mismatch can show together.
- Duplicate notice under the confirmation, before e-mail.
- Focus: none moved. No scroll to the bad field and no toast on new (VM:336-342 shows the toast only for edit).
- Keyboard: scroll to dismiss. Save bar is above the keyboard (safeAreaInset :88).
- Ids: newClient.phoneField, .confirmPhoneField, .openExistingButton, .duplicateNotice.

### Edit client
- Same VM. draft and initial both come from rules.draft (VM:146-148). Confirm is prefilled.
- canSave only if dirty (:98). Save is in the bar. Archive and Undo archive also save the whole form (:220-222, :368-380).
- The edit can clear the phone. Clearing only the main field leaves the confirm full; no error, because the check is skipped (Rules:56-60).
- Bad fields: toast "Check the fields marked in red".
- Ids: clientEdit.phoneField, .confirmPhoneField, clientEdit.onlineBookingStatus.
- UI tests with phone fields: ClientsUITests (many), ClientDataDeletionUITests:23, AccountUITests:196, LayoutRoundChecksUITests:109, CommonTasksAccessibilityUITests:114, DeviceCheckUITests:110, IPadCompatibilityUITests:115, PrototypeShots+Clients:136. All find the field with app.textFields[id].

### Import
- No phone field. Mapping preview (ImportMappingView:82), choose list (ImportChooseView:36), skipped list.
- State: ImportClientsViewModel. Nothing is saved until import.
- Ids: importClients.* ; skipped rows importClients.skipped.<id>.
- Tests: ImportClientsViewModelTests, SpreadsheetTests, ContactsImportUITests, ImportClientsUITests. Fixture row "Daniela Rocha;123" must stay skipped.

### Hidden sign-in
- SignInView + SignInViewModel. UI tests still open it: AccessibilityAudit, SecondaryText, Lock, Onboarding, OnboardingAudit, IPad, PrototypeShots. Debug builds show it through LocalDevAuthProvider.
- Keep ids signIn.phoneField and signIn.countryMenu. Tests type "+14155552671" there.

### UI test helpers
- type(): tap then typeText (XCUIApplication+Onboarding:14-19).
- replaceText(): taps at 95% width, deletes value.count times (XCUIApplication+Clients:51-60). It needs the caret at the end and value to be the shown text. Extra deletes on an empty field must do nothing.

## 3. Where a format-only change could write or mark something changed

1. ClientFormRules.isDirty:161. "+55 (11) 98123-4410" to "+5511981234410" is dirty. Save then writes the client (ClientRegistrationService:98), iCloud gets a write, a toast says Saved. No switch is sent because E164 is the same.
2. New format of the prefill (new metadata) is safe only if draft and initial use the same formatter. If the field reformats its own text on appear, edit opens dirty.
3. A country value added to ClientFormDraft: set it in both draft and initial. If only draft has it, a new client opens dirty, close asks to discard and swipe is blocked.
4. resolvedPhone:182 needs the text to equal displayPhone(stored). A national prefill breaks it. Then an old odd number like +5511123 blocks the whole edit.
5. Any stored string rewritten (even +8109012345678 to +819012345678): OnlineBookingSwitch sends 2 actions for a stopped client, duplicates and no-show marks point at another phone.
6. Duplicate notice (VM:118-122) vanishes when the text is reformatted. The notice must follow the value.
7. Onboarding: a field that writes back formatted text on appear turns nil into typed (setClientWhatsApp:179-186). With a sign-in phone, an accidental "" means "show none" and is stored as "" (ClientWhatsApp:35).
8. Every key in setup already saves progress. A second write per key (text then format) doubles it. Only write when text or country changed.
9. ClientWhatsAppViewModel.save with untouched text: with stored nil and a sign-in phone it stores E164 (a real change of meaning, page payload equal). If the new parser refuses an old stored number, Save now fails. Keep untouched = accept.
10. Publish: PublishingService:273 sends only if the payload changed. Same E164 = no send. A changed canonical or a nil from a stricter valid() = one publish that removes the number.
11. Programmatic text change calls edited() (ClientWhatsAppView:53) and drops the Saved label. Formatting after save must not call edited().
12. Outbound queue on disk: pending phones compare by exact string (OnlineBooking:33). Do not normalize while reading.

## 4. Digit filters that change the destination (worked out by reading)

| Where | Input | Result |
|---|---|---|
| PhoneNormalizer:27 | BR "(11) 3123-4567 ramal 9" | +5511312345679 |
| same | BR contact "11 3123-4567,,9" (pause) | +5511312345679. Contacts are not split |
| same | BR "＋33 6 12 34 56 78" | +5533612345678 |
| same | BR pasted from our own record with U+2066 | +5533612345678 |
| same | BR "tel:+33-6-12-34-56-78" | +5533612345678 |
| :30 | BR "0011912345678" | +11912345678 (US) |
| :57 | JP is not a preset; only + text passes. "+81 090 1234 5678" | +8109012345678 |
| :57 | PE "01 421 1234" (Lima, trunk 0, preset has none) | +51014211234 |
| :57 | AR "15 1234-5678" (no area code) | +541512345678 |
| :45 | "+999 12345678" | +99912345678 |
| Import | BR cell "5.5119123E+12" (spreadsheet damage; digits 5511912312) | +555511912312 |
| Import | IT "212345678" (lost zero of 0212345678) | +39212345678 |
| Import split | BR cell "11 3123-4567,9" | +551131234567, ",9" lost in silence |
| Links | "+55abc11912345678" | wa.me/5511912345678 |
| Links | "+5511912345678x9" | tel:+55119123456789 |
| Links | "+0123456789" | links are made |
| ClientFormRules:62 | "+11912345678" and "11912345678" | treated as equal |
| ClientFormRules:62 | "٠..." digits and ASCII digits | treated as different |
| MailboxClientMatcher:77 | "+55 11 98123-4410 ext" | equals the plain number |
| OnboardingViewModel:195 | PT text, then Country = Spain | +34912345678 |

Valid numbers refused today (read): DE "030 1234567" (9 digits), AT "01 5123456" (8), IE "01 123 4567" (8), US "1 415 555 2671", AR "011 15 1234-5678".

## 5. Editing: which approach

SDK checked: iPhoneSimulator27.2 headers. App minimum is iOS 26.
- SwiftUI TextField(text:selection:prompt:) exists with TextSelection (String.Index ranges, can be several ranges).
- UITextFieldDelegate has textField(_:shouldChangeCharactersInRanges:replacementString:) from iOS 26. The old one-range method is being retired. Use the new one.

What any approach must handle:
- Caret: count digits before the caret, format, put it after the same count. Know the direction for Backspace and Delete.
- Backspace on a separator removes the digit before it. Delete removes the digit after it.
- Replace a selection, select all, cut, clear.
- Paste and drop: a whole value. Parse "+..." and plain tel:+. Keep bad text visible. Limit the size (say 64 characters) with an error, never cut.
- Two ranges at once (bidi selection): refuse or merge them in order.
- Undo and redo: one step for one action. Setting text from code may empty the undo list in both UIKit and SwiftUI: not checked.
- Composition (marked text) on a hardware keyboard: no formatting until it ends.
- AutoFill: arrives as one insert, often "+55 ..." or national. telephoneNumber content type stays. With +, sync the country.
- The phone pad has + * # and "," and ";" keys. They can be typed. Refuse at check time with a reason.
- "+" typed as first character: text stays international while the code is not complete. "+5" must not jump to a country. At "+55" move to BR. At "+1" keep CA if CA was chosen.
- Country change: never drop digits. National text keeps its digits and reformats.
- Screen value stays LTR in Arabic. Digits become Western while typing (LocaleDigits:9-11: numbers she types are Western).
- Old text must not come back when metadata loads late or when SwiftUI redraws.
- Dynamic Type, Bold Text, Increase Contrast, VoiceOver: no announcement per key.

Option 1, SwiftUI TextField(text:selection:). Good: native focus, styles, prompt, ids; repo prefers it. Weak: the binding gives only the new full text. Backspace must be guessed from the old selection. No marked-text state. No paste hook. Undo after a code change is not in our hands. String.Index values of the old text are invalid after formatting, so text and selection must change together.

Option 2, UIViewRepresentable with UITextField. Good: exact ranges and replacement, markedTextRange, undoManager, paste. Weak: we must copy focus, Dynamic Type font, colors, the 52 pt look, the wrapped prompt, and connect @FocusState ourselves. The repo has 6 representables, none for text.

Recommended: Option 2, kept small (about 150 lines), because the brief asks for undo, composition and separator deletion, and those are the parts SwiftUI does not expose. First spend one short test on Option 1 with a fixed list: end typing, middle insert, both deletes at a separator, replace, paste, undo/redo, hardware composition, AutoFill, RTL. If it passes all, use Option 1. If not, the failed items are the "shown gap" CLAUDE.md asks for and go in the file comment.

Either way, all rules live in a pure type, PhoneEditing: (old text, ranges, replacement, country) -> (new text, caret, country, value). The view is thin. Unit tests cover the rules with no simulator.

Look: copy BelloTextField (DesignSystem/Components/BelloTextField.swift:52-79): label metaStrong ink2, body font ink, 52 pt, Palette.sunken, Radius.input, fieldBorder(focused:error:), coralText error, hint = error. It must keep the wrapped prompt (View+FieldPrompt.swift:13) which PhoneNumberField lost. At accessibility sizes stack country over number (as BelloTextField grows there, :85-101). Element type must stay textField and the same id must be on it.
DesignSystem may not import Managers or Screens. So the bare text view goes in DesignSystem/Components, and the country + number field stays in Screens/Shared/Fields.

## 6. Risks and questions, with my answer

| # | Question | Answer |
|---|---|---|
| Q1 | Old wrong numbers (JP zero, PE zero, AR without 9) no longer match new bookings. A twin client and a registration appear | Never rewrite. Keep strict equality. She sees two clients and may merge (it exists). Write it in docs. Optional later: a "looks like" hint, never automatic |
| Q2 | Library or generated metadata? | Generated snapshot from libphonenumber, same file for app, web, server, made by one script. Plain Swift in Models, loader in Managers. If the plan picks a Swift library instead, wrap it in Managers/Phone behind a protocol. iOS binary size of either: not checked |
| Q3 | Where is the protocol? | Models/Phone/PhoneParsing (pure, Sendable). Rules get it through init. Default = bundled. Tests today build RegionCatalog(presets: []) (ClientFormViewModel:67), so the phone data needs its own default |
| Q4 | Link check: strict or metadata? | Structure only: plus, first digit 1-9, digits, max 15. No metadata, so an old valid contact keeps its link |
| Q5 | Minimum length for links? | Keep 8 until the 3 layers change together, then one shared constant. Also used by PhoneFormatter.shown and ClientWhatsApp.valid |
| Q6 | Edit of a client who already shares a phone is blocked on any edit (VM:265, gate:95-97) | Yes for two clients with the same stored phone: the form always refuses. Check otherOwner only if the phone value changed. The gate matches same id first, so it allows it. This fits "unrelated edits stay possible" |
| Q7 | Mailbox compare ignores "+" and text | Keep accepting formatted text (tests :82, :104) by strict parse of the international text. Refuse text with other words. No-plus text becomes a mismatch, so nothing is sent: safer. Put it in the D82 note |
| Q8 | Import: mobile number has an extension and another number is valid | Keep the row visible as "needs a look" only when the first mobile is refused for unsupported text. If a plain bad number like "123" is refused, use the next valid one as today (test :37) |
| Q9 | Comma in a spreadsheet cell | Split first. A piece with fewer than 5 digits after a comma or semicolon is an extension or pause: row is invalid with that reason. Longer pieces are separate numbers |
| Q10 | Scientific notation | A cell that matches digits.digitsE+NN is invalid with its own reason. Lost leading zero cannot be seen; the metadata refuses most |
| Q11 | 00 prefix | Keep 00 only for countries whose international prefix is 00 in the metadata. BR carrier forms ask for +country. The existing test uses ES, which is fine. "0011912345678" in BR must fail |
| Q12 | Setup: whose country when she changes the business country? | Fix the phone country at the first typed character. Later business changes do not touch it. Old saved progress with text and no country: take the business country saved in that draft, once, at load |
| Q13 | Settings: what does country start with? | Stored number's country; else business country. Odd stored number: show international text, no country forced |
| Q14 | +1 stored number: US or CA? | Decide by area code from the metadata. If it is not clear, keep the person's choice; on reload show by area code |
| Q15 | Are confirm country and phone country two controls? | One control. The confirm field uses the same country, unless its text starts with + |
| Q16 | UIKit focus and first bad field | Add one FocusState enum in ClientFormFields. Move to the first bad field on Save and scroll to it. New client has no toast today, so this is its only sign |
| Q17 | No key closes the phone pad (a UI test comment says so, ClientsUITests:116) | No custom toolbar. Scroll closes it; add scrollDismissesKeyboard to the settings screen. Next/Done toolbar would be new UI: ask only if testing shows need |
| Q18 | Bello label says WhatsApp and prompt says Mobile number, but fixed lines are valid | Copywriter decides. Keep label; the hint becomes a country example |
| Q19 | Country list in a sheet inside a sheet (new client) | Use ChoiceListView in a sheet (D108), as "searchable". NewClientView has a NavigationStack, setup has one without a bar, so a sheet is the same everywhere |
| Q20 | Privacy: raw phone in UserDefaults during setup | Exists today. Do not add more. Cleared at the end |
| Q21 | ClientFormRules has the "ZZ" no-region preset | Replace with optional country; field shows "Choose country" |
| Q22 | Copy from the record | Give a Copy that returns the plain international text, and make the parser accept marks at the edges |
| Q23 | PhoneNumberField used in DesignSystem previews, snapshots | Add a snapshot suite: the field has none today |
| Q24 | Prototype rows (docs say real captures) | New look of 4 screens needs new captures after merge. Out of this map |

## 7. Split of the iOS work

Rule: one person per file. xcstrings, DESIGN.md, docs/02-DECISIONS.md, PROGRESS.md and project settings belong to the coordinator. Each slice gives its list of new string keys; the copywriter adds them in one pass.

Order: S1, then S2 + S3 + S4 together, then S5 and S6.

S1 Engine (no UI)
- New Models/Phone/: PhoneParsing, PhoneCountry, PhoneCountryCatalog, PhoneNumberValue (canonical check), PhoneParseFailure, PhoneInputCleaner, PhoneAsYouType, PhoneEditing. Loader in Managers/Phone/. Data in Resources/Phone/. Generator in scripts/ (shared with web: agree with its owner).
- Changes: Models/Locale/PhoneNormalizer.swift, PhoneFormatter.swift, Managers/Locale/PhoneFormatter+Bundle.swift, Managers/Locale/RegionCatalog loader only if needed. RegionPreset stays.
- Keep the old API names as thin callers so other slices compile.
- Tests: PhoneNormalizerTests, PhoneFormatterTests, new PhoneEditingTests, shared fixture tests (24 countries + CA, JP, FI, NL), size and speed limits, LocalePreview sample.

S2 Links, compare, display
- MessageLinks, PhoneLauncher, ClientWhatsApp.valid, MailboxClientMatcher, UnprovenBookings, OnlineBookingSendState, ManualBookingRegistrationRule, AccountContentView, ClientWhatsAppSection, ReadyStepView (text line only), ClientInfoSection, ClientProfileHero, BookingConfirmationView, LocalePreview.
- Note: OnlineBookingSendState.shownOnEdit changes its signature; S5 calls it. S2 keeps the old one until S5 is in.
- Tests: MessageLinksTests, PhoneLauncherTests, PublishWhatsAppPayloadTests, MailboxClientMatcherTests, UnprovenBookingsTests, ClientInfo copy test. Untouched-rule tests for ClientDuplicateRules, BookingImporter, OnlineBookingSwitch stay green with no edit.

S3 Field
- PhoneNumberField, CallingCodeMenu (becomes the country button and its sheet), PhoneFailureText, new DesignSystem/Components/PhoneTextInput, new PhoneCountrySheet. SwiftUI test first (section 5).
- Keep ids: <id>, <id>.countryMenu; add <id>.error and <id>.countryList.
- UI helpers: XCUIApplication+Onboarding.swift, +Clients.swift.
- Tests: snapshot suite (14 languages, themes, text sizes, RTL), contrast, PhoneFieldUITests on one small debug screen or on settings.

S4 Import
- ImportPhoneRules, ImportColumnMapper (if needed), ImportRowIssue, ImportClientMapper, ImportClientsViewModel (phoneText), ContactCandidateMapper, FixtureImportFileReader.
- Tests: ImportPhoneRulesTests, ImportClientMapperTests, SpreadsheetTests, ImportClientsUITests with an extension row. Rows keep order; 2,000 row speed stays.

S5 Client form
- ClientFormRules, ClientFormDraft, ClientFormFields, ClientFormViewModel, NewClientView, ClientEditView, ClientEditBookingSection.
- Work: country in the draft, untouched flag, value-based dirty and duplicate, confirm compare, otherOwner only on change (Q6), focus to first bad field.
- Tests: ClientFormRulesTests, ClientFormViewModelTests, ClientEditViewModelTests, ClientFormToastTests, ClientsUITests, ClientDataDeletionUITests. Add: format-only edit is not dirty and makes no save call; old odd number survives a name edit; the US/BR equal-digit case.

S6 Setup, settings, hidden sign-in
- OnboardingViewModel, OnboardingDraft, AboutStepView, ClientWhatsAppView, ClientWhatsAppViewModel, SignInView, SignInViewModel (reuse only).
- Work: Q12, Q13, the "+" prefill, keyboard dismiss on settings, untouched save.
- Tests: OnboardingWhatsAppTests (country changed after typing; resume of an old draft), ClientWhatsAppViewModelTests (empty prefill, untouched odd number, equal value makes no publish), ClientWhatsAppUITests, AppleSignInUITests:68, SignInViewModelTests.

Seam: ReadyStepView is S2 only, ClientWhatsAppSection is S2 only, so S6 must not edit them. ClientWhatsApp.setupChoice and valid are one file: S2 owns both; S6 asks for changes.

## 8. Not checked

- The line numbers were taken at e81d4897. HEAD is now c7691b1f. Files changed between the two: docs/PROGRESS.md.
- Server schema and web code (other maps).
- Behaviour of SwiftUI selection, undo and AutoFill on a real iPhone.
- What iOS copies from a selectable Text with bidi marks.
- Real vault data with non-canonical phones.
- Size of any metadata or library in the app.
- Full text of docs 04, 06, 07, 13 and 16; only code and the decision rows were read.
