# More in the new design language (canvas, 2026-12-10)

Canvas: `design/prototype/mais-2026-12/index.html` (branch `design/more-refine-canvas`). It is waiting for the owner.
Nothing is built.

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
Aftercare; Allergies, Sensitivities, Preferences, Recurring requests) plus the Products link. They become "Listas prontas"
inside What to record (C2, C3, C5).

## Boards (97, of which 8 are pointers)

| Section | Count | Boards |
|---|---|---|
| R · As regras | 11 | MR-R1 Fundo: a névoa em toda tela de Mais (muda); MR-R2 Salvar num editor: apagado até mudar (muda); MR-R3 Salvar num editor: depois de mudar (muda); MR-R4 Ajuste salva na hora (muda); MR-R5 Adicionar: uma palavra no canto (muda); MR-R6 Ligar e desligar (muda); MR-R7 Escolhas: lista com check (muda); MR-R8 Erros: no campo, e um aviso só (muda); MR-R9 Vazio: a arte da marca (muda); MR-R10 Prévia: a linha viva (muda); MR-R11 Um ajuste, uma casa (muda) |
| K · Já aprovado: um ponteiro para cada canvas | 8 | MR-K1 Serviços e "Entrar no ar" (aprovado); MR-K2 Formulários e consentimentos (aprovado); MR-K3 Aparelhos e chave (aprovado); MR-K4 Seu plano (aprovado); MR-K5 Aparência (aprovado); MR-K6 Início e Acesso rápido (aprovado); MR-K7 A ficha e o atendimento (aprovado); MR-K8 Para enviar (fila) (aprovado) |
| M · O índice de Mais | 9 | MR-M1h Mais hoje (hoje); MR-M1 Mais: começo (muda); MR-M2 Mais: meio (muda); MR-M2b Mais: fim (muda); MR-M3 O cartão do perfil: um toque, uma ação (muda); MR-M4h Acesso rápido hoje (hoje); MR-M5 Acesso rápido (muda); MR-M6 Mais em árabe (direita para a esquerda) (muda); MR-M7 Mais no claro (muda) |
| B · Sua página (Página de agendamento) | 11 | MR-B1h Página de agendamento hoje (meio) (hoje); MR-B2 Página: topo (muda); MR-B3 Página: Sua página (continua) (muda); MR-B3b Página: regras e prévia (muda); MR-B4 Página: carregando (novo); MR-B5 Pausar agendamentos (muda); MR-B6 Compartilhe seu link (muda); MR-B7 Seu link (folha) (muda); MR-B8h Onde você atende hoje (hoje); MR-B9 Onde você atende (muda); MR-B10 WhatsApp: editando no lugar (muda) |
| T · Formação e certificados | 3 | MR-T0h Formação e certificados hoje (hoje); MR-T1 Formação e certificados (dentro da Página) (muda); MR-T2 Nova formação (folha) (muda) |
| P · Cancelamentos e faltas | 5 | MR-P0h Cancelamentos e alterações hoje (hoje); MR-P0h2 Proteção contra faltas hoje (hoje); MR-P1 Cancelamentos e faltas: começo (muda); MR-P2 Cancelamentos e faltas: faltas (muda); MR-P3 Cancelamentos e faltas: fim (muda) |
| H · Disponibilidade | 8 | MR-H0h Disponibilidade hoje (hoje); MR-H1 Disponibilidade (muda); MR-H1b Disponibilidade: pausas e folgas (muda); MR-H2 Quarta (folha do dia) (muda); MR-H3 Nova pausa (folha) (muda); MR-H4 Folga ou férias (folha) (muda); MR-H5 Já agendados (muda); MR-H6 Disponibilidade: primeira vez (muda) |
| S · Produtos | 2 | MR-S1 Produtos (dentro de O que anotar) (muda); MR-S2 Novo produto (folha) (muda) |
| C · Seus clientes | 8 | MR-C1h O que anotar hoje (hoje); MR-C2 O que anotar: em cada atendimento (muda); MR-C3 O que anotar: sobre o cliente (muda); MR-C4 Campo (folha): opções dentro (muda); MR-C4h Opções salvas hoje (hoje); MR-C5 Uma lista pronta: Alergias (muda); MR-C6 Etiquetas (muda); MR-C7 Importar clientes (muda) |
| G · Mensagens | 4 | MR-G1h Mensagens para enviar hoje (hoje); MR-G2 Mensagens para enviar (muda); MR-G3 Alertas › Para enviar: a porta (novo); MR-G4 Resposta rápida (folha) (muda) |
| F · Preferências | 5 | MR-F1h Notificações hoje (hoje); MR-F1 Notificações (muda); MR-F2h Integrações hoje (hoje); MR-F2 Calendário do iPhone (novo); MR-F3 Privacidade e segurança (muda) |
| A · Conta | 7 | MR-A1h Conta hoje (hoje); MR-A1 Conta (muda); MR-A2h Profissão hoje (e no começo) (hoje); MR-A2 Profissão (muda); MR-A3 Idioma e região (em Preferências) (muda); MR-A4 Outro espaço de trabalho (fica); MR-A5 Apagar o outro espaço? (fica) |
| X · Estados | 8 | MR-X1 Erro ao abrir (muda); MR-X2 Sem conexão (muda); MR-X3 Sem o Pro: importar além do limite (fica); MR-X4 Texto grande (AX): Página (muda); MR-X5 Texto grande (AX): Mais (muda); MR-X6 Idioma e região em árabe (RTL) (muda); MR-X7 Página no claro (muda); MR-X8 Texto longo (muda) |
| O · Impacto fora de Mais | 8 | MR-O1 Começo: Onde você atende (muda); MR-O2 Começo: O que você faz? (muda); MR-O3 Começo: Pronto (muda); MR-O4 Começo: Sobre você (telefone) (muda); MR-O5 Começo: Seu link (muda); MR-O6 Página do cliente: o topo (fica); MR-O7 Página do cliente: mudar ou cancelar (fica); MR-O8 Aviso no iPhone e e-mail (fica) |

Ids are `MR-<section><n>`; an `h` suffix is "today". Every flow-map lane points to a real board (checked in headless
Chrome: 0 missing nodes, 0 duplicate ids, no text cut or wider than its screen).

## The rules (R1 to R11)

1. Background: the mist (D164) on every screen opened from More; Plain (D174) is honoured everywhere; sheets keep the system surface.
2. Saving in an editor (sheet or pushed form with Cancel): the word "Salvar" in the corner, dimmed until something changed; Back becomes Cancel on a pushed form with changes; closing with changes asks (E14).
3. Saving in a settings screen: on change, no button, no "Changes save automatically" line; a typed field in a settings screen saves when she leaves it.
4. Add: one word "Adicionar" in the corner; a native menu when more than one thing can be added; reorder in the long-press menu.
5. On/off: settings get a native switch in the row; list items get the switch in their editor, the row says the state in grey, swipe is the shortcut.
6. Choices: a list with a check, with a line under an option when it needs one; never option cards, in onboarding too; the D187 segmented control stays for 2 to 4 short options.
7. Errors: a field error under the field, inside its card; a failed save is one level-3 notice (D125) with "Tentar de novo"; no system alerts.
8. Empty: the shared brand-art empty state for a whole empty screen or list; an empty part inside a longer screen is not drawn ("only what exists"), Adicionar offers it.
9. Previews: one live line under the control ("A cliente vê: …"); a full preview only where the page is the subject (Booking page sample, Where you see clients).
10. One setting, one home: the other place shows a link row with the current value ("Lembretes dos clientes · Ligados, na véspera às 18:00 · em Mensagens para enviar").
11. Every More row: its own icon (none repeated), the area colour (D158) and a status line in plain words (table in the canvas).
Naming a category or tag keeps the approved services canvas (native alert with a field): no problem found.

## To decide (with recommendation)

1. **The mist on every More screen (R1)** Reopens D166 / more-map.md, which kept ~30 screens plain. Recommended: Yes: the background stops switching on and off as she taps; Plain (D174) still means plain everywhere.
2. **"Salvar" written in the corner, dimmed until something changed (R2, R3)** Partly reopens D107 (the system ✓ in sheets and Account). Recommended: Yes: a word is easier to see than a ✓ for someone new to apps, and the services canvas already uses it (E1, E8). One word, no object.
3. **"Adicionar" in the corner, with a menu when more than one thing can be added (R5)** Reopens D167 / more-map ("+ in the list header"). Recommended: Yes: the same place in every list (L14). Forms keeps its two approved buttons (D218).
4. **A checked list in onboarding too (O1, O2, A2, B9, P1, P3)** Reopens D115 (Where you see clients cards) and the profession grid; WorkplaceModeCards and ProfessionChoiceGrid are shared with onboarding. Recommended: Yes: one component, one way; each profession keeps its icon in the row.
5. **Weekday switch moves into the day sheet (H1, H2)** Rule 6 (list item). Today it sits in the day row. Recommended: Yes, with swipe "Close the day / Open the day" and a grey "Closed" status. Alternative: treat the 7 days as settings and keep the row switch (her most common tap here).
6. **Merge 1: Cancellations and No-shows in one screen (P1–P3)** New. Recommended: Yes: they shared the free period and linked to each other; nothing is lost.
7. **Merge 2: Training inside the Booking page (B3, T1)** New; the row leaves More. Recommended: Yes: it exists only for the page.
8. **Merge 3: Saved options inside What to record, as "Listas prontas" (C2–C5)** New; settled from SavedAnswerList.savedContexts: besides field lists there are 7 lists of their own (Techniques, Reactions, Aftercare; Allergies, Sensitivities, Preferences, Recurring requests). Recommended: Yes: a field's options live in the field (C4); the 7 own lists and Products become Listas prontas on the right side.
9. **Merge 4: Products inside What to record (S1)** New; leaves More › Business and Quick access. Recommended: Yes: it is a list used when recording a visit; Register visit keeps "New product".
10. **Merge 5: Integrations dissolved into "Calendário do iPhone" (F2)** New; Hide names leaves Privacy. Recommended: Yes: "Integrations" is developer language and only one item was a setting.
11. **Merge 6: client reminders live in Messages to send (G2, F1)** New; Notifications shows a link row. Recommended: Yes: that is where messages are suggested (send queue, D176); one name.
12. **Merge 7: the index in 4 groups, no Account section (M1, M2, M2b)** New. Recommended: Yes: the card is the Account door. Lock now stays alone at the bottom (used in a hurry); alternative: inside Privacy.
13. **The client buffer lives in Availability (H1, B3b)** Reopens SET-21 (placed in both on purpose). Recommended: Yes: it is about her time; the Booking page shows a link row with the value.
14. **WhatsApp edited on the Booking page itself; the WhatsApp-for-clients screen goes (B3, B10)** New. Recommended: Yes: a whole screen for one field.
15. **Questions you ask (A19a): editor with corner Save, no floating bar (K2)** Adjusts an approved canvas: saving creates a new health-form version, so it cannot save on every tap. Recommended: Yes: Cancel + Save in the corner, like the other editors.
16. **The photo menu only in Account (M3, A1)** New; today the card photo opens a menu and the rest of the card opens Account. Recommended: Yes: one tap, one action.
17. **Language and region saves on change, with Undo (A3)** Today: ✓ for everything except the app language. Recommended: Yes: one way to save per screen; Undo covers the big changes (time zone, currency).
18. **The pause sheet uses "Pausar" in the corner (B5)** Exception to rule 2. Recommended: Yes: it is a confirmation, not an edit; the word says what happens.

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

## Merges: nothing lost

| Merge | What she can do today | Where it lives |
|---|---|---|
| 1 Cancellations + No-shows | Free period; rescheduling and how many times; after the period, cancel and move choices; ask to confirm; late arrivals; protect my calendar; limit; what counts; period; action at the limit; no-show messages; what clients read; the appointment's "Change my rule"; "Related" | P1, P2, P3 (one screen). "Change my rule" opens P2. "Change the free period" goes: the period is on the same screen. |
| 2 Training → Booking page | Show on page; see how it looks (sheet); add, edit, delete; registration; limit of 20 | T1 (live line instead of the sheet), T2, R9; the door is the Sua página row (B3). |
| 3 Saved options → What to record | Lists by place; new option; rename with usage count; archive, restore, delete; reorder; Products | C2/C3 (Listas prontas), C4 (a field's options inside its editor), C5 (one list; Edit option unchanged), S1. |
| 4 Products → What to record | List, new, edit, delete; four doors (More, Services, Saved options, Quick access) | S1, S2; door: What to record › Listas prontas › Produtos, and Register visit's "New product". |
| 5 Integrations dissolved | Apple Calendar (and denied → Settings); WhatsApp (a fact); Instagram; Import contacts | F2 "Calendário do iPhone" (with Hide names from Privacy); the WhatsApp fact goes; Instagram in B6; Import in C7. |
| 6 Client reminders | Switch and hour in Notifications and in Messages to send; the e-mail reminder uses the same hour | G2 is the home; F1 shows the link row; same server keys. |
| 7 More index regrouped | 20 rows; Account section; Lock now; the time-zone notice that opens Language and region | M1, M2, M2b; Account through the card; the notice opens Preferences › Language and region (new route, same screen). |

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
- **Record and visit:** they read the same fields, options and products (K7); only where they are set up moves.

## What would change (when built)

- **App:** the mist on every More screen; one save pattern (corner "Salvar" in editors, autosave in settings, the floating dock
  and inline Saves removed); "Adicionar" in the corner everywhere; list-item switches into their editors; checked lists instead of
  ChoiceCards (also in onboarding); the shared empty state; live lines; the More index regrouped with its own icons and status
  lines (and Quick access); Booking page "Sua página" with WhatsApp in place, photo, training, and a loading state; Cancellations
  and No-shows merged; Availability with day sheets and the buffer's single home; What to record with Listas prontas and
  Products; Messages to send as the reminder home and its Alerts door; Integrations replaced by Calendário do iPhone; Privacy with
  facts as text and the K15 slot; Account without Language and region; Profession as a list; Language and region autosaving with
  Undo; "Perguntas que você pede" with Save in the corner. Then DESIGN.md, the snapshot suites and the UI tests of each flow.
- **Web and server:** nothing required.
- **Copy:** the words in the table below go to the copywriter and translator (14 localizations) before building.

## Words to check (for the copywriter)

The full table (word, where, why) is in the canvas, section "Palavras para o copywriter". In short: Salvar (one word for every
editor); Sua página; "A cliente vê / lê / abre" and "Ela cancela sozinha…" (the app elsewhere says "o cliente": pick one gender
in every language); Listas prontas; Calendário do iPhone, Mostrar meus atendimentos, Ocultar nomes; Quando sugerir;
Cancelamentos e faltas, Proteger minha agenda, Mensagens de falta; Volta em, Pausar; Atendo neste dia; Intervalo entre clientes;
"Horários sugeridos. Mude o que precisar."; "se quiser" (instead of the borrowed "Opcional"); Mudar foto; Trocar a chave das
respostas; every new status line of the More index (with plurals); the Arabic lines of M6 and X6 (translator).

## Not settled here

- Lock now: bottom of More (recommended) or inside Privacy.
- Weekday switch: in the day sheet (recommended, rule 6) or kept in the row as a setting.
- Empty blocks inside a longer screen (Availability's breaks and days off, Training's registration): rule 13 is read as
  "brand-art empty state for a whole empty screen or list"; an empty block inside a longer screen is not drawn and Adicionar
  offers it ("only what exists"). Overrule if every empty block should get the art.
- Plan keeps its Terms and Privacy links (App Store requirement) although Privacy is their home (one-home exception).
- Team and AI assistant routes stay hidden (D62-13, D83); Locked stays out of the canvas (D165).
