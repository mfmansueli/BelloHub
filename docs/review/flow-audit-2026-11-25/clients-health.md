# Flow-completeness audit: Clients and health papers (CLIENTS-HEALTH)

Auditor scope: iOS Screens/Clients (list, profile tabs, new/edit, merge, archive, delete, import, knowledge), Screens/Health (4.5 folder, consents, patch tests, 6.14), Shared/Registration (D42), Shared/Fields, Shared/Naming; Managers Clients/Import/Documents/Forms/Mailbox/Export (per client). Read-only, by code reading. Date 2026-11-25, branch main (fc50aa8).

Confidence legend: confirmed = traced in code; likely; needs-device.

## 1. Flow map (short)

### 2.2 Clients list (ClientsView.swift, ClientsViewModel.swift)
| Element | Effect | Purpose reached? |
|---|---|---|
| Toolbar Add / Import (ClientsView.swift:186-198) | NewClient sheet / Import sheet (ClientsTabView.swift:45-50) | yes |
| Row (ClientsView.swift:155) | push profile | yes |
| Filter chips incl. Archived (ClientListFilter.swift:38) | narrow list | yes |
| Search (ClientsView.swift:150) | ClientSearch | yes (archived never matched outside the Archived chip, no hint) |
| WinBack strip (WinBackStrip.swift:8-10, ClientsView.swift:123) | plain text, no tap | no: AgendaRoute.winBack exists and is registered on this stack (ClientsTabView.swift:40, AgendaDestinations.swift:16) |
| Empty state Add / Import (ClientsView.swift:74-92) | sheets | yes; "Share your link" CTA of HANDOFF 2.2 missing |
| Error state Retry (ClientsView.swift:94-103) | refreshAsync | partial: listeners are not restarted after a failed start (ClientsViewModel.swift:94-96) |
| Rows: swipe/context menu | none | n/a (Call/Message/Book only from profile) |

### 4.1 Client profile (ClientProfileView.swift, ClientProfileHero.swift)
| Element | Effect | Purpose? |
|---|---|---|
| Message (Hero:67) | AgendaSheet.clientMessage(.general) | yes (hand-off, other auditor) |
| Call (Hero:71) | PhoneLauncher, failure alert | yes |
| Edit (Hero:75, menu :169) | push 4.3 | yes |
| Register visit (ClientProfileView.swift:113) | treatment flow | yes |
| Menu Book / Incident / Export (:173-184) | sheets | yes |
| SessionPlanCard (SessionPlanCard.swift:8-10) | not tappable | no: AgendaRoute.sessionPlan exists (AgendaRoute.swift:20) |
| Hero chip "N no-shows", Habits rows | not tappable | no: AgendaRoute.noShowHistory exists |
| History: visit card | VisitDetail | yes; pending record "Fill in" -> flow: yes; not-held booking row: no tap |
| History empty state (ClientHistorySection.swift:21) | no CTA (Register visit is above) | ok |
| Photos: filter, Compare (ClientPhotosSection.swift) | compare sheet | yes; tap photo -> visit detail (linked) / nothing (unlinked, :166-169); no single-photo viewer |
| Info: Edit details / Book / Knowledge edit (ClientInfoSection.swift:22-29) | push / sheet / push | yes |
| Info: "Next" tile (ClientInfoSection.swift:56-77) | not tappable | no: cannot open the upcoming appointment |
| Documents: consent row (ClientDocumentsSection.swift:51-53) | opens 4.5 (not the record) | partial |
| Documents: client health form row (:119-138) | not tappable | no |
| Documents: "Manage health and consents" (:32-37) | push 4.5 | yes, but it is the only door to 4.5 |
| Sharing/portfolio cards (:79-106) | counts only | partial |

### 4.2 NewClient / 4.3 Edit / merge / delete
| Element | Effect | Purpose? |
|---|---|---|
| Save (NewClientView.swift:111) | register -> profile / duplicate notice / paywall | yes, paywall return partial (no auto-retry) |
| Import many at once (:43) | Import sheet | yes |
| Duplicate "Open existing" (ClientFormFields.swift:89) | Clients tab: push existing; ClientRecordScreen: pops to the CURRENT profile (ClientRecordScreen.swift:46) | inconsistent |
| Archive / Restore (ClientEditView.swift:164-176) | save + archived/restored | yes (silently no-op when another field is invalid, ClientFormViewModel.swift:214) |
| Stop online booking toggle (ClientEditBookingSection.swift:24-47) | saved in vault only | NO: never sent to server (see F-02) |
| Merge (ClientEditView.swift:177, ClientMergeSheet) | repository.mergeClient | yes |
| Export data (ClientEditView.swift:181) | ExportRecord sheet | yes (content gaps F-09) |
| Delete data (ClientDeleteDataRow.swift) | vault cascade + OutboundQueue | yes; future appointments deleted silently (F-10) |

### 4.4 Knowledge: Add/delete/reorder/saved options/Done/Cancel: yes. Entries cannot be edited in place (delete + re-add). Allergies are not editable here or anywhere (F-01).

### 4.5 Health folder (ClientHealthContentView.swift)
| Element | Effect | Purpose? |
|---|---|---|
| Add health form / Add consent (ConsentsCard.swift:101) | ConsentRecordSheet | yes |
| Consent row -> edit/delete sheet | yes |
| Add photo of paper (ConsentRecordSheet.swift:136) | PhotosPicker (library only) | partial: no camera / document scan (F-05) |
| Document preview (ConsentDocumentPreview.swift) | 260 pt inline, no full-screen/zoom/share | partial |
| Record patch test (PatchTestCard.swift:63) | PatchTestSheet | yes; rows not tappable: no edit/delete, no "pending result" (F-08) |
| Answers section (HealthHistoryCard) | latest form only | partial: older forms unreachable |
| "Send form again" (HANDOFF 4.5) | absent | spec gap |

### 4.6 Import: complete (sources, contacts picker with restricted->Settings, CSV mapping, choose, result, paywall, "Import the rest" after plan). "Other booking apps" is honest "Coming soon" non-button. "Send my booking link" after import (HANDOFF) missing.

### 6.14 FormTemplates: load/error/retry/toggles/months/save: yes; questions are published (PublishPayloads+Intake.swift:13). "Preview as client" (HANDOFF) missing.

### Mailbox hand-off (MailboxService.swift, Alerts/Cards/MailboxAlertCards.swift)
| Item | Where it lands | Purpose? |
|---|---|---|
| Intake form | imported into vault (MailboxService.swift:193-227); Alerts card "Added to your clients' records: N" with only "Done" (MailboxAlertCards.swift:25-38) | partial: no client name, no link to the form although HealthFormImport has clientID/formID |
| Check-in (incl. "reaction" + photo) | Alerts card, in memory; "Handled" only (:43-54) | no: no client named, no link to record/incident/message, photo lost on handled |
| Data request copy/delete | Alerts card text "Export or delete the data from the client's profile" (:107-115) | partial: no button to the matched client, export lacks client-submitted data |

## 2. Findings (most severe first)

### CLIENTS-HEALTH-01 · P1 · Allergies can never be entered: safety notices stay empty
- Evidence (confirmed): `Client.allergies` (Models/Client/Client.swift:30) has no writer in app code. KnowledgeSection has only sensitivities/preferences/recurringRequests (Screens/Clients/Support/KnowledgeSection.swift:10-40); ClientFormRules/NewClient/Edit never set it; Health 4.5 has no allergy editor; MailboxService does not copy intake allergy answers into it (MailboxService.swift:204-208). Only ClientMerger unions it (ClientMerger.swift:30) and DEBUG fixtures set it. Readers: ImportantNoteCard (ClientProfileView.swift:110), Appointment allergy notice (AppointmentContentView.swift:84), BeforeYouStart (:126), PreVisitChecklist, export (RecordExportSelector.swift:46). The agent note clients-ui.md says "allergies stay with the health screen (4.5)" but D60 removed that.
- Impact: an esthetician knows Ana is allergic to latex; there is nowhere to write it, so the coral allergy warning before every visit never appears; the doctor's export never lists it.
- Fix: add an "Allergies" list to 4.4 (add a `.allergies` case to KnowledgeSection with rose/coral styling and OptionContext) or an allergies card on 4.5; optionally offer "Add to allergies" from a web intake whose allergy answer is yes (HealthHistoryCard). Tests in ClientKnowledgeViewModelTests. Size S-M. Deps: none.

### CLIENTS-HEALTH-02 · P1 · "Stop online booking" is never sent to the server
- Evidence (confirmed): toggle at ClientEditBookingSection.swift:24-47 saves `onlineBookingStopped` through register only. `BookingRepository.setOnlineBookingStopped` (Managers/Booking/BookingRepository.swift:28, RemoteBookingRepository.swift:45) has no caller; OutboundAction has no such kind (Models/Inbox/OutboundAction.swift:13-35). Server enforces it (firebase/functions/src/lib/rules.ts:178, owner/setOnlineBookingStopped.ts). Same for "Allow online booking again" on NoShowHistory (NoShowHistoryViewModel.swift:115). The hint text promises "On your booking page the message reads: Please message X to book".
- Impact: she blocks a client who keeps no-showing; the client books online the same evening anyway.
- Fix: new `OutboundAction.Kind.setOnlineBookingStopped(phone:stopped:)` enqueued when the flag (or the phone of a stopped client) changes; call it from ClientFormViewModel.persist after `.updated` (or centrally in ClientRegistrationService.register comparing old/new) and from NoShowHistoryViewModel. Show a pending/failed state if the client has no phone (server is keyed by phone). Size S-M. Deps: backend already exists.

### CLIENTS-HEALTH-03 · P1 · Health forms from the web arrive but she cannot find whose
- Evidence (confirmed): Alerts card shows only a count and "Done" (Screens/Alerts/Cards/MailboxAlertCards.swift:25-38) although `HealthFormImport` carries clientID and formID (Models/Inbox/HealthFormImport.swift:10-16). Notification is generic by design and tapping opens the inbox (AppDelegate.swift:58-64). In the profile, the client form row is not tappable (ClientDocumentsSection.swift:119-138) and 4.5 shows only the latest form's answers (ClientHealthViewModel.swift:117).
- Impact: "A client sent a health form" arrives before tomorrow's first-timer; she has to open profiles one by one to find it.
- Fix: list each import as a row "Health form from <name>" (name inside the app only) that pushes `AgendaRoute.clientRecord` / ClientsRoute.health; mark seen per item instead of all at once (MailboxService.markImportsSeen). Make form rows in Documents open 4.5 scrolled to that form; add a picker of older forms in HealthHistoryCard. Size M. Deps: none.

### CLIENTS-HEALTH-04 · P1 · Check-ins and data requests have no way into the client's record
- Evidence (confirmed): check-in card (MailboxAlertCards.swift:43-54) shows feeling/note/photo with only "Handled"; no client name (MailboxMessage has bookingId, MailboxMessage.swift:20), no "Open record", "Log reaction" (RecordSheet.incident exists, RecordRoute.swift:20), "Message", or "Save photo to record"; the photo is memory-only and gone when handled (MailboxService.swift:23, :135-138). Data request card tells her to go to the profile (MailboxAlertCards.swift:107-115) but has no button; matching by phone is possible (MailboxService.clientID logic :231-252).
- Impact: a client reports a reaction with a photo; the professional marks it handled and the evidence and the incident never reach the record (clinical/legal risk). A GDPR deletion request needs a manual search.
- Fix: resolve the client (bookingId -> appointment -> clientID, else phone) in AlertsViewModel; add buttons: Open record, Log reaction (pre-filled incident with the check-in note and optional photo saved as an incident/visit photo), Message; data request: Open record -> Export / Delete (ClientEditView rows), then auto-mark handled after delete. Size M. Deps: other auditor (home-inbox) owns Alerts.

### CLIENTS-HEALTH-05 · P1 · No way to view a single photo full size; RecordHistory (4.7) unreachable
- Evidence (confirmed): Photos tab tile tap opens the visit or does nothing for unlinked photos (ClientPhotosSection.swift:166-169); VisitPhotosCard has only Add and Compare (Screens/Records/Visit/VisitPhotosCard.swift:35-41). The only single-photo viewer, PhotoDetailSheet (with visibility controls), lives in RecordHistoryContentView.swift:27, and `RecordRoute.history` is never constructed (only destinations, RecordDestinations.swift:13/24, and DEBUG HealthDebugRoute.swift:23). Spec 4.1 "Vai para RecordHistory".
- Impact: before/after photos are the core of an aesthetics record; she cannot zoom a photo to show the client, nor change "share with client / portfolio" on a locked visit.
- Fix: open PhotoDetailSheet (move it to Screens/Shared/ or Records/Components) from Photos tab tiles and VisitPhotosCard; add "Record history" to the profile actions menu (RecordRoute.history). Size S-M. Deps: records auditor.

### CLIENTS-HEALTH-06 · P1 · Signed papers cannot be photographed in the app (privacy leak path)
- Evidence (confirmed): ConsentRecordSheet offers PhotosPicker and file importer only (Screens/Health/Sheets/ConsentRecordSheet.swift:135-146); the app already has a camera pipeline (Managers/Treatment/AVCameraCapture.swift, CameraCapturing.swift) but it is not used here; no VNDocumentCameraViewController anywhere.
- Impact: to keep the anamnesis she must use the system Camera, so a signed clinical paper sits in her personal (often iCloud-shared) photo library, against docs/06 "clinical data never leaves the vault"; extra steps on every first visit.
- Fix: add "Scan paper" using VisionKit document camera wrapped in a Manager (`DocumentScanning` protocol, Managers/Documents/) producing a PDF or JPEG through ConsentRecordViewModel.attachFile/attachPhoto; keep PhotosPicker as secondary. Also full-screen viewer for the attached document. Size M. Deps: none.

### CLIENTS-HEALTH-07 · P2 · New client requires phone AND email (typed twice) but import does not; doc comment contradicts code
- Evidence (confirmed): ClientFormRules.swift:56-78 adds phoneMissing/emailMissing for new clients and requires confirm fields; header comment :11-14 says both are optional. Introduced in 33d22d4 ("Enforce mandatory client email and phone"). Import accepts rows with no phone and no email (ImportClientMapper), edit of such a client passes (original != nil).
- Impact: a walk-in or elderly client without e-mail cannot be added by hand (only through import or a fake address); typing both twice slows every registration.
- Fix: owner decision; if mandatory email is for the manual-booking e-mail, require it only in "Save and book" or when booking, not to create the record. Update the doc comment either way. Size S.

### CLIENTS-HEALTH-08 · P2 · Patch tests cannot be edited, deleted or recorded as "waiting for result"
- Evidence: PatchTestRow has no action (Screens/Health/Rows/PatchTestRow.swift); PatchTestViewModel creates only (Sheets/PatchTestViewModel.swift); default result `.noReaction` (Support/PatchTestDraft.swift:14); PatchTestResult has no pending case.
- Impact: she applies the test, the result is known in 48 h; she must either wait to record it or record "no reaction" prematurely, and a typo stays forever. The pre-visit check reads these (PreVisitReader).
- Fix: tap row -> same sheet in edit mode with Delete; add `pending` result (Models/Health/PatchTestResult.swift) shown as "Read result on <date>", and have PatchTestStatus treat pending as needs-attention. Size S-M.

### CLIENTS-HEALTH-09 · P2 · Export for a client's data request omits what she sent
- Evidence: RecordExportContent has health (allergies, sensitivities, note), consents (label/date), treatments, incidents, photos (Records/Support/RecordExportContent.swift:10-34); no HealthForm answers, patch tests, preferences/knowledge. Data request card points to this export (MailboxAlertCards.swift:111).
- Fix: add "Health forms she sent" (answers via HealthAnswerSummary) and patch tests to RecordExportSelector/RecordExportDocumentBuilder behind an option. Size M. Deps: legal wording (owner).

### CLIENTS-HEALTH-10 · P2 · Deleting a client silently deletes her upcoming appointments
- Evidence: cascade deletes .appointment (Managers/Persistence/SwiftDataClientRecordRepository+Clients.swift:42-48); ClientDataDeletionService queues server deletion of bookings (ClientDataDeletionService.swift:34-38); dialog text mentions visits/records/photos only.
- Fix: count future appointments in ClientDeleteDataRow and say "Her 2 upcoming appointments are cancelled too" with an optional "Message her" hand-off. Size S.

### CLIENTS-HEALTH-11 · P2 · Profile dead ends to existing screens (WinBack, SessionPlan, NoShowHistory, next appointment)
- Evidence: WinBackStrip plain text (WinBackStrip.swift:8-10) though AgendaRoute.winBack is registered (ClientsTabView.swift:40); SessionPlanCard "no tap until it exists" (SessionPlanCard.swift:8-10) but SessionPlanView exists (AgendaDestinations.swift:17); no-show chip / habits not tappable while NoShowHistoryView exists (:18), reachable only from Appointment (AppointmentContentView.swift:266-272); Next tile not tappable (ClientInfoSection.swift:56-77); no "Start a session plan" for a client without an appointment. Not-held booking rows not tappable.
- Fix: wrap in NavigationLink(value: AgendaRoute...) (all stacks already have agendaDestinations; ClientRecordScreen pushes onto the host stack). Add "Session plan" and "No-show history" to the profile menu. Size S.

### CLIENTS-HEALTH-12 · P2 · Health screen buried; health status row is dead code
- Evidence: HealthConsentRow (Profile/HealthConsentRow.swift) is never rendered; snapshot.health is computed (ClientProfileBuilder.swift:29) for nothing; 4.5 is reached only through Documents tab -> bottom "Manage" button (ClientDocumentsSection.swift:32). Spec 4.1 shows "Health and consent · Signed Sep 12".
- Fix: render HealthConsentRow (with review-due state) under ImportantNoteCard or in Info; or delete it and ClientHealthSummary. Size S.

### CLIENTS-HEALTH-13 · P2 · "Open existing profile" behaves differently outside the Clients tab
- Evidence: ClientRecordScreen.swift:46 `onOpenExisting: { _ in clientRoute = nil }` returns to the profile being edited; Clients tab pushes the existing one (ClientsTabView.swift:67). Merge from ClientRecordScreen pops to the same profile (fine), edit from Home/Calendar is the common path.
- Fix: set `clientRoute = .profile(id)` (ClientRecordScreen already handles .profile). Size S.

### CLIENTS-HEALTH-14 · P2 · Spec gaps on existing features (honest omissions now buildable)
- 4.5 "Send form again" (no per-client intake link from the app; only via a booking manage link) ; 4.2 "Send my booking link" and "Save and book appointment" (NewClientView.swift:8-11 says waiting for S8/S6, both exist now); 4.6 result "Send my booking link"; 2.2 empty state "Share your link" (ShareLinkView exists, BookingSettings/ShareLink); 6.14 "Preview as client".
- Fix: reuse BookingLinkCard / ShareLink and AgendaSheet.newAppointment(clientID:) after register. Size S each, "Send form" M (needs a backend intake link per client: owner/backend).

### CLIENTS-HEALTH-15 · P3 · Paywall return does not resume the save
- Evidence: NewClientView.swift:74 `.sheet(isPresented: $model.showsPaywall) { PaywallSheet() }` with no onDismiss; PlanView does not dismiss after purchase. Import handles it well (ImportClientsFlowView.swift:38, ImportClientsViewModel.swift:278-306).
- Fix: onDismiss -> refreshUsage and, if usage.isUnlimited, call save(). Size S.

### CLIENTS-HEALTH-16 · P3 · Copy says the app asks no health questions while it shows booking-page answers as "recorded in the app"
- Evidence: health.forms.footnote vs health.section.answers "Answers recorded in the app" used for client-sent forms (ClientHealthContentView.swift:120-125). Fix wording. Size S.

### CLIENTS-HEALTH-17 · P3 · Smaller items
- Archive tap is a silent no-op when another field is invalid (ClientFormViewModel.swift:213-214); scroll/notice needed.
- ConsentRecordSheet closes with unsaved changes without asking (ConsentRecordSheet.swift:22-26).
- Search in "All" never finds archived clients and gives no hint (ClientListFilter.swift:33).
- ClientsViewModel never restarts listeners after an initial failure (ClientsViewModel.swift:94-96).
- Dead code: ClientProfileViewModel.continueRequest (:87), HealthConsentRow.
- Knowledge entries not editable in place.
- Merge drops the other profile's phone, so the next web booking from that number recreates the duplicate (clients-ui.md decisions); consider keeping it as a secondary phone or warning.
- No minor flag on the client itself: a minor added in-app (no web form) never prompts a guardian consent (D17).

## 3. Completeness improvements (ranked)
1. Allergies list + "add from intake answer" (F-01): turns existing safety notices on.
2. Alerts mailbox cards that open the client and act (F-03/F-04): closes the web -> app loop for forms, check-ins and data requests.
3. Sync "Stop online booking" (F-02).
4. Photo viewer + record history entry (F-05) and document scan for papers (F-06).
5. Profile navigation links to WinBack, SessionPlan, NoShowHistory, next appointment (F-11), health row (F-12).
6. After NewClient: "Book now" / "Send booking link"; after import: "Send booking link" (F-14).

## 4. Open questions for the owner
- Must every client have both phone and e-mail (typed twice) to be created by hand? Import does not require them.
- Should a check-in photo marked "reaction" be saved into the record (vault) automatically or only on her tap?
- Should exports for a data request include the health forms the client sent and patch tests?
- Should merge keep the duplicate's phone number?
- Per-client "Send health form" link: backend work acceptable for v1?

## Not covered (for a second pass)
- Per-element tables for Import steps (Mapping, Choose rows), BirthdayField, ClientRow badges, ImportantNoteCard.
- VisitDetail, OrganizePhotos, Incident, ExportRecord UI states in depth (records auditor).
- Locked-vault behaviour while a client screen is open (needs-device), Dynamic Type/VoiceOver, light/dark.
- Web side of intake/check-in/MyData and server deletion (web auditor).
- Archive effect on the booking page (an archived client who books online again).
