# Records and visits: rows, decisions and proof

Branch `flow/w8-records`. One row per board and per requirement; `scripts/check-prototype-rows.py` reads this file.
Boards with the tag "hoje" show the app before the change, so they need no row of their own.

## Decisions (drafts; the coordinator numbers them)

| Draft | Decision | Why |
|---|---|---|
| R-D1 | Remembered lines are a new optional list on the client (`rememberedLines`), next to the Observation text, which is never rewritten. | No loss and no migration: old stores open as they are; the old text reads as one line with no date. |
| R-D2 | One new-field sheet for every door; the door fixes the place (about the client or each visit) and gets the created field back. | Boards 8E, 8F, 7C, 10I and 14G are the same sheet; a second version would drift. |
| R-D3 | Toasts never carry a client's name: "Salvo em Sobre Marina" reads "Salvo em Sobre". | Rule of docs/06 and the coordinator's limits. |
| R-D4 | The Add button of the new field sheet sits in the toolbar. In edit, the options stay a list inside the sheet. | Native place; it stays reachable above the keyboard. |
| R-D5 | A line remembered from a visit is dated on the visit day, not on the day of the tap. | It says since when it is true. |
| R-D6 | The tab is "About" / "Sobre". Italian, German, Hindi and Arabic keep the words they had for Information. | Those words already mean this, and fit the tab. |
| R-D7 | "Appears in": all services on is stored as no limit. None on cannot be confirmed; the sheet says to switch the field off. | A field that shows nowhere is a field switched off. |
| R-D8 | Summary before the visit: allergies and sensitivities are always whole. Of the rest, two lines each, then "See N more in About". The newest dated line comes first. | Safety first, ten seconds to read (9D). |
| R-D9 | The top of the record does not repeat what to remember today. | The record already has the About tab; the top stays short (14A). |
| R-D10 | A completed booking newer than the last written visit, with nothing written, shows as "Last time"; the last written one follows as "Last record". | Nothing is invented and nothing is lost (9F). |
| R-D11 | "Last time" has at most three lines; photos are one tap away. | Ten seconds to read. |
| R-D12 | On a first visit the health form is offered once, in the summary. | One step only (9E). |
| R-D13 | Options to remember come from the reaction, the result, the products and her own fields: short, single lines, eight at most, never what About already says. The line keeps the field name ("Reaction: Mild stinging"). | A bare "Mild stinging" says nothing months later. |
| R-D14 | On "Visit saved" the confirmation is a line in the card with Undo. From the details it is a toast with Undo when the sheet closes. | The card is still on screen in the first case, gone in the second. |
| R-D15 | The note has its own sheet, line by line. The lists editor no longer edits it. | One place per thing; a dated line is never rewritten by a text box. |
| R-D16 | The lists editor reads the client again before saving. | A line kept meanwhile (another device, another screen) is not overwritten. |
| R-D17 | Removing a line of the note is done at once, with Undo. Corrections wait for Save. | Board 14F asks for no question before. |
| R-D18 | History lines read "date, then the word for what it is" for every kind of line. | Board 14B; one form for all. |

## Boards

## Boards

| Code | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| 8B | Aba Sobre o cliente. A linha sob as abas diz quando você preenche e onde aparece. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8B | open |
| 8C | Aba Em cada atendimento. O que o app pergunta a cada vez que você registra. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8C | open |
| 8E | Novo campo, sobre o cliente. A mesma tela, por qualquer porta. O lugar já vem escolhido pela porta. | board, proposta | BelloHub/Screens/Shared/RecordFields/NewRecordFieldSheet.swift, BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | board-8E, RecordTemplateViewModelToastTests | open |
| 8F | Novo campo, em cada atendimento. O mesmo, com o lugar do dia. O app não pergunta nada. | board, proposta | BelloHub/Screens/Shared/RecordFields/NewRecordFieldSheet.swift, BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | board-8F | open |
| 8G | Editar um campo. A mesma tela para as duas abas. "Em uso" é novo nos campos sobre o cliente. | board, proposta | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | board-8G | open |
| 8H | Mudar a ordem. Arraste pela alça, ou segure e use o menu. Já funciona assim. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8H | open |
| 8I | Desligar um campo. Hoje, nos campos sobre o cliente, só dá para excluir. Precisa do seu sim (escolha 5). | board, nova | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift, BelloHub/Screens/RecordTemplate/RecordTemplateViewModel.swift | board-8I | open |
| 8K | Opções salvas. Os mesmos dois grupos de O que anotar. | board, proposta | BelloHub/Screens/Personalization/SavedAnswersContentView.swift | board-8K | open |
| 8L | Mudar uma opção. Trocar uma palavra não mexe no que já foi escrito. | board, não muda | BelloHub/Screens/Personalization/Sheets/SavedAnswerEditSheet.swift | board-8L | open |
| 8M | Campo novo, sobre o cliente. Entra no fim da lista e já aparece em Sobre, na ficha de cada cliente. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8M | open |
| 8N | Campo novo, em cada atendimento. Já aparece no próximo atendimento que você registrar. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8N | open |
| 8O | Excluir: confirmar. Pergunta antes, e oferece desligar, que é mais leve. | board, proposta | BelloHub/Screens/RecordTemplate/Sheets/FieldDeletionDialog.swift | board-8O | open |
| 8P | Campo desligado, na ficha. O valor antigo continua, marcado. Só não aparece mais para preencher. | board, nova | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift, BelloHub/Screens/Shared/RecordFields/View+RecordFieldEditor.swift | board-8P, ClientFieldRowsTests | open |
| 8Q | Em quais serviços aparece. Ligue e desligue num toque. Já existe em cada campo do atendimento. | board, proposta | BelloHub/Screens/RecordTemplate/Sheets/FieldServicesSheet.swift | board-8Q | open |
| 9A | Início. O cartão de hoje ganha três linhas: o que é importante e como foi a última vez. Hoje ele não mostra nada disso. | board, proposta | BelloHub/Screens/Home/Cards/HomeNextVisitCard.swift | board-9A, testHomeShowsWhatMattersAndOpensTheSameSummary, HomeCardsSnapshotTests | open |
| 9B | Agenda. A visita já mostra "Para lembrar" quando há algo. Tocar abre o resumo. | board, não muda | BelloHub/Screens/Calendar/CalendarContentView.swift | board-9B | open |
| 9C | Agendamento, com o resumo. O resumo fica no topo, em ordem: alergias, o que lembrar, última vez. Hoje essas partes ficam espalhadas pela tela. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift, BelloHub/Screens/Shared/Client/BeforeVisit/BeforeVisitCard.swift | board-9C, BeforeVisitSummaryTests | open |
| 9D | Muita coisa para lembrar. Alergias aparecem sempre inteiras. O resto mostra as duas primeiras linhas e quantas faltam. | board, proposta | BelloHub/Screens/Shared/Client/BeforeVisit/BeforeVisitCard.swift | board-9D, BeforeVisitSummaryTests | open |
| 9E | Primeira vez. Sem histórico, a tela diz isso e oferece um passo só. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift | board-9E, testHomeShowsWhatMattersAndOpensTheSameSummary | open |
| 9F | Nada anotado na última vez. Não inventa nada. Dá para anotar aquele dia, se ainda lembrar. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift | board-9F, BeforeVisitSummaryTests | open |
| 9G | App bloqueado. Nenhum nome e nenhuma alergia aparecem antes de desbloquear. | board, não muda | BelloHub/Screens/Locked/LockedView.swift | board-9G, LockUITests | open |
| 10B | Registrar atendimento. No topo, Sobre Marina é só para ler. Embaixo, só o que é de hoje. Usar como base já existe. | board, proposta | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift, BelloHub/Screens/Shared/Client/BeforeVisit/AboutClientStrip.swift | board-10B | open |
| 10C | Os campos do dia. Opções prontas, um toque cada. Vêm da sua profissão e do que você já usou. | board, não muda | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift | board-10C | open |
| 10D | O fim do formulário. "Lembrar na próxima vez" vale uma vez e já existe. "Novo campo" aqui é novo: hoje só em Mais. | board, proposta | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift | board-10D | open |
| 10G | Usar como base. Copia do último atendimento do mesmo serviço. Você confere antes de finalizar. | board, não muda | BelloHub/Screens/Records/Visit/ReuseVisitSheet.swift | board-10G, VisitReuseTests | open |
| 10H | Ler Sobre Marina sem sair. Abre por cima. O rascunho fica onde está. | board, proposta | BelloHub/Screens/Shared/Client/BeforeVisit/AboutClientSheet.swift | board-10H, testReadingAboutAndMakingAFieldKeepWhatSheWrote, TreatmentFlowNewFieldTests | open |
| 10I | Novo campo, aqui mesmo. A mesma tela de O que anotar. Criado aqui, vale para este e para os próximos atendimentos. | board, nova | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift, BelloHub/Screens/Shared/RecordFields/NewRecordFieldSheet.swift | board-10I, testReadingAboutAndMakingAFieldKeepWhatSheWrote | open |
| 10J | O campo novo no formulário. Aparece onde fez falta e continua nos próximos. Nada do que você escreveu se perde. | board, nova | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift, BelloHub/Screens/Treatment/TreatmentFlowViewModel+NewField.swift | board-10J, TreatmentFlowNewFieldTests | open |
| 10K | Falta um campo necessário. O app leva até o que falta. Só o que você marcou como necessário trava. | board, não muda | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift | board-10K | open |
| 10L | Sair no meio. O rascunho fica salvo. Dá para terminar depois. | board, não muda | BelloHub/Screens/Treatment/TreatmentFlowHost.swift | board-10L | open |
| 10M | Voltar depois. Ligação, outro cliente, bateria: o rascunho espera no Início e na ficha. | board, não muda | BelloHub/Screens/Home/Cards/HomeRecordsCard.swift | board-10M | open |
| 10N | De onde parou. Tudo como você deixou, mesmo se o app fechou. | board, não muda | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift | board-10N, TreatmentDraftTests | open |
| 10O | Sem internet. Sem internet nada muda: tudo é salvo neste iPhone. | board, não muda | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift | board-10O | open |
| 10P | Não deu para salvar. O app tenta de novo e não fecha sem avisar. | board, não muda | BelloHub/Screens/Treatment/Form/VisitAutosaveStatus.swift | board-10P, TreatmentFlowSaveBeforeLeavingTests | open |
| 10Q | Atendimento salvo. O cartão é novo e não atrapalha: nada vem marcado e Concluir está sempre ali. O que já está em Sobre Marina não é oferecido. | board, proposta | BelloHub/Screens/Treatment/Steps/SavedStepView.swift, BelloHub/Screens/Shared/RememberAlways/RememberAlwaysCard.swift | board-10Q, RememberCandidatesTests, RememberAlwaysViewModelTests | open |
| 10R | Um toque, lembrado. Vira uma linha em Observação, que já aparece antes de todo atendimento. Novo: a data da linha. | board, proposta | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysCard.swift | board-10R, testAfterSavingOneTapRemembersAndUndoTakesItOut | open |
| 10S | Escrever o que lembrar. Para quando nenhuma opção diz tudo. Uma frase basta. | board, nova | BelloHub/Screens/Shared/RememberAlways/RememberWriteSheet.swift | board-10S, RememberAlwaysViewModelTests | open |
| 10T | Desfeito. Tocar de novo, ou em Desfazer, tira a linha de Sobre Marina. | board, nova | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysCard.swift | board-10T, RememberAlwaysViewModelTests | open |
| 10U | Não deu para lembrar. Uma falha aqui não mexe no atendimento. | board, nova | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysCard.swift | board-10U, RememberAlwaysViewModelTests | open |
| 10V | Detalhes do atendimento. O título diz o dia. Hoje é só "Atendimento". | board, proposta | BelloHub/Screens/Records/Visit/VisitDetailContentView.swift | board-10V | open |
| 10W | Menu dos detalhes. Uma linha nova no menu que já existe, para quem só lembrou depois. | board, proposta | BelloHub/Screens/Records/Visit/VisitDetailContentView.swift | board-10W | open |
| 14A | Ficha, o topo. O mesmo resumo do agendamento, menor. "Última vez" é novo aqui. | board, proposta | BelloHub/Screens/Clients/Profile/ClientProfileView+BeforeVisit.swift | board-14A | open |
| 14B | Histórico. Ícone, data e a palavra Atendimento: dá para saber o que é cada linha. | board, proposta | BelloHub/Screens/Clients/Profile/History/RecordTimelineLine.swift, BelloHub/Screens/Shared/ClientRecord/VisitTimelineCard.swift | board-14B, RecordTimelineBuilderTests | open |
| 14C | Sobre Marina. Proposta para a aba Informações de hoje. O ícone da pessoa marca o que vale sempre. Tocar numa linha corrige. | board, proposta | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-14C | open |
| 14D | Depois de "Lembrar sempre". A linha nova, com a data. Aparece em Importante saber no próximo atendimento. | board, proposta | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift, BelloHub/Screens/Records/Visit/VisitDetailViewModel+Remember.swift | board-14D, VisitDetailViewModelTests | open |
| 14E | Corrigir ou tirar. Cada linha pode ser corrigida ou tirada. A data é nova: hoje a observação é um texto só. | board, proposta | BelloHub/Screens/Clients/Profile/Info/ClientNoteSheet.swift | board-14E, ClientNoteViewModelTests | open |
| 14F | Tirado, com desfazer. Sem pergunta antes: dá para desfazer. O atendimento daquele dia não muda. | board, nova | BelloHub/Screens/Clients/Profile/Info/ClientNoteSheet.swift, BelloHub/Screens/Clients/Profile/Info/ClientNoteViewModel.swift | board-14F, testALineOfTheNoteIsTakenOutAndComesBackWithUndo, ClientNoteViewModelTests | open |
| 14G | Novo campo, dentro da ficha. Criado aqui, vale sempre, para todos os clientes. A mesma tela das outras portas. | board, nova | BelloHub/Screens/Clients/Profile/ClientAboutPresenter.swift, BelloHub/Screens/Shared/RecordFields/NewRecordFieldSheet.swift | board-14G, testAFieldMadeInTheRecordIsThereToFillAndKeepsTheAnswer | open |
| 14H | O campo novo em Sobre. Já pronto para preencher. | board, nova | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-14H, testAFieldMadeInTheRecordIsThereToFillAndKeepsTheAnswer | open |
| 14I | Preencher. Um campo por vez. | board, não muda | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift | board-14I | open |
| 14J | Salvando. A tela só fecha quando o dado estiver guardado. | board, nova | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift | board-14J | open |
| 14K | Não deu para salvar. Hoje a tela fecha antes e o dado se perde. | board, proposta | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift | board-14K, ClientProfileViewModelTests | open |
| 14L | Sair sem salvar. A mesma pergunta do resto do app. Hoje o X fecha sem perguntar. | board, nova | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift | board-14L | open |
| 14M | Guardado. Volta para o lugar onde você estava. | board, proposta | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-14M, ClientProfileViewModelTests | open |
| 14N | Ficha nova, nada anotado. Os campos já vêm prontos. Preencha só o que souber. | board, proposta | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-14N | open |
| 14O | Um atendimento antigo. Depois de 24 horas só muda por correção. Lembrar sempre continua livre. | board, proposta | BelloHub/Screens/Records/Visit/VisitDetailContentView.swift | board-14O | open |
| 14P | Menu de um atendimento antigo. O mesmo menu, com Lembrar sempre no alto. | board, proposta | BelloHub/Screens/Records/Visit/VisitDetailContentView.swift | board-14P | open |
| 14Q | Lembrar sempre, depois. As opções são o que foi anotado naquele dia. O atendimento não muda. | board, nova | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysSheet.swift | board-14Q, RememberAlwaysViewModelTests | open |
| 14R | Corrigir um atendimento bloqueado. O original não muda. A correção entra como nova linha. | board, não muda | BelloHub/Screens/Records/History/RecordCorrectionSheet.swift | board-14R, VisitDetailViewModelTests | open |
| 13D | Escuro: antes de atender. O aviso de alergia continua o mais forte da tela. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift | board-13D | open |
| 13E | Escuro: atendimento salvo. O cartão opcional fica calmo; Concluir é o mais claro. | board, proposta | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysCard.swift | board-13E | open |
| 13I | Letra grande: O que anotar. As duas abas ficam uma embaixo da outra. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-13I | open |
| 13J | Letra grande: antes de atender. Alergias primeiro, inteiras. O resto rola para baixo. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift | board-13J | open |
| 13N | Árabe: O que anotar. Texto de exemplo. A palavra árabe para "ficha" é a maior mudança e pode ser uma etapa à parte. | board, proposta | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-13N | open |
| 13O | Árabe: antes de atender. Ícones à direita, texto da direita para a esquerda. | board, proposta | BelloHub/Screens/Appointments/Components/AppointmentBeforeVisitSection.swift | board-13O | open |

## Requirements

| Code | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| F4.2 | The field area must make the client-versus-visit distinction visible before creation, including where the result will be read. Avoid asking users to u | requirement | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift, BelloHub/Screens/Shared/RecordFields/FieldPlaceNotice.swift | board-8E, board-8F | open |
| F4.3 | The client record keeps History, Photos, Information and Documents discoverable, respecting the shared section switcher's current text-size behavior. | requirement | BelloHub/Screens/Clients/Profile/ClientRecordSectionPicker.swift, BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-14C, ClientRecordSnapshotTests | open |
| F5.1 | New fields start in the context chosen by the user. Expose field name/type and essential input first; retain service applicability, required-before-fi | requirement | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | board-8E, RecordTemplateViewModelToastTests | open |
| F5.2 | Retain current five field kinds and reusable option controls. Use explicit reorder controls with accessible alternatives. Hiding or removing a definit | requirement | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift, BelloHub/Screens/RecordTemplate/Sheets/FieldDeletionDialog.swift | board-8H, board-8O | open |
| F5.3 | Avoid empty field walls: keep a modest relevant default, progressively reveal additions, and expose Add field where the professional needs it. Never a | requirement | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift, BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-10D, board-14N | open |
| F5.4 | Client-field Save currently calls a void callback that starts an async task and dismisses the sheet immediately. Correct this: keep the typed value an | requirement | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift, BelloHub/Screens/Clients/Profile/ClientProfileViewModel+Fields.swift | board-14J, board-14K, ClientProfileViewModelTests | open |
| F5.5 | Visit recording needs a clear “saved here” destination. After saving, the existing completion/return path should make it easy to open that visit's det | requirement | BelloHub/Screens/Treatment/Steps/SavedStepView.swift | board-10Q, board-10V | open |
| F5.6 | Verify repeated visits keep separate values, and changing a definition or reusable answer never silently rewrites past sessions. Do not backfill unkno | requirement | BelloHub/Models/Record/RecordCurrentValues.swift | RecordCurrentValuesTests, ClientFieldRowsTests | open |
| F5a.1 | More: the existing compact settings rows, with short role-based subtitles only where they resolve ambiguity. Avoid another configuration dashboard bet | requirement | BelloHub/Screens/More/MoreView.swift | MoreUITests | open |
| F5a.2 | Field configuration: visible Client / Visit scope, relevant profession only when needed, active fields and a clear Add field action. Field creation st | requirement | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8B, board-8C | open |
| F5a.3 | Client record: compact identity, essential Important to know and relevant news, then the familiar content switch. No pile of identical score/booking/p | requirement | BelloHub/Screens/Clients/Profile/ClientProfileView.swift, BelloHub/Screens/Shared/Client/BeforeVisit/BeforeVisitCard.swift | board-14A | open |
| JA-A | A new esthetician distinguishes client field, visit field, client form, reusable option and tag without being | requirement | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | board-8B, board-8C, board-8K | open |
| JA-B | Create a field for a person, fill it, find it under Information, mark it important, change the definition without | requirement | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift, BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift | testAFieldMadeInTheRecordIsThereToFillAndKeepsTheAnswer, ClientFieldRowsTests | open |
| JA-C | Record two visits with different custom values, find each in History, and retain prior details after edits or | requirement | BelloHub/Screens/Clients/Profile/History/RecordTimelineLine.swift | board-14B, RecordCurrentValuesTests | open |
| JA-O | Sign-out, lock, background, account change, process termination and iCloud/version arrival preserve the intended | requirement | BelloHub/Screens/Treatment/TreatmentFlowViewModel+Draft.swift, BelloHub/Managers/Persistence/SwiftDataClientRecordRepository+Clients.swift | TreatmentDraftTests, LockUITests, VaultUpgradeTests | open |
| JA-P | Visual checks cover English and pt-BR plus stress languages such as German and Arabic; all fourteen languages | requirement | BelloHub/SupportFiles/Localizable.xcstrings | board-13D, board-13I, board-13N, NavigationTitleFitTests | open |
| R01 | A field editor closes before its asynchronous save finishes | requirement | BelloHub/Screens/Clients/Profile/Info/ClientFieldFillSheet.swift, BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | board-14J, board-14K, RecordTemplateViewModelToastTests | open |
| R11 | Saved answers versus received answers can be mistaken for the same data | requirement | BelloHub/Screens/Personalization/SavedAnswersContentView.swift | board-8K | open |
| R12 | Field configuration versus field value needs scope cues | requirement | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift, BelloHub/Screens/Shared/RecordFields/FieldPlaceNotice.swift | board-8E, board-8F | open |
| R14 | Timeline and form comparison have different baselines | requirement | BelloHub/Screens/Clients/Profile/History/RecordTimelineLine.swift | board-14B, RecordTimelineBuilderTests | open |
| M1 | A vault, defaults and drafts written by main (PR #24) open in the new app with every client, visit, photo, form, link and answer intact: an upgrade te | requirement | BelloHub/Models/Client/Client.swift | VaultUpgradeTests | open |
| M2 | Export, backup, client merge, client deletion and account deletion carry or remove every new piece of data | requirement | BelloHub/Models/Client/ClientMerger.swift, BelloHub/Models/Export/ExportBundleBuilder.swift | ClientRememberedLinesDataTests, RecordExportSelectorTests | open |
| M3 | No new data leaves the iPhone; nothing new in logs, analytics, notifications or URLs | requirement | BelloHub/Models/Client/ClientSensitiveFields.swift | VaultEncryptionTests, RememberAlwaysViewModelTests | open |
| F3.1 | The seven concepts (client field, visit field, form question, health form, reusable option, tag, indicator) keep their own meaning, place and filler everywhere | requirement | BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift, BelloHub/Screens/Personalization/SavedAnswersContentView.swift | board-8B, board-8K | open |
| F3.2 | Defining a field or a form fills nothing and changes no history; an answer changes a record only after explicit review and confirmation | requirement | BelloHub/Screens/Shared/RememberAlways/RememberAlwaysViewModel.swift | RememberAlwaysViewModelTests | open |
| F3.3 | Copywriter and translator in fourteen localizations; her client/patient word; options never called client replies | requirement | BelloHub/SupportFiles/Localizable.xcstrings | NavigationTitleFitTests, SecondaryTextFitTests | open |
| F12.1 | One clear primary action, natural sheet sizes, stable return, kit controls, existing motion | requirement | BelloHub/Screens/Treatment/Steps/VisitFormStepView.swift, BelloHub/Screens/Treatment/Steps/SavedStepView.swift | board-10Q | open |
| F12.2 | Small, standard and large iPhone, light and dark, large text, Increase Contrast, Reduce Motion, long names, long numbers, empty and full records | requirement | BelloHub/Screens/Shared/Client/BeforeVisit/BeforeVisitCard.swift, BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift | board-13D, board-13J, ClientRecordSnapshotTests | open |
| F12.3 | VoiceOver, keyboard, Switch Control and Voice Control: distinct meanings, no drag-only action, focus kept, contrast measured, no green/red score cards | requirement | BelloHub/Screens/Clients/Profile/Info/AboutClientCard.swift, BelloHub/Screens/RecordTemplate/RecordTemplateContentView.swift | ClientAboutUITests, PaletteContrastTests | open |
