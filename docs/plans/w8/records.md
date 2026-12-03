# Records and visits: rows, decisions and proof

Branch `flow/w8-records`. One row per board and per requirement; `scripts/check-prototype-rows.py` reads this file.
Boards with the tag "hoje" show the app before the change, so they need no row of their own.

## Decisions (drafts; the coordinator numbers them)

| Draft | Decision | Why |
|---|---|---|
| R-D1 | Remembered lines are a new optional list on the client (`rememberedLines`), next to the Observation text, which is never rewritten. | No loss and no migration: old stores open as they are; the old text reads as one line with no date. |
| R-D2 | One new-field sheet for every door; the door fixes the place (about the client or each visit) and gets the created field back. | Boards 8E, 8F, 7C, 10I and 14G are the same sheet; a second version would drift. |
| R-D3 | Toasts never carry a client's name: "Salvo em Sobre Marina" reads "Salvo em Sobre". | Rule of docs/06 and the coordinator's limits. |

## Boards

| Code | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| 8B | Aba Sobre o cliente. A linha sob as abas diz quando você preenche e onde aparece. | board, proposta |  |  | open |
| 8C | Aba Em cada atendimento. O que o app pergunta a cada vez que você registra. | board, proposta |  |  | open |
| 8E | Novo campo, sobre o cliente. A mesma tela, por qualquer porta. O lugar já vem escolhido pela porta. | board, proposta |  |  | open |
| 8F | Novo campo, em cada atendimento. O mesmo, com o lugar do dia. O app não pergunta nada. | board, proposta |  |  | open |
| 8G | Editar um campo. A mesma tela para as duas abas. "Em uso" é novo nos campos sobre o cliente. | board, proposta |  |  | open |
| 8H | Mudar a ordem. Arraste pela alça, ou segure e use o menu. Já funciona assim. | board, proposta |  |  | open |
| 8I | Desligar um campo. Hoje, nos campos sobre o cliente, só dá para excluir. Precisa do seu sim (escolha 5). | board, nova |  |  | open |
| 8K | Opções salvas. Os mesmos dois grupos de O que anotar. | board, proposta |  |  | open |
| 8L | Mudar uma opção. Trocar uma palavra não mexe no que já foi escrito. | board, não muda |  |  | open |
| 8M | Campo novo, sobre o cliente. Entra no fim da lista e já aparece em Sobre, na ficha de cada cliente. | board, proposta |  |  | open |
| 8N | Campo novo, em cada atendimento. Já aparece no próximo atendimento que você registrar. | board, proposta |  |  | open |
| 8O | Excluir: confirmar. Pergunta antes, e oferece desligar, que é mais leve. | board, proposta |  |  | open |
| 8P | Campo desligado, na ficha. O valor antigo continua, marcado. Só não aparece mais para preencher. | board, nova |  |  | open |
| 8Q | Em quais serviços aparece. Ligue e desligue num toque. Já existe em cada campo do atendimento. | board, proposta |  |  | open |
| 9A | Início. O cartão de hoje ganha três linhas: o que é importante e como foi a última vez. Hoje ele não mostra nada disso. | board, proposta |  |  | open |
| 9B | Agenda. A visita já mostra "Para lembrar" quando há algo. Tocar abre o resumo. | board, não muda |  |  | open |
| 9C | Agendamento, com o resumo. O resumo fica no topo, em ordem: alergias, o que lembrar, última vez. Hoje essas partes ficam espalhadas pela tela. | board, proposta |  |  | open |
| 9D | Muita coisa para lembrar. Alergias aparecem sempre inteiras. O resto mostra as duas primeiras linhas e quantas faltam. | board, proposta |  |  | open |
| 9E | Primeira vez. Sem histórico, a tela diz isso e oferece um passo só. | board, proposta |  |  | open |
| 9F | Nada anotado na última vez. Não inventa nada. Dá para anotar aquele dia, se ainda lembrar. | board, proposta |  |  | open |
| 9G | App bloqueado. Nenhum nome e nenhuma alergia aparecem antes de desbloquear. | board, não muda |  |  | open |
| 10B | Registrar atendimento. No topo, Sobre Marina é só para ler. Embaixo, só o que é de hoje. Usar como base já existe. | board, proposta |  |  | open |
| 10C | Os campos do dia. Opções prontas, um toque cada. Vêm da sua profissão e do que você já usou. | board, não muda |  |  | open |
| 10D | O fim do formulário. "Lembrar na próxima vez" vale uma vez e já existe. "Novo campo" aqui é novo: hoje só em Mais. | board, proposta |  |  | open |
| 10G | Usar como base. Copia do último atendimento do mesmo serviço. Você confere antes de finalizar. | board, não muda |  |  | open |
| 10H | Ler Sobre Marina sem sair. Abre por cima. O rascunho fica onde está. | board, proposta |  |  | open |
| 10I | Novo campo, aqui mesmo. A mesma tela de O que anotar. Criado aqui, vale para este e para os próximos atendimentos. | board, nova |  |  | open |
| 10J | O campo novo no formulário. Aparece onde fez falta e continua nos próximos. Nada do que você escreveu se perde. | board, nova |  |  | open |
| 10K | Falta um campo necessário. O app leva até o que falta. Só o que você marcou como necessário trava. | board, não muda |  |  | open |
| 10L | Sair no meio. O rascunho fica salvo. Dá para terminar depois. | board, não muda |  |  | open |
| 10M | Voltar depois. Ligação, outro cliente, bateria: o rascunho espera no Início e na ficha. | board, não muda |  |  | open |
| 10N | De onde parou. Tudo como você deixou, mesmo se o app fechou. | board, não muda |  |  | open |
| 10O | Sem internet. Sem internet nada muda: tudo é salvo neste iPhone. | board, não muda |  |  | open |
| 10P | Não deu para salvar. O app tenta de novo e não fecha sem avisar. | board, não muda |  |  | open |
| 10Q | Atendimento salvo. O cartão é novo e não atrapalha: nada vem marcado e Concluir está sempre ali. O que já está em Sobre Marina não é oferecido. | board, proposta |  |  | open |
| 10R | Um toque, lembrado. Vira uma linha em Observação, que já aparece antes de todo atendimento. Novo: a data da linha. | board, proposta |  |  | open |
| 10S | Escrever o que lembrar. Para quando nenhuma opção diz tudo. Uma frase basta. | board, nova |  |  | open |
| 10T | Desfeito. Tocar de novo, ou em Desfazer, tira a linha de Sobre Marina. | board, nova |  |  | open |
| 10U | Não deu para lembrar. Uma falha aqui não mexe no atendimento. | board, nova |  |  | open |
| 10V | Detalhes do atendimento. O título diz o dia. Hoje é só "Atendimento". | board, proposta |  |  | open |
| 10W | Menu dos detalhes. Uma linha nova no menu que já existe, para quem só lembrou depois. | board, proposta |  |  | open |
| 14A | Ficha, o topo. O mesmo resumo do agendamento, menor. "Última vez" é novo aqui. | board, proposta |  |  | open |
| 14B | Histórico. Ícone, data e a palavra Atendimento: dá para saber o que é cada linha. | board, proposta |  |  | open |
| 14C | Sobre Marina. Proposta para a aba Informações de hoje. O ícone da pessoa marca o que vale sempre. Tocar numa linha corrige. | board, proposta |  |  | open |
| 14D | Depois de "Lembrar sempre". A linha nova, com a data. Aparece em Importante saber no próximo atendimento. | board, proposta |  |  | open |
| 14E | Corrigir ou tirar. Cada linha pode ser corrigida ou tirada. A data é nova: hoje a observação é um texto só. | board, proposta |  |  | open |
| 14F | Tirado, com desfazer. Sem pergunta antes: dá para desfazer. O atendimento daquele dia não muda. | board, nova |  |  | open |
| 14G | Novo campo, dentro da ficha. Criado aqui, vale sempre, para todos os clientes. A mesma tela das outras portas. | board, nova |  |  | open |
| 14H | O campo novo em Sobre. Já pronto para preencher. | board, nova |  |  | open |
| 14I | Preencher. Um campo por vez. | board, não muda |  |  | open |
| 14J | Salvando. A tela só fecha quando o dado estiver guardado. | board, nova |  |  | open |
| 14K | Não deu para salvar. Hoje a tela fecha antes e o dado se perde. | board, proposta |  |  | open |
| 14L | Sair sem salvar. A mesma pergunta do resto do app. Hoje o X fecha sem perguntar. | board, nova |  |  | open |
| 14M | Guardado. Volta para o lugar onde você estava. | board, proposta |  |  | open |
| 14N | Ficha nova, nada anotado. Os campos já vêm prontos. Preencha só o que souber. | board, proposta |  |  | open |
| 14O | Um atendimento antigo. Depois de 24 horas só muda por correção. Lembrar sempre continua livre. | board, proposta |  |  | open |
| 14P | Menu de um atendimento antigo. O mesmo menu, com Lembrar sempre no alto. | board, proposta |  |  | open |
| 14Q | Lembrar sempre, depois. As opções são o que foi anotado naquele dia. O atendimento não muda. | board, nova |  |  | open |
| 14R | Corrigir um atendimento bloqueado. O original não muda. A correção entra como nova linha. | board, não muda |  |  | open |
| 13D | Escuro: antes de atender. O aviso de alergia continua o mais forte da tela. | board, proposta |  |  | open |
| 13E | Escuro: atendimento salvo. O cartão opcional fica calmo; Concluir é o mais claro. | board, proposta |  |  | open |
| 13I | Letra grande: O que anotar. As duas abas ficam uma embaixo da outra. | board, proposta |  |  | open |
| 13J | Letra grande: antes de atender. Alergias primeiro, inteiras. O resto rola para baixo. | board, proposta |  |  | open |
| 13N | Árabe: O que anotar. Texto de exemplo. A palavra árabe para "ficha" é a maior mudança e pode ser uma etapa à parte. | board, proposta |  |  | open |
| 13O | Árabe: antes de atender. Ícones à direita, texto da direita para a esquerda. | board, proposta |  |  | open |

## Requirements

| Code | What it asks | Kind | Where | Proof | Status |
|---|---|---|---|---|---|
| F4.2 | The field area must make the client-versus-visit distinction visible before creation, including where the result will be read. Avoid asking users to u | requirement |  |  | open |
| F4.3 | The client record keeps History, Photos, Information and Documents discoverable, respecting the shared section switcher's current text-size behavior. | requirement |  |  | open |
| F5.1 | New fields start in the context chosen by the user. Expose field name/type and essential input first; retain service applicability, required-before-fi | requirement |  |  | open |
| F5.2 | Retain current five field kinds and reusable option controls. Use explicit reorder controls with accessible alternatives. Hiding or removing a definit | requirement |  |  | open |
| F5.3 | Avoid empty field walls: keep a modest relevant default, progressively reveal additions, and expose Add field where the professional needs it. Never a | requirement |  |  | open |
| F5.4 | Client-field Save currently calls a void callback that starts an async task and dismisses the sheet immediately. Correct this: keep the typed value an | requirement |  |  | open |
| F5.5 | Visit recording needs a clear “saved here” destination. After saving, the existing completion/return path should make it easy to open that visit's det | requirement |  |  | open |
| F5.6 | Verify repeated visits keep separate values, and changing a definition or reusable answer never silently rewrites past sessions. Do not backfill unkno | requirement |  |  | open |
| F5a.1 | More: the existing compact settings rows, with short role-based subtitles only where they resolve ambiguity. Avoid another configuration dashboard bet | requirement |  |  | open |
| F5a.2 | Field configuration: visible Client / Visit scope, relevant profession only when needed, active fields and a clear Add field action. Field creation st | requirement |  |  | open |
| F5a.3 | Client record: compact identity, essential Important to know and relevant news, then the familiar content switch. No pile of identical score/booking/p | requirement |  |  | open |
| JA-A | A new esthetician distinguishes client field, visit field, client form, reusable option and tag without being | requirement |  |  | open |
| JA-B | Create a field for a person, fill it, find it under Information, mark it important, change the definition without | requirement |  |  | open |
| JA-C | Record two visits with different custom values, find each in History, and retain prior details after edits or | requirement |  |  | open |
| JA-O | Sign-out, lock, background, account change, process termination and iCloud/version arrival preserve the intended | requirement |  |  | open |
| JA-P | Visual checks cover English and pt-BR plus stress languages such as German and Arabic; all fourteen languages | requirement |  |  | open |
| R01 | A field editor closes before its asynchronous save finishes | requirement |  |  | open |
| R11 | Saved answers versus received answers can be mistaken for the same data | requirement |  |  | open |
| R12 | Field configuration versus field value needs scope cues | requirement |  |  | open |
| R14 | Timeline and form comparison have different baselines | requirement |  |  | open |
| M1 | A vault, defaults and drafts written by main (PR #24) open in the new app with every client, visit, photo, form, link and answer intact: an upgrade te | requirement |  |  | open |
| M2 | Export, backup, client merge, client deletion and account deletion carry or remove every new piece of data | requirement |  |  | open |
| M3 | No new data leaves the iPhone; nothing new in logs, analytics, notifications or URLs | requirement |  |  | open |
| F3.1 | The seven concepts (client field, visit field, form question, health form, reusable option, tag, indicator) keep their own meaning, place and filler everywhere | requirement |  |  | open |
| F3.2 | Defining a field or a form fills nothing and changes no history; an answer changes a record only after explicit review and confirmation | requirement |  |  | open |
| F3.3 | Copywriter and translator in fourteen localizations; her client/patient word; options never called client replies | requirement |  |  | open |
| F12.1 | One clear primary action, natural sheet sizes, stable return, kit controls, existing motion | requirement |  |  | open |
| F12.2 | Small, standard and large iPhone, light and dark, large text, Increase Contrast, Reduce Motion, long names, long numbers, empty and full records | requirement |  |  | open |
| F12.3 | VoiceOver, keyboard, Switch Control and Voice Control: distinct meanings, no drag-only action, focus kept, contrast measured, no green/red score cards | requirement |  |  | open |
