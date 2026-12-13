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
| Alerts, mailbox cards (form, check-in, data request) | each card names the client: a form opens that form's answer page (D173), a check-in or data request has Open record (`Alerts/Rows/MailboxImportedRow.swift`, `MailboxCheckinRow.swift`, `MailboxRequestRow.swift`) | 1 🔧 b509ce8f |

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
| Search (`ClientsView.swift:183`) | `ClientSearch` by name, tag, phone | yes | 🔧 b90544f1 | Archived clients still stay out of "All", but an empty search offers "Look in Archived" when they match, and Clear search (CLI-22) |
| Filter menu in the list's header (`ClientFilterMenu`, D167): All / To see N / New / Due to return / Cancels often / one per tag / Archived (`ClientListFilter`) | narrow the list | yes | ✅ | Archived only while someone is archived: the way back to a restored client |
| "Not back in 2+ months: N" action line (`Cards/WinBackStrip.swift`, flow/areas, D166) | Win back (`AgendaRoute.winBack`, `ClientsTabView.swift:41`) | yes | 🔧 f3ac4c15 | The strip is a button to Win back, where each client has a message ready (CLI-07) |
| Row (`ClientsView.swift:154-163`) | 4.1 record | yes | ✅ | Row shows last visit or "Booked for …" and one badge |
| Row swipe / long press (`ClientsView.swift:195-202`, `Rows/ClientRowActions.swift`) | Book, Message, Call | yes | 🔧 17e705ff | Native `swipeActions` and `contextMenu` with Book, Message and Call; archived rows have none (CLI-24) |
| Pull to refresh (`ClientsView.swift:149`) | `refreshAsync` | yes | ✅ | |
States: loading - six skeleton rows ✅ · empty - "No clients yet" + "Add client" + "Import clients" (her term, same width, the block centered on the screen; the toolbar keeps only the +) + "Share your booking link" when she has a link (`ClientsView.swift` `emptyState`) 🔧 f3ac4c15 (CLI-18), w5-empty (owner Proposal A, 2026-11-29) · error with nothing loaded - "Try again" (`:125-134`) restarts the vault watch 🔧 8087b878 (CLI-16) · error with data - inline warning above the list ✅ · no matches - "Look in Archived", "Clear search" or "Show all" (`:223-248`) 🔧 b90544f1 (CLI-22) · offline - not relevant (vault is local) ✅.
Friction: none on the main path.
Copy issues: "Due to return" filter and "Not back in 2+ months" strip name the same idea twice in different words; "No one fits this filter." gives no next step.

### 4.1 Client record  (`Clients/Profile/ClientProfileView.swift`, `Cover/`, `ClientProfileViewModel.swift`; from other tabs `Shared/ClientRecord/ClientRecordScreen.swift`)

#### RECORD-1 (D128, 2026-11-30): prototype coverage, "Ficha" and "Clientes"

Rebuilt by D161 (2026-12-03): where every element went is in `docs/plans/client-record-cover-map.md`.
Every function of the prototype's coverage table and of this inventory is kept; where it moved is said.

| Function (prototype coverage) | Status | Where now |
|---|---|---|
| Photo, Message, Call, Edit | moved (D161, D175) | photo on the cover, Message and Call in the round actions and in ⋯ (D175), Edit in ⋯ and in About › Details |
| Next step | refined | `ClientRecordNextStep`: the orange one of the round actions (D161) |
| ⋯ menu | refined | `ClientRecordActionsMenu`: Edit, New appointment, Message, Call (with a number), New treatment plan, Send form, then Log a reaction, Export record (D175) |
| Plans | kept, moved | About › Treatment plans, with a progress bar |
| History and photos without a visit | refined | History: one timeline (`RecordTimelineSection`), unlinked photos card on top |
| Photos by kind and compare | kept | Photos: Filter menu, latest before and after, one Compare, the one-photo notice (D161) |
| Details, next booking, habits | kept, moved (D161) | About › Details and Habits; next booking: first line of History |
| What you know / "From your list" | refined, joined | About › About <client> (only filled rows; one Add lists the rest; a row opens what it shows: the lists editor, the note line by line, or the field) |
| Documents; Health and consents; health form up to date or to review | refined, joined | Documents in two parts, "Waiting on the client · n" and "On file · n" (D304, CV-DO1), Add as the native menu with "From paper" on top (CV-DO2), Export as a quiet link under what she keeps (CV-DO8); a kept paper, file or patch test opens read-only with Edit in the corner (D305, CV-DO5/DO6); the folder is gone, a health form opens its answer page (D173). P6 (D230): a waiting link says "Sent yesterday · opened today, 9:12"; an expired one stays 7 days with the Expired chip and opens its screen (Send another); Kept rows have no chip |
| Consent, patch test | refined | added and opened from Documents with the Health sheets (`ClientHealthViewModel`) |
| Pending from the agenda: Register | kept | History line "Visit with no record" › Register |
| Appointment open / register | kept | History lines and Next step |
| Loading, error, record removed | kept | `ClientProfileView` states |
| Client photo and Edit client | kept | cover photo menu, ⋯ Edit |
| Paper health form and review period | refined | Documents list (paper health form kind) and the review line |
| Health form answers (minor, who answered) | kept | Health screen, opened from a form row or line |
| New: "Para ver" | new | `ClientNewsLine` (`ClientNews`) |
| New: check-ins, answers, links in History | new | `RecordTimelineBuilder`; answers, waiting links and new answers from `ClientFormAnswers` (FORMS-C, D133) |
| New: answer review (Para ver, History, Documents, the link chip, the form's page) | new | `FormResponseReviewView` (`RecordRoute.formResponse`): result by her rules, where the points come from, comparison, note, Remember always (D133, wave 8). "New field" opens the one new-field sheet and comes back with it chosen; after keeping one, the notice links to About and "Remember another" keeps the next. Opening it reviews it (P6, D231); the bar offers the next answer |
| New: what changed in About | new | a History line at its day, under All (`RecordChanges`, `RecordChangeWording`, board 7G) › About with the field marked |
| New: client fields (MORE-1, D130) | new | About, `ClientFieldFillSheet`; marked ones feed Important to know |
| Clients: To review N, row words for what arrived | new | `ClientListFilter.toReview`, `ClientRow` |
| Not done: Suggested return by (legend 2) | open | needs a FollowUpPlanner date for a return not yet due |
| Not done: list Forms button, "Send form" in the list's + menu, link status sheet | open | FORMS-A / FORMS-B own them; the record's hooks are in place |
Reached from: 2.2 row, an appointment's client name, Home, a notification, New client saved.
Purpose: everything about one client at hand, and the next job (register the visit, book, message).
Next step shown: the primary follows the day (`Clients/Support/ClientRecordNextStep.swift`, `ClientProfileView.swift:137-150`): Register on her visit day, Message with one ahead, Book otherwise: the orange one of four round actions, always in the same order (D161) - 🔧 f3ac4c15 (CLI-20).
Taps from Home / appointment / client: 2 / 1 / 0
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Round Message (`Cover/ClientCoverActions.swift`) | `AgendaSheet.clientMessage(.general)` (`ClientProfileView.swift:106`) | yes | ✅ | Without a phone it is in the ⋯ menu (D167) |
| Round Call | `PhoneLauncher`; failure alert (`ClientProfileView.swift:56-60`) | yes | ✅ | |
| Cover line "Last time" (`ClientCoverWords.swift`) | that visit, or the form when nothing is written | yes | 🔧 D161 | Today and next booking are plain words: the booking is the first line of History |
| Cover chips: tags, Cancels often, N no-shows, Online booking stopped, Archived (`Cover/ClientCoverChips.swift`) | N no-shows → No-show history (`AgendaRoute.noShowHistory`); Online booking stopped / Archived → 4.3 Edit | yes | 🔧 f3ac4c15 | The chips that lead somewhere are buttons; tags and Cancels often stay labels (CLI-07) |
| Allergy line (`Cover/ClientCoverNotices.swift`) | the About tab | yes | 🔧 D161 | Allergies and sensitivities; the card before a visit stays on Home, the appointment and the visit form |
| Round Register, and in the bar once scrolled | visit form, no booking (`ClientProfileViewModel.swift:76-78`), links itself to today's booking (🔧 f9afbbf) | yes | ✅ | |
| Session plan cards (`Clients/Profile/Info/ClientPlansSection.swift`, `SessionPlanCard.swift`) | the plan (4.8, `ClientsRoute.sessionPlan`) | yes | 🔧 15bdb651 | Each plan card opens its plan, past plans fold under "Past plans", and the record menu has "New treatment plan" for a client with no appointment (CLI-07) |
| Section picker History / Photos / About / Documents (`ClientRecordSectionPicker.swift`) | switches the section, folds the top away and parks the tabs under the bar, the same place for every tab | yes | 🔧 D175 | Menu at accessibility sizes. Every tab is at least one page under the parked tabs (`RecordTabFold`), History too, so nothing jumps; the bar then shows her face, name and allergy (`ClientBarHeader`); UI test `RecordTabsUITests` |
| Menu "Edit" | 4.3 | yes | ✅ | |
| Menu "Message" | client message sheet, no phone | yes | 🔧 D167 | Only for a client with no phone (CLI-21) |
| Menu "New appointment" (`ClientProfileView.swift:240-243`) | 3.1 sheet with the client | yes | 🔧 f3ac4c15 | On a day with no visit "Book next visit" is now the record's primary action, so booking no longer hides in the ⋯ menu (CLI-20) |
| Menu "Send form" (`ClientProfileView.swift` actions menu, `RecordSheet.sendForm`) | `Shared/FormLink/FormSendSheet`: (D220: from the record no "To" row; the sheet closes once her chat opened) health form or her own form → Open in WhatsApp (makes the link and opens her chat; Send by SMS when that is her way with this client; the share sheet when she has no number, D179) → status (send again with "Another way", Copy, Turn off link; wave 8: an open link is shown again, an ended one stays listed, a failed one is tried again with the same id) | yes | 🔧 FORMS-B (D132) | Replaces "Send health form" (booking-bound, D62-6) in the menu; the appointment keeps its booking health-form link. Also opened from Documents and from the link's line in History (D161; the first plan was Information/Documents, "Link shared · no answer yet" line): `FormSendSheet(clientID:linkID:)`, `FormLinkService.status(for:)` |
| Menu "Log a reaction" (`:177-180`, was "Report an incident") | 4.9 sheet, no visit | yes | ✅ | |
| Menu "Export record" (`:181-184`) | 4.10 sheet | yes | ✅ | Same sheet as 4.3 "Export data" |
| Record history 4.7 | - | - | ✅ | Removed in W4 C1 (D306): the trail and the correction sheet live on Visit details; the DEBUG route is `lockedVisit` |
| Menu "Send form" from the record, several at once (F8a, P9, D250) | "Send to Ana": "What" with the health form and the service's suggested consent ticked when due, "Other" for the rest; one message with every link opens her chat once (SMS fallback) | yes | 🔧 P9, fix batch D264 | `FormSendFormList` (`ticks`), `FormSendViewModel+Batch`, `FormSendBatchRules`; kind tiles and a trailing check, one line instead of the message bubble; Ask for a signature is the same sheet, consents only (FormSendUITests) |
| Before you start, health form due: "Update here" (P9, D252) | client mode with her current health form and the last answers in place; files a new health form on the iPhone | yes | 🔧 P9, W9 | By link the form opens empty and, for a returning client, asks what changed (D253 option 3, `update`); "Fill in a form" on her iPhone offers the health form too (D265) |
| (missing) Session plan, No-show history in the menu | - | - | 💡 | 🔧 D173: Health and consents is gone; her papers are on Documents and a health form opens its answer page |
| Pull to refresh (`:129`) | reload | yes | ✅ | |
States: loading - skeleton (`:83-93`) ✅ · error - "Try again" (`:75-81`) ✅ · missing (merged or deleted while open) - "This profile is no longer here / It may have been merged into another profile." with Go back (🔧 cd6e9e02, wave 5 FT-11) 🟡: after a merge the kept profile is not linked (nothing records which profile kept the merged one) · empty sections - each has its own line (below) ✅ · offline - n/a.
Friction: Allergy editing 3 taps deep; the booking action in a menu. (🔧 D173: a health form's answers are 2 taps away, Documents then the form, with nothing else on the page.)
Copy issues: two labels for one Edit ("Edit", "Edit details"); "New appointment" (menu) vs the round "Book" for one action; "Report an incident" (menu) vs "Log a reaction" (the sheet title, `incident.title`) vs "Note an incident" (visit details) for one sheet; `clientProfile.record.*.detail` and `clientProfile.record.history*` keys have no reader; "Client knowledge" is an internal name for "What you know about her".

#### 4.1a History section  (`Clients/Profile/History/RecordTimelineSection.swift`, one timeline since D128)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Last visit row (`Profile/History/VisitTimelineRow.swift`; D161: rows of a timeline) | Visit details (`RecordRoute.visit`) | yes | ✅ | |
| Earlier visits, drafts too (`VisitTimelineRow.swift`) | Visit details | yes | 🔧 D161 | A draft opens the details; "Continue record" there is one more tap |
| Visit with no record + "Register" (`TimelineBookingRow.swift`) | visit form for that booking | yes | 🔧 D161 | Only the link is a button; the line itself is not |
| Cancelled / No-show line (`TimelineBookingRow.swift`) | nothing | partly | 🟡 | No way to the appointment (rebook, message about the no-show) |
| Reaction line (`History/RecordTimelineLine.swift`) | Incident detail sheet (`RecordSheet.incidentDetail`) | yes | 🔧 d7eba0d | Opens the note read only, with its follow-up switch, Message and Book a check visit (CLI-14) |
| Photos without a visit card → Organize photos (`UnlinkedPhotosCard.swift:27-31`) | Organize sheet | yes | ✅ | |
States: empty - "No visits yet" with no action ✅ (the round Register is above).

#### 4.1b Photos section  (`Clients/Profile/Photos/ClientPhotosSection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Filter menu (`clientRecord.photos.filters`) | narrow | yes | ✅ | |
| Compare | `PhotoCompareSheet` with the first and the last; "Choose other photos" picks two | yes | 🔧 D161 | |
| Visit title (`ClientPhotoVisitGroup.swift`) | Visit details | yes | ✅ | |
| Create post beside Compare (`ClientPhotosCompareBar.swift`) | `PhotoPostView` with the latest before and after | yes | 🔧 D143q | no picking; only with such a pair, not while comparing; every photo counts, whatever the filter shows |
| Create post under a visit's before and after (PHOTOS-1) | `PhotoPostView` | yes | ✅ | D143j; a link; not for the visit of the pair on top, nor while comparing |
| In the post: Save | the finished post in Photos, and a toast | yes | 🔧 D143n | add-only access; refused offers Settings, failed offers Try again |
| In the post: the format | Square (chosen when it opens), Feed, Story | yes | 🔧 D143p | the Story template switches to Story and gives her shape back |
| In the post: Dates | the day of each photo, under its word | yes | 🔧 D143q | on in every post; the switch is for this post only |
| In the post: Add your @ | sheet with the field, then the @ on the post | yes | 🔧 D143o | only without an @; the same field is in Account |
| Create progress post under a treatment's sessions (`ClientPhotoSessionsCard.swift`) | `PhotoPostView` | yes | ✅ | up to four photos, one per session (`PhotoSessionRules`) |
| Long press on a photo: Type | changes its kind in place | yes | ✅ | D143d; VoiceOver actions too; locked visits too |
| Photo tile (`ClientPhotosSection.swift:130-161`, tap `:170-173`) | photo viewer (`Records/PhotoViewer/`), paging through the photos shown | yes | 🔧 cf18835d | Full screen with swipe and zoom, who can see it, the permission box and Share for any photo (D143m), for photos with or without a visit (CLI-09) |
States: empty - "No photos yet" (`:29-32`) ✅ · none of a kind - one line ✅.

#### 4.1c About section  (`Clients/Profile/Info/ClientInfoSection.swift`; "Information" before D161)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Details "Edit" (`:22-23`) | 4.3 | yes | ✅ | |
| Phone / e-mail rows (`:44-49`) | selectable text only | partly | 🟡 | Not tappable to call, message or mail; the round actions have Message and Call |
| Next "Book" | - | - | 🔧 D161 | Gone: the round Book does it |
| Next booking, first line of History (`History/NextBookingRow.swift`) | the appointment (`AgendaRoute.appointment`) | yes | 🔧 f3ac4c15 | Opens the upcoming appointment (reschedule, message, cancel); "Nothing booked" stays a label (CLI-07) |
| About rows (allergies, sensitivities, preferences, requests) | 4.4, open on the lists | yes | 🔧 W8 | The note has its own sheet |
| About <client> (`Info/AboutClientCard.swift`, only what is filled in; Add lists the rest) | a list row → 4.4; the note → `ClientNoteSheet` (dated lines corrected or taken out with Undo); a field → its fill sheet; a switched-off field → its editor; "New field" → the one new-field sheet, then the new row is highlighted; a value kept from an answer says since when | yes | 🔧 W8 | |
| Habits (`HabitsCard.swift`) | "No-shows" row → No-show history (4.11) | yes | 🔧 f3ac4c15 | The no-shows row opens their history when there is one (CLI-07) |
States: nothing noted - empty state with Add ✅.

#### 4.1d Documents section  (`Clients/Profile/Documents/ClientDocumentsSection.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Consent row (`ClientDocumentRow.swift`) | its own sheet; a consent signed by link opens its signed copy (`ConsentCopyView`: the PDF with her words, name, drawing and selfie, image use, initials, Share and Print, P8 D249) | yes | 🔧 D161, F6 710f2931 | "Signed" on the row; signed by link, it sits under To see with "To review" until the copy is opened, then Kept (D231; ConsentByLinkUITests) |
| Add | form, Ask for a signature (`askSignature`: the send sheet with her consents only), signed paper or patch test | yes | 🔧 D161, F6 710f2931 | One Add (`AddChoicesSheet`); a consent sent waits under Waiting until signed. P4 (D240): "On your iPhone" starts with "Fill in a form" and "Sign a consent": client mode on her iPhone, filed at once (ClientModeUITests). Signed paper says which of her consents it is and then counts in "Before you start" (D263) |
| Health form row (`ClientDocumentsSection.swift`) | 4.5 that form's answer page (`ClientsRoute.healthAnswer`) | yes | 🔧 D173 | Each answered form is its own row and opens only its answers; opening one that just arrived takes it out of "To see" (CLI-08) |
| Photo counts | in Photos, under the privacy note | partly | 🟡 | Counts only |
| Health and consents (4.5) | removed (D173) | - | 🔧 D173 | Consents and patch tests open in their own sheets from Documents; a health form opens its answer page |
| (dead code) `HealthConsentRow`, `ClientHealthSummary`, `ClientProfileSnapshot.health` | removed | - | 🔧 b90544f1, 96722e98 | The unused row, summary and snapshot field are deleted (CLI-23) |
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
| E-mail + Confirm e-mail (`ClientFormFields.swift`) | - | yes | 🔧 7228e03 | E-mail is optional for a new client and is confirmed only when typed (D62-2) (CLI-02) |
| Duplicate notice → "Open existing profile" (`:86-94`) | 2.2: pushes the existing record (`ClientsTabView.swift:96-99`); 3.1: selects her (`NewAppointmentContent.swift:293-296`) | yes | ✅ | |
| Tags + New tag (`ClientTagPicker.swift`) | saves a tag in the setup | yes | ✅ | |
| Important to know note (`BelloNoteField`, the prompt wraps whole at AX sizes, RECORD-3) | - | yes | 🟡 | 🔧 dd5f89b6 rewrote the prompt to "Anything to keep in mind before each visit" (CLI-25); left: allergies can only be added after the first save (wave 5 AL-02) |
| Free registrations note (`Shared/Registration/RegistrationLimitNote.swift`) | - | yes | ✅ | "x of 10 used" |
| Save → paywall (`NewClientView.swift:80`) | `PaywallSheet`, `onDismiss` → `paywallClosed` | yes | 🔧 0b3c3a16 | A plan bought on the paywall continues the save by itself (CLI-13) |
| Cancel (`:64-67`, `:130-132`) | discard dialog when dirty | yes | ✅ | |
| "Save and book" (`NewClientView.swift:137-147`) | saves, then New appointment for her | yes | 🔧 f3ac4c15 | Offered when New client opens from the Clients tab; the booking link is shared from the empty list and a never-seen client's record (CLI-18) |
| After Save: "Next step: Send health form" / Later on the new record (A30, D237) | 3.6 Message on the health form / hides the card | yes | 🔧 P7 | Only right after she saved her in the app (`ClientsTabView.healthFormFor`) |
| (missing) "From Contacts" for one client | - | - | 💡 | `CNContactPickerViewController` (already used by Import) fills name and number in one tap |
States: saving - button disabled ✅ · error - alert "Nothing was saved. Check that your iPhone has space…" ✅ · validation - next to each field after the first Save ✅.
Friction: five text fields before Save on the smallest path (name, phone ×2, e-mail ×2); birthday is not offered here (only in 4.3).
Copy issues: `clientForm.email.prompt` "Optional" on a required field; `clientForm.note.prompt` lists sensitivities and preferences that now have their own lists; `clientForm.error.save` always blames storage space.

### 4.3 Edit client  (`Clients/Form/ClientEditView.swift`, `ClientEditBookingSection.swift`, `ClientDeleteDataRow.swift`)
Reached from: the record's ⋯ menu Edit; About, details Edit.
Purpose: correct her details; stop online booking; archive, merge, export or delete her data.
Next step shown: Save in the navigation bar (`:64-68`) - ✅
Taps from Home / appointment / client: 3 / 2 / 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Fields, Birthday, Tags (`:143-151`) | - | yes | ✅ | |
| "Stop online booking for Ana" toggle + reason (`ClientEditBookingSection.swift:24-48`) | saved, then sent to the server through the outbound queue | yes | 🔧 7a0ba0c | CH-02 fixed: `OnlineBookingStatusNote` shows waiting / failed with retry / "no phone, only in the app" (`:49-53`) |
| Reminders and follow-ups toggle (`:54-61`) | saved | yes | ✅ | |
| Archive / Restore (`ClientEditView.swift`) | confirm, save with the form, back to the list | yes | 🔧 0b3c3a16 | With another field invalid it now says "Fix the fields marked above" instead of doing nothing (`ClientFormViewModel.swift:229-236`) (CLI-11) · 🔧 w5-ts3: "Archived" toast with Undo, "Restored"; a field with a problem is a toast "Check the fields marked in red" (C09, C10) |
| Merge with a duplicate (`:177-180`) | Merge sheet (below) | yes | ✅ | |
| Export data | 4.10 sheet | yes | 🔧 b509ce8f | The export now holds every health form with its answers, the patch tests and her preferences (D62-3) (CLI-06) |
| Delete data (`ClientDeleteDataRow.swift`) | confirm, `ClientDataDeletionService` (vault cascade + server) | yes | 🟡 | 🔧 700eb84f: the dialog names how many appointments are still to come and the next, and says to cancel them first to tell her (CLI-12); left: the client is not e-mailed when her online bookings go (wave 5 SV-04) · 🔧 w5-ts3: "Deleted from this iPhone" toast (or the waiting form); a failed upcoming-visit read says "couldn't be checked" instead of none; the error alert has a message (C12) |
| "Open existing profile" on a number clash | 2.2: pushes the other record · from another tab: opens the other record (`ClientRecordScreen.swift`) | yes | 🔧 09bbc339 | Opens the other client's record from any tab (CLI-04) |
| Cancel (`:60-63`, `:232-234`) | discard dialog when dirty | yes | ✅ | |
States: loading - skeleton ✅ · error - Try again ✅ · missing - text only (`:111-116`) 🟡 · save error - alert ✅.
Friction: the destructive and rare actions (archive, merge, export, delete) sit under the everyday fields; fine. Editing the phone requires typing it twice again (on purpose).
Copy issues: "Export data" (here) vs "Export record" (record menu) for the same sheet; "Delete data" subtitle "When a client asks to be forgotten" is good; the delete message should name the upcoming appointments.

#### 4.3a Merge profiles  (`Clients/Form/ClientMergeSheet.swift`, `ClientMergeViewModel.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Search + row (`:82-102`) | confirmation dialog | yes | ✅ | Candidates are all other clients alphabetically; likely duplicates (same name, same phone) are not put first |
| "Merge profiles" (`ClientMergeSheet.swift`) | "Choose what to keep" only on a real conflict, then `mergeClient` | yes | 🔧 e93ecbd | A phone, e-mail or birthday only one profile has is always kept; she chooses only when both differ (`Models/Client/ClientMerger.swift`) (CLI-03) · 🔧 w5-ts3: "Profiles merged" toast after the sheet closes; a failure is a toast over the sheet (C14) |
States: loading ✅ · empty "No other profiles" ✅ · error Try again ✅ · merge error alert ✅.

### 4.4 About list  (`Clients/Profile/Info/AboutListSheet.swift`, `AboutListViewModel.swift`)
Reached from: one list row of the About tab, as its own sheet in the client's mist (D308, CV-SO3/SO4); the pushed Client knowledge page is gone. The note is not here any more (`ClientNoteSheet`); the client is read again before saving, so a line kept meanwhile stays.
Purpose: keep what she must remember in lists: allergies, sensitivities, preferences, recurring requests.
Next step shown: Save in the corner - ✅; nothing is saved until Save; Cancel asks.
Taps from Home / appointment / client: 4 / 3 / 2 (About, a row)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Allergies (first): a list with a check that ends in "New option" (`OptionCheckList`, D163) | the red line on the record, appointment notice, Before you start, export | yes | 🔧 a1f7c48 | CH-01 fixed. "Add to allergies" from a web health-form answer is not done (optional) |
| Sensitivities / Preferences / Recurring requests lists | same | yes | ✅ | |
| "New option" at the end of a list; long press on a saved word: rename, delete (D137) | `OptionAddSheet`; the word is this client's only (D297), her suggestions live in What to record | yes | 🔧 D163, D297 | Replaces the chips, "+ Add" and the entries as text fields (CLI-17) |
| Cancel (`:41-44`) | discard dialog | yes | ✅ | |
States: loading skeleton ✅ · error Try again ✅ · missing text ✅ · save error as one notice with Try again (D275) ✅.
Copy issues: (the "Client knowledge" title went with the pushed page: each sheet is titled by its list, "Allergies of Marina"); `clientKnowledge.allergies.footer` says "her profile" (gendered address of the client, the slice rule is "no gendered words"); the type's doc comment still says "three lists" (`:8-9`).

### 4.5 Answer page  (`Forms/Review/ClientAnswerView.swift` over `Health/Answer/HealthAnswerPage.swift`, D306, `HealthMinorLine.swift`, `ClientHealthViewModel.swift`)
D173 replaced the "Health and consents" folder with this page. Her papers (health forms, consents, patch tests, the review line, one Add) are on the record's Documents.
Reached from: a health form in Documents or History, the record's news line, Alerts ("Health form from Ana"), the send sheet.
Purpose: read what the client (or a guardian) answered, and note the guardian's consent for someone under 18.
Next step shown: for a minor, "Note the guardian's consent" right under the line that says so ✅; for an adult, nothing to do but read.
Taps from Home / appointment / client: 3 / 3 / 2 (Documents, the form)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Header (`Shared/Client/ClientAnswerHeader.swift`) | text: photo, name, "Health form · yesterday, 18:20" | yes | 🔧 D173 | Same header as the review of her own forms |
| Minor line (`HealthMinorLine.swift`) | "Note the guardian's consent" opens the consent sheet on the guardian kind | yes | 🔧 D173 | One line with the info icon, not a box |
| Answers (`Components/HealthAnswersLine.swift`) | read-only line of answers, the young person's name, who answered | partly | 🟡 | Left: no "Add allergy" from an answer (wave 5 AL-02) |
| Before you start: "No consent" / "No patch test" (appointment) | the sheet itself, over the appointment (`Sheets/HealthStartSheets.swift`) | yes | 🔧 D173 | Before, it went through the folder |
| Appointment row into her papers (`AppointmentMoreSection.swift`) | the record on Documents | yes | 🔧 D173 | Was "Health and consents" |
States: loading skeleton ✅ · load error with Try again ✅ · form gone ("This health form is gone") ✅ · sheet error kept above the answers ✅.
Copy issues: "Filled in for someone under 18" is reused as the minor line (the canvas said "Answered by a guardian. She is under 18."); the copywriter decides.

#### 4.5a Health form / consent record sheet  (`Health/Sheets/ConsentRecordSheet.swift`, `ConsentRecordViewModel.swift`)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Kind chips (`:83-95`) | kind | yes | ✅ | |
| Label, Signed + date, Note (`:29-37`, `:98-114`) | - | yes | ✅ | |
| "Scan paper" / "Add photo" (`ConsentRecordSheet.swift:162-169`) | VisionKit document camera (`Managers/Documents/`), or `PhotosPicker` | yes | 🔧 9eb4d628 | The signed paper is scanned straight into the record, one page as a photo, several as a PDF, never through her photo library (CLI-15) |
| "Choose file" (`:141-145`) | `fileImporter` | yes | ✅ | |
| Document preview (`Components/ConsentDocumentPreview.swift`) | inline only | partly | 🟡 | No full screen, zoom or share |
| Visit picker (`:152-172`) | links the paper to a visit | yes | ✅ | |
| Delete (`:180-186`, dialog `:62-68`) | deletes | yes | ✅ | |
| Close | asks "Discard?" when the sheet has changes | yes | 🔧 9eb4d628 | Close on a filled sheet asks first, like the other forms (CLI-15) |
| Save (`:197-202`) | saves, closes | yes | ✅ | |
Copy issues: the Save button reads "Save consent" and the delete button "Delete consent" even when the kind is "Health form" (`consent.save`, `consent.delete`); the title already follows the kind.

#### 4.5b Patch test sheet  (`Health/Sheets/PatchTestSheet.swift`, `PatchTestViewModel.swift`)
Create and edit (`PatchTestViewModel.swift`): product, area, date, hours watched, result chips, notes, Save. 🔧 30a3fdc, 8006723: the result starts unchosen and a saved test reopens here to be changed (CLI-05). 🔧 w5-ts3: Close asks before dropping typed text (discardChangesDialog, C40); Save says "Saved" (C39).

### Visit details  (`Records/Visit/VisitDetailContentView.swift`, `VisitCoverPhotos.swift`, `VisitDetailActions.swift`, `VisitAnswersLine.swift`, `VisitPhotosCard.swift`, `VisitLinksCard.swift`, `VisitDetailViewModel*.swift`)
Reached from: History cards, Photos group headers and tiles, and the visit form's Saved step.
Purpose: read everything one visit holds, complete or correct it, reuse it.
Next step shown: a draft has "Continue record" in the floating bar; a finalized visit has round actions: Compare, Create post, Care, Return (D163, V1) ✅
Taps from Home / appointment / client: 3 / 2 / 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Menu "Always remember" (`visitDetail.menu.remember`) | `RememberAlwaysSheet`: chips from this visit or her own words; a dated line in About, toast with Undo | yes | 🔧 W8 | Also the optional card of the Saved step |
| Header "Set visit day" (`VisitDetailHeader.swift`, the menu; W8: the state chips under the title) | Visit day sheet | yes | ✅ | |
| Add photo (`VisitPhotosCard.swift:35-39`) | the whole visit form (`openFlow`) | yes | 🟡 | Opens the full form for one photo |
| Round action Compare (with a before and an after) | compare sheet | yes | 🔧 D163 | |
| Round action Create post (only with a before and an after) | `PhotoPostView` | yes | 🔧 D163 | D143j |
| Long press on a photo: Type | changes its kind | yes | ✅ | D143d |
| Photo tile (`VisitPhotosCard.swift:59-64`) | photo viewer | yes | 🔧 cf18835d | Full-size viewer with zoom, who can see it, the permission box and Share for any photo (D143m), also on a locked visit (CLI-09) |
| "What was done" as a line, read only, with "Correct" beside it (`VisitAnswersLine.swift`) | read; the form or a correction | yes | 🔧 D163 | a corrected answer shows the old one struck through, when and why |
| "After the visit": reaction rows (`VisitLinksCard.swift`) | Incident detail sheet | yes | 🔧 VISIT-2 | one list card as in the prototype (D140f); opens the note read only, with its follow-up switch, Message and Book a check visit (CLI-14, d7eba0d) |
| "+ Log a reaction" (the card's add row, was a secondary button and "No reaction logged") | 4.9 tied to this visit | yes | 🔧 VISIT-2 | `AddRowLabel`, like every list's add row |
| Document row (`:57-77`) | nothing | no | 🟡 | The signed paper of this visit cannot be opened from here |
| Complete information (`:143-149`, `:237-243`) | the form (draft/open) or a logged correction (locked) | yes | ✅ | |
| Use as base (`:150-154`) | Reuse sheet → visit form | yes | ✅ | |
| Menu: Link to an appointment (`:195-200`) | dialog of that day's bookings (🔧 RECORDS-TREATMENT-01, f9afbbf) | yes | ✅ | |
| Menu: Add correction (locked, `:201-205`) | correction sheet: the kit's before → after, field chips, quick reasons, the required reason prompted "Why it changed" (was "Optional: …", VISIT-2 item 10); Save waits and the line under it says what is missing (FC-24); "Corrected … · reason" under the field (D129i) | yes | 🔧 VISIT-1, VISIT-2 | UI tests `testHistoryCorrectsALockedRecordOnlyWithAReason`, `testLockedVisitIsCorrectedNotEdited` |
| Change history (`:166-185`) | disclosure | yes | ✅ | |
| Round actions Care and Return | 3.6 on the Aftercare reply (general with no booking) / 3.1 with the service | yes | 🔧 D163 | opening the linked appointment from here is still missing 💡 |
States: loading ✅ · error Try again ✅ · missing "It may have been deleted with the client's data. Go back to the record." text only ✅ · action error notice ✅.
Copy issues: "Complete information" on a finalized record reads as "the record is incomplete"; three names for the incident action (see 4.1).

### 4.9 Incident (from the record)  (`Records/Incident/IncidentContentView.swift`, `IncidentViewModel.swift`)
Reached from: record menu and Visit details, both "Log a reaction" (CLI-25).
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| What happened, how strong, area, what you did, visit, notes on a line, lists with a check | - | yes | 🔧 D163 | |
| "Follow up with the client" (`IncidentContentView.swift:160-166`) | stored as `Incident.needsFollowUp`, generic reminder tomorrow | yes | 🔧 d7eba0d | Saving with it on asks the check-in reminder for tomorrow when alerts are allowed, and the row shows "To follow up" (CLI-14) |
| Saved → "Log a reaction" → "Book a check visit" | 3.1 with a reaction-check prefill (🔧 d7cbba0) | yes | ✅ | |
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
| Include: health, consent, treatments, photos, internal notes | options | yes | 🔧 b509ce8f | The PDF now holds every health form with its answers, the patch tests, preferences and recurring requests (`Records/Support/RecordExportContent.swift`, D62-3) (CLI-06) |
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
| Text field | prefilled "Hi {name}! " for `.general`, or one of her quick replies | yes | 🔧 52be3f6b | Her quick replies that need no visit sit above the text as chips, filled in for this client with her booking link (CLI-21) |
| Open WhatsApp (`:124-138`) | `MessageService.send` → wa.me / sms / share | yes | ✅ | |
| Opened / share fallback (`:106-122`) | confirmation line, `ShareFallbackCard` | yes | ✅ | Sheet stays open after WhatsApp opened; Close is the only way out (fine) |
| Round "Message", or ⋯ "Message" without a phone | client message sheet, also without a phone | yes | 🔧 52be3f6b, D167 | Without a number the sheet shares the text another way (CLI-21) |
States: loading ✅ · missing ✅ · error Try again ✅.
Copy issues: the field label is "Message" (`messageClient.replies`) right under the title "Message Ana".

### Tags on a client  (`Clients/Form/ClientTagPicker.swift`)
Only inside 4.2 / 4.3: chips + "+ New tag" alert (`:35-44`). ✅ works. 💡 no way to tag from the record hero (chips are not tappable) or several clients at once from the list; the tag chip on the list filters (✅).

### 4.6 Import clients  (`Clients/Import/`)
Re-checked only for the endings (the audit found it complete): result "View clients" closes both sheets (`ClientsTabView.swift:50`, `NewClientView.swift:76-79`) ✅; paywall in the middle resumes with "Import the rest" ✅; "Send my booking link" after an import is still missing (CH-14, 💡); "Other booking apps, Coming soon" is removed before App Review (LP-03, D83, 🔧 69271df9).

Result sheet strips (owner, 2026-11-29, SHEET-1): with nothing under the title (no skipped rows, nothing waiting for a plan) the result's scroll view shrank to the width of its title, so the text sat off the gutter and the sheet's grey showed down both sides. 🔧 flow/w5-sheets: every sheet through `belloSheet` (sheet background `Palette.bg`), `StaggeredStack` fills the width; `ImportClientsUITests.testASmallGroupCanBeTriedFirst` asserts the gutter and the edge pixels. The choose step's "Before you import" lost its first letter on the list row's edge: inset like the card's labels.

Phone contacts (owner bug 2026-11-26, CLI-26): tapping Done in the system picker closed the whole import, so nothing was ever imported. 🔧 flow/w5-importfix: the picker is presented from a hidden UIKit host (`Managers/Import/ContactPickerHost.swift`), so its own dismissal closes only the picker; Cancel keeps the import open and the picker opens again. `ContactsImportUITests` drives the real picker (the `-uiContacts` fixture never showed it, which is why no test caught it).

### Hand-off from the client web into the record (Alerts "From your clients", `Alerts/Sections/MailboxAlertsSection.swift`)
The web pages (`client-web.md`) seal three things for her: health forms, check-ins and data requests. Where they land:
| Item | Lands | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Health form sent | stored on the client (`MailboxService`); one Alerts card per form, "Health form from Ana", opening that form's answer page (`MailboxImportedRow.swift`, D173); a notification tap opens the client (🔧 7f99c60) | yes | 🔧 b509ce8f | The card names the client and opens her health section; on the record the form row opens its answers (841d513a) (CLI-08) |
| Check-in (feeling, note, photo; "reports a reaction") | Alerts card naming the client and visit, with Log a reaction and Book a check visit for a reaction, Message, Open record and Handled (`MailboxCheckinRow.swift`) | partly | ⛔ | 🔧 b509ce8f did the client name, Log a reaction, Message and Open record; left: what the client sent never reaches the record, Log a reaction is not prefilled from it, and Handled drops it and its photo without asking (wave 5 FT-10) (CLI-01) |
| Copy / deletion request | Alerts card naming the matched client, with Export, Delete data, Open record, Tell and Mark as handled (`MailboxRequestRow.swift`) | yes | 🔧 b509ce8f | Leads to the matched client's Export or Delete; without a match she chooses the client (CLI-10) |
| Client's photo sent after booking (D177) | no Alerts card and no alert: a client with no photo gets it as her photo at once; a client with one keeps it and her record shows "Use the new photo?" with Use / Not now under the notices (`Cover/ClientPhotoOfferLine.swift`, `MailboxService+ClientPhotos.swift`); a photo that does not open or is not a usable picture leaves quietly | yes | 🆕 D177 | The offer lives in memory; the sealed item waits on the server until she answers (or its 30 days run out) |
| Unmatched / unopened | unmatched form: Choose client or Dismiss, which asks first; unopened: Dismiss | yes | 🔧 b509ce8f | An unmatched form can go into the client she picks, and dismissing it asks first (`MailboxUnmatchedRow.swift`); one that only looks like a client (the booking's phone, an older form's name) says "Looks like {name}" with It's {name} (D82, SEC-03, 🔧 35038773) |

---

## Backlog items
Wave 1 already fixed, not repeated below: allergies kept and shown everywhere (CH-01, 🔧 a1f7c48); "Stop online booking" now reaches the server (CH-02, 🔧 7a0ba0c); visit tied to today's booking (🔧 f9afbbf); "Book return" keeps the service and the check visit prefill (🔧 d7cbba0); notification taps open the client (🔧 7f99c60).

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| CLI-01 | Clients | Check-in from the web lands as an Alerts card with only "Handled": no client name, no "Open record", no "Log a reaction" prefilled with her note, and the photo is gone after Handled (`Alerts/Sections/MailboxAlertsSection.swift:43-54,75-87`). What the client sent never reaches the record (CH-04) | P1 | 🟡 the card names the client and offers Log a reaction and Open record (b509ce8f); left: what the client sent never reaches the record, Log a reaction is not prefilled from it, and Handled deletes it and its photo without asking (wave 5 FT-10); 🔧 8d71c4e1 (wave 5 FT-10: Mark as handled asks Keep in the record or Delete; kept, the feeling and note are sealed in the vault (`ClientCheckin`) and the photo is a private photo of the visit, before the server copy goes; Log a reaction starts from the client's words and the time they were sent; History lists kept check-ins) | clients.md |
| CLI-02 | Clients | New client requires phone AND e-mail, while the field says "Optional" and the rule's doc comment says optional (`Clients/Support/ClientFormRules.swift:11-14,56-78`, `clientForm.email.prompt`). The confirm-phone / confirm-e-mail double entry stays on purpose. Decide whether e-mail is required (CH-07) | P1 | 🔧 7228e03 (D62-2: e-mail optional, confirmed when typed) | clients.md |
| CLI-03 | Clients | Merge drops the merged profile's phone: she ends up with one client and one number fewer (CH-17) | P1 | 🔧 e93ecbd (asks only on a real conflict) | clients.md |
| CLI-04 | Clients | "Open existing client" from a duplicate warning opened from another tab only pops back, it never opens the other client (`Shared/ClientRecord/ClientRecordScreen.swift:46`, CH-13) | P1 | 🔧 09bbc339 (Open existing client opens her record from any tab) | clients.md |
| CLI-05 | Clients | A new patch test defaults to "No reaction" (`Health/Support/PatchTestDraft.swift:14`): saving without touching the result records an outcome she never chose. Default to "not read yet"; saved rows cannot be opened or edited (CH-08) | P1 | 🔧 30a3fdc, 8006723 (saved rows open and edit, no prefill) | clients.md |
| CLI-06 | Clients | Export of one client (the answer to a data request) leaves out health forms, patch tests and preferences (`Records/Export/RecordExportContent.swift`). Decide what a copy request must contain (CH-09) | P1 | stale: 🔧 b509ce8f (D62-3: the export holds every health form with its answers, the patch tests and her preferences) | clients.md |
| CLI-07 | Clients | Plain-text shortcuts on the record and list: the "Not back in 2+ months" strip (`Clients/Cards/WinBackStrip.swift:8-10`, while `AgendaRoute.winBack` is registered), the session plan card (`SessionPlanCard.swift:8-10`; tappable since 15bdb651, w4-plans, it opens the plan), the hero chips (no-shows → `noShowHistory`), the Info "Next" tile (`ClientInfoSection.swift:58-79`), habits (CH-11) | P2 | 🔧 f3ac4c15 (Not back strip opens Win back; session plan cards (w4-plans, `ClientPlansSection`), no-show chip and habits row, Info Next tile open their screens; Online booking stopped / Archived chips open Edit) | clients.md |
| CLI-08 | Clients | Health form row on Documents not tappable (`ClientDocumentsSection.swift:119-138`); Health (4.5) only reachable through Documents → Manage; the Alerts form card names no client although the import has the id (CH-03) | P2 | 🔧 841d513a (form row opens Health on that form's answers, a menu picks among several); Alerts form card names the client: b509ce8f | clients.md |
| CLI-09 | Clients | No photo viewer: photo tiles open the visit or nothing (`ClientPhotosSection.swift:166-169`, `VisitPhotosCard`); `PhotoDetailSheet` only exists inside `RecordRoute.history`, which no screen builds (CH-05) | P2 | 🔧 cf18835d (photo viewer: full screen, swipe, zoom, who can see it, Share for any photo since D143m, never the camera roll) | clients.md |
| CLI-10 | Clients | Data request card in Alerts has no button to the matched client's Export or Delete: she searches by hand (`MailboxAlertsSection.swift:107-115`, CH-04) | P2 | 🔧 b509ce8 (flow-mailbox: the data request card names the matched client and leads to their Export or Delete) | clients.md |
| CLI-11 | Clients | Archive is a silent no-op when another field of the form is invalid (`Clients/Form/ClientFormViewModel.swift:213-214`, CH-17) | P2 | 🔧 0b3c3a16 | clients.md |
| CLI-12 | Clients | "Delete her data" does not say she still has upcoming appointments, nor what happens to them (CH-10) | P2 | partly 🔧 700eb84f (names how many are still to come and the next; they are deleted with her data without telling her, so cancel them first to let her know); left: the server deletes her clients' future online bookings with no e-mail to the client (wave 5 SV-04, journeys J4 step 6) | clients.md |
| CLI-13 | Clients | Paywall on the 11th client: dismissing after buying does not retry the save; she must tap Save again and does not know (`Clients/Form/NewClientView.swift:74`, CH-15) | P2 | 🔧 0b3c3a16 (a plan bought on the paywall continues the save) | clients.md |
| CLI-14 | Clients | Incident "Follow up" toggle is stored and never read anywhere (`Records/Incident/IncidentContentView.swift:157-162`, only written in `IncidentRules.swift:26`): no reminder, no list, no badge | P2 | 🔧 d7eba0d (Follow up: chip on the row, Incident detail toggle, generic reminder tomorrow 10:00) | clients.md |
| CLI-15 | Clients | Consent / paper form sheet: photo library only, no camera or document scan (`ConsentRecordSheet.swift:136-146`, CH-06); Close discards a filled sheet without asking | P2 | 🔧 9eb4d628 (Scan paper with the document camera, one page a photo, several a PDF; Close asks first) | clients.md |
| CLI-16 | Clients | Clients list "Try again" after a failed first load calls `refresh()` but never restarts the vault watch (`Clients/ClientsViewModel.swift:94-96`) | P2 | 🔧 8087b878 | clients.md |
| CLI-17 | Clients | Knowledge entries (likes, cautions, allergies text) cannot be edited, only added or deleted; the doc comment still says "three lists" | P2 | 🔧 8529f6f1 (each entry is a text field; emptied entries drop on Done) | clients.md |
| CLI-18 | Clients | After "New client" and on the empty list, no "Save and book" / "Send my booking link" (`NewClientView.swift:10-11` header comment out of date, CH-14) | P2 | 🔧 f3ac4c15 (Save and book on New client from the Clients tab; Share your booking link on the empty list; Send your booking link on a never-seen client's record) | clients.md |
| CLI-19 | Clients | Client picker sheet (new appointment) has no "New client": she must leave the flow to add one | P2 | 🔧 e81613b9 (New client on top of the picker and in its empty state; saving her picks her) | clients.md |
| CLI-20 | Clients | Record primary action is always "Register visit"; on a non-visit day the next job (book her next one, message her) is not the obvious one | P2 | 🔧 f3ac4c15 (`ClientRecordNextStep`: Register visit on her visit day, Message about next visit with one ahead, Book next visit otherwise; Register visit always beside it) | clients.md |
| CLI-21 | Clients | General "Message" from the record offers no quick replies; the hero Message button hides without a phone although the sheet can share without one (`ClientProfileViewModel.swift:71-73`, `ClientMessageComposer.swift:26-28`) | P3 | 🔧 52be3f6b (quick replies without a visit as chips; without a phone Message is in the ⋯ menu and the sheet shares the text another way; D167) | clients.md |
| CLI-22 | Clients | Search on "All" never finds archived clients and says nothing (`ClientListFilter.swift:33`); "no matches" has no "Clear search" | P3 | 🔧 b90544f1 | clients.md |
| CLI-23 | Clients | Dead code: `HealthConsentRow`, `ClientHealthSummary`, `clientProfile.record.*.detail` and `clientProfile.record.history*` keys have no reader (CH-12) | P3 | 🔧 b90544f1, 96722e98 | clients.md |
| CLI-24 | Clients | Row swipe / long-press actions (Call, Message, New appointment) with native `swipeActions` / `contextMenu` | P3 | 🔧 17e705ff, f3ac4c15 (Book, Message, Call as swipe actions and long-press menu; archived rows have none) | clients.md |
| CLI-25 | Clients | Copy for the copywriter: three labels for Edit; "New appointment" vs "Book"; "Report an incident" / "Log a reaction" / "Note an incident"; "Client knowledge"; "her/she" for the client in `clientKnowledge.allergies.footer`, `health.forms.empty`, `health.consent.empty`, `consent.signed.subtitle`, `exportRecord.audience.doctorHint`, `exportRecord.footer`; "Back to profile" from Edit; "Complete information"; `incident.saved.message` vs lock note; "Message" label under "Message Ana"; `clientForm.note.prompt`, `clientForm.error.save`; "Save consent" / "Delete consent" on health forms; `health.section.answers` (CH-16) | P3 | 🔧 w3-work (Edit, New appointment / Book, one "Log a reaction", `incident.saved.message`) + dd5f89b6 (rest: "What you remember", "Complete or correct", "Save form" / "Delete form", `health.section.answers`, `clientForm.note.prompt`, `clientForm.error.save`, Export "Done", `incident.lockNote` for D70; the her/she keys read "the client" / "they"); copywriter pass f86406b0 | clients.md |
| CLI-26 | Clients | Import from phone contacts did nothing: Done in the system picker closed the whole import sheet (picker embedded as SwiftUI sheet content) | P0 | 🔧 flow/w5-importfix (UIKit host presents the picker; unit + real-picker UI test; device UI run pending "Enable UI Automation") | clients.md |

## Not covered
- Import internals (only its endings were re-checked; the audit found it complete).
- Camera capture, photo editing and the before/after comparison internals.
- No-show history, session plans and win-back screens themselves (Agenda area); only the links into them from the record.
- VoiceOver order, Dynamic Type at the largest sizes, contrast: not measured in this pass. VoiceOver rotors (🔧 w5-axv):
  "Allergies" and "Cancels often" on the list, "History" on a client's record; checked on the iPhone, not by XCUITest.
- Copy in the 13 other localizations (only English was read).
- Vault sync, backup and restore; behavior with thousands of clients.
