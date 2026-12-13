# Client and visit: every screen, sheet, option and state (inventory, 2026-12-10)

The base for the client and visit consistency canvas (branch `design/client-visit-canvas`, worktree `w50-client-canvas`,
from `flow/forms-p8` at `b2843efa7` plus `design/more-refine-canvas` merged three times, last at `5147bf160`, which only reorganized the More canvas by item; board ids and the pending items 19-26 unchanged). Every screen,
sheet, menu, alert and confirmation around **the client** (her record and its four tabs) and **the visit** (before,
during, after), for the professional and for the client (web pages and client mode), read in the code. The flow maps
(`docs/flows/clients.md`, `daily-work.md`, `client-web.md`) were used as leads only.

**How it was read.** Routes first (`ClientsRoute`, `RecordRoute`, `RecordSheet`, `AgendaRoute`/`AgendaSheet`,
`ClientsTabView`, `RecordDestinations`), then each destination's view, rows, sheets and support types. The patterns
(background, save, add, errors, empty, confirmations, chips, notices, Pro) were counted over every file of each screen
and checked by eye. Strings are the English and pt-BR of `Localizable.xcstrings`. Paths are under `BelloHub/Screens/`
unless written in full. **Every "built vs canvas" verdict is from the code at `b2843efa7`, with no capture** (the
build lock is shared; no simulator was run). Where the code does not settle something the entry says "unsure".

**The rules it is checked against.** `docs/plans/design-language.md` (one clear thing on top, mist, round actions,
timeline, one Filter and one Add, options as a list with a check, at most two notices, only what exists, brand-art
empty states, fewer screens, every state drawn, and the newest rule **"For someone new to apps"**: show the result live,
one obvious next step, related things in one place, plain words, the important button never renames or hides), and the
approved More rules R1 to R11 of `docs/plans/more-canvas-2026-12.md` (approved 2026-12-10; **items 19 to 26, "one
place for the record", still wait for the owner**: the record-setup boards MR-C2 to MR-C16 and MR-O9 to MR-O11 are
the newest proposal, not yet approved).

**The approved canvases of this area** (newest wins where two disagree; `design/prototype/`):
| Canvas | Covers | State |
|---|---|---|
| `clientes-2026-11` | Clients, record, visit, forms (first pass) | approved 2026-11-30, built; superseded where the ones below differ |
| `camera-2026-12` | camera, before/after, posts | approved 2026-12-01; **stays as approved** (outside the new language) |
| `ficha-2026-12` | record: empty states (V2), cover, History, Photos, About, Documents, loading/errors/light, "3C" | approved, built (D161) |
| `formularios-r2-2026-12` | register (q1, q4), options as a list (q2), new field (q3), saved (q5), the visit (q5b), the answer (q6), forms (q7), send (q8), mist (q9) | approved (D163, D164), built; **the base of this canvas** |
| `registrar-compacto-2026-12` | lighter Register; health: open one answer | approved, built (D172) |
| `saude-resposta-2026-12` | the health form's answer page, the folder goes | approved, built (D173) |
| `ficha-abas-2026-12` | one fixed height for the four tabs | approved, built (D175) |
| `documentos-adicionar-2026-12` | Documents › Add: send, ask a signature, signed paper, file, patch test | approved, built (D188) |
| `foto-cliente-2026-12` | the client's photo from the booking page | approved, built (D177) |
| `formularios-fluxos-2026-12` (branch `design/forms-flows-canvas`, worktree w36) | Documents (A23a, F7, F8a, A22, A23c-f), client mode (F9b-F9h), link pages (W*), care moments (F13-F18) | approved 2026-12-08, built P1-P9 except where said |
| `fila-envio-2026-12` | To send | approved (D176), built |
| `mais-2026-12` | More, incl. the record setup (C), "Ajustar esta ficha" (O9, O10) | approved 2026-12-10 except items 19-26 |

**Legend for states.** E empty · L loading · Er error · Off offline · 1st first time · Pro no Pro or locked · LT long
text · AX large text · RTL right to left · LD light and dark. ✓ in code · — does not apply · ✗ missing · ? unsure.
AX, RTL and LD come mostly from shared pieces (`ListRowContent`, `ListCard`, `SectionHeader`, `Palette`, `OptionCheckRow`)
and the audits that open the screen (`RecordAuditUITests`, `TreatmentFlowAuditUITests`, `HealthAuditUITests`,
`ClientsAuditUITests`, `AppointmentAuditUITests`, `LargerTextUITests`, `LocalizationScreenshotUITests`,
`SheetSurfaceAuditUITests+Visits`); RTL is "?" unless a test or a canvas board covers it.

**Two families today.** This split explains most of what follows:
- **On the client's mist** (`MistBackdrop` / `onClientMist`): the record, the appointment, Register visit and its
  Saved step, visit details, the reaction sheets, the health answer page, the answer review and its "Always remember"
  sheet, the send sheet, and the signed paper, file and patch test sheets.
- **Plain `Palette.bg`**: Clients list (mist only empty), New client, Edit client, the About editors (lists, note,
  field), Export, Organize photos, Compare, Remember always, the signed copy, the visit's small sheets (service, plan,
  writing page, visit day, reuse), the new-option sheet, the Add sheet and the session plan. Client mode has its own
  forms wash.

## Contents

0. [Entry points](#0-entry-points)
1. [Clients: list, new, edit](#1-clients-list-new-edit)
2. [The record: top and ⋯ menu](#2-the-record-top-and--menu)
3. [The record: About](#3-the-record-about)
4. [The record: History](#4-the-record-history)
5. [The record: Photos](#5-the-record-photos)
6. [The record: Documents (and the answer pages)](#6-the-record-documents-and-the-answer-pages)
7. [The visit: before](#7-the-visit-before)
8. [The visit: during (Register visit)](#8-the-visit-during-register-visit)
9. [The visit: after (Saved, visit details, reactions)](#9-the-visit-after-saved-visit-details-reactions)
10. [The client's side: link pages (web)](#10-the-clients-side-link-pages-web)
11. [The client's side: client mode](#11-the-clients-side-client-mode)
12. [Where the record setup shows up](#12-where-the-record-setup-shows-up)
13. [Inconsistencies between screens (each with one rule)](#13-inconsistencies-between-screens)
14. [Built vs approved canvas: the gaps](#14-built-vs-approved-canvas-the-gaps)
15. [Duplicate doors and screens that could merge](#15-duplicate-doors-and-screens-that-could-merge)
16. [Impact map](#16-impact-map)
17. [Proposed canvas outline](#17-proposed-canvas-outline)
18. [Dead code and stale docs found on the way](#18-dead-code-and-stale-docs-found-on-the-way)

**Count (about, screens and sheets, from the entries).** Clients 7; record top and menu 4; About 7; History 3; Photos 6
(camera and post as pointers); Documents 11; before 5; during 13; after 12; web 9; client mode 9. About 86, plus about 20
confirmations, counted in each entry.

---

## 0. Entry points

| From | Door | Lands on | Taps from Home |
|---|---|---|---|
| Clients tab | row; swipe or long press: Book, Message, Call (`ClientRowActions`) | the record (History) | 1 |
| Clients tab | `+`, Import, the empty state's three choices | New client sheet, Import sheet | 1 |
| Clients list | "Not back in 2+ months" strip | Win back (`AgendaRoute.winBack`) | 1 |
| Clients list filter "To review N" | a client with an answer to see | the record | 2 |
| Agenda / Home day row / Home card | an appointment | 3.2 Appointment (its client name pushes `ClientRecordScreen`) | 1 to 2 |
| Appointment | round "Register visit" / "Continue" (from 60 min before), pinned bar | Register visit, linked to the booking | 2 |
| Appointment | Before you start: Sign here, Send, Ask by link, Update here, No consent, No patch test | client mode / send sheet / the sheet over the appointment | 2 |
| Appointment | "Documents" row in the end card (`AppointmentMoreSection`) | the record on Documents | 2 |
| Home | Register visit (`ClientPickerSheet`, "New client" on top) | Register visit with no booking | 2 + pick |
| Home / Alerts | "Records to finish" (`RecordPendingSection`), "To sort out" | Register visit on that draft or booking | 1 to 2 |
| Alerts | "Answers to review" (`AnswersToReviewSection`, F12) | the answer review / health answer page / signed copy | 1 |
| Alerts | "From your clients": check-in, data request, unmatched form, client photo (`MailboxAlertsSection`) | Log a reaction prefilled, the record, Export, Delete data | 1 |
| Alerts | "To send" (fila) incl. "Follow-up photos" | the send sheet for that form (`SendQueueFormLinkSheet`) | 1 |
| Notifications | health form received, answer arrived, reminder of a follow-up | the record / the answer | 1 |
| New client saved (A30, D237) | "Send health form" card on the record's first screen, or Later | Message sheet on the health form | 0 |
| Booking request accepted (A30) | the same `HealthFormNextStepCard` | Message sheet | — |
| Saved step | "Open" | visit details inside the flow (nested full screen, RT-15) | — |
| More › Forms › a form's detail | "Fill in here" → "Who is it for?" (`ClientModeWhoSheet`) | client mode | 3 |

Findings: the record is reached by two stacks (Clients tab `ClientsRoute` and `ClientRecordScreen` from other tabs),
which wire the same screens twice (unsure whether every sheet behaves the same from both; `ClientRecordScreen` says
"editing, what she knows and health push here"). The cancelled and no-show lines of History open nothing (4.1).

---

## 1. Clients: list, new, edit

### 1.1 Clients list (`Clients/ClientsView`, `ClientsTabView`, `Cards/`, `Rows/`)
**Reached from:** the Clients tab; a notification for a client. **Shows:** large inline title, search (name, tag, phone),
the `FilterMenu` in the list header (All / To review N / New / Due to return / Cancels often / per tag / Archived), the
win-back `ActionLine` strip, the free-registration counter line, `ClientRow` rows (face or initials, D159; last visit or
"Booked for…", one badge), native swipe and long-press (Book, Message, Call). Toolbar: one `+` (Import moved into the
empty state and New client). Native list.
**States:** E ✓ (brand-art `EmptyState` with three `.choice` rows: Import "Fastest", Add, Share your link, on the mist) ·
L ✓ six skeleton rows · Er ✓ (EmptyState with Try again; with data, an inline warning "Couldn't refresh") · Off — (vault
is local) · 1st ✓ (the empty state) · Pro ✓ (counter line opens the paywall; the 11th save opens it) · LT ✓ · AX ✓
(`ClientsAuditUITests`, `LargerTextUITests`) · RTL ? · LD ✓.
**Canvas:** `clientes-2026-11` (list) and the empty "Proposal A" (w5-empty). Matches as far as the code shows.
**Language:** the list sits on the plain background once it has rows, on the mist when empty (switches as she adds the
first client). "Due to return" (filter) and "Not back in 2+ months" (strip) are one idea in two words. A failed call is a
system `.alert`.

### 1.2 New client (sheet; `Clients/Form/NewClientView`, `ClientFormFields`, `ClientTagPicker`, `ClientTagList`)
**Reached from:** Clients `+`, the empty state, New appointment's client picker ("New client"), Home's Register visit
picker. **Shows:** an `ActionRow` "Import many at once" (opens Import over the sheet), name, WhatsApp + confirm
(`PhoneNumberField` rules), e-mail + confirm when typed, Tags (a row that pushes `ClientTagList`: tick, "New tag" in the
system alert, swipe Edit/Delete), the "Important to know" note (`BelloNoteField`) with its footer, the registration
note "x of 10 used". **Save is a bottom bar**: "Save" primary and "Save and book" secondary (from the Clients tab only);
Cancel top-left asks before discarding.
**Then:** the new record opens with the A30 card "Send health form / Later".
**States:** E — · L — · Er system `.alert` "Something went wrong" (save) ✗ vs D125; field errors under each field after
the first Save ✓ · Off — · 1st ✓ · Pro ✓ paywall sheet; a plan bought continues the save (CLI-13) · LT ? · AX ✓ · RTL ?
· LD ✓ (plain).
**Canvas:** `clientes-2026-11`; no board in the new language. **Differs** from MR-R2 (corner "Salvar", dimmed until
changed) and MR-R8 (no system alerts). Allergies cannot be added here (only after the first save, AL-02): related
things are not in one place.

### 1.3 Edit client (push; `ClientEditView`, `ClientEditBookingSection`, `ClientDeleteDataRow`, `BirthdayField`)
**Reached from:** the record's ⋯ Edit; About › Details "Edit"; the cover chips "Online booking stopped" / "Archived".
**Shows:** the same fields, birthday (three native menus), tags; "Online booking" switch + private reason with the
queue status line; "Reminders and follow-ups" switch; then Archive / Restore, Merge with a duplicate, Export data,
Delete data (the two answers to a data request together). **Save is the toolbar ✓** (`ToolbarConfirmButton`); Cancel
asks.
**Confirmations:** discard; archive (confirm, toast with Undo); merge (sheet → confirm → "Choose what to keep" only on a
real conflict); delete data (names the appointments still to come) with a system `.alert` on failure.
**States:** L ✓ skeleton · Er ✓ Try again · missing ✓ text · save error ✗ system `.alert` · Pro — · AX ✓ · RTL ? · LD ✓
(plain).
**Canvas:** none in the new language. **Differs:** ✓ instead of the corner word (R2); system alerts (R8); "Export data"
here vs "Export record" in the menu and Documents (one sheet, three doors, two names).

### 1.4 Merge with a duplicate (sheet; `ClientMergeSheet`, `ClientMergeConflictsView` push, `ClientMergeViewModel`)
Search + rows (all clients alphabetically, likely duplicates not first), confirmation dialog, conflicts as native inline
pickers. States: L ✓ · E ✓ "No other profiles" · Er ✓ Try again · merge error ✗ system `.alert` (and a toast). Plain.
No canvas; it is rare and already native: keep, only the error.

### 1.5 Tags on a client (inside 1.2 / 1.3; `ClientTagPicker` → `ClientTagList`)
A row with the tags' names that pushes a checked list with "New tag" first (system alert with a field, which the More
canvas keeps: MR-C6). Not reachable from the record (the cover chips are labels). Matches MR-C6's pattern (list with a
check), except "Add" is a first row, not the corner word (R5).

### 1.6 Import clients (sheet; `Clients/Import/`)
Pointer: MR-C7 (fica). Doors: Clients empty state, New client row, More. Not redrawn.

### 1.7 Client picker (sheet; `Shared/ClientRecord/ClientPickerSheet`, `ClientPickerList`)
Home › Register visit, and "Who is it for?" in Forms › Fill in here (`ClientModeWhoSheet`). Search, "New client" as the
bar's `+` and in the empty state (CLI-19). States: E ✓ "No clients yet / Add a client first" · L ? · Er ? (reads
`AgendaDigestService`, unsure what a failed read shows). Plain. **The plus icon** here vs the word "Adicionar" (R5).

---

## 2. The record: top and ⋯ menu

### 2.1 The record's top (`Clients/Profile/ClientProfileView`, `Cover/`, `ClientProfileViewModel`)
**Reached from:** every door of section 0. Pushed (Clients tab stack, or `ClientRecordScreen` from other tabs).
**Shows, top to bottom:** the cover (`ClientCover`: her photo full width up to the top edge, or her initials on the
drifting mist; name, the one line that matters now (`ClientCoverWords`: "Last time…", today, next), the return due, the
labels (`ClientCoverChips`: tags, Cancels often, N no-shows → history, Online booking stopped / Archived → Edit)); the
four round actions Book, Register, Message, Call with the day's next step in orange (`ClientRecordNextStep`, D161; no
phone → Message and Call leave the row); the A30 card right after New client; at most two notices
(`ClientCoverNotices`: allergies and sensitivities in one red line that opens About; one amber "Para ver" line,
`ClientNewsLine`); the client-photo offer line (D177, "Use the new photo?" Use / Keep current); then the segmented
History / Photos / About / Documents (`SegmentedChoiceRow`, a menu at AX sizes), which parks under the bar (D175); the
bar then shows face, name and allergy (`ClientBarHeader`). Tap on the photo or initials: the photo menu (take, choose,
view, move and scale, remove; `AvatarPhotoPicker`).
**States:** L ✓ `ClientCoverSkeleton` on the mist · Er ✓ (brand EmptyState "Couldn't load this profile" + Try again) ·
missing ✓ ("This profile is no longer here" + Go back) · empty tab ✓ (the tab's brand-art state, the page on the mist,
`RecordEmptyPart`) · Off — · 1st ✓ (ficha "Primeira vez, sem foto") · Pro — (nothing on the record is Pro; Send of her
own forms is) · LT ✓ long name (ficha "Nome longo") · AX ✓ (`RecordAuditUITests`, `RecordTabsUITests`) · RTL ? · LD ✓
(ficha "Modo claro"). A failed call is a system `.alert` ✗.
**Canvas:** `ficha-2026-12` Capa (all nine situations) + `ficha-abas-2026-12`. **Matches** in structure (from code).
Differences: the "Para ver" line and the A30 card can stack with the allergy line and the photo offer: that can be four
lines under the cover against "at most two notices" (the photo offer and A30 are not counted as notices in code; unsure
whether the canvas meant them to be).

### 2.2 The ⋯ menu (`ClientRecordActionsMenu`)
Edit, New appointment, Message, Call (with a number), New treatment plan, Send form, Send your booking link (a client
never seen); divider; Log a reaction, Export record. Native `Menu`.
**Language:** "New appointment" (menu) vs the round "Book"/"Agendar" for the same action (CLI-25 said one verb);
Message and Call appear both as round actions and in the menu on purpose (D175). Export is here and in Documents and in
Edit. **Proposal:** keep the menu; one verb per action; Export in one place (Documents) with the menu as its shortcut.

### 2.3 Send health form card (A30, `Shared/FormLink/HealthFormNextStepCard`)
Only right after she saved the client in the app (and after accepting a first booking request in Alerts). "Send health
form" → the message sheet on the health form; "Later" hides it. It sits between the round actions and the notices.
Matches F/A30. **Note:** it sends through the Message sheet (`ClientMessageRequest.healthForm`), while Documents and
the ⋯ menu send through the send sheet (`FormSendSheet`): two senders for the same link (section 15).

### 2.4 Calls and messages from the record
Message → `ClientMessageView` sheet (quick replies as chips, WhatsApp / SMS / share; D179). Call → system call, a
system `.alert` when the iPhone cannot call. Out of scope for redrawing (Messages are in More's G section).

---

## 3. The record: About

### 3.1 About tab (`Profile/Info/ClientInfoSection`, `AboutClientCard`, `AboutClientRowView`, `HabitsCard`, `ClientPlansSection`, `SessionPlanCard`)
**Shows:** "Bom lembrar" (`clientRecord.about.goodToRemember`) with **"+ Adicionar" in the section header**: only what
she noted (allergies in red, lists as chips, fields, the note, a switched-off field says so, a value kept from an answer
says since when), the footer "Só aparece o que você já anotou. Só você vê."; then "Planos de tratamento" (cards with
progress, past plans folded); "Dados" with **"Editar" in the header** (phone, e-mail as selectable text, birthday, client
since); Habits folded in one row (opens; no-shows row → history).
**Where each row goes (three editors):** a list row (allergies, sensitivities, preferences, recurring requests) →
**pushes** 4.4 `ClientKnowledgeView` (all four lists on one page, ✓ Done in the toolbar, Cancel asks, tab bar hidden);
the note → `ClientNoteSheet` (dated lines, each corrected or removed with Undo; Save word in the corner); a field →
`ClientFieldFillSheet` (Save word in the corner); a switched-off field → the field editor (`FieldEditorSheet`); Add →
the "Adicionar em Sobre" sheet listing what is still empty + "Novo campo" (`NewRecordFieldSheet`).
**States:** E ✓ brand art "Nada anotado ainda" + Add · L (the record's) · Er save errors: field sheet ✓ notice inside;
Knowledge ✗ system `.alert`; note ✓ in the sheet · 1st ✓ · Pro — · LT ✓ (rows wrap) · AX ✓ (`ClientAboutUITests`,
audits) · RTL ? · LD ✓. Saved / removed with Undo / failed: toasts (ficha "Salvou", "Tirou, com desfazer", "Não
conseguiu salvar").
**Canvas:** `ficha-2026-12` Sobre (approved): **matches** (Bom lembrar + Adicionar, plans, "Contato e dados" (built:
"Dados"), Habits folded). The newest proposal **MR-O10** (More canvas, items 19-26 pending) changes it: "Importante
saber" (allergies, sensitivities, marked items, the note) then "O que lembrar" (preferences, requests, her fields) and a
quiet "Ajustar esta ficha" link that opens What to record › Sobre a cliente in a sheet. **Not built** (no such link in
code).
**Language:** three different editors for one card (push with ✓, sheet with a word, sheet with a word and dated
lines), and the push hides the tab bar: "related things in one place" and one save pattern both fail here. The note
also exists as "Important to know" on New client / Edit (one fact, two editors). "Bom lembrar" (About), "Important to
know" (summary, New client note), "Importante saber" (MR-O10) and "O que lembrar" (MR-O10) name overlapping things.

### 3.2 Client knowledge, the four lists (push; `Clients/Knowledge/ClientKnowledgeView`, `ClientKnowledgeViewModel`)
Allergies (first, with its footer), Sensitivities, Preferences, Recurring requests: each an `OptionCheckList` of her
saved words, this client's ticked, "New option" at the end (`OptionAddSheet`), long press on a word: rename, delete
(`savedOptionEditing`). Nothing saved until ✓. **Loading is a bare `ProgressView` spinner** (every other screen here uses
skeletons) ✗. Er ✓ EmptyState + Try again; missing ✓; save error ✗ system `.alert`. Plain.
**After the unification (MR-C5):** the words of Allergies etc. live in What to record › Alergias; on the client the list
is the same check list. **Proposal:** one sheet per row (the row's own list, Salvar in the corner), not one pushed page
for four lists.

### 3.3 Fill a field (sheet; `Profile/Info/ClientFieldFillSheet`)
The field's control (`TreatmentFieldInput`: words, number, one or several options with "New option", yes/no), Save in
the corner (`SheetConfirmButton`), closes only when the vault has it; failure stays in the sheet with Try again ✓
(R8-compliant); Cancel asks. Plain. Boards 14I-14M (r2 era). Matches R2 except "dimmed until changed" (unsure: it is
enabled when valid).

### 3.4 The note (sheet; `Profile/Info/ClientNoteSheet`, `ClientNoteViewModel`)
Dated lines, each editable in place, removed with Undo, a new line; Save in the corner (Try again on failure). Plain.
Board 14E/14F. Matches.

### 3.5 Add to About (sheet; `ClientAboutPresenter`, `AddChoicesSheet`)
"Adicionar em Sobre": only what is empty ("Só aparece o que ainda está vazio."), then "Novo campo". A sheet of rows (the
shared `AddChoicesSheet`), not a native menu. Matches ficha "Ao tocar em + Adicionar"; **differs** from R5 (a native
menu when more than one thing can be added).

### 3.6 New field (sheet; `Shared/RecordFields/NewRecordFieldSheet` → `FieldEditorSheet`)
The one field editor (D130) with the place fixed by the door ("Na ficha da cliente"), "Tipo de resposta" as a checked
list, options rows edited in place with "Add option", "Aparece em", Save/Add word in the corner, discard asks. Back on
About the new row is highlighted. **After MR-C4/C5:** the editor gains "Na ficha aparece assim:" (the live preview) and
"Sugestões" with use counts. Plain.

### 3.7 Treatment plan (push; `Appointments/SessionPlan/`)
Reached from About's plan card and ⋯ New treatment plan (also the appointment and visit form). Form + timeline card;
"Book session n" or "Save" at the bottom; finish/stop/resume in a toolbar menu. Plain. No canvas in the new language
(D62-9). **Differs:** bottom Save (R2), plain background; its timeline is a card of its own style (`SessionPlanTimelineCard`)
while the language says "a line of dots". Small; list it as "Muda · 2".

---

## 4. The record: History

### 4.1 History tab (`Profile/History/RecordTimelineSection`, `RecordTimelineLine`, `RecordTimelineRow`, `VisitTimelineRow`, `RecordEventRow`, `TimelineBookingRow`, `NextBookingRow`, `UnlinkedPhotosCard`)
**Shows:** the next booking first (agenda dot, service, time, state → the appointment); "Photos without a visit" card →
Organize photos; then one timeline by month, newest first (or the new ones first when she came from "Para ver"): visits
(day, service, what she noted, photos, a Draft chip), visits with no day (hollow dot, says so), bookings with no record
("Visit with no record" + "Register", only the link is a button), cancelled and no-show lines (grey dot, **open
nothing**), reactions (→ Incident detail), check-ins (→ its Alerts card), health forms (→ answer page), answers (→ review),
links waiting (→ link status), what changed in About (→ About with the field marked). **One `FilterMenu`** at the end of
the first header: All / Visits / Answers / Check-ins.
**States:** E ✓ brand art "Nenhum atendimento ainda" (no action: the round Register is above) · filter with no result ✓
(ficha) · L ✓ (record) · Er (record) · 1st ✓ · LT ✓ lines never cut · AX ✓ one column (ficha "Letra grande") · RTL ? ·
LD ✓.
**Canvas:** `ficha-2026-12` Histórico (t1 + i3h, all line kinds): **matches** (from code). Gaps: the cancelled / no-show
line was drawn as a quiet line too, but the language's "one obvious next step" asks that it open the appointment
(rebook, message), CLI flow note 🟡; a draft opens the details, then "Continue record" is one more tap.

### 4.2 Organize photos (sheet; `Records/Organize/`)
One row per photo with "Place in a visit" (a menu of her visits); ✓ in the toolbar to close; done state is a brand-art
"all placed" EmptyState. Er ✓ notice. Plain. No canvas of its own (ficha "Fotos sem atendimento" draws the card only).
**Differs:** toolbar ✓ for "close" (it saves on each pick) where R4 says a screen that saves on change needs no button.

### 4.3 Record history 4.7 (`Records/History/RecordHistoryView`, `RecordHistoryCard`, `RecordPhotosSection`, `PhotoDetailSheet`, `RecordCorrectionSheet`)
Only reachable from the DEBUG route (`HealthDebugRoute`); `RecordRoute.history` has no door. Duplicates the photo viewer
(`PhotoDetailSheet`) and the visit's change history. **Status: Sai** (keep `RecordCorrectionSheet`, which visit details
uses).

---

## 5. The record: Photos

### 5.1 Photos tab (`Profile/Photos/ClientPhotosSection`, `ClientPhotosLatest`, `ClientPhotosCompareBar`, `ClientPhotoVisitGroup`, `ClientPhotoSessionsCard`, `ClientPhotosNeedTwo`)
**Shows:** the latest before and after side by side (one under the other at AX); Compare and, with a pair, "Create
post" in orange; then a grid per visit titled by day and service (→ visit details), "Create post" under a visit's pair,
a treatment in sessions as a row of up to four with "Create progress post"; the one-photo notice ("the camera repeats
this framing next time"); **one `FilterMenu`** (kinds). A tile opens the viewer; long press "Type". Under the grid, a
quiet line when the latest consent covers photos (`clientRecord.photos.consented`, check icon).
**States:** E ✓ brand art "Nenhuma foto ainda" · one photo ✓ · picking two ✓ · L (thumbnails: quiet placeholder; a photo
that will not open shows a warning sign) ✓ · filter with no result ✓ · AX ✓ (`RecordPhotosUITests`) · RTL ? · LD ✓.
**Canvas:** `ficha-2026-12` Fotos (t2 + i3p): **matches** (from code). **Image use:** what the client agreed to (the
consent's separate image-use tick, D227) shows only as that one quiet line; the viewer's "who can see it" and the
post's permission box (D143l/m) do not read it. Unsure whether the canvas wanted it in the viewer; worth a board
(image use in one place).

### 5.2 Photo viewer (full screen; `Records/PhotoViewer/`)
Swipe, pinch and double-tap zoom, day and kind, "who can see it" (menu), the permission box, Share (protected temp
file, never the camera roll). States: L ✓ · Er ✓ (brand EmptyState) · missing ✓. Camera-2026-12 / CLI-09 era; **stays**
with the camera canvas.

### 5.3 Compare (sheet; `Records/Components/PhotoCompareSheet`, `BeforeAfterCompareView`)
Side by side or the system slider; "Choose other photos" goes back to pick two; ✓ to close. Plain. Stays (camera canvas);
only the close ✓ vs the word is in question (R2 is for editors; a viewer's close stays the system ✓ or ✕: list as Igual).

### 5.4 Create post (full screen; `Shared/PhotoPost/`) and Camera (`Treatment/Steps/Camera/`)
**Pointers only:** `camera-2026-12` stays as approved on 2026-12-01 (design-language.md "Not in this language").

### 5.5 Add a photo to a saved visit
From visit details' "+ Adicionar" (header of Photos): **opens the whole Register visit** to add one photo (🟡 flow
note). The language's "one obvious next step" asks the camera to open straight on that visit. **Status: Muda.**

---

## 6. The record: Documents (and the answer pages)

### 6.1 Documents tab (`Profile/Documents/ClientDocumentsSection`, `ClientDocumentRow`, `ClientFileRow`, `HealthReviewLine`)
**Shows:** when the health form is due, an amber `ActionLine` on top ("Health form: review was due on…") that opens the
newest form; "**Adicionar documento**" as an `AddLinkButton` (a link-styled row at the top of the list, not in the
corner); then **three groups**: "Waiting" (links sent: "Sent yesterday · opened today, 9:12"; expired ones 7 days with
the Expired chip; a patch test to read later), "To see" (answers, health forms, files the client sent, not opened yet),
"Kept" (consents, signed papers, patch tests, files, answered forms) with the `FilterMenu` at the end of its header once
long (D188 H2); the review line ("Review every 6 months · Up to date · Next review on…") when not due; an **Export card**
("Exportar ficha · PDF para a cliente ou outro profissional"); the private footer.
**Add (sheet, `AddChoicesSheet` in two parts):** "On the client's phone": Send form ("Perguntas, fotos e arquivos por
link"), Ask for a signature (when consents exist); "On your iPhone": Fill in a form, Sign a consent (client mode),
Signed paper, File, Patch test. **No "Do seu papel" (Apple Intelligence) door** in code.
**Rows open:** a link → its status sheet (or the answer it brought); a health form → the answer page (push); an answer
→ the review (push); a consent signed by link or in person → the signed copy (sheet); a paper consent → the signed-paper
sheet; a patch test → its sheet; a file → its sheet.
**States:** E ✓ brand art "Nenhum documento ainda / Formulários, consentimentos e testes ficam aqui." + "Adicionar"
(secondary) · L ? (the section loads `ClientHealthViewModel` on appear; no skeleton in the section, unsure what shows
for a moment; A29a asks for the list's shape) · Er ? (a document that will not open: A29c draws "Não deu para abrir
'Exame de sangue'…"; in code a sheet's own error, unsure) · Off — (send has its own) · 1st ✓ · Pro: Send of her own
forms and consents, Fill in here, Sign here ✓ (Pro tag in the list; D242 opens the plan) · LT ✓ · AX ✓
(`DocumentsAddUITests`, `DocumentsKeptFilterUITests`, audits) · RTL ? · LD ✓.
**Canvas:** `formularios-fluxos-2026-12` **A23a** (two parts: "Esperando o cliente" with "Lembrar" on each row and only
Vencido with a chip + Reenviar; "Guardados · N" with the filter; rows say "Respondido / Assinado, aqui ou por link"),
**F7** (Add: "Do seu papel" Apple Intelligence door on top, then "Enviar para o celular do cliente" and "Fazer agora no
seu iPhone"), **A29c** (empty and error). **Differs:** (1) three groups instead of two ("To see" is extra; A23a folds
new arrivals into Guardados with Alerts doing the "to see"); (2) no "Lembrar" button on a waiting row (code: the row
opens the status sheet, where "send again" lives); (3) no "Do seu papel" door in Documents › Add (F7 built without it;
the door exists only in More › Forms, F1-ia); (4) Add is a sheet of rows, F7 and R5 say the native menu, and the
button is a row in the list, not the corner; (5) the Export card and the review line are not in A23a (ficha-2026-12
had both: the newer canvas wins, so they are a question for the owner).

### 6.2 Health form answer page (push; `Health/Answer/HealthFormAnswerView`, `HealthFormAnswerContentView`, `HealthMinorLine`, `HealthAnswersLine`)
**Shows:** `ClientAnswerHeader` (photo, serif name, "Health form · yesterday, 18:20"); for a minor one quiet line
"Filled in for someone under 18" + "Note the guardian's consent" (→ signed-paper sheet on the guardian kind); the answers
on a line (`HealthAnswerRow`); "Private. Only you can see this." No ⋯ menu, no bar.
**States:** L ✓ two skeleton blocks · Er ✓ (`ErrorNotice` with Try again, at the top: a third error style) · missing ✓
brand EmptyState · AX ✓ (`HealthAnswerUITests`, `HealthAuditUITests`) · LD ✓ · RTL ?. Mist.
**Canvas:** `saude-resposta-2026-12` (D173): **matches**. But the newer **F16** ("Revisar as respostas",
formularios-fluxos, approved 2026-12-08) draws the health form's review as: allergies the client noted at the top, "Mudou
desde a última vez" (before → now), the answers folded ("Ver as 8"), "Sua parte do formulário" (her own block), and
"opening marks it seen". **Not built for the health form**: the health form has no comparison, no allergies-on-top and
no "keep in the record" (Add allergy from an answer is still open, AL-02); only her own forms' review has these.

### 6.3 Answer review, her own forms (push; `Forms/Review/FormResponseReviewView`, `FormResponseReviewContentView`, cards, sheets)
**Shows:** `FormReviewHeader` (same layout as 6.2), the result rings (score, range, "3 more than on Oct 15", her text;
"where the points come from" sheet), every answer on a line with **Filter** (All / Only what changed / compare with…),
pink where it changed with "Before:", "+N" points, "Always remember" under an answer (→ `FormRememberSheet`, "In the
record" once kept), her own block (`FormOfficeCard`, D214), her note; the bar offers the next answer, or saves the note
("Save note" / "Save" in a `FloatingDock`). Opening it reviews it (D231).
**States:** L ✓ · Er load ✓ notice; save ✗ **system `.alert`** "Couldn't save" · first answer ✓ · no points ✓
(`FormPointsOfferLine`) · AX ✓ · LD ✓ · RTL ?. Mist.
**Canvas:** `formularios-r2` **q6** ("A resposta, sem abas"): **matches** in structure (from code); q6 ends with
"Concluir revisão", which D231 replaced (opening reviews it). F16 applies the same page to the health form (6.2).
**Merge:** 6.2 and 6.3 are one kind of page (an answer from a client) built twice; F16 says one page.

### 6.4 Always remember from an answer (sheet; `Forms/Review/Sheets/FormRememberSheet`)
Which answer (Change menu), which of her fields (dimmed with the reason when the type does not fit; "Novo campo" makes
one and comes back), what the field will say (before → after), the source answer; the button at the bottom (`FloatingDock`);
failure ✓ notice over the button. Mist. Board 7A (r2 era). **Differs:** the bottom button vs R2 corner word; this is the
third "remember" flow (see 9.3 and 15).

### 6.5 Send form / Ask for a signature (sheet; `Shared/FormLink/FormSendSheet`, `FormSendContentView`, `FormSendFormList`, `FormSendVisitRow`)
From the record: "Enviar para Ana" (no "To" row, D220), "What" with the health form and the service's suggested consent
ticked when due (F8a, D250), "Other" opens the full list (recently sent, all, search, "Or create one now"), the visit row,
the message preview, one button "Enviar pelo WhatsApp" (SMS fallback, share sheet without a number) in a `FloatingDock`.
Ask for a signature: the same sheet listing consents only. **States:** E ✓ ("No form to send yet" / "No consents yet",
brand EmptyState) · Off ✓ ("No connection. Nothing was sent.") · Pro ✓ (Pro tag, plan) · page not online ✓ · L ✓ · Er
✓ notices (`FormSendProblemNotice`, level 3) · AX ✓ (`FormSendUITests`). Mist.
**Canvas:** **F8a**, q8: **matches**.

### 6.6 Link status (sheet; `Shared/FormLink/FormLinkStatusView`, `FormLinkStepsList`, `FormLinkMenu`)
Who and which form, the link's honest history as a line, the message with its address, "Send" (her chat) with "Another
way", Copy and Turn off in the ⋯ menu (turning off asks). Gone ✓ brand EmptyState; offline line ✓. q8 "Esperando /
Expirado / Sem internet / Página fora do ar": **matches**. **Differs from A23a:** "Lembrar" is drawn on the Documents
row; in code it is one step in (open the status, then Send).

### 6.7 Signed copy (sheet; `Shared/ConsentCopy/ConsentCopyView`)
The PDF (her words or pages, ticks, image use, initials, name, signature, selfie, "Signed in person…"), Share and Print in
the toolbar. Missing ✓, Er ✓ (brand EmptyState). **Plain** (the other Documents sheets are on the mist). F17, A23c:
**matches**.

### 6.8 Signed paper (sheet; `Health/Sheets/ConsentRecordSheet`, `PaperSourcePicker`)
The paper first (three tiles: Scan, Photo, File; the name read from the sheet's title on the iPhone), what it is (kind
chips: consent, health form, guardian), the name, signed (on, today), the visit, the note under "More", the preview, Delete
(asks); **Save at the bottom** (`FloatingDock`, "Salvar"); Close asks. Mist. **Canvas:** documentos-adicionar §4
(proposal) and A21b, A23d: matches. **Differs:** bottom Save (R2). The kind is an inline native menu (D108): fine.

### 6.9 File (sheet; `Health/Sheets/ClientFileSheet`)
Same three tiles, "What is it" as **capsule chips** (`.belloChip`) by profession, name, day; bottom Save; Close asks; a file the
client sent opens here to be named or deleted. Mist. A22a, A23e: matches the canvas, but the capsules break D163 / R7
("options are a list with a check, never capsules"); bottom Save (R2).

### 6.10 Patch test (sheet; `Health/Sheets/PatchTestSheet`, `PatchTestViewModel`)
Product and place one tap each as **capsule chips** (`.belloChip`: her products, her profession's places), date, hours watched, result (none chosen at
first), notes; "See later" saves it to Waiting with a generic reminder at the end of the watch time; bottom Save; Close
asks. Mist. A22b, A23f: matches the canvas; capsules (R7) and bottom Save (R2) differ. A reaction in a test becomes the allergy line on the cover (A23f): unsure
it is wired (not found in code under that name).

### 6.11 Fill in here (sheet; `ClientMode/Entry/ClientModeChooserSheet`)
"Fill in a form" / "Sign a consent" from Documents › Add: her forms or consents in a `ListCard`, a pick opens client mode
(section 11). E ✓ brand EmptyState · Pro ✓ (plan). Plain. F7 says "tocar abre direto no modo cliente": one sheet in
between (a pick is needed; fine).

### 6.12 Export record (sheet; `Records/Export/`)
Copy for the client / for a health professional, what goes in (health, consent, treatments, photos, internal notes),
the period (a choice row), "Export PDF" then Share; `ClientSummaryHeader` on top. States via `RecordStateView` (brand EmptyState for
missing and error). Plain. No canvas in the new language. **Differs:** "Back to profile" / Done and the bottom buttons (R2); the
export has three doors (⋯ menu, Documents card, Edit's "Export data").

---

## 7. The visit: before

### 7.1 Appointment (push; `Appointments/AppointmentContentView`, `AppointmentBeforeVisitSection`, `AppointmentReadyLine`, `AppointmentMoreSection`)
**Reached from:** Agenda, Home, a notification. **Shows (client part):** the client's mist and header (name → the record),
the round actions (`AppointmentRoundActions`, Register visit / Continue from 60 min before; the menu at AX sizes), then **three "before"
blocks one under the other**: (1) `AppointmentBeforeVisitSection`: the `BeforeVisitCard` summary (allergies, what to
remember, last visit, "See all" → `AboutClientSheet`) and on a first visit "Send health form"; (2) `AppointmentReadyLine`
"Antes de começar": a timeline of dots (reminder sent, photo reminder, the health form's state from `PreVisitLines`,
consent signed or waiting); (3) `BeforeVisitCareCard` (`showsHealth: false`): the suggested consent with Sign here / Send /
No consent, the patch test. The end card `AppointmentMoreSection`: "Documents" → the record on Documents.
**States:** L ✓ · Er ✓ (failed save: system `.alert` "Not saved" ✗ R8) · first visit ✓ · health due ✓ · Pro ✓ (Sign here,
D242) · AX ✓ (`AppointmentAuditUITests`, `BeforeVisitUITests`) · RTL ? · LD ✓. Mist.
**Canvas:** **F13** ("Antes de começar": **one card** with the health form + the suggested consent, each with its one
button) and `formularios-r2` q5b. **Differs:** three stacked blocks where F13 has one; the health form shows twice (a
dot line in the ready line and the "Send health form" button in the summary) and in a third shape in Register visit (a
card row). The review period (`reviewEveryMonths`, default 6) drives the Documents due line, the review line and this
block: one fact, three shapes.

### 7.2 Before-visit summary (`Shared/Client/BeforeVisit/BeforeVisitCard`, `BeforeVisitPart`, `AboutClientSheet`)
Allergies first in red, then what to remember, last visit; "See all" opens `AboutClientSheet` (a read-only copy of
About's card, plain). Shown on the appointment and in Register visit (`ClientBarHeader` allergy). **Duplicate:** the
sheet repeats About with a different layout and no edit; the record's About is one tap away in the bar. `AboutClientHeader`
in the same folder has no callers (dead).

### 7.3 Before-visit care (`Shared/BeforeVisit/BeforeVisitCareCard`, `BeforeVisitCare`, `PreVisitReader`)
One shared card used by the appointment (without health) and Register visit (`VisitSignHereCard` → with health): the
health form (due / waiting / answered), the service's suggested consent (Sign here → client mode; Send → send sheet; "No
consent this time"), the patch test (D246-D249). F13: **matches as a card**; the appointment's extra two blocks are the
gap (7.1).

### 7.4 "Send health form" from the appointment (A30 on a first visit)
Opens the send sheet (`FormSendSheet`) on the health form. Same act as the record's A30 card (Message sheet), the ⋯ menu's
Send form and Documents › Add: four doors, two sheets (15).

---

## 8. The visit: during (Register visit)

Full-screen cover `.treatmentFlow` (`TreatmentFlowHost`, `TreatmentFlowViewModel` + extensions), on the client's mist.
Opened from the appointment, the record's round "Register", Home (picker), Alerts (drafts), visit details "Continue".

### 8.1 Register visit (`Treatment/Steps/VisitFormStepView`, `VisitFormNotices`, `VisitRepeatCard`, `VisitPhotosSection`, `VisitSignHereCard`, `VisitFieldsLine`, `VisitBottomBar`)
**Shows:** `ClientBarHeader` in the bar (face, name, allergy) with Close; first, when the service decides the fields and
none is chosen, `VisitServiceChoice` (pick or "Skip"); then the notices (`VisitFormNotices`: allergy, the client's own
reaction, an unsaved draft), "Repeat last visit" card, the photos (Before / After / take, `VisitPhotosSection`), the
before-visit care card (7.3), the "Still to fill in" line (level 1), **the line of fields** (`VisitFieldsLine`: service,
plan session, her fields by the service, notes, result, "Come back in…", "New field", "More fields"); each field opens
in place (or a sheet: service, plan, the writing page); the bottom dock "Save visit" (or Done when locked; "Finish" vs
"Save" by state) with the failed-autosave line above it; a "Draft saved at 11:04" pill under the bar.
**States:** L ✓ (`TreatmentFlowStateView`) · Er ✓ (Try again / Close) · draft ✓ (autosave, failed autosave line with Try
again, board 19) · locked ✓ (after 24 h: read-only, "Add correction") · missing required ✓ · first time ✓ · empty
nothing-to-save ✓ (red line) · Pro — · LT ✓ · AX ✓ (`TreatmentFlowAuditUITests`, `LargerTextUITests`) · RTL ? · LD ✓.
**Canvas:** `formularios-r2` q1 (Registrar), q4 (other situations), `registrar-compacto`: **matches** (from code).
**Newest proposal MR-O9** (pending): a quiet "Ajustar esta ficha" link at the end of the line, and a long press on a
field offers "Ajustar Reação". **Not built.** The field editor (`VisitFieldEditor`) already edits her own fields from the
line, so a door exists, but it is hidden (long press) and only for her own fields.
**Language:** the main button is in a dock at the bottom while every other editor of the area moves to the corner word
(R2): Register visit is the exception the More canvas allows? Unsure: MR-R2 speaks of settings and item editors; the
visit is a task with a result, like New client. Flag for the owner (keep the dock here: it is the one big action).

### 8.2 Option list of a field (in place; `Shared/Options/OptionCheckList`, `OptionCheckRow`)
A checked list, "New option" last. Matches q2 ("approved list") and R7.

### 8.3 New option (sheet; `Shared/Options/OptionAddSheet`, `TreatmentFlowViewModel+Options`)
A field, "Keep for next time" **on by default**, "Add" as `sheetPrimaryAction` at the bottom; a kept word shows the
toast "Saved for next time". **Differs:** MR-C16 (pending) says a new word is used this time only and the line offers a
one-time "Salvar nas sugestões", never saving by itself; R2/R5 (corner word). Shared with Client knowledge (3.2) and the
field fill sheet (3.3): one change covers three places.

### 8.4 Service, plan and writing sheets (`VisitFormSheetContent`, `VisitServiceSheet`, `VisitPlanSheet`, `VisitWritingPage`)
Service: her services as a checked list, ✓ in the toolbar to close. Plan: the client's plans + "New plan" (close
control unsure). Writing page: a big text field for notes / result, ✓ to close, allergy line on top. All plain over the mist screen. **Differs:** ✓ (R2) and
plain backgrounds under a mist screen (R1).

### 8.5 Field editor from the visit (`VisitFieldEditor` → `FieldEditorSheet`)
Her own fields only; "edit for everyone" is clear in the sheet. This is where MR-O9's "Ajustar esta ficha" would land.

### 8.6 New field from the visit (`NewRecordFieldSheet`)
Same sheet as About's (3.6), place "In the visit". One component: good.

### 8.7 Camera (`Treatment/Steps/Camera/`) and photo kind
Pointer to `camera-2026-12` (stays). The kind (Before / After / Other) is set by a menu on the tile and saves at once.

### 8.8 Client mode from the visit (Sign here)
→ section 11. Opens over the cover as its own full-screen cover.

### 8.9 Close with changes (`TreatmentFlowHost` dialog)
"Keep the draft / Discard / Continue". A confirmation dialog anchored to Close (native). Matches q4.

### 8.10 Choose the client (`ClientPickerSheet`, 1.7) and the booking link question
From Home: pick, then the form. A draft with a booking of the same day asks to link it (native confirmation on the
menu). Matches.

---

## 9. The visit: after (Saved, visit details, reactions)

### 9.1 Saved step (`Treatment/Steps/Saved/SavedStepView`, `SavedStepsLine`, `SavedBookingCard`, `RememberAlwaysCard`)
**Shows:** what was saved (service, fields, photos count) with "Open" (visit details inside the flow), "Mark the booking
done" card when there is one, then **one line of next steps** (`SavedNextSteps`: Book the return (always first), Send
aftercare (with a booking), Follow-up photos (a form asks photos, F14, D248), Log a reaction + Remind me tomorrow (when a
reaction was noted), Create post (a pair, last)); the first not done is the one in orange; "Always remember" card
(something said in this visit to keep in About); Done.
**States:** saved ✓ · locked ✓ · Pro — · AX ✓ · LD ✓ · RTL ?. Mist. **Canvas:** q5 and **F14** (after the visit:
aftercare + follow-up photos): **matches** (from code).

### 9.2 Always remember (sheet; `Shared/RememberAlways/`, `RememberWriteSheet`)
From the Saved step and visit details ⋯: picks what to keep from this visit for About; each tick saves at once; "Write
it" opens a sheet with a corner Save. Plain. **Duplicate:** the third "remember" flow (9.2, 6.4 from an answer, 3.x
About's own editors), each with its own shape.

### 9.3 Visit details (push or nested; `Records/Visit/VisitDetailView`, `VisitDetailContentView`, `VisitPhotosCard`, `VisitLinksCard`, `VisitChangeHistoryCard`, `VisitDetailMenu`)
**Shows:** the mist, day + service + "Draft"/"Locked" state, round actions (Compare, Post, Care (send aftercare),
Return (book)), the answers of the fields on a line with "Correct" when locked, Photos with **"+ Adicionar" in the
header (opens the whole Register visit)**, "After the visit" (reactions + "+ Log a reaction" as an `AddRowLabel` row),
"Documents" of the visit (rows **do not open**: plain `ListRowContent`, no button), "Change history", a dock "Continue
record" for a draft. ⋯ menu: Always remember, Log a reaction, Add correction (locked), Set the day, Link to a booking
(confirmation anchored on the menu).
**States:** L ✓ · Er ✓ · missing ✓ · draft ✓ · locked ✓ · AX ✓ (`VisitShotsUITests`, `SheetSurfaceAuditUITests+Visits`) ·
RTL ? · LD ✓. **Canvas:** `formularios-r2` q5b: **matches** in structure. **Differs:** a document row that opens nothing
(dead end; the same row opens the signed copy in Documents); Add photo opens the whole form (5.5); "Log a reaction" is a
third Add style.

### 9.4 Correction (sheet; `Records/History/RecordCorrectionSheet`)
What to correct and why, kept beside the original (never overwrites). `SheetPrimaryBar` at the bottom. Plain.
**Differs:** R2. Lives in the DEBUG-only 4.7 folder: move it when 4.3 leaves.

### 9.5 Visit day / Reuse (sheets; `VisitDaySheet`, `ReuseVisitSheet`)
Day: a date picker for a visit with no day. Reuse: copy fields from a past visit. Both `FloatingDock` at the bottom,
plain. **Differs:** R2.

### 9.6 Log a reaction (sheet; `Records/Incident/`)
What happened, severity and area as checked lists (`OptionCheckList`), when, which visit, notes, photos; "Save to record" in
a `FloatingDock`; mist. From the ⋯ menu, visit details, Saved step, a check-in in Alerts (prefilled). **Canvas:** ficha
Histórico (the reaction line) and **MR-C8** (pending: "Reação" in What to record merges her saved reactions). **Differs:**
bottom Save (R2).

### 9.7 Reaction detail (sheet; `Records/Incident/IncidentDetail`)
Read, edit within 24 h (✓ in the toolbar), then corrections only. Mist. **Differs:** ✓ (R2) where 9.6 has a dock: the
same thing saved two ways.

### 9.8 Drafts (Home and Alerts "Records to finish", `RecordPendingSection`; History's Draft chip)
A draft opens Register visit straight (from Alerts) but the visit details first (from History): two paths to the same
draft. **Rule:** a draft always opens where it can be finished (the form).

### 9.9 Follow-up photos and aftercare sends
Through the send sheet (6.5) with the visit preselected; the To send queue in Alerts for the later ones (D176, D248).
Matches F14, F15a/b.

---

## 10. The client's side: link pages (web)

All in `web/src/routes/`, one design system (`web/src/ui/`), the 14 localizations, RTL for ar. Whole-page states
(`form/LinkStates.tsx`, `LinkEnded.tsx`, `OfflineLine.tsx`): loading, link ended / turned off / already answered,
offline line, page not online. Verdicts from code, no capture.

| # | Page | Files | Reached from | Canvas board | Verdict |
|---|---|---|---|---|---|
| 10.1 | Booking › "Before your first visit" (Bk-7) | `booking/FirstVisitStep.tsx` | a first booking, after You | W10a/W10c (the booking no longer asks a signature); MR-C3 ("the page asks one observation") | matches: **one optional note** with the "no health details here" warning, Confirm / Skip |
| 10.2 | Booking confirmed + health form card (Bk-8) | `booking/ConfirmedStep.tsx`, `PhotoOffer.tsx` | after booking, when `intakeAvailable && intakeRequired` | W10c; `foto-cliente` (photo offer, D177) | matches |
| 10.3 | Health form (Cl-4) | `form/IntakePage.tsx`, `QuestionCard.tsx`, `SignatureStep.tsx` | the link (WhatsApp, e-mail) | W1, W2a/b, W6a/b, W1c (ar) | matches; **W9 (answers of before already filled in for who returns) not built** (DESIGN.md P9) |
| 10.4 | Her own form (Cl-10) | `form/FormLinkPage.tsx`, `CustomFormPage.tsx`, `CustomAnswer.tsx`, `requests/PhotoStep.tsx`, `FileStep.tsx`, `UploadList.tsx`, `AuthorizationBox.tsx`, `VisitLine.tsx` | the link | W1, W2a/b, W3a/b (photos), W4 (files), W5 (signature), W6a/b | matches |
| 10.5 | Consent (Cl-11) | `form/consent/ConsentLinkPage.tsx`, `ConsentPage.tsx`, `ConsentDocumentPages.tsx`, `SignatureScreen.tsx`, `SelfieCamera.tsx`, `CameraHelp.tsx`, `PhoneHandoff.tsx`, `ConsentCopy.tsx` | the link | W7, W7-assinar (+ retrato), W7-selfie, W7-feito, W7d, W7e-1..4 (camera denied), W7f, W7g (client's copy) | matches |
| 10.6 | Sent, and the link's end states | `form/BackToChat.tsx`, `LinkEnded.tsx`, `LinkStates.tsx`, `OfflineLine.tsx` | after sending; reopening | W6b, W8a (expired), W8b (already answered), W8c (cancelled), W8d (offline draft kept) | matches |
| 10.7 | Check-in after a visit | `checkin/CheckInPage.tsx` | the aftercare / follow-up message | `clientes-2026-11` era | not in the new canvases; lands in Alerts "From your clients" |
| 10.8 | My data (copy, delete request) | `data/MyDataPage.tsx` | the link in the footer of any page | — | not redrawn; lands in Alerts (data request) → Edit client's Export / Delete data |
| 10.9 | Portal / Rebook | `portal/PortalPage.tsx`, `RebookPage.tsx` | hidden (D62-5) | — | **Sai / stays hidden**: out of this canvas |

Findings: the health form (10.3) and her forms (10.4) are two page families for one act ("answer what she asked"); F16
already merges their review in the app, the web keeps two (fine for the client, who sees one at a time). The image-use
tick of 10.5 is the source of 5.1's quiet line.

---

## 11. The client's side: client mode

Full-screen cover on her iPhone, handed to the client (`ClientMode/`, 34 files, D240-D243). Opened from Documents › Add
(Fill in a form / Sign a consent → `ClientModeChooserSheet`), the before-visit card (Sign here), Register visit (Sign
here), More › Forms › Fill in here (`ClientModeWhoSheet`).

| # | Screen | Files | Canvas | Verdict |
|---|---|---|---|---|
| 11.1 | Header "For Ana · Give back at the end" | `Components/ClientModeHeader` | F9b | matches |
| 11.2 | Questions | `ClientModeQuestionView`, `ClientModeContentView` | F9b | matches |
| 11.3 | Consent pages (separate boxes: procedure, image use) | `Consent/ClientModeConsentView`, `ClientModeConsentPage` | F9e | matches |
| 11.4 | Signature (landscape pad) | `Signature/ClientModeSignatureView`, `SignaturePad`, `Requests/ClientModeSignatureStepView` | F9e-assinar | matches |
| 11.5 | Selfie | `ClientModeSelfieView`, `ClientModeCameraModifier` | F9e-selfie | matches |
| 11.6 | Photo / file requests | `Requests/ClientModePhotoRequestView`, `ClientModeFileRequestView` | F9c, F9d | matches |
| 11.7 | Done ("Give the iPhone back") | `ClientModeDoneView` | F9f | matches |
| 11.8 | Locked after 2 minutes still | `ClientModeLockedView` | F9h | matches |
| 11.9 | Chooser / Who is it for | `Entry/ClientModeChooserSheet`, `ClientModeWhoSheet` | F7 ("opens straight") | one sheet in between; plain |

States: problems (`Support/ClientModeProblem`: nothing to fill, missing consent, failed filing) ✓; Pro ✓ (D242); AX ✓
(`ClientModeUITests`); RTL ? (the client may read ar: worth one board); LD ✓ (its own forms wash). The footer is a
`FloatingDock` (Next / Sign / Send): right here (a task handed to a stranger needs the big button).

---

## 12. Where the record setup shows up

The setup itself lives in More › What to record (`Screens/RecordTemplate/`) and is drawn in `mais-2026-12` section C
(MR-C1h to MR-C16, items 19-26 **pending**). This canvas only shows **where it touches the client and the visit**:

- **About** (3.1): MR-O10's "Importante saber" + "O que lembrar" + the quiet "Ajustar esta ficha" link. Not built.
- **Register visit** (8.1): MR-O9's "Ajustar esta ficha" at the end of the line, "Ajustar Reação" on a long press. Not
  built; today only `VisitFieldEditor` (own fields, hidden).
- **A new word in a visit** (8.3): MR-C16's one-time "Salvar nas sugestões" replaces "Keep for next time" (on by
  default today). Not built.
- **Allergies and the other four lists** (3.2): MR-C3/C5 make them rows of "Sobre a cliente" with their words as
  suggestions; the client's own list keeps the checked shape. Not built.
- **Reactions** (9.6): MR-C8 merges her saved reactions into "Reação". Not built.
- **Intake items** (`Models/Business/IntakeItem`, `IntakeSetting`, `RecordTemplate.intake`, the "onb.record.intake"
  section of What to record): switches "Health history / Consent form / Patch test log" described as "what a new client
  is asked before her first visit". **Nothing reads them on the client's side**: the booking page asks one note (10.1),
  the health form card follows `intakeAvailable` (whether a health form is published), the consent follows the
  service's suggested consent. A dead setting: **Sai** (flag for the More canvas, R11 "one setting, one home").
- **Review period** (`reviewEveryMonths`, default 6): one setting, shown in Documents (due line and review line) and
  Before you start (7.1). Its home is the health form's settings (More › Forms).

---

## 13. Inconsistencies between screens

Each with the one rule that ends it. The rules follow R1-R11 of the More canvas so the app has one grammar; words are
drafts for the copywriter.

| # | Inconsistency | Where | One rule |
|---|---|---|---|
| I1 | **Save has four shapes**: toolbar ✓ (Edit client, Client knowledge, Reaction detail, Visit service and writing sheets, Field answers), corner word (field fill, note, Remember write, field editor, own question), bottom `FloatingDock` (New client, signed paper, file, patch test, Log a reaction, visit day, reuse, Remember from an answer, session plan, answer note), bottom `sheetPrimaryAction` / `SheetPrimaryBar` (new option, correction) | 1.2, 1.3, 3.2-3.7, 6.3-6.10, 8.3-8.4, 9.4-9.7 | R2/R3: every editor and sheet saves with the word "Salvar" in the corner, dimmed until something changed; closing with changes asks. Only a task with one result keeps the big bottom button (Register visit, New client's "Salvar e agendar", client mode, Send). |
| I2 | **Failures as system alerts** | New client, Edit, Merge, Delete data, Client knowledge, answer review, appointment, Call | R8: field errors under the field; a failed save is one level-3 notice inside the screen with "Tentar de novo". "Can't call from this iPhone" is a level-2 line. |
| I3 | **Three error looks for "could not load"**: brand `EmptyState`, inline `ErrorNotice` (health answer), system alert | 2.1, 6.2, 3.2 | A whole screen that failed is the brand EmptyState + Try again; a part that failed is a level-3 notice in its place. |
| I4 | **Add has five shapes**: header "+ Adicionar" (About), `AddLinkButton` row (Documents), EmptyState secondary, `AddRowLabel` "+ Log a reaction", "+ Adicionar" in the visit's Photos header, the picker's `+` | 3.1, 6.1, 9.3, 1.7 | R5: one "Adicionar" word in the corner of the section (or the bar); a native menu when several things can be added; the empty state repeats it once. |
| I5 | **About is edited three ways** (pushed page with ✓ for the four lists, sheet with a word for a field, sheet with dated lines for the note) and the push hides the tab bar | 3.1-3.4 | One row, one sheet: every row of About opens its own sheet with "Salvar" in the corner (the lists too); nothing in About pushes. |
| I6 | **Mist vs plain** in the same area: About editors, Export, Organize, Compare, Remember, signed copy, the visit's small sheets, Add sheet, session plan are plain | section header "Two families" | R1: everything opened from a client's record or visit sits on her mist; plain stays only for screens about no client (lists, pickers, More). |
| I7 | **Loading**: skeletons everywhere, a bare spinner in Client knowledge, unclear in Documents | 3.2, 6.1 | Loading is a skeleton of the real shape (A29a), never a spinner. |
| I8 | **Options as capsules**: file kind, patch test product and place | 6.9, 6.10 | R7 / D163: options are a list with a check (or a native menu for a short fixed set), never capsules. |
| I9 | **The health form in three shapes**: a dot line (appointment ready line), a button ("Send health form" in the summary), a card row (Register visit's care card), plus the Documents due line and review line | 6.1, 7.1, 7.3, 8.1 | One "Formulário de saúde" row with its state (em dia / vence em… / esperando / respondido) and one button, the same in Before you start, Register visit and Documents (F13). |
| I10 | **Two answer pages**: the health form's (no compare, no allergies on top, no "keep in the record") and her forms' review | 6.2, 6.3 | One answer page (F16) for every answer from a client: allergies on top, what changed, the answers, her part. |
| I11 | **Three "remember" flows**: About's own editors, "Always remember" from a visit (ticks save at once), "Always remember" from an answer (bottom button) | 3.x, 9.2, 6.4 | One "Guardar na ficha" sheet: which item, what it will say (before → after), "Salvar" in the corner; the same from a visit and from an answer. |
| I12 | **Two senders for one link**: the A30 card sends the health form through the Message sheet; Documents, ⋯ and the appointment use the send sheet | 2.3, 6.5, 7.4 | Every form or consent goes out through the one send sheet (her chat opens, D220); the Message sheet is for words only. |
| I13 | **Export: three doors, two names** ("Export record", "Export data") | 2.2, 6.1, 1.3 | One name; its home is Documents; the ⋯ menu keeps a shortcut; Edit keeps only the data request answer (Delete data) and links to Export. |
| I14 | **One thing, several words**: "New appointment" vs "Book"; "Bom lembrar" / "Important to know" / "Importante saber" / "O que lembrar"; "Dados" vs "Contato e dados"; "Due to return" vs "Not back in 2+ months" | 1.1, 2.2, 3.1, 1.2 | One word per thing, decided by the copywriter, the same in menus, round actions, filters and headers. |
| I15 | **Rows that open nothing**: cancelled / no-show lines, the visit's document rows, About's phone and e-mail | 4.1, 9.3, 3.1 | Every row that shows a thing opens it (the appointment, the signed copy, call / message / copy). |
| I16 | **Documents in three groups** (Waiting, To see, Kept) vs A23a's two | 6.1 | A23a: "Esperando o cliente" (with Lembrar) and "Guardados"; new arrivals are marked in place and listed in Alerts (F12). |
| I17 | **✓ used as "close"** on screens that save on each change (Organize, service sheet, writing page) | 4.2, 8.4 | R4: a screen that saves on change closes with the system close; ✓ / "Salvar" only where something waits to be saved. |
| I18 | **A new word is saved by default** ("Keep for next time" on) | 8.3, 3.2, 3.3 | MR-C16: used this time only; one "Salvar nas sugestões" offer, never saved by itself (pending owner). |
| I19 | **A draft opens two places** (Alerts → the form; History → visit details → Continue) | 9.8 | A draft opens where it is finished: the form. |
| I20 | **Up to four lines under the cover** (allergy, "Para ver", A30 card, photo offer) | 2.1 | At most two notices (D125 levels, one at a time): allergy first; the rest wait their turn. |
| I21 | **Add a photo to a saved visit opens the whole form** | 5.5, 9.3 | The camera opens on that visit and comes back to it. |
| I22 | **Same before-visit summary twice** (`AboutClientSheet` read-only copy of About) | 7.2 | "See all" opens the record's About (one place). |

---

## 14. Built vs approved canvas: the gaps

From code at `b2843efa7` (+ docs at `3f4140126`), no capture. "Pending" = the More canvas items 19-26 waiting for the owner.

| Board | Canvas | Built | Gap |
|---|---|---|---|
| A23a Ficha › Documentos | formularios-fluxos | three groups | two parts; "Lembrar" on a waiting row; only Expired has a chip with Reenviar |
| F7 Documentos › Adicionar | formularios-fluxos | sheet of rows, no AI door | "Do seu papel" (Apple Intelligence, F1-ia) on top; native menu (R5) |
| F16 Revisar as respostas | formularios-fluxos | her forms only | the health form's page lacks allergies on top, "Mudou desde a última vez", her part |
| F13 Antes de começar | formularios-fluxos | three stacked blocks on the appointment | one card |
| W9 Formulário de saúde pelo link | formularios-fluxos | not built | answers of before filled in for who returns |
| A23f Teste de alergia | formularios-fluxos | result saved | "a reaction becomes the allergy notice on top of the record": unsure, not found by name |
| MR-O9 Registrar › "Ajustar esta ficha" | mais (pending) | none | link at the end of the line; long press "Ajustar Reação" |
| MR-O10 Sobre › Importante saber / O que lembrar | mais (pending) | "Bom lembrar" | two groups + "Ajustar esta ficha" |
| MR-C16 a new word in the visit | mais (pending) | "Keep for next time" on by default | "Salvar nas sugestões" once |
| MR-C3/C5 lists as rows of "Sobre a cliente" | mais (pending) | four lists in Client knowledge | rows with suggestions; Alergias locked |
| MR-C8 Reação | mais (pending) | saved reactions separate | merged |
| q6 "Concluir revisão" | formularios-r2 | opening reviews it (D231) | the canvas is older: the code is right |
| ficha Documentos (export card, review line) | ficha-2026-12 | built | not in the newer A23a: owner question (keep as footer?) |

Everything else in sections 1-11 matches its board as far as the code shows (ficha Capa, Histórico, Fotos, Sobre;
r2 q1-q5b, q8, q9; registrar-compacto; saude-resposta; documentos-adicionar; foto-cliente; F8a, F9b-F9h, F12, F14, F15,
F17, A22, A23c-e, A30, W1-W8).

---

## 15. Duplicate doors and screens that could merge

| What | Doors / copies | Proposal | Status |
|---|---|---|---|
| Send a form | A30 card (Message sheet), ⋯ Send form, Documents › Add, appointment, To send | one send sheet | Junta |
| Export | ⋯, Documents card, Edit "Export data" | home in Documents, ⋯ shortcut | Junta |
| Answer pages | health answer (6.2), her answer review (6.3) | one F16 page | Junta |
| Remember | 9.2, 6.4, About editors | one "Guardar na ficha" sheet | Junta |
| About copy | `AboutClientSheet` (7.2) | open About | Sai |
| Before-visit blocks | summary + ready line + care card | one F13 card | Junta |
| The four lists | Client knowledge push | one sheet per row | Muda |
| Record history 4.7 | DEBUG route only | delete (keep the correction sheet) | Sai |
| Intake items | What to record switches nothing reads | delete | Sai |
| Message / Call | round actions and ⋯ | keep both (D175) | Igual |
| The record from two stacks | `ClientsRoute` and `ClientRecordScreen` | one destination builder (code only) | Igual (UI) |

---

## 16. Impact map

Change the shared piece once and every screen in its row follows (memory rule "change covers whole app").

| Shared piece | Used by | Changes with |
|---|---|---|
| `SheetConfirmButton` / `ToolbarConfirmButton` / `FloatingDock` / `SheetPrimaryBar` | every editor of sections 1-9 | I1 (R2): about 25 screens |
| `.alert` for failures | 8 screens | I2: a level-3 notice host (`ToastService` / inline notice) |
| `OptionAddSheet`, `OptionCheckList` | Register visit, Client knowledge, field fill, reaction, More › What to record | I18 (MR-C16), I5 |
| `AddChoicesSheet`, `AddLinkButton`, `SectionHeader` `.add` trailing, `AddRowLabel` | Documents, About, visit details, More | I4 (R5): one corner word + native menu |
| `MistBackdrop` / `onClientMist` | record, visit, sheets | I6 (R1): about 15 sheets join |
| `BeforeVisitCareCard`, `BeforeVisitCard`, `AppointmentReadyLine`, `PreVisitLines`, `HealthReviewLine` | appointment, Register visit, Documents | I9 (F13) |
| `ClientAnswerHeader`, `FormReviewHeader`, `HealthAnswersLine` | 6.2, 6.3 | I10 (F16) |
| `FormSendSheet`, `HealthFormNextStepCard`, `ClientMessageRequest.healthForm` | record, appointment, Alerts, To send | I12 |
| `RecordTimelineRow` / `TimelineBookingRow` | History, Alerts | I15 |
| `EmptyState` (brand art) and skeletons | every list | I3, I7 |
| `.belloChip` capsules | file sheet, patch test (and outside: services, booking) | I8 |
| `FieldEditorSheet`, `NewRecordFieldSheet`, `VisitFieldEditor` | About, Register visit, More › What to record | MR-C4, MR-O9 |
| `RememberAlways`, `FormRememberSheet` | Saved step, visit details, answer review | I11 |
| Strings (`clientRecord.*`, `clientForm.*`, `visitDetail.*`) | 14 localizations | I14: copywriter + translator pass |
| Tests | `ClientRecordUITests`, `ClientAboutUITests`, `DocumentsAddUITests`, `DocumentsKeptFilterUITests`, `HealthAnswerUITests`, `FormAnswerReviewUITests`, `TreatmentFlowUITests` (+CareMoments, SignHere), `BeforeVisitUITests`, `VisitRememberUITests`, `SheetSurfaceAuditUITests` (+Visits, Nested), `PrototypeShotsUITests` (+About, Record, Visit, VisitBoards, FormAnswers), `RecordAuditUITests`, `TreatmentFlowAuditUITests` | identifiers like `clientKnowledge.doneButton`, `newClient.saveButton`, `visitDetail.addPhoto`, `clientRecord.documents.add` move with I1/I4/I5 |
| Web | `web/src/routes/form/IntakePage.tsx` (W9) | only if W9 is taken now |
| Docs | `DESIGN.md` (Client record, Visit, Documents, Care moments), `docs/flows/clients.md`, `daily-work.md`, `design-language.md` | every change above |

---

## 17. Proposed canvas outline

Organized by the app's own navigation: one section per place she opens. Each section: its path in the app, a status
(**Igual** / **Muda · N** / **Junta com X** / **Novo** / **Sai**), at most three bullets of what changes, and its boards.
**The proposal is drawn by default; "hoje" (today, from captures) sits as a thumbnail beside each board, or behind one
"Ver como é hoje" toggle at the top of the page.** Approved boards appear as pointers (link + caption), not redrawn.
Board ids: `CV-<section><n>`.

**A. Ficha › topo** · Clientes › (cliente) · **Muda · 3**
- At most two lines under the cover: allergy first; A30 and the photo offer wait their turn (I20).
- One verb for booking in the round actions and the ⋯ menu (I14); Export leaves the menu's middle for a shortcut (I13).
- Round actions, cover and bar as approved (ficha Capa, ficha-abas): pointer.
- Boards: CV-A1 topo with notices, CV-A2 ⋯ menu open, CV-A3 first time with the health-form card.

**B. Ficha › Sobre** · Clientes › (cliente) › Sobre · **Muda · 3**
- MR-O10: "Importante saber" + "O que lembrar" + the quiet "Ajustar esta ficha" link (pointer to the More boards).
- Every row opens its own sheet with "Salvar" in the corner; the four lists leave the pushed page (I5); contact rows call, message, copy (I15).
- "Adicionar" in the corner as a native menu of what is still empty + "Novo campo" (I4).
- Boards: CV-B1 Sobre, CV-B2 Alergias sheet, CV-B3 Adicionar menu, CV-B4 save failed in the sheet (level 3), CV-B5 AX.

**C. Ficha › Histórico** · Clientes › (cliente) › Histórico · **Muda · 2**
- A cancelled or no-show line opens the appointment (rebook, message) (I15).
- A draft opens the form (I19). Organize photos: Igual (pointer). Record history 4.7: **Sai**.
- Boards: CV-C1 Histórico, CV-C2 a cancelled line opened.

**D. Ficha › Fotos** · Clientes › (cliente) › Fotos · **Muda · 2**
- Image use in one place: what the client agreed shows on the tab and in the viewer's "who can see it".
- "Adicionar" on a saved visit opens the camera on that visit (I21). Camera, compare, post: **Igual** (camera-2026-12).
- Boards: CV-D1 Fotos with image use, CV-D2 adding a photo to a saved visit.

**E. Ficha › Documentos** · Clientes › (cliente) › Documentos · **Muda · 3**
- Two parts as A23a: "Esperando o cliente" with "Lembrar" on the row; "Guardados" with the filter; new arrivals marked in place (I16).
- "Adicionar" in the corner as F7's native menu, "Do seu papel" (Apple Intelligence) on top (I4).
- The sheets (signed paper, file, patch test): "Salvar" in the corner, kinds and products as a checked list (I1, I8). Export card and review line: owner question.
- Boards: CV-E1 Documentos, CV-E2 Adicionar menu open, CV-E3 empty, CV-E4 loading and could-not-open (pointer A29a/c), CV-E5 file sheet, CV-E6 patch test sheet.

**F. A resposta do cliente** · Documentos or Alertas › (resposta) · **Junta com a revisão (F16)**
- One page for the health form and her forms: allergies on top, "Mudou desde a última vez", the answers, her part (I10).
- "Guardar na ficha" from an answer is the one remember sheet (I11); a failed save is a level-3 notice (I2).
- Boards: CV-F1 health form answer as F16, CV-F2 her form's answer (pointer q6 + changes), CV-F3 "Guardar na ficha".

**G. A visita › antes** · Agenda › (agendamento) · **Junta com F13**
- One "Antes de começar" card: what to remember, the health form row, the suggested consent, the patch test (I9).
- The health form in one shape (row + state + one button) here, in Register visit and Documents (I9).
- "Ver tudo" opens the record's About; `AboutClientSheet` **Sai** (I22).
- Boards: CV-G1 first visit, CV-G2 returning, health form due, CV-G3 all done.

**H. A visita › durante** · Agenda › (agendamento) › Registrar atendimento · **Muda · 3**
- "Ajustar esta ficha" at the end of the line (MR-O9 pointer).
- A new word: used this time, one "Salvar nas sugestões" (MR-C16 pointer) (I18).
- The small sheets (service, plan, writing) on her mist, closed the same way (I6, I17). Register (q1, q4, registrar-compacto), camera: pointers.
- Boards: CV-H1 Registrar with the link, CV-H2 new word offer, CV-H3 service sheet.

**I. A visita › depois** · Registrar › Salvo, and Histórico › (atendimento) · **Muda · 3**
- One "Guardar na ficha" sheet from the visit (I11).
- Visit details: document rows open, "Adicionar" in the corner (I4, I15).
- Log a reaction, its detail, correction, day, reuse: "Salvar" in the corner (I1). Saved step (q5, F14): pointer.
- Boards: CV-I1 visit details, CV-I2 log a reaction, CV-I3 reaction detail, CV-I4 correction.

**J. Lado do cliente › páginas do link** · (link no WhatsApp) · **Muda · 2** (the rest Igual)
- Pointers W1-W8, W10 (formularios-fluxos) and foto-cliente; W9 stays approved and unbuilt.
- Check-in and My data: drawn once in the link pages' style (not redrawn since clientes-2026-11).
- Boards: CV-J1 check-in, CV-J2 my data.

**K. Lado do cliente › modo cliente** · Documentos › Adicionar › Preencher aqui · **Igual**
- Pointers F9b-F9h.
- One board in Arabic (right to left), the client may read it.
- Boards: CV-K1 modo cliente in ar.

**L. Entradas: lista, Novo cliente, Editar** · Clientes, + · **Muda · 2**
- Edit: "Salvar" in the corner (I1); failures as level-3 notices, field errors under the field (I2).
- New client keeps its bottom "Salvar" / "Salvar e agendar" (a task with a result) and gains the same notices.
- Boards: CV-L1 Novo cliente with a field error, CV-L2 Editar, CV-L3 save failed.

**M. Ajustes da ficha** · Mais › O que anotar · **Igual (ponteiro → mais-2026-12 item 19: MR-C*, MR-O9, MR-O10)**
- Not redrawn here; items 19-26 wait for the owner.
- Intake items ("what a new client is asked") **Sai**: nothing reads them.

**States for the whole area (once each):** CV-X1 the record in light, CV-X2 the record at the largest text, CV-X3 the
record in Arabic.

**Size:** 3 + 5 + 2 + 2 + 6 + 3 + 3 + 3 + 4 + 2 + 1 + 3 + 3 = **40 new boards**, plus about 30 pointers to approved
boards and one "hoje" thumbnail per new board.

---

## 18. Dead code and stale docs found on the way

- `Screens/Shared/Client/BeforeVisit/AboutClientHeader.swift`: no callers.
- `Screens/Records/History/` (4.7: `RecordHistoryView`, `RecordHistoryCard`, `RecordPhotosSection`, `PhotoDetailSheet`):
  reached only from `HealthDebugRoute` (DEBUG); `RecordRoute.history` has no door. `RecordCorrectionSheet` is used by
  visit details: move it to `Records/Visit/` before deleting the rest.
- `IntakeItem`, `IntakeSetting`, `RecordTemplate.intake`, the "onb.record.intake" section of What to record and its
  `RecordTemplateEditor.settingIntake`: written by onboarding and More, read by nothing on the client's side.
- `formularios-r2` q6 still draws "Concluir revisão" (replaced by D231: opening reviews it).
- `docs/flows/clients.md` still lists "Add photo opens the whole form" and the cancelled line as open items: still
  true; keep until fixed.
