# Forms, consents and documents: build plan (2026-12)

The owner approved the canvas on 2026-12-08: `design/prototype/formularios-fluxos-2026-12/index.html` (branch `design/forms-flows-canvas`).
This plan is enough to build it without re-reading every artboard. Artboard ids (F1, W7-assinar, ...) point into the canvas.
Build the **simplified flow** (group 0 and the map). Ignore the screens in the canvas appendix "Removidas na simplificação"
(F2a, F2b, I1, F3a, A26, I5, I6, I7, F8b, F9a, F9g, W1a, W1b, W7a, W7b, W7c, A19b, A23b-espera): they are kept there only to show what was cut and why.

Read first: CLAUDE.md, DESIGN.md, docs/06-PRIVACY-SECURITY.md, docs/plans/forms-link-contract.md, docs/plans/forms-contract.md.
Every visible string: the English master and the 14 localizations go through `bellohub-copywriter`, then `bellohub-translator`. The pt-BR in
the canvas is a draft.

## P9 progress (flow/forms-p8, w43-forms-p8)

Resume from the first unticked line. Built on flow/forms-p8 (P0 to P8). The approved-canvas items the phases left out ("Left for later" under P8, P1 and P5), so the canvas is complete. D-rows: D250 to D255. Strings: `Config/Locale/strings/forms-p9.json` (app) and the web part `forms` (`web/src/i18n/parts/forms`), drafts by the implementation agent: `bellohub-copywriter` and `bellohub-translator` still owe their pass.
Release order: **functions, then the page, then the app** (an older page ignores `answeredAt`; the app's P9 items need no server change).

- [x] 0. Plan: this list, D250 to D255.
- [x] 1. F8a multi-select (D250): from the record, "What" only, the health form and the service's suggested consent ticked; one message with every link, her chat once, SMS as the fallback.
- [x] 2. F6 "Suggested in services" (D251): a consent's detail lists the services that suggest it, each opening that service.
- [x] 3. "Update here" for the health form (D252): client mode for the health form, prefilled with her last answers, from the before-visit card when it is due.
- [x] 4. W9 prefill by link (D253): **not built, a proposal for the owner** (coordinator, 2026-12-10): any prefill by link makes the link a bearer credential for her client's earlier health answers. Design, threat model and three options in forms-link-contract.md 9.1 and docs/06 3.7. The prefill exists only in person (item 3). Code written for it was reverted before merge.
- [x] 5. W8b "received on … at …" (D254): `answeredAt` (a time only) in the link context; the page says it.
- [x] 6. W7f/W7g the client's own copy (D255): made in the page, on her device, never stored on the server (the browser's print to PDF: no library, no request; the initial JS stays 70.9 KB of 80).
- [x] 7. Strings (forms-p9.json, 14 keys; the web part `forms`, 6 keys, lazy, so no language chunk grew: hi stays 15306 B), DESIGN.md, docs/flows.
- [x] 8. Tests: unit per rule, firebase unit + emulator, web unit + e2e, `scripts/test-web.sh quick`, app UI (`only`), `fast`, `check-warnings`.
  Results: app unit FormSendBatchRules, FormLinkMessage.several, ConsentServiceRules, ClientModeHealth (+ client mode filing), FormSendViewModel (Pro back ticks); fast 5985 passed (1 known issue); UI FormSendUITests, FormsSendUITests, FormPageUITests, BeforeVisitUITests, ClientModeUITests, ConsentByLinkUITests, TreatmentFlowUITests care moments: all pass, 3 new (F8a, F6, Update here), except `FormSendUITests.testWithANumberTheLinkOpensHerWhatsAppChat`, which fails the same way on the P8 base 6d1280864 (the dismissing sheet still holds the status for a moment): not P9's, left for the owner's next round. Firebase static ok, unit 1215, emulator formLinks 26; web quick ok; check-warnings zero (simulator, device, Release, tests).
  Found on the way: the first F8a list hid "Recently sent", search and "Or create one now", and a row she unticked vanished; now "Other" opens the whole one-form list with ticks and what started ticked stays in place.

## P8 progress (flow/forms-p8, w43-forms-p8)

Resume from the first unticked line. Built on flow/forms-copy with P4 merged. D-rows: D246 to D249.
The strings (`Config/Locale/strings/forms-p8.json`, 30 keys, 12 authored + 2 derived) are **drafts by the implementation agent**: this run could not call agents, so `bellohub-copywriter` and `bellohub-translator` still owe their pass on them. P4's `visitForm.signHere.header`/`.detail` were removed (the card has the title "Before you start" now).

Design, as built:
- **Rules.** `HealthFormTemplateRules.suggestsUpdate` (D246: after "Ask again every", 6 months by default, injected `now`). `BeforeVisitCare` (Models/Forms; D247): the health state (missing, current, update) and the consents: the service's suggested consent first in any state, then the others only when they need action (never signed, or a newer version that asks again: `ConsentVersionRules.asksNewSignature`). Read by `PreVisitChecklist.care` (appointment) and `TreatmentFlowViewModel.care` (Register visit). `ClientModeEntryRules` moved to Models/Forms (used by both).
- **F13, F15a, F15b.** `Screens/Shared/BeforeVisit/BeforeVisitCareCard`: rows with Sign here (client mode) and Send / Ask by link (the form's send sheet, her WhatsApp); Pro rule (D242). Register visit: `VisitSignHereCard` wraps it under "Before you start". Appointment: under the timeline, without the health row; the old "Consent signed" line hides while the service's consent is missing (`AppointmentDetailRules.showsSignedConsent`).
- **F18.** `Service.suggestedConsentID` (app-only); `ServiceSuggestedSection`: Consent menu, the aftercare switch and text moved there.
- **F14.** `FollowUpPhotoPlan` / `FollowUpPhotoRules` (Models/SendQueue), kind `followUpPhotos` in the planner (`SendQueuePlanner+FollowUpPhotos`), plans sealed in `SendQueueService` ("sendQueue.photoPlan"); What now's step with the day dialog; To send's row opens `SendQueueFormLinkSheet`.
- **F17.** `ConsentCopyPDFRenderer` in Managers/Print; Print (`DocumentPrinting.printPDF`); choices (image use, initials), image-use words, the in-person footer. Fix: `ConsentCopyRules.signedText` checks `isIntact` (a consent with image-use words showed "not on this iPhone").

- [x] 0. Plan: this list, D246 to D249.
- [x] 1. App: rules, F13/F15a/F15b card (visit and appointment), F18 Suggested, F14 follow-up photos (planner, queue, Saved step, To send row), F17 print and choices, strings (forms-p8.json), UI-test seed `-uiCareMoments`.
- [x] 2. Tests: unit (BeforeVisitCare, TreatmentFlowCare, SendQueueFollowUpPhotos, ConsentCopyChoices, AppointmentDetailRules, health 6-month boundary; 90 in the touched suites), UI (BeforeVisitUITests, TreatmentFlowUITests, HealthUITests: 21 pass, 3 new), fast 5973 passed (1 known issue; `importTwoThousand` took 60.7 s of 60 on a busy Mac and passed alone), check-strings clean, check-warnings zero on simulator, device, Release, tests. Merged flow/forms-copy's copy pass (c180cab21).
  Found on the way: the signed copy hid the words of a consent with image use (D249); the day dialog had to be anchoredConfirmation.
- [x] 3. DESIGN.md, docs/flows (daily-work, business-settings, clients).

Left for later: W9 (previous answers filled in: needs a sealed prefill and the web), "Update here" for the health form (it has no client mode, P4), F8a multi-select, F6 "Suggested in services"; the copywriter and translator passes on forms-p8.json.

## P4 progress (flow/forms-p4, w42-forms-p4)

Resume from the first unticked line. Built on flow/forms-copy (P0 to P3, P5, P6). D-rows: D240 to D243 (P6 took D230, D231; P7 D235 to D237).
The strings (`Config/Locale/strings/forms-p4.json`, 95 keys, 12 authored + 2 derived) are **drafts by the implementation agent**: this run could not call agents, so `bellohub-copywriter` and `bellohub-translator` still owe their pass on them.

Design, as built:
- **Client mode** (`Screens/ClientMode/`, D240): a full-screen cover over everything, header "For Ana · Hand back at the end" and Hand back; nothing else of the app is reachable. A form goes one question per screen (F9b), with photo (F9c), file (F9d) and signature steps; a consent shows her words or document pages with Initial per page, I agree, her image-use tick, the full name, and "Signature and selfie" (F9e). "Sign" stays dimmed with "Missing: …" (`ClientModeRules.missing`).
- **The signature** has its own screen, landscape-only (`OrientationLock.lockLandscape`, D241), with Clear, Done, Cancel and "I can't draw: type my name"; the selfie is its own step right after (F9e-selfie, front camera).
- **Filing** at Sign or the last question, before Hand back: a `ConsentRecord` with `source: .inPerson` (version, hash, name, drawing, selfie, initials, image use), or a `FormResponse` with no link and source `inPerson.<id>` that waits in "To review", its photos (from the client, with the request's purpose) and files. Only the vault; no server. The version is locked (`markUsed`).
- **Hand back** asks for her Face ID or passcode (`AppLockService.confirmOwner`); before the end it asks first and keeps nothing. **Two minutes idle** lock it (F9h): "Continue with Face ID" keeps the draft, "Start over" clears it.
- **Entries:** F6 "Fill in here" beside Send (`FormDetailActions` → "Who is it for?"); F7 Documents › Add › On your iPhone: "Fill in a form", "Sign a consent" (`ClientModeChooserSheet`); F13 "Not signed yet" in Register visit (`VisitSignHereCard`, D243). All follow Send's plan rule (D242).

- [x] 0. Plan: this list, D240 to D243.
- [x] 1. App: model (`ConsentSource.inPerson`), rules, filing, saver, view model, screens (F9b to F9h), orientation lock, Face ID check, entries (F6, F7, F13), strings (forms-p4.json).
- [x] 2. Tests: unit (ClientModeRules, ClientModeFiling, ClientModeViewModel, SignatureStrokes, ClientModeEntryRules, ClientModeSaver, AppLockService confirmOwner, SignatureContrast, FormResponseRules signature), UI (ClientModeUITests 4, FormPageUITests Fill in here, TreatmentFlowUITests Sign here): all pass; fast 5932 passed (1 known issue); check-warnings zero on simulator, device, Release, tests.
  Found on the way: `FormResponseRules.kept` dropped every signature answer (links too); it now keeps the name and drawing. Documents did not re-read its papers after client mode; it now follows `FormResponseService.revision`, which the saver moves.
- [x] 3. DESIGN.md, docs/flows.

Left for later: the health form's "Fill in here" (A19-detalhe: `HealthForm` has its own answer model, so its detail keeps Send alone); a guardian signing for a minor in person; W6a's review step before Finish; the copywriter and translator passes on forms-p4.json.

**Owner device session (P4):** on his iPhone, with a form and a consent that asks for a selfie, initials and image use:
1. The signature turns the screen to landscape by itself and back to portrait after Done (and after Cancel); rotating the phone by hand on that screen keeps it landscape.
2. The selfie opens the front camera; Redo on each thumbnail.
3. Hand back asks for his Face ID; a wrong face, then the passcode.
4. Leave it 2 minutes: it locks; "Continue with Face ID" comes back where it was; "Start over" clears.
5. A photo request (the system camera) and a file request ("Choose a file" from iCloud Drive).
6. After Hand back: "Kept in Ana's record"; the consent shows "Signed here" and opens its signed copy; the form waits in "To review".

## P6 progress (flow/forms-copy, w40-forms-copy)

Resume from the first unticked line. D-rows: D230, D231 (D229 was the last taken).

Design, as built:
- **Four statuses** (D230): Waiting, To review, Kept, Expired; one chip (`FormLinkStatusChip`, `Screens/Shared/FormLink`) on Documents, the link's screen, a form's page and Alerts. Under "Waiting" only Expired has a chip; under "Kept" none. The line under a waiting link is `FormLinkLine`: "Sent yesterday · opened today, 9:12" (Documents, History, the rotor, a form's page). "{done} of {total}" is not built: nothing outside the client's phone knows it.
- **Opened**: `getFormLinkContext` records `openedAt` on the first opening (a time only); `getFormLinkOpens` (contracts/owner.ts) gives the app her opened links; `FormLinkService` asks at most once a minute after a load. Links last 30 days (unchanged).
- **Expired** links stay 7 days in Documents with the chip; tapping one opens its screen with "Send another". W8a: the expired page names her and offers "Ask on WhatsApp" (`LINK_EXPIRED` details carry the slug; no new web strings: hi is at its budget).
- **Opening an answer reviews it** (D231); Alerts "Answers to review" (`AnswersToReviewSection`): the answers to her forms and the health forms filed by link (they left "From your clients"); a tapped notice of a filed answer opens its review over the record (F16), a health form its answers; push text unchanged.
- **Consents signed by link** (D231, amended 2026-12-10): "To review" until she opens the signed copy (`ConsentRecord.seenAt`, `ConsentReviewRules`; seen wins across iPhones; in person counts as seen at once); under Documents' "To see" and Alerts' "Answers to review", which opens the copy.
- **Reminder to answer** (A28): `SendQueueKind.formReminder`, 2 days after sharing, 3-day window, never past the link.
- Release order: **server, then the page, then the app**.

- [x] 0. Plan: this list, D230, D231; the 30-to-7 line corrected (links stay 30 days).
- [x] 1. Server: `openedAt` on the first opening, `getFormLinkOpens`, `LINK_EXPIRED` with the slug, API.md, schemas synced; unit + emulator tests.
  - Done: static ok; unit 1213/1213; emulator formLinks + formItems + consentPages 42/42.
- [x] 2. Web (W8a): an expired link names her and asks on WhatsApp; mock server; e2e.
  - Done: web quick green; e2e form-link.spec.ts 23 passed (4 skipped).
- [x] 3. App: `FormLink.openedAt`, the status model and chip, Documents (expired, opened line), History, the link's steps ("Opened by the client"), review on open, Alerts "Answers to review", the reminder kind, the push tap to F16, strings (forms-p6.json).
- [x] 4. Tests: unit (status rules, reminder rules, opened/merged, review on open, openings, send-queue reminder, routes, AnswersToReview, FormLinkLine), UI (MailboxAlertsUITests, SendQueueUITests, FormAnswerReviewUITests, FormsReviewUITests), fast, check-warnings.
- [x] 5. DESIGN.md, docs/flows.
- [x] 6. Review fixes: health forms under "Answers to review" (the imported card left "From your clients"), History's answer chip is the shared one (no "Reviewed" chip).
- [x] 7. Open item closed (D231 amended): a consent signed by link is To review until its signed copy opens; seen mark on the consent, one rule, Alerts row, Documents To see, link status; unit + UI (MailboxAlertsUITests, ConsentByLinkUITests), fast, check-warnings.

## P3 progress (flow/forms-copy, w40-forms-copy)

Resume from the first unticked line. Each line is one commit. Built on flow/forms-copy (P0, P1, P2, P5 and the copy passes). D-rows: D227, D228, D229 (D226 was the last taken).

Design, as built:
- **Two ways to give the words (F5a, F5b).** A segmented picker: "Write the text" (her words, or Scan paper / From a file, P2's OCR, unchanged) or "Attach a document" (a PDF or a picture). The document is shown to the client as it is: the app draws each page once as a JPEG (at most 10 pages, 1600 px, 600 KiB each, no metadata), keeps the pages in her vault (`consentPage` items, sealed like any blob) and publishes them by their SHA-256. The client sees the pages as pictures on any phone and browser (no PDF viewer assumed, D224).
- **Initials per page** (document only, her choice): the client taps "Initial" under every page; the sealed signature carries the pages and when each was initialled.
- **Image use** (her choice): a separate tick with **her own words** (D55: Bello Hub writes no consent text). The client may leave it unticked and still sign; the sealed signature carries yes or no.
- **What is signed** = the text, the image-use words and the document's pages. One hash covers them (`ConsentTextHash.signed`, server `consentContentHash`): with neither image use nor a document it is the text's hash, as before.
- **Versions (A24a, A24b).** A new version only when what is signed changes (the words, her image-use words, the pages); the selfie and initials switches change the current version in place. Saving a new version of a consent somebody signed asks first ("Save version 3?", who signed, "Ask them for the new version"). F6 gets "Versions": each version with who signed it (by link), and "New version" beside those who signed an older one when she asked them again (F15b's rule; F13's before-visit card is P8's).
- **Contract** (forms-link-contract.md 7.6): `PublicConsent` gains `imageUse`, `asksInitials`, `document.pages`; `putConsentPages` (owner) stores the pages, `getConsentPage` (token) serves one; `createFormLink` refuses a document whose pages it does not have (`NOT_FOUND`). `consentSignature` gains `initials` and `imageUse` (still schema 1). Release order: **server, then the page, then the app** (an older page shows no pages and is never sent a document consent until the app ships; an older app never sends one). FORM_LINK_DAYS stays 30.

- [x] 0. Plan: this list, the design, D227-D229.
- [x] 1. Server: `contracts/forms.ts` (published consent), `limits.ts` (CONSENT pages), `putConsentPages`, `getConsentPage`, `createFormLink` checks the pages, account deletion removes them, API.md, forms-link-contract.md 7.6; unit tests.
  - Done: `scripts/test-firebase.sh static` + `unit` green (1209 unit tests); emulator run of `consentPages`, `formItems`, `formLinks` 39/39.
- [x] 2. Web: types, parse, client; the consent page shows the pages, "Initial" per page and the image-use tick; payload; strings in 14 localizations (hi short); unit + e2e.
  - Done: `scripts/test-web.sh quick` green (hi 15352 of 15360 bytes: `cl11.original`, never shown, removed); e2e below.
- [x] 3. App models: `FormConsentText` (document, image use, initials, ask again), the signed hash, versions only for the signed words, `PublicConsent`, `ConsentSignaturePayload`, `ConsentRecord` + filing, the vault's `consentPage`; unit tests.
  - Done: targeted unit run 112/113 (the one failure was `ConsentTextTests/versions` expecting the old D191 rule, updated); `ConsentDocumentTests`, `ConsentSignatureDocumentTests`, the repository and schema tests pass.
- Left for P8: F13's "Before you start" card shows "New version" with Sign here / Send for a client whose last signature is older than a version that asks again (F15b); the rule is `ConsentVersionRules.asksNewSignature`, ready.
- [x] 4. App editor (F5a, F5b): mode picker, attach / view / replace a document, full name and signature always, initials, image use with her words.
- [x] 5. A24a (save a new version sheet), A24b (Versions from F6), the "New version" rule (F15b).
- [x] 6. Sending: the pages go up before the link (`FormLinkService`).
- [x] 7. Strings (forms-p3.json, English first, 14 localizations drafted, hi short), D-rows, DESIGN.md, docs/flows.
  - Done: unit run of the 20 touched suites 150/150 (models, editor, versions, sending, repository, schema).
- [x] 8. Tests: unit (rules, payload round-trip), UI (ConsentByLinkUITests), firebase unit, web quick + e2e; check-warnings.
  - Done 2026-12-09: firebase unit 1210/1210 + emulator 39/39; web quick green + e2e form-requests 52 passed (5 skipped); app fast 5865/5869 (left: `importTwoThousand` timing under load and `IntelligenceButtonSnapshotTests` (P2 menu door, not drawn by the harness), neither touched here; `FormsEncryptionTests` fixed after); UI ConsentByLinkUITests + FormPageUITests 13/13; check-warnings zero on simulator, device, Release and tests.

## P2 progress (flow/forms-p2, w39-forms-p2)

Resume from the first unticked line. Each line is one commit. Built on flow/forms-p5 (P1 + P5; `flow/form-import-fidelity` already merged, so the reading files are this branch's to touch). D-rows take the next free numbers after D224.

- [x] 0. Plan copied into this worktree with this list.
- [x] 1. The paper door is a native Menu (F1-ia): Scan, Photos, Files on `IntelligenceButton`; the system picker opens from Forms and consents and the import sheet opens only with what she picked (cancel stays on F1). One picker modifier (`FormImportSourcePicker`) for the door, the import's fallback list and the consent editor.
- [x] 2. No "What is it?" step: reading goes on to the review with the kind suggested by rules (`FormImportKindRules`); the review starts with the Tipo picker (F3c-tipo, D197 Pro labels); Consent hands the words to F5c.
- [x] 3. The review is the editor (F3c, F3c-mais): each item with its paper snippet, "Not used" lines turn into items on a tap, "Add" menu (Question, Section, Photos, Files, Signature); the builder's Add menu gets Section and Signature (caps: 2 signatures, 60 sections) through `FormItemRules`.
- [x] 4. Consent from paper (F5a, F5c): Scan paper / From a file in the consent editor; the text exactly as printed (lines joined, paragraphs kept), low-confidence words to check with a fix or Keep, signature/initials/date/name lines found and not copied (`ConsentPaperRules`); no AI; the hash from the saved text.
- [x] 5. Save lands on the detail: a form on F6, the health form on A19-detalhe, a consent on F6 (already).
- [x] 6. Strings (forms-p2.json, English first, 14 localizations drafted, hi short), D-rows, DESIGN.md, docs/flows.
- [x] 7. Unit tests (kind rules, unused lines, item rules, consent paper rules, the import and consent VMs) + UI (FormImportUITests); FormImportKitTests, FormImportCorpusTests; zero warnings.

## P5 progress (flow/forms-p5, w38-forms-p5)

Resume from the first unticked line. Web only (web/); no server or contract change (P5 lists none). D-rows: D223 to D231 above shift by one after P1 (D217 went to L3), so P5 takes the next free numbers from D223 on, as the lines below say.

- [x] 0. Plan copied into this worktree with this list.
- [x] 1. Camera help per browser (W7e-1..4): `consent/device.ts` `browserHelpOf` (iPhone Safari, another iPhone browser or app by name, Android Chrome/Samsung, anything else generic), `CameraHelp.tsx` with "Try again" and "Use the camera app" (`capture="user"`, `squarePhoto` at the selfie size); `device.test.ts`.
- [x] 2. The signature's own screen (W7-assinar, W7-assinar-retrato): `SignatureScreen.tsx`, fixed, no scroll, landscape layout, portrait hint with the turning phone (still under Reduce Motion), strokes in pad units so turning keeps them, "I can't draw: type my name"; `SignaturePad.tsx` removed.
- [x] 3. Consent on one page (W7, W7-selfie, W7-feito): text, who, tick, name, then the "Signature and selfie" row → signature → selfie (formHistory `replace`, so Back skips the signature) → back with thumbnails and Redo each; "Sign" dimmed with a one-line "Missing: …" hint; version eyebrow; language select.
- [x] 4. The form's signature (W5) is a row that opens the same screen; "Continue" dimmed with the hint while a required signature lacks the name or the drawing.
- [x] 5. First page merged (W1: form title, length, privacy, language select above the first question; no intro step), part label (W2a: "Part 2 of 3 · heading"), review only with more than one part (W6a, grouped by part), the last question sends otherwise; the health form link gets the language select and the privacy line at the top.
- [x] 6. Link states: already signed for a consent (W8b), expired/cancelled keep their words (W8a, W8c: the server sends no name for them, see "Left"), offline line (W8d: answers kept in the page's memory only, never storage, docs/06).
- [x] 7. Strings (14 localizations drafted, English first; Hindi at its 15 KB budget), D-rows D223 (signature screen, consent on one page) and D224 (the page never assumes a phone, browser or connection), DESIGN.md web section, docs/flows/client-web.md (Cl-10, new Cl-11), PROGRESS copywriter + translator marks.
- [x] 8. Unit tests + e2e (the signature screen, camera help per user agent and the form's signature step live in `form-requests.spec.ts` rather than a new file; form-link (axe over the consent states too), form-leave, form-boards, mist updated; mock `signed` form link) on Chromium (Pixel 7, the Android profile), WebKit (iPhone 14) and low-end; `scripts/test-web.sh quick` + targeted e2e.
  - Done 2026-12-09: quick green (unit 3332/3332, i18n 681 keys in 14 localizations, contrast 252/252, privacy, sizes: hi 15354 of 15360 bytes); the whole Playwright suite on the three projects 700 passed, 54 skipped, 1 failed: `interaction.spec.ts` "without the preference the page does move", a timing race on the booking page's loading skeleton (3 of 5 alone under load), no code of P5 on that path.

Left for later (needs the server, P6): W8a with her name and "Ask on WhatsApp" (LINK_EXPIRED carries no slug), W8c "{name} cancelled this request" (a cancelled link is NOT_FOUND), W8b "received on 8 Dec at 9:30" (no answeredAt on the wire); W9 (previous answers filled in) needs a sealed prefill from the app (P8); W7f/W7g the client's PDF copy.


Resume from the first unticked line. Each line is one commit. D-rows: D217 was taken by L3 (multi-device), so P1's rows are D218 (More row, F1), D219 (one detail), D220 (send to WhatsApp), D221 (gallery), D222 (FilterMenu only where long); the other phases' numbers in section 4 shift by one too (take the next free number when you add them).

- [x] 0. Plan copied into this worktree with this list.
- [x] 1. IntelligenceButton: the `apple.intelligence` symbol beside the name, IntelligencePalette gradient, only when available.
- [x] 2. More row "Forms and consents" + subtitle (M1); F1 inline title, two create buttons + AI door, sections (health, forms, consents, drafts, archived collapsed), toolbar search, empty state F1e (`FormsLibrarySections`). The canvas's one-line section notes were dropped (SecondaryTextFitTests: a section subtitle must fit one line).
- [x] 3. Gallery (A20a): New form / New consent open it with Blank first; FilterMenu by profession; NewFormSheet removed.
- [x] 4. Detail (F6): Send as the main action, usage counts, Edit, See as the client sees it; the health detail (A19-detalhe) gets its usage line. "Fill in here" waits for P4 (no in-person mode yet).
- [x] 5. Send: from Forms "Who is it for?" picks the client and opens her chat at once; from the record no "To"/"Change" row; the sheet closes once her chat opened (F6-para, F8a).
- [x] 6. Record Documents (A23a): checked; Waiting / To see / Kept with the Kept FilterMenu already match (no change).
- [x] 7. Strings (forms-p1.json, 14 localizations drafted), D-rows, DESIGN.md, docs/flows, PROGRESS (copywriter + translator marks).
- [ ] 8. Unit tests + UI tests (FormsUITests, FormsCreateUITests, FormPageUITests, FormsSendUITests, FormSendUITests, FormTemplatesUITests, DocumentsKeptFilterUITests); fast + only; zero warnings.
  - Done: `scripts/test.sh fast` 5821/5823 passed (the one failure is `ClientRegistrationServiceTests/importTwoThousand`, a 60 s timing limit hit at 68 s under load; not touched here). UI run of the 10 classes: 33/39 passed. Fixed after it: `FormsUITests/testWithoutAPlanCreateOpensTheProSheet` (old template strip id) and `FormTemplatesUITests/testTheHealthRowOpensItsDetailWithSend` (needs `-uiInbox fixtures` to make the link). The other four failures look environmental (`FormSendUITests/testWithANumber…` crashed while the automation session took 3 min to start; two `FormsUITests` could not find `more.formsRow` at launch; one drag did not land) and must be re-run.
  - Left: re-run `scripts/test.sh only BelloHubUITests/FormsUITests BelloHubUITests/FormTemplatesUITests/testTheHealthRowOpensItsDetailWithSend BelloHubUITests/FormSendUITests/testWithANumberTheLinkOpensHerWhatsAppChat` (blocked on 2026-12-09 by w32-import's 6 h full UI run holding the xcodebuild lock), then `check-warnings.sh`.

Left for later phases or a follow-up: F8a multi-select ("O quê" with the health form and the service's consent ticked), consent templates (A20b) content, Versões and "Sugerido nos serviços" on F6 (P3/P8), "Preencher aqui" (P4).

## 1. Approved decisions

1. **More › "Formulários e consentimentos".** In More, the row uses the forms area icon with the subtitle "Perguntas e termos para o cliente".
   The same name is F1's title. It is an inline title, because the large title would wrap (German is the longest: "Formulare und Einwilligungen"). (M1, F1)
2. **F1 layout.**
   - Two half-width buttons, "Novo formulário" and "Novo consentimento", with the Apple Intelligence door full width below them.
   - Sections: Ficha de saúde, Formulários, Consentimentos, Rascunhos, Arquivados (collapsed at the end).
   - Search is a toolbar button that opens the native search field. There is no "···" button.
   - Empty state F1e. (F1, F1s, F1e)
3. **Creating opens the gallery directly.** Both buttons open the gallery (A20a) with "Em branco" first, then the models of her profession.
   The FilterMenu picks the profession. The "Em branco or model" chooser is gone. (A20a, A20c-filtro, A20b)
4. **One detail for every form and consent (F6).**
   - Enviar and Preencher aqui; usage counts; Editar; Versões (consents only); Sugerido nos serviços (consents); Ver como o cliente vê.
   - The ··· menu has Arquivar, Duplicar and Apagar. Apagar removes only the template: signed or answered documents stay on the record. (F6, A25)
5. **The health form opens the same kind of detail (A19-detalhe), with Enviar.**
   - Its setup becomes "Perguntas que você pede" (A19a, today's topic switches), with the help line "Ligue os assuntos que todo cliente novo responde."
   - There is no versions page for the health form: answers record their version internally. "Perguntar de novo a cada" stays. (A19-detalhe, A19a)
6. **Sending goes straight to WhatsApp.**
   - From F1/F6, Enviar asks "Para quem?" in the app's client picker (F6-para).
   - From a client's record, F8a shows only "O quê", with the health form and the service's suggested consent already ticked.
   - Both open that client's WhatsApp chat with the text ready, with SMS as the fallback. There is no "link ready" screen. (F6-para, F8a)
7. **Apple Intelligence path.**
   - The AI door opens a native Menu with Escanear, Fotos and Arquivos (F1-ia; the same door is in F7). Then the native scanner (A21a) and reading with progress (F3b).
   - **The review is the editor (F3c).**
     - At the top, "Tipo: Formulário ▾" is already set to the suggestion. The Pro labels sit in that menu (D197).
     - Each item shows the paper snippet it came from. Fields for the professional only are marked, and every unused line is listed as "Não usado".
     - The review ends with an "Adicionar" row that opens a Menu: Pergunta, Seção, Fotos, Arquivos, Assinatura.
   - Salvar leads to the detail (F6).
   - The `apple.intelligence` symbol shows only when the iPhone has Apple Intelligence; without it, the same steps run by rules.
   - Nothing leaves the iPhone. (F1-ia, A21a, F3b, F3c, F3c-tipo, F3c-mais, "O que o Apple Intelligence faz aqui" note)
8. **A consent read from paper (F5c).**
   - The wording is OCR text, kept verbatim and never rewritten by AI. Low-confidence words are highlighted, and signature, initials and date lines become switches.
   - AI only suggests the kind. The text hash (ConsentTextHash) is taken from the text she saves.
   - F5a offers "Escanear papel" and "De um arquivo". F5b is the attached-document mode, with initials on every page. (F5a, F5b, F5c)
9. **Consent editor rules.**
   - Name and signature are always asked. Selfie, the separate image-use tick and initials are her choices.
   - Saving a sent consent with other words makes a new version. She sees who signed which version first. (F5a, A24a, A24b, F15b)
10. **The signature always has its own screen and is never inside a scroll.**
    - **Web.** Landscape is the main layout (W7-assinar).
      - In portrait, a short hint shows a rotating-phone icon ("Vire o celular para ter mais espaço"). The icon stays still under Reduce Motion.
      - Turning the phone keeps the strokes, scaled. A website can suggest rotation but not force it.
    - **App.** The app turns the screen to landscape by itself for this screen only, and back after "Pronto" (F9e-assinar).
    - **The rest of the sequence.** "Pronto" goes straight to the front camera when a selfie is asked (W7-selfie, F9e-selfie). It comes back with both thumbnails, and each has its own "Refazer".
    - **Assinar.** It stays disabled until everything is done. A one-line hint says what is missing.
    - This applies to W5 (signature at the end of a form) too. (W7, W7-assinar, W7-assinar-retrato, W7-selfie, W7-feito, W5, F9e, F9e-assinar, F9e-selfie)
11. **In-person client mode.**
    - It opens directly, with no start screen, under the header "Para Ana · Devolver no fim". There are no tabs and no way back to the record.
    - The questions, photos and files use the same pieces as the web.
    - Face ID appears at Devolver. After 2 minutes idle the mode locks and keeps a draft. (F9b–F9f, F9h)
12. **Web, for any phone and any browser.**
    - **First page (W1).** It shows who sent it, how long it takes, the privacy line and the native language select, with the first question right below.
    - **Questions.** One question per page, with the part label (W2a, W2b).
    - **Photos and files.** They go through the browser's file input, which needs no permission (W3a, W3b, W4).
    - **Review before sending.** W6a shows only for forms with more than one part; W6b is the confirmation.
    - **Consent.** It is one page for reading and choosing (W7). The selfie camera is a sheet (W7d). After signing come W7f and the client's copy (W7g).
    - **Camera help by browser.**
      - W7e-1 to W7e-4 cover iPhone Safari, iPhone with another browser, Android, and unknown or desktop.
      - Every variant has "Tentar de novo" and "Usar o app da câmera" (a file input with `capture="user"`).
    - **Link states.** Expired (W8a), already answered (W8b), cancelled (W8c), offline draft (W8d). W9 is the health form with the previous answers filled in.
    - The page never assumes a device or a browser.
13. **Link statuses: 4 chips.**
    - Esperando, whose line reads "enviado ontem · aberto hoje 9:12 · 3 de 8"; Para revisar; Guardado ("Respondido or Assinado · aqui or por link"); Vencido, with Reenviar, which opens WhatsApp.
    - Cancelado leaves the list.
    - A chip shows only when it adds something: inside "Esperando" only Vencido has one, and inside "Guardados" none does.
    - The server records "opened". A link lasts 30 days, as today (FORM_LINK_DAYS; the canvas's 7 was not chosen by the owner), and "Lembrar" goes to "Para enviar" after 2 days. (A23a, A23b-filtro, A28, lifecycle table, W8a)
14. **Reviewing.**
    - Opening the answers (F16) marks them reviewed and clears the Alert. There is no "Marcar como revisado".
    - The push has generic text and opens F16 directly (A27). Alerts has a "Respostas para revisar" section (F12).
15. **Filters.** The app's FilterMenu is used only where a list can pass about 6 items: Guardados (A23a, above 5 documents of 2 kinds) and the gallery (A20a).
    There is none on F1, F12, A28 or "Esperando".
16. **Documents on the record.**
    - A23a has two parts, Esperando and Guardados.
    - F7 › Adicionar has the AI door and two blocks: "Enviar para o celular do cliente" and "Fazer agora no seu iPhone". The second opens client mode directly.
    - It also covers: a file (A22a); an allergy test with a 24, 48 or 72 h reminder (A22b); a signed paper (A21b); the details A23c to A23f; the PDF (F17).
17. **The booking page never asks for a signature.** This replaces D200 (W10a, W10c).
    Accepting a new client, or saving one in the app, suggests "Enviar ficha de saúde" (A30).
18. **Care moments.**
    - **Antes de começar (F13).** It shows the health form and the service's consent. There are no chips, and what is missing has its button.
    - **Depois da visita (F14).** Aftercare text, and follow-up photos in N days by link.
    - **Returning client.** The health form older than 6 months suggests an update, with the previous answers filled in (F15a, W9); a changed consent shows "Nova versão" (F15b).
    - **Service (F18).** "Sugerido" holds only a consent and an aftercare text. There is no suggested form.
19. **Empty, loading and error states.** These are F1e, A29a (skeleton, no spinner), A29b (sending queued offline, nothing lost) and A29c.
20. **The UI test hooks and the 44 pt targets stay as they are.** Every new element gets an accessibility id (`<screen>.<element>`) and VoiceOver labels.

## 2. Phases (in build order; each ships and tests on its own)

Size: S ≈ 1 agent-day, M ≈ 2–3, L ≈ 4–6. Each phase ends with `scripts/test.sh fast` + the listed UI classes (`only`), zero warnings,
DESIGN.md and the `docs/flows/` rows updated, the copy through the copywriter then the translator, and a commit before long test runs.

### P0. Bugs (S). Ship first, alone.
1. **The health row opens its detail.** `BelloHub/Screens/Forms/Rows/FormsHealthRow.swift` calls `route = .health` from
   `FormsLibraryList.swift:19` and `FormsLibraryContentView.swift:125`. In `Support/FormsRoute.swift` + `FormsHostPresenter.swift` (`.health` → `FormTemplatesView`):
   - Add a `.healthDetail` route to a new `Screens/Forms/Health/HealthFormDetailView.swift` (+ ViewModel) with Enviar, Preencher aqui, usage, and
     "Perguntas que você pede" → the existing `Screens/Health/FormTemplates/FormTemplatesView`.
   - Retitle that screen (`forms.health.title` → new key `formTemplates.askTitle`) and add the help line (`formTemplates.askHelp`).
   - P0 ships the detail with Enviar through the existing `Shared/FormLink/FormSendSheet`. P1 swaps that for the direct WhatsApp path.
2. **"Em branco" in Pedir assinatura opens the consent editor.**
   - The blank entry in the consent request (`Shared/FormLink/FormSendNewFormView.swift`, `FormSendFormList.swift`, key
     `formsNew.blank` / `formsStart.blank`) must present `Forms/Consent/ConsentEditorSheet`, not the form builder.
   - Check `Forms/Sheets/NewFormSheet.swift` and `Cards/FormsNewCard.swift` for the same mix-up.
3. **iCloud files are downloaded before they are read.** Today no file importer uses `NSFileCoordinator`.
   - Add one helper, `Managers/Documents/CoordinatedFileReading.swift` (behind a protocol), that coordinates the read and triggers the download (`startDownloadingUbiquitousItem`).
   - Use it in `Managers/Documents/FormTextReader.swift`, `SystemConsentDocumentReader.swift`, `Managers/Import/SystemImportFileReader.swift`,
     `Screens/Health/Sheets/PaperSourcePicker.swift`, `Screens/Forms/Import/FormImportContentView.swift` and `Screens/Clients/Import/ImportClientsViewModel.swift`.
   - Show a "Baixando do iCloud…" state.
- **Tests.**
  - Unit: `FormsHostTests` (route), a new `HealthFormDetailViewModelTests`, and `CoordinatedFileReadingTests` (fake coordinator).
  - UI: `FormTemplatesUITests`, `FormSendUITests`, `FormImportUITests`.
- **Risk.** Low. iCloud can't be faked in the simulator, so the iCloud check is in the owner session.

### P1. Organization (M).
- **Screens:** M1, F1, F1s, F1e, A20a, A20c-filtro, F6, F6-para, F8a, A23a (sections, chips stay until P6), A25, A19-detalhe, A19a.
- **App.**
  - `Screens/More/MoreView.swift` (row `more.row.forms` → new name + subtitle key `more.row.forms.subtitle`).
  - `Screens/Forms/FormsLibraryContentView.swift`, `FormsLibraryList.swift`, `FormsLibraryViewModel.swift`: sections, the two create buttons, the AI door slot, the inline title and the toolbar search.
  - The empty state: `Cards/FormsNewCard.swift`.
  - **Gallery.** `Sheets/NewFormSheet.swift` is replaced: the create buttons open the gallery with "Em branco" first.
    - Use `Components/FormTemplateStrip.swift`, `Sheets/FormTemplatePreviewSheet.swift` and `DesignSystem/Components/FilterMenu.swift` (profession only).
  - **Detail.** `Forms/Page/FormPageContentView.swift` / `FormPageViewModel.swift` become the F6 pattern (Enviar, Preencher aqui, usage, Versões for consents).
  - **Send.** The new `Shared/FormLink/FormSendClientPicker` reuses `Shared/ClientRecord/ClientPickerSheet.swift`.
    - The record flow `FormSendSheet` / `FormSendContentView` / `FormSendViewModel*` drops the "Para", "Trocar" and "Como" parts.
    - Sending goes through `Managers/Messaging/MessageService.swift` + `SystemMessageSender.swift` (direct WhatsApp, SMS fallback).
  - **Record.** The two parts of the documents list: `Screens/Clients/Profile/Documents/ClientDocumentsSection.swift`, `ClientProfileView+Documents.swift`.
- **Server:** none.
- **Strings (draft keys):** `more.row.forms` (new value), `more.row.forms.subtitle`, `forms.create.form`, `forms.create.consent`, `forms.gallery.blank`,
  `forms.detail.send`, `forms.detail.fillHere`, `forms.detail.usage.*`, `formSend.who.title` ("Para quem?").
- **Tests.**
  - Unit: `FormsLibraryViewModelTests` (sections, search), `FormPageViewModelTests`, `FormSendViewModel` tests (record context = what only), and snapshot tests for the F1 rows and F6 (`FormsSnapshotTests`).
  - UI: `FormsUITests`, `FormsCreateUITests`, `FormPageUITests`, `FormsSendUITests`, `ClientWhatsAppUITests`, `DocumentsKeptFilterUITests`.
- **Docs.** DESIGN.md (screen inventory, More row) and `docs/flows/clients.md` (forms rows).
- **Risk.** Medium. Many screens share `FormSend*`, so keep the record path and the forms path in one ViewModel with a context enum.

### P2. Apple Intelligence (L). Coordinate with `flow/form-import-fidelity`, which owns the reading and drafting of imports.
- **Screens:** F1-ia, A21a, F3b, F3c, F3c-tipo, F3c-mais, F5c (the scan-to-text side), symbol notes.
- **App.**
  - The menu on `DesignSystem/Components/IntelligenceButton.swift` (add `Image(systemName: "apple.intelligence")` with the IntelligencePalette gradient, shown only when the model is available) in F1 and in F7.
  - Import: `Screens/Forms/Import/FormImportView.swift`, `FormImportContentView.swift`, `FormImportViewModel.swift`, `FormImportReviewView.swift`, `FormImportHealthReviewView.swift`.
  - **Kind picker.** `FormImportKindView.swift` stops being a step and becomes the Tipo menu in the review, with the D197 Pro labels.
  - **"Adicionar".** The row at the end of the review reuses the builder's add menu (`Forms/Builder/FormBuilderAddTiles.swift` items as a Menu).
  - **Salvar** routes to the detail (P1).
  - Reading: `Managers/Documents/*` (`FormTextReader`, `VisionDocumentScanning`, `DocumentScannerSheet`, `AppleIntelligenceFormDraftModel`, `UnavailableFormDraftModel`, `WordDocumentRenderer`).
  - **F5c.** OCR only, the text goes into `Forms/Consent/ConsentEditorView`, low-confidence ranges are kept from Vision's confidence, signature, initials and date lines become switches, and the hash is taken from the saved text.
- **Server:** none.
- **Strings:** `formImport.kind.label` ("Tipo"), `formImport.add`, `formImport.unused` ("Não usado"), `consentScan.check` ("Confira o texto: foi lido do papel."), `ai.menu.scan/photos/files`.
- **Tests.**
  - Unit: `BelloHubTests/Screens/Forms/Import/*` (kind picker, unused lines kept, every line accounted for) and the F5c rules (`ConsentEditorRules`, verbatim text, highlight ranges) with `ScriptedFormTextReader`.
  - UI: `FormImportUITests` (scripted scanner and model).
- **Risk.** High. This touches the import branch's files: merge `flow/form-import-fidelity` first, or agree on file ownership before starting.

### P3. Consent editor (M).
- **Screens:** F5a, F5b, A24a, A24b, F15b.
- **App:** `Screens/Forms/Consent/ConsentEditorView.swift`, `ConsentEditorViewModel.swift`, `Support/ConsentEditorRules.swift`, `ConsentEditorSheet.swift`.
  - Text or attached document (`Managers/Documents/ConsentDocumentReading.swift`, `SystemConsentDocumentReader.swift`), initials per page, the separate image-use tick.
  - Versions and who signed which: `Models/Record/ConsentRecord.swift`, `ConsentSignature.swift`, `Models/Forms/PublicConsent.swift`, `Managers/Forms/FormVersionProviding.swift`.
- **Server/contract.** If the attached document and initials are new fields, update `firebase/functions/src/contracts/forms.ts` (published consent) and `limits.ts` (document bytes) together with `docs/plans/forms-link-contract.md`.
  - The sealed envelope carries the initials, the image-use tick and the text version: `Models/Inbox/ConsentSignaturePayload.swift` ↔ `web/src/routes/form/consent/types.ts`.
- **Strings:** `consentEditor.imageUse`, `consentEditor.initials`, `consentEditor.newVersion.*`, `consentVersions.whoSigned`.
- **Tests.**
  - Unit: `BelloHubTests/Screens/Forms/Consent/*` (new version only when sent text changes), the payload round-trip, and `firebase/functions/test/unit/formLinks.test.ts` and `web/test/unit/form-link.test.ts` for the contract.
  - UI: `ConsentByLinkUITests`.
- **Risk.** Medium. Contract changes must ship server first, then the page, then the app.

### P4. In-person client mode (L). Needs P3.
- **Screens:** F9b, F9c, F9d, F9e, F9e-assinar, F9e-selfie, F9f, F9h; the record entry F7 "Fazer agora" and F6 "Preencher aqui".
- **App.**
  - New `Screens/ClientMode/`: View, ViewModel, `Support/ClientModeRules.swift` for idle time (2 min, injected `now`), the draft, and Devolver.
  - The signature screen in `Screens/ClientMode/Signature/`, landscape-only through `Managers/Device/OrientationLock.swift` + `SupportFiles/AppDelegate.swift`.
  - The selfie sheet reuses the camera from the client photo flow.
  - Face ID at Devolver through `Managers/Lock/AppLockService.swift` / `LocalAuthenticationBiometrics.swift`.
  - Saving to the record through `MailboxService+Consents.swift` patterns (same `ConsentRecord`).
- **Server:** none. Everything stays on the iPhone vault.
- **Strings:** `clientMode.header` ("Para {name} · Devolver no fim"), `clientMode.return`, `clientMode.locked`, `signature.title`, `signature.clear`, `signature.done`, `signature.typeName`, `selfie.now`, `sign.missing.*`.
- **Tests.**
  - Unit: `ClientModeRulesTests` (idle lock, missing items, Assinar enabled).
  - UI: a new `ClientModeUITests` (`-uiTesting` hook that fakes biometrics and orientation), `TreatmentFlowUITests` (Assinar aqui from F13).
- **Risk.** Medium–high: orientation and Face ID differ on device, so this is in the owner session.

### P5. Web (L). Can run in parallel with P1.
- **Screens:** W1, W2a, W2b, W3a, W3b, W4, W5, W6a, W6b, W7, W7-assinar, W7-assinar-retrato, W7-selfie, W7-feito, W7d, W7e-1..4, W7f, W7g, W8a–W8d, W9.
- **Web.**
  - `web/src/routes/form/FormLinkPage.tsx`, `CustomFormPage.tsx`, `IntakePage.tsx` (first page merged, native language `<select>`), `QuestionCard.tsx`, `useStepFocus.ts`.
  - Photos and files: `requests/PhotoStep.tsx`, `FileStep.tsx`, `uploadQueue.ts` (file input, no permission).
  - Consent: `consent/ConsentLinkPage.tsx`, `ConsentPage.tsx` (one page), `SignaturePad.tsx` (own screen, landscape layout, scaled strokes on rotation), `signature.ts`, `signatureImage.ts`, `SelfieCamera.tsx`.
  - Camera help: `device.ts` (per-browser steps from the user agent and platform, a generic line when unknown), `PhoneHandoff.tsx` (QR).
  - Link states: `LinkStates.tsx`, `LinkEnded.tsx`.
  - Strings in `web/src/i18n/*.json` (all 14).
- **Server:** none beyond P6. Links last 30 days (P6 kept `FORM_LINK_DAYS`); any expiry text says 30, never 7.
- **Tests.**
  - Unit: `web/test/unit/form-link.test.ts`, `form-requests.test.ts`, and a new `device.test.ts` (user-agent table → steps).
  - E2E: `form-link.spec.ts`, `form-requests.spec.ts`, `photo.spec.ts`, `rtl.spec.ts`, `languages.spec.ts`, and a new `consent-sign.spec.ts` (portrait hint, rotation keeps strokes, Assinar disabled until done, Android viewport).
- **Risk.** Medium. Test on a real Android and on Chrome for iPhone (owner session).

### P6. Statuses and Alerts (M). Needs P1.
- **Screens:** A23a chips, A28, F12, F16, A27, lifecycle table, W8a.
- **App.**
  - Chips: `Models/Forms/FormReviewRules.swift`, `Models/Messages/MessageDeliveryState.swift`, `Screens/Clients/Profile/Documents/ClientDocumentRow.swift`, `Shared/FormLink/FormLinkStatusView.swift`, `Screens/More/Support/StatusChip.swift` (or a shared chip).
  - Opening marks reviewed: `Forms/Review/FormResponseReviewViewModel.swift`, `Models/Forms/FormResponse.swift`.
  - Alerts: `Screens/Alerts/AlertsContentView.swift` + a "Respostas para revisar" section.
  - Reminders: `Managers/SendQueue/SendQueueService.swift`, `Screens/SendQueue/*`.
  - Push: `Managers/Push/NotificationTapService.swift` opens F16.
- **Server.**
  - `firebase/functions/src/public/getFormLinkContext.ts` records "opened" (`lib/formLinks.ts`, `lib/docs.ts`).
  - The app reads it through `getFormLinkOpens` in `contracts/owner.ts` (an owner call, not `contracts/forms.ts`).
  - `config/limits.ts` `FORM_LINK_DAYS` stays 30, and so do the purge days: the canvas's "O link vale 7 dias" was never the owner's decision (corrected 2026-12-09).
  - `owner/cancelFormLink.ts` is unchanged.
- **Strings:** `linkStatus.waiting`, `linkStatus.toReview`, `linkStatus.kept`, `linkStatus.expired`, `linkStatus.line` ("enviado {sent} · aberto {opened} · {done} de {total}").
- **Tests.**
  - Unit: `FormReviewRules` and status mapping tests, and `firebase/functions/test/unit/formLinks.test.ts` (opened).
  - UI: `FormsReviewUITests`, `FormAnswerReviewUITests`, `MailboxAlertsUITests`, `SendQueueUITests`.
- **Risk.** Medium. The server deploy goes first; the app must accept links without "opened".

### P7. Booking page (S–M). Done 2026-12-09 (flow/forms-p7): D235, D236 (home-visit address, added to P7), D237.
- **Screens:** W10a (removed step), W10c, A30.
- **Web:** `web/src/routes/form/consent/BookingConsentStep.tsx` (remove), `IntakePage.tsx`, `web/src/routes/booking/ConfirmedStep.tsx`.
- **App.**
  - `Managers/Booking/VaultPublishingSource.swift`, `Models/Booking/Publishing/PublishPayloads.swift`, `PublishInputs.swift`: stop publishing the booking consent.
  - The accept flow suggests "Enviar ficha de saúde": `Screens/Alerts/Rows/BookingRequestAlertRow.swift` and the client save in `Screens/Clients/Form/*`.
- **Server:** `publishPortal`/`publishProfile` contract field removal in `contracts/owner.ts`. Old pages ignore the missing field (no users yet: no back-compat needed).
- **Tests.**
  - Web: `booking.spec.ts`, `sealed.spec.ts`.
  - App: `BookingStatusUITests`, `BookingPageReviewUITests`.
  - Unit: publish payload tests.
- **Risk.** Low.

### P8. Care moments (M). Needs P1 + P6. Built 2026-12-10 (flow/forms-p8): D246 to D249, see "P8 progress".
- **Screens:** F13, F14, F15a, F15b, F18, F17.
- **App.**
  - `Screens/Treatment/TreatmentFlowViewModel+BeforeVisit.swift` (F13 without chips), `TreatmentFlowViewModel+Closing.swift` / `+FollowUp.swift` (F14).
  - The returning client: `Screens/Health/ClientHealthViewModel.swift`, `Support/ClientHealthStart.swift`.
  - The service "Sugerido" (consent and aftercare only): `Screens/Services/*` and `Managers/Forms/FormsService.swift`.
  - The PDF: `Managers/Print/*`.
- **Server:** none.
- **Strings:** `beforeVisit.*`, `afterVisit.aftercare`, `afterVisit.followUpPhotos`, `service.suggested.consent`, `service.suggested.aftercare`, `health.update.suggest`.
- **Tests.**
  - Unit: `TreatmentFlowViewModel` before-visit and closing tests, and the health update rule (more than 6 months, injected `now`).
  - UI: `BeforeVisitUITests`, `TreatmentFlowUITests`, `HealthUITests`.
- **Risk.** Low–medium.

## 3. Estimates, parallel runs, owner session

| Phase | Size | Can run with |
|---|---|---|
| P0 Bugs | S | alone, first |
| P1 Organization | M | P5 |
| P5 Web | L | P1 |
| P2 Apple Intelligence | L | P3 (after flow/form-import-fidelity merges) |
| P3 Consent editor | M | P2 |
| P4 Client mode | L | P6 |
| P6 Statuses and Alerts | M | P4 |
| P7 Booking page | S–M | P8 |
| P8 Care moments | M | P7 |

Waves (max 2 agents): P0 → (P1 ∥ P5) → (P2 ∥ P3) → (P4 ∥ P6) → (P7 ∥ P8). Total ≈ 25–35 agent-days; run `full` at each wave end and `audit` once at the end.

**Owner session (one, booked, after P6; about 45 min).** On his iPhone and on one Android phone:
1. A PDF from iCloud Drive, not downloaded, imports (P0).
2. Scan a real paper form and a real consent: review, Tipo, Não usado, Salvar (P2).
3. "Preencher aqui": the screen turns sideways for the signature, the selfie follows, Face ID at Devolver, the idle lock (P4).
4. Enviar opens his WhatsApp chat with the text ready (P1).
5. As a client, on an Android with Chrome and on an iPhone with Chrome:
   - Open a link and send a photo with the file input.
   - Deny the camera and follow the help.
   - Sign in portrait and in landscape (P5).
6. "Aberto" shows on the link line; open the answers and see the Alert clear (P6).

## 4. D-rows to add (next free number: D217; D216 and below are taken on other branches)

| D | Decision | Artboards |
|---|---|---|
| D217 | More row and F1 title are "Formulários e consentimentos" (inline title); F1 = two create buttons + one AI door + sections; search is a toolbar button | M1, F1, F1s |
| D218 | Every form and consent, the health form included, opens one detail with Enviar and Preencher aqui | F6, A19-detalhe |
| D219 | Sending opens the client's WhatsApp with the text ready; from Forms it asks "Para quem?"; from the record only "O quê" | F6-para, F8a |
| D220 | Creating opens the gallery with "Em branco" first; no separate chooser | A20a |
| D221 | Apple Intelligence path: native menu; the review is the editor (Tipo picker, "Não usado", "Adicionar"); Salvar → detail | F1-ia, F3c, F3c-tipo, F3c-mais |
| D222 | A consent from paper is OCR text, verbatim, with low-confidence highlights; AI only suggests the kind | F5c |
| (built) | P4 took D240 (client mode), D241 (landscape signature), D242 (Fill in here follows Send's plan rule), D243 (Sign here in the visit) in docs/02-DECISIONS.md | F9b–F9h |
| D223 | The signature always has its own screen, landscape first (web suggests, app turns), selfie right after; Assinar disabled with a hint | W7-assinar, F9e-assinar |
| D224 | In-person client mode opens directly; Face ID at Devolver; 2-minute idle lock keeps a draft | F9b, F9f, F9h |
| D225 | Four link statuses (Esperando, Para revisar, Guardado, Vencido); "opened" recorded by the server; links last 30 days (unchanged); Lembrar after 2 days | A23a, A28 |
| D226 | Opening the answers marks them reviewed; the push opens the review | F16, A27 |
| D227 | The health form has no visible versions; versions are for consents only | A19a, A24a |
| D235 | The booking page never asks for a signature (replaces D200; planned here as D228, a number P3 took) | W10c |
| D236 | A home visit's address is asked on the page and sent sealed (`address`); Open in Maps on the visit | Bk-2, Bk-8, Cl-9 |
| D237 | A new client gets "Send health form" as the next step, after an accept and after a save | A30 |
| D229 | A service suggests a consent and an aftercare text only | F18 |
| D230 | The client page never assumes a phone or browser: per-browser camera help, the file input fallback, first page merged, W6a only with parts, consent on one page | W1, W7, W7e-1..4 |
| D231 | FilterMenu only where a list can pass ~6 items (Guardados, gallery) | A23a, A20a |
