### More › Clients section (Mais › seção de clientes)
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
**Entry points:** shown when she has no profession yet (workspace not read).
- EmptyState `recordTemplate.empty`. Sliders icon. Title "Nothing to set up yet". Message "Your fields show here once your workspace is ready."
- **Try again** ("Tentar novamente") primary button, `recordTemplate.empty.retryButton`.

#### State: load error notice
- ErrorNotice `recordTemplate.error` at the top of the list: "Couldn't open your record fields. Unlock your iPhone and try again." ("Não foi possível abrir os campos do registro…").
- **Dismiss** button ("Fechar").
- The same notice also shows the save failure ("Couldn't save this change. Check your iPhone's storage…") after a failed form save or delete, or when there is no toast service.

#### State: services error notice
- ErrorNotice `recordTemplate.servicesError`: "We could not read your services, so fields can't be limited to some of them for now." ("Não conseguimos ler seus serviços…").
- **Try again** button ("Tentar novamente"). It reloads the services.
- While services are unavailable, the Services swipe and menu actions are hidden.

#### Profession picker (chips)
- A horizontal scroll of chips, one per profession, named from the catalog. Shown only when she has more than one profession.
- Each chip: `recordTemplate.profession.<professionID>`, with a selected style and the isSelected trait. Tapping one switches every section below to that profession.

#### Section: Treatment record (Registro de atendimento), the standard fields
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
**Entry points:** toolbar Edit (`recordTemplate.editButton`).
- Drag handles on the custom fields only (`onMove`).
- A red minus delete control on custom rows. It opens the Field deletion dialog and never deletes directly.
- The button reads "Done" to exit.

#### Section: Needed to finalize (Necessários para finalizar), the required fields
- Shown only when at least one field is on.
- **One toggle per enabled field** (standard and custom, in form order), `recordTemplate.required.<key>`.
- **Footer:** "Drafts still save without them." ("Rascunhos são salvos mesmo sem eles.")

#### Section: Before the first visit (Antes da primeira visita), intake
- **Health history** ("Histórico de saúde"), `recordTemplate.intake.healthHistory`. Hint: "Allergies, medication and conditions, asked by link".
- **Consents** ("Consentimentos"), `recordTemplate.intake.consentForm`. Hint: "Noted as signed or not; the paper is signed with you".
- **Patch test log** ("Registro de teste de alergia"), `recordTemplate.intake.patchTestLog`. Hint: "Record date, product and result".

#### Forms row
- NavigationLink **Edit forms** ("Editar formulários"), `recordTemplate.formsRow`. Subtitle "Health form questions". Pushes Forms.

---

### New field / Edit field sheet (Novo campo / Editar campo), FieldEditorSheet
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
**Entry points:** Cancel with unsaved changes.
- **Discard** ("Descartar"), destructive, `fieldEditor.discardButton`. Closes the sheet.
- **Keep editing** ("Continuar editando"), cancel role.
- File: `BelloHub/Screens/Shared/Confirmation/DiscardChangesDialog.swift`

---

### Dialog: Delete "{field}"? (Excluir "%@"?), FieldDeletionDialog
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
**Entry points:** the visit form's option lists only (TreatmentOptionActions in `BelloHub/Screens/Treatment/Form/TreatmentOptionActions.swift`). It is used when deleting a written field's quick answer, or a choice of her own field. It is not used inside Record fields.

**Content and buttons**
- Message: "It won't show in new visits; saved records keep it." ("Não aparece mais nos próximos atendimentos; os registros salvos não mudam.")
- **Delete option** ("Excluir opção"), destructive, `recordTemplate.optionDeleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.
- Anchored to the row.

File: `BelloHub/Screens/RecordTemplate/Sheets/FieldOptionDeletionDialog.swift`

---

### Forms (Formulários), health form questions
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
**Entry points:**
- Tap an active option row in Personalization.
- Also used from the client knowledge lists and the visit form.

**Controls**
- Message: "Records already written keep the old words."
- **Text field**, pre-filled, `personalization.renameField`.
- **Cancel**.
- **Save** ("Salvar"), `personalization.renameSaveButton`.

#### Dialog: Delete "{option}"? (Excluir "%@"?)
**Entry points:** the Delete swipe or menu item on active or archived rows. Anchored to the row.

**Content and buttons**
- Message: "Records already written keep their words." ("Os registros já feitos mantêm as palavras.")
- **Delete**, destructive, `personalization.deleteConfirmButton`.
- **Cancel**, `deletionDialog.cancelButton`.

#### Alert: Not saved (Não foi salvo)
**Entry points:** shown after a failed add, rename, move, archive, restore or delete.

**Content and buttons**
- Messages:
  - ""X" is already in this list." (""%@" já está nesta lista.")
  - "The change could not be saved. Try again."
- **Close** ("Fechar").

Files for these three: `BelloHub/Screens/Personalization/Sheets/SavedOptionEditing.swift`, `BelloHub/Screens/Shared/Confirmation/DeletionDialog.swift`

---

### Tags (Etiquetas)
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