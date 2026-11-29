### Client record (Ficha da cliente)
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
File: `BelloHub/Screens/Clients/Profile/ImportantNoteCard.swift`
- **Shown when:** there is an important note, an allergy or a sensitivity. Rose wash, alert icon, title "Important to know" / "Importante saber".
- **Lines:**
  - "Allergies: …" / "Alergias: …"
  - "Sensitive: …" / "Sensibilidades: …"
  - The note text itself.
- **Behaviour:** read-only, one combined VoiceOver element `clientProfile.important`.

### Next step buttons
File: `BelloHub/Screens/Clients/Profile/ClientProfileView.swift` (container `clientRecord.nextStep`)
- **Rules:**
  - A booking today: primary "Register visit" / "Registrar atendimento" `clientRecord.registerButton`, nothing else.
  - A future booking: primary "Message about next visit" / "Mensagem sobre o próximo atendimento" `clientRecord.next.messageButton` (opens the appointment message sheet). Secondary "Register visit".
  - No booking: primary "Book next visit" / "Agendar próximo atendimento" `clientRecord.next.bookButton` (opens the New appointment sheet). Secondary "Register visit".
  - No booking, never seen, a booking link set up, client not archived: also a tertiary "Send your booking link" / "Enviar link de agendamento" `clientRecord.next.sendLinkButton` (opens the client message sheet with the booking link).
- **Register visit:** opens the visit flow full screen (`TreatmentFlowRequest`, a walk-in).

### Plans section
Files: `BelloHub/Screens/Clients/Profile/ClientPlansSection.swift`, `BelloHub/Screens/Clients/Profile/SessionPlanCard.swift`
- **Shown when:** she has at least one plan. Container `clientProfile.plans`.
- **Current plan card (sage):** `clientProfile.plan.<uuid>`, hint "Opens the plan" / "Abre o plano".
  - Title, then "Session 3 of 6 · every 4 weeks" / "Sessão 3 de 6 · a cada …".
  - When every session is done: "All N sessions done" / "Todas as N sessões feitas".
  - Tap: opens the Session plan screen (`ClientsRoute.sessionPlan`).
- **"Past plans (N)" / "Planos anteriores (N)":** disclosure group `clientProfile.plans.past`, collapsed by default.
  - Rows `clientProfile.pastPlan.<uuid>`: title, then "Finished · 4 of 6 done" / "… · 4 de 6 feitas", with a chevron. Tap opens the plan.

### Section picker (History / Photos / Info / Documents)
File: `BelloHub/Screens/Clients/Profile/ClientRecordSectionPicker.swift`
- **Control:** segmented control `clientRecord.sections`.
  - Segments: "History" / "Histórico", "Photos" / "Fotos", "Info" / "Informações", "Documents" / "Documentos".
  - History is selected by default.
- **Fallback:** when the words don't fit, or at the accessibility sizes, it becomes a menu row titled "Section" / "Seção" (`clientRecord.sections.menu`).

### History section (Histórico)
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
File: `BelloHub/Screens/Clients/Profile/ClientProfileView.swift`
- **Toolbar button** `clientRecord.menu`, spoken as "Actions" / "Ações". Items:
  - "Edit details" / "Editar dados" `clientRecord.menu.edit`: opens Edit client.
  - "New appointment" / "Novo agendamento" `clientRecord.menu.book`: opens the New appointment sheet.
  - "New treatment plan" / "Novo plano de tratamento" `clientRecord.menu.newPlan`: opens the Session plan screen with no plan.
  - "Send health form" / "Enviar ficha de saúde" `clientRecord.menu.sendHealthForm`: opens the client message sheet with the health form.
  - "Log a reaction" / "Anotar uma reação" `clientRecord.menu.incident`: opens the incident record sheet.
  - "Export record" / "Exportar ficha" `clientRecord.menu.export`: opens the export record sheet.

### Edit client (Editar cliente)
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
File: `BelloHub/Screens/Shared/Options/OptionAddSheet.swift`
- **Sheet:** medium or large detent, title "Add" / "Adicionar". The section name shows as a heading.
- **Toolbar:** Cancel `optionAdd.cancel` and Confirm `optionAdd.confirm` (disabled while the name is not valid).
- **Field** `optionAdd.field`, prompt "Type to search or create" / "Digite para buscar ou criar". Focused when the sheet opens.
- **Suggestion chips** `optionAdd.suggestion.<name>`: matching saved words. A tap uses the word as it is.
- **"Create “X”" / "Criar “X”" link** `optionAdd.create`: only for a new name.
- **"Keep it" / "Manter" segmented** `optionAdd.scope`: "Only this time" / "Só neste atendimento" or "Save to reuse" / "Salvar para reutilizar". Only for a new name, and only when saving is possible.
- **If "save for next time" fails:** toast "Couldn't save it for next time".

### Health and consents (Saúde e consentimentos)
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
File: `BelloHub/Screens/Health/Cards/ConsentsCard.swift` (folder `.healthForms`)
- **Header:** "Health forms" / "Fichas de saúde", plus "N records" / "N registros" when there are any.
- **Rows** `health.forms.<uuid>`: see the consent row. Tap opens the consent record sheet in edit mode.
- **Empty** `health.forms.empty`: "No health form kept yet. Add a photo or file of the one you signed with the client."
- **"+ Add health form" / "Adicionar ficha de saúde"** `health.addFormButton`: opens the consent record sheet, new, kind Health form.
- **Footnote** `health.forms.footnote`: "Your own paper forms. The app has no health questions of its own…"

### Review line
File: `BelloHub/Screens/Health/Components/HealthReviewLine.swift` (`health.review`)
- **Shown when:** a dated health form exists.
- **Content:** "Review every N months" / "Revisar a cada …", then one of:
  - "Up to date" / "Em dia" chip with "Next review on {date}".
  - "Review due" / "Revisão pendente" chip with "Was due on {date}".
  - "This form has no date."

### Health form answers (Respostas da ficha de saúde)
Files: `BelloHub/Screens/Health/Cards/HealthHistoryCard.swift`, `BelloHub/Screens/Health/Rows/HealthAnswerRow.swift` (container `health.answers`)
- **Section header:** "Health form answers".
- **Form picker** (only with more than one form): menu row "Form" / "Ficha de saúde" `health.answers.picker`, one choice per form date (or "Undated" / "Sem data"), newest first.
- **Minor notice** `health.minorNotice`: "Filled in for someone under 18", "A parent or guardian answered…"
- **Answer rows** `health.answer.<key>`: question, then the answer.
  - Answers: Yes / No / None / "Not answered" (the last in grey).
  - Minor name row `health.minorName`: "Name of the young person".
- **Footer** `health.reportedBy`: "Reported by {name} · date" / "Respostas de …", or "Filled in by you · date". Read-only.

### Consents card (Consentimentos)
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
Files: `BelloHub/Screens/Health/Cards/PatchTestCard.swift`, `BelloHub/Screens/Health/Rows/PatchTestRow.swift`
- **Header:** "Patch test log", plus "N records".
- **Rows** `health.patchTest.<uuid>`, hint "Opens this patch test to change it.":
  - Product, then "date · area, 24 hr".
  - Result chip: "No reaction" / "Sem reação" (green), "Mild reaction" / "Reação leve" (amber), "Reaction" / "Reação" (red).
  - Tap: opens the patch test sheet in edit mode.
- **Empty** `health.patch.empty`: "No patch tests yet." / "Nenhum teste de alergia ainda."
- **"+ Record patch test" / "Registrar teste de alergia"** `health.recordPatchTestButton`: opens a new patch test sheet.

### Consent record sheet (New consent / New health form)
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
File: `BelloHub/Screens/Shared/Confirmation/DiscardChangesDialog.swift`
- **Used by:** Edit client, the Knowledge editor, the consent sheet and the patch test sheet. It opens from their Cancel or Close button.
- **Content:** "Discard your changes?" / "Descartar as alterações?"
- **Buttons:**
  - "Discard" / "Descartar", destructive, with the caller's identifier.
  - "Keep editing" / "Continuar editando".