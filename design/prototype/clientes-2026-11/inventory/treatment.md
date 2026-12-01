### Entry points into Register visit (Registrar atendimento)
Every entry point opens the flow full screen through `.treatmentFlow(item:)`, using `belloFullScreenCover` → `TreatmentFlowView` with a toast host.
- **Home, "Register visit" (Registrar atendimento)** shortcut button `home.quick.registerVisit`, next to "New appointment" `home.quick.newAppointment`. It opens the **Choose client (Escolher cliente)** sheet: Cancel `clientPicker.cancelButton`, list `clientPicker.list`, rows `clientPicker.client.<uuid>`, New client `clientPicker.newClientButton`, empty state `clientPicker.empty`. Picking a client starts a walk-in visit (no appointment).
- **Home, "To follow up" (Para acompanhar)** card `home.records`. Each row `home.records.<id>` continues a draft or registers a pending visit. Hints: "Opens the draft to continue it." / "Opens the visit form for this visit." "See all in Alerts" `home.records.seeAll` goes to the Alerts tab.
- **Home, reach-out card** action `.resumeVisit` opens the flow with a resume request.
- **Home, next-visit card**, "Before you start" opens the Before you start sheet (see below).
- **Client profile, next-step block** `clientRecord.nextStep`. "Register visit" `clientRecord.registerButton` is a walk-in request. It is primary when today's visit needs registering, otherwise a secondary next to "Book next visit" `clientRecord.next.bookButton`, "Message about next visit" `clientRecord.next.messageButton` and "Send your booking link" `clientRecord.next.sendLinkButton`.
- **Client profile, History, pending booking row** `clientRecord.booking.<uuid>`. "Fill in (Preencher)" `clientRecord.pending.fill.<uuid>` opens the flow with the appointment and service.
- **Appointment detail** (`AppointmentActionsSection`). The record action follows the record state:
  - no record: "Register visit" `appointment.registerVisitButton`
  - draft: "Continue record (Continuar registro)" `appointment.continueRecordButton`
  - finalized: "Open record" `appointment.openRecordButton` pushes visit details and does not open the flow.
  - Where it sits:
    - Before the start it is a quick tile, shown only from 1 h before or when a record exists.
    - During the visit it is the primary button.
    - After the end it is a quick tile, and "Mark completed" is primary.
    - Once completed it is primary.
  - After "Mark completed" a dialog, anchored on the primary button, asks **"Register this visit now?"**. "Register now" `appointment.registerNowButton` opens the flow; "Later" `appointment.registerLaterButton` (cancel). Message: "Until you do, it shows as pending in the client's record."
- **Before you start (Antes de começar) sheet** (`AgendaSheet.beforeYouStart`). Close `beforeYouStart.closeButton`. The bottom bar shows when the visit can be started or completed:
  - Start button `beforeYouStart.startButton` reads "Register visit", or "Continue record" when a draft exists. It is primary, or secondary when Complete also shows.
  - "Mark completed" `beforeYouStart.completeButton` has a loading state and then the same "Register this visit now?" dialog: `beforeYouStart.registerNowButton` / `beforeYouStart.registerLaterButton`. The sheet closes after the flow is dismissed.
  - Informational: `beforeYouStart.lastVisit`, `beforeYouStart.rememberToday`, `beforeYouStart.photoReminder`, `beforeYouStart.planLink`, `beforeYouStart.healthLink`, `beforeYouStart.sendHealthFormButton`.
- **Visit details (Atendimento)**:
  - Draft notice "This record is a draft" with "Continue record" `visitDetail.continueButton`.
  - "Add photo" `visitDetail.addPhoto` in the photos card opens the flow on the same record.
  - "Complete or correct" `visitDetail.completeButton` opens the flow while the record is unlocked; on a locked record it starts a correction instead.
  - "Use as base for a new visit" `visitDetail.reuseButton` opens the Reuse sheet.
  - Locked note `visitDetail.lockedNote`.
- **Reuse sheet "Use as base" (Usar como base)**:
  - Cancel `reuseVisit.cancel`.
  - Intro "Choose what to copy…".
  - One toggle row per part: `reuseVisit.part.technique`, `.products`, `.aftercare`, `.notes`, `.nextVisitReminder`, `.field.<key>`, each with a preview line. Technique, products and her own fields start on; notes, aftercare and the reminder start off.
  - Empty state "This visit has nothing to copy…".
  - Footer "Photos, result, reaction, visit day and signed documents are never copied."
  - "Start new visit (Começar novo atendimento)" `reuseVisit.start` opens the flow with the copied values once the sheet has closed.
- Files: `BelloHub/Screens/Home/HomeContentView.swift`, `BelloHub/Screens/Home/Cards/HomeRecordsCard.swift`, `BelloHub/Screens/Shared/ClientRecord/ClientPickerSheet.swift`, `BelloHub/Screens/Clients/Profile/ClientProfileView.swift`, `BelloHub/Screens/Clients/Profile/ClientProfileViewModel.swift`, `BelloHub/Screens/Clients/Profile/History/TimelineBookingRow.swift`, `BelloHub/Screens/Clients/Support/ClientRecordNextStep.swift`, `BelloHub/Screens/Appointments/AppointmentContentView.swift`, `BelloHub/Screens/Appointments/AppointmentViewModel.swift`, `BelloHub/Screens/Appointments/Components/AppointmentActionsSection.swift`, `BelloHub/Screens/Appointments/Support/AppointmentActionRules.swift`, `BelloHub/Screens/Appointments/Support/AppointmentRecordState.swift`, `BelloHub/Screens/Appointments/BeforeYouStart/BeforeYouStartContentView.swift`, `BelloHub/Screens/Appointments/BeforeYouStart/BeforeYouStartViewModel.swift`, `BelloHub/Screens/Records/Visit/VisitDetailContentView.swift`, `BelloHub/Screens/Records/Visit/VisitDetailViewModel.swift`, `BelloHub/Screens/Records/Visit/VisitPhotosCard.swift`, `BelloHub/Screens/Records/Visit/ReuseVisitSheet.swift`, `BelloHub/Screens/Shared/Treatment/RecordDestinations.swift`.

### Opening states: Loading / Could not open / Client not found
- Entry: any entry point while `load()` runs. Shown under the form's nav bar with "Treatment record" as the title.
- **Loading ("Opening the record" / "Abrindo o registro")**: three skeletons, `treatmentFlow.loading`.
- **Error**: "We could not open this record. Try again." with "Try again (Tentar de novo)", which reloads. `treatmentFlow.error`.
- **Client missing ("Client not found" / "Cliente não encontrado")**: "This client was removed or merged…" with "Close (Fechar)" `treatmentFlow.missing.closeButton`. Container `treatmentFlow.missing`.
- The toolbar close button (`treatmentFlow.register.cancelButton`) works in every state.
- Files: `BelloHub/Screens/Treatment/Components/TreatmentFlowStateView.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel.swift`, `BelloHub/Screens/Treatment/TreatmentFlowView.swift`, `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`.

### Visit form, "Treatment record" (Registro de atendimento)
- Entry: the root of the flow's NavigationStack, so every entry point lands here.
- Toolbar:
  - Close (role `.close`, Esc shortcut) `treatmentFlow.register.cancelButton`. It saves first, then opens a close dialog or closes.
  - Inline title.
- Scroll container `treatmentFlow.form`. The keyboard dismisses on scroll.
- Top to bottom:
  1. Booking link card
  2. Visit details card
  3. Plan card
  4. Autosave line and notices
  5. Photos
  6. Dictate
  7. Quick note
  8. Treatment details
  9. Result and reaction
  10. Aftercare and next steps
  11. Empty error
- **Dictate (Ditar)** button `treatmentFlow.register.voiceButton`. Shown only when voice is available and the record is not locked; it pushes Listening. The v1 default is unavailable, so it is hidden.
- **Quick note (Nota rápida)**: multiline note field. Prompt "What stood out in this visit?". Id `treatmentFlow.form.field.notes`. Disabled when locked.
- **Treatment details (Detalhes do atendimento)**, a disclosure section, open by default, label `visitForm.section.profession`:
  - "Same as last visit, <date> (Igual ao último atendimento)" `treatmentFlow.form.sameAsLastButton`, with the hint "Fills only the empty fields…". Shown only when the last visit has values to fill and the record is not locked.
  - Her profession and template fields (see Field controls).
  - **"More fields (Mais campos)" + count**, nested disclosure, closed by default, `treatmentFlow.form.moreFields`. It holds her extra generic fields: more than 2, with no answer, not required, no tags.
- **Result and reaction (Resultado e reação)** section, open, `visitForm.section.result`:
  - "How did it go?" menu (see Result picker), `treatmentFlow.form.result`.
  - The Reaction field and any result fields.
- **Aftercare and next steps (Orientações e próximos passos)** section, open, `visitForm.section.guidance`:
  - Aftercare field `treatmentFlow.form.field.aftercare`, pre-filled with the service's aftercare template.
  - "Remember next time" field `treatmentFlow.form.field.nextVisitReminder`.
  - Next session picker.
- **Required marker under each required field** (hidden once finalized): quiet "Needed to finalize (Necessário para finalizar)". After a failed finalize it becomes coral "Fill this in to finalize. Your draft is saved." `visitForm.required.missing.<key>`.
- **Empty error**: "Write or choose something before saving." `treatmentFlow.form.emptyError`, shown after Finalize on an empty form.
- **Bottom bar, unlocked:**
  - "Finalize record (Finalizar registro)" `treatmentFlow.form.saveButton`, or "Save changes (Salvar alterações)" once finalized. A spinner shows while she finalizes; the button is disabled while an autosave is running. On success it replaces the stack with Saved.
  - Footnote "Everything is already saved as a draft. Nothing here is required."
- **Bottom bar, locked:** "Done (Concluir)" `treatmentFlow.form.doneButton`, which goes through the close path.
- **Locked state** (finalized more than 24 h ago):
  - Notice "This record is locked (Este registro está bloqueado)" / "You can still add photos…" `visitForm.lockedNotice`.
  - "Open visit details (Abrir detalhes do atendimento)" `visitForm.lockedNotice.openDetailsButton` pushes Visit details inside the flow.
  - All fields, date, service, plan, result and next-session controls are disabled; Dictate and "Same as last" are hidden; photo delete is hidden.
- **Heard-nothing notice**: "I did not hear anything" / "You can try again or write it yourself." `treatmentFlow.register.heardNothing`. It clears on the next edit.
- **Failure notice** `treatmentFlow.failure` (see Failure notice).
- Files: `BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift`, `BelloHub/Screens/Treatment/Support/VisitFormSections.swift`, `BelloHub/Screens/Treatment/Support/TreatmentFormLayout.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Draft.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+LastVisit.swift`, `BelloHub/Screens/Treatment/Support/LastVisitPrefill.swift`, `BelloHub/Screens/Treatment/Components/FlowBottomBar.swift`.

### Booking link card ("Linked to the appointment at …" / "Which appointment is this visit for?")
- Entry: shown at the top of the form when it was opened with no appointment and nothing has been stored yet.
- **Linked state** `treatmentFlow.booking.linked`: "Linked to the appointment at 15:00 · Service. (Vinculado ao agendamento das %@.)" plus the link "Not this appointment (Não é este agendamento)" `treatmentFlow.booking.unlink`, which turns the visit into a walk-in.
- **Question state** `treatmentFlow.booking.question` (several bookings today fit): header "Which appointment is this visit for? (Este atendimento é de qual agendamento?)":
  - One chip per booking, "15:00 · Service", `treatmentFlow.booking.choice.<uuid>`.
  - Chip "None of these (Nenhum destes)" `treatmentFlow.booking.none`.
- Choosing a booking sets the visit time, the service (if none was set) and the suggested plan.
- Files: `BelloHub/Screens/Treatment/Form/VisitBookingLinkCard.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+BookingLink.swift`.

### Visit details card (client, service, visit day and time)
- Card `treatmentFlow.visitCard`: avatar and client name, read only.
- **Service**:
  - Read-only row "Service (Serviço)" `visitForm.service` when there is an appointment, she has no services, or the record is locked.
  - Otherwise a push row `visitForm.servicePicker`, showing the service or "Treatment (Atendimento)", that pushes the **Choose service (Escolher serviço)** list.
- **"Visit day and time" (Dia e hora do atendimento)**: date and time picker `visitForm.date`. Future times are blocked; disabled when locked.
- **Choose service list**, a `ChoiceListView` with prefix `visitForm.service`:
  - "New service (Novo serviço)" `visitForm.service.newButton` opens `NewServiceSheet`, and the created service comes back selected.
  - A none row "Treatment" `visitForm.service.none`.
  - Rows `visitForm.service.<index>` with a check mark; a single choice returns at once.
  - On each of her services, a trailing swipe and a context menu offer Delete `visitForm.service.<index>.deleteAction` and Edit `.editAction`. Edit opens `ServiceEditorSheet`. Delete asks the Services delete dialog first (confirm `visitForm.service.deleteConfirmButton`).
  - Search once the list is long; empty state `visitForm.service.empty` with `visitForm.service.empty.newButton`; list id `visitForm.service.list`.
- Files: `BelloHub/Screens/Treatment/Form/VisitDetailsCard.swift`, `BelloHub/Screens/Shared/Choice/ChoiceListView.swift`, `BelloHub/Screens/Services/Choice/ServiceChoiceActions.swift`, `BelloHub/Screens/Services/Sheets/NewServiceSheet.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+ServiceChanges.swift`.

### Treatment plan card ("Treatment plan" / Plano de tratamento)
- Shown only when the client has plans. Card `visitForm.plan`.
- Menu row `visitForm.planPicker` with "No plan (Sem plano)" and then each plan title. Disabled when locked.
- Caption "Session 3 of 6 (Sessão %1 de %2)" `visitForm.plan.session` when a plan is chosen.
- One running plan of the service is preselected automatically until she picks one herself.
- Toast W47 "Saved · couldn't add it to the plan" with a **Try again** action when the booking cannot be linked to the plan.
- Files: `BelloHub/Screens/Treatment/Form/VisitPlanCard.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Plan.swift`.

### Autosave status line
- Container `visitForm.autosave`. Four states:
  - idle: lock icon, "Saved as a draft as you write (Salvo como rascunho enquanto você escreve)"
  - saving: mini spinner, "Saving… (Salvando…)"
  - saved: check icon, "Draft saved at %@ (Rascunho salvo às %@)", or "Record saved at %@" once finalized
  - failed: coral alert icon, "Not saved yet. What you wrote is still here." with the link "Try again" `visitForm.autosave.retry`
- Saves 800 ms after each change. An empty form is never stored.
- Files: `BelloHub/Screens/Treatment/Form/VisitAutosaveStatus.swift`, `BelloHub/Screens/Treatment/Support/AutosaveState.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Draft.swift`.

### Photos section ("Photos" / Fotos)
- Container `treatmentFlow.photos`, with the header "Photos".
- **Horizontal tiles**, one per photo, `treatmentFlow.photos.row.<uuid>`. Each shows a thumbnail and its kind label. Accessibility hint "Photo options".
  - Tapping a tile opens a Menu:
    - Picker "Type (Tipo)": Before (Antes) / After (Depois) / Progress (Evolução)
    - Picker "Who can see it (Quem pode ver)": Only me (Só eu), plus "Shared with the client" and "Portfolio" only when photo consent is signed
    - "Delete photo (Excluir foto)", destructive, `treatmentFlow.photos.deleteButton`, hidden when locked
  - Delete raises toast W45 "Photo deleted" with **Undo**, which shows "Photo restored" or "Couldn't restore the photo".
  - A visibility change raises toast "Photo updated".
- **Processing state**: spinner and "Preparing the photo (Preparando a foto)".
- **"Take photo (Tirar foto)"** `treatmentFlow.photos.takeButton` pushes Camera with the next kind: before, then after, then progress.
- **"Choose from library (Escolher da galeria)"** `treatmentFlow.photos.libraryButton`: system PhotosPicker, images only. On success it raises toast W42 "Photo added"; on failure the photo failure notice.
- **Consent footnote** `treatmentFlow.photos.consent`: "Photo consent is signed", or "Private: only you see them. Take or import at any moment. (Privadas: só você vê…)".
- Photos can still be added when the record is locked.
- Files: `BelloHub/Screens/Treatment/Form/VisitPhotosSection.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Photos.swift`, `BelloHub/Screens/Treatment/Support/PhotoConsentRules.swift`, `BelloHub/Screens/Treatment/Support/FlowPhoto.swift`.

### Field controls (one per template question)
- Identifier pattern: `treatmentFlow.form.field.<key>`. In review editing the prefix is `treatmentFlow.review.field.<key>`.
- **Text, generic, no quick answers**: one-line text field.
- **Text with quick answers, or a notes-style field**: a multiline note field, with quick answers underneath:
  - **6 or fewer: chips.** Each chip `…<key>.option.<word>` toggles its line in or out and shows a selected state. A "+ Add (Adicionar)" chip `…<key>.addOption` opens the Add sheet.
  - **More than 6: a push row** `…<key>.options` showing the selection, "A + B", "N options (N opções)" or "None (Nenhum)". It pushes the option list.
- **Number**: text field titled "Name (unit)", decimal pad. Error "Enter a number, like 2.5. (Digite um número, como 2,5.)" after a finalize attempt.
- **Single choice**:
  - Chips (6 or fewer) `…<key>.<option>`; tapping the selected chip clears it. "+ Add" `…<key>.addOption`.
  - Or a push row `…<key>`, whose list has a "None" row.
- **Multi choice**: the same as single choice, but several chips or checks can be on.
- **Yes/No**: two chips "Yes (Sim)" / "No (Não)", `…<key>.yes` / `…<key>.no`. Tap again to clear. No Add.
- **Products used**: push row `…<key>` showing "Serum A + Mask" or "N products (N produtos)". It pushes the list with prefix `…<key>.product` and "New product (Novo produto)".
- No quick answers or Add on: Quick note, Remember next time, number, yes/no. Add is hidden when locked.
- Files: `BelloHub/Screens/Treatment/Form/TreatmentFieldInput.swift`, `BelloHub/Screens/Treatment/Form/TreatmentChipGroup.swift`, `BelloHub/Screens/Treatment/Form/TreatmentOptionPicker.swift`, `BelloHub/Screens/Treatment/Form/TreatmentProductsInput.swift`, `BelloHub/Screens/Treatment/Support/TreatmentChoiceLayout.swift`, `BelloHub/Screens/Treatment/Support/TreatmentAnswerFormat.swift`, `BelloHub/Screens/Treatment/Support/TreatmentFormFields.swift`, `BelloHub/Screens/Treatment/Support/TreatmentFormField.swift`, `BelloHub/Screens/Shared/Options/AddOptionChip.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Options.swift`.

### Option list (pushed from a choice, quick-answer or products row)
- Title: the field name. List `<listPrefix>.list`, with check-mark rows:
  - "New option (Nova opção)" first (or "New product"), `<listPrefix>.newButton`. It opens the Add sheet, and the new item comes back already chosen.
  - "None (Nenhum)" `<listPrefix>.none`, single choice only.
  - Rows `<listPrefix>.<index>`.
- Single choice returns as soon as she picks. Multi choice has a toolbar "Done (OK)" `<listPrefix>.doneButton`.
- System search once the list is long; no-results view.
- Empty state "Nothing here yet / What you add shows up here." `<listPrefix>.empty`, with `<listPrefix>.empty.newButton`.
- **Her own rows only** (her products, saved words, her template's answers and choices): a trailing swipe and a context menu offer "Delete (Excluir)" `<row>.deleteAction` and "Edit (Editar)" `<row>.editAction`. Profession suggestions get neither.
  - **Edit opens a different editor depending on the option:**
    - product: `ProductEditorSheet`
    - saved word: Rename alert "Rename (Renomear)" with text field `personalization.renameField`, Cancel and "Save" `personalization.renameSaveButton`; message "Records already written keep the old words."
    - template answer: `FieldAnswersSheet`
    - template choice: `FieldEditorSheet`
  - **Delete dialogs:**
    - product: "Delete “X”?" / "Treatment records that mention it keep their own words." / "Delete product" `products.deleteConfirmButton`
    - saved word: "Delete “X”?" / "Records already written keep their words." / "Delete" `personalization.deleteConfirmButton`, plus an error alert "Not saved (Não foi salvo)"
    - template answer or choice: "Delete “X”?" / "It won't show in new visits; saved records keep it." / "Delete option" `recordTemplate.optionDeleteConfirmButton`
  - Toasts: "Option deleted (Opção excluída)", "A field with choices needs at least two".
- Files: `BelloHub/Screens/Treatment/Form/TreatmentOptionList.swift`, `BelloHub/Screens/Treatment/Form/TreatmentOptionActions.swift`, `BelloHub/Screens/Treatment/Form/TreatmentOptionEditing.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+OptionEditing.swift`, `BelloHub/Screens/Treatment/Support/TreatmentOptionEdits.swift`, `BelloHub/Screens/Treatment/Support/TreatmentOptionTarget.swift`, `BelloHub/Screens/Treatment/Support/TreatmentOptionOwner.swift`, `BelloHub/Screens/Shared/Choice/ChoiceListView.swift`, `BelloHub/Screens/Products/Sheets/ProductDeletionDialog.swift`, `BelloHub/Screens/Personalization/Sheets/SavedOptionEditing.swift`, `BelloHub/Screens/RecordTemplate/Sheets/FieldOptionDeletionDialog.swift`.

### Add sheet ("Add" / Adicionar, "Add to <field>" / Adicionar em …)
- Entry: a "+ Add" chip, or "New option" / "New product" in a list. Opens at medium or large height.
- Toolbar:
  - Cancel `optionAdd.cancel`
  - Confirm `optionAdd.confirm`, disabled until the name is valid; Return confirms
- Header: "Add to <field>".
- Text field, prompt "Type to search or create (Digite para buscar ou criar)", `optionAdd.field`, auto-focused.
- Suggestion chips `optionAdd.suggestion.<name>` for matching existing options; tapping one uses it.
- "Create “X” (Criar “%@”)" link `optionAdd.create`, shown when the name is new.
- Segmented "Keep it (Manter)" `optionAdd.scope`, shown only for a new name: "Only this time (Só neste atendimento)" / "Save to reuse (Salvar para reutilizar)". Defaults to save.
- Results:
  - Toast W46 "Saved for next time".
  - Or "Couldn't save it for next time" when her saved options cannot be reached.
  - Or the failure notice `.reuse` when saving to reuse fails.
- Files: `BelloHub/Screens/Shared/Options/OptionAddSheet.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Options.swift`.

### Result picker ("How did it go?" / Como foi?)
- Menu row `treatmentFlow.form.result` (in review: `treatmentFlow.review.result`).
- Options: "Not recorded (Não registrado)", which clears it, then Great (Ótimo), Good (Bom), As expected (Como esperado), Reaction (Reação).
- Disabled when locked.
- File: `BelloHub/Screens/Treatment/Components/TreatmentResultPicker.swift`.

### Next session picker ("Come back in" / Voltar em)
- Menu row `treatmentFlow.next.weeks` with "None", which clears a chosen interval, then week choices 1, 2, 3, 4, 6, 8, 12 plus the service default.
- The value shows the stored note, so a dictated note shows as it was said.
- Suggested date line `treatmentFlow.next.date`, for example "Tue, 24 Dec", shown when a note is set.
- Disabled when locked.
- Files: `BelloHub/Screens/Treatment/Form/VisitNextSessionPicker.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+NextSession.swift`, `BelloHub/Screens/Treatment/Support/NextSessionRules.swift`.

### Failure notice
- Inline error `treatmentFlow.failure`. Messages:
  - save: "We could not save this record. Nothing was lost: try again." Action "Try again"; on the form this retries the autosave.
  - photo: "That picture could not be used. Try another one." Action "Dismiss (Dispensar)".
  - delete: "The draft could not be deleted. It is still saved." Action Dismiss.
  - organize: "Your words could not be organized. They are kept as notes you can edit."
  - reuse: "We could not save “X” for next time. It is still in this visit." Action Dismiss.
- Appears on the form, the camera review, Organizing (where it replaces progress) and Review (where it has Try again).
- File: `BelloHub/Screens/Treatment/Components/TreatmentFailureNotice.swift`.

### Camera (title = kind: Before / After / Progress)
- Entry: "Take photo" on the form pushes `.camera(kind)`.
- **Live state**:
  - Preview `treatmentFlow.camera.preview`, 3:4.
  - Caption "Saved only with this visit, not in your camera roll".
  - When an earlier photo exists, an overlay of it plus rule-of-thirds guides, and the guide text "Line up the outline with the last photo…".
- **Bottom bar**:
  - Toggle "Show previous photo (Mostrar foto anterior)" `treatmentFlow.camera.referenceToggle`, on by default, only when a reference exists.
  - Slider "How visible (Intensidade)" `treatmentFlow.camera.referenceOpacity`, 15–60 %, default 35 %.
  - Flash toggle button `treatmentFlow.camera.flashToggle`, only when the device has a flash.
  - "Take photo" `treatmentFlow.camera.captureButton`, with a loading state; disabled until the camera is ready.
- **Permission not determined**: full-screen spinner while the system prompt shows.
- **Review state** `treatmentFlow.camera.reviewScreen`:
  - The shot.
  - Menu "Who can see this photo?" `treatmentFlow.camera.visibilityPicker`, with only "Only me" when there is no consent.
  - Note "No photo consent signed yet…" when there is no consent.
  - Failure notice.
  - "Save photo (Salvar foto)" `treatmentFlow.camera.saveButton`, with a loading state. It pops back and raises toast W41 "Photo saved".
  - "Retake (Tirar de novo)" `treatmentFlow.camera.retakeButton`.
- **Denied state** `treatmentFlow.camera.denied`: "The camera is off (A câmera está desativada)" / "Allow the camera in Settings; what you wrote is saved first…":
  - "Open Settings (Abrir Ajustes)" `treatmentFlow.camera.settingsButton` saves first; if that save fails, it pops back instead.
  - "Back (Voltar)" `treatmentFlow.camera.backButton`.
- **Unavailable state** `treatmentFlow.camera.unavailable`: "No camera here" / "Add a photo from your library instead."
- Back from Settings, the permission is read again.
- Files: `BelloHub/Screens/Treatment/Steps/CameraStepView.swift`, `BelloHub/Screens/Treatment/Components/CameraPreview.swift`, `BelloHub/Screens/Treatment/Components/FramingGuides.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+FramingReference.swift`, `BelloHub/Screens/Treatment/Support/FramingReferenceRules.swift`.

### Listening ("Listening…" / Ouvindo…)
- Entry: Dictate. Screen `treatmentFlow.listening`; the back button is hidden.
- Toolbar Cancel `treatmentFlow.listening.cancelButton` stops, forgets the words and returns to the form.
- Content:
  - Subtitle "Client · Service" `treatmentFlow.listening.subtitle`.
  - Pulsing mic (still under Reduce Motion).
  - Elapsed time mm:ss `treatmentFlow.listening.elapsed`.
  - After 3 min, the notice "That is a lot of detail. Tap “Done talking”…" `treatmentFlow.listening.wrapUp`. It stops by itself at 10 min.
  - Transcript card "What I hear (O que estou ouvindo)" `treatmentFlow.listening.transcript`, empty text "Start speaking. Your words appear here."
- "Done talking (Terminei de falar)" `treatmentFlow.listening.finishButton`. Three outcomes:
  - nothing heard: back to the form with the heard-nothing notice
  - organizing available: Organizing
  - otherwise: the transcript goes into the notes and she returns to the form
- Files: `BelloHub/Screens/Treatment/Steps/ListeningStepView.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Voice.swift`, `BelloHub/Screens/Treatment/Support/VoiceFlowRules.swift`.

### Organizing ("Organizing your record" / Organizando seu registro)
- Entry: replaces Listening. Screen `treatmentFlow.organizing`; the back button is hidden.
- Toolbar Cancel `treatmentFlow.organizing.cancelButton` keeps her words as notes and returns to the form.
- Content:
  - Message "I am sorting what you said into the fields…".
  - Progress card `treatmentFlow.organizing.progress`: a check with "What you said is written down", and a spinner with "Sorting it into fields".
  - Footer "Everything stays on this iPhone. Nothing is saved until you review it."
- Bottom bar, normal: "Keep my words as notes" `treatmentFlow.organizing.keepButton`.
- Bottom bar, failed:
  - Failure notice (organize).
  - "Write it myself (Prefiro escrever)" `treatmentFlow.organizing.manualButton`.
  - "Try again" `treatmentFlow.organizing.retryButton`.
- Success replaces this screen with Review.
- File: `BelloHub/Screens/Treatment/Steps/OrganizingStepView.swift`.

### Review ("Check what I understood" / Confira o que entendi)
- Entry: replaces Organizing. Screen `treatmentFlow.review`; the back button is hidden.
- Toolbar Cancel `treatmentFlow.review.cancelButton` keeps the transcript as notes, then runs the close path. The close dialogs anchor here.
- Header:
  - Badge "Organized by AI, on this iPhone".
  - Title.
  - Visit subtitle.
  - Hint "Keep, edit or drop each field…".
- Notice "Some things I heard did not fit your fields…" `treatmentFlow.review.rejected`, when some were rejected.
- **Review card per proposal** `treatmentFlow.review.card.<key>`:
  - Field name and a status: To review / Kept / Edited / Dropped (dropped shows struck through).
  - Value `…<key>.value`.
  - While pending: "Keep (Manter)" `.keep`, "Edit (Editar)" `.edit`, "Drop (Descartar)" `.drop`.
  - Once decided: link "Change (Alterar)" `.change`.
  - Edit mode: the same field control as the form, without Add or Edit/Delete; "Save change" `.saveEdit`; "Cancel" `.cancelEdit`.
- "Keep all that is left" `treatmentFlow.review.keepAllButton`, when more than 1 is pending.
- Result picker `treatmentFlow.review.result`.
- Not-mentioned footnote `treatmentFlow.review.notMentioned`.
- Warning "You dropped everything…" `treatmentFlow.review.nothingKept`.
- Failure notice with Try again.
- Bottom bar:
  - "Decide on N more to continue." `treatmentFlow.review.pending`.
  - "Put in the form (Levar para o formulário)" `treatmentFlow.review.saveButton`, disabled until every card is decided. It returns to the form as a draft.
- Files: `BelloHub/Screens/Treatment/Steps/ReviewStepView.swift`, `BelloHub/Screens/Treatment/Rows/ReviewCard.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Review.swift`, `BelloHub/Screens/Treatment/Support/ReviewProposal.swift`, `BelloHub/Screens/Treatment/Support/ReviewMerge.swift`.

### Saved ("Record finalized" / Registro finalizado)
- Entry: "Finalize record" succeeds and the stack is replaced by `[.saved]`. Screen `treatmentFlow.saved`; the back button is hidden.
- Content:
  - Success seal, announced.
  - Visit subtitle.
  - Summary (up to 3 lines) `treatmentFlow.saved.summary`.
  - Lock note "You can still change it for 24 hours…" `treatmentFlow.saved.lock`.
- **Complete-booking card**, shown when the linked booking is still open and its time has come:
  - "This appointment is not marked completed yet."
  - "Mark completed (Concluir)" `treatmentFlow.saved.completeBooking`, with a loading state.
  - Error "We could not save that change. Try again." `treatmentFlow.saved.completeBookingError`.
  - On success: notice "Appointment marked completed." `treatmentFlow.saved.bookingCompleted` and toast "Marked completed".
- **Follow-up cards**:
  - Reaction card, when a reaction was noted: "You noted a reaction at this visit." `treatmentFlow.saved.reactionNotice`
    - "Log a reaction (Anotar uma reação)" `treatmentFlow.saved.logReaction` opens the incident sheet.
    - "Book a check visit" `treatmentFlow.saved.bookCheck` opens New appointment.
    - "Remind me tomorrow (Lembrar amanhã)" `treatmentFlow.saved.remindTomorrow`, only with notification permission. It raises toast W49 and becomes the label "Reminder set for tomorrow morning." `treatmentFlow.saved.reminded`.
  - Aftercare card, when the visit has an appointment: "Send this service's aftercare and a check-in link."
    - "Send aftercare (Enviar cuidados)" `treatmentFlow.saved.sendAftercare` opens the Message sheet with the aftercare suggestion.
- Bottom bar:
  - "Done (Concluir)" `treatmentFlow.saved.doneButton` closes the flow.
  - "Open record (Abrir registro)" `treatmentFlow.saved.historyButton` pushes Visit details inside the flow.
  - "Book return visit (Agendar retorno)" `treatmentFlow.next.bookButton` opens New appointment at the suggested date with the same service.
- Files: `BelloHub/Screens/Treatment/Steps/SavedStepView.swift`, `BelloHub/Screens/Treatment/Steps/SavedFollowUpCards.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Booking.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+FollowUp.swift`, `BelloHub/Screens/Treatment/Support/BookingCompletion.swift`.

### Close dialog: "Keep this draft?" (Manter este rascunho?)
- Entry: Close on the form, Cancel on Review, or Done when locked, after a save that worked on a stored draft. Anchored on the tapped button.
- Message: "It's saved. Finish it later from the client's record or Home."
- Buttons:
  - "Keep draft (Manter rascunho)" `treatmentFlow.keepButton` closes and shows toast W38 "Draft kept".
  - "Delete draft (Excluir rascunho)", destructive, `treatmentFlow.discardButton`. It deletes the draft and its photos, closes, and shows toast W39 "Draft deleted" with no Undo. If the delete fails, the failure notice shows instead.
  - "Keep writing (Continuar escrevendo)", cancel, `treatmentFlow.stayButton`.
- An empty form or a finalized record that saved closes at once.
- Files: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`, `BelloHub/Screens/Treatment/Support/TreatmentCloseRule.swift`, `BelloHub/Screens/Treatment/Support/TreatmentToast.swift`.

### Close dialog: "Your last change is not saved" (A última alteração não foi salva)
- Entry: closing when the last save failed, for example a finalized record with a required field cleared.
- Message: "If you close now, this change is lost."
- Buttons:
  - "Try again" `treatmentFlow.unsaved.retryButton` saves; on success it continues to the normal close, otherwise the form stays open with the marks showing.
  - "Close without this change", destructive, `treatmentFlow.unsaved.discardButton`.
  - "Keep writing", cancel, `treatmentFlow.unsaved.stayButton`.
- Files: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`, `BelloHub/Screens/Treatment/Support/TreatmentCloseRule.swift`.

### Visit details inside the flow
- Entry: "Open visit details" on the locked notice, or "Open record" on Saved. Both push `.record`, which is `VisitDetailView(recordID:)`.
- File: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`; the screen itself is `BelloHub/Screens/Records/Visit/VisitDetailContentView.swift`.

### Toasts raised by the flow (pt-BR)
- W38 Draft kept (Rascunho mantido)
- W39 Draft deleted (Rascunho excluído)
- W41 Photo saved (Foto salva)
- W42 Photo added (Foto adicionada)
- W44 Photo updated
- W45 Photo deleted (Foto excluída), with **Undo**, then Photo restored (Foto restaurada) or Couldn't restore the photo
- W46 Saved for next time (Salvo para a próxima vez) / Couldn't save it for next time
- Option deleted (Opção excluída) / A field with choices needs at least two
- W47 Saved · couldn't add it to the plan, with **Try again**
- W48 Marked completed
- W49 Reminder set for tomorrow (Lembrete criado para amanhã)
- Files: `BelloHub/Screens/Treatment/Support/TreatmentToast.swift`, `BelloHub/Screens/Records/Support/RecordToast.swift`, `BelloHub/Screens/Shared/Agenda/Support/AgendaToast.swift`.