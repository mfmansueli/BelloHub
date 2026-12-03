# Forms stream: rows and proof (wave 8, December 2026)

Plan: docs/plans/prototype-to-app-2026-12.md. Boards: design/prototype/app/proposals/forms-2026-12. A row without proof is not done.

## Boards

| Board | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| 1B | Mais, grupo Clientes: Cada linha diz para que serve. "O que anotar" fica para quando você quiser mudar. | refined | MoreView.swift | board-1B | done |
| 1C | Formulários, ainda vazio: Sem nenhum formulário seu, os modelos ficam à vista. | refined | FormsLibraryList.swift | board-1C, FormsSnapshotTests | done; as drawn ("Usar" at the end of its row) |
| 1E | Formulários: Os seus primeiro. Tocar abre a página do formulário. Os modelos ficam no +. | refined | FormsLibraryList.swift, FormLibraryRow.swift | board-1E, FormsLibraryViewModelTests, FormsSnapshotTests | done |
| 1F | Botão +: Um toque abre as duas escolhas: começar do zero ou de um modelo. | refined | FormsLibraryContentView.swift, FormTemplateMenuItems.swift | board-1F, FormsUITests | done |
| 1H | Montar: "Rascunho salvo" fica no topo. "Salvar" e "Testar" sempre à mão. | refined | FormBuilderContentView.swift, FormBuilderQuestionsSection.swift, NumberBadge.swift | board-1H, FormBuilderViewModelTests, FormBuilderDraftTests | done; as drawn, with Save orange in the bar. Kept by rule: the system bar buttons (system look); questions show whole (D110). Kept function not drawn: the description, last on the page |
| 1I | Uma pergunta: Tipo, opções, pontos e "necessária" numa tela só. Arraste pela alça para mudar a ordem das opções. | refined | FormQuestionEditorSheet.swift, FormOptionRow.swift, FormPointsField.swift | board-1I, FormsUITests, FormsSnapshotTests | done; as drawn. Kept by rule: the points keep the field border (contrast) |
| 1J | Ordenar as perguntas: Segure uma pergunta. Também dá para arrastar; o menu ajuda quem usa leitor de tela. | new | FormOrderSheet.swift, FormBuilderQuestionsSection.swift | board-1J, FormBuilderRulesTests | done; as drawn (moves first). "Move to top" stays in the menu from three questions (function) |
| 1K | Pontos: indicador e faixas: Nomes neutros, escritos por você. Sem verde, sem vermelho, sem diagnóstico. | refined | FormIndicatorEditorSheet.swift, FormRangeCard.swift | board-1K, FormsUITests, CustomFormRulesTests | done; as drawn. Kept by rule: native stepper (system look); "4–7 points" is the copywriter's wording. Switching points off and adding an indicator are at the foot of this sheet (functions) |
| 1L | Faixa que ninguém alcança: Hoje o app aceita e a faixa nunca aparece. Agora ele avisa no lugar certo. | refined | FormRangeCard.swift, CustomFormRules.swift | board-1L, CustomFormSaveRulesTests | done; as drawn (amber card and text) |
| 1N | Testar: uma pergunta: Você responde como o cliente, na mesma ordem e com as mesmas regras. | new | FormTestView.swift, FormTestQuestionView.swift | board-1N, FormTestRunTests, FormsUITests | done; the radio rows come with the kit change of the motion package (AnswerOption) |
| 1O | Testar: faltou responder: O mesmo aviso que o cliente vê. | new | FormTestQuestionView.swift, FormTestRun.swift | board-1O, FormTestRunTests, FormsUITests | done; the radio rows come with the kit change of the motion package (AnswerOption) |
| 1P | Testar: o fim: Mostra os pontos e de onde vieram, antes de qualquer cliente responder. | new | FormTestResultView.swift | board-1P, FormTestRunTests, FormsUITests | done |
| 1Q | Formulário salvo: Enviar agora é opcional. "Enviar depois" abre a página do formulário. | new | FormSavedView.swift | board-1Q, FormsUITests | done |
| 1R | Escolher o cliente: Quem já tem um link aberto aparece marcado. O + cadastra um cliente novo e volta para cá. | new | FormSendClientStep.swift, ClientPickerList.swift | board-1R, FormSendChoicesTests, FormSendUITests | done; as drawn (search in the bar, + at the top, chip "Waiting for the answer") |
| 1S | Conferir e criar: A tela de envio de hoje, com cliente e formulário já escolhidos. Criar o link não envia nada. | refined | FormSendContentView.swift | board-1S, FormSendViewModelTests, FormSendUITests | done; as drawn. The one card with radios comes with the motion package (FormSendFormList) |
| 1T | Link criado: Compartilhar abre as opções do iPhone. Copiar fica ao lado do endereço. | refined | FormLinkStatusView.swift, FormLinkStepsList.swift | board-1T, FormLinkStepTests, FormSendUITests | done; as drawn, but the header and the address card: the header is the motion package's, the address card the lead's; the toast place is the motion package's |
| 1U | Sair no meio: O X fecha sem perguntar e o rascunho fica na lista. Hoje a única saída é descartar tudo. | new | FormBuilderViewModel+Draft.swift | board-1U, FormBuilderDraftTests, FormsUITests | done |
| 1V | Voltar a um rascunho: Tocar no rascunho abre Montar onde parou. Segurar mostra este menu. Só descartar pergunta antes. | new | FormDraftRow.swift | board-1V, FormsUITests | done |
| 1W | Formulário sem perguntas: Hoje ele é salvo e some da lista de envio, sem explicação. | new | FormBuilderQuestionsSection.swift | board-1W, CustomFormSaveRulesTests | done |
| 1X | Criar link sem internet: Cliente e formulário continuam escolhidos. Hoje cada tentativa pode criar um link a mais no servidor. | refined | FormSendProblemNotice.swift, FormLinkService.swift | board-1X, FormLinkServiceTests, FormSendUITests | done |
| 1Y | Falta algo antes de enviar: Hoje é só uma linha de texto, sem botão. Vale também para o formulário de saúde não configurado. | refined | FormSendProblemNotice.swift | board-1Y, FormSendViewModelTests | done; as drawn (icon, words, link inside). The info color is the motion package's |
| 2A | Ficha do cliente, menu: O menu continua igual. Enviar formulário é a quarta linha. | kept | ClientRecordActionsMenu.swift | board-2A | done; stays different: the glass menu of iOS |
| 2B | Documentos na ficha: O segundo caminho, no mesmo lugar de hoje. Muda só o nome do formulário de saúde. | refined | ClientDocumentsSection.swift | board-2B | done; stays different: the tab word "Informações" belongs to the Records stream; dates of old rows keep the year |
| 2C | Escolher o formulário: O cliente vem preenchido e agora dá para trocar. | refined | FormSendFormList.swift | board-2C, FormSendChoicesTests | done; as drawn ("Trocar" beside the client). The one card with radios comes with the motion package |
| 2D | Criar novo, sem perder o cliente: O aviso do topo diz para onde você volta. | refined | FormBuilderNotices.swift | board-2D, FormSendUITests | done; as drawn. The info color is the motion package's |
| 2E | De volta ao envio: Mesmo cliente, formulário novo já marcado. Isso o app já faz hoje. | refined | FormSendViewModel.swift | board-2E, FormSendUITests | done; the one card with radios comes with the motion package; the "Novo" pill there is still to draw |
| 2F | Já existe um link aberto: Hoje o app também reaproveita o link, mas não diz. Agora a linha explica. | refined | FormLinkStatusView.swift, FormLinkRules.swift | board-2F, FormSendUITests | done; as drawn (icon and words). The info color is the motion package's; the address card is the lead's |
| 3A | Links do formulário: Hoje só dá para ver um link entrando na ficha de cada cliente. | new | FormLinksContentView.swift, FormLinksViewModel.swift | board-3A, FormPageViewModelTests, FormPageUITests | done |
| 3B | Compartilhado: Só quando você usou o botão de compartilhar. | refined | FormLinkStatusView.swift | board-3B, FormLinkStepTests | done; as drawn. The header is the motion package's |
| 3C | Copiado: Hoje o título diz "Link compartilhado" mesmo quando você só copiou. | refined | FormLinkStep.swift | board-3C, FormLinkStepTests, FormSendUITests | done; as drawn. The header is the motion package's |
| 3D | Respondido: Ganha o botão "Ver resposta". Hoje é preciso procurar na ficha do cliente. | refined | FormLinkStatusView.swift | board-3D, FormLinkStepTests | done; as drawn. The header is the motion package's |
| 3E | Expirado: Todo link vale 30 dias. | kept | FormLinkRules.swift | board-3E, FormLinkRulesTests | done; as drawn. The header is the motion package's |
| 3F | Desativar: confirmar: A pergunta já existe e fica como está. | kept | FormLinkStatusView.swift | board-3F, FormSendUITests | done; native confirmation popover: a tap outside cancels (system look) |
| 3G | Desativando sem internet: Hoje o app diz "Link desativado" na hora, mas o link ainda abre. | new | FormLinkStatusView.swift, FormLinkService.swift | board-3G, FormLinkServiceTests | done |
| 3H | Desativado: Fica na lista como encerrado. Hoje o link some sem deixar rastro. | new | FormLinkStatusView.swift | board-3H, FormSendUITests, FormLinkServiceTests | done |
| 3I | Respondeu antes de parar: Hoje essa resposta se perde em silêncio. Aqui ela entra "Para ver". | new | FormLinkRules.swift, FormLinkStatusView.swift | board-3I, FormLinkServiceTests, FormLinkRulesTests | done; as drawn (step "Link closed", only "See answer"). The info color is the motion package's |
| 4A | Abrir o link: Sem conta, sem senha. O cliente não vê pontos. | kept | CustomFormPage.tsx | board-4A (form-boards.spec.ts), form-link.spec.ts | done; stays different: page unchanged; example data is the test server's |
| 4B | Uma pergunta por vez: Um passo, uma pergunta. | kept | CustomFormPage.tsx | board-4B (form-boards.spec.ts), form-link.spec.ts | done |
| 4C | Faltou responder: Só as necessárias travam. | kept | CustomFormPage.tsx | board-4C (form-boards.spec.ts), form-link.spec.ts | done |
| 4D | Conferir: Cada resposta tem "Alterar". | kept | CustomFormPage.tsx | board-4D (form-boards.spec.ts), form-link.spec.ts | done |
| 4E | Enviado: A resposta segue selada até o seu iPhone. | kept | CustomFormPage.tsx | board-4E (form-boards.spec.ts), form-link.spec.ts | done |
| 4F | Sem internet ao enviar: As respostas ficam na página. | kept | CustomFormPage.tsx, useBringIntoView.ts | board-4F (form-boards.spec.ts), form-link.spec.ts | done; stays different: the notice keeps the amber color of the web kit; it now always scrolls into view |
| 4G | Já respondeu: Um link aceita uma resposta. | kept | CustomFormPage.tsx | board-4G (form-boards.spec.ts), form-link.spec.ts | done |
| 4H | Link expirado: A página não mostra nome de ninguém. | kept | CustomFormPage.tsx | board-4H (form-boards.spec.ts), form-link.spec.ts | done |
| 4I | Link desativado: O que se vê depois de desativar. | kept | CustomFormPage.tsx | board-4I (form-boards.spec.ts), form-link.spec.ts | done |
| 5A | Tela bloqueada: O texto continua genérico: sem nome, sem serviço, sem hora marcada. | kept | PushAlertStringsTests.swift | PushAlertStringsTests | done |
| 5B | Ficha: uma novidade: O toque no aviso abre aqui. "Ver" abre a resposta. Hoje o toque abre Alertas, onde ela não está. | refined | ClientNewsLine.swift | board-5B, ClientNewsTests | done; stays different: the news line is white with a dot (D125) |
| 5C | Clientes: O filtro hoje diz "Para revisar". Passa a dizer "Para ver", como no resto. | refined | ClientListFilter.swift | board-5C, ClientListFilterTests | done; stays different: the words of a client row and the large title are the list's own |
| 5D | Ficha: várias novidades: Várias: abre o Histórico, com as novas no topo. | refined | RecordTimelineSection.swift, RecordTimelineBuilder.swift, InboxServices.swift | board-5D, RecordTimelineBuilderTests, FormAnswerReviewUITests | done; stays different: the news line stays white; the hero stays on top of the record (the record scrolls to the news) |
| 5E | Página do formulário: Enviar, ver, testar e editar num lugar só. No menu: duplicar e arquivar. | new | FormPageContentView.swift, FormPageViewModel.swift | board-5E, FormPageViewModelTests, FormPageUITests | done; as drawn: "To see (2)" with "All (6)" at its end |
| 5F | Respostas do formulário: Abrir a lista não marca nada como visto. É a mesma resposta da ficha do cliente. | new | FormResponsesContentView.swift, FormAnswersList.swift | board-5F, FormAnswersViewModelTests | done; as drawn: To see / All as chips |
| 5G | Alertas: Respostas de formulário não aparecem aqui, e continua assim. Elas ficam em Clientes, na ficha e no formulário. | kept | MailboxAlerts.swift | board-5G, MailboxAlertsTests | done |
| 5H | Não deu para contar: Hoje a falha é escondida e pode parecer que há zero respostas. | new | FormsLibraryList.swift, FormResponseService.swift | board-5H, FormResponseServiceTests | done; as drawn: no count and no "to see" while the reading failed |
| 5I | Resposta que não abriu: Hoje o app fala em formulário de saúde, mesmo quando era outro, e manda usar o link de agendamento. | refined | MailboxAlertCards.swift | MailboxAlertsTests | done |
| 5J | Clientes, todos: A lista toda. Quem mandou algo novo tem a mesma etiqueta. | refined | ClientListBuilder.swift, ClientNews.swift | board-5J, ClientNewsTests | done; stays different: the words of a client row and the large title are the list's own |
| 6A | A resposta: Resultado, detalhes e respostas, nessa ordem. A mesma cor para qualquer pontuação. | refined | FormReviewHeader.swift, FormReviewResults.swift | board-6A, FormReviewContentTests, FormReviewSnapshotTests | done |
| 6B | De onde vêm os pontos: A conta inteira: 1 + 2 + 1 + 2 = 6. | refined | FormReviewResults.swift, FormResponseReviewContentView.swift | board-6B, FormReviewContentTests | done |
| 6C | Comparação completa: As mudanças primeiro. Antes 3 pontos, agora 6. | refined | FormCompareSheet.swift, BeforeAfterView.swift | board-6C, FormReviewContentTests, BeforeAfterLayoutTests | done; as drawn (both dates) |
| 6D | Comparação parcial: Quando a versão mudou. Compara só o que existe nas duas. | refined | FormCompareSheet.swift, FormComparedAnswerRow.swift, BeforeAfterView.swift | board-6D, FormReviewContentTests, BeforeAfterLayoutTests, FormReviewSnapshotTests | done; as drawn (both dates). The info color is the motion package's |
| 6E | Sem comparação: Hoje essa parte some sem explicar. | new | FormComparisonGap.swift | board-6E, FormReviewContentTests | done |
| 6F | Sua anotação e concluir: Concluir marca como revisada. Nada é enviado ao cliente. | refined | FormResponseReviewContentView.swift, FormReviewRules.swift | board-6F, FormReviewRulesTests, FormAnswerReviewUITests | done |
| 6G | Revisada: Os "2 para ver" viram "1 para ver" em todos os lugares. | refined | FormResponseService.swift, FormResponseReviewViewModel.swift | board-6G, FormResponseServiceTests, FormAnswerReviewUITests | done; as drawn ("Revisada" in green) |
| 6H | Não deu para salvar: O texto fica na tela. | kept | FormResponseReviewContentView.swift | board-6H, FormAnswerReviewUITests | done; native alert (system look); its button word is the copywriter's |
| 7A | Escolher e conferir: O texto novo já vem pronto e dá para mudar. Nada muda antes do botão. | refined | FormRememberSheet.swift, FormRememberChange.swift, BeforeAfterBoxes.swift | board-7A, FormAnswerReviewUITests, FormReviewSnapshotTests | done; as drawn ("Trocar" at the end, "De onde veio" opens the answer). The field radios wait for the motion package's ChoiceMark: until then a check at the end |
| 7B | Ainda sem campo: Hoje o app manda ir até Mais e o caminho acaba ali. | new | FormRememberSheet.swift | board-7B, FormResponseReviewViewModelTests | done; as drawn. The info color is the motion package's |
| 7C | Criar o campo aqui mesmo: Já vem com as opções da pergunta. | new | FormFieldDraft.swift, FormRememberSheet.swift | board-7C, board-7C2, FormFieldDraftTests, FormAnswerReviewUITests | done; the one new-field sheet of the app, drawn by the records package |
| 7D | O tipo não combina: O campo fica cinza, com o motivo. Outro continua escolhido. | new | FormRememberSheet.swift, BeforeAfterBoxes.swift | board-7D, FormFieldFitTests | done; as drawn, same as 7A (the reason in readable amber: contrast) |
| 7E | Guardado: Você continua na resposta, com o atalho para conferir. | refined | FormResponseReviewContentView.swift, InlineNotice.swift | board-7E, FormAnswerReviewUITests, InlineNoticeSnapshotTests | done; as drawn (the notice above the note) |
| 7F | Onde aparece: Sobre Marina: A linha diz de onde veio e desde quando. | refined | AboutClientCard.swift, FormRememberedSource.swift | board-7F, FormFieldFitTests, AboutClientSnapshotTests | done (the kept row is marked: MainNavigationTests) |
| 7G | Onde aparece: Histórico: A mudança fica no Histórico, com a origem. | refined | RecordChangesCard.swift, ClientFormAnswers.swift | board-7G, ClientFormAnswersTests, ClientRecordSnapshotTests | done; the records package draws it: the change is in the "What changed in your records" card of the app, with "Since …, from an answer" under it |
| 7H | Não deu para guardar: Guarda tudo ou nada. Hoje pode mudar o campo e dizer que falhou. | refined | FormRememberFailureNotice.swift, BeforeAfterBoxes.swift | board-7H, FormFieldUpdateAtomicityTests, FormAnswerReviewUITests | done |
| 11A | Menu do formulário: Também aparece ao segurar o formulário na lista. | new | FormActionItems.swift, FormPageView.swift | board-11A, FormPageUITests | done |
| 11B | Duplicar: Abre direto em Montar. | new | CustomFormRules.swift | board-11B, CustomFormCopiesTests, FormPageUITests | done; as drawn, with Save orange. Kept by rule: questions show whole (D110). The info color is the motion package's |
| 11C | Editar um já usado: Hoje este aviso fica no fim da tela. | refined | FormBuilderNotices.swift | board-11C, FormBuilderRulesTests | done; as drawn. Kept function not drawn: the description. The info color is the motion package's |
| 11D | Salvo como versão nova: Cada resposta diz em que versão foi dada. | refined | FormsWording.swift | board-11D, FormBuilderViewModelTests, CustomFormRulesTests | done; as drawn (the version of each older answer). The toast place is the motion package's; a new title alone keeps the version, as the requirement says |
| 11E | Arquivar: confirmar: Arquivar não apaga nada. | new | View+FormArchiveDialog.swift | board-11E, FormPageUITests | done; native confirmation popover: a tap outside cancels (system look) |
| 11F | Arquivados: "Restaurar" traz o formulário de volta para a lista. | new | ArchivedFormsContentView.swift | board-11F, FormsServiceTests | done; as drawn ("Restaurar" pill at the end, archive tile) |
| 11G | Restaurado: Volta para a lista como estava. | new | FormPageViewModel.swift | board-11G, FormPageUITests | done |
| 12A | Sem Pro: A mesma tela para criar, editar e enviar. Diz por que abriu e volta para onde você estava. | refined | FormsProSheet.swift | board-12A, FormsUITests | done; as drawn: one plan screen that says why it opened, with "Not now" |
| 12B | O Pro acabou: Nada some. Links já enviados funcionam até expirar. | refined | FormsLibraryList.swift | board-12B, FormsLibraryViewModelTests | done; as drawn (lock icon, no intro). The info color is the motion package's |
| 12C | Formulário sem Pro: Ler, revisar, anotar e testar continuam. | new | FormPageContentView.swift | board-12C, FormPageUITests | done |
| 12D | O formulário de saúde é grátis: Tocar num com "Pro" abre a tela do Pro e volta para cá. | refined | FormSendFormList.swift, LabelBadge.swift | board-12D, FormSendChoicesTests, FormsSnapshotTests | done; as drawn. The one card with radios comes with the motion package |
| 12E | O Pro voltou: Você volta para o mesmo ponto, com o envio pronto. | refined | FormsProSheet.swift | board-12E, FormsHostTests | done; the radios and the toast place come with the motion package |
| 13A | Escuro: Formulários: As mesmas cores do app no escuro. | refined | FormsLibraryList.swift | board-13A | done |
| 13B | Escuro: página do formulário: O botão principal continua o mais claro da tela. | new | FormPageContentView.swift | board-13B | done |
| 13C | Escuro: a resposta: Nenhuma pontuação usa verde ou vermelho. | refined | FormReviewHeader.swift | board-13C | done |
| 13F | Letra grande: Mais: O ícone sobe e o texto usa a largura toda. | refined | MoreView.swift | board-13F | done |
| 13G | Letra grande: página: O botão cresce em duas linhas, sem cortar. | new | FormPageContentView.swift, WordFitTitle.swift | board-13G | done |
| 13H | Letra grande: a resposta: O botão principal fica sempre embaixo. | refined | FormReviewHeader.swift, WordFitTitle.swift | board-13H | done |
| 13K | Árabe: Mais: Tudo espelha: ícone à direita, seta à esquerda. | refined | MoreView.swift | board-13K | done |
| 13L | Árabe: página do formulário: O voltar fica à direita. O texto do formulário é o que você escreveu. | new | FormPageContentView.swift | board-13L | done; stays different: her own words stay in the language she wrote |
| 13M | Árabe: a resposta: A barra enche da direita para a esquerda. Texto de exemplo, a tradução decide. | refined | FormReviewResults.swift | board-13M | done; stays different: her own words stay in the language she wrote |
| 12F | Pagar na App Store: A mesma tela da App Store (SY-15). Depois de assinar, você volta para o envio. | kept | FormsProSheet.swift | board-12F | done |

## Requirements

| Code | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| OWNER-DEL | Owner, 2026-12-03: a form never sent can be deleted; one that was sent is only archived | new | CustomFormRules.swift (canDelete), FormDeletion.swift, FormDeleteItem.swift, View+FormDeleteDialog.swift | CustomFormRulesTests, RepositoryCustomFormsContractTests, FormsServiceTests, FormPageViewModelTests, FormsLibraryViewModelTests, FormPageUITests | done |
| F4.1 | More says what each row is for | refined | MoreView.swift | board-1B, BoardsFormsUITests | done |
| F4.4 | One answer opens; several open the filtered history; one review state | refined | ClientNewsLine.swift, FormResponseService.swift | FormResponseServiceTests, ClientNewsTests, FormAnswerReviewUITests | done |
| F5a.4 | Library: her forms first, + with templates, health form apart | refined | FormsLibraryList.swift | FormsLibraryViewModelTests, FormsUITests | done |
| F5a.5 | A saved form has its own page | new | FormPageContentView.swift | FormPageViewModelTests, FormPageUITests | done |
| F5a.6 | Builder: one Save, nested editors that keep what she typed | refined | FormBuilderViewModel+Draft.swift | FormBuilderDraftTests | done |
| F5a.7 | Send: who, which form, create or reuse, one share action | refined | FormSendContentView.swift | FormSendViewModelTests, FormSendUITests | done |
| F5a.8 | Answer: person, form, date, state, result, answers, comparison, note | refined | FormResponseReviewContentView.swift | FormReviewContentTests, FormAnswerReviewUITests | done |
| F6.1 | Edit, test, send and answers are separate and clear | new | FormPageContentView.swift, FormActionItems.swift | FormPageUITests | done |
| F6.2 | A failed count is never zero | new | FormResponseService.swift | FormResponseServiceTests | done |
| F6.3 | Duplicate and archive or restore, no answers copied or deleted | new | CustomFormRules.swift, FormsService.swift | CustomFormCopiesTests, FormsServiceTests, FormPageUITests | done |
| F6.4 | Start from Blank or one template of her profession | refined | FormTemplateMenuItems.swift | FormsLibraryViewModelTests, FormsUITests | done |
| F6.5 | Loading, empty, archived and read-only states | refined | FormsLibraryContentView.swift, ArchivedFormsContentView.swift | FormsLibraryViewModelTests, FormsSnapshotTests | done |
| F7.1 | Reorder questions and answers, ids kept, accessible | new | FormOrderSheet.swift, FormBuilderRules.swift | FormBuilderRulesTests | done |
| F7.2 | Question save and form save are understandable | refined | FormBuilderViewModel.swift | FormBuilderDraftTests | done |
| F7.3 | Saving and sending have different readiness | refined | CustomFormRules.swift | CustomFormSaveRulesTests | done |
| F7.4 | First save can go on to Send; saving alone sends nothing | new | FormSavedView.swift, FormsHost.swift | FormsHostTests, FormsUITests | done |
| F7.5 | Optional points appear step by step | refined | FormBuilderPointsSection.swift | FormBuilderRulesTests | done |
| F7.6 | Neutral ranges; a range nobody reaches is said before sending | new | FormRangeCard.swift, CustomFormRules.swift | CustomFormSaveRulesTests | done |
| F7.7 | A used version stays; the consequence is shown before saving | refined | FormBuilderNotices.swift | FormBuilderViewModelTests, CustomFormRulesTests | done |
| F7.8 | Her own words are not translated by the app language | kept | CustomForm.swift | PublicFormTests (her texts go out as written), FormsUpgradeTests | done |
| F8.1 | Interactive test from PublicForm with the client checks | new | FormTestRun.swift | FormTestRunTests, PublicFormTests, FormsUITests | done |
| F8.2 | Test result with the real scoring and where points came from | new | FormTestResultView.swift | FormTestRunTests | done |
| F9.1 | From the form: choose who, same send flow | new | FormSendClientStep.swift | FormSendViewModelTests, FormSendUITests | done |
| F9.2 | What is missing has its button; form and client stay | refined | FormSendProblemNotice.swift | FormSendViewModelTests | done |
| F9.3 | Busy at the tap; a timeout reconciles with the same id | refined | FormLinkService.swift | FormLinkServiceTests | done |
| F9.4 | Created, copied, shared, waiting, answered, expired, ending, ended are distinct | refined | FormLinkStep.swift | FormLinkStepTests, FormSendUITests | done |
| F9.5 | Turning off is pending until the server confirms | new | FormLinkService.swift, FormLinkRules.swift | FormLinkServiceTests | done |
| F9.6 | When Pro ends, links and answers stay; renewing brings create, edit, send back | refined | FormsAccess.swift, FormsHost.swift | FormsAccessTests, FormsHostTests, FormPageUITests | done |
| F9.7 | An ended link offers the next link, not a fabricated answer | refined | FormLinkStatusView.swift | FormSendViewModelTests | done |
| F10.1 | The page says who sent it, the form title, the progress, what is required and how to fix an error | kept | CustomFormPage.tsx | form-link.spec.ts, pictures board-4A to board-4D, PublicFormTests (what the page receives) | done |
| F10.2 | Keyboard, number typing in each language, screen reader focus | kept | CustomFormPage.tsx | form-link.spec.ts (native controls, 44 px, Arabic digits, axe). No Swift test can cover it; MailboxFormLinkTests covers the answer that arrives | done |
| F10.3 | Answers stay in memory only | kept | CustomFormPage.tsx | form-link.spec.ts (a failed send keeps the answers, nothing is stored). On the iPhone: FormsEncryptionTests | done |
| F10.4 | Expired, cancelled, answered and no connection each say what to do | refined | CustomFormPage.tsx, useBringIntoView.ts | form-link.spec.ts, form-boards.spec.ts; MailboxFormLinkTests | done |
| F10.5 | Sealed before it leaves; only the public form is published | kept | PublicForm.swift | PublicFormTests, MailboxFormLinkTests, EnvelopeOpenerTests, FormsEncryptionTests | done |
| F11.1 | Summary, then answers and the optional sum | refined | FormReviewResults.swift | FormReviewContentTests | done |
| F11.2 | No, partial or missing-version comparison is explained | new | FormComparisonGap.swift, FormCompareSheet.swift | FormReviewContentTests | done |
| F11.3 | Opening a list marks nothing; notes survive a failed save | refined | FormResponseReviewViewModel.swift | FormResponseReviewViewModelTests, FormAnswerReviewUITests | done |
| F11.4 | Update a field: pick, before and after, create if none | refined | FormRememberSheet.swift, FormFieldDraft.swift | FormResponseReviewViewModelTests, FormFieldFitTests, FormFieldDraftTests | done |
| F11.5 | Field and trail in one atomic write | new | FormFieldUpdate.swift | FormFieldUpdateAtomicityTests | done |
| F11.6 | Dates, earlier values, original answers and version stay | kept | FormResponse.swift | FormResponseRulesTests, FormsUpgradeTests | done |
| F13.2 | Safe saves, paired write, honest cancel, unknown counts, stable retries | new | FormLinkService.swift, FormResponseService.swift | FormFieldUpdateAtomicityTests, FormLinkServiceTests, FormResponseServiceTests | done |
| F13.4 | Library life cycle and from saved to sent | new | FormPageView.swift, FormSendSheet.swift | FormPageViewModelTests, FormSendViewModelTests | done |
| F13.5 | Reorder, draft recovery, test mode | new | FormBuilderView.swift, FormTestRun.swift | FormBuilderDraftTests, FormTestRunTests | done |
| F13.6 | Answer to field, where a value came from, honest comparison | new | FormResponseReviewViewModel.swift, FormRememberedSource.swift, AboutClientCard.swift, RecordChangesCard.swift | FormResponseReviewViewModelTests, FormFieldFitTests, ClientFormAnswersTests | done |
| F13.7 | Browser link, no connection, Pro changes | refined | useBringIntoView.ts, FormsHost.swift | form-link.spec.ts; FormsHostTests, FormsAccessTests | done |
| JA-D | Build from a template, leave and resume, test scoring | new | FormBuilderView.swift, FormTestRun.swift | FormsUITests, FormBuilderDraftTests | done |
| JA-E | From a client, create a form, come back with both chosen | new | FormSendSheet.swift | FormSendUITests, FormSendViewModelTests | done |
| JA-F | An answer reviewed from two ways keeps one status | new | FormResponseService.swift | FormAnswerReviewUITests, FormResponseServiceTests | done |
| JA-G | Create a field from the review, confirm, recover from a failed save | new | FormFieldDraft.swift, FormResponseReviewViewModel.swift | FormAnswerReviewUITests, FormFieldDraftTests, FormFieldUpdateAtomicityTests | done |
| JA-H | Newer version: compare only what fits | new | FormReviewRules.swift | FormReviewContentTests, FormReviewRulesTests | done |
| JA-I | Every end of a link is said truly | new | FormLinkRules.swift | FormLinkRulesTests, FormLinkServiceTests | done |
| JA-J | Lose the connection, retry, no duplicate | new | FormLinkService.swift | FormLinkServiceTests, RepositoryFormLinksContractTests | done |
| JA-K | Pro states gate the right actions; saved data stays readable | refined | FormsAccess.swift | FormsAccessTests, FormsUITests, FormPageUITests | done |
| JA-L | Browser client answers every kind, edits and sends | kept | CustomFormPage.tsx | form-link.spec.ts (every kind, edit, send), MailboxFormLinkTests | done |
| JA-M | Test mode makes nothing real | new | FormTestRun.swift | FormTestRunTests | done |
| JA-N | Duplicate, archive, restore without copying answers | new | CustomFormRules+Copies.swift, FormPageViewModel.swift | CustomFormCopiesTests, FormPageViewModelTests | done |
| JA-O | Sign out, lock, background, quit keep the right state | new | FormBuilderViewModel+Draft.swift | FormBuilderDraftTests, RepositoryFormDraftsContractTests | done |
| JA-P | Pictures in English and pt-BR plus German and Arabic | new | BoardsFormsUITests.swift, FormsSnapshotTests.swift | BoardsFormsUITests, FormsSnapshotTests, FormReviewSnapshotTests, FormsReviewUITests | done; the pictures in English, German and Arabic were looked at, and the three defects found there were fixed. The run was stopped before the last Arabic pictures. The Arabic points boxes were not photographed again after their fix |
| R02 | Field update and its trail cannot differ | new | SwiftDataClientRecordRepository+FormLinks.swift | FormFieldUpdateAtomicityTests | done |
| R03 | Cancelling offline never claims the link is off | new | FormLinkService.swift | FormLinkServiceTests | done |
| R04 | Unknown counts never look like zero | new | FormResponseService.swift | FormResponseServiceTests | done |
| R05 | Retry after an unclear result uses the same link | new | FormLinkService.swift | FormLinkServiceTests | done |
| R06 | Reorder questions without dragging | new | FormOrderSheet.swift | FormBuilderDraftTests | done |
| R07 | A draft survives leaving | new | FormBuilderViewModel+Draft.swift | FormBuilderDraftTests, FormsUITests | done |
| R08 | She can test the form like a client | new | FormTestRun.swift | FormTestRunTests, FormsUITests | done |
| R09 | Duplicate, archive, restore | new | FormPageViewModel.swift | FormPageUITests, CustomFormCopiesTests | done |
| R10 | New, saved and sendable are separate states | new | FormIssue.swift | CustomFormSaveRulesTests, FormBuilderDraftTests | done |
| R13 | Points show where they came from | new | FormReviewContent.swift | FormReviewContentTests | done |
| R15 | Web page forgets answers and goes nowhere else | kept | CustomFormPage.tsx | form-link.spec.ts; on the iPhone FormsEncryptionTests | done |
| R16 | The words match the published version | refined | FormLinkService.swift | FormLinkServiceTests | done |
| R17 | Pro may change during a flow | refined | FormsHost.swift | FormsHostTests, FormSendViewModelTests | done |
| R18 | Every picture looked at beside its board | new | BoardsFormsUITests.swift | BoardsFormsUITests | done |
| M1 | Old data opens whole | new | FormsWrittenByVersion1.swift | FormsUpgradeTests | done |
| M2 | Drafts, links, trail and field updates leave or stay with the data | kept | SwiftDataClientRecordRepository+Merge.swift | RepositoryFormDraftsContractTests, RepositoryFormLinksContractTests | done |
| M3 | No new data leaves the iPhone | kept | VaultStorable+FormLinks.swift | FormsEncryptionTests (formAnswersAreNotOnDisk), PublicFormTests | done |
| F3.1 | The seven things keep their own meaning and place (forms part) | refined | FormsWording.swift, FormRememberSheet.swift | FormsWordingTests | done |
| F3.2 | Making a form fills nothing; an answer changes a record only after review and confirmation | kept | FormResponseReviewViewModel.swift | FormResponseReviewViewModelTests, FormFieldUpdateAtomicityTests | done |
| F3.3 | Copywriter and translator in fourteen localizations | text | w8-forms.json, check-strings.py | FormsWordingTests, commit 12c8106e | done |
| F7.9 | Drafts apart from sendable forms; title fixes need no version | new | CustomFormDraft.swift, CustomFormDraftRules.swift | CustomFormDraftRulesTests, CustomFormRulesTests | done |
| F8.3 | Sample answers stay in memory only | new | FormTestRun.swift, FormsHost.swift | FormTestRunTests, FormsHostTests | done |
| F8.4 | The DEBUG Pro tools stay and never ship | kept | ProTestingUITests.swift | ProTestingUITests | done |
| F12.1 | One clear main action, native sheets, stable return | refined | FormPageView.swift, FormBuilderView.swift | FormPageUITests, FormSendUITests | done |
| F12.2 | Sizes, dark, large text, long names | refined | FormsSnapshotTests.swift | FormsSnapshotTests, FormReviewSnapshotTests | done |
| F12.3 | VoiceOver words, no drag-only action, no green or red score | refined | FormOrderSheet.swift, FormAnswerRow.swift | FormBuilderDraftTests, FormsSnapshotTests | done |

## Decisions (drafts, the coordinator numbers them)

1. Updating a client's field from an answer saves the field and its history together, or saves nothing. If the field changed meanwhile, she is told and nothing is overwritten.
2. If the same answer was reviewed on two iPhones, both notes are kept. A review is never undone by an older copy.
3. One part of the app (FormResponseService) owns "new" and "reviewed", so every screen shows the same thing.
4. A count that could not be read shows as unknown, never as zero.
5. A link is kept on the iPhone before it is made on the server, with a fixed id. Trying again within 24 hours uses that same link. After that, the old try is cancelled.
6. A link keeps the title and description it was published with.
7. Turning a link off with no connection says "turning off" until the server confirms. If the client answers first, the answer is kept and shown. "Copied" and "shared" are different states.
8. Archiving hides a form and deletes nothing. A copy gets new ids, the title gets "2", and it starts as a draft.
9. A form being built is saved by itself on the iPhone (after 0.8 seconds, when the app leaves the screen and on close). It is never sent and never listed as a form. It leaves memory on sign-out.
10. A range that no answer can reach is an error. A form with no question stays a draft. Test mode lives in memory only.
11. "See answer" and the screens that fix a problem open inside the send sheet, so she does not lose her place. Tapping a Pro form opens the Pro sheet.
12. Questions are reordered in a "Reorder" sheet: drag, or use the menu and the VoiceOver actions. The answers of a question are dragged in their own list, with no sheet.
13. The description field stays, although the boards leave it out (last on the page). A notice replaces the version block.
14. When an answer is added to a free-text field, the old text is kept. A multiple-choice field is never greyed out.
15. A form's page shows up to 3 answers to see; "All (6)" at the end of their title opens the list.
16. Her choice about an answer is saved by itself. After Finish she stays on the answer.
17. Tapping a notification for an answer already filed opens the client's record.
18. Without Pro she can still read the links row and the archived page, and Test stays open.
19. On the web page, a failed send scrolls into view on both form pages. This needs a web deploy later.
20. Without Pro, "Send to a client" stays on the form's page with a lock. Tapping it opens the Pro sheet.
21. If she tapped a Pro form and then subscribed, that form is chosen when she comes back.
22. The answer type of a question is five chips, the same as a record field's type.
23. Dates in the forms screens say "Today", "Yesterday" or the day, then the time. They follow the business time zone.
24. A title she wrote gets smaller at very large text, so no word is split.
25. In "Remember always", a field that does not take the answer shows its reason in readable amber text. A failed save scrolls to its notice.
26. "Download all data" holds her forms (every version and the drafts, with options, points and ranges), the links (client, form, state and dates, never the address) and the answers with her result and note, as spreadsheets (`forms.csv`, `form_questions.csv`, `form_ranges.csv`, `form_links.csv`, `form_answers.csv`, `form_results.csv`). The coordinator decided it (M2, 2026-12-03).
27. A change is shown in two boxes everywhere (what it says, an arrow, what it will say), one above the other when a word would not fit. One component: `BeforeAfterView`.
28. A new field made from an answer takes the question as its name (up to the last whole word that fits in 40 characters), its type and its answers. She changes what she likes.
29. The stepper of a range moves where it starts. The first range always starts at 0, so its stepper moves where it ends.
30. Her forms are read when the app opens, with the links and answers. Before, a client opened first showed no answers in History until the forms library was opened (also on main).
31. Deleting an answer of a question does not ask: closing the sheet without saving undoes it.
32. A form never sent (no version used, no link, no answer) can be deleted: its ⋯ menu, holding its row, the archive. Links or answers that could not be read hide Delete, and the vault checks again as it deletes. Only the versions and the draft go.
