# Flow map: Clients

Area owner file for the Clients tab and everything that hangs off one client: list, search, new and edit, the record
(profile) and its four sections, client knowledge with allergies, visit history and visit details, health papers and
consents, messages and quick replies, tags on a client, merge, delete her data, export of one client.
Mapped on 2026-11-25 by reading `flow-completeness` at `ee84e72` (after wave 1). Rulers, legend and template:
`README.md`. Findings of the earlier audit (`docs/review/flow-audit-2026-11-25/clients-health.md`, "CH-nn" below)
are re-checked against the current code: fixed ones are marked 🔧 with the commit, open ones keep their audit id.

Paths are relative to `BelloHub/Screens/` unless they start with another top folder.

## Entry points into a client (taps)
| From | Path | Taps |
|---|---|---|
| Home | Clients tab → row | 2 |
| Home, Next visit card / an agenda row | appointment → client name (`AgendaRoute.clientRecord`) | 2 |
| An appointment | client name | 1 |
| A tapped "health form received" notification | `NotificationRoute` healthForm → client (7f99c60) | 1 |
| Alerts, booking request | "No-show history" only (`Inbox/BookingRequest/BookingRequestContentView.swift:141`), not the record | ⛔ for the record |
| Alerts, mailbox cards (form, check-in, data request) | no link to the client (see 4.x Mailbox hand-off) | ⛔ |

---

### 2.2 Clients  (`Clients/ClientsTabView.swift`, `Clients/ClientsView.swift`, `ClientsViewModel.swift`)
Reached from: the Clients tab; a notification for a client (T1, pushes on `MainNavigation.clientsPath`, `ClientsTabView.swift:26`).
Purpose: find a client fast, or add one.
Next step shown: the list itself with search; toolbar Add (+) and Import - ✅
Taps from Home / appointment / client: 1 / - / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Toolbar Add (`ClientsView.swift:193-198`) | 4.2 NewClient sheet (`ClientsTabView.swift:49`) | yes | ✅ | |
| Toolbar Import (`ClientsView.swift:187-192`) | 4.6 Import sheet (`ClientsTabView.swift:50`) | yes | ✅ | Two text buttons side by side in the toolbar; Import is the rarer one and could live in a menu next to Add |
| Search (`ClientsView.swift:150`) | `ClientSearch` by name, tag, phone | yes | 🟡 | On "All" archived clients never match and nothing says so (`ClientListFilter.swift:33`); CH-17 still open |
| Filter chips All / Due to return / Cancels often / New / one per tag / Archived (`ClientListFilter.swift:38-42`) | narrow the list | yes | ✅ | Archived chip only while someone is archived: the way back to a restored client |
| "Not back in 2+ months: N" strip (`Cards/WinBackStrip.swift:8-10`, `ClientsView.swift:123-128`) | nothing (plain text) | no | ⛔ | `AgendaRoute.winBack` exists and is registered on this stack (`ClientsTabView.swift:42`, `Shared/Agenda/AgendaDestinations.swift:16`); the comment's reason ("arrives with the calendar stage") is out of date. CH-11 open |
| Row (`ClientsView.swift:154-163`) | 4.1 record | yes | ✅ | Row shows last visit or "Booked for …" and one badge |
| Row swipe / long press | none | - | 💡 | Call, Message, New appointment from the row would save opening the record for the most common jobs; native `swipeActions` / `contextMenu` |
| Pull to refresh (`ClientsView.swift:149`) | `refreshAsync` | yes | ✅ | |
States: loading - six skeleton rows (`ClientsView.swift:54-72`) ✅ · empty - "No clients yet" + Add + Import (`:74-92`) ✅, but no "Share your booking link" although new clients also come from the link (CH-14 open) 🟡 · error with nothing loaded - "Try again" (`:94-103`) 🟡: Retry calls `refresh()` but the vault watch is never restarted after a failed first start (`ClientsViewModel.swift:94-96`, CH-17 open) · error with data - inline warning above the list (`:110-115`) ✅ · no matches - one line, no "Clear search" / "Show all" (`:174-181`) 🟡 · offline - not relevant (vault is local) ✅.
Friction: none on the main path.
Copy issues: "Due to return" chip and "Not back in 2+ months" strip name the same idea twice in different words; "No one fits this filter." gives no next step.

### 4.1 Client record  (`Clients/Profile/ClientProfileView.swift`, `ClientProfileHero.swift`, `ClientProfileViewModel.swift`; from other tabs `Shared/ClientRecord/ClientRecordScreen.swift`)
Reached from: 2.2 row, an appointment's client name, Home, a notification, New client saved.
Purpose: everything about one client at hand, and the next job (register the visit, book, message).
Next step shown: "Register visit" (`belloPrimary`, `ClientProfileView.swift:113-117`) - ✅ for a visit day; 🟡 on any other day, when the job is "book her next one" or "message her" (the primary never changes with context: no upcoming booking, due to return, a pending record).
Taps from Home / appointment / client: 2 / 1 / 0
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Hero Message (`ClientProfileHero.swift:67-70`) | `AgendaSheet.clientMessage(.general)` (`ClientProfileView.swift:106`) | yes | ✅ | Hidden without a phone |
| Hero Call (`:71-74`) | `PhoneLauncher`; failure alert (`ClientProfileView.swift:56-60`) | yes | ✅ | |
| Hero Edit (`:75-76`) | 4.3 push | yes | ✅ | Same as menu "Edit details" and Info "Edit": three doors, three labels |
| Hero chips: tags, Cancels often, N no-shows, Online booking stopped, Archived (`:105-139`) | nothing | partly | ⛔ | "N no-shows" should open `AgendaRoute.noShowHistory` (4.11, exists, `AgendaDestinations.swift:18`); "Online booking stopped" should open the toggle in 4.3; "Archived" should offer Restore. CH-11 open |
| Important to know card (`ImportantNoteCard.swift`, shown when note, allergies or sensitivities, `ClientProfileView.swift:109-112`) | nothing | partly | 🟡 | Allergies now writable (🔧 a1f7c48, CH-01) but the card is not tappable: editing them is Info tab → Client knowledge "Edit" (3 taps from the record). Tapping the card should open 4.4 |
| Register visit (`:113-117`) | visit form, no booking (`ClientProfileViewModel.swift:76-78`), links itself to today's booking (🔧 f9afbbf) | yes | ✅ | |
| Session plan card (`Clients/Profile/SessionPlanCard.swift:8-10`) | nothing | no | ⛔ | Comment says 4.8 does not exist yet; it does (`AgendaRoute.sessionPlan`, reached only from an appointment, `Appointments/AppointmentContentView.swift:277`). No way to start a plan for a client without an appointment. CH-11 open |
| Section picker History / Photos / Info / Documents (`ClientRecordSectionPicker.swift`) | switches the section | yes | ✅ | Menu at accessibility sizes |
| Menu "Edit details" (`:169-172`) | 4.3 | yes | ✅ | |
| Menu "New appointment" (`:173-176`) | 3.1 sheet with the client | yes | 🟡 | The most frequent action after a visit sits in the ⋯ menu; Info tab has it as "Book" |
| Menu "Log a reaction" (`:177-180`, was "Report an incident") | 4.9 sheet, no visit | yes | ✅ | |
| Menu "Export record" (`:181-184`) | 4.10 sheet | yes | ✅ | Same sheet as 4.3 "Export data" |
| (missing) Record history 4.7 | - | - | ⛔ | `RecordRoute.history` is never built outside DEBUG (`Health/Support/HealthDebugRoute.swift`); its full-size photo viewer `PhotoDetailSheet` is reachable only there (`Records/History/RecordHistoryContentView.swift:27`). CH-05 open |
| (missing) Session plan, No-show history, Health and consents in the menu | - | - | 💡 | Health folder is only behind Documents → bottom button |
| Pull to refresh (`:129`) | reload | yes | ✅ | |
States: loading - skeleton (`:83-93`) ✅ · error - "Try again" (`:75-81`) ✅ · missing (merged or deleted while open) - "This profile is no longer here / It may have been merged into another profile." with no button (`:69-74`) 🟡: no "Back to clients", and after a merge the kept profile is not linked · empty sections - each has its own line (below) ✅ · offline - n/a.
Friction: Allergy editing 3 taps deep; the booking action in a menu; Health folder 2 taps deep (Documents → Manage).
Copy issues: three labels for one Edit ("Edit", "Edit details", Info "Edit"); "New appointment" (menu) vs "Book" (Info) for one action; "Report an incident" (menu) vs "Log a reaction" (the sheet title, `incident.title`) vs "Note an incident" (visit details) for one sheet; `clientProfile.record.*.detail` and `clientProfile.record.history*` keys have no reader; "Client knowledge" is an internal name for "What you know about her".

#### 4.1a History section  (`Clients/Profile/History/ClientHistorySection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Last visit card (`:28-37`, `Shared/ClientRecord/VisitTimelineCard.swift`) | Visit details (`RecordRoute.visit`) | yes | ✅ | |
| Earlier visit cards (`:66-68`) | Visit details | yes | ✅ | A draft card opens the details, not the form: continuing a draft is one more tap (Visit details → Complete); `ClientProfileViewModel.continueRequest` (`:87-90`) has no caller |
| Record pending row + "Fill in" (`TimelineBookingRow.swift:35-39`) | visit form for that booking | yes | ✅ | Only the chip is a button; the row itself is not |
| Cancelled / No-show row (`:72-73`) | nothing | partly | 🟡 | No way to the appointment (rebook, message about the no-show) |
| Incident row (`:74-76`, `Records/Components/IncidentRow.swift`) | nothing | partly | 🟡 | Incidents cannot be opened, followed up or closed from the timeline |
| Photos without a visit card → Organize photos (`UnlinkedPhotosCard.swift:27-31`) | Organize sheet | yes | ✅ | |
States: empty - "No visits yet" with no action (`:21-27`) ✅ (Register visit sits right above).

#### 4.1b Photos section  (`Clients/Profile/Photos/ClientPhotosSection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Kind filter chips (`:51-68`) | narrow | yes | ✅ | |
| Compare → pick two (`:71-92`, `:166-182`) | `PhotoCompareSheet` | yes | ✅ | |
| Group header (`:105-118`) | Visit details | yes | ✅ | |
| Photo tile (`:127-157`, tap `:166-169`) | the visit's details; nothing for a photo without a visit | no | ⛔ | No single-photo full-screen viewer (zoom, show the client, change visibility). CH-05 open |
States: empty - "No photos yet" (`:29-32`) ✅ · none of a kind - one line ✅.

#### 4.1c Info section  (`Clients/Profile/Info/ClientInfoSection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Details "Edit" (`:22-23`) | 4.3 | yes | ✅ | |
| Phone / e-mail rows (`:44-49`) | selectable text only | partly | 🟡 | Not tappable to call, message or mail; the hero has Message and Call |
| Next "Book" (`:25-26`) | 3.1 sheet with the client | yes | ✅ | |
| Next tile (`:58-79`, `VisitTile.swift`) | nothing | no | ⛔ | Cannot open the upcoming appointment (reschedule, message, cancel). CH-11 open |
| Client knowledge "Edit" (`:28-29`) | 4.4 | yes | ✅ | The only door to allergies editing |
| Knowledge summary (`KnowledgeSummaryCard.swift`) | nothing | - | 🟡 | Tapping it should open 4.4 too |
| Habits (`HabitsCard.swift`) | nothing | partly | 🟡 | "No-shows" row should open 4.11 |
States: no next booking - "Nothing booked" next to Book ✅.

#### 4.1d Documents section  (`Clients/Profile/Documents/ClientDocumentsSection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Consent row (`:50-54`) | 4.5 folder top, not that record (`onOpenHealth`) | partly | 🟡 | Should open its own record sheet |
| Health form row (`:119-138`) | nothing | no | ⛔ | The answers she must read before a first visit are 2 more taps away (Manage → 4.5) and only the latest form shows there. CH-03 open (profile part) |
| Sharing card, Portfolio card (`:79-106`) | counts only | partly | 🟡 | No way to see or change which photos are shared or in the portfolio |
| "Manage health and consents" (`:32-37`) | 4.5 push | yes | 🟡 | The only door to 4.5, at the bottom of the fourth section |
| (dead code) `Profile/HealthConsentRow.swift` + `Support/ClientHealthSummary.swift`, `ClientProfileSnapshot.health` | never rendered | - | 💡 | Render it under the Important card as the visible door to 4.5, or delete it. CH-12 open |
States: each part has an empty line ✅.

### 4.2 New client  (`Clients/Form/NewClientView.swift`, `ClientFormFields.swift`, `ClientFormViewModel.swift`, `Support/ClientFormRules.swift`)
Reached from: 2.2 Add / empty state; 3.1 New appointment "new client" (`Calendar/NewAppointment/NewAppointmentContent.swift:285-299`).
Purpose: add one client quickly, between two visits, and go on with what she was doing.
Next step shown: Save (bottom bar, `NewClientView.swift:111-125`) - ✅; after save, 2.2 opens the new record (`ClientsTabView.swift:107-110`), 3.1 selects her (✅).
Taps from Home: 2 (Clients, Add) + typing.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "Import many at once" row (`:43-47`) | 4.6 Import sheet over this sheet | yes | ✅ | |
| Name (`ClientFormFields.swift:19-25`) | - | yes | ✅ | |
| WhatsApp + Confirm WhatsApp (`:26-38`) | normalized with the business region (`ClientFormRules.swift:183-188`) | yes | ✅ | Double entry kept on purpose (ruler 4). No country picker: a foreign client must be typed with +code, nothing says so |
| E-mail + Confirm e-mail (`:42-60`) | - | yes | 🟡 | Required for a new client (`ClientFormRules.swift:69-72`), so a walk-in with no e-mail cannot be added by hand; the field prompt still says "Optional" and the type's doc comment says both are optional (`:11-14`). CH-07 open; ❓ owner (keep the double entry, but is e-mail required?) |
| Duplicate notice → "Open existing profile" (`:86-94`) | 2.2: pushes the existing record (`ClientsTabView.swift:96-99`); 3.1: selects her (`NewAppointmentContent.swift:293-296`) | yes | ✅ | |
| Tags + New tag (`ClientTagPicker.swift`) | saves a tag in the setup | yes | ✅ | |
| Important to know note (`ClientNoteField.swift`) | - | yes | 🟡 | Prompt says "Sensitivities, preferences, …" while those now have their own lists in 4.4; allergies cannot be typed here at all, only after saving (ASSUMPTION-1 of flow-visit) |
| Free registrations note (`Shared/Registration/RegistrationLimitNote.swift`) | - | yes | ✅ | "x of 10 used" |
| Save → paywall (`NewClientView.swift:74`) | `PaywallSheet` | partly | 🟡 | No `onDismiss`: after buying she must tap Save again, and nothing tells her (CH-15 open; import does it right) |
| Cancel (`:64-67`, `:130-132`) | discard dialog when dirty | yes | ✅ | |
| (missing) "Save and book", "Send my booking link" | - | - | 💡 | Header comment (`:10-11`) says they wait for S6/S8; both exist now. CH-14 open |
| (missing) "From Contacts" for one client | - | - | 💡 | `CNContactPickerViewController` (already used by Import) fills name and number in one tap |
States: saving - button disabled ✅ · error - alert "Nothing was saved. Check that your iPhone has space…" ✅ · validation - next to each field after the first Save ✅.
Friction: five text fields before Save on the smallest path (name, phone ×2, e-mail ×2); birthday is not offered here (only in 4.3).
Copy issues: `clientForm.email.prompt` "Optional" on a required field; `clientForm.note.prompt` lists sensitivities and preferences that now have their own lists; `clientForm.error.save` always blames storage space.

### 4.3 Edit client  (`Clients/Form/ClientEditView.swift`, `ClientEditBookingSection.swift`, `ClientDeleteDataRow.swift`)
Reached from: hero Edit, menu Edit details, Info Edit.
Purpose: correct her details; stop online booking; archive, merge, export or delete her data.
Next step shown: Save in the navigation bar (`:64-68`) - ✅
Taps from Home / appointment / client: 3 / 2 / 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Fields, Birthday, Tags (`:143-151`) | - | yes | ✅ | |
| "Stop online booking for Ana" toggle + reason (`ClientEditBookingSection.swift:24-48`) | saved, then sent to the server through the outbound queue | yes | 🔧 7a0ba0c | CH-02 fixed: `OnlineBookingStatusNote` shows waiting / failed with retry / "no phone, only in the app" (`:49-53`) |
| Reminders and follow-ups toggle (`:54-61`) | saved | yes | ✅ | |
| Archive / Restore (`ClientEditView.swift:164-176`) | confirm, save with the form, back to the list | partly | 🟡 | Silent no-op when another field is invalid (`ClientFormViewModel.swift:213-214`, `clientToSave` returns nil): the dialog closes and nothing happens. CH-17 open |
| Merge with a duplicate (`:177-180`) | Merge sheet (below) | yes | ✅ | |
| Export data (`:181-185`) | 4.10 sheet | yes | 🟡 | Content gaps, see 4.10 (CH-09) |
| Delete data (`ClientDeleteDataRow.swift`) | confirm, `ClientDataDeletionService` (vault cascade + server) | yes | 🟡 | Upcoming appointments are deleted too and the dialog does not say so; the client is not told her bookings are gone (CH-10 open) |
| "Open existing profile" on a number clash | 2.2: pushes the other record (`ClientsTabView.swift:80`) · from another tab: pops back to the profile being edited (`ClientRecordScreen.swift:46`) | partly | 🟡 | CH-13 open |
| Cancel (`:60-63`, `:232-234`) | discard dialog when dirty | yes | ✅ | |
States: loading - skeleton ✅ · error - Try again ✅ · missing - text only (`:111-116`) 🟡 · save error - alert ✅.
Friction: the destructive and rare actions (archive, merge, export, delete) sit under the everyday fields; fine. Editing the phone requires typing it twice again (on purpose).
Copy issues: "Export data" (here) vs "Export record" (record menu) for the same sheet; "Delete data" subtitle "When a client asks to be forgotten" is good; the delete message should name the upcoming appointments.

#### 4.3a Merge profiles  (`Clients/Form/ClientMergeSheet.swift`, `ClientMergeViewModel.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Search + row (`:82-102`) | confirmation dialog | yes | ✅ | Candidates are all other clients alphabetically; likely duplicates (same name, same phone) are not put first |
| "Merge profiles" (`:41`) | `mergeClient`, closes sheet and edit (`ClientsTabView.swift:81`) | yes | 🟡 | The merged profile's phone is dropped, so the next web booking from that number makes the duplicate again (CH-17 open) |
States: loading ✅ · empty "No other profiles" ✅ · error Try again ✅ · merge error alert ✅.

### 4.4 Client knowledge  (`Clients/Knowledge/ClientKnowledgeView.swift`, `ClientKnowledgeViewModel.swift`)
Reached from: Info section "Edit" next to Client knowledge (only).
Purpose: write what she must remember: the important note, allergies, sensitivities, preferences, recurring requests.
Next step shown: Done (`:45-49`) - ✅; typed but not added text is added on Done (`ClientKnowledgeViewModel.swift:doneAsync`) ✅.
Taps from Home / appointment / client: 4 / 3 / 2 (Info, Edit)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Important to know note (`:114-127`) | - | yes | ✅ | |
| Allergies list (first) with saved options and "+ Add" (`:128-141`) | rose chips on the record, appointment notice, Before you start, export | yes | 🔧 a1f7c48 | CH-01 fixed. "Add to allergies" from a web health-form answer is not done (optional) |
| Sensitivities / Preferences / Recurring requests lists | same | yes | ✅ | |
| Swipe delete / reorder (edit mode always on, `:146`) | - | yes | ✅ | |
| Tap an entry to fix a typo | nothing | no | 🟡 | Delete and add again (CH-17 open) |
| Saved option chips / "+ Add" option sheet (`:192-203`, `:53-59`) | `OptionAddSheet` | yes | ✅ | |
| Cancel (`:41-44`) | discard dialog | yes | ✅ | |
States: loading spinner ✅ · error Try again ✅ · missing text ✅ · save error alert ✅.
Copy issues: title "Client knowledge"; `clientKnowledge.allergies.footer` says "her profile" (gendered address of the client, the slice rule is "no gendered words"); the type's doc comment still says "three lists" (`:8-9`).

### 4.5 Health and consents  (`Health/ClientHealthView.swift`, `ClientHealthContentView.swift`, `ClientHealthViewModel.swift`)
Reached from: Documents section → "Manage health and consents", or a consent row there. Nothing else (no menu item, no Important card link, `HealthConsentRow` dead).
Purpose: keep her own health form and consent papers (D55, D60), read what the client sent, log patch tests.
Next step shown: none primary; three "+ Add" rows (health form, consent, patch test) - 🟡 (on a first visit the next step is "photograph the signed form", which is the second button inside a sheet)
Taps from Home / appointment / client: 5 / 4 / 2 (Documents, Manage)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Health forms: "Add health form" (`ConsentsCard.swift:101-115`, `ClientHealthContentView.swift:105-117`) | record sheet as kind health form | yes | ✅ | |
| Review line (`Components/HealthReviewLine.swift`) | text only | partly | 🟡 | "Review due" has no action next to it (add a new form) |
| Health form / consent row (`Rows/ConsentRecordRow.swift`) | record sheet in edit mode | yes | ✅ | |
| Answers section (`Cards/HealthHistoryCard.swift`) | latest client-sent or pre-D60 form, read-only | partly | 🟡 | Older forms unreachable (`ClientHealthViewModel.swift:117`); no "Add allergy" from an answer (CH-03 profile side, CH-01 optional part); heading "Answers recorded in the app" also for forms sent from the web (CH-16 open) |
| Minor notice (`HealthHistoryCard.swift:18-21`) | text: "Note their consent in the Consents list" | partly | 🟡 | No button to add the guardian consent right there |
| Consents: "Add consent" (`ClientHealthContentView.swift:127-132`) | record sheet, kind treatment | yes | ✅ | |
| Patch test log: "Record patch test" (`Cards/PatchTestCard.swift:63-77`) | Patch test sheet | yes | ✅ | |
| Patch test row (`Rows/PatchTestRow.swift`) | nothing | no | ⛔ | Cannot edit, delete or record the result 48 h later; default result is "No reaction" (`Support/PatchTestDraft.swift:14`), so a test written before the reading is recorded as clear. CH-08 open |
| "Send health form" (record menu, D62-6) | client message sheet, the client's own form link (`ClientLinkService.formLink`) | yes | ✅ | 🔧 6346e625; with no link from a booking-page visit the sheet says so and sends nothing |
States: loading skeleton ✅ · load error with Try again (`:79-99`) ✅ · empty lines per folder ✅ · sheet error kept above the content ✅.
Friction: buried two levels deep; no primary action.
Copy issues: `health.forms.empty`, `health.consent.empty`, `consent.signed.subtitle` say "she / her" for the client (no gendered words rule); "Patch test log" vs the glossary "patch test"; the answers heading (CH-16).

#### 4.5a Health form / consent record sheet  (`Health/Sheets/ConsentRecordSheet.swift`, `ConsentRecordViewModel.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Kind chips (`:83-95`) | kind | yes | ✅ | |
| Label, Signed + date, Note (`:29-37`, `:98-114`) | - | yes | ✅ | |
| "Add photo" (`:136-140`) | `PhotosPicker`, library only | partly | ⛔ | No camera and no document scan: to keep a signed paper she first photographs it with the system Camera, so the clinical paper sits in her personal (often iCloud) photo library, against docs/06. `VNDocumentCameraViewController` behind a Manager. CH-06 open |
| "Choose file" (`:141-145`) | `fileImporter` | yes | ✅ | |
| Document preview (`Components/ConsentDocumentPreview.swift`) | inline only | partly | 🟡 | No full screen, zoom or share |
| Visit picker (`:152-172`) | links the paper to a visit | yes | ✅ | |
| Delete (`:180-186`, dialog `:62-68`) | deletes | yes | ✅ | |
| Close (`:22-26`) | dismiss, unsaved changes lost silently | partly | 🟡 | CH-17 open; other forms ask "Discard?" |
| Save (`:197-202`) | saves, closes | yes | ✅ | |
Copy issues: the Save button reads "Save consent" and the delete button "Delete consent" even when the kind is "Health form" (`consent.save`, `consent.delete`); the title already follows the kind.

#### 4.5b Patch test sheet  (`Health/Sheets/PatchTestSheet.swift`, `PatchTestViewModel.swift`)
Create only (`PatchTestViewModel.swift`): product, area, date, hours watched, result chips, notes, Save. 🟡: no "waiting for the result" state, no edit (CH-08). Close discards silently.

### Visit details  (`Records/Visit/VisitDetailContentView.swift`, `VisitPhotosCard.swift`, `VisitFieldsCard.swift`, `VisitLinksCard.swift`, `VisitDetailViewModel*.swift`)
Reached from: History cards, Photos group headers and tiles, and the visit form's Saved step.
Purpose: read everything one visit holds, complete or correct it, reuse it.
Next step shown: a draft shows "Continue record" (primary, `:130-139`) ✅; a finalized or locked visit shows "Complete information" and "Use as base for a new visit" (both secondary, `:141-162`) 🟡: nothing points to the job after a visit (book the return, send the aftercare).
Taps from Home / appointment / client: 3 / 2 / 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Header "Set visit day" (`VisitDetailHeader.swift`, menu `:189-191`) | Visit day sheet | yes | ✅ | |
| Add photo (`VisitPhotosCard.swift:35-39`) | the whole visit form (`openFlow`) | yes | 🟡 | Opens the full form for one photo |
| Compare before and after (`:40-46`) | compare sheet | yes | ✅ | |
| Photo tile (`:57-72`) | nothing | no | ⛔ | No full-size viewer, no visibility change (share with client / portfolio) on a locked visit. CH-05 open |
| Fields card (`VisitFieldsCard.swift`) | read | yes | ✅ | |
| Incident row (`VisitLinksCard.swift:28-30`) | nothing | partly | 🟡 | |
| "Log a reaction" (`:36-40`, was "Note an incident") | 4.9 tied to this visit | yes | ✅ | |
| Document row (`:57-77`) | nothing | no | 🟡 | The signed paper of this visit cannot be opened from here |
| Complete information (`:143-149`, `:237-243`) | the form (draft/open) or a logged correction (locked) | yes | ✅ | |
| Use as base (`:150-154`) | Reuse sheet → visit form | yes | ✅ | |
| Menu: Link to an appointment (`:195-200`) | dialog of that day's bookings (🔧 RECORDS-TREATMENT-01, f9afbbf) | yes | ✅ | |
| Menu: Add correction (locked, `:201-205`) | correction sheet | yes | ✅ | |
| Change history (`:166-185`) | disclosure | yes | ✅ | |
| (missing) Open the linked appointment, "Book return", "Message about this visit" (aftercare) | - | - | 💡 | The Saved step has Book return (🔧 d7cbba0) but once she leaves it, Visit details has neither; aftercare sending is BUSINESS-SETUP-06 (open) |
States: loading ✅ · error Try again ✅ · missing "It may have been deleted with the client's data. Go back to the record." text only ✅ · action error notice ✅.
Copy issues: "Complete information" on a finalized record reads as "the record is incomplete"; three names for the incident action (see 4.1).

### 4.9 Incident (from the record)  (`Records/Incident/IncidentContentView.swift`, `IncidentViewModel.swift`)
Reached from: record menu and Visit details, both "Log a reaction" (CLI-25).
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| What happened, area, severity, what you did, notes | - | yes | ✅ | |
| "Follow up with the client · Reminds you to check in tomorrow" (`:157-162`) | stored as `Incident.needsFollowUp` | no | ⛔ | Nothing reads `needsFollowUp` (only `Support/IncidentRules.swift:26` writes it): no reminder, no follow-up queue item. The switch promises something that never happens (records-treatment audit; still open) |
| Saved → "Book a check visit" | 3.1 with a reaction-check prefill (🔧 d7cbba0) | yes | ✅ | |
| Saved → Done | closes | yes | ✅ | |
Copy issues: title "Log a reaction" while the entry points say "incident"; `incident.saved.message` "…It cannot be edited." while `incident.lockNote` says it locks after 24 hours: one of them is wrong.

### 4.10 Export record  (`Records/Export/ExportRecordContentView.swift`, `ExportRecordViewModel.swift`, `Records/Support/RecordExportSelector.swift`)
Reached from: record menu "Export record", 4.3 "Export data".
Purpose: a PDF for the client (data request) or for a health professional.
Next step shown: "Export PDF" (`:191-204`), then "Share" (`:228-232`) - ✅
Taps from client: 2 (menu, Export record) + Export + Share.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Copy for: client / health professional (`:101-114`) | options | yes | ✅ | |
| Include: health, consent, treatments, photos, internal notes (`:146-189`) | options | partly | 🟡 | The PDF has no health forms she or the client filled in (answers), no patch tests, no preferences or recurring requests (`RecordExportContent.swift:10-34`); for a data request (GDPR copy) the client's own submitted form is missing. CH-09 open; ❓ owner (legal content of a client copy) |
| Period chips (`:87-91`) | options | yes | ✅ | |
| Share (`:228-232`) | system share sheet; file deleted after | yes | ✅ | |
| "Back to profile" (`:233-235`, `:250-252`) | dismiss | yes | ✅ | |
States: loading / missing / failed via `RecordStateView` ✅ · export error notice ✅ · ready ✅ · shared ✅.
Copy issues: "Back to profile" also when opened from Edit client; `exportRecord.audience.doctorHint` / `exportRecord.footer` "a health professional she authorizes" (gendered); the client card says "Consent signed" from the latest consent of any kind, now that health forms are consents too.

### Client message  (`Shared/ClientMessage/ClientMessageContentView.swift`, `ClientMessageViewModel.swift`, `Support/ClientMessageComposer.swift`)
Reached from: hero "Message" (`.general`), follow-ups (`.followUp`, `.winBack`, `.birthday`). Messages about one visit are 3.6 (daily-work).
Purpose: say something to the client on WhatsApp, with the text ready (D14: she presses send).
Next step shown: "Open WhatsApp" / "Share message" (`:124-138`) - ✅
Taps from client: 1 + typing + 1.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Text field (`:93-95`) | prefilled "Hi {name}! " for `.general` (`ClientMessageComposer.swift:26-28`) | partly | 🟡 | From the record she cannot pick one of her quick replies (3.6 can, `Appointments/Message/MessageClientViewModel.swift`); she types every message from scratch. The general message never carries her booking link or the client's own link |
| Open WhatsApp (`:124-138`) | `MessageService.send` → wa.me / sms / share | yes | ✅ | |
| Opened / share fallback (`:106-122`) | confirmation line, `ShareFallbackCard` | yes | ✅ | Sheet stays open after WhatsApp opened; Close is the only way out (fine) |
| Hero "Message" hidden without a phone (`ClientProfileViewModel.swift:71-73`) | - | partly | 🟡 | The sheet itself supports "Share message" without a number, but the record hides the button |
States: loading ✅ · missing ✅ · error Try again ✅.
Copy issues: the field label is "Message" (`messageClient.replies`) right under the title "Message Ana".

### Tags on a client  (`Clients/Form/ClientTagPicker.swift`)
Only inside 4.2 / 4.3: chips + "+ New tag" alert (`:35-44`). ✅ works. 💡 no way to tag from the record hero (chips are not tappable) or several clients at once from the list; the tag chip on the list filters (✅).

### 4.6 Import clients  (`Clients/Import/`)
Re-checked only for the endings (the audit found it complete): result "View clients" closes both sheets (`ClientsTabView.swift:50`, `NewClientView.swift:76-79`) ✅; paywall in the middle resumes with "Import the rest" ✅; "Send my booking link" after an import is still missing (CH-14, 💡); "Other booking apps" is an honest "Coming soon" text ✅.

Phone contacts (owner bug 2026-11-26, CLI-26): tapping Done in the system picker closed the whole import, so nothing was ever imported. 🔧 flow/w5-importfix: the picker is presented from a hidden UIKit host (`Managers/Import/ContactPickerHost.swift`), so its own dismissal closes only the picker; Cancel keeps the import open and the picker opens again. `ContactsImportUITests` drives the real picker (the `-uiContacts` fixture never showed it, which is why no test caught it).

### Hand-off from the client web into the record (Alerts "From your clients", `Alerts/Cards/MailboxAlertCards.swift`)
The web pages (`client-web.md`) seal three things for her: health forms, check-ins and data requests. Where they land:
| Item | Lands | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Health form sent | stored on the client (`MailboxService`); Alerts card "Added to your clients' records: N" + Done (`:25-38`); a notification tap opens the client (🔧 7f99c60) | partly | 🟡 | The card names no client and links to nobody although `HealthFormImport` has the client id; on the record the form row is not tappable (4.1d). CH-03 open |
| Check-in (feeling, note, photo; "reports a reaction") | Alerts card with only "Handled" (`:43-54`) | no | ⛔ | No client name, no "Open record", no "Log a reaction" with the note and photo, no "Message"; the photo lives in memory and is gone after Handled (`:75-87`). CH-04 open |
| Copy / deletion request | Alerts card "Export or delete the data from the client's profile, then mark this as handled" (`:107-115`) | partly | 🟡 | No button to the matched client's Export / Delete; she searches by hand. CH-04 open |
| Unmatched / unopened | Dismiss only | partly | 🟡 | "Dismiss" on an unmatched form deletes it (home-inbox audit) |

---

## Backlog items
Wave 1 already fixed, not repeated below: allergies kept and shown everywhere (CH-01, 🔧 a1f7c48); "Stop online booking" now reaches the server (CH-02, 🔧 7a0ba0c); visit tied to today's booking (🔧 f9afbbf); "Book return" keeps the service and the check visit prefill (🔧 d7cbba0); notification taps open the client (🔧 7f99c60).

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| CLI-01 | Clients | Check-in from the web lands as an Alerts card with only "Handled": no client name, no "Open record", no "Log a reaction" prefilled with her note, and the photo is gone after Handled (`Alerts/Cards/MailboxAlertCards.swift:43-54,75-87`). What the client sent never reaches the record (CH-04) | P1 | 🟡 the card names the client and offers Log a reaction and Open record (b509ce8f); left (wave 5 sweep, docs/plans/wave-5.md): what the client sent never reaches the record, Log a reaction is not prefilled from it, and Handled deletes it and its photo without asking | clients.md |
| CLI-02 | Clients | New client requires phone AND e-mail, while the field says "Optional" and the rule's doc comment says optional (`Clients/Support/ClientFormRules.swift:11-14,56-78`, `clientForm.email.prompt`). The confirm-phone / confirm-e-mail double entry stays on purpose. Decide whether e-mail is required (CH-07) | P1 | 🔧 7228e03 (D62-2: e-mail optional, confirmed when typed) | clients.md |
| CLI-03 | Clients | Merge drops the merged profile's phone: she ends up with one client and one number fewer (CH-17) | P1 | 🔧 e93ecbd (asks only on a real conflict) | clients.md |
| CLI-04 | Clients | "Open existing client" from a duplicate warning opened from another tab only pops back, it never opens the other client (`Shared/ClientRecord/ClientRecordScreen.swift:46`, CH-13) | P1 | 🔧 09bbc339 (Open existing client opens her record from any tab) | clients.md |
| CLI-05 | Clients | A new patch test defaults to "No reaction" (`Health/Support/PatchTestDraft.swift:14`): saving without touching the result records an outcome she never chose. Default to "not read yet"; saved rows cannot be opened or edited (CH-08) | P1 | 🔧 30a3fdc, 8006723 (saved rows open and edit, no prefill) | clients.md |
| CLI-06 | Clients | Export of one client (the answer to a data request) leaves out health forms, patch tests and preferences (`Records/Export/RecordExportContent.swift`). Decide what a copy request must contain (CH-09) | P1 | stale: 🔧 b509ce8f (D62-3: the export holds every health form with its answers, the patch tests and her preferences) | clients.md |
| CLI-07 | Clients | Plain-text shortcuts on the record and list: the "Not back in 2+ months" strip (`Clients/Cards/WinBackStrip.swift:8-10`, while `AgendaRoute.winBack` is registered), the session plan card (`SessionPlanCard.swift:8-10`; tappable since 15bdb651, w4-plans, it opens the plan), the hero chips (no-shows → `noShowHistory`), the Info "Next" tile (`ClientInfoSection.swift:58-79`), habits (CH-11) | P2 | 🔧 f3ac4c15 (Not back strip opens Win back; session plan cards (w4-plans, `ClientPlansSection`), no-show chip and habits row, Info Next tile open their screens; Online booking stopped / Archived chips open Edit) | clients.md |
| CLI-08 | Clients | Health form row on Documents not tappable (`ClientDocumentsSection.swift:119-138`); Health (4.5) only reachable through Documents → Manage; the Alerts form card names no client although the import has the id (CH-03) | P2 | 🔧 841d513a (form row opens Health on that form's answers, a menu picks among several); Alerts form card names the client: b509ce8f | clients.md |
| CLI-09 | Clients | No photo viewer: photo tiles open the visit or nothing (`ClientPhotosSection.swift:166-169`, `VisitPhotosCard`); `PhotoDetailSheet` only exists inside `RecordRoute.history`, which no screen builds (CH-05) | P2 | 🔧 cf18835d (photo viewer: full screen, swipe, zoom, who can see it, Share with a consent, never the camera roll) | clients.md |
| CLI-10 | Clients | Data request card in Alerts has no button to the matched client's Export or Delete: she searches by hand (`MailboxAlertCards.swift:107-115`, CH-04) | P2 | 🔧 b509ce8 (flow-mailbox: the data request card names the matched client and leads to their Export or Delete) | clients.md |
| CLI-11 | Clients | Archive is a silent no-op when another field of the form is invalid (`Clients/Form/ClientFormViewModel.swift:213-214`, CH-17) | P2 | 🔧 0b3c3a16 | clients.md |
| CLI-12 | Clients | "Delete her data" does not say she still has upcoming appointments, nor what happens to them (CH-10) | P2 | 🔧 700eb84f (names how many are still to come and the next; they are deleted with her data without telling her, so cancel them first to let her know) | clients.md |
| CLI-13 | Clients | Paywall on the 11th client: dismissing after buying does not retry the save; she must tap Save again and does not know (`Clients/Form/NewClientView.swift:74`, CH-15) | P2 | 🔧 0b3c3a16 (a plan bought on the paywall continues the save) | clients.md |
| CLI-14 | Clients | Incident "Follow up" toggle is stored and never read anywhere (`Records/Incident/IncidentContentView.swift:157-162`, only written in `IncidentRules.swift:26`): no reminder, no list, no badge | P2 | 🔧 d7eba0d (Follow up: chip on the row, Incident detail toggle, generic reminder tomorrow 10:00) | clients.md |
| CLI-15 | Clients | Consent / paper form sheet: photo library only, no camera or document scan (`ConsentRecordSheet.swift:136-146`, CH-06); Close discards a filled sheet without asking | P2 | 🔧 9eb4d628 (Scan paper with the document camera, one page a photo, several a PDF; Close asks first) | clients.md |
| CLI-16 | Clients | Clients list "Try again" after a failed first load calls `refresh()` but never restarts the vault watch (`Clients/ClientsViewModel.swift:94-96`) | P2 | 🔧 8087b878 | clients.md |
| CLI-17 | Clients | Knowledge entries (likes, cautions, allergies text) cannot be edited, only added or deleted; the doc comment still says "three lists" | P2 | 🔧 8529f6f1 (each entry is a text field; emptied entries drop on Done) | clients.md |
| CLI-18 | Clients | After "New client" and on the empty list, no "Save and book" / "Send my booking link" (`NewClientView.swift:10-11` header comment out of date, CH-14) | P2 | 🔧 f3ac4c15 (Save and book on New client from the Clients tab; Share your booking link on the empty list; Send your booking link on a never-seen client's record) | clients.md |
| CLI-19 | Clients | Client picker sheet (new appointment) has no "New client": she must leave the flow to add one | P2 | 🔧 e81613b9 (New client on top of the picker and in its empty state; saving her picks her) | clients.md |
| CLI-20 | Clients | Record primary action is always "Register visit"; on a non-visit day the next job (book her next one, message her) is not the obvious one | P2 | 🔧 f3ac4c15 (`ClientRecordNextStep`: Register visit on her visit day, Message about next visit with one ahead, Book next visit otherwise; Register visit always beside it) | clients.md |
| CLI-21 | Clients | General "Message" from the record offers no quick replies; the hero Message button hides without a phone although the sheet can share without one (`ClientProfileViewModel.swift:71-73`, `ClientMessageComposer.swift:26-28`) | P3 | 🔧 52be3f6b (quick replies without a visit as chips; the hero Message button stays without a phone and the sheet shares the text another way) | clients.md |
| CLI-22 | Clients | Search on "All" never finds archived clients and says nothing (`ClientListFilter.swift:33`); "no matches" has no "Clear search" | P3 | 🔧 b90544f1 | clients.md |
| CLI-23 | Clients | Dead code: `HealthConsentRow`, `ClientHealthSummary`, `clientProfile.record.*.detail` and `clientProfile.record.history*` keys have no reader (CH-12) | P3 | 🔧 b90544f1, 96722e98 | clients.md |
| CLI-24 | Clients | Row swipe / long-press actions (Call, Message, New appointment) with native `swipeActions` / `contextMenu` | P3 | 🔧 17e705ff, f3ac4c15 (Book, Message, Call as swipe actions and long-press menu; archived rows have none) | clients.md |
| CLI-25 | Clients | Copy for the copywriter: three labels for Edit; "New appointment" vs "Book"; "Report an incident" / "Log a reaction" / "Note an incident"; "Client knowledge"; "her/she" for the client in `clientKnowledge.allergies.footer`, `health.forms.empty`, `health.consent.empty`, `consent.signed.subtitle`, `exportRecord.audience.doctorHint`, `exportRecord.footer`; "Back to profile" from Edit; "Complete information"; `incident.saved.message` vs lock note; "Message" label under "Message Ana"; `clientForm.note.prompt`, `clientForm.error.save`; "Save consent" / "Delete consent" on health forms; `health.section.answers` (CH-16) | P3 | partly done in w3-work (Edit, New appointment / Book, one "Log a reaction", `incident.saved.message`); 🔧 dd5f89b6 (rest: "What you remember", "Complete or correct", "Save form" / "Delete form", `health.section.answers`, `clientForm.note.prompt`, `clientForm.error.save`, Export "Done", `incident.lockNote` for D70; the her/she keys already read "the client" / "they"); copywriter review pending | clients.md |
| CLI-26 | Clients | Import from phone contacts did nothing: Done in the system picker closed the whole import sheet (picker embedded as SwiftUI sheet content) | P0 | 🔧 flow/w5-importfix (UIKit host presents the picker; unit + real-picker UI test; device UI run pending "Enable UI Automation") | clients.md |

## Not covered
- Import internals (only its endings were re-checked; the audit found it complete).
- Camera capture, photo editing and the before/after comparison internals.
- No-show history, session plans and win-back screens themselves (Agenda area); only the links into them from the record.
- VoiceOver order, Dynamic Type at the largest sizes, contrast: not measured in this pass.
- Copy in the 13 other localizations (only English was read).
- Vault sync, backup and restore; behavior with thousands of clients.
