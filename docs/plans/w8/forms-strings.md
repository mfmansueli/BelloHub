# Forms stream: texts for the copywriter and the translator (wave 8)

Drafted in the fourteen localizations (es-419 and en-GB by scripts/derive-locales.py). The table shows the English master and pt-BR; the other languages are in Config/Locale/strings/w8-forms.json and the batches of the changed texts.

## To decide (words)

- "Ficha de saúde" is the app word today; the boards say "Formulário de saúde". The forms screens keep the app word. Pick one for the whole app.
- More: the boards rename two rows to "O que anotar" and "Opções salvas". The rows changed (more.row.recordFields, more.row.personalization); the titles of the screens they open (recordTemplate.title, savedAnswers.title) belong to the Records stream and must change with them.
- formLink.cancel and its confirmation now say "Turn off link" / "Desativar link": a link is turned off, not cancelled.
- The German lines of the form test use "du", the same address the client sees on the web page.
- clients.filter.toReview now says "To see N" / "Para ver N", the same word as the rest of the app.

- Settled by the translator (2026-12-03, docs/07 §4.13): hi "version" is संस्करण in every key (LANG-37); hi `beforeAfter.after` is
  बाद and tr `formRemember.after` is Sonrası (LANG-29); in Spanish no article stands before a time (LANG-36).
- `export.include.clients.subtitle` also says what to remember and her fields (2026-12-03).

## New keys (198)

| Key | Where | English | pt-BR |
|---|---|---|---|
| `beforeAfter.after` | Title of the box with the new value of a change | After | Depois |
| `beforeAfter.before` | Title of the box with the old value of a change | Before | Antes |
| `clientPicker.all` | Section with every client | Everyone | Todos |
| `clientPicker.recent` | Section of the clients seen last | Recent | Recentes |
| `clientRecord.timeline.before` | Heading in a client's History, under "To see": what she had already seen | Earlier | Antes |
| `formAnswers.all` | Choice: every answer | All | Todas |
| `formAnswers.all.count` | Choice: every answer. %lld is how many | All (%lld) | Todas (%lld) |
| `formAnswers.empty.all` | No answers to this form | No answers yet. They show here when a client answers. | Nenhuma resposta ainda. Elas aparecem aqui quando um cliente responder. |
| `formAnswers.empty.toSee` | No answers she has not seen | No new answers. | Nenhuma resposta nova. |
| `formAnswers.failed.title` | The answers could not be opened | Couldn't open the answers | Não deu para abrir as respostas |
| `formAnswers.filter` | Name of the choice between answers to see and all | Which answers | Quais respostas |
| `formAnswers.points` | Row of an answer. Points and the most possible | %1$lld of %2$lld points | %1$lld de %2$lld pontos |
| `formAnswers.seeAll` | Row at the end of the first answers. %lld is how many | See all %lld | Ver todas as %lld |
| `formAnswers.title` | Title of the list of answers to a form | Answers | Respostas |
| `formAnswers.toSee` | Choice: answers she has not seen | To see | Para ver |
| `formAnswers.toSee.count` | Choice: answers she has not seen. %lld is how many | To see (%lld) | Para ver (%lld) |
| `formBuilder.copy.message` | Builder of a duplicated form: notice text | No answers and no links. The original doesn't change. | Sem respostas e sem links. O original não muda. |
| `formBuilder.copy.title` | Builder of a duplicated form: notice title | This is a copy | É uma cópia |
| `formBuilder.draft.copy` | Builder subtitle of a duplicated form: a copy, not saved as a form yet | Copy, still a draft | Cópia, ainda rascunho |
| `formBuilder.draft.failed` | Builder subtitle: the draft could not be kept | Draft not saved | Rascunho não salvo |
| `formBuilder.draft.failed.message` | Builder: the draft could not be kept; what she wrote is still on screen | Couldn't keep the draft. What you wrote is still here. | Não deu para guardar o rascunho. O que você escreveu continua aqui. |
| `formBuilder.draft.kept` | Toast after closing the builder without saving | Draft kept | Rascunho guardado |
| `formBuilder.draft.saved` | Builder subtitle: everything she wrote is kept as a draft | Draft saved | Rascunho salvo |
| `formBuilder.draft.saving` | Builder subtitle while what she wrote is being kept | Saving draft | Salvando rascunho |
| `formBuilder.indicator.ranges` | Points row in the builder. Plural. %lld is how many ranges | %lld ranges | %lld faixas |
| `formBuilder.indicator.span` | Points row in the builder. %lld is the most the answers can add up to | From 0 to %lld | De 0 a %lld |
| `formBuilder.newVersion.answers` | Plural. %lld is how many answers the form received | The %lld answers received don't change. | As %lld respostas recebidas não mudam. |
| `formBuilder.newVersion.answersUnknown` | The answers could not be counted | Answers already received don't change. | As respostas recebidas não mudam. |
| `formBuilder.newVersion.links` | Plural. %lld is how many links are still open | The %lld open links keep the version they were sent with. | Os %lld links abertos continuam na versão em que foram enviados. |
| `formBuilder.newVersion.none` | A form already sent, with no answers and no open links | Earlier versions stay as they were. | As versões anteriores continuam como eram. |
| `formBuilder.newVersion.title` | Builder of a form already sent, after a change. %lld is the version number | Saving makes version %lld | Ao salvar, vira a versão %lld |
| `formBuilder.noQuestions.message` | Builder of a form with no question | You can't test, save or send without one. Your draft is kept. | Sem perguntas não dá para testar, salvar nem enviar. O rascunho fica guardado. |
| `formBuilder.noQuestions.title` | Builder of a form with no question | Add at least one question | Falta pelo menos uma pergunta |
| `formBuilder.questions.count` | Builder section title. %lld is how many questions | Questions (%lld) | Perguntas (%lld) |
| `formBuilder.returns.message` | Builder opened from a send. %@ is the client's name | Sending to %@ is still open. | O envio para %@ continua aberto. |
| `formBuilder.returns.title` | Builder opened from a send: what happens after Save | After you save, you go back | Depois de salvar, você volta |
| `formBuilder.test` | Builder: the button that opens the test of the form, as a client would answer it | Test | Testar |
| `formBuilder.useTemplate` | Builder of a form with no question: menu of templates | Use a template | Usar um modelo |
| `formIndicator.issue.invalidRanges` | A range must start after the one before | Check where each range starts. | Confira onde cada faixa começa. |
| `formIndicator.issue.unreachable` | A range starts above the most the answers add up to. Both numbers are that most | The answers add up to %1$lld at most. Start this range at %2$lld or less. | As respostas somam no máximo %1$lld. Comece esta faixa em %2$lld ou menos. |
| `formIndicator.range.note.label` | Label before her own text for a range of points | Your text | Seu texto |
| `formLink.ending.message` | Notice: the request to turn the link off is on its way to the server | The link still opens until this is confirmed. | O link ainda abre até isso ser confirmado. |
| `formLink.ending.offline` | Notice: the link still opens until the iPhone connects | The link still opens. It stops as soon as your iPhone connects. | O link ainda abre. Ele para assim que o iPhone se conectar. |
| `formLink.ending.title` | Notice: turning a link off waits for the connection | No internet right now | Sem internet agora |
| `formLink.footnote.delivery` | Under a link she shared or copied | Bello Hub doesn't know if the message was delivered or read. | O Bello Hub não sabe se a mensagem foi entregue ou lida. |
| `formLink.footnote.lifetime` | Under a link that was just made | The link works for 30 days and takes one answer. | O link vale por 30 dias e aceita uma resposta. |
| `formLink.openAnswer` | Button on an answered link: opens the answer | See answer | Ver resposta |
| `formLink.raced.message` | Notice: that answer is kept like the others | It's kept in the record, like the others. | Está guardada na ficha, como as outras. |
| `formLink.raced.title` | Notice: an answer arrived before the link stopped | The answer came first | A resposta chegou antes |
| `formLink.reused.message` | Notice: no second link is made | We didn't make another. Just send it again. | Não criamos outro. É só mandar de novo. |
| `formLink.reused.title` | Notice: this client already has an open link for this form | You already have this link open | Você já tem este link aberto |
| `formLink.state.copied` | State of a form link: she copied it, nothing says it was pasted | Link copied | Link copiado |
| `formLink.state.ended` | State of a form link: it no longer opens | Link turned off | Link desativado |
| `formLink.state.ending` | State of a form link: she asked to turn it off and the server has not confirmed | Turning the link off | Desativando o link |
| `formLink.step.cancelRequested` | Step: she asked to turn the link off | You asked to turn it off | Você pediu para desativar |
| `formLink.step.copied.detail` | Step Link copied: she still has to paste it | Paste it in the conversation so it reaches the client | Cole na conversa para chegar ao cliente |
| `formLink.step.ended` | Step: the link was turned off | Turned off | Desativado |
| `formLink.step.ended.detail` | After the date it was turned off | the link no longer opens | o link não abre mais |
| `formLink.step.expired.detail` | After the date it expired | no answer | sem resposta |
| `formLink.step.notSent` | Step of a link that was made and not shared yet | Not sent to the client yet | Falta mandar para o cliente |
| `formLink.step.notSent.detail` | Detail of that step | Share or copy it | Compartilhe ou copie |
| `formLink.step.waiting.where` | Step Waiting for an answer. %@ is the client's first name | The answer shows here and in %@'s record | Ela aparece aqui e na ficha de %@ |
| `formLink.step.waitingToEnd` | Step: the request waits for the connection | Waiting for the connection | Esperando a conexão |
| `formLink.step.waitingToEnd.detail` | %@ is the client's first name | If %@ answers first, the answer arrives as usual | Se %@ responder antes, a resposta chega normalmente |
| `formLinks.empty.message` | A form never sent | Each client gets their own. Send the form to make the first. | Cada cliente recebe o seu. Envie o formulário para criar o primeiro. |
| `formLinks.empty.title` | A form never sent | No links yet | Nenhum link ainda |
| `formLinks.ended` | Section: links answered, expired or turned off | Ended | Encerrados |
| `formLinks.until` | Row of an open link. %@ is a short date | Works until %@ | Vale até %@ |
| `formLinks.waiting` | Section. %lld is how many links wait | Waiting for an answer (%lld) | Esperando resposta (%lld) |
| `formOrder.action` | Small action at the end of a section title: opens the list to drag | Reorder | Ordenar |
| `formOrder.questions` | Title of the sheet that reorders the questions | Reorder questions | Ordenar perguntas |
| `formQuestion.duplicate` | Menu of a question in the builder: makes a copy of the question | Duplicate | Duplicar |
| `formRemember.about` | Where the answer is kept. %@ is the client's first name | About %@ | Sobre %@ |
| `formRemember.after` | Over what the field will say | After | Depois |
| `formRemember.another` | The same row after one answer was kept | Remember one more | Lembrar mais uma |
| `formRemember.answer` | Section and menu: which answer | Answer | Resposta |
| `formRemember.change` | Small action: choose another answer | Change | Trocar |
| `formRemember.changeAnswer` | VoiceOver name of that action | Change to another answer | Trocar de resposta |
| `formRemember.changed.message` | What to do | Check what it says now and try again. | Confira o que ele diz agora e tente de novo. |
| `formRemember.changed.title` | The field changed while she was choosing | This field just changed | Este campo acabou de mudar |
| `formRemember.createField` | Button when she has no client field | Create field | Criar campo |
| `formRemember.detail` | Under that row. %@ is the client's first name | Keeps an answer in About %@. Optional. | Guarda uma resposta em Sobre %@. Opcional. |
| `formRemember.error.message` | Nothing was written. %@ is the client's first name | Nothing changed in About %@. Your choice is still here. | Nada mudou em Sobre %@. Sua escolha continua aqui. |
| `formRemember.error.title` | Keeping the answer failed | Couldn't keep it | Não foi possível guardar |
| `formRemember.kept.message` | The field and what it says | %1$@: %2$@ | %1$@: %2$@ |
| `formRemember.kept.see` | Button: opens the client's record. %@ is the first name | See in About %@ | Ver em Sobre %@ |
| `formRemember.kept.title` | After keeping an answer. %@ is the client's first name | It's now in About %@ | Agora está em Sobre %@ |
| `formRemember.newField` | Row: make a field here | New field | Novo campo |
| `formRemember.newField.comesBack` | In the new-field sheet opened from a client's answer. %@ is the client's first name | After you add it, you go back to %@'s answer. | Depois de adicionar, você volta para a resposta de %@. |
| `formRemember.newField.fromQuestion` | Under the options of a new field made from a client's answer | The name and options came from the question. Change what you like. | O nome e as opções vieram da pergunta. Mude o que quiser. |
| `formRemember.noFields.message` | What to do | Make one now. You come back to this answer. | Crie um agora. Você volta para esta resposta. |
| `formRemember.noFields.title` | She has no client field | You don't have a field for this yet | Você ainda não tem um campo para isto |
| `formRemember.now` | Over what the field says today | Now | Agora |
| `formRemember.onlyNumber` | A number field that does not take this answer | It only takes a number. | Só aceita um número. |
| `formRemember.onlyOptions` | A choice field that does not take this answer. %@ is a list of its options | It only takes %@. | Só aceita %@. |
| `formRemember.onlyYesNo` | A yes or no field that does not take this answer | It only takes yes or no. | Só aceita sim ou não. |
| `formRemember.source` | The answer it came from: the form's title and when | Where it came from: %1$@ · %2$@ | De onde veio: %1$@ · %2$@ |
| `formRemember.title` | Row, sheet and button: keeps an answer in the client's fields | Always remember | Lembrar sempre |
| `formRemember.where` | Section: which field | Where to keep it | Onde guardar |
| `formReview.compare.bothVersion` | Top of the comparison. %lld is the version | Both on version %lld | As duas na versão %lld |
| `formReview.compare.changedCount` | Under Compare on a form with no points. %lld is how many answers changed | %lld answers changed | %lld respostas mudaram |
| `formReview.compare.changedTitle` | Section. %lld is how many answers changed | What changed (%lld) | O que mudou (%lld) |
| `formReview.compare.first` | Row Compare on a client's first answer. %@ is the first name | This is %@'s first answer. The next one can be compared. | Esta é a primeira resposta de %@. A próxima já compara. |
| `formReview.compare.now` | Over today's points in the comparison | This answer | Esta resposta |
| `formReview.compare.otherQuestions` | Row Compare: the answer before used other questions | The previous answer used other questions, so there's nothing to compare. | A anterior usou outras perguntas, então não dá para comparar. |
| `formReview.compare.partial.why` | Why only some are compared. %lld is the version of the answer before | The previous answer used version %lld. The rest can't be compared. | A anterior foi na versão %lld. O resto não dá para comparar. |
| `formReview.compare.pointsOnly` | Points in the comparison | %lld points | %lld pontos |
| `formReview.compare.sameTitle` | Section. %lld is how many answers stayed | The same (%lld) | Igual (%lld) |
| `formReview.compare.shared` | Section: the questions of both versions | Questions in both versions | Perguntas das duas versões |
| `formReview.compare.sheetTitle` | Title of the comparison sheet | Compare | Comparar |
| `formReview.compare.summary` | Under Compare: points before and now | From %1$lld to %2$lld points | %1$lld para %2$lld pontos |
| `formReview.onlyYou` | Under an answer | Only you see this. | Só você vê. |
| `formReview.points.count` | Under that row. %lld is how many answers added points | %lld answers counted | %lld respostas contaram |
| `formReview.points.row` | Row of an answer: opens the whole sum | Where the points come from | De onde vêm os pontos |
| `formReview.points.title` | Title of the sheet with the whole sum | Points | Pontos |
| `formSend.choice.free` | Mark on the health form: free on every plan | Free | Grátis |
| `formSend.client.back` | Back from choosing the client to the send | Back | Voltar |
| `formSend.client.change` | Small action under the client's name in the send sheet | Change client | Trocar cliente |
| `formSend.client.hasLink` | Row of a client who already has an open link for this form | Already has a link for this form | Já tem um link deste formulário |
| `formSend.client.lastVisit` | Row of a client when choosing who receives the form. %@ is a short date | Last visit: %@ | Último: %@ |
| `formSend.client.title` | Title of the step that chooses who receives the form | Send to | Enviar para |
| `formSend.form.change` | VoiceOver hint on the chosen form's row | Shows the other forms. | Mostra os outros formulários. |
| `formSend.new` | Chip on the form she just made | New | Novo |
| `formSend.noHealth.message` | What to do | Choose its questions first. | Escolha primeiro as perguntas dele. |
| `formSend.noHealth.open` | Button: opens the health form | Open health form | Abrir formulário de saúde |
| `formSend.noHealth.title` | The health form has no questions chosen yet | Your health form isn't ready | Seu formulário de saúde não está pronto |
| `formSend.noPage.message` | Why | Form links open on it. | Os links de formulário abrem nela. |
| `formSend.noPage.open` | Button: opens the booking page settings | Open Booking page | Abrir Página de agendamento |
| `formSend.noPage.title` | Creating a form link needs her booking page online | Your page isn't online yet | Sua página ainda não está no ar |
| `formSend.notListed` | Under the list of forms in the send sheet | Drafts and archived forms aren't listed here. | Rascunhos e formulários arquivados não aparecem aqui. |
| `formSend.offline.message` | Trying again uses the same link, never a second one | Nothing was sent. Trying again won't make a second link. | Nada foi enviado. Ao tentar de novo, é o mesmo link, sem repetir. |
| `formSend.offline.title` | Creating a link failed without a connection | No connection | Sem conexão |
| `formSend.tryAgain` | Button after something failed | Try again | Tentar de novo |
| `formTest.again` | Test, last screen | Test again | Testar de novo |
| `formTest.backAndSave` | Test opened from the builder, last screen: closes the test and saves the form | Go back and save | Voltar e salvar |
| `formTest.continue` | Test: next question | Continue | Continuar |
| `formTest.end.message` | Test, last screen: what the client sees at the end, and that the rest is hers | Clients see “Answers sent”. Only you see the rest. | O cliente vê “Respostas enviadas”. O resto só você vê. |
| `formTest.end.noPoints` | Test, last screen of a form that adds no points | This form doesn't add up points. | Este formulário não soma pontos. |
| `formTest.end.result` | Test, last screen: over the result | With these answers | Com estas respostas |
| `formTest.end.title` | Test: the last screen | End of the test | Fim do teste |
| `formTest.nothingSent` | Under the questions of the test | Nothing is sent or saved. | Nada é enviado nem salvo. |
| `formTest.problem.number` | Test: the same line the client sees when the answer is not a number. %@ is an example number | Enter a number, like %@. | Digite um número, como %@. |
| `formTest.problem.required` | Test: the same line the client sees when a required question has no answer | Answer this question to continue. | Responda a esta pergunta para continuar. |
| `formTest.title` | Title of the test: she answers her own form as the client would | Test | Teste |
| `forms.action.archive` | Form menu and confirmation | Archive | Arquivar |
| `forms.action.duplicate` | Form menu | Duplicate | Duplicar |
| `forms.action.edit` | Form menu | Edit | Editar |
| `forms.action.restore` | Archived forms | Restore | Restaurar |
| `forms.action.test` | Form menu | Test | Testar |
| `forms.archive.done` | Toast | Form archived | Formulário arquivado |
| `forms.archive.message` | Confirmation, no open links | The answers stay. | As respostas ficam. |
| `forms.archive.messageLinks` | Confirmation. %lld is how many links are open | The answers stay. The %lld open links keep working until they expire. | As respostas ficam. Os %lld links abertos continuam valendo até expirar. |
| `forms.archive.restored` | Toast | Form restored | Formulário restaurado |
| `forms.archive.title` | Confirmation | Archive this form? | Arquivar este formulário? |
| `forms.archived.empty.message` | No archived forms | Forms you archive show here. | Os formulários que você arquivar aparecem aqui. |
| `forms.archived.empty.title` | No archived forms | Nothing archived | Nada arquivado |
| `forms.archived.intro` | Under that title | Not offered when you send. Answers are still here. | Não aparecem para enviar. As respostas continuam aqui. |
| `forms.archived.notice` | On the page of an archived form | This form is archived | Este formulário está arquivado |
| `forms.archived.restoreNamed` | VoiceOver label of Restore. %@ is the form's title | Restore %@ | Restaurar %@ |
| `forms.archived.see` | Link at the end of the library. %lld is how many | See archived (%lld) | Ver arquivados (%lld) |
| `forms.archived.title` | Title of the list of archived forms | Archived | Arquivados |
| `forms.counts.failed.message` | Under that notice and under the answers that did not open | They're still saved. | Elas continuam guardadas. |
| `forms.counts.failed.title` | Notice in the library: the answers could not be counted | Couldn't count the answers | Não deu para contar as respostas |
| `forms.draft.badge` | Chip of a form not saved yet | Draft | Rascunho |
| `forms.draft.continue` | Menu of a draft | Continue | Continuar |
| `forms.draft.discard` | Menu of a draft | Discard draft | Descartar rascunho |
| `forms.draft.discardMessage` | Confirmation | You'll lose what you wrote in it. | O que você escreveu nele se perde. |
| `forms.draft.discardTitle` | Confirmation | Discard this draft? | Descartar este rascunho? |
| `forms.draft.discarded` | Toast | Draft discarded | Rascunho descartado |
| `forms.draft.noQuestions` | Row of a draft with no question | No questions yet | Ainda sem perguntas |
| `forms.draft.stoppedAt` | Row of a draft. %lld is the question's number | Stopped at question %lld | Parou na pergunta %lld |
| `forms.draft.untitled` | A draft with no title | Untitled form | Formulário sem título |
| `forms.ended.message` | Under that notice | You can still read everything. Renew to create, edit and send. | Você lê tudo. Para criar, editar e enviar, renove. |
| `forms.ended.title` | Notice in the library: her Pro ended | Your Pro ended | Seu Pro acabou |
| `forms.error.save` | Archiving, restoring or discarding failed | Couldn't save this change. Check your iPhone's storage and try again. | Não foi possível salvar a alteração. Verifique o armazenamento do iPhone e tente de novo. |
| `forms.page.addsPoints` | Under a form's name: its answers add up points | adds up points | soma pontos |
| `forms.page.edit.draft` | Row Edit when she has changes she did not save | Changes not saved yet | Mudanças ainda não salvas |
| `forms.page.edit.hint` | Row Edit of a form's page | Questions and points | Perguntas e pontos |
| `forms.page.gone` | A form that is no longer there | This form is no longer on this iPhone. | Este formulário não está mais neste iPhone. |
| `forms.page.links` | Row and title: the links made from a form | Links | Links |
| `forms.page.links.none` | Row Links of a form never sent | None yet | Nenhum ainda |
| `forms.page.links.noneWaiting` | Row Links | None waiting for an answer | Nenhum esperando resposta |
| `forms.page.links.waiting` | Row Links. %lld is how many links wait | %lld waiting for an answer | %lld esperando resposta |
| `forms.page.menu` | VoiceOver label of the form's menu | More options | Mais opções |
| `forms.page.send` | Main button of a form's page | Send to a client | Enviar para um cliente |
| `forms.page.sendLocked` | Under Send when her Pro ended | Renew to send again. | Enviar volta quando você renovar. |
| `forms.page.test.hint` | Row Test of a form's page | Answer as a client would | Responda como o cliente |
| `forms.page.test.open` | Row Test when her Pro ended | Still available | Continua aberto |
| `forms.page.title` | Title of a saved form's page | Form | Formulário |
| `forms.row.toSee` | Chip: answers she has not seen yet. %lld is how many | %lld to see | %lld para ver |
| `forms.saved.later` | Button after saving a new form | Send later | Enviar depois |
| `forms.saved.title` | After a new form is saved | Form saved | Formulário salvo |
| `forms.saved.where` | Where a saved form is | It's in More, Forms. | Ele fica em Mais, Formulários. |
| `formsPro.title.create` | Pro sheet, opened from creating a form | Create and send your forms | Crie e envie seus formulários |
| `formsPro.title.edit` | Pro sheet, opened from editing a form | Edit your forms | Edite seus formulários |
| `formsPro.title.send` | Pro sheet, opened from sending a form | Send your forms | Envie seus formulários |
| `more.row.quickReplies.subtitle` | More row: what quick replies are for | Ready texts for messages | Textos prontos para mensagens |
| `more.row.recordFields.subtitle` | More row: what the record and visit fields are for | About the client and at each visit | Sobre o cliente e em cada atendimento |
| `more.row.tags.subtitle` | More row: what tags are for | To find clients in the list | Para achar clientes na lista |

## Changed texts (39)

| Key | English before | English now | pt-BR before | pt-BR now |
|---|---|---|---|---|
| `alerts.mailbox.imported.title` | Health forms received | Health forms received | Fichas de saúde recebidas | Formulários de saúde recebidos |
| `alerts.mailbox.unmatched.title` | A health form is waiting | A health form is waiting | Uma ficha de saúde está aguardando | Um formulário de saúde está aguardando |
| `alerts.mailbox.unopened.message` | Ask the client to send it again from the booking link. | Ask the client to answer again. You can create another link. | Peça ao cliente que envie de novo pelo link de agendamento. | Peça ao cliente para responder de novo. Você pode criar outro link. |
| `alerts.mailbox.unopened.title` | A form could not be opened | Couldn't open an answer | Não foi possível abrir uma ficha de saúde | Não foi possível abrir uma resposta |
| `clientRecord.news.kind.healthForm` | health form | health form | ficha de saúde | formulário de saúde |
| `clientRecord.news.one.healthForm` | Health form received | Health form received | Ficha de saúde recebida | Formulário de saúde recebido |
| `clientRecord.timeline.healthForm.title` | Health form | Health form | Ficha de saúde | Formulário de saúde |
| `clientRecord.timeline.kind.healthForm` | Health form | Health form | Ficha de saúde | Formulário de saúde |
| `clientRecord.timeline.toReview` | To review | To see | Para revisar | Para ver |
| `clientRecord.timeline.toSee` | To see | To see | Para ver | Para ver |
| `clients.badge.newHealthForm` | New health form | New health form | Nova ficha de saúde | Novo formulário de saúde |
| `clients.filter.toReview` | To review %lld | To see %lld | Para revisar %lld | Para ver %lld |
| `clients.toReview.footnote` | Answers, health forms and check-ins you haven't opened yet. | Answers, health forms and check-ins you haven't opened yet. | Respostas, fichas de saúde e check-ins que você ainda não abriu. | Respostas, formulários de saúde e check-ins que você ainda não abriu. |
| `formBuilder.readOnly.note` | Answers and results stay open. Links already sent work until they expire. | Answers and results stay open. Links already sent work until they expire. | Respostas e resultados continuam disponíveis. Links já enviados funcionam até expirar. | Respostas e resultados continuam disponíveis. Links já enviados funcionam até expirar. |
| `formBuilder.saved.version` | Saved as version %lld. Earlier answers stay as they are. | Saved as version %lld. Earlier answers stay as they are. | Salvo como versão %lld. As respostas anteriores não mudam. | Salvo como versão %lld. As respostas anteriores não mudam. |
| `formBuilder.title` | Form | Build form | Formulário | Montar |
| `formIndicator.ranges.hint` | The answers add up to %lld points at most. | The answers add up to %lld points at most. You name each range. Only you see them. | As respostas somam no máximo %lld pontos. | As respostas somam no máximo %lld pontos. Você dá o nome de cada faixa. Só você vê. |
| `formLink.cancel` | Cancel link | Turn off link | Desativar link | Desativar link |
| `formLink.cancel.confirm` | Cancel link | Turn off link | Desativar link | Desativar link |
| `formLink.cancel.confirmTitle` | Cancel this link? | Turn off this link? | Desativar este link? | Desativar este link? |
| `formLink.gone.message` | It was canceled on another device, or the client's data was deleted. | It was turned off on another device, or the client's data was deleted. | Ele foi desativado em outro aparelho ou os dados do cliente foram excluídos. | Ele foi desativado em outro aparelho ou os dados do cliente foram excluídos. |
| `formQuestion.section.answersValues` | Answers and values | Answers and points | Respostas e valores | Respostas e pontos |
| `formQuestion.values.hint` | You set each value, from 0. Clients see only the answers. | Clients see only the answers, never the points. | Você define cada valor, a partir de 0. O cliente vê só as respostas. | O cliente vê só as respostas, nunca os pontos. |
| `formReview.compare.partial` | Counting only the %1$lld of %2$lld questions in both versions. | Only %1$lld of %2$lld questions | Só nas %1$lld de %2$lld perguntas que as duas versões têm. | Só %1$lld de %2$lld perguntas |
| `formReview.result.yourText` | Your text for this range | Your text: %@ | Seu texto para esta faixa | Seu texto: %@ |
| `formReview.toast.reviewed` | Review saved | Review finished | Revisão salva | Revisão concluída |
| `formSend.choice.health` | Health form | Health form | Ficha de saúde | Formulário de saúde |
| `formSend.empty.message` | Set up your health form in More, Forms. | Set up your health form in More, Forms. | Configure sua ficha de saúde em Mais, Formulários. | Configure seu formulário de saúde em Mais, Formulários. |
| `formSend.error.noHealthForm` | Set up your health form in More, Forms first. | Set up your health form in More, Forms first. | Configure primeiro sua ficha de saúde em Mais, Formulários. | Configure primeiro seu formulário de saúde em Mais, Formulários. |
| `formSend.error.offline` | No connection. Try again once you're connected. | No connection. Try again once you're connected. | Sem conexão. Tente de novo quando a conexão voltar. | Sem conexão. Tente de novo quando a conexão voltar. |
| `forms.health.title` | Health form | Health form | Ficha de saúde | Formulário de saúde |
| `forms.intro` | Create once, send to any client. | Build it once. Clients answer with a link. | Crie uma vez e envie para qualquer cliente. | Você monta uma vez. O cliente responde pelo link. |
| `forms.moreRow.subtitle` | Your forms and the health form | Clients answer with a link | Formulários e ficha de saúde | O cliente responde por um link |
| `forms.row.responses` | %lld responses | %lld answers | %lld respostas | %lld respostas |
| `formsPro.body` | What you already have stays open. The health form is free. | What you already have stays open. The health form is free. | O que você já tem continua disponível. A ficha de saúde é grátis. | O que você já tem continua disponível. O formulário de saúde é grátis. |
| `more.row.personalization` | Respostas salvas | Opções salvas | Respostas guardadas | Opções guardadas |
| `more.row.personalization.subtitle` | Opções que você reaproveita nos atendimentos | Para anotar com um toque | Opções que reutiliza nos atendimentos | Para anotar com um toque |
| `more.row.recordFields` | Ficha e atendimento | O que anotar | Ficha e atendimento | O que anotar |
| `recordTemplate.answers.restore` | Voltar às respostas da profissão | Voltar às opções da profissão | Repor as respostas da profissão | Repor as opções da profissão |

## Keys no longer used, removed from the batches (80)

`clientRecord.fillField.failedMessage`, `clientRecord.fillField.failedTitle`, `clientRecord.history.timeline`, `clientRecord.remember.field.editHint`, `clientRecord.remember.title`, `fieldEditor.answers`, `fieldEditor.answers.add`, `fieldEditor.answers.delete`, `fieldEditor.answers.hint`, `fieldEditor.answers.prompt`, `fieldEditor.important.hint`, `fieldEditor.title.client`, `fieldEditor.title.newClient`, `fieldEditor.title.newVisit`, `fieldEditor.title.visit`, `formBuilder.indicator.upTo`, `formBuilder.preview`, `formBuilder.question.number`, `formBuilder.question.optional`, `formBuilder.responses.where`, `formBuilder.section.responses`, `formBuilder.section.version`, `formBuilder.version.current`, `formBuilder.version.next`, `formBuilder.version.note`, `formIndicator.range.earlier`, `formIndicator.range.later`, `formIndicator.range.start`, `formLink.chip.answered`, `formLink.chip.expired`, `formLink.chip.waiting`, `formLink.footnote`, `formLink.step.answered.detail`, `formLink.step.waiting.detail`, `formLink.toast.cancelled`, `formLink.today`, `formLink.tomorrow`, `formPreview.empty`, `formPreview.footer`, `formPreview.note`, `formPreview.title`, `formReview.compare.points`, `formReview.compare.ranges`, `formReview.decision.choose`, `formReview.decision.history`, `formReview.decision.history.detail`, `formReview.decision.title`, `formReview.decision.update`, `formReview.decision.update.detail`, `formReview.keptAs`, `formReview.result.headline`, `formReview.results.title`, `formReview.update.confirm`, `formReview.update.field`, `formReview.update.noFields`, `formReview.update.noFieldsHint`, `formReview.update.source`, `formReview.update.title`, `formReview.update.value`, `formReview.updated.message`, `formReview.updated.title`, `formSend.intro`, `forms.create.hint`, `forms.empty.body`, `forms.empty.title`, `forms.row.noResponses`, `forms.row.withoutPoints`, `formsPro.title`, `recordTemplate.addField`, `recordTemplate.detail.answers`, `recordTemplate.intro.client`, `recordTemplate.intro.visit`, `recordTemplate.section.clientFields`, `recordTemplate.tab.client`, `recordTemplate.tab.visit`, `recordTemplate.title`, `savedAnswers.intro`, `savedAnswers.section.client`, `savedAnswers.section.visit`, `savedAnswers.title`
