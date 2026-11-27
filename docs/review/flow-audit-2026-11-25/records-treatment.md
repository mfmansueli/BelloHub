# Flow-completeness audit: Clinical record and treatment (RECORDS-TREATMENT)

Auditor scope: Screens/Treatment (5.1-5.9), Screens/Records (Visit, Incident, Organize, Export, History), Screens/RecordTemplate, Shared/Treatment, Shared/ClientRecord, Shared/Options, Personalization, AISettings honesty; Managers Treatment/AI/Export/Print/Documents. Read-only; all findings traced in code unless marked.
Repository: main @ fc50aa8.

## 1. Scope covered and flow map (core screens)

### Entry points into the visit flow (all use the same implementation: `TreatmentFlowRequest` -> `.treatmentFlow(item:)` -> `TreatmentFlowView` -> `TreatmentFlowHost`/`TreatmentFlowViewModel`)
| Entry | Request | Purpose reached? |
|---|---|---|
| Appointment primary/quick "Register/Continue" (AppointmentContentView.swift:327, AppointmentViewModel.swift:72-77) | clientID+appointmentID+serviceID+recordID | yes |
| Before you start, "Register now" after completing (BeforeYouStartContentView.swift:43, VM:60-65) | same | yes |
| Client profile "Register visit" (ClientProfileView.swift:113, ClientProfileViewModel.swift:76-78) | clientID only | partial: never linked to today's booking (RECORDS-TREATMENT-01) |
| Client profile timeline "Fill in" pending booking (ClientHistorySection.swift:69-71) | appointment | yes |
| Home "Register visit" -> ClientPickerSheet (HomeContentView.swift:60-61, ClientPickerSheet.swift:74) | clientID only | partial: same as 01; no "new client" in picker (09) |
| Home / Alerts records owed (HomeContentView.swift:172, AlertsContentView.swift:78, RecordPending+Request.swift:11) | appointment or recordID | yes |
| Follow-up queue "Continue" unfinished visit (FollowUpAction.swift:19-23) | resumeRecordID | yes |
| Visit details "Continue record"/"Complete"/"Add photo"/"Use as base" (VisitDetailContentView.swift:124,135,201,205; VM:173-185) | recordID / base | yes (nested cover when opened inside the flow, P3) |

### Visit form (5.5, root of the flow) - VisitFormStepView.swift
| Element | Effect | Purpose |
|---|---|---|
| Close (toolbar, :29) | autosaveNow, then Keep/Delete/Stay dialog for a draft (TreatmentFlowHost.swift:75-90) | yes for drafts; NO for an open finalized record with invalid edits (05) |
| Service picker (VisitDetailsCard.swift:55) | selectService, rebuild fields | yes |
| Visit date (VisitDetailsCard.swift:24) | setPerformedAt, capped at now | yes |
| Take photo / Library (VisitPhotosSection.swift:38,43) | push .camera / PhotosPicker -> addPhoto (ensureStored draft first) | yes |
| Photo tile menu (kind, visibility, delete) (VisitPhotosSection.swift:63-74) | saves photo; delete hidden when locked | yes |
| Dictate (:101) | only when voice .available; never in Release (TreatmentTools.swift:18-30) | deferred, hidden (honest) |
| Same as last visit (:161) | fills empty fields | yes |
| Field inputs, quick answers, "+ Add" (:205-248, VM+Options) | draft autosave; save to options/template/products | yes (save errors swallowed, 12) |
| Result picker (:135) | setResult | yes; unchosen stored as "neutral" (P3) |
| Come back in N wk chips (VisitNextSessionPicker.swift:21) | writes text "4 wk" into nextSessionSuggestion | partial: nothing consumes it (04) |
| Finalize / Save changes (:259) | finalize() -> path=[.saved] (VM+Draft.swift:127-135) | yes |
| Autosave retry (VisitAutosaveStatus.swift:32) | autosaveNow | yes |
| Locked: Done (:252) | close | yes; notice tells her to correct "from the visit's details" but no button (P3) |

### Saved (5.6) - SavedStepView.swift
| Element | Effect | Purpose |
|---|---|---|
| Done (:46) | close | yes |
| Open record (:49) | push .record -> VisitDetailView inside the flow | yes |
| Book return visit (:52-57) | AgendaSheet.newAppointment(clientID, startsAt: suggestedDate) | partial: service lost, unrounded time (02) |
| (missing) send aftercare / check-in to client | - | no (03) |
| (missing) mark booking completed, log reaction | - | no (10, 14) |

### Camera (5.8) - CameraStepView.swift
Capture/Retake/Save/visibility picker/flash/reference toggle+slider: yes. Denied state: Open Settings + Back (:201-216): yes; returning from Settings needs-device (prepare() runs once in .task, :47/220-227, 13). No camera: message, system back: yes.

### Voice path (5.1-5.4) - Listening/Organizing/Review steps
Unreachable in Release by design (UnavailableVoiceCapture, D53). When reachable, every exit keeps the words as notes (TreatmentFlowHost.swift:59-64, VM+Voice.swift:111-117). Honest. AISettings is not (08).

### Visit details - Records/Visit
| Element | Effect | Purpose |
|---|---|---|
| Menu: Set day / Note incident / Add correction (locked) (VisitDetailContentView.swift:178-196) | sheets | yes |
| Continue record (draft) / Complete information / Use as base (:124,:135,:141) | flow / correction sheet / ReuseVisitSheet | yes |
| Photo tiles (VisitPhotosCard.swift:57-72) | no tap action | no: cannot open, share, change visibility, delete (06) |
| Compare (VisitPhotosCard.swift:41) | PhotoCompareSheet | yes |
| Incident rows (VisitLinksCard.swift:29) | not tappable | no (07) |
| Document rows (VisitLinksCard.swift:57-77) | not tappable | no (P3) |
| Correction sheet save/cancel (RecordCorrectionSheet.swift) | edit or logged correction, error shown in sheet | yes; result chip and service not correctable (11) |

### Incident (4.9) - IncidentContentView.swift
Form chips, visit picker, notes, Follow-up toggle (:157-164) -> stored `needsFollowUp` never read (07, P1). Save -> saved state: Book a check visit (:195, no service/date/link), Done. Missing spec "Back to alerts"/"Open profile" (fine from sheet).

### Export (4.10) - ExportRecordContentView.swift
Audience, includes, period, Export -> PDF -> Share (UIActivityViewController, includes Print) -> file discarded: yes. Back to profile: yes. Error with dismiss: yes.

### Organize photos - Records/Organize
Place in a visit menu: yes; disabled with no explanation when the client has no visit; no delete / no create visit from a photo (P3, 15).

### Record history (4.7) - Records/History
Only reachable through the DEBUG route `-uiRoute recordHistory` (HealthDebugRoute.swift:23). Unreachable in the app (06).

### Record fields (6.13), Personalization, OptionAddSheet
Switches, own fields add/rename/delete/reorder, per-service swipe, required, intake, forms link: yes (save-as-you-go with revert on failure). Personalization: rename/reorder/archive/restore saved options: yes. Gaps: quick answers saved into a catalog field's template options cannot be removed anywhere (FieldEditorSheet only for her own fields, RecordTemplateView.swift:177) (P3); RecordTemplateView opened from AISettings gets no services (AISettingsContentView.swift:145) so "Only for..." swipe is missing there (P3).

## 2. Findings (most severe first)

### RECORDS-TREATMENT-01 · P1 · A visit registered from the client profile or Home is never tied to today's booking (orphan record + permanent "Visit not written down")
- Evidence: ClientProfileViewModel.swift:76-78 `TreatmentFlowRequest(clientID: clientID)`; HomeContentView.swift:61 same; TreatmentFlowViewModel.swift:222-247 loads an appointment only when `request.appointmentID` is set; RecordForAppointment.swift:14-15 returns nil without appointmentID; RecordPending.swift:50-56 lists every completed booking with no linked record; ClientTimelineBuilder.swift:43-45,70-73 shows it as "Record pending". No screen can link an existing record to a booking later (VisitDetailContentView menu :178-196).
- Impact: Ana has Julia at 15:00, opens Julia's profile (the natural place) and taps "Register visit". The record is saved as a walk-in. After she marks the booking completed, Home/Alerts/the evening notification say "Visit not written down" for 14 days and the timeline shows the visit twice (record + pending booking). Tapping "Fill in" creates a second record. Return-due rules (bookings only) are unaffected, but records owed are wrong and the agenda's "Open record" never finds it.
- Fix: in `TreatmentFlowViewModel.load` when no appointment/record is requested, look up the client's booking that is running, just ended or today (pure rule `AppointmentForWalkIn` in Treatment/Support, tested with injected now) and either auto-link when exactly one unrecorded booking is within a window, or show a one-tap "Link to today 15:00 Brazilian Glow" card in VisitDetailsCard. Add "Link to a booking" in VisitDetail menu (edit while open; correction once locked) so existing orphans can be repaired.
- Size: M. Deps: none.

### RECORDS-TREATMENT-02 · P1 · "Book return visit" drops the service and uses an unrounded time
- Evidence: SavedStepView.swift:52-57 passes only clientID and `suggestedDate`; AgendaSheet.swift:12 has no serviceID; NewAppointmentViewModel.swift:191 defaults to `services.first`; NextSessionRules.swift:24-28 keeps the exact minute of performedAt (now() for a walk-in, TreatmentFlowViewModel.swift:242). Same for Incident "Book a check visit" (IncidentContentView.swift:195, no service, no date) and the profile/queue "Book".
- Impact: a lash artist finishes a "Lash refill" at 15:07 and taps Book return: the sheet opens on her first service (e.g. "Full set") at 15:07 in 3 weeks; if she does not notice, the wrong service and duration are booked and published to the web page.
- Fix: add `serviceID: UUID?` to `AgendaSheet.newAppointment` and `NewAppointmentView/VM` init (preselect when active); pass `viewModel.service?.id` from Saved and the record's service from Incident; round suggestedDate to the working-hours slot grid or pass only the day (let NewAppointment pick the first open time). Optional: link the check visit to the incident's visit.
- Size: S-M. Deps: Calendar/NewAppointment owner (other auditor).

### RECORDS-TREATMENT-03 · P1 (spec gap in a core flow) · Saved step never offers to send aftercare / check-in to the client
- Evidence: SavedStepView.swift:44-58 (Done, Open record, Book only). HANDOFF 5.6 purpose: "check-in e cuidados pós-atendimento (envio opcional à cliente)". The aftercare quick reply exists only through Appointment -> Message (AgendaSheet.message) and the routine-a AftercareStepView was removed (TreatmentFlowViewModel+Closing.swift:8-11).
- Impact: after a peel, the professional must leave the flow, find the appointment, open Message and pick the aftercare reply; for a walk-in there is no appointment, so only the generic profile message. Most will not do it; the client goes home without instructions.
- Fix: add "Send aftercare" (secondary) on SavedStepView opening `AgendaSheet.message(appointmentID:)` preselecting the aftercare quick reply when there is an appointment, else `.clientMessage(ClientMessageRequest(kind: .aftercare))` (new kind). Never the record's text (docs/06 s8). Record the MessageLog as today.
- Size: S-M. Deps: Messaging owner.

### RECORDS-TREATMENT-04 · P1 · "Come back in N weeks" on the record feeds nothing
- Evidence: VM+NextSession.swift:24-28 writes a localized text ("4 wk") into `nextSessionSuggestion`; the only readers are display/export (VisitFieldsCard.swift:72, ExportBundleBuilder.swift:79). FollowUpPlanner.swift:16-31 computes "due to return" from completed bookings and `service.followUpWeeks` only; walk-in records are ignored (client-records.md known limitation).
- Impact: she sets 6 weeks for a client whose service default is 4 (or a walk-in); the follow-up queue reminds her at 4 weeks, or never for walk-ins. The chosen date shown on the form is a promise nothing keeps unless she books right away.
- Fix: store the interval as a number (`nextSessionWeeks: Int?` on TreatmentRecord, keep the text for old data); FollowUpPlanner takes records (latest finalized visit date + its weeks, else service default) and treats walk-in records as visits. Chip selection then stops depending on the formatted string (VM+Draft.swift:25-28).
- Size: M. Deps: FollowUps owner.

### RECORDS-TREATMENT-05 · P2 (data loss edge) · Closing an open finalized record with an invalid edit discards it silently
- Evidence: VM+Draft.swift:112-116 (finalized + issues -> autosave .failed, not saved); TreatmentFlowHost.swift:75-84 closes at once when the record is not a draft. Also an open record that locks while editing: repository throws recordLocked (TreatmentRecordSaveRule.swift:28-30) and edits are lost after the "try again" notice.
- Impact: she clears a required field to retype it, taps Close: the edit vanishes without a word.
- Fix: in `cancel()`, when `autosave == .failed` on a finalized record, show a dialog "Your last changes are not saved" with Fix / Discard changes; on recordLocked offer "Add as correction" prefilled.
- Size: S.

### RECORDS-TREATMENT-06 · P2 · After the visit, a photo cannot be opened, shared, re-classified or deleted from where photos are shown; 4.7 RecordHistory is unreachable
- Evidence: RecordRoute.history is never pushed (only RecordDestinations.swift:13,24 and the DEBUG HealthDebugRoute.swift:23). PhotoDetailSheet (visibility after consent), RecordPhotosSection, RecordHistoryCard live only there. VisitPhotosCard.swift:57-72 tiles have no action; ClientPhotosSection.swift:166-169 tap opens the visit. The only way to change visibility later is VisitDetail -> "Add photo" -> flow tile menu (VisitPhotosSection.swift:63-74). PROGRESS marks 4.7 done because RecordUITests launch the debug route (RecordUITests.swift:21).
- Impact: client signs the photo consent next week; the professional wants to share last visit's "after" photo: there is no visible path. She cannot view one photo full screen either, except through Compare.
- Fix: make VisitPhotosCard and ClientPhotosSection tiles open a photo viewer (reuse PhotoDetailSheet, generalized to a small PhotoDetailViewModel) with full image, kind, visibility within consent, delete while open, and "Share with client" (share sheet) for photos marked shareWithClient. Then delete RecordHistoryView/RecordHistoryCard/RecordPhotosSection or wire 4.7 from VisitDetail "Change history"; update PROGRESS traceability.
- Size: M.

### RECORDS-TREATMENT-07 · P1 · Incident "Follow up with the client - Reminds you to check in tomorrow" does nothing; incidents are read-only rows
- Evidence: IncidentRules.swift:26 stores `needsFollowUp`; no other reader in the app (rg needsFollowUp: only model, rules, seeding). String incident.followUp.detail = "Reminds you to check in tomorrow". IncidentRow.swift (no action) in VisitLinksCard.swift:29, ClientHistorySection.swift:74-76. Defaults prefill "Redness, mild, cheeks, advised client" (IncidentDraft.swift:12-17), so a quick save records symptoms that may not be true. lockNote says it locks after 24 h but there is no edit at all; saved message says "It cannot be edited" (contradiction).
- Impact: after a reaction call she switches on the follow-up, trusting the promise; nothing appears tomorrow in Home, the queue or notifications. A reaction case is the riskiest moment for a beauty professional.
- Fix: add FollowUpKind.incidentCheck in FollowUpQueue (due = occurredAt + 1 day, action = client message "check-in"/call, mark done stores `followUp` text), list it on Home/Alerts; make incident rows open an Incident detail (edit within 24 h, correction after, "Mark followed up"); start the draft with no symptom/area/action preselected; allow setting when it happened.
- Size: M. Deps: FollowUps owner.

### RECORDS-TREATMENT-08 · P2 (honesty, deferred D53) · AI assistant settings present working switches for features that do not exist
- Evidence: AISettingsContentView.swift:130-147 Voice notes / Organize with the assistant / Delete recordings toggles; their values are read nowhere (rg voiceEnabled/aiEnabled/deleteRecordings: only AISettings + store). Copy: "It turns your voice into an organized record", "Your voice and notes are organized on the device" while the status says "Not available yet". Owner froze the presentation on 2026-10-11 (routine-a.md).
- Impact: she turns on "Voice notes" and the form still has no Dictate button; looks broken.
- Fix (needs owner OK): while `voice.availability != .available`, show one "Coming later" card and hide/disable the switches with the reason; keep the Record fields link. Size: S. Deps: owner decision.

### RECORDS-TREATMENT-09 · P2 · Walk-in for a new person is a dead end in the client picker
- Evidence: ClientPickerSheet.swift:44-53 empty/no-match states only say "Add a client first"; no "New client" action (NewAppointment has clientWasAdded, NewAppointmentViewModel.swift:265).
- Impact: walk-in customer at the door: she must cancel, go to Clients, create, come back, Register visit, pick. 
- Fix: "New client" row/button in ClientPickerSheet presenting the existing new-client sheet (registration quota D42 respected by ClientRegistrationService), then open the flow for the new id.
- Size: S. Deps: Clients owner, paywall path.

### RECORDS-TREATMENT-10 · P2 · Records owed notification and status chain
- Evidence: local notifications carry no userInfo (UserNotificationScheduler.swift:20-27); a tap becomes PushEvent(.mailbox) (AppDelegate.swift:62) handled only as a mailbox sync (PushService.swift:94-96): the "Records to complete" tap lands wherever the app was. RecordPending.swift:52-56 only counts bookings with status completed: a visit that ended but was never marked completed is not owed; finalizing the record from the appointment does not offer to mark the booking completed (SavedStepView has no action; AppointmentActionRules.swift:35-37 keeps "Mark completed" primary).
- Fix: add userInfo {"local": kind} and route recordsToWrite to Alerts via MainNavigation; in Saved, when request.appointmentID's booking is still booked/confirmed and has started, offer "Mark visit completed". Size: S each. Deps: Notifications / Agenda owners.

### RECORDS-TREATMENT-11 · P2 · Corrections cannot change the result chip, the service or the products list kind
- Evidence: RecordCorrectableField.swift:11-19 (resultDetail but not result; no service). 
- Impact: she tapped "Great" and the client reacted next day; after 24 h the record still says Great (only a reaction text can be added).
- Fix: add `.result` (choice) and `.service` correctable fields; RecordCurrentValues applies them; picker input in RecordCorrectionSheet for choice fields. Size: M.

### RECORDS-TREATMENT-12 · P2 · Saving a quick answer / product / choice for reuse fails silently
- Evidence: VM+Options.swift:38 `_ = try? await options.add`, :57-60 `try? await repository.save(Product...)`, :77-80 and :101-104 `try? await profile.saveTemplate`.
- Fix: surface a small Failure (.optionSave) notice; keep the value in the record either way. Size: S.

### RECORDS-TREATMENT-13 · P3 (needs-device) · Camera after granting permission in Settings
- Evidence: CameraStepView.swift:47 `.task { await prepare() }` runs once; iOS usually terminates the app on a privacy change, so she returns to Home (draft kept only if something was written). Fix: re-run prepare on scenePhase .active; say in the denied text that the visit is saved as a draft. Size: S.

### RECORDS-TREATMENT-14 · P3 · Reaction result does not lead anywhere
- Evidence: TreatmentResultPicker reaction + reaction field are stored; Saved offers nothing. Fix: when result == .reaction or reaction text is filled, Saved shows "Log incident" (prefilled with this record) and "Book a check visit". Size: S.

### RECORDS-TREATMENT-15 · P3 · Smaller gaps
- Organize photos: "Place" disabled with no reason when there is no visit; no delete / "start a visit with this photo" (OrganizePhotosContentView.swift:73-84).
- Visit detail documents not tappable (VisitLinksCard.swift:57-77); no "Delete draft" outside the flow's close dialog (VisitDetailContentView.swift:121-130).
- Locked form notice tells her to correct "from the visit's details" but offers no button (VisitFormStepView.swift:79-81, 251-257).
- Unchosen result saved and shown as "Neutral" (TreatmentRecordBuilder.swift:64, VisitFieldsCard.swift:91).
- Export: treatment count includes drafts though drafts are never exported (ExportRecordViewModel.swift:92 vs RecordExportSelector.swift:72); incident free-text notes go to the client's copy while record notes never do (IncidentRules.swift:23, RecordExportDocumentBuilder.swift:129) - say so under the Notes field or keep them private.
- VisitDetail opened inside the flow presents a nested full-screen flow (TreatmentFlowHost.swift:67 + VisitDetailContentView.swift:57).
- Quick answers saved to a catalog field cannot be removed (RecordTemplateView.swift:137-146 no editor for catalog fields).
- Dead helper `ClientProfileViewModel.continueRequest(for:)` (ClientProfileViewModel.swift:87) never called.
- Photo of the wrong person on a locked record can never be deleted (VM+Photos.swift:84) - owner decision.

## 3. Completeness improvements (ranked)
1. One "visit close-out" on Saved: Send aftercare (03), Book return with the right service/day (02), Mark booking completed (10), Log reaction when result is reaction (14). Turns 5.6 into the end of the visit's purpose.
2. Link records to bookings (01): auto-link on start + "Link to a booking" repair.
3. Next session as data (04) feeding the follow-up queue, plus walk-in records counting as visits for return-due / win-back.
4. Incident follow-up loop (07): queue item tomorrow, incident detail, mark followed up.
5. Photo viewer + share with client (06), retire or wire 4.7.
6. New client from the walk-in picker (09).

## 4. Open questions for the owner
- Auto-link a profile/Home visit to the running booking silently, or always ask?
- Should the AI settings stay as frozen on 2026-10-11, or become a single honest "Coming later" card (08)?
- Photo sharing with the client: share sheet only (WhatsApp/Files), or also through the client data page (web)? What does "Portfolio" do in v1?
- May a photo on a locked record be deleted with a logged reason (wrong person, privacy)?
- Do incident free-text notes belong in the client's copy?

## Not covered (second pass)
- Exhaustive per-element tables for RecordTemplate sheets (FieldEditorSheet, FieldServicesSheet, FieldDeletionDialog), Personalization alerts, ReuseVisitSheet and VisitDaySheet edge states.
- PDFRecordExporter / RecordExportDocumentBuilder layout content beyond incident and privacy rules; Managers/Documents (ConsentDocumentReading) per-visit documents flow.
- Persistence/Vault behaviour under app lock while the flow is open (autosave debounce at backgrounding), iCloud sync conflicts of drafts across two devices.
- Light/dark, Dynamic Type, VoiceOver and contrast of these screens (not inspected).
- ReviewCard / voice path details (deferred D53).
