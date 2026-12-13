# Final canvas check: the shipped app vs the approved canvases (2026-12-13)

Worktree `.claude/worktrees/w76-capture`, branch `qa/final-capture`, from main at 4d7afa9c7 (W2 to W8 merged).
Rule: the last approved canvas is the base; each screen is compared with its board, picture by picture
(docs/plans/design-language.md). Copy wording is not compared (the copywriter owns it); words that are missing or
name the wrong thing are.

Why now: the W7 cleanup and the W8 audit changed shared components after each track had compared its own screens:
`LabelValueLayout` stacked placement, `AddMenu` fillsTarget, `Text(spoken:)` labels, `InlineChoiceList` in place of
`ChoiceCard`, and "Save" in the corner of Edit client and the incident editor.

## Canvases

| Canvas | Source | Boards | In scope (no "hoje", no pointer, no "sai") |
|---|---|---|---|
| More | `design/prototype/mais-2026-12` (docs/plans/more-canvas-2026-12.md) | 135 | 111 |
| Client and visit | `design/prototype/cliente-atendimento-2026-12` (docs/plans/client-visit-canvas-2026-12.md) | 138 | 98 |
| Services editor | `design/prototype/servicos-editor-2026-12` (docs/plans/services-editor-canvas-2026-12.md) | 55 | 48 |
| Devices and keys (MD step 6) | `aparelhos-chaves-2026-12`, branch `design/multi-device-keys-canvas` | 23 | 23 |
| Forms and flows | `formularios-fluxos-2026-12`, branch `design/forms-flows-canvas` (docs/plans/forms-flows-build-2026-12.md) | 105 | 104 |

Out of this pass by nature: the client's web pages (W*, CV-LK*, MR-O6, MR-O7, CV-NT13, services W1 to W5), the push
and e-mail (MR-O8, A27), the iPhone's own screens ("do iOS": K8, K12, E14 partly), the More rule boards MR-R1 to R11
(they are checked through the screens they rule), and Arabic (MR-M6, MR-X6, CV-TP6, CV-NA11, CV-MC2): the pass is
English and pt-BR. `Text(spoken:)` changes what VoiceOver reads, not the picture: the W8 audit classes cover it.

## The runs (fewest that cover every board)

The boards are drawn in pt-BR, dark (a board marked "no claro" is light). Two cases give every board both languages
and both themes: the boards' own case, and English light.

| Run | Case | Tests | Output (not committed) |
|---|---|---|---|
| 0 | smoke: build, pt-BR dark | PrototypeShots `testDevicesBoards`, `testCanvasLargeText` | `build/final-capture/smoke/` |
| 1 | pt-BR, dark (the boards) | PrototypeShots: `testCanvas*` (9 groups), `testTrackBBoards`, `testTrackC1Boards`, `testTrackDGaps`, `testW5Closing`, `testDevicesBoards`; FormsShots (default size; not the AX3 re-run); ServicesShots (pt-BR and en, light and dark inside) | `build/final-capture/ptBR-dark/{app,forms}`, `build/final-capture/services/` |
| 2 | English, light | the same PrototypeShots and FormsShots tests, `--no-build` | `build/final-capture/en-light/{app,forms}` |

How: `scripts/test.sh only <ids> --parallel 2` with `TEST_RUNNER_PROTOTYPE_DIR`, `TEST_RUNNER_PROTOTYPE_LOCALE`,
`TEST_RUNNER_PROTOTYPE_THEME`, `TEST_RUNNER_FORMS_SHOTS_DIR`, `TEST_RUNNER_FORMS_SHOTS_LOCALE`,
`TEST_RUNNER_FORMS_SHOTS_THEME`, `TEST_RUNNER_FORMS_SHOTS_VARIANTS=default`, `TEST_RUNNER_SHOTS_DIR`,
`TEST_RUNNER_SHOTS_LOCALES`. Not `scripts/prototype.sh`: it imports the pictures into `design/prototype/app/captures`.
The PrototypeShots ids alternate between `PrototypeShotsUITests` and `PrototypeShotsSecondUITests` so both clones
work. English runs miss the steps that pick a menu item by its Portuguese words; those are listed as "not captured in
en", not as defects.

## Which walk covers which board

| Canvas | Boards | Walk (shot names) |
|---|---|---|
| More | MR-M1, M2, M2b, M3, M7 (en light) | `testCanvasMoreSettings` walkMoreTab (MA-01), `testW5Closing` (W5-A1) |
| More | MR-X5, X4 / BB17, C15 | `testCanvasLargeText` (AX-MR-X5, AX-MR-X4, AX-MR-C15) |
| More | MR-M5 | `testCanvasHomeAndAlerts` (IN-04) |
| More | MR-BB1 to BB16, BB18 (en light), B5, B6, B7, B10 / BB4 | `testCanvasBookingPage` walkBookingPage, walkShareLink (MA-04 to MA-15, MA-81 to MA-87), `testW5Closing` (W5-BB14) |
| More | MR-B9, P1 to P3 | `testCanvasBookingPage` walkWorkplaceAndPolicies (MA-16 to MA-21, MA-90 to MA-96, MA-135) |
| More | MR-T1, T2 | `testCanvasMoreSettings` walkCredentials (MA-53 to MA-56) |
| More | MR-H1 to H5 | `testCanvasMoreSettings` walkAvailability (MA-30 to MA-35, MA-102 to MA-105) |
| More | MR-C2, C3, C4, C5, C8, S1, O10 | `testTrackBBoards` (MR-*) |
| More | MR-S2, C6 | `testCanvasMoreSettings` walkTagsAndProducts (MA-49 to MA-52, MA-113) |
| More | MR-C7, X3 | `testCanvasClients` walkImport (CL-18 to CL-24) |
| More | MR-G2, G4, G3 | `testCanvasMoreSettings` walkMessages (MA-36 to MA-38), `testW5Closing` (W5-G3, W5-G4) |
| More | MR-F1, F2, F3, A3 | `testW5Closing` (W5-F1, W5-F2, W5-A3), `testCanvasMoreSettings` walkPrivacy, walkLanguage (MA-62, MA-71) |
| More | MR-A1, A2 | `testW5Closing` (W5-A1), `testCanvasEntryAndAccount` walkAccount (EN-24, EN-27) |
| More | MR-O1 to O5, O11 | `testCanvasEntryAndAccount` walkEntry (EN-05 to EN-15, EN-41 to EN-47) |
| More | MR-C16, O9 | `testCanvasVisit` walkVisitNewField (RA-23 to RA-27, RA-38) |
| Client and visit | CV-CL1, CL2, CL4, TP2, NT2 | `testCanvasClients` (CL-01 to CL-17), `testTrackBBoards` (CV-CL3, CV-CL3-lines) |
| Client and visit | CV-TP1, TP3, TP5 (en light), HI1, HI3, FO1 to FO3, DP2, DP5, NT10 | `testCanvasRecord` walkRecord, walkRecordPhotos, walkRecordMenu, walkVisitDetail, walkCorrection (FC-*) |
| Client and visit | CV-SO1, SO2, NT6, NT7 | `testCanvasRecord` walkAbout, walkRememberedVisits (FC-73 to FC-92) |
| Client and visit | CV-SO3, SO4, DO1 to DO8, RE1 to RE4 | `testTrackC1Boards` (CV-*) |
| Client and visit | CV-SO6, NA10 | `testCanvasLargeText` (AX-CV-SO6, AX-CV-NA10) |
| Client and visit | CV-NA1 to NA8, NA12 (en light), NT3, CX1 | `testCanvasAppointments` walkNewAppointment, walkBooking, walkAppointment, walkAppointmentChanges (AD-*), `testTrackDGaps` (CV-NA1, CV-NA2) |
| Client and visit | F13, CV-AN1 to AN3, NT4, AN4 | `testCanvasAppointments` walkBeforeVisit, walkBeforeVisitStates (AD-60 to AD-64, IN-31, IN-32), `testW5Closing` (W5-NT4, W5-AN4), FormsShots `testCareMoments` (F13, F15a) |
| Client and visit | CV-DU1 to DU4, DP3, DP4, NT5 | `testCanvasVisit` walkVisitForm, walkVisitSaved, walkVisitReaction, walkVisitStates, walkRemember (RA-*) |
| Client and visit | CV-DT1 to DT9 | `testTrackBBoards` (CV-DT*) |
| Client and visit | CV-PE1, PE2 | FormsShots `testAlertsAndStates` (F8a, A29b) |
| Client and visit | CV-EN1, EN3, NT12 | `testW5Closing` (W5-EN1, W5-EN1b), `testCanvasHomeAndAlerts` (AL-02, IN-01) |
| Client and visit | A23a, F7, F16 (corrections) | FormsShots `testRecordDocuments`, `testAlertsAndStates`; `testTrackC1Boards` |
| Services | L1, L3, L8, L10, L12, L14, E1 to E7, E14, P1, A1, V1, V2, V4, B2, B3, H2, O1, O3 | ServicesShots (pt-BR and en, light and dark) |
| Devices and keys | K4, K7, K9, K10, K11, K13 to K18, K20 to K23 | `testDevicesBoards` (K*) |
| Forms | F1, F1s, F1e, F1-ia, A20a, A20b, A20c, A19, A19a, F3c, F4, F5a to F5c, F6, F6-para, A24a, A24b, A25, A23a, A23b, F7, F8a, A21b, A22a, A22b, A23c to A23f, F9b to F9f, F12, A28, A30, F13, F14, F15a, F15b, F16, F17, F18, A29a to A29c | FormsShots `testLibrary`, `testPaper`, `testRecordDocuments`, `testClientMode`, `testCareMoments`, `testAlertsAndStates` |

Not reached by any walk (listed, not guessed): MR-B4 / BB15 (loading), BB16 (offline), MR-H6 (first time), MR-C10,
C11, C12, C13, C14, MR-X1, X2, X8, MR-A4, A5, CV-TP4, TP7, SO5, SO7, HI2, NA9, EN2, K1 to K3, K5, K6, K19, services L2,
L7, L9, L13, E8, E10, E11, E13, E16, C4, C5, P2, O4, B4 to B7, N1, V3. Where a track's own capture already compared one
of them it is noted in "Intended / already compared".

## Defects

Counts: 14 high, 12 medium, 28 low.

| # | Board | Screen | What differs | Severity | File | Status |
|---|---|---|---|---|---|---|
| FD-01 | MR-B5 | Pause bookings sheet | "Pausar" is a big button at the bottom, against D271 ("the pause sheet says Pause in the corner"); the return date is a switch "Escolher uma data de volta", against D274 (the canvas: a checked list "Volta em": Ainda não sei / Escolher uma data, then a Data row) and the live line reads "Os clientes veem" where the canvas has "A cliente lê" | high | BelloHub/Screens/BookingSettings/Sheets/PauseSheet.swift | open |
| FD-02 | MR-B9 | Where you see clients | "Salvar endereço"/"Salvo" is a big button at the bottom; D271 puts "Salvar" in the corner, dimmed until a change, with Back turning into Cancel. The address is four inline fields under a search field (canvas: one address row that opens the native search, plus "Como chegar") | high | BelloHub/Screens/BookingSettings/Workplace/WorkplaceView.swift | open |
| FD-03 | MR-O5, MR-B7 | Your link sheet (setup Ready and Share your link) | The sheet ends in a big "Usar este link" button under an X, with no availability check and no live line; the canvas (the same sheet as B7) has Cancel and "Salvar" in the corner, "Disponível" under the field and "A cliente abre: bellohub.app/…" | high | BelloHub/Screens/Onboarding/…/ReadyLinkSheet.swift, Shared/BookingLink/LinkAddressField | open |
| FD-04 | MR-O3, MR-BB3 | Readiness checklist (setup Ready and Booking page) | No "Seu nome" row (canvas: "Seu nome · Maria Silva" with its check, "hoje sem linha") | high | BelloHub/Screens/Shared/Readiness/ (ReadinessChecklist) | open |
| FD-05 | MR-O4 | Setup, About you | Under the WhatsApp field a static "Aparece na sua página para os clientes." where the canvas has the live line of B10 ("A cliente vê: um botão "Falar no WhatsApp" com (11) 98765-4321"), which the booking page's WhatsApp row already shows | high | BelloHub/Screens/Onboarding/Steps/ About step; Cards/WhatsAppPartRow.swift has the line | open |
| FD-06 | CV-CL2 | New client | No "Salvar" in the corner: a big "Salvar" plus "Salvar e agendar" at the bottom (canvas and D271: Save in the corner, dimmed until she types; only "Salvar e agendar" stays at the bottom, and only from the Clients tab). Same sheet from New appointment (AD-35) shows the big "Salvar". Allergies are an inline "+ Nova opção" (canvas: an "Alergias · Látex" row next to Etiquetas) | high | BelloHub/Screens/Clients/NewClient/ (NewClientView) | open |
| FD-07 | CV-DP3 | Register a reaction (new) | The new-reaction sheet saves with a big "Salvar na ficha" at the bottom (disabled, with a hint line); the canvas and D271 put "Salvar" in the corner (the edit sheet FC-53 already does). Severity is a checked list Leve/Moderada/Grave (canvas: the segmented Leve/Moderada/Forte, D274 keeps the segmented for 2 to 4 short options); the live line "Aparece em: Histórico e no atendimento de 12 nov." is missing (copy-client-visit has its words) | high | BelloHub/Screens/ClientRecord/Incident/ (IncidentSheet) | open |
| FD-08 | MR-H1 | Availability | Two "+ Adicionar" links inside the Pausas and Folgas e férias sections; D272 and the canvas put one "Adicionar" in the corner with a native menu (Nova pausa / Folga ou férias). Empty sections still show ("Sem pausas…", "Nenhuma folga programada"; canvas: no Pausas section when there are none). The buffer has a description where the canvas has the live line "A cliente vê: 15 min livres depois de cada atendimento". Plain black ground where the board says "Na névoa" | high | BelloHub/Screens/Availability/AvailabilityContentView.swift | open |
| FD-09 | MR-H2, MR-H3, MR-H4 | Availability sheets (day, new break, day off) | Each sheet saves with a big bottom button ("Salvar horários", "Salvar pausa", "Salvar"); D271 and the canvas put "Salvar" in the corner ("era Salvar horários embaixo"). The day-off sheet is titled "Adicionar folgas" (canvas "Folga ou férias") | high | BelloHub/Screens/Availability/Sheets/DayHoursSheet.swift, BreakSheet.swift, DayOffSheet.swift | open |
| FD-10 | CV-SO1, MR-O10 | Record › About | One card "Bom lembrar" holds everything with chip values; the canvas and copy-client-visit (line 19: "the two groups of MR-O10") have "Importante saber" (allergies in red, sensitivities, the note) and then "O que lembrar" (preferences, skin type, her fields), each a row with a chevron that opens its sheet | high | BelloHub/Screens/Clients/Profile/ (About / knowledge section) | open |
| FD-11 | CV-DP5, CV-NT10 | Add correction and Visit day sheets | Big "Salvar correção" / "Salvar dia do atendimento" at the bottom on a plain ground; the canvas: "Salvar" in the corner, on the mist ("hoje botão embaixo, fundo liso"), D271 | high | BelloHub/Screens/ClientRecord/ correction and visit-day sheets | open |
| FD-12 | CV-SO7 | Treatment plan editor | "Salvar plano" big at the bottom (canvas and D271: "Salvar" in the corner, "era embaixo"); the plan page books with a big "Agendar sessão 1" at the bottom where the canvas has "Agendar sessão 4" as an action inside the sessions' dot line (D163) | high | BelloHub/Screens/ClientRecord/SessionPlan/ | open |
| FD-13 | CV-SO3, CV-SO4 | Client › About › Allergies sheet | The list offers only the words she saved (OptionCatalogService), not What to record's suggestions for Allergies (the profession's words MR-C5 shows: Látex, Lidocaína, Dipirona); the canvas lists them all with checks. An unchecked word that is not saved vanishes, so after a failed save (SO4) the sheet says "O que você marcou continua aqui" over an empty list. One rule with two owners: the sheet should take ThingSuggestionRules.active like What to record | high | BelloHub/Screens/Clients/Profile/Info/AboutListSheet.swift; RecordTemplate/RecordTemplateViewModel+Things.swift (ThingSuggestionRules) | open |
| FD-14 | CV-DO4 | Client › Documents (error) | The Documents tab's load error reads "Não foi possível carregar as informações de saúde. Tente de novo." (health information) on a list of documents | high | BelloHub/Screens/Clients/Profile/Documents/ | open |
| FD-15 | MR-B6, MR-B7 | Share your link | The link field, "Salvar link"/"Salvo" and "Entrar no ar" still sit inside the page (a third Save on a screen that saves itself); the canvas has a "Seu link" row that opens the "Seu link" sheet with Save in the corner. Compartilhar and Copiar link are stacked full width (canvas: side by side under the QR); "Onde colocar" texts end in a big Copiar button (canvas: one row each with a trailing Copiar) | medium | BelloHub/Screens/BookingSettings/ShareLink/ShareLinkView.swift, Cards/CopyTextCard.swift | open |
| FD-16 | MR-B6, MR-B9 | Share your link, Where you see clients | Plain Palette.bg where the boards say "Na névoa" (every screen opened from More stands on the mist, D164, D270) | medium | ShareLinkView.swift, WorkplaceView.swift (`.background(Palette.bg)` instead of `.screenMist()`) | open |
| FD-17 | MR-BB5 | Booking page, How clients book | Maximum notice shows "60 dias de antecedência" in accent on its own line under the title (stacked), where minimum notice shows "2 horas" inline; the canvas has "60 dias" inline. The native menu options split "antecedên-cia" across lines | medium | BelloHub/Screens/BookingSettings/Cards/HowClientsBookSection.swift, MenuPickerRow.swift (value text) | open |
| FD-18 | MR-BB13, MR-BB14, B2 (services) | Booking page, online | "Ver minha página" is a secondary button (canvas: the primary orange action when online); Copiar link and Compartilhar are stacked full width (canvas: side by side) | medium | BelloHub/Screens/BookingSettings/Cards/BookingReadinessSection.swift / status card | open |
| FD-19 | K15 | Privacy and security, Devices row | The device count "3" is drawn as the amber attention chip under the subtitle (SettingsRow `badge`, StatusPalette.pending); the canvas shows a plain trailing "3". Tiles are grey (`area: .rest`) where the canvas colors them | medium | BelloHub/Screens/Privacy/Devices/DevicesSection.swift (SettingsRow badge used for a count) | open |
| FD-20 | CV-DO1, A23a | Record › Documents | The Add menu reads "Adicionar" in plain white with no plus (canvas: the accent "+ Adicionar" every section title uses). AddMenu with `fillsTarget` (W8) draws a bare Text, not SectionHeader's `.add` label | medium | BelloHub/DesignSystem/Components/AddMenu.swift (fillsTarget label) | open |
| FD-21 | CV-DP2 | Visit details | "Anotar uma reação" is a row at the bottom of "Depois do atendimento" (canvas and D272: "+ Adicionar" in the section title's corner) | medium | BelloHub/Screens/ClientRecord/VisitDetail/ | open |
| FD-22 | CV-NT6, CV-NT1 | About › the client's note sheet | Titled "Observação" with no "Aparece em" line; the canvas (one note component, CV-NT1) titles it "Importante saber" and ends with "Aparece em: Sobre › Importante saber e no topo de Antes de começar, em todo atendimento" | medium | ClientNoteSheet | open |
| FD-23 | CV-DU3, CV-DU4 | Register visit: Service sheet and the writing page | Both close with an orange ✓ in the corner; the canvas and MR-R4 (D271: what saves as she taps or types has no button) close them with the system X and no ✓. The writing page lacks the allergy line, "Anterior"/"Próximo" and the live line "Aparece em: este atendimento, no Histórico. Só você vê." (only "Só você vê") | medium | BelloHub/Screens/Visit/ (VisitServiceSheet, VisitWritingPage) | open |
| FD-24 | MR-C5, MR-C8 | What to record › a built-in item's sheet (Allergies, Reaction) | The first letter of "Na ficha aparece assim:" and of "Nome" is cut at the leading edge (the labels sit a few points left of the content margin); the canvas shows the locked rows Nome / Na ficha / Em Importante saber with a lock | medium | BelloHub/Screens/RecordTemplate/Sheets/BuiltInThingSheet.swift | open |
| FD-25 | CV-DO5, CV-DO6 | A kept file / patch test (detail) | Each value breaks one word per line in a narrow column at the trailing edge ("8 de / dez. / de / 2026", "Calming / serum", "48 / h"). Cause: the value is a WordFitTitle, whose ideal width is its widest word (WordFitLayout), and LabelValueLayout decides "side by side" from that ideal width and places it there | medium | BelloHub/DesignSystem/Components/WordFitTitle.swift, LabelValueLayout.swift; Screens/Clients/Profile/Documents/Detail/DocumentDetailFacts.swift | open |
| FD-26 | H2 (services) | Home › "Your booking page is not online yet" card | For about 2 s after every launch, Home offers a one-tap "Colocar minha página no ar" while prices are missing (canvas: "Defina os valores dos seus serviços…" with "Definir valores"). missingMinimums starts empty and is read only after the 2 s debounce of the first vault change, so HomePageOffer gives .goOnline until then; the walk shot it in that window | medium | BelloHub/Managers/Booking/PublishingService.swift, PublishingService+Minimums.swift | open |
| FD-27 | MR-BB5 | Booking page, guests | Guests per booking is a −/+ stepper with "Sem acompanhantes" under it; canvas: a menu "Até 1" | low | HowClientsBookSection.swift | open |
| FD-28 | MR-BB1 | Booking page thumbnail | No pencil on each part (the canvas uses it to say the part is tappable); drawn on the dark surface instead of the page's own paper with its address bar | low | BelloHub/Screens/BookingSettings/Cards/PageThumbnailCard.swift | open |
| FD-29 | MR-BB3 | Booking page, On your page | No "Seu nome" row (canvas: name · business · "em Conta"); the photo row has no icon tile or avatar preview | low | PagePartsCard.swift | open |
| FD-30 | MR-BB7 | What clients see | Time chips are accent-tinted; canvas draws them neutral (they are not buttons) | low | SlotPreviewSection.swift | open |
| FD-31 | CV-NA5 | Booked: tell the client | Title "Agendamento confirmado." (canvas "Agendado"); "Agora não" is a capsule button (canvas: a plain link); no pencil on "Editar texto" | low | BelloHub/Screens/Calendar/NewAppointment success view | open |
| FD-32 | MR-A1 | Account | Name, business and Instagram are label-above bordered fields (canvas: inline label-value rows); the booking link row has no Copiar when a link exists (not seen: the seed has no link) | low | BelloHub/Screens/Account/AccountContentView.swift | open |
| FD-33 | CV-CL4 | Edit client | Archive, Merge, Export data and Delete data are four separate cards with large tiles (canvas: one grouped list); birthday is three menus Dia/Mês/Ano (canvas: one "Aniversário 12 mar" row); Edit client is a sheet with X (canvas: pushed from the record, Back turning into Cancelar on a change) | low | BelloHub/Screens/Clients/Edit/ | open |
| FD-34 | CV-TP2 | Record right after adding | The health form card ends in two text links "Enviar · Depois" (canvas: "Depois" and a filled "Enviar" button) | low | HealthFormNotice (shared) | open |
| FD-35 | CV-HI1 | Record history | A draft shows a "Rascunho" chip; the canvas row says "Continuar" (opens the form) | low | BelloHub/Screens/ClientRecord/ timeline row | open |
| FD-36 | CV-CL1 | Clients list | The "para voltar" strip shows only after filtering "Para voltar", not on the full list (CL-01 has a client away over 2 months and no strip); search sits behind the toolbar magnifier (canvas: the search field on the page) | low | BelloHub/Screens/Clients/ClientsContentView.swift | open |
| FD-37 | MR-P2 | Cancellations and no-shows | "Cancelar com menos de 24 h conta" breaks between "24" and "h" (canvas keeps "24 h" together) | low | Localizable (non-breaking space in the "24 h" strings) | open |
| FD-38 | K4, K20, K8 | Approve on your other iPhone (new device and approver) | The number stands bare and left-aligned: no card around it, no two-iPhones picture, no spinner on "Esperando a aprovação" | low | BelloHub/Screens/Privacy/Devices/ (DeviceAccess / approval views) | open |
| FD-39 | K10, K11, K17, K22 | Device approval outcomes, spare key offer, device detail, no key | Missing the canvas icons and cards around the outcome (refused, offer, detail facts); K11 has no close X | low | BelloHub/Screens/Privacy/Devices/, RecoveryKey/ | open |
| FD-40 | CV-SO6 (AX3) | Record About at the largest text | "+ Adicionar" puts its icon above the word (BelloButtonStyle stacks icon over text at accessibility sizes) where the canvas keeps one line | low | BelloHub/DesignSystem/Styles/BelloButtonStyle.swift | open |
| FD-41 | CV-TP3 | Record ⋯ menu | "Novo agendamento" and "Anotar uma reação" where the canvas says "Agendar" (the round button's verb, I14) and copy-client-visit says "Registrar reação" | low | BelloHub/Screens/ClientRecord/ menu | open |
| FD-42 | MR-C15, CV-SO6 (AX3) | Segmented section switches at the largest text | The segment labels stay at a small fixed size (canvas: the labels grow and wrap to two lines) | low | SegmentedChoiceRow | open |
| FD-43 | MR-A3 | Language and region › Page languages | The pushed list's title is cut: "Idiomas da página de a…" | low | BelloHub/Screens/LanguageRegion/ | open |
| FD-44 | CV-EN2 | Choose client (Home › Register) | Title "Escolher cliente" (canvas "Para quem?"); no "Recentes" group before the full list; the search is a magnifier beside "Adicionar" (canvas: a search field) | low | ClientPickerList | open |
| FD-45 | CV-EN3 | Alerts, nothing to do | "Nenhum alerta / Pedidos de agendamento e lembretes vão aparecer aqui." where the board (fica) reads "Tudo em dia / Quando algo pedir sua atenção, aparece aqui." | low | BelloHub/Screens/Alerts/ empty state | open |
| FD-46 | CV-DT8 | Dictation review at the largest text | "Levar para o atendimento" grows to a two-line button that covers half the screen over the list | low | Dictation review view | open |
| FD-47 | CV-DU1, MR-O9 | Register visit | "Ajustar o que anotar" sits on a "Novo campo" row in the middle of the line (canvas: "Ajustar esta ficha", discreet, at the end of the line) | low | BelloHub/Screens/Visit/ form line | open |
| FD-48 | MR-C4 | Edit field | "Tipo de resposta" is a bordered empty-looking field "Escolher uma" (canvas: a locked row "Como responde 🔒 Escolhe uma"); Nome is a bordered field (canvas: an inline row) | low | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | open |
| FD-49 | CV-SO3 | Client › About › Allergies sheet | Two footnotes under the live line ("Aparece como alerta no perfil…", "Aparece para você antes de cada atendimento…"); the canvas has the live line only | low | BelloHub/Screens/Clients/Profile/Info/AboutListSheet.swift | open |
| FD-50 | CV-DO3 | Client › Documents (empty, error) | Generic icon art and a small title (canvas: the brand art and the serif title, as A29c) | low | BelloHub/DesignSystem/Components/EmptyState.swift; Screens/Clients/Profile/Documents/ | open |
| FD-51 | CV-RE1 | Health form answer | The allergies she noted are a plain row "Alergias na resposta · Fragrância · Guardar na ficha" (canvas: the attention card "Alergias que ela anotou" with Guardar na ficha) | low | BelloHub/Screens/Forms/Health/HealthFormDetailContentView.swift | open |
| FD-52 | B2 (services), MR-BB2 | Booking page, not online | "Ver o que falta" is plain ink text that does not read as a link (canvas: a quiet accent link above the address) | low | BelloHub/Screens/BookingSettings/ (link card) | open |
| FD-53 | MR-G3 | Alerts › To send | No "Quando sugerir" door at the end of To send on Alerts; it sits only at the end of the full queue (Ver tudo). No decision row places it there | low | BelloHub/Screens/Alerts/Sections/SendQueueAlertsSection.swift | open |
| FD-54 | MR-O10 | Client › About | The quiet link reads "Ajustar o que anotar" (canvas: "Ajustar esta ficha"); copy for the copywriter | low | BelloHub/Screens/Clients/Profile/Info/ | open |

## Intended (already decided; not defects)

| Board | Why it differs |
|---|---|
| MR-BB3 | Group title "Na sua página" (copy-more: LANG-01 renamed BB3 "On your page"); the hours row sits in it as part of the readiness checklist (D286); WhatsApp edits in place (D286) |
| MR-BB11 | No per-part Edit over the full web page (D289) |
| CV-NA8 | X instead of "Cancelar" (editorToolbar, D271); the service is a pushed choice row (PICK-1, a48bb8fdf) |
| MR-O1 | Country row and business time zone above the three choices (D115 region row; the time zone row came with D205-era account settings) |
| MR-O3 | "Horários" row with "Conferir" in the checklist (hours are suggested until she checks them, D286 readiness); "Ir para o Início" wording is the copywriter's |
| CV-CL1 | Search lives in the navigation bar (iOS 26 toolbar search); "Todas · 48 / Filtro" is "5 clientes / Filtrar" and the free-plan line is at the top (registration line, D42) |
| K7 | "Mostrar o número" comes first (D349c) |
| K2, K3, K17 | Not built: "approved by" and "how it got the key" are not shown (D349b) |
| K21 | Shows over Welcome (15783c66a) |
| K18, K23 | Native anchored confirmation (iOS 26 popover) in place of the drawn alert |
| CV-NA1 | X instead of "Cancelar" (editorToolbar, D271); the service chooser is pushed (PICK-1, services N1) |
| CV-NA5 | "Camila recebe:" is the copywriter's lead-in (copy-client-visit: "{name} recebe:") |
| CV-SO6 (AX3) | The four record tabs stay visible instead of the canvas's "Sobre ▾" menu (D124: a section switch never hides its options) |
| CV-DO8 | Toggles instead of check boxes for "O que vai" (native switch); a client summary card on top |
| MR-H5 | "Salvar meu novo horário" stays at the bottom: the review finishes a task (D271 keeps the big button for tasks that finish) |

## Not captured in this pass

- Devices K1 to K3, K5, K6, K19: states the `-uiDevices` seeds do not reach (D349b leaves K2/K3 unbuilt).
- MR-BB7 service picker: shows only when more than one service is previewable; the seed has one priced service (walk miss "no bookingSettings.preview.servicePicker").
- CV-NA3, NA4, CX1, NA7 states (missing time, clash line, out-of-rules line, discard dialog): the walk does not reach them; the code has them (D317, `onBookAnyway`, the overlap line); "no newAppointment.planPicker" is a walk miss.
- CV-AN4 (could not mark as done): no failure seed.
- CV-FO1 image-use line and CV-FO2 "Quem pode ver: só você": the seed client has no consent with an image-use answer, so the line has nothing to say.
- CV-HI3 (Photos without a visit sheet): the walk opens Compare, not Organize.
- MR-M5 link row: the seed has no link, so Quick access shows the full "Escolha seu link" card instead of the canvas's "Seu link · Copiar" row; not comparable.
- MR-S1, MR-S2 (products) and MR-T1 live state: walk misses "no fieldEditor.products.addButton", "no productEditor.nameField", "no credentials.live" (the seed's template has no products field reachable at that index).
- CV-CL3 (New client: missing name, save failed), MR-C16 (a new word saved to suggestions): states the walks do not reach.
- CV-DO5 editor sheet (the walk opens the detail, not the editor); CV-RE1 "Mudou desde a última vez" and "Sua parte" (no earlier answer in the seed); CV-EN1 "Respostas para revisar" (no unread answer in the seed).

