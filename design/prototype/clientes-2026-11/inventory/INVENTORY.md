# Client flows: inventory and screenshots (CAP-1)

What the app does today on every screen about the client, in the order a professional meets them, so a prototype can be checked against reality. Each screen lists its entry points, every control and state, the source files, and the screenshots that show it.

- **Screenshots:** 170 PNGs next to this file, named `tour-<area>-<NN>-<screen>.png`. NN is the order of the walk. pt-BR, dark theme, on the simulator `scripts/test.sh` boots; `-light` marks the light shot of each area's main screen. `-scrollN` is the same screen scrolled down N times.
- **Areas:**
  1. `record` is the client record and Health.
  2. `treatment` is Registrar atendimento.
  3. `visit` is the visit details and record history.
  4. `more` is Mais › Clientes.
- **Source of the shots:** `BelloHubUITests/ClientFlowsTourUITests*.swift` on branch `flow/w5-tour`, in the Audit plan only. Re-run with `scripts/test.sh only BelloHubUITests/ClientFlowsTourUITests`, then `xcrun xcresulttool export attachments` on the bundle.
- **Seeds:**
  - Ana Costa, from `-uiSeed clientWithHealth -uiRecords`. She has a locked visit 2 days old, a draft, a pending booking and an incident.
  - `-uiSeed onboarded` (an esthetician with services), for Home and Mais.
  - `-uiSeed appointments -uiRoute appointments`, for the Agenda.
  - Scripted camera and voice.
- **Record shots 23-46** come from the first run, renumbered: menu, edit client, book, new plan, send health form, reaction, export, Health, patch test, consent. The second run's record walk stopped in its new photos step before reaching them.
- **Paths** are relative to the repo root.

## Shot index

- **record:** `tour-record-01-hero-light` · `tour-record-02-hero` · `tour-record-03-history-scroll1` · `tour-record-04-history-scroll2` · `tour-record-05-history-scroll3` · `tour-record-06-section-history` · `tour-record-07-section-history-scroll1` · `tour-record-08-section-history-scroll2` · `tour-record-09-section-photos` · `tour-record-10-section-photos-scroll1` · `tour-record-11-section-photos-scroll2` · `tour-record-12-section-information` · `tour-record-13-section-information-scroll1` · `tour-record-14-section-information-scroll2` · `tour-record-15-section-documents` · `tour-record-16-section-documents-scroll1` · `tour-record-17-section-documents-scroll2` · `tour-record-18-knowledge-editor` · `tour-record-19-knowledge-editor-scroll1` · `tour-record-20-knowledge-editor-scroll2` · `tour-record-21-knowledge-add` · `tour-record-22-knowledge-pick` · `tour-record-23-menu` · `tour-record-24-edit-client` · `tour-record-25-edit-client-scroll1` · `tour-record-26-book` · `tour-record-27-book-scroll1` · `tour-record-28-new-plan` · `tour-record-29-new-plan-scroll1` · `tour-record-30-send-health-form` · `tour-record-31-send-health-form-scroll1` · `tour-record-32-incident` · `tour-record-33-incident-scroll1` · `tour-record-34-export-record` · `tour-record-35-export-record-scroll1` · `tour-record-36-export-record-professional` · `tour-record-37-export-record-ready` · `tour-record-38-health-light` · `tour-record-39-health` · `tour-record-40-health-scroll1` · `tour-record-41-health-scroll2` · `tour-record-42-patch-test-sheet` · `tour-record-43-patch-test-result` · `tour-record-44-patch-test-sheet-scroll1` · `tour-record-45-consent-sheet` · `tour-record-46-consent-sheet-scroll1`
- **treatment:** `tour-treatment-01-record-register-entry-light` · `tour-treatment-02-record-register-entry` · `tour-treatment-03-form-from-record` · `tour-treatment-04-home-quick-actions` · `tour-treatment-05-home-client-picker` · `tour-treatment-06-form-from-home` · `tour-treatment-07-agenda-appointment-1` · `tour-treatment-08-agenda-appointment-1-actions` · `tour-treatment-09-agenda-appointment-2` · `tour-treatment-10-agenda-appointment-2-actions` · `tour-treatment-11-form-from-agenda` · `tour-treatment-12-before-you-start` · `tour-treatment-13-before-you-start-lower` · `tour-treatment-14-form-from-before-you-start` · `tour-treatment-15-form-top-light` · `tour-treatment-16-form-top` · `tour-treatment-17-form-scroll1` · `tour-treatment-18-form-scroll2` · `tour-treatment-19-form-scroll3` · `tour-treatment-20-form-empty-error` · `tour-treatment-21-add-option-sheet` · `tour-treatment-22-add-option-typed-new` · `tour-treatment-23-option-selected` · `tour-treatment-24-option-long-press` · `tour-treatment-25-service-list` · `tour-treatment-26-service-changed` · `tour-treatment-27-visit-date` · `tour-treatment-28-close-dialog` · `tour-treatment-29-camera` · `tour-treatment-30-camera-flash` · `tour-treatment-31-camera-review` · `tour-treatment-32-camera-visibility` · `tour-treatment-33-saved` · `tour-treatment-34-saved-scroll1` · `tour-treatment-35-saved-scroll2` · `tour-treatment-36-saved-book-next` · `tour-treatment-37-saved-open-record` · `tour-treatment-38-voice-form` · `tour-treatment-39-voice-listening` · `tour-treatment-40-voice-organizing` · `tour-treatment-41-voice-review` · `tour-treatment-42-voice-review-scroll1` · `tour-treatment-43-voice-review-scroll2` · `tour-treatment-44-voice-review-edit-card` · `tour-treatment-45-voice-review-all-kept` · `tour-treatment-46-voice-back-in-form` · `tour-treatment-47-reuse-previous-sheet` · `tour-treatment-48-form-reused` · `tour-treatment-49-draft-visit-detail` · `tour-treatment-50-draft-resumed` · `tour-treatment-51-record-pending-booking` · `tour-treatment-52-form-for-booking` · `tour-treatment-53-saved-booking` · `tour-treatment-54-saved-booking-scroll1`
- **visit:** `tour-visit-01-detail-locked-light` · `tour-visit-02-detail-locked` · `tour-visit-03-detail-locked-scroll1` · `tour-visit-04-detail-locked-scroll2` · `tour-visit-05-detail-locked-scroll3` · `tour-visit-06-detail-change-history` · `tour-visit-07-detail-open` · `tour-visit-08-detail-open-scroll1` · `tour-visit-09-detail-open-scroll2` · `tour-visit-10-photo-viewer` · `tour-visit-11-photo-compare` · `tour-visit-12-add-photo` · `tour-visit-13-detail-menu` · `tour-visit-14-visit-day-sheet` · `tour-visit-15-detail-report-incident` · `tour-visit-16-correction-after-24h` · `tour-visit-17-correction-after-24h-lower` · `tour-visit-18-record-history` · `tour-visit-19-record-history-scroll1` · `tour-visit-20-record-history-scroll2` · `tour-visit-21-history-correction` · `tour-visit-22-history-correction-no-reason`
- **more:** `tour-more-01-more-list-light` · `tour-more-02-more-list-clients-light` · `tour-more-03-record-fields-light` · `tour-more-04-record-fields` · `tour-more-05-record-fields-scroll1` · `tour-more-06-record-fields-scroll2` · `tour-more-07-record-fields-scroll3` · `tour-more-08-record-fields-scroll4` · `tour-more-09-field-editor-new` · `tour-more-10-field-editor-kind-menu` · `tour-more-11-field-editor-filled` · `tour-more-12-record-fields-after-add` · `tour-more-13-field-editor-existing` · `tour-more-14-field-delete-dialog` · `tour-more-15-custom-field-swipe` · `tour-more-16-field-answers-sheet` · `tour-more-17-field-answers-edit` · `tour-more-18-field-services-sheet` · `tour-more-19-forms-light` · `tour-more-20-forms` · `tour-more-21-forms-scroll1` · `tour-more-22-forms-scroll2` · `tour-more-23-forms-scroll3` · `tour-more-24-forms-months-menu` · `tour-more-25-forms-changed` · `tour-more-26-personalization-light` · `tour-more-27-personalization` · `tour-more-28-personalization-scroll1` · `tour-more-29-personalization-scroll2` · `tour-more-30-personalization-context` · `tour-more-31-personalization-add-option` · `tour-more-32-tags-light` · `tour-more-33-tags` · `tour-more-34-tag-editor-new` · `tour-more-35-tag-editor-filled` · `tour-more-36-tags-after-add` · `tour-more-37-tag-editor-existing` · `tour-more-38-tag-delete-dialog` · `tour-more-39-tag-row-swipe` · `tour-more-40-tags-edit-mode` · `tour-more-41-import-sources-light` · `tour-more-42-import-sources` · `tour-more-43-import-contacts-choose` · `tour-more-44-import-trial-menu` · `tour-more-45-import-spreadsheet-mapping` · `tour-more-46-import-spreadsheet-mapping-scroll1` · `tour-more-47-import-spreadsheet-choose` · `tour-more-48-import-spreadsheet-result`

## 1. Client record (Clientes › cliente)

### Client record (Ficha da cliente)
- **Shots:** `tour-record-01-hero-light`, `tour-record-02-hero`, `tour-record-03-history-scroll1`, `tour-record-04-history-scroll2`, `tour-record-05-history-scroll3`
Files: `BelloHub/Screens/Clients/Profile/ClientProfileView.swift`, `BelloHub/Screens/Clients/Profile/ClientProfileViewModel.swift`, `BelloHub/Screens/Clients/Support/ClientRecordNextStep.swift`
- **Entry points:** a client row in the Clients list (`ClientsRoute.profile`), a new client just saved, "Open existing profile" from the duplicate notice, a notification (client or incident), the Agenda's client record (`BelloHub/Screens/Shared/ClientRecord/ClientRecordScreen.swift`), Main navigation `openClientEdit` (which opens the record with Edit on top of it).
- **Nav bar:** inline title, no text title. The trailing ⋯ actions menu shows only once the record has loaded.
- **Pull to refresh:** reloads the record.
- **States:**
  - Loading: three skeleton blocks (hero, button, card) `clientProfile.loading`, read aloud as "Loading" / "Carregando".
  - Error: empty state "Couldn't load this profile" / "Não foi possível carregar este perfil", message "Unlock your iPhone and try again.", button "Try again" / "Tentar de novo" `clientProfile.retryButton`. Container `clientProfile.error`.
  - Missing (client deleted or merged): "This profile is no longer here" / "Este perfil não está mais aqui", "It may have been merged into another profile.", button "Go back" / "Voltar" `clientProfile.missing.backButton`. Container `clientProfile.missing`.
  - Loaded: scroll view `clientProfile.overview`.
- **Order on the loaded screen:** Hero, Important note card (only when there is something), Next step buttons, Plans section (only when she has plans), Section picker, then the selected section.
- **Call failed alert:** "Couldn't place the call" / "Não foi possível fazer a ligação", "This iPhone can't start a phone call right now.", one button "Close" / "Fechar".
- **Covers opened from here:** Photo compare sheet (`PhotoCompareSheet`, from Photos › Compare) and the full-screen Photo viewer (`PhotoViewerView`, from a photo tile).

### Hero card
- **Shots:** `tour-record-01-hero-light`, `tour-record-02-hero`
File: `BelloHub/Screens/Clients/Profile/ClientProfileHero.swift`
- **Avatar (100 pt)** `clientProfile.photoMenu`, spoken as "Add photo" / "Adicionar foto" or "Change photo" / "Trocar foto". Tapping it opens a menu (`BelloHub/Screens/Shared/Avatar/EditablePhotoAvatar.swift`, `BelloHub/Screens/Shared/Avatar/AvatarPhotoMenuItems.swift`):
  - "View photo" / "Ver foto" `clientProfile.photoMenu.view` (only with a photo): opens a full-screen viewer with a zoom transition.
  - "Crop photo" / "Reenquadrar" `clientProfile.photoMenu.adjust` (only with a photo).
  - "Choose from library" / "Escolher da galeria" `clientProfile.photoMenu.library`.
  - "Take photo" / "Tirar foto" `clientProfile.photoMenu.camera` (only when a camera is available).
  - "Remove photo" / "Remover foto" `clientProfile.photoMenu.remove`, destructive (only with a photo).
  - Disabled state: while a photo saves, the menu is disabled and a spinner covers the circle.
- **Name** `clientProfile.name` (a header).
- **Contact line:** phone · e-mail `clientProfile.contact`. Hidden when she has neither.
- **Chips (flow layout):**
  - Tag chips: a rose dot, label only.
  - "Cancels often" / "Cancela muito": label only.
  - "N no-shows" / "N faltas sem aviso" `clientProfile.chip.noShows`: a link with a chevron to the no-show history (`AgendaRoute.noShowHistory`).
  - "Online booking stopped" / "Agendamento online pausado" `clientProfile.chip.bookingStopped`: a button with a chevron that opens Edit client.
  - "Archived" / "Em arquivo" `clientProfile.chip.archived`: a button with a chevron that opens Edit client.
- **Action buttons (round icon over a label):**
  - "Message" / "Mensagem" `clientProfile.messageButton`: always shown once loaded. Opens the general client message sheet (`AgendaSheet.clientMessage(.general)`).
  - "Call" / "Ligar" `clientProfile.callButton`: only when the phone number gives a valid tel: URL. If the call fails, the call-failed alert opens.
  - "Edit" / "Editar" `clientProfile.editAction`: opens Edit client.
- **Large text:** at the accessibility sizes, the avatar stacks above the name.

### Important note card (Importante saber)
- **Shots:** none (see "Gaps" at the end)
File: `BelloHub/Screens/Clients/Profile/ImportantNoteCard.swift`
- **Shown when:** there is an important note, an allergy or a sensitivity. Rose wash, alert icon, title "Important to know" / "Importante saber".
- **Lines:**
  - "Allergies: …" / "Alergias: …"
  - "Sensitive: …" / "Sensibilidades: …"
  - The note text itself.
- **Behaviour:** read-only, one combined VoiceOver element `clientProfile.important`.

### Next step buttons
- **Shots:** `tour-record-01-hero-light`, `tour-record-02-hero`
File: `BelloHub/Screens/Clients/Profile/ClientProfileView.swift` (container `clientRecord.nextStep`)
- **Rules:**
  - A booking today: primary "Register visit" / "Registrar atendimento" `clientRecord.registerButton`, nothing else.
  - A future booking: primary "Message about next visit" / "Mensagem sobre o próximo atendimento" `clientRecord.next.messageButton` (opens the appointment message sheet). Secondary "Register visit".
  - No booking: primary "Book next visit" / "Agendar próximo atendimento" `clientRecord.next.bookButton` (opens the New appointment sheet). Secondary "Register visit".
  - No booking, never seen, a booking link set up, client not archived: also a tertiary "Send your booking link" / "Enviar link de agendamento" `clientRecord.next.sendLinkButton` (opens the client message sheet with the booking link).
- **Register visit:** opens the visit flow full screen (`TreatmentFlowRequest`, a walk-in).

### Plans section
- **Shots:** none (see "Gaps" at the end)
Files: `BelloHub/Screens/Clients/Profile/ClientPlansSection.swift`, `BelloHub/Screens/Clients/Profile/SessionPlanCard.swift`
- **Shown when:** she has at least one plan. Container `clientProfile.plans`.
- **Current plan card (sage):** `clientProfile.plan.<uuid>`, hint "Opens the plan" / "Abre o plano".
  - Title, then "Session 3 of 6 · every 4 weeks" / "Sessão 3 de 6 · a cada …".
  - When every session is done: "All N sessions done" / "Todas as N sessões feitas".
  - Tap: opens the Session plan screen (`ClientsRoute.sessionPlan`).
- **"Past plans (N)" / "Planos anteriores (N)":** disclosure group `clientProfile.plans.past`, collapsed by default.
  - Rows `clientProfile.pastPlan.<uuid>`: title, then "Finished · 4 of 6 done" / "… · 4 de 6 feitas", with a chevron. Tap opens the plan.

### Section picker (History / Photos / Info / Documents)
- **Shots:** `tour-record-06-section-history`, `tour-record-07-section-history-scroll1`, `tour-record-08-section-history-scroll2`, `tour-record-09-section-photos`, `tour-record-10-section-photos-scroll1`, `tour-record-11-section-photos-scroll2`, `tour-record-12-section-information`, `tour-record-13-section-information-scroll1`, `tour-record-14-section-information-scroll2`, `tour-record-15-section-documents`, `tour-record-16-section-documents-scroll1`, `tour-record-17-section-documents-scroll2`
File: `BelloHub/Screens/Clients/Profile/ClientRecordSectionPicker.swift`
- **Control:** segmented control `clientRecord.sections`.
  - Segments: "History" / "Histórico", "Photos" / "Fotos", "Info" / "Informações", "Documents" / "Documentos".
  - History is selected by default.
- **Fallback:** when the words don't fit, or at the accessibility sizes, it becomes a menu row titled "Section" / "Seção" (`clientRecord.sections.menu`).

### History section (Histórico)
- **Shots:** `tour-record-03-history-scroll1`, `tour-record-04-history-scroll2`, `tour-record-05-history-scroll3`, `tour-record-06-section-history`, `tour-record-07-section-history-scroll1`, `tour-record-08-section-history-scroll2`
Files: `BelloHub/Screens/Clients/Profile/History/ClientHistorySection.swift`, `BelloHub/Screens/Clients/Profile/History/TimelineBookingRow.swift`, `BelloHub/Screens/Clients/Profile/History/UnlinkedPhotosCard.swift`, `BelloHub/Screens/Clients/Profile/History/ClientCheckinsCard.swift`, `BelloHub/Screens/Shared/ClientRecord/VisitTimelineCard.swift`, `BelloHub/Screens/Records/Components/IncidentRow.swift`
- **Container:** `clientRecord.history`, with a VoiceOver rotor "History" that lists the timeline lines.
- **Empty state** (no entries, no unlinked photos, no check-ins): "No visits yet" / "Nenhum atendimento ainda", "Visits you register show here, with their photos." `clientRecord.history.empty`.
- **"Last visit" / "Último atendimento" header,** then a highlighted visit card `clientRecord.visit.<uuid>`:
  - Date label, visit state chip, service, summary (2 lines).
  - Draft with nothing written: "Draft started, nothing written yet." / "Rascunho iniciado, nada escrito ainda."
  - Photo strip, and "N reactions logged" / "N reações anotadas" in coral.
  - Tap: opens visit details (`RecordRoute.visit`).
- **Unlinked photos card** `clientRecord.unlinked`:
  - "N photos without a visit" / "N fotos sem atendimento", then "Saved before their visit was recorded. Place each one in its visit."
  - Thumbnail strip.
  - Button "Organize photos" / "Organizar fotos" `clientRecord.unlinked.organize`: opens the organize-photos record sheet.
- **"Earlier" / "Anteriores" header,** then a lazy list of lines:
  - Visit card (as above, normal weight) `clientRecord.visit.<uuid>`.
  - Pending record row (amber) `clientRecord.booking.<uuid>`: "date · service", then "Record pending" / "Registro pendente". Button "Fill in" / "Preencher" `clientRecord.pending.fill.<uuid>` opens the visit flow for that appointment.
  - Not-held row (neutral) `clientRecord.booking.<uuid>`: "No-show" / "Falta" or "Canceled booking" / "Reserva cancelada". No action.
  - Incident row `recordHistory.incident.<uuid>`: date and time, severity chip, symptoms, area · action taken, and a "follow-up pending" chip when one is due. Tap opens the incident detail record sheet.
- **"Check-ins" card** `clientRecord.history.checkins`: rows `clientRecord.history.checkin.<uuid>` with date, feeling and the quoted note. Read-only.

### Photos section (Fotos)
- **Shots:** `tour-record-09-section-photos`, `tour-record-10-section-photos-scroll1`, `tour-record-11-section-photos-scroll2`
File: `BelloHub/Screens/Clients/Profile/Photos/ClientPhotosSection.swift` (container `clientRecord.photos`)
- **Empty state:** "No photos yet" / "Nenhuma foto ainda", "Photos you take at visits show here, private to you." `clientRecord.photos.empty`.
- **Filter chips** (horizontal scroll) `clientRecord.photos.filters`:
  - "All" / "Todas" `clientRecord.photos.filter.all`
  - "Before" / "Antes" `clientRecord.photos.filter.before`
  - "After" / "Depois" `clientRecord.photos.filter.after`
  - "Progress" / "Evolução" `clientRecord.photos.filter.progress`
- **Filter with no match:** "No photos of this kind." / "Nenhuma foto deste tipo."
- **Compare mode:**
  - Button "Compare" / "Comparar" `clientRecord.photos.compare` (secondary, trailing) turns compare mode on.
  - In compare mode: hint "Pick two photos (N of 2)" / "Escolha duas fotos (N de 2)" and a "Cancel" link `clientRecord.photos.compareCancel`.
  - Tapping a tile marks or unmarks it (selection border). The second pick opens the Photo compare sheet, older photo first, and compare mode turns off.
- **Groups:**
  - Visit group header button "date · service" with a chevron: opens the visit.
  - Group with no visit: "Without a visit" / "Sem atendimento" (label only).
- **Photo tile** (adaptive grid) `clientRecord.photos.photo.<uuid>`:
  - Kind badge on the tile. VoiceOver label "kind, date".
  - Tap (outside compare mode): opens the full-screen viewer over the photos shown.

### Info section (Informações)
- **Shots:** `tour-record-12-section-information`, `tour-record-13-section-information-scroll1`, `tour-record-14-section-information-scroll2`
Files: `BelloHub/Screens/Clients/Profile/Info/ClientInfoSection.swift`, `BelloHub/Screens/Clients/Profile/VisitTile.swift`, `BelloHub/Screens/Clients/Profile/KnowledgeSummaryCard.swift`, `BelloHub/Screens/Clients/Profile/HabitsCard.swift` (container `clientRecord.info`)
- **"Details" / "Dados" header**, action "Edit" / "Editar" `clientRecord.info.editDetails`: opens Edit client.
- **Details card** `clientRecord.info.detailsCard`. Each value is selectable text `clientRecord.info.value`:
  - Phone / Telefone (optional)
  - Email / E-mail (optional)
  - Birthday / Aniversário (optional)
  - "Client since" / "Cliente desde"
- **"Next" / "Próximo agendamento" header**, action "Book" / "Agendar" `clientRecord.info.book`: opens the New appointment sheet.
- **Next tile** `clientProfile.next`:
  - Service, then the day and time (Today / Tomorrow / date), then a chip: "Confirmed" / "Confirmado" or "Booked" / "Agendado".
  - Tap: opens the appointment (`AgendaRoute.appointment`).
  - Empty: "Nothing booked" / "Nada agendado" (label only).
- **"What you remember" / "O que você lembra" header**, action "Edit" / "Editar" `clientProfile.knowledgeEditButton`: opens the Knowledge editor.
- **Knowledge summary card** `clientProfile.knowledge`:
  - One block per list that has entries (Allergies, Sensitivities, Preferences, Recurring requests), each entry a chip. Allergy and sensitivity chips are rose.
  - Empty: "Nothing noted yet. Add what you want to remember." / "Nada anotado ainda. Adicione o que você quer lembrar."
- **"Habits" / "Hábitos" header**, with a lock label "Only you" / "Só você".
- **Habits card** `clientProfile.habits`:
  - Visits / Visitas
  - Canceled / Cancelamentos
  - No-shows / Faltas sem aviso: when above 0, a link with a chevron to the no-show history `clientProfile.habits.noShowsLink`.
  - Late cancellations / Cancelamentos tardios
  - Comes back / Retorna "Every ~N weeks" (optional)
  - Usually books / Costuma agendar (optional)
  - Most booked / Mais agendado (optional)
  - Found you via / Origem

### Documents section (Documentos)
- **Shots:** `tour-record-15-section-documents`, `tour-record-16-section-documents-scroll1`, `tour-record-17-section-documents-scroll2`
File: `BelloHub/Screens/Clients/Profile/Documents/ClientDocumentsSection.swift` (container `clientRecord.documents`)
- **"Your documentation" / "Sua documentação":**
  - Consent rows `clientRecord.documents.consent.<uuid>`, as in the consent row below. Tap opens Health and consents.
  - Empty: "No consent or document noted yet."
  - Lock footnote: "Only you see these notes and attachments."
- **"Sent by the client" / "Enviados pelo cliente":**
  - Health form rows `clientRecord.documents.form.<uuid>`: "Health form" / "Ficha de saúde", then "date · Sent by the client" or "date · Filled in by you", with a chip "Signed" / "Assinado" or "Not signed" / "Não assinado" and a chevron.
  - Tap: opens Health and consents on that form's answers (`ClientsRoute.health(formID:)`).
  - Empty: "No health form yet."
- **"Sharing" / "Compartilhamento" card** `clientRecord.documents.sharingCard`:
  - "Photos the client can see: N" and "Private photos: N".
  - Then either the photo consent is signed ("you can share photos you choose…") or there is none ("every photo stays private").
- **"Portfolio use" / "Uso em portfólio" card** `clientRecord.documents.portfolioCard`: "Photos marked for portfolio: N", plus a note.
- **Button "Manage health and consents" / "Gerenciar saúde e consentimentos"** `clientRecord.documents.manage`: opens Health and consents.

### ⋯ Actions menu (Ações)
- **Shots:** `tour-record-23-menu`
File: `BelloHub/Screens/Clients/Profile/ClientProfileView.swift`
- **Toolbar button** `clientRecord.menu`, spoken as "Actions" / "Ações". Items:
  - "Edit details" / "Editar dados" `clientRecord.menu.edit`: opens Edit client.
  - "New appointment" / "Novo agendamento" `clientRecord.menu.book`: opens the New appointment sheet.
  - "New treatment plan" / "Novo plano de tratamento" `clientRecord.menu.newPlan`: opens the Session plan screen with no plan.
  - "Send health form" / "Enviar ficha de saúde" `clientRecord.menu.sendHealthForm`: opens the client message sheet with the health form.
  - "Log a reaction" / "Anotar uma reação" `clientRecord.menu.incident`: opens the incident record sheet.
  - "Export record" / "Exportar ficha" `clientRecord.menu.export`: opens the export record sheet.

### Edit client (Editar cliente)
- **Shots:** `tour-record-24-edit-client`, `tour-record-25-edit-client-scroll1`
Files: `BelloHub/Screens/Clients/Form/ClientEditView.swift`, plus the pieces it uses: `BelloHub/Screens/Clients/Form/ClientFormFields.swift`, `BelloHub/Screens/Clients/Form/BirthdayField.swift`, `BelloHub/Screens/Clients/Form/ClientEditBookingSection.swift`, `BelloHub/Screens/Clients/Form/ClientDeleteDataRow.swift`
- **Entry points:**
  - The hero's "Edit".
  - The ⋯ menu's "Edit details".
  - Info › Details › "Edit".
  - The "Online booking stopped" and "Archived" chips.
  - `openClientEdit` from Main navigation.
- **Title:** "Edit {client term}" / "Editar %@". The tab bar and the back button are hidden.
- **Toolbar:**
  - Cancel (system ✕) `clientEdit.cancelButton`. With changes, it asks first (see the shared Discard dialog), with the Discard button `clientEdit.discardButton`.
  - Save (system ✓) `clientEdit.saveButton`. Disabled until something changes, and while it saves or loads.
- **States:**
  - Loading: 3 skeletons `clientEdit.loading`.
  - Error: "Couldn't load this profile" with "Try again" `clientEdit.retryButton`. Container `clientEdit.error`.
  - Missing: `clientEdit.missing`.
  - Save failed alert: "Something went wrong" / "Algo deu errado", button "Close".
- **Form** (`clientEdit.form`):
  - **Avatar (80 pt)** `clientEdit.photo`: the same photo menu as the hero (`clientEdit.photo.view/.adjust/.library/.camera/.remove`).
  - **Name / Nome** `clientEdit.nameField`, prompt "Full name". Error "Add a name." / "Informe um nome."
  - **WhatsApp** `clientEdit.phoneField`, prompt "Mobile number". Errors:
    - "WhatsApp number is required."
    - "That number is too short."
    - "Check the phone number and try again."
  - **Confirm WhatsApp** `clientEdit.confirmPhoneField`. Error "WhatsApp numbers do not match."
  - **Duplicate notice** `clientEdit.duplicateNotice`:
    - Warning "This number is already saved" / "Este número já está salvo", "It's on another profile, so nothing was saved."
    - Button "Open existing profile" / "Abrir o perfil existente" `clientEdit.openExistingButton`.
  - **Email / E-mail** `clientEdit.emailField`, prompt "Optional". Error "Check the email address."
  - **Confirm email** `clientEdit.confirmEmailField`. Error "Email addresses do not match."
  - **Birthday / Aniversário:**
    - "Clear" / "Limpar" link `clientEdit.birthdayClearButton` (only once something is set).
    - Three menus that look like fields, each with a "none" choice:
      - Day / Dia `clientEdit.birthdayDay` (1–31)
      - Month / Mês `clientEdit.birthdayMonth`
      - Year / Ano `clientEdit.birthdayYear`
    - Error `clientEdit.birthdayError`, one of:
      - "Choose both a day and a month."
      - "That date does not exist."
      - "Check the year."
    - The menus stack vertically when they don't fit side by side.
  - **Tags row** (see below).
  - **"Online booking" / "Agendamento online" section:**
    - Toggle "Stop online booking for {name}" / "Pausar o agendamento online de %@" `clientEdit.stopBookingToggle`, subtitle "You can still book appointments yourself."
    - While it is on: field "Reason (only you see it)" `clientEdit.stopReasonField`, prompt "Write a note", plus a page note ("Your booking page asks them to message you…").
    - Status note `clientEdit.onlineBookingStatus`, one of:
      - Waiting: "Not on your booking page yet…"
      - No phone: "Without a phone number, this applies in the app only."
      - Failed: error notice with "Try again" (with no saved phone it shows the needs-phone toast).
    - Toggle "Reminders and follow-ups" / "Lembretes e retornos" `clientEdit.remindersToggle`, subtitle "Turn off if this person doesn't want messages."
  - **Action rows:**
    - "Archive {term}" / "Arquivar %@" `clientEdit.archiveRow` (peach), "Hide from lists, keep the record". It opens a confirmation:
      - Title "Archive {name}?" / "Arquivar %@?", message "{name} leaves your lists and booking suggestions…".
      - Buttons "Archive" / "Arquivar" `clientEdit.archiveConfirmButton` and "Cancel".
      - Archiving goes back to the Clients list.
    - Or, when the client is archived: "Restore {term}" / "Restaurar %@" `clientEdit.restoreRow` (sage), "Bring back to your lists". No question.
    - "Merge with a duplicate" / "Mesclar com uma duplicata" `clientEdit.mergeRow`, "Combine two profiles into one". Opens the Merge profiles sheet: title "Merge profiles", Cancel `clientMerge.cancelButton`, search "Search profiles", rows `clientMerge.row.<uuid>`, confirm "Merge profiles" `clientMerge.confirmButton`, plus empty, loading and error states (`BelloHub/Screens/Clients/Form/ClientMergeSheet.swift`).
    - "Export data" / "Exportar dados" `clientEdit.exportDataRow`, "A PDF of the record when a copy is asked for". Opens the export record sheet.
    - "Delete data" / "Excluir dados" `clientEdit.deleteDataRow` (coral), "When a client asks to be forgotten". It shows a spinner while deleting, then asks:
      - Title "Delete the data of {name}?" / "Excluir os dados de %@?".
      - Message: the upcoming appointments (count and next one) or "couldn't be checked", plus "Visits, records, photos… cannot be undone."
      - Buttons "Delete data" `clientEdit.deleteDataConfirmButton` (destructive) and "Cancel".
      - Failure alert: "The data could not be deleted. Try again." / "Nothing was deleted…", button "Close".
      - Success: a toast, then back to the Clients root.
- **After save or restore:** goes back to the record.

### Tags row and tag list (Etiquetas)
- **Shots:** none (see "Gaps" at the end)
Files: `BelloHub/Screens/Clients/Form/ClientTagPicker.swift`, `BelloHub/Screens/Clients/Form/ClientTagList.swift`
- **Row:** "Tags" / "Etiquetas" `clientEdit.tagsRow`, a card that pushes the list.
  - Value: the chosen tag names, or "N tags" / "N etiquetas", or "None" / "Nenhum".
- **Pushed list "Tags":**
  - Multiple choice, with check marks. "Done" / "OK" `clientEdit.tag.doneButton`.
  - First row "New tag" / "Nova etiqueta" `clientEdit.tag.newButton`.
  - Rows `clientEdit.tag.<index>`. The list container is `clientEdit.tag.list`.
  - Search shows once the list is long.
  - Swipe and long press on a row: "Edit" / "Editar" `clientEdit.tag.<index>.editAction` (opens the tag editor sheet) and "Delete" / "Excluir" `clientEdit.tag.<index>.deleteAction` (a tag-deletion question with how many people would lose the tag).
  - Empty: "No tags yet" / "Nenhuma etiqueta ainda", "Labels like VIP…", button "New tag" `clientEdit.tag.empty.newButton`.
- **New tag alert:** "New tag" / "Nova etiqueta".
  - Field "Tag name" `clientEdit.tag.nameField`.
  - Buttons "Add" / "Adicionar" `clientEdit.tag.addButton` and "Cancel".

### Knowledge editor (What you remember / O que você lembra)
- **Shots:** `tour-record-18-knowledge-editor`, `tour-record-19-knowledge-editor-scroll1`, `tour-record-20-knowledge-editor-scroll2`
Files: `BelloHub/Screens/Clients/Knowledge/ClientKnowledgeView.swift`, `BelloHub/Screens/Clients/Knowledge/ClientKnowledgeViewModel.swift`
- **Entry point:** Info › "What you remember" › "Edit" (`clientProfile.knowledgeEditButton`).
- **Title:** "What you remember". The tab bar and the back button are hidden.
- **Toolbar:**
  - Cancel (✕) `clientKnowledge.cancelButton`. With changes, it asks first (Discard `clientKnowledge.discardButton`).
  - Done (✓) `clientKnowledge.doneButton`. Disabled until loaded and while saving.
  - Done adds any half-typed entries, saves, shows a "Saved" / "Salvo" toast and goes back.
- **States:**
  - Loading spinner `clientKnowledge.loading`.
  - Error: "Couldn't load this profile" with "Try again" `clientKnowledge.retryButton`. Container `clientKnowledge.error`.
  - Missing: `clientKnowledge.missing`.
  - Save failed alert: "Something went wrong", message "Couldn't save your changes. Check your iPhone's storage…", button "Close".
- **List** `clientKnowledge.lists`, inset grouped, always in edit mode (delete and reorder handles always visible):
  - Intro: "About {first name}, in your own words." / "Sobre %@, com suas próprias palavras."
  - **"Important to know" / "Importante saber":** multi-line field `clientKnowledge.noteField`, prompt "Anything to keep in mind before each visit".
  - **Four sections:** "Allergies" / "Alergias", "Sensitivities" / "Sensibilidades", "Preferences" / "Preferências", "Recurring requests" / "Pedidos frequentes". Each one has:
    - Entry rows: editable fields `clientKnowledge.entry.<section>.<index>`.
      - Trailing swipe "Remove" / "Remover".
      - Delete handle and drag reorder.
      - VoiceOver actions Move up / Move down.
    - Add row: field `clientKnowledge.addField.<section>`, prompt "Add something to remember". Return adds it.
      - Button "Add" / "Adicionar" `clientKnowledge.addButton.<section>`.
      - Duplicate error: "Already on the list." / "Já está na lista."
    - "From your list" / "Da sua lista" row `clientKnowledge.pick.<section>`: value shows the entries or "N entries", or "None". It pushes the choice list below.
  - Footers:
    - Allergies: "Flagged on the profile, before each appointment and in the export."
    - Recurring requests: "Shown to you before each appointment, never to {name}."

### Knowledge choice list ("From your list" pushed list)
- **Shots:** `tour-record-22-knowledge-pick`
Files: `BelloHub/Screens/Clients/Knowledge/KnowledgeChoiceList.swift`, `BelloHub/Screens/Shared/Choice/ChoiceListView.swift`
- **List:** titled with the section name.
  - Multiple choice, with check marks. "Done" `clientKnowledge.pick.<section>.doneButton`.
  - Rows `clientKnowledge.pick.<section>.<index>`: her saved words plus the client's own entries. Unticked words stay visible.
  - First row: "New allergy" / "Nova alergia", "New sensitivity" / "Nova sensibilidade", "New preference" / "Nova preferência" or "New request" / "Novo pedido" `clientKnowledge.pick.<section>.newButton`. It opens the Add option sheet.
  - Swipe and long press on saved words only: "Edit" `….editAction` (rename alert) and "Delete" `….deleteAction` (a delete question). A deleted word also leaves the client's list.
- **Rename alert** (`BelloHub/Screens/Personalization/Sheets/SavedOptionEditing.swift`): "Rename" / "Renomear".
  - Field `personalization.renameField`, message "Records already written keep the old words."
  - Buttons "Cancel" and "Save" / "Salvar" `personalization.renameSaveButton`.
- **Delete question:** "Delete" / "Excluir" `personalization.deleteConfirmButton`.
- **Error alert:** "Not saved" / "Não foi salvo", button "Close".

### Add option sheet (Adicionar)
- **Shots:** `tour-record-21-knowledge-add`
File: `BelloHub/Screens/Shared/Options/OptionAddSheet.swift`
- **Sheet:** medium or large detent, title "Add" / "Adicionar". The section name shows as a heading.
- **Toolbar:** Cancel `optionAdd.cancel` and Confirm `optionAdd.confirm` (disabled while the name is not valid).
- **Field** `optionAdd.field`, prompt "Type to search or create" / "Digite para buscar ou criar". Focused when the sheet opens.
- **Suggestion chips** `optionAdd.suggestion.<name>`: matching saved words. A tap uses the word as it is.
- **"Create “X”" / "Criar “X”" link** `optionAdd.create`: only for a new name.
- **"Keep it" / "Manter" segmented** `optionAdd.scope`: "Only this time" / "Só neste atendimento" or "Save to reuse" / "Salvar para reutilizar". Only for a new name, and only when saving is possible.
- **If "save for next time" fails:** toast "Couldn't save it for next time".

### Health and consents (Saúde e consentimentos)
- **Shots:** `tour-record-38-health-light`, `tour-record-39-health`, `tour-record-40-health-scroll1`, `tour-record-41-health-scroll2`
Files: `BelloHub/Screens/Health/ClientHealthView.swift`, `BelloHub/Screens/Health/ClientHealthContentView.swift`, `BelloHub/Screens/Health/ClientHealthViewModel.swift`
- **Entry points:**
  - Documents › "Manage health and consents".
  - Documents › a consent row.
  - Documents › a health form row (opens on that form).
  - Before you start › health link (`beforeYouStart.healthLink`).
  - Before you start or the appointment's pre-visit line, which opens straight into the consent or patch test sheet (`ClientHealthStart`).
  - Alerts › imported form card (`AgendaRoute.clientHealth`).
- **Title:** "Health and consents" / "Saúde e consentimentos". Pull to refresh.
- **Top note:** "Private. Only you can see this." / "Privado. Só você vê isto." `health.private`.
- **States:**
  - Loading: 3 skeletons `health.loading`.
  - Load error: warning "Could not load the health record. Try again.", button "Try again" / "Tentar de novo" `health.retryButton`.
  - Error after the screen had loaded: the same notice and button above the content, which stays.
- **Order:**
  1. Health forms card
  2. Review line
  3. Answers section (when there is a form with answers)
  4. Consents card
  5. Patch test card
- **Reload:** each sheet reloads the screen when it closes.

### Health forms card (Fichas de saúde)
- **Shots:** none (see "Gaps" at the end)
File: `BelloHub/Screens/Health/Cards/ConsentsCard.swift` (folder `.healthForms`)
- **Header:** "Health forms" / "Fichas de saúde", plus "N records" / "N registros" when there are any.
- **Rows** `health.forms.<uuid>`: see the consent row. Tap opens the consent record sheet in edit mode.
- **Empty** `health.forms.empty`: "No health form kept yet. Add a photo or file of the one you signed with the client."
- **"+ Add health form" / "Adicionar ficha de saúde"** `health.addFormButton`: opens the consent record sheet, new, kind Health form.
- **Footnote** `health.forms.footnote`: "Your own paper forms. The app has no health questions of its own…"

### Review line
- **Shots:** none (see "Gaps" at the end)
File: `BelloHub/Screens/Health/Components/HealthReviewLine.swift` (`health.review`)
- **Shown when:** a dated health form exists.
- **Content:** "Review every N months" / "Revisar a cada …", then one of:
  - "Up to date" / "Em dia" chip with "Next review on {date}".
  - "Review due" / "Revisão pendente" chip with "Was due on {date}".
  - "This form has no date."

### Health form answers (Respostas da ficha de saúde)
- **Shots:** none (see "Gaps" at the end)
Files: `BelloHub/Screens/Health/Cards/HealthHistoryCard.swift`, `BelloHub/Screens/Health/Rows/HealthAnswerRow.swift` (container `health.answers`)
- **Section header:** "Health form answers".
- **Form picker** (only with more than one form): menu row "Form" / "Ficha de saúde" `health.answers.picker`, one choice per form date (or "Undated" / "Sem data"), newest first.
- **Minor notice** `health.minorNotice`: "Filled in for someone under 18", "A parent or guardian answered…"
- **Answer rows** `health.answer.<key>`: question, then the answer.
  - Answers: Yes / No / None / "Not answered" (the last in grey).
  - Minor name row `health.minorName`: "Name of the young person".
- **Footer** `health.reportedBy`: "Reported by {name} · date" / "Respostas de …", or "Filled in by you · date". Read-only.

### Consents card (Consentimentos)
- **Shots:** `tour-record-40-health-scroll1`, `tour-record-41-health-scroll2`
Files: `BelloHub/Screens/Health/Cards/ConsentsCard.swift`, `BelloHub/Screens/Health/Rows/ConsentRecordRow.swift`
- **Header:** "Consents" / "Consentimentos", plus "N records".
- **Consent row** `health.consent.<uuid>`, hint "Opens this consent record.":
  - Title: her label, or the kind title. Kinds:
    - "Treatment consent" / "Consentimento de tratamento"
    - "Photo consent" / "Consentimento de fotos"
    - "Guardian consent" / "Consentimento do responsável"
    - "Other consent" / "Outro consentimento"
  - Detail: "Signed · date" or "Not signed · noted date".
  - Extras: "Photo kept" / "File kept" / "Note".
  - Chip: Signed (green) or Not signed (amber). Chevron.
  - Tap: opens the consent record sheet in edit mode.
- **Empty** `health.consent.empty`: "No consent noted yet. Add what the client signed with you on paper."
- **"+ Add consent" / "Adicionar consentimento"** `health.addConsentButton`: opens the consent record sheet, new, kind Treatment.
- **Footnote** `health.consent.footnote`: "…The app has no consent text and takes no signature."

### Patch test card (Registro de teste de alergia)
- **Shots:** `tour-record-38-health-light`, `tour-record-39-health`, `tour-record-40-health-scroll1`, `tour-record-41-health-scroll2`
Files: `BelloHub/Screens/Health/Cards/PatchTestCard.swift`, `BelloHub/Screens/Health/Rows/PatchTestRow.swift`
- **Header:** "Patch test log", plus "N records".
- **Rows** `health.patchTest.<uuid>`, hint "Opens this patch test to change it.":
  - Product, then "date · area, 24 hr".
  - Result chip: "No reaction" / "Sem reação" (green), "Mild reaction" / "Reação leve" (amber), "Reaction" / "Reação" (red).
  - Tap: opens the patch test sheet in edit mode.
- **Empty** `health.patch.empty`: "No patch tests yet." / "Nenhum teste de alergia ainda."
- **"+ Record patch test" / "Registrar teste de alergia"** `health.recordPatchTestButton`: opens a new patch test sheet.

### Consent record sheet (New consent / New health form)
- **Shots:** `tour-record-45-consent-sheet`, `tour-record-46-consent-sheet-scroll1`
Files: `BelloHub/Screens/Health/Sheets/ConsentRecordSheet.swift`, `BelloHub/Screens/Health/Sheets/ConsentRecordViewModel.swift`, `BelloHub/Screens/Health/Support/ConsentRecordRules.swift`, `BelloHub/Screens/Health/Support/ConsentRecordDraft.swift`, `BelloHub/Screens/Health/Components/ConsentDocumentPreview.swift`
- **Sheet:** large detent with a drag indicator. Swipe down is blocked while there are changes.
- **Header title** (follows the chosen kind):
  - "New consent" / "Novo consentimento"
  - "Consent" / "Consentimento" (edit)
  - "New health form" / "Nova ficha de saúde"
  - "Health form" / "Ficha de saúde" (edit)
- **Header subtitle:** "The paper stays with you; what you note here stays sealed."
- **Close** `consent.closeButton`. With changes, it asks to discard: Discard `consent.discardConfirmButton`, or "Keep editing".
- **Fields:**
  - **"What it is about" / "Sobre o quê"** menu row `consent.kindPicker`: Health form, Treatment, Photos, Guardian, Other consent.
  - **"Label" / "Nome"** field `consent.labelField`, prompt "Optional, in your words". Must be empty or at least 2 characters.
  - **"Signed" / "Assinado"** toggle `consent.signedToggle`, subtitle "Signed on paper with you", on by default. While on: "Date signed" / "Data da assinatura" date picker `consent.datePicker`, today by default.
  - **"Note" / "Observação"** field `consent.noteField`, prompt "Optional".
- **"Photo or file of the signed paper" section:**
  - With no document: hint "Optional. Kept encrypted, like a treatment photo.", then:
    - "Scan paper" / "Digitalizar papel" `consent.scanButton` (only when the scanner is available). Opens the full-screen document scanner: one page is kept as a photo, several as one PDF.
    - "Add photo" / "Adicionar foto" `consent.addPhotoButton` (Photos picker).
    - "Choose file" / "Escolher arquivo" `consent.addFileButton` (file importer).
  - Preparing: spinner with "Preparing the photo" `consent.preparingDocument`.
  - Attached: preview `consent.documentPreview` (image, PDF or a file icon, with "name · size"), and "Remove" / "Remover" `consent.removeDocumentButton`.
  - Errors in the save bar: "This photo or file could not be used. Try another one." or "This file is too large (10 MB at most)…"
  - If the picker or importer returns nothing: toast "Couldn't add this file".
- **"Visit" / "Atendimento" row** `consent.visitPicker` (only when she has finalized visits). It pushes a single-choice list:
  - "No visit" / "Nenhum atendimento" `consent.visit.none`.
  - Visit rows `consent.visit.<index>` (service with its date).
  - An earlier link to a visit no longer listed shows "Visit no longer listed".
- **Delete** (edit only), destructive: "Delete consent" / "Excluir consentimento" or "Delete form" / "Excluir ficha de saúde" `consent.deleteButton`. It asks:
  - "Delete this consent record and any photo or file with it?" (or the form version).
  - Buttons: destructive confirm `consent.deleteConfirmButton` and "Cancel".
  - Success: toast "Deleted" / "Excluído".
- **Bottom save bar:**
  - Error line `consent.error`, e.g. "Could not save. Nothing was lost, try again."
  - Primary "Save consent" / "Salvar consentimento" or "Save form" / "Salvar ficha de saúde" `consent.saveButton`.
  - Shows a spinner while saving. Disabled while the label is invalid or a document is being prepared.
  - Success: toast "Saved" / "Salvo", and the sheet closes.

### Patch test sheet (Record patch test / Edit patch test)
- **Shots:** `tour-record-42-patch-test-sheet`, `tour-record-43-patch-test-result`, `tour-record-44-patch-test-sheet-scroll1`
Files: `BelloHub/Screens/Health/Sheets/PatchTestSheet.swift`, `BelloHub/Screens/Health/Sheets/PatchTestViewModel.swift`, `BelloHub/Screens/Health/Support/PatchTestRules.swift`, `BelloHub/Screens/Health/Support/PatchTestDraft.swift`
- **Sheet:** large detent. Swipe down is blocked while there are changes.
- **Header:** "Record patch test" / "Registrar teste de alergia", or "Edit patch test" / "Editar teste de alergia". Subtitle "Private. Only you can see this."
- **Close** `patch.closeButton`. With changes, it asks to discard: `patch.discardButton`.
- **Fields:**
  - "Product tested" / "Produto testado" `patch.productField`, prompt "Calming serum". Required, at least 2 characters.
  - "Where on the body" / "Em que parte do corpo" `patch.areaField`, prompt "Inner arm".
  - "Date" / "Data" date picker `patch.datePicker`.
  - "Watched for" / "Observado por" segmented `patch.hoursPicker`: 24 / 48 / 72 hr, 24 by default.
  - "Result" / "Resultado" segmented `patch.resultPicker`: No reaction / Mild reaction / Reaction. None is selected at first; at large text it is a menu reading "Choose".
    - While no result is chosen: "Choose the result you saw." `patch.result.choose`.
  - "Notes" / "Observações" `patch.notesField`, prompt "Optional".
- **Bottom save bar:**
  - Error line `patch.error`.
  - Primary "Save patch test" / "Salvar teste de alergia" (new) or "Save changes" / "Salvar alterações" (edit) `patch.saveButton`.
  - Disabled until product, hours and result are valid, and in edit mode until something changes.
  - Shows a spinner while saving. Success: toast "Saved", and the sheet closes.

### Shared: Discard changes dialog
- **Shots:** none (see "Gaps" at the end)
File: `BelloHub/Screens/Shared/Confirmation/DiscardChangesDialog.swift`
- **Used by:** Edit client, the Knowledge editor, the consent sheet and the patch test sheet. It opens from their Cancel or Close button.
- **Content:** "Discard your changes?" / "Descartar as alterações?"
- **Buttons:**
  - "Discard" / "Descartar", destructive, with the caller's identifier.
  - "Keep editing" / "Continuar editando".

## 2. Registrar atendimento (the visit flow)

### Entry points into Register visit (Registrar atendimento)
- **Shots:** `tour-treatment-01-record-register-entry-light`, `tour-treatment-02-record-register-entry`, `tour-treatment-03-form-from-record`, `tour-treatment-04-home-quick-actions`, `tour-treatment-05-home-client-picker`, `tour-treatment-06-form-from-home`, `tour-treatment-07-agenda-appointment-1`, `tour-treatment-08-agenda-appointment-1-actions`, `tour-treatment-09-agenda-appointment-2`, `tour-treatment-10-agenda-appointment-2-actions`, `tour-treatment-11-form-from-agenda`, `tour-treatment-12-before-you-start`, `tour-treatment-13-before-you-start-lower`, `tour-treatment-14-form-from-before-you-start`, `tour-treatment-51-record-pending-booking`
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
- **Shots:** none (see "Gaps" at the end)
- Entry: any entry point while `load()` runs. Shown under the form's nav bar with "Treatment record" as the title.
- **Loading ("Opening the record" / "Abrindo o registro")**: three skeletons, `treatmentFlow.loading`.
- **Error**: "We could not open this record. Try again." with "Try again (Tentar de novo)", which reloads. `treatmentFlow.error`.
- **Client missing ("Client not found" / "Cliente não encontrado")**: "This client was removed or merged…" with "Close (Fechar)" `treatmentFlow.missing.closeButton`. Container `treatmentFlow.missing`.
- The toolbar close button (`treatmentFlow.register.cancelButton`) works in every state.
- Files: `BelloHub/Screens/Treatment/Components/TreatmentFlowStateView.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel.swift`, `BelloHub/Screens/Treatment/TreatmentFlowView.swift`, `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`.

### Visit form, "Treatment record" (Registro de atendimento)
- **Shots:** `tour-treatment-03-form-from-record`, `tour-treatment-15-form-top-light`, `tour-treatment-16-form-top`, `tour-treatment-17-form-scroll1`, `tour-treatment-18-form-scroll2`, `tour-treatment-19-form-scroll3`, `tour-treatment-20-form-empty-error`, `tour-treatment-46-voice-back-in-form`, `tour-treatment-48-form-reused`, `tour-treatment-50-draft-resumed`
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
- **Shots:** `tour-treatment-52-form-for-booking`
- Entry: shown at the top of the form when it was opened with no appointment and nothing has been stored yet.
- **Linked state** `treatmentFlow.booking.linked`: "Linked to the appointment at 15:00 · Service. (Vinculado ao agendamento das %@.)" plus the link "Not this appointment (Não é este agendamento)" `treatmentFlow.booking.unlink`, which turns the visit into a walk-in.
- **Question state** `treatmentFlow.booking.question` (several bookings today fit): header "Which appointment is this visit for? (Este atendimento é de qual agendamento?)":
  - One chip per booking, "15:00 · Service", `treatmentFlow.booking.choice.<uuid>`.
  - Chip "None of these (Nenhum destes)" `treatmentFlow.booking.none`.
- Choosing a booking sets the visit time, the service (if none was set) and the suggested plan.
- Files: `BelloHub/Screens/Treatment/Form/VisitBookingLinkCard.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+BookingLink.swift`.

### Visit details card (client, service, visit day and time)
- **Shots:** `tour-treatment-15-form-top-light`, `tour-treatment-16-form-top`, `tour-treatment-25-service-list`, `tour-treatment-26-service-changed`, `tour-treatment-27-visit-date`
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
- **Shots:** none (see "Gaps" at the end)
- Shown only when the client has plans. Card `visitForm.plan`.
- Menu row `visitForm.planPicker` with "No plan (Sem plano)" and then each plan title. Disabled when locked.
- Caption "Session 3 of 6 (Sessão %1 de %2)" `visitForm.plan.session` when a plan is chosen.
- One running plan of the service is preselected automatically until she picks one herself.
- Toast W47 "Saved · couldn't add it to the plan" with a **Try again** action when the booking cannot be linked to the plan.
- Files: `BelloHub/Screens/Treatment/Form/VisitPlanCard.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Plan.swift`.

### Autosave status line
- **Shots:** `tour-treatment-15-form-top-light`, `tour-treatment-16-form-top`
- Container `visitForm.autosave`. Four states:
  - idle: lock icon, "Saved as a draft as you write (Salvo como rascunho enquanto você escreve)"
  - saving: mini spinner, "Saving… (Salvando…)"
  - saved: check icon, "Draft saved at %@ (Rascunho salvo às %@)", or "Record saved at %@" once finalized
  - failed: coral alert icon, "Not saved yet. What you wrote is still here." with the link "Try again" `visitForm.autosave.retry`
- Saves 800 ms after each change. An empty form is never stored.
- Files: `BelloHub/Screens/Treatment/Form/VisitAutosaveStatus.swift`, `BelloHub/Screens/Treatment/Support/AutosaveState.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+Draft.swift`.

### Photos section ("Photos" / Fotos)
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-treatment-17-form-scroll1`, `tour-treatment-18-form-scroll2`, `tour-treatment-19-form-scroll3`, `tour-treatment-23-option-selected`, `tour-treatment-24-option-long-press`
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
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-treatment-21-add-option-sheet`, `tour-treatment-22-add-option-typed-new`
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
- **Shots:** none (see "Gaps" at the end)
- Menu row `treatmentFlow.form.result` (in review: `treatmentFlow.review.result`).
- Options: "Not recorded (Não registrado)", which clears it, then Great (Ótimo), Good (Bom), As expected (Como esperado), Reaction (Reação).
- Disabled when locked.
- File: `BelloHub/Screens/Treatment/Components/TreatmentResultPicker.swift`.

### Next session picker ("Come back in" / Voltar em)
- **Shots:** none (see "Gaps" at the end)
- Menu row `treatmentFlow.next.weeks` with "None", which clears a chosen interval, then week choices 1, 2, 3, 4, 6, 8, 12 plus the service default.
- The value shows the stored note, so a dictated note shows as it was said.
- Suggested date line `treatmentFlow.next.date`, for example "Tue, 24 Dec", shown when a note is set.
- Disabled when locked.
- Files: `BelloHub/Screens/Treatment/Form/VisitNextSessionPicker.swift`, `BelloHub/Screens/Treatment/TreatmentFlowViewModel+NextSession.swift`, `BelloHub/Screens/Treatment/Support/NextSessionRules.swift`.

### Failure notice
- **Shots:** none (see "Gaps" at the end)
- Inline error `treatmentFlow.failure`. Messages:
  - save: "We could not save this record. Nothing was lost: try again." Action "Try again"; on the form this retries the autosave.
  - photo: "That picture could not be used. Try another one." Action "Dismiss (Dispensar)".
  - delete: "The draft could not be deleted. It is still saved." Action Dismiss.
  - organize: "Your words could not be organized. They are kept as notes you can edit."
  - reuse: "We could not save “X” for next time. It is still in this visit." Action Dismiss.
- Appears on the form, the camera review, Organizing (where it replaces progress) and Review (where it has Try again).
- File: `BelloHub/Screens/Treatment/Components/TreatmentFailureNotice.swift`.

### Camera (title = kind: Before / After / Progress)
- **Shots:** `tour-treatment-29-camera`, `tour-treatment-30-camera-flash`, `tour-treatment-31-camera-review`, `tour-treatment-32-camera-visibility`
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
- **Shots:** `tour-treatment-39-voice-listening`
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
- **Shots:** `tour-treatment-40-voice-organizing`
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
- **Shots:** `tour-treatment-41-voice-review`, `tour-treatment-42-voice-review-scroll1`, `tour-treatment-43-voice-review-scroll2`, `tour-treatment-44-voice-review-edit-card`, `tour-treatment-45-voice-review-all-kept`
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
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-treatment-28-close-dialog`
- Entry: Close on the form, Cancel on Review, or Done when locked, after a save that worked on a stored draft. Anchored on the tapped button.
- Message: "It's saved. Finish it later from the client's record or Home."
- Buttons:
  - "Keep draft (Manter rascunho)" `treatmentFlow.keepButton` closes and shows toast W38 "Draft kept".
  - "Delete draft (Excluir rascunho)", destructive, `treatmentFlow.discardButton`. It deletes the draft and its photos, closes, and shows toast W39 "Draft deleted" with no Undo. If the delete fails, the failure notice shows instead.
  - "Keep writing (Continuar escrevendo)", cancel, `treatmentFlow.stayButton`.
- An empty form or a finalized record that saved closes at once.
- Files: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`, `BelloHub/Screens/Treatment/Support/TreatmentCloseRule.swift`, `BelloHub/Screens/Treatment/Support/TreatmentToast.swift`.

### Close dialog: "Your last change is not saved" (A última alteração não foi salva)
- **Shots:** none (see "Gaps" at the end)
- Entry: closing when the last save failed, for example a finalized record with a required field cleared.
- Message: "If you close now, this change is lost."
- Buttons:
  - "Try again" `treatmentFlow.unsaved.retryButton` saves; on success it continues to the normal close, otherwise the form stays open with the marks showing.
  - "Close without this change", destructive, `treatmentFlow.unsaved.discardButton`.
  - "Keep writing", cancel, `treatmentFlow.unsaved.stayButton`.
- Files: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`, `BelloHub/Screens/Treatment/Support/TreatmentCloseRule.swift`.

### Visit details inside the flow
- **Shots:** `tour-treatment-37-saved-open-record`
- Entry: "Open visit details" on the locked notice, or "Open record" on Saved. Both push `.record`, which is `VisitDetailView(recordID:)`.
- File: `BelloHub/Screens/Treatment/TreatmentFlowHost.swift`; the screen itself is `BelloHub/Screens/Records/Visit/VisitDetailContentView.swift`.

### Toasts raised by the flow (pt-BR)
- **Shots:** none (see "Gaps" at the end)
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

## 3. Visit details, record history and what they open

### Visit details (Atendimento)
- **Shots:** `tour-treatment-37-saved-open-record`, `tour-treatment-49-draft-visit-detail`, `tour-visit-01-detail-locked-light`, `tour-visit-02-detail-locked`, `tour-visit-07-detail-open`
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
- **Shots:** `tour-visit-01-detail-locked-light`, `tour-visit-02-detail-locked`, `tour-visit-07-detail-open`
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
- **Shots:** none (see "Gaps" at the end)
**File:** `BelloHub/Screens/Records/Visit/VisitPlanRow.swift`, `VisitDetailViewModel+Plan.swift`
- Shows only when the record or its appointment has a session plan and that plan can be read.
- Row `visitDetail.plan` reads "%1$@ · session %2$lld of %3$lld" (sessão … de …), or "Part of %@" (Parte de %@) when there's no session number.
- Pushes `SessionPlanView`.

### Visit details: photos card ("Photos of this visit" / Fotos deste atendimento)
- **Shots:** `tour-visit-08-detail-open-scroll1`, `tour-visit-09-detail-open-scroll2`, `tour-visit-12-add-photo`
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
- **Shots:** `tour-visit-03-detail-locked-scroll1`, `tour-visit-04-detail-locked-scroll2`, `tour-visit-05-detail-locked-scroll3`, `tour-visit-08-detail-open-scroll1`, `tour-visit-09-detail-open-scroll2`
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
- **Shots:** `tour-visit-03-detail-locked-scroll1`, `tour-visit-04-detail-locked-scroll2`, `tour-visit-05-detail-locked-scroll3`, `tour-visit-08-detail-open-scroll1`, `tour-visit-09-detail-open-scroll2`, `tour-visit-15-detail-report-incident`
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
- **Shots:** `tour-visit-06-detail-change-history`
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
- **Shots:** `tour-visit-13-detail-menu`
- Menu `visitDetail.menu` (ellipsis). Shows only when the record is loaded. Voice Control: "Actions" or "More".
- Items:
  - "Set visit day": opens the Visit day sheet. No id.
  - "Log a reaction": opens the incident form. No id.
  - "Link to an appointment" (Vincular a um agendamento) `visitDetail.menu.linkBooking`. Shows only when the record has no booking and a booking on the same day without a record exists.
  - "Add correction" (Adicionar correção). Shows only when locked. No id.

### Link to an appointment (confirmation dialog)
- **Shots:** none (see "Gaps" at the end)
**Entry:** the menu item "Link to an appointment". The dialog is anchored on the menu button.
**File:** `VisitDetailContentView.swift`, `VisitDetailViewModel+BookingLink.swift`
- Title "Which appointment was this visit for?" (Este atendimento foi de qual agendamento?)
- One button per candidate: "15:00 · Service" `visitDetail.linkBooking.<uuid>`, plus the system cancel.
- Success: toast "Linked to the appointment", and the menu item disappears. Failure: the action error notice. This is allowed once even on a locked record.

### Visit day sheet (Dia do atendimento)
- **Shots:** `tour-visit-14-visit-day-sheet`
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
- **Shots:** `tour-treatment-47-reuse-previous-sheet`, `tour-treatment-48-form-reused`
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
- **Shots:** `tour-visit-16-correction-after-24h`, `tour-visit-17-correction-after-24h-lower`, `tour-visit-21-history-correction`, `tour-visit-22-history-correction-no-reason`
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
- **Shots:** `tour-visit-10-photo-viewer`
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
- **Shots:** `tour-visit-11-photo-compare`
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
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-record-32-incident`, `tour-record-33-incident-scroll1`, `tour-visit-15-detail-report-incident`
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
- **Shots:** none (see "Gaps" at the end)
- Container `incident.saved`, with a success seal.
- Title "Logged to the record." (Anotado na ficha.) `incident.saved.title`.
- Message: "Added to %@'s record with today's date and time."
- "Book a check visit" (Agendar uma visita de verificação) `incident.bookCheckButton` opens the New appointment sheet, prefilled with a reaction check and the visit's service.
- "Done" (Concluir) `incident.doneButton`.

### Reaction note (Anotação de reação), incident detail
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-visit-18-record-history`, `tour-visit-19-record-history-scroll1`, `tour-visit-20-record-history-scroll2`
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
- **Shots:** none (see "Gaps" at the end)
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
- **Shots:** `tour-record-34-export-record`, `tour-record-35-export-record-scroll1`, `tour-record-36-export-record-professional`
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
- **Shots:** `tour-record-37-export-record-ready`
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
- **Shots:** none (see "Gaps" at the end)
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

## 4. Mais › Clientes

### More › Clients section (Mais › seção de clientes)
- **Shots:** `tour-more-01-more-list-light`, `tour-more-02-more-list-clients-light`
**Entry points:** the More tab (`main.tab.more`, "Mais"). This section sits after Business and before Messages.
- **Section header:** her client term in the plural, e.g. "Clients" or "Clientes". It is not a catalog key.
- **Record fields row** ("Campos do registro"), `more.recordFieldsRow`. Sliders icon, sage tint. Subtitle "N fields on" ("N campos ativos"), hidden when the count is unknown. Opens Record fields.
- **Forms row** ("Formulários"), `more.formsRow`. Document icon, peach tint. Subtitle "Health form questions" ("Perguntas da ficha de saúde"). Opens Forms.
- **Personalization row** ("Personalização"), `more.personalizationRow`. Subtitle "Your saved techniques and preferences" ("Suas técnicas e preferências salvas"). Opens Personalization.
- **Tags row** ("Etiquetas"), `more.tagsRow`. Tag icon, rose tint. Subtitle "N tags" ("N etiquetas"). Opens Tags.
- **Import contacts row** ("Importar contatos"), `more.importRow`. Subtitle "From your phone or a spreadsheet" ("Do seu telefone ou de uma planilha"). This is a button, not a push: it opens the Import sheet. "View clients" on the result closes the sheet and switches to the Clients tab.
- All rows have a chevron and are full-width plain buttons.
- Files: `BelloHub/Screens/More/MoreView.swift`, `BelloHub/Screens/More/MoreTab.swift` (route destinations)

---

### Record fields (Campos do registro)
- **Shots:** `tour-more-03-record-fields-light`, `tour-more-04-record-fields`, `tour-more-05-record-fields-scroll1`, `tour-more-06-record-fields-scroll2`, `tour-more-07-record-fields-scroll3`, `tour-more-08-record-fields-scroll4`, `tour-more-12-record-fields-after-add`
**Entry points:**
- More › Record fields (`more.recordFieldsRow`)
- Personalization › "Record fields and their choices" (`personalization.fieldsLink`)
- AI settings › Record fields (`aiSettings.fieldsRow`, a hidden screen)

The screen has an inline nav title. Every change saves at once; there is no Save button.
- **Intro line:** "What you want to remember about each {client}." ("O que você quer lembrar sobre cada %@.")
- **Pull to refresh:** reloads the template and the services.
- **Locale change:** standard field names switch to the new language live.
- **Toolbar Edit/Done**, `recordTemplate.editButton`. Shown only when she has more than one custom field in this profession. It turns on edit mode (see below).
- **Toasts:**
  - "Field saved" ("Campo salvo")
  - "Field deleted" ("Campo excluído")
  - "Answers saved" ("Respostas salvas")
  - "Suggested answers are back" ("As respostas sugeridas voltaram")
  - A failed switch shows "Couldn't save that change" ("Não foi possível salvar a alteração") with a **Try again** action ("Tentar de novo"). The switch reverts.
- Files: `BelloHub/Screens/RecordTemplate/RecordTemplateView.swift`, `BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift`, `BelloHub/Screens/RecordTemplate/RecordTemplateViewModel.swift`, `BelloHub/Screens/RecordTemplate/Support/RecordTemplateToast.swift`

#### State: empty / not ready (Nada para configurar ainda)
- **Shots:** none (see "Gaps" at the end)
**Entry points:** shown when she has no profession yet (workspace not read).
- EmptyState `recordTemplate.empty`. Sliders icon. Title "Nothing to set up yet". Message "Your fields show here once your workspace is ready."
- **Try again** ("Tentar novamente") primary button, `recordTemplate.empty.retryButton`.

#### State: load error notice
- **Shots:** none (see "Gaps" at the end)
- ErrorNotice `recordTemplate.error` at the top of the list: "Couldn't open your record fields. Unlock your iPhone and try again." ("Não foi possível abrir os campos do registro…").
- **Dismiss** button ("Fechar").
- The same notice also shows the save failure ("Couldn't save this change. Check your iPhone's storage…") after a failed form save or delete, or when there is no toast service.

#### State: services error notice
- **Shots:** none (see "Gaps" at the end)
- ErrorNotice `recordTemplate.servicesError`: "We could not read your services, so fields can't be limited to some of them for now." ("Não conseguimos ler seus serviços…").
- **Try again** button ("Tentar novamente"). It reloads the services.
- While services are unavailable, the Services swipe and menu actions are hidden.

#### Profession picker (chips)
- **Shots:** none (see "Gaps" at the end)
- A horizontal scroll of chips, one per profession, named from the catalog. Shown only when she has more than one profession.
- Each chip: `recordTemplate.profession.<professionID>`, with a selected style and the isSelected trait. Tapping one switches every section below to that profession.

#### Section: Treatment record (Registro de atendimento), the standard fields
- **Shots:** none (see "Gaps" at the end)
- **Header:** "Treatment record" plus the count "X of Y on" ("X de Y ativos"). The count wraps under the title when it doesn't fit.
- **One toggle row per catalog field**, `recordTemplate.field.<key>`:
  - Title: the field name.
  - Optional subtitle "Only for {services}" ("Só para %@").
  - On or off. Off keeps saved data.
- **Trailing swipe** (full swipe allowed):
  - **Services** ("Serviços"), scissors icon, green, `recordTemplate.services.action.<key>`. Hidden when she has no services.
  - **Answers** ("Respostas"), tag icon, neutral, `recordTemplate.answers.action.<key>`. Only for free-text fields that have catalog answers or her own answers.
- **Long-press context menu:** the same Services and Answers items.
- **Footer:** "Shown when you register a visit." ("Aparecem quando você registra um atendimento.") and "Switching a field off keeps what you already saved." ("Desativar um campo mantém o que você já salvou.")

#### Section: Yours (Seus campos), her custom fields
- **Shots:** `tour-more-12-record-fields-after-add`, `tour-more-15-custom-field-swipe`
- **Header:** "Yours".
- **Each row** (CustomFieldRow) has two controls:
  - **Name button**, `recordTemplate.custom.edit.<key>`. Bold when on. Detail line shows the kind ("Free text"), the options joined with " · ", or "Number · mm". Opens Edit field.
  - **Toggle**, `recordTemplate.custom.toggle.<key>`, sage tint.
- **Leading swipe:** Services (`recordTemplate.services.action.<key>`) and Answers (`recordTemplate.answers.action.<key>`), with the same rules as the standard fields.
- **Trailing swipe:** **Delete field** ("Excluir campo"), red, no full swipe, `recordTemplate.deleteAction.<key>`. Opens the Field deletion dialog, anchored to the row.
- **Long-press context menu:**
  - Services
  - Answers
  - Move up `reorder.moveUp` ("Mover para cima")
  - Move down `reorder.moveDown` ("Mover para baixo")
  - Move to top `reorder.moveToTop` ("Mover para o início")
  - Moves that don't apply at this row are disabled. The list shows none for a single row and no "to top" when there are two.
  - The moves are also VoiceOver named actions.
- **Add your own field** row ("Adicionar seu próprio campo"), `recordTemplate.addFieldButton`. Opens New field.
- **Limit reached:** at 30 custom fields the add row is hidden. The footer says "You reached the limit of fields of your own for this profession." ("Você atingiu o limite de campos próprios para esta profissão.")
- Row file: `BelloHub/Screens/RecordTemplate/Rows/CustomFieldRow.swift`

#### Edit / reorder mode
- **Shots:** none (see "Gaps" at the end)
**Entry points:** toolbar Edit (`recordTemplate.editButton`).
- Drag handles on the custom fields only (`onMove`).
- A red minus delete control on custom rows. It opens the Field deletion dialog and never deletes directly.
- The button reads "Done" to exit.

#### Section: Needed to finalize (Necessários para finalizar), the required fields
- **Shots:** none (see "Gaps" at the end)
- Shown only when at least one field is on.
- **One toggle per enabled field** (standard and custom, in form order), `recordTemplate.required.<key>`.
- **Footer:** "Drafts still save without them." ("Rascunhos são salvos mesmo sem eles.")

#### Section: Before the first visit (Antes da primeira visita), intake
- **Shots:** none (see "Gaps" at the end)
- **Health history** ("Histórico de saúde"), `recordTemplate.intake.healthHistory`. Hint: "Allergies, medication and conditions, asked by link".
- **Consents** ("Consentimentos"), `recordTemplate.intake.consentForm`. Hint: "Noted as signed or not; the paper is signed with you".
- **Patch test log** ("Registro de teste de alergia"), `recordTemplate.intake.patchTestLog`. Hint: "Record date, product and result".

#### Forms row
- **Shots:** none (see "Gaps" at the end)
- NavigationLink **Edit forms** ("Editar formulários"), `recordTemplate.formsRow`. Subtitle "Health form questions". Pushes Forms.

---

### New field / Edit field sheet (Novo campo / Editar campo), FieldEditorSheet
- **Shots:** `tour-more-09-field-editor-new`, `tour-more-10-field-editor-kind-menu`, `tour-more-11-field-editor-filled`, `tour-more-13-field-editor-existing`
**Entry points:**
- New field: Record fields › "Add your own field" (`recordTemplate.addFieldButton`).
- Edit field: tap a custom field name (`recordTemplate.custom.edit.<key>`).
- Also opened from the visit form's option actions (TreatmentOptionActions, to edit a field's choice).

**Presentation:** large detent. Swipe-to-dismiss is blocked while there are changes. The name field gets focus automatically in add mode. Dragging scrolls the keyboard away.

**Toolbar**
- **Cancel** ("Cancelar"), `fieldEditor.cancelButton`, Esc shortcut. With changes it opens the discard dialog.

**Notices**
- **Save error:** ErrorNotice, "Couldn't save this change…".
- **Not found:** warning "This field was deleted on another device." ("Este campo foi excluído em outro dispositivo.")

**Form controls**
- **Field name** text field ("Nome do campo"), `fieldEditor.nameField`. Prompt "Name your field". Inline errors:
  - "This name is too long." (more than 40 characters)
  - "You already have a field with this name." (also matches catalog names)
  - An empty name shows no error, but Save stays disabled.
- **How do you fill it?** ("Como você preenche?") menu, `fieldEditor.kindPicker`. Items:
  - Free text ("Texto livre")
  - Pick from options ("Escolher entre opções")
  - Pick several options ("Escolher várias opções")
  - Number ("Número")
  - Yes or no ("Sim ou não")
- **Kind locked when editing:** the menu is disabled. Note: "A field keeps the way you fill it. To change it, add a new field."
- **Options** multi-line field ("Opções"), `fieldEditor.optionsField`. Only for the two choice kinds. Prompt "Type one option per line". 3 to 8 visible lines.
  - Hint: "One option per line. Add at least two."
  - Errors, in red with a red border: "Add at least two different options." (only once she has typed one), "There are too many options." (more than 12), "One of the options is too long."
- **Unit (optional)** ("Unidade (opcional)"), `fieldEditor.unitField`. Only for Number. Prompt "mm, ml, %". Error: "This unit is too long."
- **Delete field** destructive button ("Excluir campo"), `fieldEditor.deleteButton`. Edit mode only. Opens the Field deletion dialog, anchored to the button. On confirm the sheet closes.

**Bottom bar**
- **Add field** (add mode) or **Save** (edit mode), `fieldEditor.saveButton`.
- Disabled while there is any issue. Shows a spinner while saving. Closes on success and the list shows the "Field saved" toast. On failure the sheet stays open with the error notice.

Files: `BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift`, `BelloHub/Screens/RecordTemplate/Support/FieldEditorMode.swift`, `BelloHub/Screens/RecordTemplate/Support/RecordFieldIssue.swift`, `BelloHub/Screens/RecordTemplate/Support/RecordFieldDraft.swift`, `BelloHub/Screens/RecordTemplate/Support/RecordTemplateEditor.swift` (limits)

#### Dialog: Discard your changes? (Descartar as alterações?)
- **Shots:** none (see "Gaps" at the end)
**Entry points:** Cancel with unsaved changes.
- **Discard** ("Descartar"), destructive, `fieldEditor.discardButton`. Closes the sheet.
- **Keep editing** ("Continuar editando"), cancel role.
- File: `BelloHub/Screens/Shared/Confirmation/DiscardChangesDialog.swift`

---

### Dialog: Delete "{field}"? (Excluir "%@"?), FieldDeletionDialog
- **Shots:** `tour-more-14-field-delete-dialog`
**Entry points:**
- The custom field's trailing swipe (`recordTemplate.deleteAction.<key>`).
- The edit-mode minus control.
- The Delete field button in the sheet (`fieldEditor.deleteButton`).

**Content and buttons**
- Message: "Saved records keep what you wrote. To pause it instead, switch it off." ("Os registros salvos mantêm o que você escreveu. Para só pausar, desative o campo.")
- **Delete field**, destructive, `recordTemplate.deleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.
- After deleting, the "Field deleted" toast appears.

File: `BelloHub/Screens/RecordTemplate/Sheets/FieldDeletionDialog.swift`

---

### Services sheet: ask this field for… (Serviços), FieldServicesSheet
- **Shots:** `tour-more-18-field-services-sheet`
**Entry points:**
- The Services swipe or context-menu action on any field (`recordTemplate.services.action.<key>`).
- Only offered when she has active services.

**Presentation:** medium and large detents. The section header is the field name.

**Rows**
- **Every service** ("Todos os serviços"), `recordTemplate.services.all`. Checked when nothing is selected. Tapping it clears the selection.
- **One row per service**, `recordTemplate.services.<serviceUUID>`. Toggles a checkmark and has the isSelected trait.
- **Switched-off services** the field is still set to are listed with the badge "Switched off" ("Desativado").
- **Footer:** "Asked only at visits for these services. Saved records stay as they are."

**Toolbar**
- **Cancel**, `recordTemplate.services.cancel`. No discard prompt.
- **Save**, `recordTemplate.services.save`, Return shortcut. Always enabled. Saves in service order, closes, and the row then shows "Only for …".

File: `BelloHub/Screens/RecordTemplate/Sheets/FieldServicesSheet.swift`

---

### Suggested answers sheet (Respostas sugeridas), FieldAnswersSheet
- **Shots:** `tour-more-16-field-answers-sheet`, `tour-more-17-field-answers-edit`
**Entry points:**
- The Answers swipe or context-menu action (`recordTemplate.answers.action.<key>`). Only for free-text fields with catalog answers or her own answers.
- Also opened from the visit form (TreatmentOptionActions).

**Presentation:** medium and large detents. The header is the field name. Swipe-to-dismiss is blocked while there are changes.

**Answer rows**
- Each answer row: `recordTemplate.answers.row.<answer>`.
- **Trailing swipe:** **Remove** ("Remover"), red, no full swipe, `recordTemplate.answers.removeAction.<answer>`. Removes immediately, with no confirmation.
- **Long-press menu:** Remove, Move up, Move down, Move to top (`reorder.*`).
- **Empty state row:** "No suggested answers for this field." ("Nenhuma resposta sugerida neste campo."), `recordTemplate.answers.empty`.
- **Footer:** "Swipe away the ones you never use. Saved records don't change."

**Restore**
- **Put back the suggested answers** ("Restaurar as respostas sugeridas"), `recordTemplate.answers.restore`.
- Shown when the answers are her own or differ from the catalog's, and the catalog has some.
- Applies at once, closes the sheet, and the list shows the toast "Suggested answers are back".

**Toolbar**
- **Cancel**, `recordTemplate.answers.cancel`. With changes it opens the discard dialog (**Discard** `recordTemplate.answers.discard` / Keep editing).
- **Save**, `recordTemplate.answers.save`. Disabled until something changes. Then the "Answers saved" toast appears.
- **Bottom-bar Edit/Done**, `recordTemplate.answers.editButton`. Shown when there are two or more answers. Turns on drag handles and the minus delete.

File: `BelloHub/Screens/RecordTemplate/Sheets/FieldAnswersSheet.swift`

---

### Dialog: Delete option "{option}"? (Excluir "%@"?), FieldOptionDeletionDialog
- **Shots:** none (see "Gaps" at the end)
**Entry points:** the visit form's option lists only (TreatmentOptionActions in `BelloHub/Screens/Treatment/Form/TreatmentOptionActions.swift`). It is used when deleting a written field's quick answer, or a choice of her own field. It is not used inside Record fields.

**Content and buttons**
- Message: "It won't show in new visits; saved records keep it." ("Não aparece mais nos próximos atendimentos; os registros salvos não mudam.")
- **Delete option** ("Excluir opção"), destructive, `recordTemplate.optionDeleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.
- Anchored to the row.

File: `BelloHub/Screens/RecordTemplate/Sheets/FieldOptionDeletionDialog.swift`

---

### Forms (Formulários), health form questions
- **Shots:** `tour-more-19-forms-light`, `tour-more-20-forms`, `tour-more-21-forms-scroll1`, `tour-more-22-forms-scroll2`, `tour-more-23-forms-scroll3`, `tour-more-24-forms-months-menu`, `tour-more-25-forms-changed`
**Entry points:**
- More › Forms (`more.formsRow`)
- Record fields › Edit forms (`recordTemplate.formsRow`)
- The debug route "formTemplates"

**Layout:** inline title "Forms". Intro "Clients answer these before their first visit." ("Os clientes respondem antes do primeiro atendimento."), `formTemplates.subtitle`.

**States**
- **Loading:** three skeleton rows, `formTemplates.loading`.
- **Load error:** warning "Could not load the forms. Try again." ("Não foi possível carregar os formulários…").
  - **Try again** ("Tentar de novo"), secondary button, `formTemplates.retryButton`.

**Health form questions section** ("Perguntas da ficha de saúde")
- One toggle per offered question, named from the catalog, `formTemplates.question.<key>`.
- **Required-missing:** when every question is off, red text "Keep at least one question on." ("Mantenha pelo menos uma pergunta ativada."), `formTemplates.needOne`. Save is disabled.

**Ask again every** ("Perguntar de novo a cada")
- Menu row, `formTemplates.monthsMenu`, with four fixed options shown as "N months" ("N meses").

**Version note**
- "Editing questions starts a new version; filled-in forms stay as they were."
- "Current version: N" ("Versão atual: N"), `formTemplates.version`.

**Bottom save bar** (shown once loaded)
- Inline red error "Could not save. Nothing was lost, try again." (`formTemplates.error`).
- **Save changes** ("Salvar alterações"), `formTemplates.saveButton`:
  - Disabled when nothing changed or no question is on.
  - Shows a spinner while saving.
  - Reads **Saved** ("Salvo") after a save, until the next change.
  - The toast "Questions saved" ("Perguntas salvas") is announced with a haptic.

Files: `BelloHub/Screens/Health/FormTemplates/FormTemplatesView.swift`, `BelloHub/Screens/Health/FormTemplates/FormTemplatesContentView.swift`, `BelloHub/Screens/Health/FormTemplates/FormTemplatesViewModel.swift`

---

### Personalization (Personalização), saved options
- **Shots:** `tour-more-26-personalization-light`, `tour-more-27-personalization`, `tour-more-28-personalization-scroll1`, `tour-more-29-personalization-scroll2`, `tour-more-30-personalization-context`
**Entry points:** More › Personalization (`more.personalizationRow`).

**Root:** the List has id `personalization.list` and an inline title.

**Toolbar**
- **Edit/Done**, secondary placement, `personalization.edit`. Turns on drag reorder of active options.
- **+ Add**, labelled "Add" ("Adicionar"), `personalization.addButton`. Opens the Add sheet for the current list.

**List picker**
- Menu row **List** ("Lista"), `personalization.context`. Items:
  - Techniques ("Técnicas")
  - Preferences ("Preferências")
  - Sensitivities ("Sensibilidades")
  - Allergies ("Alergias")
  - Recurring requests ("Pedidos frequentes")
  - Reactions ("Reações")
  - Aftercare ("Cuidados pós-atendimento")
- Footer intro: "Rename, reorder or archive; what's already written stays."

**Active section** (header = list name)
- **Empty:** "Nothing saved yet. Use "Add" here or on the visit form." ("Nada salvo ainda…").
- **Option row button**, `personalization.option.<name>`. Hint "Renames this option." Opens the Rename alert.
- **Trailing swipe** (no full swipe):
  - **Delete** ("Excluir"), red, `personalization.deleteAction.<name>`. Opens the Delete dialog.
  - **Archive** ("Arquivar"), neutral. Shows the toast "Archived" ("Arquivado") with **Undo** ("Desfazer").
- **Long-press menu:** Archive, Delete (destructive), Move up, Move down, Move to top.
- **Edit mode:** drag reorder.

**Archived section** ("Arquivadas"), only when it has items
- Each row: the name greyed, plus a **Restore** link ("Restaurar"), `personalization.restore.<name>`.
- **Trailing swipe:** Delete (`personalization.deleteAction.<name>`).
- **Long-press menu:** Delete.
- **Footer:** "No longer suggested. What's written with them stays."

**Other lists section** ("Outras listas")
- **Products** NavigationLink ("Produtos"), `personalization.productsLink`.
- **Record fields and their choices** ("Campos do registro e suas opções"), `personalization.fieldsLink`. Opens Record fields.

**Toast:** "Deleted" ("Excluído") after a confirmed delete. It has no Undo.

Files: `BelloHub/Screens/Personalization/PersonalizationView.swift`, `BelloHub/Screens/Personalization/PersonalizationContentView.swift`, `BelloHub/Screens/Personalization/PersonalizationViewModel.swift`

#### Sheet: Add (Adicionar), OptionAddSheet
- **Shots:** `tour-more-31-personalization-add-option`
**Entry points:** Personalization toolbar + (`personalization.addButton`).

**Presentation:** medium and large detents. The header is the list name. The field gets focus automatically.

**Controls**
- **Text field**, `optionAdd.field`. Prompt "Type to search or create" ("Digite para buscar ou criar"). Return submits.
- **Suggestion chips** of matching existing names, `optionAdd.suggestion.<name>`.
- **Create "{name}"** link ("Criar "%@""), `optionAdd.create`. Shown when the typed name is new.
- **Keep it scope** (Only this time / Save to reuse): not shown here, because this screen opens the sheet with `canSave: false`.

**Toolbar**
- **Cancel**, `optionAdd.cancel`.
- **Confirm**, `optionAdd.confirm`. Disabled while the name is invalid.

**Errors:** a duplicate name or a failed save shows the "Not saved" alert.

File: `BelloHub/Screens/Shared/Options/OptionAddSheet.swift`

#### Alert: Rename (Renomear), SavedOptionEditing
- **Shots:** none (see "Gaps" at the end)
**Entry points:**
- Tap an active option row in Personalization.
- Also used from the client knowledge lists and the visit form.

**Controls**
- Message: "Records already written keep the old words."
- **Text field**, pre-filled, `personalization.renameField`.
- **Cancel**.
- **Save** ("Salvar"), `personalization.renameSaveButton`.

#### Dialog: Delete "{option}"? (Excluir "%@"?)
- **Shots:** none (see "Gaps" at the end)
**Entry points:** the Delete swipe or menu item on active or archived rows. Anchored to the row.

**Content and buttons**
- Message: "Records already written keep their words." ("Os registros já feitos mantêm as palavras.")
- **Delete**, destructive, `personalization.deleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.

#### Alert: Not saved (Não foi salvo)
- **Shots:** none (see "Gaps" at the end)
**Entry points:** shown after a failed add, rename, move, archive, restore or delete.

**Content and buttons**
- Messages:
  - ""X" is already in this list." (""%@" já está nesta lista.")
  - "The change could not be saved. Try again."
- **Close** ("Fechar").

Files for these three: `BelloHub/Screens/Personalization/Sheets/SavedOptionEditing.swift`, `BelloHub/Screens/Shared/Confirmation/DeletionDialog.swift`

---

### Tags (Etiquetas)
- **Shots:** `tour-more-32-tags-light`, `tour-more-33-tags`, `tour-more-36-tags-after-add`, `tour-more-40-tags-edit-mode`
**Entry points:** More › Tags (`more.tagsRow`).

**Layout:** inline title "Tags". Pull to refresh.

**Toolbar**
- **Edit/Done**, `tags.editButton`. Shown when she has any tags. Turns on drag reorder and the minus delete, which opens the dialog.

**States**
- **Empty:** EmptyState `tags.empty`. Tag icon. Title "No tags yet" ("Nenhuma etiqueta ainda"). Message "Labels like VIP or Sensitive skin help you find people faster."
  - **New tag** primary button ("Nova etiqueta"), `tags.empty.addButton`.
- **Loading:** three skeleton rows on the first load.
- **Load error:** ErrorNotice `tags.error`, "Couldn't open your tags. Unlock your iPhone and try again." Button **Try again**.
- **Save error:** ErrorNotice `tags.saveError`, "Couldn't save this change. Check your iPhone's storage…". Button **Dismiss** ("Fechar"). This also covers a failed reorder, which reverts.

**Your tags section** ("Suas etiquetas")
- **Tag row button**, `tags.row.<tagUUID>`. Shows the color dot, the name and "N people" ("N pessoas"; the count is hidden while unknown). Hint "Opens the tag to rename, recolor or delete it." Opens Edit tag.
- **Trailing swipe:** **Delete tag** ("Excluir etiqueta"), red, no full swipe, `tags.deleteAction.<tagUUID>`. Opens the dialog.
- **Long-press menu:** Delete tag, Move up, Move down, Move to top.
- **New tag** add row, `tags.newButton`.

**Footer note:** lock icon, "Only you see your tags." ("Só você vê suas etiquetas.")

**Toasts:** "Tag saved" ("Etiqueta salva") and "Tag deleted" ("Etiqueta excluída").

Files: `BelloHub/Screens/Tags/TagsView.swift`, `BelloHub/Screens/Tags/TagsContentView.swift`, `BelloHub/Screens/Tags/TagsViewModel.swift`, `BelloHub/Screens/Tags/Rows/TagRow.swift`, `BelloHub/Screens/Tags/Support/TagUsage.swift`, `BelloHub/Screens/Tags/Support/TagsToast.swift`

#### Sheet: New tag / Edit tag (Nova etiqueta / Editar etiqueta), TagEditorSheet
- **Shots:** `tour-more-34-tag-editor-new`, `tour-more-35-tag-editor-filled`, `tour-more-37-tag-editor-existing`
**Entry points:**
- New tag: `tags.newButton` or `tags.empty.addButton`.
- Edit tag: tap a tag row.

**Presentation:** large detent. The name gets focus in add mode. Swipe-to-dismiss is blocked with changes.

**Toolbar**
- **Cancel**, `tagEditor.cancelButton`. With changes it opens the discard dialog (**Discard** `tagEditor.discardButton` / Keep editing).

**Form controls**
- **Save error:** ErrorNotice at the top.
- **Name** field ("Nome"), `tagEditor.nameField`. Prompt "Tag name". Return saves when valid. Errors:
  - "You already have a tag with this name."
  - "This name is too long." (more than 30 characters)
  - An empty name shows no error, but Save stays disabled.
- **Color** ("Cor"): four tiles in a grid, `tagEditor.color.<token>`. Each has a dot, a name and a check when selected:
  - Rose ("Rosa"), `rose`
  - Sage ("Verde-sálvia"), `sage`
  - Peach ("Pêssego"), `peach`
  - Sand ("Areia"), `sand`
  - A new tag starts with a suggested color.
- **Delete tag** destructive button, `tagEditor.deleteButton`. Edit mode only. Opens the dialog, anchored to the button. On confirm the sheet closes.

**Bottom bar**
- **Add tag** ("Adicionar etiqueta") or **Save**, `tagEditor.saveButton`. Disabled when the name is invalid. Spinner while saving. Closes on success.

Files: `BelloHub/Screens/Tags/Sheets/TagEditorSheet.swift`, `BelloHub/Screens/Tags/Support/TagEditorMode.swift`, `BelloHub/Screens/Tags/Support/TagNameCheck.swift`, `BelloHub/Screens/Tags/Support/TagRules.swift`

#### Dialog: Delete "{tag}"? (Excluir "%@"?), TagDeletionDialog
- **Shots:** `tour-more-38-tag-delete-dialog`, `tour-more-39-tag-row-swipe`
**Entry points:** the row swipe, the menu item, the edit-mode minus, or the sheet's Delete tag.

**Message variants**
- "N people will lose this tag. Your list stays as it is." (plural)
- "Nobody has this tag. Your list stays as it is."
- "People who have this tag will lose it…" (when the count is unknown)

**Buttons**
- **Delete tag**, destructive, `tags.deleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.

File: `BelloHub/Screens/Tags/Sheets/TagDeletionDialog.swift`

---

### Import clients sheet (Importar %@), the frame
- **Shots:** none (see "Gaps" at the end)
**Entry points:**
- More › Import contacts (`more.importRow`)
- Clients tab toolbar import (`clients.importButton`, when the list isn't empty)
- Clients empty state (`clients.empty.importButton`)
- New client › "Import many at once" ("Importar de uma só vez"), `newClient.importRow`
- Integrations › Import contacts (`integrations.importButton`)

**Frame**
- Nav title "Import {clients}" ("Importar %@").
- The leading toolbar button changes by step:
  - **Cancel**, `importClients.cancelButton`, on Sources.
  - **Back** ("Voltar"), `importClients.backButton`, on Mapping and Choose. From Choose it goes to Mapping (spreadsheet) or Sources (contacts).
  - Nothing on Result.
- Steps fade between each other.
- The sheet can't be dismissed while it is working.
- **Unavailable state:** EmptyState `importClients.unavailable`, "Import is not available" / "Close the app and open it again…". Only when the region table fails.
- **Working overlay:** a dimmed screen with a large spinner, "Working…" ("Processando…"), `importClients.working`. It blocks touches while a file is read or the import saves.
- The system **contact picker** and **file importer** are presented from here, as is the **Paywall sheet**.

Files: `BelloHub/Screens/Clients/Import/ImportClientsView.swift`, `BelloHub/Screens/Clients/Import/ImportClientsFlowView.swift`, `BelloHub/Screens/Clients/Import/ImportWorkingOverlay.swift`, `BelloHub/Screens/Clients/Import/ImportClientsViewModel.swift`, `BelloHub/Screens/Clients/Import/Support/ImportStep.swift`, `BelloHub/Screens/Clients/Import/Support/ImportProblem.swift`

#### Step 1: Sources (Traga %@ com você.)
- **Shots:** `tour-more-41-import-sources-light`, `tour-more-42-import-sources`
**Entry points:** the first step when the sheet opens.

**Header**
- Title "Bring your {clients} with you.", `importClients.sources.title`.
- Subtitle "Names and phones will do. Records grow with every visit."

**Problem notice** (warning, `importClients.problem`)
- "Contacts are turned off". It comes with **Open Settings** ("Abrir Ajustes"), `importClients.openSettingsButton`.
- "Could not read that file": CSV under 20 MB, export to CSV.
- "That file has no rows".

**Source rows**
- **Phone contacts** ("Contatos do celular"), subtitle "Choose who to bring over", `importClients.source.contacts`.
  - Opens the system contact picker. Choosing nobody does nothing. If access is restricted, the contacts problem notice shows.
- **Spreadsheet** ("Planilha"), subtitle "A CSV file with name and phone", `importClients.source.spreadsheet`.
  - Opens the system file importer. Cancelling is not an error.

**Notes**
- Registration limit note, `registration.limitNote`, hidden on an unlimited plan: "Your first 10 client registrations are free…" plus "X of 10 free registrations used".
- "From Excel or Numbers? Export it as CSV first."
- Lock note: "Only the contacts you choose are read…"

Files: `BelloHub/Screens/Clients/Import/Steps/ImportSourcesView.swift`, `BelloHub/Screens/Clients/Import/Rows/ImportSourceRow.swift`, `BelloHub/Screens/Shared/Registration/RegistrationLimitNote.swift`

#### Step 2: Match the columns (Associe as colunas), spreadsheet only
- **Shots:** `tour-more-45-import-spreadsheet-mapping`, `tour-more-46-import-spreadsheet-mapping-scroll1`
**Entry points:** after a CSV is read successfully.

**Header**
- Title, `importClients.mapping.title`.
- File summary "clients.csv · N rows" ("N linhas"), `importClients.mapping.file`.
- Intro "Check each column. Rows with a problem are skipped."

**Controls**
- **First row has column titles** toggle, `importClients.mapping.headerToggle`. Changing it guesses the columns again.
- **Column menus**, one per field: Name ("Nome") `importClients.mapping.namePicker`, Last name ("Sobrenome") `importClients.mapping.lastNamePicker`, Phone ("Telefone") `importClients.mapping.phonePicker`, Email ("E-mail") `importClients.mapping.emailPicker`.
  - Menu items: "Not in the file" ("Não está no arquivo"), then each column by its title, or "Column N: {sample}" when it has none.
  - The columns start pre-guessed.

**Preview** ("Prévia")
- The first three rows: name (or "–"), then the phone, "No phone number", or the row's issue in red.
- Issues: "No name", "The name must have 2 to 60 characters", "The phone number is not valid", "The email is not valid".

**Required-missing:** with no name column, the preview is replaced by the info notice "Choose the column that has the names.", `importClients.mapping.needName`.

**Continue** ("Continuar"), `importClients.mapping.continueButton`. Disabled without a name column. Shows the working overlay.

Files: `BelloHub/Screens/Clients/Import/Steps/ImportMappingView.swift`, `BelloHub/Screens/Clients/Import/Rows/ImportColumnPickerRow.swift`, `BelloHub/Screens/Clients/Import/Rows/ImportPreviewRow.swift`, `BelloHub/Screens/Clients/Import/Support/ImportColumnOption.swift`

#### Step 3: Choose clients (Escolha %@)
- **Shots:** `tour-more-43-import-contacts-choose`, `tour-more-44-import-trial-menu`, `tour-more-47-import-spreadsheet-choose`
**Entry points:** after contacts are picked, or after Continue on Mapping.

**Empty state:** EmptyState "Nothing to import" / "Go back and choose another file or other contacts.", `importClients.choose.empty`.

**Header** (`importClients.choose.title`)
- Title "Choose {clients}".
- **Try a small group** menu ("Testar com poucos"), `importClients.trialMenu`. Items "First N new" ("Primeiros N novos"), `importClients.trial.<N>`:
  - Sizes 3, 5 and 10, each only when smaller than the number of new people.
  - Plus a size equal to the free registrations left, when that is useful.
  - The menu is hidden when there are no sizes to offer.
- **Select all / Clear** link ("Selecionar tudo / Limpar"), `importClients.selectAllButton`.

**Before you import card** ("Antes de importar")
- **Figures:**
  - New registrations ("Cadastros novos"), `importClients.plan.new`.
  - Already in your list (skipped), `importClients.plan.duplicates`. Shown when more than 0.
  - Free registrations left "X of 10", `importClients.plan.freeLeft`. Not shown on an unlimited plan.
  - Registered now (`importClients.plan.now`) and Waiting for a plan (`importClients.plan.waiting`). Shown when a plan is needed.
- **Outcome notice**, `importClients.plan.outcome`. One of:
  - "Everyone you chose is already in your list." (warning)
  - "Everyone new is registered now. Free registrations left afterwards: N." (info)
  - The partly-free warning
  - "Your 10 free registrations are used…" (warning)
  - "Your plan has no limit…" (info)
- **Unchecked note:** "Duplicates couldn't be checked yet…", `importClients.plan.unchecked`.

**People rows**, `importClients.row.<id>`
- Avatar, name, then the phone or "No phone number".
- The tag "Already in your list" ("Já está na sua lista") when it applies. Those people start unticked.
- A round check toggles the selection.

**Skipped section:** header "Entries skipped: N" (`importClients.skipped.title`), rows `importClients.skipped.<id>`
- Each row has an alert icon and a title: the name, "Row N" ("Linha N"), or "Contact without a name".
- Below the title, the reason in red.
- Footer: "Fix these in your file or contacts and import again."

**Bottom bar**
- Problem notice "Could not save the import", `importClients.problem`.
- "Selected: X of Y" ("Seleção: X de Y"), `importClients.selectionCount`.
- **Import N clients** ("Importar %@"), `importClients.importButton`. With nothing selected it reads "Choose at least one" and is disabled. Shows the working overlay.

Files: `BelloHub/Screens/Clients/Import/Steps/ImportChooseView.swift`, `BelloHub/Screens/Clients/Import/Cards/ImportPlanSummary.swift`, `BelloHub/Screens/Clients/Import/Rows/ImportEntryRow.swift`, `BelloHub/Screens/Clients/Import/Rows/ImportSkippedRow.swift`, `BelloHub/Screens/Clients/Import/Support/ImportPlan.swift`

#### Step 4: Result (N novos cadastros / Nada novo foi adicionado)
- **Shots:** `tour-more-48-import-spreadsheet-result`
**Entry points:** after a successful import.

**Hero**
- A success seal when anyone was registered. Otherwise an info icon.
- Title "N new registrations" or "Nothing new was added", `importClients.result.title`.
- Subtitle "Your {clients} list is up to date."

**Details card**
- "N already in your list", with "Same phone as someone in your list, or repeated in the file.", `importClients.result.duplicates`.
- "N entries skipped", with "No name, or a phone number or email that is not valid.", `importClients.result.malformed`.

**Plan card** (shown when some people were blocked)
- "N more need a plan" plus "Your free registrations are used. Choose a plan to add the rest.", `importClients.result.blocked`.
- "They weren't saved and nothing was charged…", `importClients.result.notSaved`.
- Problem notice, `importClients.problem`.
- **Import the rest (N)** ("Importar o restante (N)"), `importClients.result.importRestButton`. Shown when the plan is now unlimited.
- Otherwise **See plans** ("Ver planos"), `importClients.result.seePlansButton`. Opens the Paywall sheet.
  - When the paywall closes, usage is read again. If a plan is now active, the rest imports on its own and the toast "N more clients imported" ("Mais N clientes importados") appears.

**Bottom bar**
- **View {clients}** ("Ver %@"), `importClients.result.viewClientsButton`. Closes the sheet. From More it also switches to the Clients tab.

File: `BelloHub/Screens/Clients/Import/Steps/ImportResultView.swift`

## Gaps: reachable in the app, but this tour has no shot

These need a third walk, or a seed with the right data. A prototype must still cover them; the inventory above describes each one.

### Registrar atendimento

- **Menu-driven form controls.** The tour has no screenshot of these menus open:
  - Result picker "Como foi?" (`treatmentFlow.form.result`), and so the reaction variant of Saved: reaction card, Anotar uma reação, Agendar verificação, Lembrar amanhã (`treatmentFlow.saved.reactionNotice`, `logReaction`, `bookCheck`, `remindTomorrow`).
  - Next session "Voltar em" (`treatmentFlow.next.weeks`, `treatmentFlow.next.date`).
  - Plan picker (`visitForm.planPicker`): Ana has no plan in this seed.
- **"Igual ao último atendimento"** (`treatmentFlow.form.sameAsLastButton`) and **"Mais campos"** (`treatmentFlow.form.moreFields`): not offered for this seed and template.
- **Option list push** (`<field>.options`, more than 6 answers), with its swipe Edit/Delete and the option deletion dialog (`recordTemplate.optionDeleteConfirmButton`).
- **Close dialog "Manter este rascunho?"** is shot (`tour-treatment-28-close-dialog`). Its cancel, "Continuar escrevendo", is not drawn in the popover, so it does not show in the shot.
- **Photo tile menu** (type, visibility, delete), **form with a photo**, and **Escolher da galeria**: the tile was not found after Save in the photos walk. The visit walk does show photos (`tour-visit-10-photo-viewer`, `tour-visit-11-photo-compare`).
- **Camera** reference overlay toggle and opacity slider: these need an earlier photo of the client.
- **Saved:**
  - "Enviar cuidados" (`treatmentFlow.saved.sendAftercare`) needs a visit with an appointment.
  - The complete-booking card (`treatmentFlow.saved.completeBooking`) needs a booking whose time has come.
- **Booking link card:**
  - The question state (`treatmentFlow.booking.question`, several bookings today).
  - "Não é este agendamento" (unlink).
- **Close dialog "A última alteração não foi salva"** (`treatmentFlow.unsaved.*`): needs a failing save.
- **Locked form** (`visitForm.lockedNotice`): a finalized record opened after 24 h, through Adicionar foto on a locked visit.
- **Opening states:** loading, error, client missing.
- **Agenda:** the upcoming appointment shows no Registrar before its time. The missed one opened the flow (`tour-treatment-11-form-from-agenda`). The "Registrar agora?" dialog after Concluir is not shot.

### Visit details

- **Plan row** (`visitDetail.plan`): the seed visit has no plan.
- **"Vincular a um agendamento"** (`visitDetail.menu.linkBooking`) and its dialog: needs a same-day booking without a record.
- **"Complementar ou corrigir"** on an open, finalized visit: it was off screen in run 2. Run 1 has `detail-open-edit` (not copied). The locked case is shot (`tour-visit-16-correction-after-24h`).
- **Visit day sheet** (`visitDay.*`): not captured. `tour-visit-14-visit-day-sheet` shows the locked visit's header with its "Definir dia do atendimento" link (a record with no visit day), but the sheet did not open before the shot.
- **Photo detail sheet in Record history**, **Organize photos**: no unlinked photos in the seed.
- **Incident detail** (`incidentDetail.form`): the incident row in Record history is not tappable. It opens from the client record history.
- **Export:** the Shared step, after a real share.

### Client record

- **Photos section with content:**
  - Filters, compare mode with 2 picks, compare sheet (side by side and slider), viewer and its visibility menu.
  - The second run's photos step stopped (the notes field was lost after two photos). The same sheets are shot from the visit (`tour-visit-10`, `tour-visit-11`).
- **Important note card** (`clientProfile.important`): Ana has nothing flagged in this seed.
- **Habits no-show link**, **Plans section** (`clientProfile.plan.*`): there is no plan in this seed.
- **Hero photo menu** (`clientProfile.photoMenu.*`).
- **Edit client** sub-screens: tags list, archive or delete data dialogs, merge sheet.
- **Health:**
  - Answers picker (needs 2 or more forms).
  - Consent "Sobre o quê" menu open.
  - Discard dialogs.
  - Consent edit mode and its delete dialog.

### Mais › Clientes

- **Record fields edit/reorder mode** (`recordTemplate.editButton`): the button shows only with 2 or more custom fields, and the tour added one.
- **Field deletion dialog** from a swipe (`recordTemplate.deleteAction.*`): the swipe was not offered on the row tried. The dialog from the editor is shot (`tour-more-14-field-delete-dialog`).
- **Field editor:** the kind menu is shot (`tour-more-10`), and the options kind with two options typed is `tour-more-11`. Not shot: the Number kind with its unit field, the validation errors, and the discard dialog.
- **Personalization:**
  - Option rows, rename alert, swipe Archive/Delete, edit mode, the Arquivadas section.
  - This seed has no saved options; the empty list is shot.
- **Import:**
  - The contacts import result (only the spreadsheet result is shot, `tour-more-48`).
  - The paywall after free registrations.
  - The "Selecionar tudo" state.

## Not reachable in the simulator

- **Real camera preview, flash and framing guides:** the simulator has no camera. The tour uses the scripted camera (`-uiCamera scripted`), which shows a placeholder frame. The denied and unavailable states need a permission change or no camera.
- **Real dictation and on-device organizing:**
  - Voice is off in v1 builds. The tour uses `-uiVoice scripted`, which produces fixed English sample text: the review cards read in English.
  - The 3-minute wrap-up and 10-minute stop, and the "heard nothing" notice, need real speech.
- **System sheets:** the photo library picker, the document scanner ("Digitalizar papel", which needs VisionKit hardware), the file importer, the share sheet (export, photo share), the contacts picker, Settings ("Abrir Ajustes"), and phone calls ("Ligar").
- **Time-based states:**
  - The 24 h lock happening live, and an incident's 24 h edit window ending.
  - "Lembrar amanhã" also needs notification permission.
- **Error states that need failures:** load errors, save errors, storage full, and the services error notice.
