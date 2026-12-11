# Forms and consents: capture pass vs the approved canvas (2026-12-10)

Branch `qa/forms-capture`, from `flow/forms-p8` (P0 to P9).
- Canvas: `design/prototype/formularios-fluxos-2026-12/index.html` (worktree w36-forms-canvas).
- Capture test: `BelloHubUITests/FormsShotsUITests*.swift`. It is excluded from Full like the other *Shots tests.
- Shots: pt-BR, dark, default text size and AX3 (`UICTContentSizeCategoryAccessibilityXL`), on the iPhone 17 simulator.
- Output: `build/shots/forms/<canvas id>-<variant>.png`. The PNGs are not committed.

Rule used for the comparison (owner): take only the best of the canvas.
- Where the canvas is wrong and the app is right, the screen is not a defect. It goes under "Canvas wrong, app keeps the right way".
- Changes recorded in D-rows or plan notes are not defects. They go under "Deferred or decided".
- Copy wording is not compared.

Nothing was fixed in this pass.

## Summary

| Severity | Count |
|---|---|
| High | 3 |
| Medium | 15 |
| Low | 17 |
| **Total** | **35** |

Captured: 75 app screens or states, each in both variants unless noted.
- AX3 re-run done (second pass): A22b, A23a, A23c to A23f, F17 and F16 (unscored form). They confirm #3, #7, #8 and #25 at AX3 and add #34 and #35.
- Not reachable: listed below, each marked "device / owner session" or its reason.
- Web (W*) screens: captured in the second pass (webkit, iPhone 14 profile, pt-BR, dark): W1, W2a, W3a, W3b-error, W6a, W6b, W7, W7-assinar, W7-feito, W8a, W8b, W8c. Rows #33 only. W5, W7-missing and W8d are in the table below.

## Already listed in the client-and-visit canvas

The client-and-visit canvas was approved on 2026-12-10. It is on branch `design/client-visit-canvas`: see `design/prototype/cliente-atendimento-2026-12/index.html` and `docs/plans/client-visit-canvas-2026-12.md`.
- It already draws these screens as corrections against this canvas: **A23a**, **F7**, **F13** and **F16**.
- The matching rows below are tagged "correction in the client-and-visit canvas". Fix them from those boards, and do not plan them twice.

| Correction there | What it fixes | Rows here |
|---|---|---|
| A23a | Documents in two parts: "Esperando a cliente" with Lembrar on the row, and "Guardados" with the filter and no chip | the A23a rows (Kept chips and line, the "Para ver" chips, the allergy line) |
| F7 | Add document as a native menu (MR-R5), with "Do seu papel" (Apple Intelligence) on top | F7 high (the missing paper door), F7 low (the icons) |
| F13 | One "Antes de começar" card: important to know, this visit's note, the health form, the suggested consent, the test | F13 (stacked buttons, absolute date) and the F13 appointment placement |
| F16 | The health form opens the same single answer page as every form | Not captured here: the seed opened a scored form, not the health form review. The correction stands as listed there |

Every other row is new to this list.

## The owner's question: Documents › Add on a client, and everything after it

The answer is no, not fully.
- **The sheet (F7)** has the two blocks, "No celular do cliente" and "No seu iPhone", and the in-person doors open client mode directly. That matches the canvas.
  - The Apple Intelligence door "Do seu papel" is missing from the top (#1, high).
  - The icons do not tell the doors apart (#20).
- **Enviar formulário (F8a)** has the multi-select from D250.
  - The choices use square checkboxes and no kind icon (#12).
  - The sheet scrolls past a large message bubble.
- **Pedir assinatura** opens a different, single-choice sheet with radio circles (#5).
- **Preencher um formulário / Assinar um consentimento (F9)** is built and close to the canvas: one question per screen, the signature, the selfie, hand back with Face ID, and the idle lock. The gaps:
  - The health form is not offered there, and a session holds one item, so health form plus consent means two hand-overs (#4).
  - The bar takes three lines at AX3.
  - The consent ticks are small.
- **Papel assinado (A21b)** files the scan without saying which consent it is. A paper signature therefore never counts for "Antes de começar" (#2, high).
- **Arquivo (A22a)** and **Teste de alergia (A22b)** are the older generic sheets. Their fields match.
  - A22b does not show when it will remind her.
- **After saving (A23a, A23c to A23f, F17):**
  - The kept rows carry chips.
  - The kept items open edit sheets or the bare PDF instead of read-only details (#6 to #8).
  - The signed PDF is unreadable in dark mode (#3, high).

## Defects

Ordered by severity, then by impact on her daily work. The file column is where the fix most likely goes.

| # | Canvas id | Canvas shows | App shows | Severity | File to change |
|---|---|---|---|---|---|
| 1 | F7 (correction in the client-and-visit canvas) | At the top of "Adicionar documento", before the two blocks, the paper door "Do seu papel" (scan tile, "Escaneie um papel da Ana e envie ou faça agora", the Apple Intelligence mark), opening the same native menu as F1-ia (Escanear, Fotos, Arquivos) | No paper door at all: the sheet starts with "No celular do cliente". The plan (decision 7, decision 16, P2 "in F1 and in F7") and D225 put IntelligenceButton in F7; only F1 has it (FormsCreateButtons/FormsNewCard) | high | BelloHub/Screens/Clients/Profile/Documents/ClientDocumentsSection.swift (addGroups / AddChoicesPresenter), DesignSystem/Components/IntelligenceButton.swift, Screens/Shared/AddChoices/AddChoicesSheet.swift (needs a header slot) |
| 2 | A21b | After the scan: the pages, "O que é" (Consentimento / Ficha de saúde / Outro), "De qual consentimento" (one of her consents) and "Assinado em"; the note says the paper counts as signed for "Antes de começar" | No "De qual consentimento": the paper is filed with a generic "Sobre o quê" (Consentimento de tratamento) and a free name, so a consent signed on paper is not tied to her consent and "Antes de começar" (F13) keeps asking the client to sign it; an "Assinado" switch repeats what "Papel assinado" already says | high | BelloHub/Screens/Health/Sheets/ConsentRecordSheet.swift, ConsentRecordViewModel.swift, Models/Forms/BeforeVisitCare.swift |
| 3 | F17 | The signed copy is a white page with dark text: title, "Consentimento · versão 2", her words, the ticks, the signature, name, selfie, and the line "Assinado em mãos … · versão 2" | In dark mode the copy is a white page whose text is almost invisible: the renderer draws with UIColor.label / .secondaryLabel and nothing forces a light trait, so they resolve to white and light grey; only the signature stroke reads. The shared or printed PDF carries the same text _(fix: fixed dark colors (or resolve with a light trait collection) for anything drawn into the PDF; a unit/snapshot test of the PDF in dark mode)_ | high | BelloHub/Managers/Print/ConsentCopyPDFRenderer.swift (lines ~96-112: color: UIColor = .label) |
| 4 | F9b/F7 | In person, the health form is the first thing she hands over ("Parte 1 de 3 · Sua saúde"); the session counts several items ("1 de 2", then the consent "2 de 2") | "Preencher um formulário" lists only her own forms: the health form is never offered there (it reaches client mode only through "Atualizar aqui" in the visit), and a session holds one form or one consent, so the health form + consent visit needs two hand-overs _(The health form in client mode exists only from the before-visit card when due (D252); A19-detalhe "Fill in here" was left for later in P4 and not picked up in P9)_ | medium | BelloHub/Screens/ClientMode/Entry/ClientModeChooserSheet.swift, Models/Forms/ClientModeEntryRules.swift, Screens/ClientMode/Support/ClientModeHealth.swift |
| 5 | F8a-signature | F7 › "Consentimento: um dos seus, assinado por link" opens the same "O quê" list (several at once, D250) with her consents | "Pedir assinatura" is a different sheet: single choice with radio circles, the section "Outros formulários" lists consents, and the health form batch rule does not apply; two different send sheets from the same Add block | medium | BelloHub/Screens/Shared/FormLink/FormSendFormList.swift, FormSendViewModel+Batch.swift |
| 6 | A23c | A signed consent opens its detail: title with "Guardado" and "versão 2", rows Assinado (date and time), Como (em mãos / por link), Uso de imagem, Nome, the signature and selfie thumbnails, then "Ver PDF" | The row opens the PDF ("Cópia assinada") straight away: no summary of version, how it was signed, image use or name outside the PDF | medium | BelloHub/Screens/Clients/Profile/Documents/ClientDocumentsSection.swift (open → openConsentCopy), the consent copy screen |
| 7 | A23d | A signed paper opens a read-only detail: its pages, the consent it belongs to, "Assinado em", "Guardado: Escaneado no seu iPhone" | It opens the edit sheet ("Consentimento" with Escanear/Foto/Arquivo tiles, Sobre o quê, Nome, the Assinado switch, Salvar); the scanned pages are not shown as pages | medium | BelloHub/Screens/Health/Sheets/ConsentRecordSheet.swift |
| 8 | A23e | A kept file opens a read-only detail: its preview, Tipo, Data, Tamanho, and "Abrir" | It opens the edit sheet ("Arquivo" with the type chips, Nome, Salvar, Excluir arquivo); no "Abrir" to view or share the file itself | medium | BelloHub/Screens/Health/Sheets/ClientFileSheet.swift |
| 9 | A29b | Offline send: a short sheet "Enviar para Ana" with "Sem internet: O link fica pronto e sai quando a internet voltar. Você vê em Documentos", Tentar agora and Fechar; nothing is lost, the send waits in a queue and retries by itself | The full send sheet comes back ("Para Marina Costa · Trocar", the form with "Trocar", the message preview) with "Sem conexão: Nada foi enviado. Ao tentar de novo, é o mesmo link" and a "Tentar de novo" button. Making the link is not queued: she has to remember to try again (FormSendViewModel+Errors maps unreachable to .offline, and nothing enqueues it) _(plan item 19: "A29b (sending queued offline, nothing lost)")_ | medium | BelloHub/Screens/Shared/FormLink/FormSendContentView.swift, FormSendViewModel+Errors.swift, FormSendProblemNotice.swift |
| 10 | A20a / A29b (AX3) | No word is split at any text size (CLAUDE.md, component snapshot rule) | At AX3 "Acompanhamento da pele" breaks inside the word ("Acompanhament / o da pele") in the gallery row and in the offline send sheet | medium | BelloHub/Screens/Forms/Sheets/FormGallerySheet.swift (template row), Screens/Shared/FormLink/FormSendContentView.swift |
| 11 | A23a (correction in the client-and-visit canvas) | Inside "Guardados" no row has a chip; the line says how it came ("Consentimento · assinado aqui · 12 nov", "Respondido por link · 3 out"); the title carries the count ("Guardados · 7") | Kept consent rows carry a green "Assinado" chip, and a paper consent's line says only "Assinado · 30 de nov." (not how: here, by link or on paper); the Kept title has no count _(D230 says under Kept no chip)_ | medium | BelloHub/Screens/Clients/Profile/Documents/ClientDocumentRow.swift (ConsentRecordRow), ClientDocumentsSection.swift |
| 12 | F8a | Each choice shows its kind tile (shield for the health form, signature for a consent) and a trailing checkmark; ticked rows say why ("Grátis · já marcado", "Sugerido no serviço · já marcado"); "Outro" is the last row | Leading square checkboxes (not an iOS pattern: iOS multi-select uses circular checkmarks or a trailing check) and no kind tile, so a form and a consent look the same; the ticked line does not say why it is ticked ("Grátis · versão 1") | medium | BelloHub/Screens/Shared/FormLink/FormSendRow.swift, FormSendFormList.swift |
| 13 | F9 (all steps) | The client-mode top is one compact capsule: lock, "Para Ana · Devolver no fim", the count on the right | At AX3 the plum bar wraps "Para Ana · Devolva no final" to three lines with "Devolver" squeezed beside it: about a fifth of the screen on every step, before the question | medium | BelloHub/Screens/ClientMode/Components/ClientModeHeader.swift |
| 14 | F9e | The two ticks ("Li e concordo com o procedimento", image use) sit together in one card, body-size text, the ticked box filled orange | Bare square boxes with small grey labels ("Li e concordo" in footnote size), loose on the page: the act she signs for is the least visible text on the screen | medium | BelloHub/Screens/ClientMode (consent step view) |
| 15 | F1 | Under the two create buttons, a highlighted "Do seu papel" card: what it does ("Foto, PDF ou scanner: vira formulário ou consentimento") and the Apple Intelligence mark | A plain one-line row "Do seu próprio formulário": no line saying what it does and no Apple Intelligence mark, so the fastest way to start reads like a third ordinary option | medium | BelloHub/Screens/Forms/Components (FormsCreateButtons / FormsNewCard), FormsLibraryContentView.swift |
| 16 | F13 (correction in the client-and-visit canvas) | "Antes de começar": each missing item has its two actions as compact buttons side by side under the row ("Assinar aqui" with the phone icon, "Enviar" with the send icon); the answered line is relative ("Respondido há 2 meses") | At the default size the two actions are full-width stacked buttons (each row about three times as tall, the card runs under the bottom bar); the line is an absolute date ("Respondido em 14 de abr. de 2026") _(stacked is right at AX sizes only (ViewThatFits))_ | medium | BelloHub/Screens/Shared/BeforeVisit/BeforeVisitCareCard.swift |
| 17 | A30 | After accepting a new client, "Próximo passo" sits right under the client card with "Enviar ficha de saúde" as the orange primary button and "Depois" beside it | The next step is under "Abrir atendimento" and "Mensagem para Ana" (two full-width buttons), below the fold; its Send is a grey secondary button and "Depois" a text link under it, so the step the canvas makes obvious is the least prominent | medium | BelloHub/Screens/Alerts/Rows/BookingRequestAlertRow.swift (request detail) + Shared/FormLink/HealthFormNextStepCard.swift |
| 18 | F12 | Alerts: "Respostas para revisar" is the first section under Avisos, rows with the chip "Para revisar" | An "Avisos" heading shows with nothing under it, then "Respostas para revisar" as a separate section further down, below "Para enviar"; the section starts below the fold | medium | BelloHub/Screens/Alerts/AlertsContentView.swift |
| 19 | F15a | "Atualizar aqui" (phone icon) and "Pedir pelo link" (send icon), both with icons | "Atualizar aqui" has no icon while "Pedir pelo link" has one, in the same pair | low | BelloHub/Screens/Shared/BeforeVisit/BeforeVisitCareCard.swift |
| 20 | F7 (correction in the client-and-visit canvas) | Each row has its own icon: "Preencher um formulário" a phone (done on her iPhone), "Papel assinado" a scan tile | "Preencher um formulário" uses the form (document) icon and "Papel assinado" the signature icon, so three rows of the sheet ("Pedir assinatura", "Assinar um consentimento", "Papel assinado") share one icon and nothing marks the in-person rows | low | BelloHub/Screens/Clients/Profile/Documents/ClientDocumentsSection.swift (addGroups pictures) |
| 21 | F8a | Under the list only a one-line note about WhatsApp, then the button | A large "Mensagem" bubble with the whole text sits between the list and the button (the text she can still change in WhatsApp), pushing the choices up and making the sheet scroll | low | BelloHub/Screens/Shared/FormLink/FormSendMessagePreview.swift / FormSendContentView.swift |
| 22 | F8a | "Outro" opens the rest of her forms and consents | "Outro(s)" opens the list under "Outros formulários", which also holds her consents ("Microneedling consent"); "De um modelo" wraps to two lines inside its half-width capsule at the default size | low | BelloHub/Screens/Shared/FormLink/FormSendFormList.swift, FormSendNewFormView.swift |
| 23 | A22b | The result starts on "Ver depois" and the "Me lembrar" row shows when (Quinta, 10 dez, 14:00) from the 24/48/72 h choice | No result is chosen at first, so Salvar is disabled until she picks one, and no reminder row shows the time she will be reminded | low | BelloHub/Screens/Health/Sheets/PatchTestSheet.swift, PatchTestViewModel.swift |
| 24 | A23a (correction in the client-and-visit canvas) | A consent signed by link and not opened yet sits in "Esperando"/"Guardados" with one chip at most | Under "Para ver" the row carries two chips, "Para revisar" and "Assinado" | low | BelloHub/Screens/Clients/Profile/Documents/ClientDocumentRow.swift |
| 25 | A23f | A patch test opens a read-only detail: the result chip ("Sem reação"), Produto, Onde, Feito, Visto, and the note that a reaction becomes the allergy line | It opens the editor ("Editar teste de alergia"); reading a result means opening a form with fields | low | BelloHub/Screens/Health/Sheets/PatchTestSheet.swift |
| 26 | F9e-selfie | After "Pronto" the front camera opens with the face oval, and "Tirar selfie" takes it | A text-only step ("Agora uma selfie") with "Tirar a selfie", which then opens the camera: one more screen and tap, no framing guide before the camera | low | BelloHub/Screens/ClientMode/Components/ClientModeCameraModifier.swift |
| 27 | F9f | The end screen has no client-mode bar: just the check, "Tudo certo, Ana", the Face ID line and Devolver | The plum bar with its own "Devolver" stays on top, so Devolver shows twice (bar and primary); at AX3 the bar takes three lines | low | BelloHub/Screens/ClientMode/Components/ClientModeHeader.swift |
| 28 | F1 / F5a / F6 | Two short actions sit side by side at the default size ("Novo formulário" + "Novo consentimento"; "Escanear papel" + "De um arquivo"; "Enviar" + "Preencher aqui" on one line each) | The create buttons and the paper buttons are stacked full width at the default size, where they fit side by side; on F6 "Preencher aqui" wraps to two lines inside its half-width button | low | BelloHub/Screens/Forms/Components/FormsCreateButtons.swift, Screens/Forms/Consent (consent editor source buttons), Screens/Forms/Page (FormDetailActions) |
| 29 | A20a | Compact rows: name and one summary line ("2 seções · 7 itens · fotos do rosto"); search in the bar; the note "Você edita uma cópia. O modelo não muda." | Each row also lists its first two questions, so a row is 3 to 5 lines and only 4 templates fit; no search button; no copy note | low | BelloHub/Screens/Forms/Sheets/FormGallerySheet.swift |
| 30 | F3b | While the paper is read, the items appear one by one with "lido" (sections, questions, photo request, signature "procurando…") | The screen stays empty above the progress bar until the reading ends (seen with the slow fixture: 13 pages, nothing listed at 18%) _(check with the real model before fixing: the fixture may only delay)_ | low | BelloHub/Screens/Forms/Import (reading view) |
| 31 | A23a (correction in the client-and-visit canvas) | The allergy line under the name reads in full ("Alergia anotada: látex") | With two allergies the line in the bar is cut ("Alergias: Fragrância · Sensi…") at the default size; the part cut is the safety note | low | BelloHub/Screens/Clients/Profile (record navigation title / allergy line) |
| 32 | A19-detalhe | Uso counts Respondidos, Esperando and "Para atualizar" (clients whose health form is older than 6 months) | Respondidos, Aguardando, Expirados: no count of clients due for an update (D246 knows them) | low | BelloHub/Screens/Forms/Health (health detail usage) |
| 33 | W8c | The cancelled link says who cancelled it ("{name} cancelled this request") and offers the way back to her chat | "Este link não funciona mais." on a bare page: no sender header, no WhatsApp button, no "Agendamento por Bello Hub" footer (the server sends no name for a cancelled link: it is NOT_FOUND, plan P6 "Left for later"). Expired (W8a) and answered (W8b) do carry the header | low | web/src (link-ended page), server contract for cancelled links |
| 34 | F16 (AX3, unscored form) | The single answer page opens on the answers, her note after them | "Sua anotação" (a 3-line field at AX3) sits above "Respostas", so the first screen at AX3 is the avatar, the name and the note field and the first answer starts at the fold. Checked against the client-and-visit canvas F16 before fixing | low | BelloHub/Screens/Forms/Review (formReview layout) |
| 35 | A23a (AX3) | "Adicionar documento" as one compact action above the list | At AX3 the Add action is a plus above a two-line heading-size label, about a fifth of the first screen, before "Aguardando" | low | BelloHub/Screens/Clients/Profile/Documents (add button) |

## Canvas wrong, app keeps the right way

| Canvas id | Why the app's way stays |
|---|---|
| A30 (saved client) | The canvas makes "Enviar ficha de saúde" orange on the record; the app keeps it secondary because "Agendar" already holds the one primary action of that screen (CLAUDE.md: one primary style per screen). |
| F9b, F9e, F9c (client-mode bar) | The canvas top is a label only; the app bar also has "Devolver", so she can take the iPhone back at any step, not only at the end (the AX3 wrap is still listed as a defect). |
| F9h | The canvas makes "Continuar com Face ID" grey; the app makes it the orange primary: it is the one obvious next step. |
| F6, F1, F13 at AX3 | Pairs of buttons stack at accessibility sizes instead of squeezing side by side; that is the Dynamic Type layout. |
| F1, F7, F6-para (titles at AX3) | Inline navigation titles end in "…" at AX3 ("Formulários e consentim…"): system navigation-bar behaviour. The large text stays in the content. |
| F1-ia, F4, F3c-mais menus at AX3 | The native menu drops its icons at accessibility sizes: system Menu behaviour. |
| F6-para | The canvas has a search field inside the sheet; the app uses the bar search button and the native search field, the same pattern as F1s. |
| A22a | The canvas uses a 4-segment picker for the file type; the app uses wrapping chips, which hold "Declaração do médico" and grow with Dynamic Type. A segmented control cannot. |
| F8a, F8a-other at AX3 | The pinned send button covers the end of the scrolling message. A pinned bottom action over scrolling content is the normal sheet pattern, and everything scrolls clear of it. |
| F9e-assinar | The canvas draws the signature in landscape. The app asks iOS for landscape on that screen only (D241); the simulator in UI tests does not rotate, so this is checked on the device, not here. |

## Deferred or decided (not defects)

| Item | Where it is recorded |
|---|---|
| A19-detalhe "Preencher aqui" | P4 "Left for later": `HealthForm` has its own answer model. In P9 the health form reached client mode only through "Atualizar aqui" on the before-visit card (D252). |
| A20b (consent templates) | P1 "Left for later: consent templates (A20b) content"; not in P9. "Novo consentimento" opens the blank consent editor directly. |
| W9 (previous answers by link) | D253 decided option (3) (client canvas decision 7): the link asks what changed, empty; the last answers only on her iPhone ("Update here"). Built in the fix batch (`update` flag). |
| Links last 30 days | FORM_LINK_DAYS; the canvas "7 dias" was not chosen (plan item 13). |
| "Link pronto" screen | Removed by D220: Send opens her WhatsApp chat directly. |
| F1 section notes, "{done} of {total}" | Dropped by the plan. |
| F8a "Outro" | D250: "Outro" opens the whole one-form list with ticks. |
| F13 chips | Plan item 18: no chips on "Antes de começar". |
| F14 day | D248: the follow-up photos day is picked in a dialog. |
| Pro rule | D242: filling in here follows Send's plan rule. |
| Wording | The canvas pt-BR is a draft; the copywriter owns the words, so wording differences are not listed. |

Seed limits (not flagged):
- F8a: The primary reads "Compartilhar link" (share icon), not "Enviar pelo WhatsApp": the seeded Ana has no phone number, so this is the share-sheet fallback (D220), not a defect
- F8a: No suggested consent ticked: the record door has no service context in the seed; D250 ticks it only when a service suggests one
- A23e: Empty file preview: the seed file is an 8-byte stub, not a real PDF
- F14: No aftercare send row in "E agora": the seeded service has no aftercare text (unverified, not flagged)

## Not reachable in this pass: device / owner session

| Canvas id | Why |
|---|---|
| A21a | The system document scanner (VisionKit) has no simulator UI |
| A27 | Lock-screen push: not drawn by the app, needs a device |
| A29a | The loading skeleton shows for a moment only; no slow-load hook for Forms |
| A29c (error) | No failure hook for the library load; only its empty state was captured |
| F9d | No seed has a form that asks for a file |
| F15b | No seed has a client whose consent has a newer version that asks again |
| F9e-assinar | UI tests do not turn the simulator (OrientationLock.simulatesRotation): the shot is the portrait fallback with the test-only "landscape" marker; landscape is checked in the owner device session |
| F9c camera | The camera is scripted in UI tests (-uiCamera scripted): the photo arrives without the camera screen, so its label and face frame were not compared |
| W5 | The "signed" link kind showed no signature row in 4 s (mock seed): not captured. Owner session or a fixture with the signature question |
| W7-missing | The "Assinar" hint is shown in W7 itself ("Falta: seu nome completo, a caixa marcada…"); the click that should show the field error timed out behind the pinned bar: not captured |
| W8d | The offline draft needs a failed send on the real device or a throttled run; only the "before" page was saved (no state to compare) |
| W7e-1..4, W7d, W9 | The camera help per browser needs real iPhone Safari / Android; W9 is not built (D253) |
| A20c-filtro | The gallery's FilterMenu opened, but its options carry no identifier in the UI snapshot, so the walk could not wait on them |
| A23b-filtro, A23a-link | The filter and the waiting-link seed (Marina, `-uiFormBoards`) did not reach those states; Marina has no waiting link |

## Screens captured

`A19-detalhe` (ax3, default), `A19a` (ax3, default), `A20a` (ax3, default), `A20a-preview` (ax3, default), `A21b` (ax3, default), `A22a` (ax3, default), `A22b` (default), `A23a` (default), `A23a-empty` (ax3, default), `A23a-signedByLink` (ax3, default), `A23a-waiting` (default), `A23c` (default), `A23d` (default), `A23e` (default), `A23f` (default), `A24a` (ax3, default), `A24b` (ax3, default), `A25` (ax3, default), `A28` (ax3, default), `A28-alerts` (ax3, default), `A29b` (ax3, default), `A30` (ax3, default), `A30-saved` (ax3, default), `F1` (ax3, default), `F1-ia` (ax3, default), `F12` (ax3, default), `F13` (ax3, default), `F13-appointment` (ax3, default), `F14` (ax3, default), `F14-days` (ax3, default), `F14-steps` (ax3, default), `F15a` (ax3, default), `F16` (ax3, default), `F17` (default), `F18` (ax3, default), `F1e` (ax3, default), `F1s` (ax3, default), `F3b` (ax3, default), `F3c` (ax3, default), `F3c-mais` (default), `F3c-tipo` (ax3, default), `F4` (ax3, default), `F4-empty` (ax3, default), `F5a` (ax3, default), `F5b` (ax3, default), `F5c` (ax3, default), `F6` (ax3, default), `F6-consent` (ax3, default), `F6-para` (ax3, default), `F6-suggestedIn` (ax3, default), `F7` (ax3, default), `F7-empty` (ax3, default), `F7-fillForm` (ax3, default), `F7-signConsent` (ax3, default), `F8a` (ax3, default), `F8a-other` (ax3, default), `F8a-signature` (ax3, default), `F9b` (ax3, default), `F9b-signature` (ax3, default), `F9b-signed` (ax3, default), `F9b-text` (ax3, default), `F9c` (ax3, default), `F9c-photo` (ax3, default), `F9c-taken` (ax3, default), `F9e` (ax3, default), `F9e-assinar` (ax3, default), `F9e-assinar-drawn` (ax3, default), `F9e-feito` (ax3, default), `F9e-ready` (ax3, default), `F9e-selfie` (ax3, default), `F9f` (ax3, default), `F9f-form` (ax3, default), `F9f-kept` (ax3, default), `F9h` (ax3, default), `M1` (ax3, default).

## Second pass (the rest)

- Owner-session list (device or hardware, not a simulator state): A21a (scanner), A27 (lock-screen push), A29a (loading skeleton), A29c (load error), F9d (a form that asks for a file), F15b (a consent with a newer version), landscape (F9e-assinar), camera (F9c, W7d, W7e), filters (A20c-filtro, A23b-filtro: the options have no identifier).
- F16 was re-captured with the new debug seed `-uiFormAnswersUnscored` (the same form without points or ranges). It opens the plain answer page. This is an unscored custom form, not the health form's own review: a health form answer reaches her as a different item, so the correction for the health form stays to be checked in the app on the device.
- Web: `web/test/e2e/forms-capture.spec.ts` (skipped unless WEB_SHOTS_DIR is set). Run: `WEB_SHOTS_DIR=$PWD/build/shots/forms-web scripts/test-web.sh e2e --project=webkit --workers=2 test/e2e/forms-capture.spec.ts`. Its mock copy is English (the fixture), the page chrome is pt-BR; that is the fixture, not a defect.
- Web, no defect: W1, W2a, W3a/b, W6a, W6b, W7 (the pinned "Assinar" bar over the page is the full-page capture, not a layout fault), W7-assinar (portrait hint, "Não consigo desenhar"), W7-feito (the selfie step), W8a (names her, WhatsApp button), W8b.
- AX3 re-run: `TEST_RUNNER_FORMS_SHOTS_DIR=$PWD/build/shots/forms scripts/test.sh only BelloHubUITests/FormsShotsUITests/testRecordKeptRerun` (about 14 minutes; set `TEST_RUNNER_FORMS_SHOTS_VARIANTS=ax3` to skip the default size).

## How to run it again

```
TEST_RUNNER_FORMS_SHOTS_DIR=$PWD/build/shots/forms scripts/test.sh only BelloHubUITests/FormsShotsUITests/testRecordDocuments
```
- The methods are testRecordDocuments, testClientMode, testLibrary, testPaper, testCareMoments and testAlertsAndStates.
- `TEST_RUNNER_FORMS_SHOTS_VARIANTS=ax3` (or `default`) runs one text size.
- Each method takes about 15 to 30 minutes for both variants.
- Each area writes `missed-forms-<area>.txt` next to the shots, listing the steps it could not reach.

## Fix batch (branch `fix/forms-batch`, 2026-12-10)

Triage: the rows on screens the client-and-visit canvas redraws go to W4 (C1/C2) and are not touched here: #1, #6,
#7, #8, #11, #16, #18, #20, #24, #25, #31, #32, #34, #35.

| # | Outcome |
|---|---|
| 2 | Fixed (D263): "Which consent" on Signed paper; tied, it counts in "Before you start"; the Signed switch goes while tied. |
| 3 | Fixed: the PDF resolves colors and fonts with paper traits (light, large); unit test. The tr/ar footer leftover: her name is now bidi-isolated in the version line and footer; the tr wording goes to the translator (forms-fix-strings). |
| 4 | Half fixed (D265): "Fill in a form" offers the health form first (`ClientModeHealthStart`, the same door as "Update here"). Deferred: one hand-over holding the health form and a consent ("1 of 2"), with C2's "Before you start". |
| 5 | Fixed (D264): "Ask for a signature" from the record is the tick sheet, her consents only. |
| 9 | Deferred: a queued link needs a design (where a link made later waits, "Para enviar" or Documents, and how her chat opens then), a queued `createFormLink` in `OutboundQueue` and a D-row. The sheet keeps today's honest "Nothing was sent" with Try again. |
| 10 | Fixed: the template row and the send sheet's form row pass their name as words (`titleWords`), so the name gets smaller before a word breaks. |
| 12 | Fixed (D264): kind tiles lead, a ticked row ends in the check. The "why ticked" line stays "Suggested for the service" on the service's consent; the canvas's "Grátis · já marcado" says nothing more than the tick. |
| 13 | Fixed (D265): the bar is one line at every size. |
| 14 | Fixed: the two ticks in one card at body size (`TickBoxRow.isProminent`). |
| 15 | Fixed: the paper door has its line ("Photo, PDF or scan: it becomes a form or a consent"). The Apple Intelligence mark shows only where the iPhone has it (D189): never on the simulator. |
| 17 | Fixed: on the accepted request the next step sits right under the client, Send as the primary (the answer bar is gone). On the saved record it stays secondary (Schedule holds the primary). |
| 19 | Fixed: "Update here" and "Sign here" carry the iPhone icon, "Ask by link" and "Send" the send icon. |
| 21 | Fixed (D264): no message bubble; one line under the list. |
| 22 | Fixed: the rest of the list is titled by what it holds; "Blank" / "From a template" use `FittingRow` (no wrap inside a half). |
| 23 | Fixed (D265): a new patch test starts on "See later" with its reminder time. |
| 26 | Fixed (D265), checked by build only (the UI tests script the camera): the front camera opens by itself once after "Done". The face oval of the canvas is not drawn: the system camera has no overlay (native first). |
| 27 | Fixed (D265): no bar on the end screen. |
| 28 | Fixed on F6 (`FormDetailActions` uses `FittingRow`). F1 and F5a already use `FittingRow`, which puts the two side by side only while each label fits whole in half the width; where they stack, the label does not fit (see the re-run below). |
| 29 | Fixed: one summary line per template, native search in the bar (`FormGalleryRules.matching`). The copy note was already there under the list ("You edit a copy. The template stays as it is."). |
| 30 | Deferred: needs the real model on a device (the slow fixture may only delay); owner session. |
| 33 | Not web-only, so not built. Server needs: a cancelled link answers `LINK_CANCELLED` with her public `slug` (like `LINK_EXPIRED`, W8a) instead of `NOT_FOUND`; then the page shows her name and photo, "{name} cancelled this request" and the WhatsApp button through the same named page as W8a. Deploy: functions + hosting. |
| W9 | Built (D253 option 3): `createFormLink.update` (health only), served in `getFormLinkContext`; the page shows "Answer as things are today, so {name} sees what changed since last time". Nothing of a prefill existed to remove (d80db891b had removed it). Deploy: functions + hosting. |
| L3 | `multi-device.json`: the translator pass happened after 43f65082c (8894f5598, LANG-52). |

### Re-run of the fixed boards (2026-12-11, `FormsShotsUITests`: RecordDocuments, ClientMode, Library, Paper, CareMoments; default + AX3)

5 walks passed in 86 min. Checked once against the defects:
- A21b: "Which consent" sits under "About" (#2).
- F8a and F8a-signature: kind tiles and a trailing check, and one message line instead of the bubble. The signature sheet lists her consents, then "Other consents" and "Blank" (#5, #12, #21, #22).
- F7-fillForm: the health form leads, Free (#4).
- F9b at AX3: "For Ana" and Hand back on one line (#13).
- F9e-ready: both ticks in one card at body size (#14).
- F9f: no bar, Hand back is the primary (#27).
- A20a: one summary line, search in the bar (#29).
- F1: the paper door has its line (#15). In pt-BR at the default size, F1's "New consent" and F6's "Fill in here" stay stacked: `FittingRow` found that each label does not fit whole in half the width (#28).
- A22b: "See later" with "Ready to check on …" (#23).

Missed steps, none caused by the fixes:
- Library A20b and A20c: the same misses as the first pass.
- F9f-ax3 was not taken. At AX3 the walk scrolled "I agree" up under the client-mode bar (the switch's frame starts at y 31, and the bar ends near y 112), so its tap landed on the bar and "Sign" stayed dimmed. The ticks now sit lower, in a card. F9f at the default size shows the fix. The walk should bring the tick clear of the bar (`bringIntoView`).
- The `BoardsFormsUITests` (Audit) `testSendFromTheForm`, `testSendFromTheRecord` and `testWithoutPro` fail. They were last changed before P1.5 and P9, and their failures match those flows: "Who is it for?" now sends at once, and the record's tick list hides the rest behind "Other". They were not run on the base branch to confirm. They need a rewrite with the client canvas's send boards.
