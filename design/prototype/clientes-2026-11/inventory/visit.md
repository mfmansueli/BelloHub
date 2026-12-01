### Visit details (Atendimento)
**Entry points:** a visit card in the client profile's History or Photos section (`onOpenVisit`, which pushes `RecordRoute.visit`); Appointment, the "Open record" action and the previous-visit card; "Before you start", the last-visit card; the treatment flow's `.record` step (`TreatmentFlowHost`).
**Files:** `BelloHub/Screens/Records/Visit/VisitDetailView.swift`, `VisitDetailContentView.swift`, `VisitDetailViewModel*.swift`, `BelloHub/Shared/Treatment/RecordRoute.swift`
- Nav title "Visit" (Atendimento), with the client's name as subtitle. Inline title.
- **States:**
  - Loading: 3 skeletons, `visitDetail.loading`, spoken as "Loading the visit".
  - Missing: "This visit is gone" (Este atendimento não existe mais), `visitDetail.missing`.
  - Load error: "Couldn't open this visit" plus the message, with "Try again" `visitDetail.retryButton`. Container `visitDetail.error`.
  - Loaded: `visitDetail.overview`. Pull-to-refresh is on.
  - It reloads live whenever the vault changes.
- Action error notice: shows "We could not save this change. Try again." with "Dismiss" (Dispensar). No id.
- Draft notice (draft only): an info notice "This record is a draft" (Este registro é um rascunho) and "Saved. Finalize it when you're done; the 24-hour lock starts then." Button "Continue record" (Continuar registro) `visitDetail.continueButton` opens the treatment flow.
- Toasts:
  - "Visit day changed" (Dia do atendimento alterado)
  - "Linked to the appointment" (Vinculado ao agendamento)
  - "Correction added" (Correção adicionada)
  - "Couldn't add the correction"
  - "Couldn't change the day"

### Visit details: header card
**File:** `BelloHub/Screens/Records/Visit/VisitDetailHeader.swift`
- Day line `visitDetail.day`, e.g. "Tuesday, September 29" (the year is added if it isn't this year). An old record with no visit day shows when it was written.
- State chip `visitDetail.state`:
  - Draft: "Draft" (Rascunho)
  - Open: "Finalized" (Finalizado)
  - Locked: "Locked" (Bloqueado)
- Service name, as a header.
- Status line:
  - Draft: "Draft · saved as you go, not finalized yet"
  - Open: "Finalized · editable for %@" (Finalizado · editável por %@), in amber
  - Locked: "Finalized and locked · changes are logged corrections"
- Link button "Set visit day" (Definir dia do atendimento) `visitDetail.setDayInline`. Shows only when the record has no real visit day. Opens the Visit day sheet.

### Visit details: plan row
**File:** `BelloHub/Screens/Records/Visit/VisitPlanRow.swift`, `VisitDetailViewModel+Plan.swift`
- Shows only when the record or its appointment has a session plan and that plan can be read.
- Row `visitDetail.plan` reads "%1$@ · session %2$lld of %3$lld" (sessão … de …), or "Part of %@" (Parte de %@) when there's no session number.
- Pushes `SessionPlanView`.

### Visit details: photos card ("Photos of this visit" / Fotos deste atendimento)
**File:** `BelloHub/Screens/Records/Visit/VisitPhotosCard.swift`
- Container `visitDetail.photosCard`.
- Empty: "No photos for this visit." (Nenhuma foto neste atendimento.)
- Grid tiles `visitDetail.photo.<uuid>`:
  - Each tile shows a thumbnail, the kind (Before/After/Progress, i.e. Antes/Depois/Evolução) and the visibility (Only me / Shared with the client / Portfolio, i.e. Só eu / Compartilhada com o cliente / Portfólio).
  - Hint "Opens the photo."
  - Tap opens the Photo viewer (full-screen).
- "Add photo" (Adicionar foto) `visitDetail.addPhoto` opens the treatment flow for this record. This is the same request in every state.
- "Compare before and after" (Comparar antes e depois) `visitDetail.comparePhotos`:
  - Shows only when the visit has both a before and an after photo.
  - Uses the latest of each.
  - Opens the Compare photos sheet.
- Footer with lock icon: "Private: shared only if you choose, with the client's consent."

### Visit details: fields card
**File:** `BelloHub/Screens/Records/Visit/VisitFieldsCard.swift`
- Container `visitDetail.fields`. Values have corrections applied. Empty fields are left out.
- Group "What was done" (O que foi feito):
  - Technique `visitDetail.field.technique`
  - Products `visitDetail.field.products`
  - Each template field `visitDetail.field.field.<key>`
  - Internal notes `visitDetail.field.notes`, private
- Group "Result and reaction" (Resultado e reação). It always shows:
  - Result chip `visitDetail.result`: Great / Good / As expected / Reaction / Not recorded (Ótimo/Bom/Como esperado/Reação/Não registrado). The chip uses the attention color when the result is Reaction.
  - Result details `visitDetail.field.resultDetail`
  - Reaction `visitDetail.field.reaction`
- Group "Aftercare and next steps" (Orientações e próximos passos):
  - Aftercare `…aftercare`
  - Next session `…nextSessionSuggestion`
  - Remember next time `…nextVisitReminder`, private
- Private rows have a lock icon (spoken "Only you see this" / Só você vê) and their text can't be selected. Other values are text-selectable.
- Empty: "Nothing written for this visit yet."

### Visit details: links card (Reactions and documents)
**File:** `BelloHub/Screens/Records/Visit/VisitLinksCard.swift`, `BelloHub/Screens/Records/Components/IncidentRow.swift`
- Container `visitDetail.links`.
- "Reactions" (Reações):
  - Empty: "No reaction logged for this visit."
  - Incident rows `recordHistory.incident.<uuid>` show date-time, a severity chip, symptoms, area · action, and a "To follow up" (Para acompanhar) chip.
  - Rows are buttons with hint "Opens this note and its follow-up." and open Reaction note.
- "Log a reaction" (Anotar uma reação) `visitDetail.reportIncident` opens the Log a reaction form, tied to this visit.
- "Documents of this visit" (Documentos deste atendimento):
  - Shows only when the visit has documents.
  - Rows `visitDetail.document.<uuid>` show a doc or paperclip icon, the label, the date, and a "Signed"/"Not signed" chip (Assinado/Não assinado).
  - Rows are not tappable.

### Visit details: actions and change history
**File:** `BelloHub/Screens/Records/Visit/VisitDetailContentView.swift`, `BelloHub/Screens/Records/Components/RecordTrailRow.swift`
- "Complete or correct" (Complementar ou corrigir) `visitDetail.completeButton`. Hidden on drafts.
  - Open record: opens the treatment flow.
  - Locked record: opens the Add correction sheet.
- "Use as base for a new visit" (Usar como base para novo atendimento) `visitDetail.reuseButton` opens the Use as base sheet.
- Locked only, a note: "Locked records are never overwritten: changes become corrections, with a reason."
- Collapsed disclosure "Change history" (Histórico de alterações) `visitDetail.history`. Trail rows `recordHistory.trail.<id>`:
  - "Created by %@" plus "Entered by hand." or "From a voice note.", "Products: …", "Result: …"
  - "Record finalized", with "The 24-hour lock started at this moment."
  - "Record locked", with "Locked automatically 24 hours after it was created."
  - "Correction by %@", with "%1$@: %2$@ became %3$@." / "%@ added: …" / "%@ was cleared." plus "Reason: …"

### Visit details: toolbar menu ("Actions" / Ações)
- Menu `visitDetail.menu` (ellipsis). Shows only when the record is loaded. Voice Control: "Actions" or "More".
- Items:
  - "Set visit day": opens the Visit day sheet. No id.
  - "Log a reaction": opens the incident form. No id.
  - "Link to an appointment" (Vincular a um agendamento) `visitDetail.menu.linkBooking`. Shows only when the record has no booking and a booking on the same day without a record exists.
  - "Add correction" (Adicionar correção). Shows only when locked. No id.

### Link to an appointment (confirmation dialog)
**Entry:** the menu item "Link to an appointment". The dialog is anchored on the menu button.
**File:** `VisitDetailContentView.swift`, `VisitDetailViewModel+BookingLink.swift`
- Title "Which appointment was this visit for?" (Este atendimento foi de qual agendamento?)
- One button per candidate: "15:00 · Service" `visitDetail.linkBooking.<uuid>`, plus the system cancel.
- Success: toast "Linked to the appointment", and the menu item disappears. Failure: the action error notice. This is allowed once even on a locked record.

### Visit day sheet (Dia do atendimento)
**Entry:** the header's "Set visit day" link, or the menu's "Set visit day".
**File:** `BelloHub/Screens/Records/Visit/VisitDaySheet.swift`, `VisitDetailViewModel+VisitDay.swift`
- Title "Visit day". Cancel `visitDay.cancel`.
- Intro:
  - Open or draft: "It can be earlier than the day you wrote the record."
  - Locked: "The record is locked, so this is saved as a correction." (O registro está bloqueado: isso é salvo como correção.)
- Graphical date and time picker "Day and time" (Dia e hora) `visitDay.picker`. It only allows dates up to now.
- Locked only: "Reason" (Motivo) field `visitDay.reason`, prompt "Why is this being corrected?"
- Problems `visitDay.problem` show after the first Save tap:
  - "That is already the visit day."
  - "A visit can't happen in the future."
  - "Write the reason. It is kept in the log."
- Bottom bar: "Save visit day" (Salvar dia do atendimento) `visitDay.save`, with a loading state. Swipe-dismiss is disabled while saving.
- Failure: toast "Couldn't change the day" inside the sheet, which stays open. Success: the sheet closes and a toast appears on the visit.

### Use as base sheet (Usar como base)
**Entry:** "Use as base for a new visit".
**File:** `BelloHub/Screens/Records/Visit/ReuseVisitSheet.swift`, `BelloHub/Screens/Records/Support/VisitReuse.swift`
- Cancel `reuseVisit.cancel`.
- Intro: "Choose what to copy. You review it all before finalizing."
- Toggle rows show only for parts that have content. Each shows the field name plus an 80-character preview. Ids `reuseVisit.part.*`:
  - `technique` (on by default)
  - `products` (on)
  - `field.<key>` (on)
  - `aftercare` (off)
  - `notes` (off)
  - `nextVisitReminder` (off)
- Empty: "This visit has nothing to copy. The new visit starts empty."
- Footer: "Photos, result, reaction, visit day and signed documents are never copied."
- "Start new visit" (Começar novo atendimento) `reuseVisit.start` closes the sheet, then opens the treatment flow with the base.

### Add correction / Edit record sheet (Adicionar correção / Editar registro)
**Entry:**
- Visit details: the menu's "Add correction", or "Complete or correct" on a locked record. Here the field starts at Internal notes.
- Record history: a card's "Edit" or "Add correction".

**File:** `BelloHub/Screens/Records/History/RecordCorrectionSheet.swift`, `VisitDetailViewModel+Corrections.swift`, `RecordHistoryViewModel.swift`, `BelloHub/Models/Record/RecordEditRules.swift`
- Form container `recordHistory.correction.form`.
- Title:
  - Locked: "Add correction"
  - Open: "Edit record" (Editar registro)
- Cancel `recordHistory.correction.cancelButton`.
- Intro:
  - Locked: "Saved as a new entry. The original stays unchanged."
  - Open: "This replaces the text. Once locked, edits are corrections."
- Save error notice `recordHistory.correction.saveError`, with Dismiss.
- "Field" (Campo) menu `recordHistory.correction.fieldPicker`:
  - Items: Internal notes, Technique, Products, Result details, Reaction, Aftercare, Next session, Remember next time, then the template fields.
  - Visit details also lists empty template fields; Record history does not.
  - Changing the field reloads the text.
- "Says now" (Diz agora) box `recordHistory.correction.current`, or "Nothing written" (Nada escrito).
- "What should be corrected?" field `recordHistory.correction.newValueField`.
- Locked only: "Reason" field `recordHistory.correction.reasonField`.
- Problem `recordHistory.correction.problem` shows after Save:
  - "The text is the same as now. Change it first."
  - "Write the reason…"
- Save button `recordHistory.correction.saveButton` reads "Save correction" (Salvar correção) or "Save changes" (Salvar alterações). It has a loading state. Swipe-dismiss is disabled while saving.

### Photo viewer (Foto / "2 of 5")
**Entry:** a Visit details photo tile; a photo in the client profile's Photos section. It is a full-screen cover, and Visit details reloads when it closes.
**File:** `BelloHub/Screens/Records/PhotoViewer/*.swift`, `BelloHub/Screens/Records/Support/PhotoViewerRules.swift`
- Title: "Photo" (Foto), or "%1$lld of %2$lld" (de) when there is more than one photo.
- Toolbar:
  - Close `photoViewer.closeButton`
  - "Share" (Compartilhar) `photoViewer.shareButton`. Shows only when a photo consent exists and the visibility isn't Only me.
- **States:**
  - Loading `photoViewer.loading`
  - Empty "This photo is gone" `photoViewer.empty`
  - Failed "The photos could not be opened. Try again.", `photoViewer.error` with `photoViewer.retryButton`
- Pages `photoViewer.pages`: swipe sideways; page dots show when there is more than one photo. Each page `photoViewer.photo.<uuid>` supports pinch, drag and double-tap zoom (1x to 4x, double tap 2x). Zoom resets when the page changes.
- Details `photoViewer.details`: kind and date-time.
- Error notice `photoViewer.errorNotice` (Dismiss). Messages: save error, or "The photo could not be prepared for sharing."
- "Who can see it" (Quem pode ver) menu `photoViewer.visibility`. Options: Only me / Shared with the client / Portfolio. Without consent only Only me is offered, plus the current value. Disabled while saving.
- No consent: info notice `photoViewer.noConsent`, "Sharing needs the client's signed photo consent. Until then photos stay private."
- Consent but Only me: footer `photoViewer.shareHint`, "To share this photo, first choose who can see it."
- Share opens the system share sheet without Save to Camera Roll. The file has a neutral name (`before.jpg`) and is deleted when the sheet closes.
- Toasts: "Photo updated" (spoken), "Couldn't update the photo", "Couldn't open this photo".

### Compare photos sheet (Comparar fotos)
**Entry:** Visit details "Compare before and after"; the client profile Photos section's "Compare" mode after she picks 2 photos (oldest on the leading side).
**File:** `BelloHub/Screens/Records/Components/PhotoCompareSheet.swift`, `BeforeAfterCompareView.swift`
- Done `photoCompare.done`.
- "View" (Visualização) segmented control `photoCompare.mode`: "Side by side" (Lado a lado) / "Slider" (Controle deslizante). The title is visible only in the menu fallback.
- Side by side `recordHistory.compare.sideBySide`: 2 frames at 3:4. Each is captioned "Kind · short date". The reused view's defaults are "Before"/"After".
- Slider mode:
  - Overlay with a system slider `recordHistory.compare.slider`, spoken as "Compare before and after" with its value in %.
  - On release it snaps to an end or the middle when close to one.
- Footer: the private photos note.

### Organize photos (Organizar fotos)
**Entry:** the client profile History tab, unlinked photos card, "Organize photos" `clientRecord.unlinked.organize` (opens `RecordSheet.organizePhotos`).
**File:** `BelloHub/Screens/Records/Organize/*.swift`
- Done `organizePhotos.done`.
- **States:**
  - Loading `organizePhotos.loading`
  - Empty `organizePhotos.empty`: "Every photo has its visit" (Todas as fotos têm atendimento) / "You can close this sheet."
  - Error notice: "The photos couldn't be read." or "The photo couldn't be placed." Its button is labelled "Dismiss" but reloads. No id.
- Intro: "Photos you leave here stay saved and private."
- Rows: a 64 pt thumbnail, kind and short date.
- Menu "Place in visit" (Colocar no atendimento) `organizePhotos.place.<uuid>`:
  - One item per visit, "visit day · service".
  - Disabled when there are no visits or a move is in progress.
- Success: toast "Photo moved to the visit", and the row leaves the list. Failure: "Couldn't move the photo".

### Log a reaction (Anotar uma reação), form step
**Entry:**
- Visit details: "Log a reaction" in the card or the menu (the visit is preselected)
- Client profile menu "Log a reaction" `clientRecord.menu.incident` (no visit)
- Treatment flow Saved step's reaction sheet
- Alerts "logReaction" from a check-in (notes prefilled with the client's words)

**File:** `BelloHub/Screens/Records/Incident/IncidentView.swift`, `IncidentContentView.swift`, `IncidentViewModel.swift`, `Support/IncidentPrefill.swift`
- Close `incident.closeButton`.
- **States:** `incident.loading`, `incident.missing` ("This client is no longer here"), `incident.error` with `incident.retryButton`.
- Form container `incident.form`.
- Intro: "Note what the client said or you saw, in neutral words."
- Save error `incident.saveError`.
- "Client" (Cliente) with the name `incident.clientName`.
- "What happened" (O que aconteceu) multi-select chips `incident.symptom.*`:
  - `redness` (Vermelhidão)
  - `swelling` (Inchaço)
  - `burning` (Ardência)
  - `itching` (Coceira)
  - `other` (Outro)
- "Severity" (Gravidade) segmented control `incident.severityPicker`: Mild / Moderate / Severe (Leve/Moderada/Grave). Nothing is preselected. At accessibility sizes it becomes a menu showing "Choose".
- "Area" (Área) menu `incident.areaPicker`: None / Cheeks / Forehead / Chin / Neck / Other.
- "What you did" (O que você fez) chips `incident.action.*`:
  - `removedProduct`
  - `coldCompress`
  - `advisedClient`
  - `referredToDoctor`
- "Visit" (Visita) link row `incident.visitPicker`. Pushes a list of visits ("service" with the day as subtitle, id prefix `incident.visit`) plus "Not linked to a visit".
- "Notes" (Observações) field `incident.notesField`, prompt "Optional details".
- "Follow up with the client" (Acompanhar o cliente) toggle `incident.followUpToggle`. Subtitle:
  - Notifications granted: "Reminds you tomorrow to check on the client"
  - Otherwise: "Marked on the record until you turn it off"
- Footer with lock: "You can change it for 24 hours after saving; then it stays as written."
- "Save to record" (Salvar na ficha) `incident.saveButton`, with a loading state:
  - Disabled until at least one symptom and a severity are chosen.
  - While disabled: "To save, choose what happened and the severity."
- Swipe-dismiss is disabled while saving.

### Log a reaction, Saved step
- Container `incident.saved`, with a success seal.
- Title "Logged to the record." (Anotado na ficha.) `incident.saved.title`.
- Message: "Added to %@'s record with today's date and time."
- "Book a check visit" (Agendar uma visita de verificação) `incident.bookCheckButton` opens the New appointment sheet, prefilled with a reaction check and the visit's service.
- "Done" (Concluir) `incident.doneButton`.

### Reaction note (Anotação de reação), incident detail
**Entry:** an incident row in Visit details or the client profile History; Follow-ups "reactionFollowUp"; the check-in reminder notification (`MainNavigation`).
**File:** `BelloHub/Screens/Records/Incident/IncidentDetailView.swift`, `IncidentDetailContentView.swift`, `IncidentDetailViewModel.swift`, `BelloHub/Screens/Records/Support/IncidentEditRules.swift`
- **Toolbar, reading:**
  - Close `incidentDetail.closeButton`
  - "Edit" (Editar) `incidentDetail.editButton`. Shows only within 24 hours.
- **Toolbar, editing:**
  - Cancel `incidentDetail.edit.cancelButton`
  - Save `incidentDetail.edit.saveButton`. Disabled when "What happened" is empty or a save is in progress.
  - Swipe-dismiss is disabled while editing.
- **States:** `incidentDetail.loading` / `.missing` / `.error` with `.retryButton`.
- Form container `incidentDetail.form`.
- Save error `incidentDetail.saveError`. Messages: "We could not save this note." or "Not saved: the 24 hours to change this note are over."
- Header `incidentDetail.header`: client name, date-time, severity chip.
- Facts, each hidden when empty:
  - What happened `incidentDetail.what`
  - Area `incidentDetail.area`
  - What you did `incidentDetail.did`
  - Visit `incidentDetail.visit` ("service · date")
- Edit form `incidentDetail.editForm`:
  - Severity segmented control `incidentDetail.edit.severityPicker`
  - What happened `incidentDetail.edit.whatField`
  - Area as free text `incidentDetail.edit.areaField`
  - What you did `incidentDetail.edit.didField`
  - The visit and the follow-up are not editable here.
- Lock line `incidentDetail.lockLine`:
  - Within 24 hours: "You can change this note until %@."
  - After: "Kept as written. Notes can be changed only in their first 24 hours."
- Hidden while editing:
  - "Follow up with the client" toggle `incidentDetail.followUpToggle`, subtitle "Turn it off once you have checked on the client". It reverts if saving fails. On sets tomorrow's reminder; off cancels it unless another note of this client still needs a follow-up.
  - "Message %@" (Mandar mensagem para %@) `incidentDetail.messageButton` opens the client message sheet.
  - "Book a check visit" `incidentDetail.bookCheckButton` opens New appointment as a reaction check.
- Toasts: "Note saved" (Nota salva), "Follow-up on/off" (Acompanhamento ativado/desativado).

### Record history (Histórico da ficha)
**Entry:** the route `RecordRoute.history(clientID:)` (`RecordDestinations`). No in-app caller pushes it in this worktree; the only path found is `HealthDebugRoute` "recordHistory".
**File:** `BelloHub/Screens/Records/History/RecordHistoryView.swift`, `RecordHistoryContentView.swift`, `RecordHistoryViewModel.swift`, `BelloHub/Screens/Records/Components/RecordHistoryCard.swift`, `RecordPhotosSection.swift`
- Subtitle: the client's name. Pull-to-refresh. Container `recordHistory.overview`.
- **States:**
  - Loading `recordHistory.loading`
  - Missing `recordHistory.missing`
  - Error "We could not open the record", `recordHistory.error` with `recordHistory.retryButton`
  - Empty records `recordHistory.empty`: "No records yet" / "Treatments you register show here, with their edit trail."
- Lock notice `recordHistory.lockNotice` when any record is locked: "Locked" / "Originals can't be edited. Changes are added below as dated corrections."
- Action error `recordHistory.actionError` (Dismiss).
- Record cards `recordHistory.record.<uuid>`:
  - Service name and created date.
  - "Locks in %@" (Bloqueia em %@) `recordHistory.remaining.<uuid>`, only while open.
  - Chip "Locked"/"Open" (Bloqueado/Aberto) `recordHistory.lock.<uuid>`.
  - Trail rows.
  - Button "Edit" or "Add correction" `recordHistory.change.<uuid>` opens the correction sheet.
- "Reactions" section `recordHistory.incidents`: rows `recordHistory.incident.<uuid>`, not tappable.
- "Photos" section `recordHistory.photos`:
  - Empty `recordHistory.photos.empty`.
  - Compare card `recordHistory.compare`:
    - "View" segmented control `recordHistory.compare.mode`
    - "Visit" menu `recordHistory.compare.visit`, keyed by the after photo's date. Shows only when there is more than one pair.
    - The compare view.
  - Horizontal timeline `recordHistory.timeline`, thumbnails `recordHistory.photo.<uuid>`. Tap opens Photo detail.
  - Footer: the private photos note.
- Toasts: "Correction added", "Couldn't add the correction", "Photo updated".

### Photo detail sheet (Foto), in Record history
**Entry:** a timeline thumbnail in Record history.
**File:** `BelloHub/Screens/Records/History/PhotoDetailSheet.swift`
- Close `recordHistory.photo.closeButton`.
- Missing `recordHistory.photo.missing`: "This photo is gone".
- Container `recordHistory.photo.detail`: a large 3:4 image (spoken "%@ photo"), the kind and date-time.
- Error notice (Dismiss).
- "Who can see it" menu `recordHistory.photo.visibility`. Same options and consent rule as the viewer. Disabled while saving.
- No-consent notice `recordHistory.photo.noConsent`.
- No share button here.

### Export record (Exportar ficha), form
**Entry:** the client profile menu "Export record" `clientRecord.menu.export`; Client edit "Export data" (Exportar dados) `clientEdit.exportDataRow`; Alerts "exportData".
**File:** `BelloHub/Screens/Records/Export/*.swift`, `BelloHub/Screens/Records/Support/ExportOptions.swift`, `ExportAudience.swift`, `ExportPeriod.swift`
- Close `exportRecord.closeButton`.
- **States:** `exportRecord.loading` / `.missing` / `.error` with `.retryButton`. The load error reads "We could not open this client."
- Form container `exportRecord.form`.
- Intro: "A PDF to keep or share."
- Export error notice, also `exportRecord.error`. Messages: "We could not make the PDF. Try again." or "Couldn't read the health form questions, so nothing was exported."
- "Copy for" (Cópia para) segmented control `exportRecord.audience`: "The client" / "A health professional" (O cliente / Profissional de saúde). Hint changes with the choice:
  - "The client's copy never includes your internal notes."
  - "For a health professional the client authorizes…"
- Client card `exportRecord.client`: avatar, name, "Treatments: N", and "Consent signed %@" or "No consent signed yet".
- "Include" (Incluir) toggles:
  - Health history `exportRecord.healthToggle`, on
  - Consent `exportRecord.consentToggle`, on
  - Treatments `exportRecord.treatmentsToggle`, on
  - Photos `exportRecord.photosToggle`, off ("The client's copy has only shared photos.")
  - Internal notes `exportRecord.notesToggle`, off. For the client's copy it is forced off and disabled, with the subtitle "Never in the client's copy".
- "Period" (Período) segmented control `exportRecord.periodPicker`: All time / Last 12 months.
- Footer: "Share only with the client or a health professional they authorize."
- "Export PDF" (Exportar PDF) `exportRecord.exportButton`, with a loading state. Swipe-dismiss is disabled while working.

### Export record, Ready and Shared steps
- **Ready** `exportRecord.ready`:
  - Seal, "Your PDF is ready." and "It has only the items you chose."
  - File card `exportRecord.fileName`, spoken as "PDF file".
  - "Share" `exportRecord.shareButton` opens the system share sheet.
  - "Done" (OK) `exportRecord.backButton`.
  - Footer: "Deleted from this iPhone once you share it or leave."
  - A cancelled share stays on Ready.
- **Shared** `exportRecord.shared`: "Shared." / "The file was deleted from this iPhone.", with Done `exportRecord.doneButton`.
- Leaving the sheet always deletes the file.

### Lock rule (24 h)
**Files:** `BelloHub/Models/Record/RecordLockPolicy.swift`, `VisitRecordState.swift`, `RecordEditRules.swift`, `BelloHub/Managers/Persistence/TreatmentRecordSaveRule.swift`, `BelloHub/Screens/Records/Support/IncidentEditRules.swift`

**When it locks**
- `RecordLockPolicy.lockInterval = 24 * 60 * 60`. A record counts as locked once `now >= lockedAt`, so it is still editable at 23:59:59 and locked at 24:00:00. These are real hours, so a daylight-saving change doesn't shift it.
- A treatment record's `lockedAt` is set when it is finalized (`TreatmentRecordSaveRule`, draft to finalized: `lockedAt = now + 24h`). Records from before drafts existed lock 24 h after they were created.
- Drafts never lock (`lockedAt = distantFuture`) and have no countdown.
- An incident locks 24 h after it is written. One started from a check-in is dated when the client sent it, but still locks 24 h after she wrote it.

**What changes after the lock**
- The edit path switches from `editDirectly` to `addCorrection` (`RecordEditRules.path`). Every change becomes an append-only `RecordCorrection` with old value, new value, a required reason and a timestamp. There is no Undo.
- The correction sheet changes: its title becomes "Add correction" and the Reason field appears.
- The Visit day sheet asks for a reason and saves the new day as a correction.
- "Complete or correct" opens a correction instead of the visit flow.
- The menu gains "Add correction", the status line and chip read Locked, and the locked note appears. Record history shows the Locked chip and notice, and "Locks in X" disappears.
- The vault refuses any edit of a locked record (`recordLocked`). The one exception is linking a booking once, when the record had none.
- Incidents have no corrections. After 24 h the Edit button disappears and the lock line reads "Kept as written…". A late save is refused with "Not saved: the 24 hours…".
- The follow-up toggle and the next-step buttons still work after the lock.

**Quirk:** the trail's "Record locked" detail says "24 hours after it was created", but the lock actually starts when the record is finalized.