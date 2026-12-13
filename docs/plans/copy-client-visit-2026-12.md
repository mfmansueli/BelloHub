# Copy: Client and visit (English master + pt-BR)

Source: `design/prototype/cliente-atendimento-2026-12/index.html` with `docs/plans/client-visit-canvas-2026-12.md` (owner-approved 2026-12-10). This file sets the English master and the pt-BR for the canvas's new visible text, before the build.
Scope: boards tagged *muda* and *novo*. *Hoje*, *fica*, *sai* and pointer boards keep their strings. The developer tables CV-CX0, CX2 and CX3 are not UI. The What to record words come from the More file (docs/plans/copy-more-2026-12.md), the same strings.

How to read it:
- No string keys are created here; the build tracks add the keys to their batch files and the translator adapts the other 12 localizations from the English.
- Values the app fills in are written `{name}`, `{date}`, `{time}`, `{n}`…; the build picks the format specifiers. Plural rows show the `other` form with `(one: …)`.
- "Existing x.y" means the catalog already says it: reuse that key, don't write a new string.
- Left out on purpose: sample data (names, services, times, notes she wrote), the profession catalog's item and suggestion names, notes inside the phones meant for review, and the developer tables.
- Rules applied: docs/07 §4.3 (LANG-01: no gendered client and no agreement with her; pt-BR uses the generic *o cliente / os clientes*), the glossary, COPY-1 (one short line, live results "Clients see: …" / "Os clientes veem: …"), and the app's own words: "Colocar valores", "Os clientes veem", "opcional".

## Settled words (the canvas's "Words for the copywriter")

| Canvas draft | English (master) | pt-BR | Why |
|---|---|---|---|
| Novo agendamento (menu ⋯) | Book | Agendar | Existing clientRecord.action.book: one verb for the same action (I14). "New appointment" stays the form's title. |
| A voltar / Não volta há 2+ meses | Due to return | Para voltar | Existing catalog.sample.filterDue; filter and list band. |
| Bom lembrar · Importante saber · O que lembrar | Important to know · What to remember | Importante saber · O que lembrar | The two groups of MR-O10; "Important to know" is existing clientProfile.important.title. |
| Dados · Contato e dados | Contact and details | Contato e dados | One title; it says what is inside. |
| Exportar dados · Exportar ficha | Export record | Exportar ficha | Existing exportRecord.title; one home (Documents). |
| Lembrar sempre | Keep on record | Guardar na ficha | "Remember" stays the client reminder in Documents; this one keeps a line on the record for every visit. |
| Levar para o registro | Add to visit | Levar para o atendimento | The screen is "Register visit" (clientRecord.register). |
| Prefiro escrever / Tentar de novo (buttons) | Keep my words as a note (button) + "Try again" in the notice | Manter minhas palavras como observação (botão) + "Tentar de novo" no aviso | The bottom button keeps one name; the retry lives in the notice. |
| Nota privada / Nota para este atendimento | Note for this visit | Nota deste atendimento | Says what the note is about; the same words in New appointment (CV-NA1) and the visit (CV-NA8). |
| Guardar para a próxima (switch) | Just this time · Save to suggestions | Só desta vez · Salvar nas sugestões | The More canvas words (MR-C16). |
| Aparece em: … (new) | Shows in: … | Aparece em: … | The live line under every note; it names the place and who sees it. |
| Confirmar agendamento / Agendar mesmo assim / Escolher outro horário | Book (corner) + "Overlaps {name} at {time}." + "Pick another time" | Agendar (canto) + "Bate com {name}, {time}." + "Escolher outro horário" | The button never changes name; the line says the conflict, she still decides. |
| Novo cliente / nova cliente; o cliente / a cliente | New client; the client | Novo cliente; o cliente | LANG-01 (docs/07 §4.3): the grammatical generic; she can still rename the term (OnboardingClientTerm). Every "ela" / "a cliente" of the boards becomes neutral below. |
| Juntar com outra ficha | Merge with another record | Mesclar com outra ficha | Glossary *merge*. |
| Volta em (visit field, the client's return) | Follow-up in | Retorno em | Glossary *follow-up*; "Volta em" stays her own return date on the pause sheet (More, MR-B5). |
| Do seu papel (Add menu) | From paper | De um papel | "Do seu papel" can read as "your role"; the item scans a paper form. |
| Encerrar (visit button) | Finalize | Finalizar | Existing visitForm.finalizeShort; "required to finalize" in What to record uses the same verb. |
| Não deu para … / Não foi possível … | Couldn't … | Não deu para … | One failure pattern, then what is safe and the way out. |
| Arabic boards (TP6, NA11, MC2) | — | — | Translator (docs/07 §4.1). |

## Clients list, new client, edit (s-clientes)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-CL2 | Add menu item | Import many at once | Importar vários de uma vez | Generic plural (LANG-01). |
| CV-CL2 | Item subtitle | From Contacts or a spreadsheet | Dos Contatos ou de uma planilha |  |
| CV-CL3 | Failed save (level-3 notice) | Couldn't save. What you typed is still here. | Não deu para salvar. O que você digitou continua aqui. | With "Try again". |
| CV-CL3 | Field error under the name | Add a name. | Escreva o nome. | No "dela" (LANG-01). |
| CV-CL4 | Row subtitle (how this client books) | Books through your link | Agenda pelo seu link |  |
| CV-CL4 | Export row (link to its home) | In Documents | Em Documentos | One home (MR-R11). |
| CV-CL4 | Row | Merge with another record | Mesclar com outra ficha | Glossary. |

## Top of the record (s-topo)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-TP1 | Cover line | Last time: {date} · {service} | Última vez: {date} · {service} | Existing home.next.lastTime. |
| CV-TP1 | Cover line | Follow-up in {month} | Retorno em {month} |  |
| CV-TP1 | Cover notice | New health form answer · +{n} | Resposta nova do formulário de saúde · +{n} | At most two notices (D161). |
| CV-TP1 | Appointment line | {service} · confirmed | {service} · confirmado |  |
| CV-TP2 | Cover line | Client since today | Cliente desde hoje |  |
| CV-TP2 | Health form card subtitle | Send it before the first visit | Mande antes da primeira visita | Glossary *Primeira visita*. |
| CV-TP2 | History empty line | No visits yet: what you register shows here. | Nenhum atendimento ainda: o que você registrar aparece aqui. |  |
| CV-TP3 | Menu item | Register a reaction | Registrar reação | Glossary *register*. |
| CV-TP7 | Notice (call failed) | This iPhone can't make calls right now. | Este iPhone não faz ligações agora. |  |

## About (s-sobre)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-SO1 | Group headers | Important to know · What to remember | Importante saber · O que lembrar | Settled above. |
| CV-SO1 | Plan row | Session {n} of {total} · every {n} weeks | Sessão {n} de {total} · a cada {n} semanas | Glossary *session*. |
| CV-SO1 | Quiet link at the end | Edit what to record | Ajustar o que anotar | More canvas: it opens More › What to record. |
| CV-SO2 | Value of an empty item | Not filled in yet | Ainda vazio |  |
| CV-SO3 | Sheet title | {name}'s allergies | Alergias de {name} |  |
| CV-SO3 | Last row of the checked list | Other… | Outra… |  |
| CV-SO3 | Live line | On the record and in the visit: ⚠ Allergy: {list} | Na ficha e no atendimento: ⚠ Alergia: {list} |  |
| CV-SO4 | Failed save (level-3 notice) | Couldn't save. What you checked is still here. | Não deu para salvar. O que você marcou continua aqui. |  |
| CV-SO5 | Section title | Contact and details | Contato e dados |  |
| CV-SO7 | Plan: picker | Every | A cada |  |
| CV-SO7 | Plan: session date | around {date} | por volta de {date} |  |
| CV-SO7 | Plan: row action | Book session {n} | Agendar sessão {n} |  |
| CV-SO7 | Plan: undated sessions | to be set | a combinar |  |

## History, photos (s-historico, s-fotos)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-HI1 | Row status | Canceled by the client | Cancelado pelo cliente | LANG-01. |
| CV-HI1 | Row subtitle | {date} · answered through the link | {date} · respondido pelo link |  |
| CV-HI2 | Line on a canceled appointment | Canceled through your link, {n} day before: within your free changes. (other: {n} days before) | Cancelado pelo seu link, {n} dia antes: dentro das alterações sem custo. (other: {n} dias antes) | The draft "Sem multa (você não cobra)" stated a fee policy the app doesn't know; this says the fact from her rule (glossary *free changes*). Outside the window: "…: after your free changes." / "…: depois das alterações sem custo." |
| CV-HI3 | Section title | Photos without a visit | Fotos sem atendimento |  |
| CV-HI3 | Footer | Each choice saves right away. | Cada escolha já fica salva. |  |
| CV-HI3 | Row | Photo from {date} | Foto de {date} |  |
| CV-HI3 | Action | Place in visit | Colocar no atendimento | Existing organizePhotos.place. |
| CV-FO1 | Photo use line | Photo use: progress only. {name} didn't allow social media (consent of {date}). | Uso de imagem: só para acompanhamento. {name} não autorizou redes sociais (consentimento de {date}). | What her consent record says; no judgment. |
| CV-FO2 | Viewer line | Who can see: only you | Quem pode ver: só você |  |
| CV-FO2 | Viewer line | {name} allowed photos for progress only. | {name} autorizou fotos só para acompanhamento. |  |
| CV-FO3 | Action | Choose from Photos | Escolher das Fotos | Glossary *Photos (iPhone app)*. |

## Documents (s-documentos)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-DO1 | Group header | Waiting on the client · {n} | Esperando o cliente · {n} | LANG-01 generic; covers answers and signatures. |
| CV-DO1 | Row subtitle | {document} · sent {n} days ago (one: sent yesterday) | {document} · enviado há {n} dias (one: enviado ontem) |  |
| CV-DO1 | Row subtitle | Expired yesterday | Venceu ontem | "Expired {date}" for older. |
| CV-DO1 | Chip / action | Expired · Send again | Vencido · Reenviar |  |
| CV-DO1 | Group header | On file · {n} | Guardados · {n} | Existing clientRecord.documents.kept. |
| CV-DO1 | Row subtitle | Answered {when} · review in {month} | Respondido {when} · revisar em {month} |  |
| CV-DO1 | Row subtitle | Signed here · {date} | Assinado aqui · {date} |  |
| CV-DO1 | Patch test subtitle | {product} · no reaction | {product} · sem reação | Her recorded result. |
| CV-DO1 | Quiet link at the end | Export record (PDF) | Exportar ficha (PDF) |  |
| CV-DO2 | Add menu item | From paper | De um papel | Settled above. |
| CV-DO2 | Add menu section | On the client's phone | No celular do cliente | LANG-01. |
| CV-DO2 | Add menu section | Now, on your iPhone | Agora, no seu iPhone |  |
| CV-DO4 | Error (level-3 notice) | Couldn't open "{file}". The file is still saved. | Não deu para abrir "{file}". O arquivo continua guardado. |  |
| CV-DO6 | Patch test field | Area | Local |  |
| CV-DO6 | Patch test value | Result in {n} h | Resultado em {n} h |  |
| CV-DO6 | Live line | At the top of the record: ⚠ Patch test reaction: {product} | No topo da ficha: ⚠ Reação no teste: {product} | Glossary *patch test*. |
| CV-DO7 | Signed copy subtitle | Signed here · {date} · version {n} | Assinado aqui · {date} · versão {n} |  |
| CV-DO8 | Export: group header | For whom | Para quem |  |
| CV-DO8 | Export: option | For {name} | Para {name} |  |
| CV-DO8 | Option subtitle | Without your internal notes | Sem suas notas internas | Existing exportRecord.notes "Internal notes". |
| CV-DO8 | Export: option | For another professional | Para outro profissional |  |
| CV-DO8 | Option subtitle | With health and treatments | Com saúde e tratamentos |  |
| CV-DO8 | Export: group header | What's included | O que vai |  |
| CV-DO8 | Export: switch | Treatments | Tratamentos |  |

## The client's answer (s-resposta)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-RE1 | Header line | {form} · {when} · through the link | {form} · {when} · pelo link |  |
| CV-RE1 | Group header | Allergies in the answer | Alergias na resposta | "Que ela anotou" assumed a gender. |
| CV-RE1 | Group header | Changed since last time | Mudou desde a última vez |  |
| CV-RE1 | Link | See all {n} | Ver as {n} |  |
| CV-RE1 | Group header (her fields) | Your part | Sua parte |  |
| CV-RE1 | Footer (privacy) | Only you see this. Opening it marks it as seen. | Só você vê. Abrir já marca como visto. |  |
| CV-RE3 | Keep on record: sheet title | Keep on record | Guardar na ficha | Settled above. |
| CV-RE3 | Row | Where | Onde |  |
| CV-RE3 | Preview lead-in | It will look like this | Vai ficar assim |  |
| CV-RE3 | Source line | From: {source}, {when}. | Veio de: {source}, {when}. |  |
| CV-RE3 | Footer | Shows at the top of the record and in every visit. | Aparece no topo da ficha e em cada atendimento. | The draft said "in red": colour is not a message (accessibility). |
| CV-RE4 | Error (level-3 notice) | Couldn't open this answer. It's still saved on this iPhone; try again in a moment. | Não deu para abrir esta resposta. Ela continua guardada neste iPhone; tente de novo em instantes. | One sentence (rule 6). |

## New appointment (s-novoag)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-NA1 | Client row subtitle | Important to know: {items} | Importante saber: {items} |  |
| CV-NA1 | Field | Note for this visit | Nota deste atendimento | Settled above. |
| CV-NA1 | Field placeholder | e.g. has a question about the peel | Ex.: quer tirar uma dúvida sobre o peeling |  |
| CV-NA1 | Live line | Shows in: Before you start, on the day. Only you see it. | Aparece em: Antes de começar, no dia. Só você vê. |  |
| CV-NA3 | Hint | Pick a day and time. | Escolha o dia e o horário. |  |
| CV-NA4 | Conflict line | Overlaps {name} at {time}. | Bate com {name}, {time}. |  |
| CV-NA4 | Link | Pick another time | Escolher outro horário | The canvas also draws "Bloquear": if it is today's block-time action, reuse its label; otherwise drop it. |
| CV-CX1 | Line: outside her hours | {time} is after your hours (until {end}). You can still book it; your page doesn't offer this time to clients. | {time} é depois do seu horário (até {end}). Dá para agendar; sua página não oferece este horário aos clientes. | Decision 9: it never blocks. |
| CV-CX1 | Line: on a block | Overlaps your block: {block}, {range}. | Bate com um bloqueio: {block}, {range}. |  |
| CV-NA5 | Message preview lead-in | {name} gets: | {name} recebe: |  |
| CV-NA5 | Link | Edit text | Editar texto |  |
| CV-NA5 | Button | Send on WhatsApp | Enviar pelo WhatsApp |  |
| CV-NA6 | Error (level-3 notice) | Couldn't open your clients and services. Unlock your iPhone and try again. | Não deu para abrir seus clientes e serviços. Desbloqueie o iPhone e tente de novo. |  |
| CV-NA6 | Empty line | Add the first one to book. | Adicione o primeiro para agendar. |  |
| CV-NA8 | Live line (appointment) | Shows in: Before you start, on this day only. Only you see it. | Aparece em: Antes de começar, só neste dia. Só você vê. | Settled 2026-12-11 (LANG-63): the shared `note.appearsIn.appointmentDay` ("…only on {date}.") plus its own sentence `appointment.note.onlyYou`, not shown under a note the client wrote. |
| CV-NA10 | Selected row (accessibility value) | Selected | Selecionado | The iOS word. |

## Before and during the visit (s-antes, s-durante)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-AN1 | Health form line | Not answered yet | Ainda não respondido |  |
| CV-AN1 | Consent line | Suggested consent · not signed | Consentimento sugerido · não assinado |  |
| CV-AN1 | Footer | Just a suggestion: nothing here stops the visit. | É só uma sugestão: nada aqui impede o atendimento. | Organizer, not clinician. |
| CV-AN2 | Health form line | Answered on {date}. Time to update it. | Respondido em {date}. Hora de atualizar. |  |
| CV-AN2 | Action | Ask by link | Pedir por link |  |
| CV-AN2 | Consent line | Signed version {n}. The text has changed since. | Assinou a versão {n}. O texto mudou depois. |  |
| CV-AN3 | Done line | Health form and consent up to date. | Formulário de saúde e consentimento em dia. | Paperwork status only. |
| CV-AN4 | Failed mark (level-3 notice) | Couldn't mark it as done. Nothing changed. | Não deu para marcar como feito. Nada mudou. |  |
| CV-DU1 | Chip action | Remove | Tirar |  |
| CV-DU1 | Bottom hint | Next: {item} | Próximo: {item} |  |
| CV-DU2 | Chip subtitle | New word · this visit only | Palavra nova · só neste atendimento |  |
| CV-DU2 | Question | Use "{word}" again? | Usar "{word}" de novo? | Answers: Just this time · Save to suggestions. |
| CV-DU4 | Live line (visit note) | Shows in: this visit, in History. Only you see it. | Aparece em: este atendimento, no Histórico. Só você vê. |  |

## After: dictation, saved, details, reaction (s-depois)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-DT1 | Microphone off | To dictate, allow the microphone. | Para ditar, permita o microfone. | With the existing button to Settings. |
| CV-DT3 | Listening hint | That's plenty of detail. Tap "Done talking" when you're ready. | Já tem bastante detalhe. Toque em "Terminei de falar" quando quiser. | Existing treatmentFlow.listening.finish. |
| CV-DT3 | Nothing heard | Nothing heard. Speak closer to the iPhone, or write it instead. | Não ouvi nada. Fale mais perto do iPhone ou escreva. | "Escreva você mesma" agreed with her (docs/07 §4.3). |
| CV-DT5 | Failure (level-3 notice, with "Try again") | Couldn't organize it right now. Your words are saved. | Não deu para organizar agora. Suas palavras estão guardadas. |  |
| CV-DT5 | Bottom button | Keep my words as a note | Manter minhas palavras como observação | Settled above. |
| CV-DT6 | New word line | New: {word} · just this time | Nova: {word} · só desta vez |  |
| CV-DT6 | Group header | Next time | Próxima vez |  |
| CV-DT6 | Line action | Don't use | Não usar |  |
| CV-DT6 | Footer | Not dictated, left empty: {items}. | Não ditos, ficam vazios: {items}. |  |
| CV-DT6 | Footer | Organized on this iPhone. You can still change everything in the visit. | Organizado neste iPhone. Você ainda muda tudo no atendimento. |  |
| CV-DT6 | Bottom button | Add to visit | Levar para o atendimento | Settled above. |
| CV-DT7 | Nothing understood | Nothing checked. You'll fill it in during the visit. | Nada marcado. Você preenche no atendimento. |  |
| CV-DT9 | Draft line | Draft saved at {time} | Rascunho salvo às {time} |  |
| CV-DT9 | Field mark | ✦ from dictation | ✦ do ditado |  |
| CV-DT9 | Field | Follow-up in | Retorno em | Settled above. |
| CV-DT9 | Bottom hint | {n} left · {item} (one: 1 left) | Faltam {n} · {item} (one: Falta 1) |  |
| CV-DP2 | Reaction empty line | No reaction recorded. | Nenhuma reação registrada. | Her record, no judgment. |
| CV-DP2 | Consent line | Consent · signed here | Consentimento · assinado aqui |  |
| CV-DP3 | Live line add-on | …and in the visit of {date}. | …e no atendimento de {date}. |  |
| CV-DP4 | Edit window line | You can edit until {when}. After that, only as a correction. | Dá para editar até {when}. Depois, só com correção. | {when} from the record's existing lock rule (recordHistory.locked). |
| CV-DP5 | Correction: fields | Which field · Should say | Qual campo · Deve dizer |  |
| CV-DP5 | Correction: footer | What was written stays saved beside it. | O que estava escrito fica guardado ao lado. |  |

## Send, link pages, entries (s-enviar, s-link, s-entradas)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-PE1 | Sheet title | Send to {name} | Enviar para {name} |  |
| CV-PE1 | Option | Suggested consent | Consentimento sugerido |  |
| CV-PE1 | Option | Other… | Outro… |  |
| CV-PE1 | Message she sends (sample) | Hi {name}! Before {day}, please fill in your form and sign the consent: {link} | Oi, {name}! Antes de {day}, preencha seu formulário e assine o consentimento: {link} | Client message (Sie/Anda rules per language). |
| CV-PE2 | Error | Nothing was sent: no connection. | Nada foi enviado: sem conexão. |  |
| CV-PE2 | Fallback button | Send with Messages | Enviar por Mensagens | The iPhone app. |
| CV-LK1 | Check-in title and answers (web) | How is your skin today? · Great · All normal · A bit irritated | Como está a sua pele hoje? · Ótima · Tudo normal · Um pouco irritada | Existing web cl5.title, cl5.good, cl5.okay, cl5.irritated, word for word (the draft's "Um pouco vermelha" says the same). The answers feed the prefilled reaction (CV-DP3): keep their codes. |
| CV-LK1 | New answer (web) | I want to talk to {name} | Quero falar com {name} | New. Pairs with cl5.reply.care. |
| CV-LK1 | Photo (web) | Add a photo | Adicionar uma foto | Existing cl5.addPhoto; the note field keeps cl5.notePlaceholder "Optional". |
| CV-LK2 | Page title (web) | Your information | Suas informações | Existing web cl7.title. |
| CV-LK2 | Line (web) | This is what {name} keeps about you. | Isto é o que {name} guarda sobre você. | Existing web cl7.sub (first sentence). |
| CV-LK2 | Action (web) | Ask {name} for a copy of my data | Pedir a {name} uma cópia dos meus dados | Existing cl7.copy. See owner flags. |
| CV-LK2 | Action (web) | Ask {name} to delete my data | Pedir a {name} para apagar meus dados | Existing cl7.delete. |
| CV-LK2 | Action subtitle (web) | {name} gets the request | {name} recebe o pedido |  |
| CV-LK2 | Footer (web, privacy) | Your health answers are sealed: only {name} can read them. | Suas respostas de saúde são seladas: só {name} consegue lê-las. | The draft "só no iPhone" is false with iCloud on; this is the web's existing sealed claim (cl10.sealedNote). |
| CV-EN1 | Alerts group | To finish | Para terminar |  |
| CV-EN1 | Row subtitle | {service} · draft from {date} | {service} · rascunho de {date} |  |
| CV-EN1 | Alerts group | From your clients | Dos seus clientes | LANG-01. |

## Where she writes about the client (s-notas)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| CV-NT1 | Live line (Important to know) | Shows in: About › Important to know, and at the top of Before you start, at every visit. | Aparece em: Sobre › Importante saber e no topo de Antes de começar, em todo atendimento. |  |
| CV-NT1 | Live line (visit note) | Shows in: Before you start, only on {date}. | Aparece em: Antes de começar, só em {date}. |  |
| CV-NT1 | Live line (notes) | Shows in: this visit, and in "Last time" at the next one. | Aparece em: este atendimento e em "Última vez" no próximo. |  |
| CV-NT2 | Section title (new client) | About {name} | Sobre {name} |  |
| CV-NT3 | Row subtitle | {items} · in About | {items} · em Sobre |  |
| CV-NT4 | Card line | Last time · {date} | Última vez · {date} |  |
| CV-NT7 | Live line | Shows in: {place} and {place}, at every visit of {name}. | Aparece em: {place} e em {place}, em todo atendimento de {name}. |  |
| CV-NT8 | Live line (answer note) | Shows in: this answer ({path}). For every visit: Keep on record. | Aparece em: esta resposta ({path}). Para todo atendimento: Guardar na ficha. |  |
| CV-NT10 | Live line (correction) | Shows in: Visit details › Change history, beside what was written. | Aparece em: Detalhes do atendimento › Histórico de mudanças, ao lado do que estava escrito. |  |
| CV-NT11 | Live line (plan note) | Shows in: About › Plans, and on the appointment's "Session {n}" line. | Aparece em: Sobre › Planos e na linha "Sessão {n}" do agendamento. |  |
| CV-NT13 | Request card label | Written by the client | Escrito pelo cliente | LANG-01. |
| CV-NT13 | Request card line | When you accept: it goes to Before you start, marked "written by the client". | Ao aceitar: vai para Antes de começar, marcada "escrita pelo cliente". | Decision 8. |
| CV-NT15 | PDF header | Record exported by {business} · {date} | Ficha exportada por {business} · {date} |  |

## Owner decisions

1. **The client's data page, "Download a copy" (CV-LK2).** The draft promises an instant download. The client's data lives on the professional's iPhone, so the page can only send her a request; the rows keep today's "Ask {name} for a copy of my data". A real download would be a new feature and a new privacy promise.
   **Decided by the owner, 2026-12-10:** keep "Ask {name} for a copy of my data" / "Pedir a {name} uma cópia dos meus dados". No instant download.

## Left to the translator

- The Arabic boards CV-TP6, CV-NA11 and CV-MC2 (docs/07 §4.1).
