# Copy: More in the new design language (English master + pt-BR)

Source: `design/prototype/mais-2026-12/index.html` with `docs/plans/more-canvas-2026-12.md` (owner-approved 2026-12-10). This file sets the English master and the pt-BR for the canvas's new visible text, before the build.
Scope: boards tagged *muda*, *novo* and *proposta B*. Proposal A boards that B replaced (B2, B3, B3b, B3c, B3d, B4, B11, B12, X2, X4, X7) and the comparison (BB19) are out; the destinations B rows open (B5, B6, B7, B9, B10) are in. *Hoje*, *fica* and pointer (K) boards keep their strings.

How to read it:
- No string keys are created here; the build tracks add the keys to their batch files and the translator adapts the other 12 localizations from the English.
- Values the app fills in are written `{name}`, `{date}`, `{time}`, `{n}`…; the build picks the format specifiers. Plural rows show the `other` form with `(one: …)`.
- "Existing x.y" means the catalog already says it: reuse that key, don't write a new string.
- Left out on purpose: sample data (names, services, times, notes she wrote), the profession catalog's item and suggestion names, notes inside the phones meant for review, and the developer tables.
- Rules applied: docs/07 §4.3 (LANG-01: no gendered client and no agreement with her; pt-BR uses the generic *o cliente / os clientes*), the glossary, COPY-1 (one short line, live results "Clients see: …" / "Os clientes veem: …"), and the app's own words: "Colocar valores", "Os clientes veem", "opcional".

## Settled words (the canvas's "Palavras para o copywriter")

| Canvas draft | English (master) | pt-BR | Why |
|---|---|---|---|
| Salvar (every editor) | Save | Salvar | Glossary *save*. One word in the corner of every editor; the sheet title already names the thing. Task buttons at the bottom keep their verbs. |
| Sua página (B2 list title) | On your page | Na sua página | Proposal B dropped the A list; the B group header (BB3) uses it. "Na sua página:" is also the live-line lead-in where the page is the subject (A1, P3). |
| A cliente vê / lê / abre | Clients see: | Os clientes veem: | LANG-01 (docs/07 §4.3): the generic plural, never a gendered client; one lead-in for every live line, the app's own words (bookingSettings.photo.subtitle, addOns.footer). |
| Ela cancela sozinha / me manda mensagem / me envia um pedido | Clients cancel on their own / Clients message me / Clients send me a request | Clientes cancelam sozinhos / Clientes me mandam mensagem / Clientes me enviam um pedido | LANG-01; mirrors the existing cancelPolicy.reschedule.toggle "Clientes remarcam sozinhos". |
| O que anotar (or Sua ficha) | What to record | O que anotar | Existing recordField.screen.title. It says what she does; "Sua ficha" reads as her own record. |
| Sobre a cliente / Depois do atendimento | About the client / After the visit | Sobre o cliente / Depois do atendimento | "About the client" is existing recordField.place.client (LANG-01). "After the visit" replaces "Each visit": it says when she fills it in. |
| Escreve · Escolhe uma · Escolhe várias · Número | Write · Pick one · Pick several · Number · Date or range | Escrever · Escolher uma · Escolher várias · Número · Data ou período | The same words in the row's status line and in the "How you answer" picker. The infinitive is how iOS options read; "Escreve" read as a description of her. |
| N sugestões · criado por você · Desligado | {n} suggestions (one: 1 suggestion) · added by you · Off | {n} sugestões (one: 1 sugestão) · criado por você · Desligado | Status-line parts joined with " · ". "Criado" agrees with *item*, not with a person. |
| Como responde | How you answer | Como você responde | Plain question; matches the status line's words. |
| Na ficha | On the record | Na ficha | Group header for what the item does on the record (required, Important to know, where it shows). |
| Em Importante saber | Show in Important to know | Mostrar em Importante saber | Existing fieldEditor.important (toggle). The status line uses existing recordTemplate.detail.important "in Important to know". |
| Sugestões · Arquivadas · Restaurar | Suggestions · Archived · Restore | Sugestões · Arquivadas · Restaurar | Glossary *archive*. Headers carry a count: "Suggestions · {n}". |
| Na ficha aparece assim: | On the record it looks like this: | Na ficha aparece assim: | Kept: a plain lead-in to the sample at the top of the sheet. |
| Salvar nas sugestões (C16) | Save to suggestions | Salvar nas sugestões | Paired with "Just this time" / "Só desta vez"; replaces "Use only this time / Save to reuse". |
| Ajustar esta ficha (O9, O10) | Edit what to record | Ajustar o que anotar | The link opens Mais › O que anotar, which changes every client's record, not this one. "Esta ficha" would mislead; the new words name the screen it opens. |
| Voltar às sugestões da profissão | Restore your profession's suggestions | Voltar às sugestões da profissão | Follows the existing recordTemplate.answers.restore, with "suggestions" for "options". |
| Já vem com o que esteticistas costumam anotar… | Comes with what your profession usually records. Change what you need. | Já vem com o que sua profissão costuma anotar. Mude o que precisar. | No profession plural in the sentence: D180 profession names are gendered in some languages; "your profession" works for all. |
| Calendário do iPhone; Mostrar meus atendimentos; Ocultar nomes | iPhone Calendar; Show my appointments; Hide names | Calendário do iPhone; Mostrar meus agendamentos; Ocultar nomes | A calendar holds appointments (glossary *appointment* = Agendamento), not visits. "Hide names" is existing privacy.hideNames, shortened: the screen already says which calendar. |
| Quando sugerir | When to suggest | Quando sugerir | Plain; the row opens the timing table in Messages to send. |
| Cancelamentos e faltas; Proteger minha agenda | Cancellations and no-shows; Protect my calendar | Cancelamentos e faltas; Proteger minha agenda | Glossary *no-show*, as in existing noShowPolicy.title "Proteção contra faltas". |
| Mensagens de falta (P3 header) | On your page | Na sua página | The lines under it are the page's policy text, not messages; the header says where clients read them. |
| Volta em; Pausar (B5) | Back on; Pause | Volta em; Pausar | Her return date, not a client's follow-up (which keeps the glossary *Retorno*); the two no longer share words. |
| Intervalo entre clientes | Time between clients | Intervalo entre clientes | Existing availability.section.buffer. One name; the en variants "Buffer" and "Buffer between clients" go (jargon). |
| Horários sugeridos. Mude o que precisar. | Suggested hours. Change what you need. | Horários sugeridos. Mude o que precisar. | One line replaces "Starting hours" + its footnote. |
| se quiser | optional | opcional | The app's existing term (checklist.optional, formPreview.optional); one word everywhere, as a field's prompt or "(optional)". |
| Mudar foto | Change photo | Mudar foto | Opens today's photo menu. |
| Trocar a chave das respostas (F3) | Replace the answers key | Trocar a chave das respostas | Says what it protects instead of "form key". The row now lives in the approved devices-and-keys canvas (K15–K19), whose copy pass has the last word. |
| Status lines of More | see section "The More screen" | see section "The More screen" | Each with its plural forms. |
| Na sua página: …; Você entra com o telefone … | On your page: …; You sign in with {phone} / with your Apple Account. | Na sua página: …; Você entra com o telefone {phone} / com sua Conta Apple. | The fact names the way she really signs in. |
| O que a cliente vê / Como a cliente agenda / Seus horários / O que os clientes veem (BB3, 5, 6, 7) | On your page / How clients book / Your hours / What clients see | Na sua página / Como os clientes agendam / Seus horários / O que os clientes veem | LANG-01 turned BB3 into BB7's words; BB3 becomes "On your page" (the parts of the page), BB7 keeps today's bookingSettings.preview.title (the times). They can't be confused. |
| Ver a página inteira · Ver como a cliente vê · Prévia: daqui nada é agendado. · Editar · Fechar | See the whole page · See it as clients do · Preview: nothing is booked from here. · Edit · Close | Ver a página inteira · Ver como os clientes veem · Prévia: nada é agendado daqui. · Editar · Fechar | LANG-01; "Edit" / "Close" are the system words. |
| Atualizado: … | Updated: starts every {n} min / Updated: compact day off | Atualizado: início a cada {n} min / Atualizado: dia compacto desligado | A short confirmation under the preview; it names the change. |
| Compact day hint (two versions) | Times that leave no small gaps are shown first. | Os horários que não deixam buracos aparecem primeiro. | Existing bookingSettings.rules.compactHint. B3b's "colados aos agendados" is dropped. |
| Pause notice (B5 vs bk1.paused) | {name} is not taking new bookings right now. {name} is back on {date}. Send a message and you will get an answer. | {name} não está aceitando novos agendamentos agora. {name} volta em {date}. Envie uma mensagem e você recebe uma resposta. | Word for word web bk1.paused.title + bk1.paused.back: the sheet quotes what the page really shows. |
| Não foi possível … (R8, C14) | Couldn't … | Não deu para … | The catalog's failure pattern (profession.saveError, clientMode.signature.failed). |
| Arabic lines of M6, X6 | — | — | Translator (docs/07 §4.1). |

## Rules that apply everywhere (s-regras)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-R1 | Availability: break row value | {range} · every day | {range} · todos os dias |  |
| MR-R4 | Notifications: subtitle of "Follow-ups due" | In the morning, on the follow-up day | De manhã, no dia do retorno | Glossary *follow-up*. |
| MR-R8 | Failed save (level-3 notice) | Couldn't save the address. Check your connection. | Não deu para salvar o endereço. Confira a conexão. | With "Try again" (existing). Pattern: "Couldn't save {thing}. Check your connection." |
| MR-R8 | Field error under the postal code | ZIP codes have 5 digits, like 10001. | O CEP tem 8 números, como 01304-001. | Per business region: name, length and example come from the region. |
| MR-R9 | Empty state: title | No training yet | Nenhuma formação ainda |  |
| MR-R9 | Empty state: line | Courses and certificates help clients trust you before they book. | Cursos e certificados ajudam os clientes a confiar em você antes de agendar. |  |
| MR-R10 | Live line under WhatsApp | Clients see: a "Message {name} on WhatsApp" button for {phone}. | Os clientes veem: um botão "Falar com {name} no WhatsApp" para {phone}. | Quotes web bk1.messageWa. |
| MR-R10 | Live line under the cancellation rule | Clients see: "{policy line}" | Os clientes veem: "{policy line}" | The quote is the page's own text. |
| MR-R11 | Link row (one setting, one home) | Client reminders | Lembretes dos clientes |  |
| MR-R11 | Link row value | On, the day before at {time} · in Messages to send | Ligados, na véspera às {time} · em Mensagens para enviar | "Off · in …" when off. |
| MR-R11 | Link row | Names in the calendar | Nomes no calendário |  |
| MR-R11 | Link row value | Hidden · in iPhone Calendar | Ocultos · em Calendário do iPhone | "Shown · in …" / "Visíveis · em …" when off. |
| MR-R11 | Footer (privacy) | The Lock Screen never shows client names. | A Tela Bloqueada nunca mostra nomes de clientes. | Apple's name for the screen; matches the push rule. |

## The More screen and Quick access (s-mais, s-acesso)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-M1 | Booking page status | Online · taking bookings | No ar · aceitando agendamentos |  |
| MR-M1 | Booking page status | Not online yet · {n} item missing (other: {n} items missing) | Ainda não está no ar · falta {n} item (other: faltam {n} itens) | Existing publish.row.notOnline + count. |
| MR-X8 | Booking page status | Paused until {date} · clients can message you | Em pausa até {date} · os clientes podem escrever para você |  |
| MR-M1 | Services status | {n} services · {m} with no price (one: 1 service) | {n} serviços · {m} sem valor (one: 1 serviço) | "Sem valor" is the services canvas chip. The second part only when m > 0. |
| MR-M1 | Availability status | {days} · {hours} | {days} · {hours} | Days and hours in the region's format. |
| MR-M1 | What to record status | {item}, {item}, {item} and more | {item}, {item}, {item} e mais | Her first three items. |
| MR-M2 | Messages to send status | On · reminder the day before at {time} | Ligadas · lembrete na véspera às {time} | "Off" / "Desligadas". |
| MR-M2 | Plan status | {n} of {total} free registrations used | {n} de {total} cadastros grátis usados | Glossary *free registration*. |
| MR-M2 | Language and region status | {language} · {currency} · {12-hour \| 24-hour} | {language} · {currency} · {12 horas \| 24 horas} |  |
| MR-M2 | iPhone Calendar status | On · names hidden | Ligado · nomes ocultos | "On" / "Off" alone when names show. |
| MR-M2b | Notifications status | On · quiet at night until {time} | Ligadas · silêncio à noite até {time} | Only when "Hold overnight" is on. |
| MR-M2b | Privacy status | Locks after {n} min · {m} devices (one: 1 device) | Bloqueia após {n} min · {m} aparelhos (one: 1 aparelho) | Glossary *device*. |
| MR-M2b | Help status | Questions, or talk to a person | Perguntas ou falar com uma pessoa |  |
| MR-M3 | iCloud full line on the profile card | Your iCloud storage is full. New changes stay on this iPhone until you free up space | Seu armazenamento do iCloud está cheio. As alterações novas ficam neste iPhone até você liberar espaço | Existing privacy.icloud.status.full. |
| MR-M5 | Quick access account card | {profession} · {country} · View account | {profession} · {country} · Ver conta | "Abrir conta" reads as opening a new account (a bank's words). |

## Booking page, proposal B and its destinations (s-pagina)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-BB1 | Status card | Not online yet · {n} item missing | Ainda não está no ar · falta {n} item | As M1. |
| MR-BB1 | Status card link | See what's missing | Ver o que falta |  |
| MR-BB1 | Under the thumbnail | See the whole page | Ver a página inteira |  |
| MR-BB3 | Group header | On your page | Na sua página | Settled above. |
| MR-BB3 | Photo row subtitle | No photo: clients see your initials | Sem foto, os clientes veem suas iniciais | From bookingSettings.photo.subtitle. |
| MR-BB3 | Name row subtitle | {name} · {business} · in Account | {name} · {business} · em Conta | Says where it is changed. |
| MR-BB3 | Services chip | No price | Sem valor | Services canvas chip; opens Set prices / Colocar valores. |
| MR-BB3 | Row | More ways to share | Mais formas de compartilhar |  |
| MR-BB3 | Row subtitle | QR code, Instagram bio, WhatsApp greeting | QR code, bio do Instagram, saudação do WhatsApp |  |
| MR-BB5 | Group header | How clients book | Como os clientes agendam |  |
| MR-BB5 | Value of "Accepting bookings" | Accepting / Paused until {date} | Aceitando / Em pausa até {date} |  |
| MR-BB5 | Subtitle of "Confirm new clients first" | Returning clients book right away | Quem já é cliente agenda direto |  |
| MR-BB5 | Guests value | Up to {n} | Até {n} |  |
| MR-BB5 | Cancellations and no-shows value | Free up to {n} h before · limit of {m} no-shows | Sem custo até {n} h antes · limite de {m} faltas | Glossary *free changes*, *no-show*. |
| MR-BB6 | Group header | Your hours | Seus horários |  |
| MR-BB6 | Availability value | {days} · {hours} · break {range} | {days} · {hours} · pausa {range} |  |
| MR-BB6 | Start times value | Every {n} min | A cada {n} min |  |
| MR-BB6 | Preview line | Also open, one more tap away: {times} | Também disponíveis, a um toque: {times} | Times clients see after "More times". |
| MR-BB7 | Preview label | Shown first | Aparecem primeiro |  |
| MR-BB6b | Profession suggestion header | Suggested for {profession} | Sugestão para {profession} | Lines below are "{setting}: {value}" with today's labels. |
| MR-BB8 | Confirmation under the preview | Updated: starts every {n} min | Atualizado: início a cada {n} min |  |
| MR-BB9 | Confirmation under the preview | Updated: compact day off | Atualizado: dia compacto desligado | "Updated: compact day on" / "Atualizado: dia compacto ligado". |
| MR-BB10 | No times in the sample: action | Open Availability | Abrir Disponibilidade |  |
| MR-BB11 | Sheet title | As clients see it | Como os clientes veem |  |
| MR-BB11 | Sheet banner | Preview: nothing is booked from here. | Prévia: nada é agendado daqui. | Glossary *preview*. |
| MR-BB11 | Small link on each part | Edit | Editar | System word. |
| MR-BB14 | Status chip | Paused until {date} | Em pausa até {date} | The thumbnail shows bk1.paused as is. |
| MR-BB16 | Offline line (status card) | No connection. Your changes reach your page when you're back online. | Sem conexão. Suas mudanças vão para a página quando a conexão voltar. | "Quando a conexão voltar" (docs/07 §4.3), as privacy.icloud.status.offline. |
| MR-BB16 | Offline line (whole page) | No connection. The whole page opens when you're back online. | Sem conexão. A página inteira abre quando a conexão voltar. |  |
| MR-BB17 | Row replacing the thumbnail at large text | See it as clients do | Ver como os clientes veem |  |
| MR-B5 | Pause sheet button | Pause | Pausar |  |
| MR-B5 | Pause sheet row | Back on | Volta em |  |
| MR-B5 | Row value before a date | Choose a date | Escolher uma data |  |
| MR-B5 | Live line | Clients see: "{bk1.paused.title} {bk1.paused.back}" | Os clientes veem: "{bk1.paused.title} {bk1.paused.back}" | The web keys, word for word. |
| MR-B6 | QR poster line | Scan to book with {name} | Escaneie para agendar com {name} |  |
| MR-B6 | Instagram bio sample | Book with me: {link} | Agende comigo: {link} | Text she copies; clients read it. |
| MR-B7 | Live line under the link | Clients see: {link} | Os clientes veem: {link} |  |
| MR-B9 | Field | How to get there | Como chegar |  |
| MR-B9 | Field placeholder | Floor, buzzer… | Andar, interfone… |  |
| MR-B10 | Field error | This number isn't complete. Include the area code (DDD). | Este número está incompleto. Inclua o DDD. | Existing phone.error.incompleteAreaCode. |

## Cancellations and no-shows (s-cancelamentos)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-P1 | Screen title (merged) | Cancellations and no-shows | Cancelamentos e faltas | Settled above. |
| MR-P1 | Free changes value | Up to {n} h before | Até {n} h antes |  |
| MR-P1 | Reschedule limit value | Up to {n} times per appointment (one: Once per appointment) | Até {n} vezes por agendamento (one: 1 vez por agendamento) | Glossary *appointment*. |
| MR-P1 | Group header | After that, to cancel | Depois desse prazo, para cancelar |  |
| MR-P1 | Option | Clients cancel on their own | Clientes cancelam sozinhos | Keeps today's subtitle "An alert comes and the time goes to the waitlist." |
| MR-P1 | Option | Clients message me | Clientes me mandam mensagem | Keeps today's subtitle about the ready WhatsApp message. |
| MR-P1 | Group header | After that, to change the time | Depois desse prazo, para mudar o horário |  |
| MR-P1 | Option | Clients send me a request | Clientes me enviam um pedido |  |
| MR-P1 | Option subtitle | Their current time stays held until you accept. | O horário atual continua reservado até você aceitar. | Glossary *booking request*. |
| MR-P2 | Subtitle of "Ask clients to confirm" | The reminder asks them to confirm they're coming | O lembrete pede que confirmem presença |  |
| MR-P2 | Subtitle of "Late arrivals" | How long you hold the time | Quanto tempo você segura o horário |  |
| MR-P2 | Switch | Protect my calendar | Proteger minha agenda |  |
| MR-P2 | Switch subtitle | Counts no-shows and acts at your limit | Conta as faltas e age no limite |  |
| MR-P2 | Rule row | Canceling less than {n} h before counts | Cancelar com menos de {n} h conta |  |
| MR-P2 | Rule row | Not showing up always counts | Não comparecer sempre conta |  |
| MR-P2 | Rule row subtitle | No message, no notice | Sem mensagem, sem aviso |  |
| MR-P3 | Group header over the policy lines | On your page | Na sua página | Settled above. |
| MR-P3 | Footer | Changes apply to new bookings only. | Mudanças valem só para novos agendamentos. | A consequence she would not expect (rule 3). |

## Training and certificates (inside the Booking page)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-T1 | Switch | Show on my page | Mostrar na minha página |  |
| MR-T1 | Live line | Clients see: "Training · {list}" | Os clientes veem: "Formação · {list}" |  |
| MR-T1 | Row value (entry without registration) | Not added yet | Ainda não adicionado |  |
| MR-T2 | Sheet title | New training | Nova formação |  |
| MR-T2 | Field prompt | Optional | Opcional | Existing term (settled above). |

## Availability (s-disponibilidade)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-H1 | Time between clients subtitle (live) | {n} min free after each client. | {n} min livres depois de cada atendimento. |  |
| MR-H2 | Day sheet header | Hours | Períodos | "Periods" is not how en speaks of a work day. |
| MR-H6 | First time: one line | Suggested hours. Change what you need. | Horários sugeridos. Mude o que precisar. | Settled above. |

## What to record, Products, Tags, Import (s-oquenotar and the rest of Clients)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-C2 | Segmented control | About the client · After the visit | Sobre o cliente · Depois do atendimento | Settled above. |
| MR-C2 | Status line (pattern) | {how} · {n} suggestions | {how} · {n} sugestões | how = Write / Pick one / Pick several / Number / Date or range. |
| MR-C2 | Status line (Products and actives) | Write · {n} of your products · {m} suggestions | Escrever · {n} produtos seus · {m} sugestões |  |
| MR-C2b | Status line add-ons | added by you · Off | criado por você · Desligado | Joined with " · ". |
| MR-R6 | Status line add-on | required to finalize | necessário para finalizar | Matches the visit's existing button "Finalize" / "Finalizar" (visitForm.finalizeShort). |
| MR-C3 | Status line add-on | always in Important to know | sempre em Importante saber | Allergies. |
| MR-C3 | Status line | Write · no suggestions yet | Escrever · nenhuma sugestão ainda |  |
| MR-C4 | Sheet preview lead-in | On the record it looks like this: | Na ficha aparece assim: |  |
| MR-C4 | Sheet row | How you answer | Como você responde |  |
| MR-C4 | Sheet group header | On the record | Na ficha |  |
| MR-C4 | Switch | Show in Important to know | Mostrar em Importante saber | Existing fieldEditor.important. |
| MR-C4 | Suggestions header | Suggestions · {n} | Sugestões · {n} |  |
| MR-C4 | Suggestion row subtitle | Used in {n} records (one: Used in 1 record) | Usada em {n} fichas (one: Usada em 1 ficha) | Glossary *client record*. |
| MR-C8 | Switch | Required to finalize | Necessário para finalizar |  |
| MR-C8 | Row | Shows in | Aparece em | Value: existing "All services" etc. |
| MR-C10 | Suggestion badge | New | Nova |  |
| MR-C11 | Archived header | Archived · {n} | Arquivadas · {n} |  |
| MR-C11 | Link | Restore your profession's suggestions | Voltar às sugestões da profissão |  |
| MR-C11 | Footer | Records keep the words they were written with. | As fichas mantêm as palavras com que foram escritas. | Answers the surprise of a renamed suggestion. |
| MR-C12 | First time: one line | Comes with what your profession usually records. Change what you need. | Já vem com o que sua profissão costuma anotar. Mude o que precisar. |  |
| MR-C13 | Empty suggestions line | None yet. When you write a request on a record, save it here with one tap. | Nenhuma ainda. Quando escrever um pedido numa ficha, salve aqui com um toque. |  |
| MR-C14 | Failed save (level-3 notice) | Couldn't save {item}. Check your connection. | Não deu para salvar {item}. Confira a conexão. | With "Try again". |
| MR-C16 | Choice after a new word | Just this time · Save to suggestions | Só desta vez · Salvar nas sugestões | Settled above. |
| MR-O9 | Field placeholder in a visit | Tap to write | Toque para escrever |  |
| MR-O9 | Quiet link (visit and record) | Edit what to record | Ajustar o que anotar | Settled above. |
| MR-S1 | Product row subtitle | Used in {n} records (one: Used in 1 record) | Usado em {n} fichas (one: Usado em 1 ficha) | Agrees with *produto*. |
| MR-S2 | Field | What it's for (optional) | Para que serve (opcional) |  |
| MR-C6 | Field error | There's already a tag named {name}. | Já existe a etiqueta {name}. |  |
| MR-C6 | Tag row with no clients | No one yet | Ninguém ainda | Otherwise today's client count. |
| MR-C7 | Import: line | Names and phone numbers are enough. Add the rest later. | Nomes e telefones bastam. O resto você completa depois. |  |
| MR-C7 | Import: source subtitle | From another app or a spreadsheet | De outro app ou de uma planilha | "Excel" is a brand; "spreadsheet" covers Numbers and Sheets. |
| MR-C7 | Privacy footer | Only the contacts you choose are read. | Só lemos os contatos que você escolher. | Existing import.sources.privacy (first sentence). |

## Messages (s-respostas, s-mensagens)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-G4 | Insert buttons | + Client name · + Date · + Time · + Service · + Your link | + Nome do cliente · + Data · + Hora · + Serviço · + Seu link |  |
| MR-G4 | Tokens inside the text | name · date · time · service | nome · data · hora · serviço | The chips she sees in the text. |
| MR-G2 | Switch | Tell me when there are messages | Avisar quando houver mensagens |  |
| MR-G2 | Switch subtitle | At most 2 a day, never with a client's name | No máximo 2 por dia, sem nome de cliente | Push rule 5. |
| MR-G2 | Group header | What to suggest | O que sugerir |  |
| MR-G2 | Timing values | The day before, at {time} · {n} h after the visit · The next day, at {time} · On the day, at {time} | Na véspera, às {time} · {n} h depois do atendimento · No dia seguinte, às {time} · No dia, às {time} |  |
| MR-G2 | Live example | Example: today at {time}, {client}'s reminder ({when}, {service}) is ready in To send. | Exemplo: hoje às {time}, o lembrete de {client} ({when}, {service}) fica pronto em Para enviar. | Existing sendQueue.title "To send". |
| MR-G3 | Alerts › To send: group | Appointment reminders | Lembretes de agendamento | Glossary *appointment*. |
| MR-G3 | Row subtitle | {when} · ready at {time} | {when} · pronto às {time} |  |
| MR-G3 | Row subtitle | {service} · ended at {time} | {service} · terminou às {time} |  |
| MR-G3 | Door row | When to suggest | Quando sugerir |  |
| MR-G3 | Door row value | Reminder the day before at {time} · {n} kinds on | Lembrete na véspera às {time} · {n} tipos ligados | one: 1 tipo ligado. |

## Preferences (s-idioma, s-calendario, s-notificacoes, s-privacidade)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-A3 | Row | Page languages | Idiomas da página |  |
| MR-A3 | Row | Time zone: {city} | Fuso horário: {city} |  |
| MR-F2 | Screen and row title | iPhone Calendar | Calendário do iPhone | Replaces "Integrations" and "Apple Calendar". |
| MR-F2 | Switch | Show my appointments | Mostrar meus agendamentos |  |
| MR-F2 | Switch subtitle | New appointments show in your iPhone Calendar | Novos agendamentos aparecem no Calendário do iPhone |  |
| MR-F2 | Switch | Hide names | Ocultar nomes |  |
| MR-F2 | Switch subtitle | Shows “Bello Hub appointment” instead of the name and service | Mostra “Agendamento Bello Hub” em vez do nome e do serviço | Existing privacy.hideNames.subtitle. |
| MR-F2 | Live line | In your calendar: "Bello Hub appointment · {range}" | No calendário: "Agendamento Bello Hub · {range}" |  |
| MR-F1 | Daily summary value | At {time} | Às {time} |  |
| MR-F1 | Switch under Quiet hours | Hold overnight | Segurar à noite | One name (R4 drew "Segurar lembretes à noite"). |
| MR-F3 | Group header | Where your data is | Onde seus dados ficam |  |
| MR-F3 | Fact (iCloud on) | On this iPhone and in your iCloud. | Neste iPhone e no seu iCloud. | Plus the existing iCloud status ("Up to date"…). See owner flags. |
| MR-F3 | Fact (iCloud off) | On this iPhone and in its backup. | Neste iPhone e no backup dele. | From privacy.icloud.status.off. |
| MR-F3 | Fact add-on (lock on) | Locked with Face ID. | Protegidos com Face ID. | Only when the lock is on; Touch ID / passcode per device. |
| MR-F3 | Row | One client's data | Dados de um cliente |  |
| MR-F3 | Row | Legal | Avisos legais |  |

## Account (s-conta)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-A1 | Photo menu button | Change photo | Mudar foto |  |
| MR-A1 | Live line | On your page: {name} · {business}, with your photo. | Na sua página: {name} · {business}, com sua foto. | "…, with your initials." / "…, com suas iniciais." without a photo. |
| MR-A1 | Fact | You sign in with {phone}. / You sign in with your Apple Account. | Você entra com o telefone {phone}. / Você entra com sua Conta Apple. | The way she signed in (onb.apple.error.failed offers both). Glossary *Apple Account*. |

## Onboarding (s-comeco)

| Board | Role | English (master) | pt-BR | Why / source |
|---|---|---|---|---|
| MR-O1 | Field (home visits) | Area you cover | Região que você atende |  |
| MR-O1 | Field placeholder | Neighborhoods or city | Bairros ou cidade | The canvas sample ("Zona Sul e Centro") is data. |
| MR-O3 | Ready: title | All set to start | Tudo pronto para começar |  |
| MR-O3 | Ready: line | Your page goes online whenever you choose. | Sua página entra no ar quando você quiser. |  |
| MR-O3 | Ready: row | Set your prices before you go online | Coloque os valores antes de entrar no ar | Services copy pass (396fe2508): "Set prices" / "Colocar valores". |
| MR-O4 | Step question | How do clients reach you? | Como os clientes falam com você? |  |
| MR-O11 | Profession step: live line | Your records will ask for: {items} and more, in your profession's words. Change it anytime in More › What to record. | Suas fichas vão pedir: {items} e mais, com as palavras da sua profissão. Mude quando quiser em Mais › O que anotar. | "Na sua ficha" read as her own record. |

## Owner decisions

1. **Privacy and security, "Where your data is" (MR-F3).** The draft says Bello Hub's servers keep "only bookings: name, phone, day and time", then "Nowhere else." Both are legal privacy claims. Check them against docs/06 before writing: what a booking stores (service? the first-visit note?) and whether e-mail and push providers count. Recommended: one line, "On Bello Hub's servers: your page and your bookings." / "Nos servidores do Bello Hub: sua página e seus agendamentos.", once docs/06 confirms it, and drop "Nowhere else."
   **Decided by the owner, 2026-12-10:** the recommended line, "On Bello Hub's servers: your page and your bookings." / "Nos servidores do Bello Hub: sua página e seus agendamentos.", and "Nowhere else." is dropped. The build checks the line against docs/06 before merge (what a booking stores, e-mail and push providers); if docs/06 says more is kept, the line names it rather than hiding it.

## Left to the translator

- The Arabic lines of MR-M6 and MR-X6 (docs/07 §4.1).
- Profession names in the Profession list (MR-A2, D180 forms).
