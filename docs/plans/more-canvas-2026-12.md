# More in the new design language (canvas, approved 2026-12-10)

> **Approved by the owner, 2026-12-10 (second pass):** items 19 to 27 as recommended, including Booking page proposal B (MR-BB1 to MR-BB19).

Canvas: `design/prototype/mais-2026-12/index.html` (branch `design/more-refine-canvas`). Nothing is built.

> **Approved by the owner on 2026-12-10**, with every recommendation (items 1 to 18 of "To decide"), and one change from
> the coordinator: **item 5, the weekday on/off switch stays in the row**. The 7 days are a fixed list of settings, and
> rule 5 gives settings the switch in the row. Tapping a day opens its sheet with the periods only. H1 and H2 are redrawn,
> and the day rows of R1, R5 and H6 follow.
>
> After the approval the owner asked for one more refinement before building: **one place for the record** (section C,
> S1, O9 to O11, items 19 to 26 below). He said What to record and Saved options treat almost the same moments, one
> seems to depend on the other, and both are about the record after the visit. Items 19 to 26 wait for his answer; the
> rest is approved.

The source is the inventory `docs/plans/more-inventory-2026-12.md` (every screen, state, inconsistency, impact and the
proposed outline). The base is the newest approved canvas, `servicos-editor-2026-12` (approved 2026-12-10): the same
CSS, icons, phone frames, review tags, flow-map script, "Para decidir" and gaps sections. The rules are those of
`docs/plans/design-language.md`, including "For someone new to apps". "Today" is drawn from the SwiftUI at b2843efa7
and the pt-BR strings of `Localizable.xcstrings` (no fresh simulator capture: the build lock is shared). All UI copy is
a **pt-BR draft**: the `bellohub-copywriter` and `bellohub-translator` passes come before any build.

Approved work is not redrawn: section K has one pointer board per approved canvas (services editor, forms and flows,
devices and keys, Plan Pro v4, Appearance, Home and Quick access, the record, the send queue).

**The coordinator's 15 decisions replace the inventory's section 8 rules where they differ** (save in the corner instead
of a bottom button; "Adicionar" in the corner instead of + in headers; on/off for list items in the item's editor with
swipe as the shortcut; names of categories in the native alert; field errors under the field and one D125 notice for a
failed save; brand-art empty states). Where a decision reopens an approved one (D107, D115, D166, D167, SET-21), the
canvas shows today → proposal and "To decide" has an item.

Coverage additions from the coordinator (2026-12-10): Account's "another workspace" state (A4, A5: it already follows
the language, kept); the send queue pointer (K8, `fila-envio-2026-12`), Messages to send aligned with its timing table
(G2) and the missing door from Alerts › Para enviar (G3); and the Saved options question settled from the code
(`SavedAnswerList`): besides the lists of record fields, there are 7 lists of their own (Techniques, Reactions,
Aftercare; Allergies, Sensitivities, Preferences, Recurring requests) plus the Products link. The first proposal made them "Listas prontas"
inside What to record; the refinement below replaces that with one thing per row (section "One place for the record").

## How the canvas is organized (for review, 2026-12-10)

The owner found 100+ boards in before/after pairs hard to review. The canvas now follows the app's own navigation:
an index at the top that looks like the More screen (one row per item, with its icon and a status pill: Igual, Muda · N
telas, Junta com X, Novo, Sai), a summary table under it, and one section per item (`#s-<key>`) in the order and groups
of the approved More index. Each section opens with the item's path in the app, its pill, up to 3 bullets of what changes,
"Veio de" when something was merged into it, and Anterior / Índice / Próxima links; then its screens in the order she
meets them. "Hoje" boards are hidden by default behind a per-section "Ver como é hoje" button and a global toggle; boards
that absorbed another item carry an "unificado" tag. Filters at the top: Tudo, Só o que muda, Só o que juntou/saiu. A
fixed "Índice" button returns to the top. The flow map, the approved "Para decidir" list and the tables are collapsed at
the end (`#fim`). No board was removed. URL options for checks: `?only=s-<key>`, `?hoje=1`, `?filtro=muda|junta`.

| Group | Item | Status | Boards | Ids |
|---|---|---|---|---|
| Regras | Regras que valem para todas | Muda · 11 telas | 11 | MR-R1, MR-R2, MR-R3, MR-R4, MR-R5, MR-R6, MR-R7, MR-R8, MR-R9, MR-R10, MR-R11 |
| Mais | A tela Mais | Muda · 7 telas | 8 | MR-M1h, MR-M1, MR-M2, MR-M2b, MR-M6, MR-M7, MR-X5, MR-X8 |
| Início | Acesso rápido | Muda · 1 tela | 3 | MR-K6, MR-M4h, MR-M5 |
| Negócio | Página de agendamento | Muda · 36 telas · 2 propostas | 41 | A: MR-B1h, MR-B4, MR-B2, MR-B3, MR-B10, MR-B3b, MR-B3c, MR-B3d, MR-B11, MR-B12, MR-B5, MR-B6, MR-B7, MR-B8h, MR-B9, MR-X2, MR-X4, MR-X7, MR-O6, MR-O7. B: MR-BB1–BB9, MR-BB6b, MR-BB10, MR-BB11, MR-BB11b, MR-BB12–BB18, MR-BB19 (comparison) |
| Negócio | Cancelamentos e faltas | Junta: 2 telas em 1 | 5 | MR-P0h, MR-P0h2, MR-P1, MR-P2, MR-P3 |
| Negócio | Formação e certificados | Junta com Página | 3 | MR-T0h, MR-T1, MR-T2 |
| Negócio | Serviços | Muda · canvas próprio | 1 | MR-K1 |
| Negócio | Disponibilidade | Muda · 7 telas | 8 | MR-H0h, MR-H1, MR-H1b, MR-H2, MR-H3, MR-H4, MR-H5, MR-H6 |
| Clientes | Formulários e consentimentos | Muda · canvas próprio | 1 | MR-K2 |
| Clientes | O que anotar | Muda · 16 telas | 19 | MR-C1h, MR-C4h, MR-K7, MR-C2, MR-C2b, MR-C3, MR-C3b, MR-C4, MR-C10, MR-C14, MR-C5, MR-C13, MR-C8, MR-C11, MR-C12, MR-C15, MR-C16, MR-O9, MR-O10 |
| Clientes | Produtos | Junta com O que anotar | 2 | MR-S1, MR-S2 |
| Clientes | Opções salvas | Junta com O que anotar | — (no section; links to O que anotar) |  |
| Clientes | Etiquetas | Muda · 1 tela | 1 | MR-C6 |
| Clientes | Importar clientes | Muda · 1 tela | 2 | MR-C7, MR-X3 |
| Mensagens | Respostas rápidas | Muda · 1 tela | 1 | MR-G4 |
| Mensagens | Mensagens para enviar | Muda · 2 telas | 5 | MR-K8, MR-G1h, MR-G2, MR-G3, MR-O8 |
| Preferências | Seu plano | Igual · canvas próprio | 1 | MR-K4 |
| Preferências | Aparência | Igual · canvas próprio | 1 | MR-K5 |
| Preferências | Idioma e região | Muda · 2 telas | 2 | MR-A3, MR-X6 |
| Preferências | Calendário do iPhone | Novo | 2 | MR-F2h, MR-F2 |
| Preferências | Integrações | Sai → Calendário | — (no section; links to Calendário do iPhone) |  |
| Preferências | Notificações | Muda · 1 tela | 2 | MR-F1h, MR-F1 |
| Preferências | Privacidade e segurança | Muda · 1 tela | 2 | MR-F3, MR-K3 |
| Preferências | Ajuda e suporte | Igual | 0 | — |
| Conta | Conta | Muda · 3 telas | 7 | MR-M3, MR-A1h, MR-A1, MR-A2h, MR-A2, MR-A4, MR-A5 |
| Conta | Bloquear agora | Igual · no fim de Mais | — (no section; links to A tela Mais) |  |
| Fora de Mais | Começo (onboarding) | Muda · 6 telas | 6 | MR-O1, MR-O2, MR-O3, MR-O4, MR-O5, MR-O11 |
| Fora de Mais | Estados de várias telas | Muda · 1 tela | 1 | MR-X1 |

## Boards by original series (135 since 2026-12-10, of which 8 are pointers and 1 is a comparison)

| Section | Count | Boards |
|---|---|---|
| R · As regras | 11 | MR-R1 Fundo: a névoa em toda tela de Mais (muda); MR-R2 Salvar num editor: apagado até mudar (muda); MR-R3 Salvar num editor: depois de mudar (muda); MR-R4 Ajuste salva na hora (muda); MR-R5 Adicionar: uma palavra no canto (muda); MR-R6 Ligar e desligar (muda); MR-R7 Escolhas: lista com check (muda); MR-R8 Erros: no campo, e um aviso só (muda); MR-R9 Vazio: a arte da marca (muda); MR-R10 Prévia: a linha viva (muda); MR-R11 Um ajuste, uma casa (muda) |
| K · Já aprovado: um ponteiro para cada canvas | 8 | MR-K1 Serviços e "Entrar no ar" (aprovado); MR-K2 Formulários e consentimentos (aprovado); MR-K3 Aparelhos e chave (aprovado); MR-K4 Seu plano (aprovado); MR-K5 Aparência (aprovado); MR-K6 Início e Acesso rápido (aprovado); MR-K7 A ficha e o atendimento (aprovado); MR-K8 Para enviar (fila) (aprovado) |
| M · O índice de Mais | 9 | MR-M1h Mais hoje (hoje); MR-M1 Mais: começo (muda); MR-M2 Mais: meio (muda); MR-M2b Mais: fim (muda); MR-M3 O cartão do perfil: um toque, uma ação (muda); MR-M4h Acesso rápido hoje (hoje); MR-M5 Acesso rápido (muda); MR-M6 Mais em árabe (direita para a esquerda) (muda); MR-M7 Mais no claro (muda) |
| B · Sua página (Página de agendamento) | 15 | MR-B1h Página de agendamento hoje (meio) (hoje); MR-B2 Página: topo (muda); MR-B3 Página: Sua página (continua) (muda); MR-B3b Página: regras e prévia (muda); MR-B4 Página: carregando (novo); MR-B5 Pausar agendamentos (muda); MR-B6 Compartilhe seu link (muda); MR-B7 Seu link (folha) (muda); MR-B8h Onde você atende hoje (hoje); MR-B9 Onde você atende (muda); MR-B10 WhatsApp: editando no lugar (muda); MR-B3c Página: regras, todas à vista (muda); MR-B3d Página: sugestão da profissão (muda); MR-B11 Página: O que os clientes veem (muda); MR-B12 Página: a prévia sem horários (muda) |
| BB · Página de agendamento, proposta B | 21 | MR-BB1 a página primeiro; MR-BB2 para onde cada parte leva; MR-BB3 O que a cliente vê; MR-BB4 WhatsApp aberto no lugar; MR-BB5 Como a cliente agenda; MR-BB6 Seus horários; MR-BB7 O que os clientes veem; MR-BB8 ao vivo, início a cada 30 min; MR-BB9 ao vivo, dia compacto desligado; MR-BB6b sugestão da profissão; MR-BB10 sem horários; MR-BB11 Ver a página inteira; MR-BB11b página inteira, escolher o serviço; MR-BB12 página inteira, escolher o horário; MR-BB13 no ar; MR-BB14 em pausa; MR-BB15 carregando; MR-BB16 sem conexão; MR-BB17 texto grande; MR-BB18 no claro; MR-BB19 A ou B (all novo except BB4 muda; tag "proposta B") |
| T · Formação e certificados | 3 | MR-T0h Formação e certificados hoje (hoje); MR-T1 Formação e certificados (dentro da Página) (muda); MR-T2 Nova formação (folha) (muda) |
| P · Cancelamentos e faltas | 5 | MR-P0h Cancelamentos e alterações hoje (hoje); MR-P0h2 Proteção contra faltas hoje (hoje); MR-P1 Cancelamentos e faltas: começo (muda); MR-P2 Cancelamentos e faltas: faltas (muda); MR-P3 Cancelamentos e faltas: fim (muda) |
| H · Disponibilidade | 8 | MR-H0h Disponibilidade hoje (hoje); MR-H1 Disponibilidade (muda); MR-H1b Disponibilidade: pausas e folgas (muda); MR-H2 Quarta (folha do dia) (muda); MR-H3 Nova pausa (folha) (muda); MR-H4 Folga ou férias (folha) (muda); MR-H5 Já agendados (muda); MR-H6 Disponibilidade: primeira vez (muda) |
| S · Produtos | 2 | MR-S1 Produtos e ativos (folha: os produtos são as sugestões) (muda); MR-S2 Novo produto (folha) (muda) |
| C · Seus clientes | 18 | MR-C1h O que anotar hoje (hoje); MR-C4h Opções salvas hoje (hoje); MR-C2 O que anotar: depois do atendimento (muda); MR-C2b O que anotar: depois do atendimento (fim) (novo); MR-C3 O que anotar: sobre a cliente (muda); MR-C3b O que anotar: sobre a cliente (fim) (muda); MR-C4 Tipo de pele (folha de um item de escolha) (muda); MR-C10 A prévia acompanha (novo); MR-C14 Falha ao salvar (muda); MR-C5 Alergias (folha de um item que vem com o app) (muda); MR-C13 Pedidos frequentes: ainda sem sugestões (novo); MR-C8 Reação (folha de um item escrito, com sugestões) (novo); MR-C11 Reação: as arquivadas (muda); MR-C12 O que anotar: primeira vez (novo); MR-C15 Texto grande (AX): O que anotar (muda); MR-C16 Palavras novas, no atendimento (novo); MR-C6 Etiquetas (muda); MR-C7 Importar clientes (muda) |
| G · Mensagens | 4 | MR-G1h Mensagens para enviar hoje (hoje); MR-G2 Mensagens para enviar (muda); MR-G3 Alertas › Para enviar: a porta (novo); MR-G4 Resposta rápida (folha) (muda) |
| F · Preferências | 5 | MR-F1h Notificações hoje (hoje); MR-F1 Notificações (muda); MR-F2h Integrações hoje (hoje); MR-F2 Calendário do iPhone (novo); MR-F3 Privacidade e segurança (muda) |
| A · Conta | 7 | MR-A1h Conta hoje (hoje); MR-A1 Conta (muda); MR-A2h Profissão hoje (e no começo) (hoje); MR-A2 Profissão (muda); MR-A3 Idioma e região (em Preferências) (muda); MR-A4 Outro espaço de trabalho (fica); MR-A5 Apagar o outro espaço? (fica) |
| X · Estados | 8 | MR-X1 Erro ao abrir (muda); MR-X2 Sem conexão (muda); MR-X3 Sem o Pro: importar além do limite (fica); MR-X4 Texto grande (AX): Página (muda); MR-X5 Texto grande (AX): Mais (muda); MR-X6 Idioma e região em árabe (RTL) (muda); MR-X7 Página no claro (muda); MR-X8 Texto longo (muda) |
| O · Impacto fora de Mais | 11 | MR-O1 Começo: Onde você atende (muda); MR-O2 Começo: O que você faz? (muda); MR-O3 Começo: Pronto (muda); MR-O4 Começo: Sobre você (telefone) (muda); MR-O5 Começo: Seu link (muda); MR-O6 Página do cliente: o topo (fica); MR-O7 Página do cliente: mudar ou cancelar (fica); MR-O8 Aviso no iPhone e e-mail (fica); MR-O9 Registrar visita: Ajustar esta ficha (muda); MR-O10 A ficha da cliente: Ajustar esta ficha (muda); MR-O11 Começo: a profissão traz o que anotar (muda) |

Ids are `MR-<section><n>`; an `h` suffix is "today". Every flow-map lane points to a real board (checked in headless
Chrome: 0 missing nodes, 0 duplicate ids, no text cut or wider than its screen).

## The rules (R1 to R11)

1. Background: the mist (D164) on every screen opened from More; Plain (D174) is honoured everywhere; sheets keep the system surface.
2. Saving in an editor (sheet or pushed form with Cancel): the word "Salvar" in the corner, dimmed until something changed; Back becomes Cancel on a pushed form with changes; closing with changes asks (E14).
3. Saving in a settings screen: on change, no button, no "Changes save automatically" line; a typed field in a settings screen saves when she leaves it.
4. Add: one word "Adicionar" in the corner; a native menu when more than one thing can be added; reorder in the long-press menu.
5. On/off: settings get a native switch in the row; list items get the switch in their editor, the row says the state in grey, swipe is the shortcut. The 7 weekdays are a fixed list of settings: switch in the row (approved change, H1).
6. Choices: a list with a check, with a line under an option when it needs one; never option cards, in onboarding too; the D187 segmented control stays for 2 to 4 short options.
7. Errors: a field error under the field, inside its card; a failed save is one level-3 notice (D125) with "Tentar de novo"; no system alerts.
8. Empty: the shared brand-art empty state for a whole empty screen or list; an empty part inside a longer screen is not drawn ("only what exists"), Adicionar offers it.
9. Previews: one live line under the control ("A cliente vê: …"); a full preview only where the page is the subject (Booking page sample, Where you see clients).
10. One setting, one home: the other place shows a link row with the current value ("Lembretes dos clientes · Ligados, na véspera às 18:00 · em Mensagens para enviar").
11. Every More row: its own icon (none repeated), the area colour (D158) and a status line in plain words (table in the canvas).
Naming a category or tag keeps the approved services canvas (native alert with a field): no problem found.

## To decide (with recommendation)

Items 1 to 18: **approved 2026-12-10** as recommended, except item 5 (changed, see below). Items 19 to 26: new, waiting for the owner. Item 27 (Booking page, proposal A or B; added 2026-12-10): waiting for the owner.

1. **The mist on every More screen (R1)** *Approved.* Reopens D166 / more-map.md, which kept ~30 screens plain. Recommended: Yes: the background stops switching on and off as she taps; Plain (D174) still means plain everywhere.
2. **"Salvar" written in the corner, dimmed until something changed (R2, R3)** *Approved.* Partly reopens D107 (the system ✓ in sheets and Account). Recommended: Yes: a word is easier to see than a ✓ for someone new to apps, and the services canvas already uses it (E1, E8). One word, no object.
3. **"Adicionar" in the corner, with a menu when more than one thing can be added (R5)** *Approved.* Reopens D167 / more-map ("+ in the list header"). Recommended: Yes: the same place in every list (L14). Forms keeps its two approved buttons (D218).
4. **A checked list in onboarding too (O1, O2, A2, B9, P1, P3)** *Approved.* Reopens D115 (Where you see clients cards) and the profession grid; WorkplaceModeCards and ProfessionChoiceGrid are shared with onboarding. Recommended: Yes: one component, one way; each profession keeps its icon in the row.
5. **Weekday switch moves into the day sheet (H1, H2)** *Approved with a change.* Board R6 (list item). Today it sits in the day row. Approved with a change (coordinator): **the switch stays in the row**; the 7 days are a fixed list of settings (rule 5, board R6). Tapping a day opens its sheet with the periods only (H1, H2 redrawn).
6. **Merge 1: Cancellations and No-shows in one screen (P1–P3)** *Approved.* New. Recommended: Yes: they shared the free period and linked to each other; nothing is lost.
7. **Merge 2: Training inside the Booking page (B3, T1)** *Approved.* New; the row leaves More. Recommended: Yes: it exists only for the page.
8. **Merge 3: Saved options inside What to record, as "Listas prontas" (C2–C5)** *Approved.* New; settled from SavedAnswerList.savedContexts: besides field lists there are 7 lists of their own (Techniques, Reactions, Aftercare; Allergies, Sensitivities, Preferences, Recurring requests). Recommended: Yes: a field's options live in the field (C4); the 7 own lists and Products become Listas prontas on the right side. Refined afterwards by item 19.
9. **Merge 4: Products inside What to record (S1)** *Approved.* New; leaves More › Business and Quick access. Recommended: Yes: it is a list used when recording a visit; Register visit keeps "New product".
10. **Merge 5: Integrations dissolved into "Calendário do iPhone" (F2)** *Approved.* New; Hide names leaves Privacy. Recommended: Yes: "Integrations" is developer language and only one item was a setting.
11. **Merge 6: client reminders live in Messages to send (G2, F1)** *Approved.* New; Notifications shows a link row. Recommended: Yes: that is where messages are suggested (send queue, D176); one name.
12. **Merge 7: the index in 4 groups, no Account section (M1, M2, M2b)** *Approved.* New. Recommended: Yes: the card is the Account door. Lock now stays alone at the bottom (used in a hurry); alternative: inside Privacy.
13. **The client buffer lives in Availability (H1, B3b)** *Approved.* Reopens SET-21 (placed in both on purpose). Recommended: Yes: it is about her time; the Booking page shows a link row with the value.
14. **WhatsApp edited on the Booking page itself; the WhatsApp-for-clients screen goes (B3, B10)** *Approved.* New. Recommended: Yes: a whole screen for one field.
15. **Questions you ask (A19a): editor with corner Save, no floating bar (K2)** *Approved.* Adjusts an approved canvas: saving creates a new health-form version, so it cannot save on every tap. Recommended: Yes: Cancel + Save in the corner, like the other editors.
16. **The photo menu only in Account (M3, A1)** *Approved.* New; today the card photo opens a menu and the rest of the card opens Account. Recommended: Yes: one tap, one action.
17. **Language and region saves on change, with Undo (A3)** *Approved.* Today: ✓ for everything except the app language. Recommended: Yes: one way to save per screen; Undo covers the big changes (time zone, currency).
18. **The pause sheet uses "Pausar" in the corner (B5)** *Approved.* Exception to rule 2. Recommended: Yes: it is a confirmation, not an edit; the word says what happens.
19. **One place for the record: What to record with two moments and one row per thing (C2, C2b, C3)** Owner refinement (2026-12-10): What to record and Saved options treated the same moments and confused her. No "Fields" and "Ready lists": each row is one thing she writes (the built-in ones and hers), in the order of the record and Register visit; the row says how she answers and how many suggestions it has. Recommended: Yes. Data rule for the build: one word list per thing (the field's options/tags and the OptionContext list merged; Allergies, Sensitivities, Preferences and Recurring requests become "about the client" things with their own list; Products stays the product list, as the suggestions of "Produtos e ativos"). No migration: the app has no users yet.
20. **The name: "O que anotar" (alternative "Sua ficha")** For the copywriter. Recommended: "O que anotar": it says what she does; "Sua ficha" can read as her own record or one client's.
21. **The moments: "Sobre a cliente" and "Depois do atendimento" in the segmented control (D187)** Today "Sobre o cliente / Em cada atendimento". Recommended: Yes: the two moments as she lives them. The gender ("a cliente") goes with the copywriter decision already open.
22. **One sheet per thing, with the preview "Na ficha aparece assim:" at the top and one list of Suggestions (C4, C5, C8, C10, C11)** Replaces the pushed options screen (✓ and Edit bar) and the Saved options lists. Recommended: Yes: it shows the result; archived words at the end with Restore; "Edit suggestion" is today's sheet.
23. **Built-in things: name locked; Allergies always on the record and always in Important to know (C5)** Today Allergies and Sensitivities are not fields and cannot be switched off. Recommended: Yes, only Allergies locked (a noted allergy never disappears); Sensitivities, Preferences and Recurring requests can be switched off and in or out of Important to know.
24. **New words in a visit: "Salvar nas sugestões" under the word, once (C16)** Today every new word asks "Use only this time / Save to reuse". Alternative: always save, with Undo. Recommended: The link, once: no extra step for her when she does not want it, one tap when she does; never saved on its own (a sentence about one client should not become a suggestion for all).
25. **"Ajustar esta ficha", a quiet link in Register visit and on the client record (O9, O10)** Today only her own fields have Edit in a visit; the client record has no way there. Recommended: Yes, as a link at the end (not a toolbar button); in a visit, a long press on a field opens that thing's sheet.
26. **Adicionar in What to record without a menu: it adds to the moment chosen in the segmented control** Exception to rule 4 (a menu when more than one thing can be added). Recommended: Yes: the segmented control already said where; a menu would repeat the choice.
27. **Booking page: proposal A or B (MR-BB19)** Waiting for the owner. A reorganizes today's blocks (B2–B12). B starts with her own page as a live thumbnail: the amber chip sits on the exact part that needs attention, and tapping a part opens that part's editor. Then come "O que a cliente vê" (the parts, in page order, each with its state), "Como a cliente agenda" (accepting/pause, confirm new clients, companions, minimum and maximum notice, cancellations and no-shows), "Seus horários" (availability, start times, buffer, compact day) and, right below them, "O que os clientes veem", which updates as she changes a rule (BB8, BB9). "Ver a página inteira" opens the real page in preview mode in a sheet, through picking a service and a time (BB11, BB11b, BB12). Both proposals now hold every part and every rule, with nothing behind a disclosure. Recommended: B. The owner's criterion (2026-12-10) is completeness and how naturally she finds and understands each setting, not length. Completeness is equal. B is easier to understand: she sees the result before the setting's name, finds what is missing on the part itself, and watches each time rule change the times right below it. B costs more to build: a native thumbnail built from her data, plus the real page in preview mode. If the cost weighs, the next best is A with what B taught: every rule open (B3c) and the time rules right above the preview.

## Gaps against the standard (fixed in the drawing)

1. Background: mist on 5 screens, plain on ~30 (R1).
2. Seven ways to save: corner ✓, corner word, bottom button, floating bar, in-page Save, save on leaving a field, autosave (R2–R4).
3. Four ways to add: corner "+" menu, "+" in a header, a row at the end, big buttons (R5).
4. Three ways to switch on/off: row switch (add-ons, days), swipe right (What to record), swipe left (Services) (R6).
5. Option cards: Where you see clients, Cancellations (two pairs), No-shows, Profession (R7).
6. Three error styles, plus a system "Not saved" alert in Saved options (R8, C5).
7. Two empty styles: EmptyState and grey rows (Training, Breaks, Days off) (R9).
8. Previews: on screen, in a sheet (Training) or none (WhatsApp, Messages to send) (R10).
9. The same setting in two places: client reminders, buffer, Apple Calendar, legal links (R11).
10. Repeated icons: star (Plan and Training), clock (Availability and Messages to send), globe (Booking page and Language and region) (M1h → M1).
11. Seven More rows with no status (M1, M2).
12. Language and region inside Account, far from Appearance (A1h → A3).
13. Booking page had no loading state: it showed defaults until it read (B4).
14. What the page needs spread over 6 screens and 2 More rows (B2, B3).
15. Footers that teach gestures: "Swipe to archive or delete", "Drag to reorder" (C5).
16. Static rows that look tappable: Where your data lives, WhatsApp in Integrations, Sign-in phone (F3, F2, A1).
17. Two actions in one card: the profile photo (M3).
18. "Import clients" and "Import contacts" for the same sheet (C7).
19. Alerts › To send had no door to its settings (G3).
20. "Optional" borrowed from the price key in Training and Products (T2, S2).
21. Pause: a switch that reveals a date (hidden step) (B5).
22. "Save service" on the option sheet: already fixed in services-editor E8 (K1).
23. The inventory found no canvas for "Questions you ask": it exists, A19a in formularios-fluxos (K2).
24. In pt-BR there is no "Where you work" / "Where you see clients" mismatch: both say "Onde você atende" (only English differs).
25. The record in two places: What to record (fields with options) and Saved options (word lists), with the same words in both; the first proposal (C2 to C5 of 2026-12-10) joined the screens but still showed "Reação" (field) and "Reações" (list) side by side (C1h, C4h → C2, C8).
26. Two questions for every new word in a visit: "Use only this time" or "Save to reuse" (C16).
27. Only her own fields had Edit in Register visit; no way from the client record to what she notes (O9, O10).
28. The earlier C3 showed a field marked "before the first visit": no thing goes to the booking page (it asks only for a note, D45); "Antes do primeiro atendimento" (health history, consents, patch test log) stays at the end of "Sobre a cliente" (C3b).

29. The Booking page did not draw all of what "Booking rules" and "What clients see" hold in code (BookingRulesSection, SlotPreviewSection). Missing were availability in the rules group, the start-time and buffer examples, the two notice rules (hidden behind "Mais opções"), the profession suggestion card, and, in the preview, the service picker, the sample visit, "also bookable", the footnote and both empty states. Added in A (B3c, B3d, B11, B12) and in B (BB5–BB10, BB6b). Under the owner's rule of 2026-12-10, "Mais opções" stops being a closed disclosure.
30. B3b's times did not match its live line or the app's calculation; they are now computed with the sample rules (break 12:00–13:00, buffer 15 min, sample visit at 10:00).
31. Pause: B5 quotes a line the page does not use; the page says bk1.paused ("Maria não está aceitando novos agendamentos agora. Maria volta em 5 de janeiro…"). For the copywriter (BB14).
## Merges: nothing lost

| Merge | What she can do today | Where it lives |
|---|---|---|
| 1 Cancellations + No-shows | Free period; rescheduling and how many times; after the period, cancel and move choices; ask to confirm; late arrivals; protect my calendar; limit; what counts; period; action at the limit; no-show messages; what clients read; the appointment's "Change my rule"; "Related" | P1, P2, P3 (one screen). "Change my rule" opens P2. "Change the free period" goes: the period is on the same screen. |
| 2 Training → Booking page | Show on page; see how it looks (sheet); add, edit, delete; registration; limit of 20 | T1 (live line instead of the sheet), T2, R9; the door is the Sua página row (B3). |
| 3 Saved options → What to record | Lists by place; new option; rename with usage count; archive, restore, delete; reorder; Products | C2/C3 (Listas prontas), C4 (a field's options inside its editor), C5 (one list; Edit option unchanged), S1. |
| 4 Products → What to record | List, new, edit, delete; four doors (More, Services, Saved options, Quick access) | S1, S2; door: What to record › Listas prontas › Produtos, and Register visit's "New product". |
| 5 Integrations dissolved | Apple Calendar (and denied → Settings); WhatsApp (a fact); Instagram; Import contacts | F2 "Calendário do iPhone" (with Hide names from Privacy); the WhatsApp fact goes; Instagram in B6; Import in C7. |
| 6 Client reminders | Switch and hour in Notifications and in Messages to send; the e-mail reminder uses the same hour | G2 is the home; F1 shows the link row; same server keys. |
| 8 What to record + Saved options: one thing per row (refinement 2026-12-10) | Fields by place; "Before the first visit" (3 switches); new field; kind; in use (swipe); required; shown in; Important to know; each field's options (pushed screen with ✓ and an Edit bar); back to the profession's; delete field. In Saved options: the lists by place (the fields' and the 7 own); new option; rename with "Used in N records"; archive, restore, delete; reorder; Products. In a visit: "+ Add" with "Use only this time / Save to reuse"; Edit only on her own fields | C2, C2b, C3, C3b (one row per thing, in both moments; "Before the first visit" in C3b; saved Techniques join the profession's technique thing); each thing's sheet (C4, C5, C8, C11): name, how she answers, On the record, required, shown in, Important to know, Suggestions (the field's and the own list merged), archived with Restore, Edit suggestion (same), reorder by long press, back to the profession's, Delete on hers; Products is the suggestion list of "Produtos e ativos" (S1, S2); in a visit "Salvar nas sugestões" (C16) and "Ajustar esta ficha" (O9, O10). Saved options leaves More (it was not in Quick access). |
| 7 More index regrouped | 20 rows; Account section; Lock now; the time-zone notice that opens Language and region | M1, M2, M2b; Account through the card; the notice opens Preferences › Language and region (new route, same screen). |

## One place for the record (refinement, 2026-12-10)

The owner found What to record and Saved options confusing: both are about the record, one seems to depend on the other.
The first proposal (one screen with "Campos" and "Listas prontas") only half-solved it, because the saved-word lists
(`OptionContext`: technique, reaction, aftercare; allergy, sensitivity, preference, recurringRequest) are the words offered
on the record's own built-in things next to a field's options/tags, so "Reação" (field) and "Reações" (list) sat side by side.
For someone new to apps there is no field-versus-list difference: there is what she writes about her client and what she
writes after each visit.

- **One screen**, the More row "O que anotar" ("Sua ficha" flagged as an alternative for the copywriter), with the two
  moments in the segmented control: "Sobre a cliente" (C3) and "Depois do atendimento" (C2, C2b).
- **Each row is one thing she writes**, in the order she sees it in the record / Register visit, built-in ones included,
  with a plain status line ("Escreve · 12 sugestões", "Escolhe uma · 4 sugestões", "Desligado").
- **Tap → one sheet** with everything about that thing (C4, C5, C8): the live preview "Na ficha aparece assim:" at the top,
  name (locked for built-in ones), how she answers (locked once created, as today), "Na ficha", "Necessário para encerrar"
  or "Em Importante saber", "Aparece em", and one **Sugestões** list ("Usada em N fichas"; archived at the end with
  Restaurar, C11). The preview follows every change (C10). A failed save is the level-3 notice (C14); an empty list is a
  quiet line (C13).
- **Saved Techniques** join the profession's technique thing (`field.role == .technique`; for an esthetician "Concentração, profundidade e tempo"); Reactions and Aftercare join the things of the same name. "Antes do primeiro atendimento" (health history, consents, patch test log) stays at the end of "Sobre a cliente" (C3b).
- **Produtos e ativos** ("Produtos usados" in other professions) opens the product list as its suggestions (S1, S2).
- **New words in a visit** can join that thing's suggestions with one tap on "Salvar nas sugestões", shown once (C16).
- **Edit where she is:** "Ajustar esta ficha" in Register visit (O9) and on the client record (O10) opens the same screen
  and sheets (the visit already shares `FieldEditorSheet` through `VisitFieldEditor`).
- **Onboarding:** the profession's defaults arrive as suggestions, with no extra step (O11).
- **"Opções salvas" disappears** from More; it was never in Quick access (`QuickAccessItem.business` lists
  booking page, services, availability, products, record fields), so Quick access only loses Products (M5). Nothing she can
  do today is lost (merges table, row 8).
- **The web booking page does not change:** "Antes da primeira visita" on the web asks only for an optional note (D45,
  `FirstVisitStep`); health answers live only in the sealed form.

**Data rule for the build:** one word list per thing. `RecordFieldSetting.options` / `archivedOptions` and the matching
`OptionContext` list (`SavedOption`) are merged into one list per thing; the client built-ins (allergy, sensitivity,
preference, recurringRequest) become "about the client" things with their own list, and Allergies is locked on and in
Important to know; `Product` stays the richer list (brand, type) and is the suggestion list of the products thing, with the
profession's product words as products with only a name. No migration and no back-compatibility: the app has no users yet.
Records keep the words they were written with.

## Booking page, proposal B (2026-12-10)

The owner asked for a new version of the Booking page built around the page itself, for someone new to apps. Proposal A stays; the B boards carry the tag "proposta B" (`.tg.b`) and come after A in `#s-pagina`, behind a divider.

- **Top (BB1):** the approved status card. "Entrar no ar" never changes and validates in place; "Ver o que falta"; Copiar, Compartilhar.
- **Live thumbnail of her page:** drawn like the client's page (O6), with photo or initials, name, profession, where, training, services with prices, "Agendar horário" and "Falar com Maria no WhatsApp". It is built on the iPhone from her data, so it works offline (BB16). A part that needs attention carries the amber chip and an outline on the thumbnail. A small pencil marks each part as tappable.
- **Where each part leads (BB2):**
  - photo → Sua foto;
  - name → Conta;
  - address → Onde você atende (B9);
  - training → T1;
  - services → Serviços / Definir valores;
  - "Agendar" → Disponibilidade;
  - WhatsApp → the field opens in its row (BB4, as B10);
  - the address bar → Seu link (B7).

  These are the same destinations the rows open; nothing new.
- **"Ver a página inteira" (BB11, BB11b, BB12):** the real web page in preview mode in a sheet, with Fechar. Every part has a small "Editar". "Agendar horário" walks the client's real steps (bk2, bk4) through the times. Nothing is booked.
- **Groups with plain headers, in the order she thinks:**
  - "O que a cliente vê" (BB3): the parts in thumbnail order, each with its state, then "Mais formas de compartilhar" as one row.
  - "Como a cliente agenda" (BB5): accepting/pause, confirm new clients, companions, minimum notice, maximum notice, cancellations and no-shows.
  - "Seus horários" (BB6): availability, start times with the live line, buffer (lives in Availability), compact day.
  - "O que os clientes veem" right below (BB7). Every rule shows its example line (today's strings).
- **Live result (BB8, BB9):**
  - Start times 15 → 30 min: 15 times shown first become 9, and "also bookable" becomes 13:30 and 16:30.
  - Compact day off: all 11 times shown first, and the "also bookable" line goes.

  A short "Atualizado" line confirms each change. Minimum and maximum notice never move the preview, on purpose (the footnote says so).
- **Profession suggestion (BB6b, A: B3d):** it appears only when her values differ, as in code.
- **States:**
  - not online yet (BB1);
  - online (BB13);
  - paused: the thumbnail shows the page's pause notice and only the WhatsApp button (BB14);
  - loading: skeleton thumbnail (BB15);
  - offline (BB16);
  - large text: the thumbnail becomes a "Ver como a cliente vê" row (BB17);
  - light (BB18).

  Dark is the canvas default (BB1).

Sample data, computed with the app's own rule (FreeSlotsCalculator):
- hours Mon–Fri 9:00–18:00, break 12:00–13:00, buffer 15 min;
- previewed service Limpeza de pele, 60 min;
- sample visit Design de sobrancelhas at 10:00.

Results:
- Every 15 min, compact: shown first 10:45, 11:00, 13:00, 13:45, 14:00, 14:15, 14:30, 14:45, 15:00, 15:15, 15:30, 15:45, 16:00, 16:15, 17:00; also 13:15, 13:30, 16:30, 16:45.
- Every 30 min, compact: 10:45, 11:00, 13:00, 14:00, 14:30, 15:00, 15:30, 16:00, 17:00; also 13:30, 16:30.
- Every 30 min, not compact: 10:45, 11:00, 13:00, 13:30, 14:00, 14:30, 15:00, 15:30, 16:00, 16:30, 17:00.

The comparison board (BB19) and item 27 judge A and B by the owner's criterion: completeness and how naturally she finds and understands each setting, not length.

## Connections (2026-12-10)

Each connection is marked "muda" (a board changes), "alinha" (it only aligns; a line here) or "canvas da visita". The canvas shows them as a "Conexões" block in the headers of `#s-pagina` and `#s-oquenotar`.

**Booking rules and What clients see**

1. *One rule, two owners (build requirement, no UI change).*
   - The preview computes on the iPhone: SlotPreviewBuilder, AvailabilitySettings+Slots and OpenTimes, all on FreeSlotsCalculator.
   - The client's page computes on the server, in `firebase/functions/src/lib/freeSlots.ts`, over what `publishAvailability` stores.
   - A contract fixture already exists for the calculator: `firebase/scripts/rules-fixtures` compiles the real Swift sources and writes `firebase/functions/test/fixtures/rules.fixture.json`, which `test/unit/contracts.test.ts` reads.
   - Requirement:
     - Add the preview's sample-day cases to that fixture (the next working day; notice and days off left out; the sample visit; compact on/off; 15/30 min).
     - Have the Swift tests read the same file.
     - Add a test that every field the preview uses (buffer, breaks, slot step, compact day) is published. publishAvailability already sends them.
   - What this guarantees: the same request gives the same times on both sides. The preview stays a sample by design (no notice, no days off or blocks, a sample visit, and offline it may hold changes not yet published), so it cannot show exactly what the page offers on a given day; the exact offer is the full-page preview (BB12).
2. *Availability* (muda): hours, breaks and buffer (H1, H1b, H6). The buffer lives there (R11). The Availability and Buffer rows link to it (B3c, BB6).
3. *Onboarding* (alinha): there is no hours step today (steps: About, Profession, Services, Workplace, Ready). Onboarding saves the starting agenda values, with the buffer set by where she works (TimeBetweenClients, the same rule the profession suggestion uses). She first sees her hours in Availability (H6).
4. *Web booking page, reschedule and cancel* (alinha): O6 and O7 stay. The same calculation applies, and the rules text comes from P3. The in-app full-page preview is BB11/BB12.
5. *Waitlist* (alinha): the offered time is checked on the server against the same calendar as the page (offerWaitlistSlot → lib/calendar.ts).
6. *Calendar blocks and days off* (alinha): the page and New appointment count them. The preview leaves them out on purpose (a sample). BB12 shows the real page with them.
7. *Time-zone notice* (alinha): the preview and the page speak in the business time zone. bk4.zone shows on the page only when the client's device is elsewhere (BB12).
8. *Home "page not online" card* (alinha): same words as the status card and the same "Entrar no ar" (servicos-editor H2, K1).
9. *New appointment by hand* (OpenTimes; canvas da visita): same start times and compact day, without minimum and maximum notice. The client-visit canvas (branch `design/client-visit-canvas`) draws it.
10. *Pause* (alinha): sheet B5 and the page notice (BB14) share the return date. B5's quoted line is to be aligned with bk1.paused.

**The unified record setup (What to record)**

1. *Register visit* (muda: C16, O9): same items and suggestions. The rest is in the client-visit canvas.
2. *Dictation review "Confira o que entendi"* (Tx-4; canvas da visita): fills the same items with the same names and suggestions. A new word there follows C16.
3. *Client record About and Important to know* (muda: O10, C3, C3b, C5): Allergies are always in Important to know.
4. *New client* (alinha): today's form asks no record items (ClientFormFields: name, contact, birthday, tags); "About the client" items are filled later on the record (O10). If it ever asks, they come from the same list.
5. *New appointment note* (canvas da visita): today's New appointment has no note; if the client-visit canvas adds one, it stays free text and creates no record item.
6. *Before you start* (alinha): reads Important to know and the items marked to show there.
7. *Record export (PDF)* (alinha): prints the items with the What to record names.
8. *Client mode and web health form answers* (alinha): answers fill the same items (FormFieldDraft); nothing changes on the web.
9. *Onboarding profession defaults* (muda: O11).
10. Record-side boards (visit, record, dictation) are in the client-visit canvas: branch `design/client-visit-canvas`, inventory in `docs/plans/client-visit-inventory-2026-12.md`.

## Impacts outside More

- **Onboarding (7 shared components):** WorkplaceModeCards, WorkplaceAddressRow and ServiceAreaField (O1: the cards become the
  checked list), ProfessionChoiceGrid (O2: the 13-tile grid becomes a checked list with each profession's icon), ReadinessChecklist
  (O3: the same rows as Sua página, with "Seu nome"), PhoneNumberField (O4: the same live line), LinkAddressField (O5: Save in the
  corner). The services step is in the services canvas (K1).
- **Home Quick access:** mirrors the index (M4h → M5): the same icons and status lines; Products leaves; Language and region gets its
  own icon; the whole card opens Account.
- **The web booking page:** nothing changes for the client (O6, O7): the merges move where things are filled in the app, not
  what is published.
- **Alerts "Para enviar":** gains the "Quando sugerir" door to Messages to send (G3); the queue itself is the approved canvas.
- **Push and e-mail:** no text changes; push stays generic ("3 mensagens para enviar"); the reminder hour is set in one place
  (G2) and the server keys stay (O8).
- **Record and visit:** they read the same things and suggestions (K7); Register visit gains "Salvar nas sugestões" (C16) and
  "Ajustar esta ficha" (O9); the client record gains "Ajustar esta ficha" (O10). Onboarding's profession step shows what
  the record will ask (O11).

## What would change (when built)

- **App:** the mist on every More screen; one save pattern (corner "Salvar" in editors, autosave in settings, the floating dock
  and inline Saves removed); "Adicionar" in the corner everywhere; list-item switches into their editors; checked lists instead of
  ChoiceCards (also in onboarding); the shared empty state; live lines; the More index regrouped with its own icons and status
  lines (and Quick access); Booking page "Sua página" with WhatsApp in place, photo, training, and a loading state; Cancellations
  and No-shows merged; Availability with the weekday switch in the row, day sheets for the periods and the buffer's single home; What to record as one place for the record (one row per thing, one sheet per thing
  with its suggestions, Products inside, Saved options gone); Messages to send as the reminder home and its Alerts door; Integrations replaced by Calendário do iPhone; Privacy with
  facts as text and the K15 slot; Account without Language and region; Profession as a list; Language and region autosaving with
  Undo; "Perguntas que você pede" with Save in the corner. Then DESIGN.md, the snapshot suites and the UI tests of each flow.
- **Web and server:** nothing required.
- **Copy:** the words in the table below go to the copywriter and translator (14 localizations) before building.

## Words to check (for the copywriter)

The full table (word, where, why) is in the canvas, section "Palavras para o copywriter". In short: Salvar (one word for every
editor); Sua página; "A cliente vê / lê / abre" and "Ela cancela sozinha…" (the app elsewhere says "o cliente": pick one gender
in every language); O que anotar (or Sua ficha), Sobre a cliente, Depois do atendimento, the thing status lines, Como responde, Na ficha,
Sugestões, "Na ficha aparece assim:", Salvar nas sugestões, Ajustar esta ficha, Voltar às sugestões da profissão; Calendário do iPhone, Mostrar meus atendimentos, Ocultar nomes; Quando sugerir;
Cancelamentos e faltas, Proteger minha agenda, Mensagens de falta; Volta em, Pausar; Intervalo entre clientes;
"Horários sugeridos. Mude o que precisar."; "se quiser" (instead of the borrowed "Opcional"); Mudar foto; Trocar a chave das
respostas; every new status line of the More index (with plurals); the Arabic lines of M6 and X6 (translator).

- Proposal B headers: "O que a cliente vê", "Como a cliente agenda", "Seus horários", "O que os clientes veem" (today's title). Two near-identical headers sit on one screen; pick words that cannot be confused, and the gender.
- "Ver a página inteira", "Ver como a cliente vê", "Prévia: daqui nada é agendado.", "Editar", "Fechar", "Atualizado: …".
- Compact day hint: today's "Os horários que não deixam buracos aparecem primeiro." vs B3b's "Mostra primeiro os horários colados aos agendados"; pick one.
- Pause notice: B5's quote vs the page's bk1.paused.
## Not settled here

- Lock now: bottom of More (recommended) or inside Privacy.
- Items 19 to 26 (one place for the record) wait for the owner.
- Item 27 (Booking page, proposal A or B) waits for the owner; recommended B.
- Empty blocks inside a longer screen (Availability's breaks and days off, Training's registration): rule 13 is read as
  "brand-art empty state for a whole empty screen or list"; an empty block inside a longer screen is not drawn and Adicionar
  offers it ("only what exists"). Overrule if every empty block should get the art.
- Plan keeps its Terms and Privacy links (App Store requirement) although Privacy is their home (one-home exception).
- Team and AI assistant routes stay hidden (D62-13, D83); Locked stays out of the canvas (D165).
