# Final canvas check: the shipped app vs the approved canvases (2026-12-13)

Worktree `.claude/worktrees/w76-capture`, branch `qa/final-capture`, from main at 4d7afa9c7 (W2 to W8 merged).
Rule: the last approved canvas is the base; each screen is compared with its board, picture by picture
(docs/plans/design-language.md). Copy wording is not compared (the copywriter owns it); words that are missing or
name the wrong thing are.

Why now: the W7 cleanup and the W8 audit changed shared components after each track had compared its own screens:
`LabelValueLayout` stacked placement, `AddMenu` fillsTarget, `Text(spoken:)` labels, `InlineChoiceList` in place of
`ChoiceCard`, and "Save" in the corner of Edit client and the incident editor.

## RESUME HERE (2026-12-14 closing, CET)

**Closing note (2026-12-14, after the restart).** Every "committed … re-capture pending" row was compared with its
board on the pt-BR dark re-capture (`build/final-capture/recap/ptBR-dark/{app,forms}`, `recap/services`): 26 verified,
2 reopened and fixed (FD-06: Allergies as a row, 502a18aa5, test 6619514dc; FD-11: one save word in the corner on the
client mist, fb0c8ef77, re-shot), FD-19 split (count verified, tile color an owner decision, see the row). New row
FD-68 (low). Other commits of this pass: 75008a69c (About a client row title, snapshot), 5aa06461a (consent.subtitle
out of the bar), 03d1b623f (About you live WhatsApp test, FD-05), f303f7f7c and f39a08a34 (Home and Appointments UI
helpers: no isHittable question to a row below the window; at night Home is long enough to put To do there),
5153a088d, a1e1c54bb, 4de98a091 (audit fixes below), 312a23082 (check-warnings: the Your link sheet's
"Change your booking address?" opens from the address field, not the ScrollView; PublishUITests
testChangingTheAddressWhileOnlineWarnsFirst passed after it).

Runs, all `--parallel 1` on the 2026-12-14 build:
- Fast (`build/results/test-Fast-20261214-003003.xcresult`): 6,083 tests, 6 failed: AboutClientSnapshot (fixed in
  75008a69c, passed since) and five DeviceApprovalServiceTests that waited past their time under the full load; this
  branch does not touch them and all pass alone (fix run below).
- Shot classes (`build/results/test-Full-20261214-005453.xcresult`): 14 passed, 0 failed.
- The batch-1 failures named under "Earlier state" (HealthUITests, FormTemplatesUITests, the RecordUITests export) all
  passed in the next run, which held those whole classes.
- Batch-2 UI classes plus the fix tests (`build/results/test-Full-20261214-033122.xcresult`): 89 passed, 3 failed,
  all three in HomeUITests, an iOS 27 runtime error on isHittable for a row below the screen; after f303f7f7c and
  f39a08a34 HomeUITests passed 9 of 9
  (`build/results/test-Full-20261214-043813.xcresult`). The consent sheet re-shot (A21b) after 5aa06461a:
  `test-Full-20261214-042222.xcresult`.
- The six audit methods (`--no-build`, `build/results/test-Audit-20261214-044300.xcresult`): 1 passed, 5 failed, all
  from this pass's own changes, each fixed in its own commit: the address row read " · " (5153a088d, Text(spoken:)); the
  Arabic QR caption read the isolate marks (a1e1c54bb, Text(spoken:)); the availability walk left "Discard your
  changes?" up after Cancel (4de98a091). Re-run of the five (`build/results/test-Audit-20261214-050128.xcresult`):
  5 passed. SheetSurfaceAuditUITests passed the first time.
- At 312a23082: `scripts/check-warnings.sh` zero warnings (simulator, device, Release, test targets); Fast
  (`build/results/test-Fast-20261214-054415.xcresult`) 6,082 passed, 0 failed, 1 expected failure.
- Run 2 (English, light) was cut for time. Step 5's `scripts/clean-worktrees.sh` was not run (the lead's instruction for
  this pass); the simulator clones and `build/final-capture/fail-attach` were cleaned.

Copy decided (copywriter, 2026-12-14, branch copy/final-capture): FD-09 day-off title "Folga ou férias" (8bc039c94);
FD-11 correction title "Correção" (796b49699); FD-07 severity "Forte" (2c6fd2ccf); kept, with the reason in each row:
FD-01 "Os clientes veem" (LANG-01), FD-27/FD-59 "Colocar valores" (the board's own copy note), FD-57 "Ajustar o que anotar"
(the link changes every client's record). Owner: FD-19 tile colors (K15 vs D158).

### Earlier state (2026-12-14 00:20 CET, stopped for a Mac restart)

**Committed** on `qa/final-capture`: batch 1 (27a699dc9 to 21c88f589, the defect list's "committed" rows), and batch 2,
one commit per item: H1 5c89ba336, SO7 8fd2bb811, SO1 b6cd40019, B6/B7 3b9b25c0f, B9 76ec40b20. Follow-ups:
53de9da2c (line length), 825b3e00c (en-GB "holiday", Ready's intro as a ScreenIntro), 4c060ed68 (a new consent
saves as it opens; the A19 test picks the first client), and this list.

**Verified so far:**
- Batch-1 UI check (`build/results/test-Full-20261213-210443.xcresult`, the batch-1 build): 121 passed, 3 failed,
  5 skipped. Two failures were fixed in 4c060ed68 but not re-run: HealthUITests.testNoteAConsentThenEditItToNotSigned
  and FormTemplatesUITests.testTheHealthDetailPreviewsAndFillsInHere. The third,
  RecordUITests.testExportBuildsAClientCopyWithoutPrivateNotes, looks like a tap during the menu's opening animation
  (the screenshot shows the menu open with Export there); no batch change touches export. Re-run it. The Audit phase
  of that run (ClientFlowsTourUITests, BoardsRecordsUITests, 12 tests) was stopped after 16 min with none finished.
- check-strings --final passes at 825b3e00c.
- Fast at 4c060ed68 (`build/results/test-Fast-20261213-213056.xcresult`, on the thrashing Mac): 4387 passed,
  2 failed, both timing: StoreKitSubscriptionProviderTests/offersListBothPeriods (over the 1 min allowance) and
  ClientListBuilderTests/twoThousandClientsStayFast (4.17 s against 3 s). Xcode also killed one test process past its
  time allowance, so about 1,700 of the 6,083 tests did not run. The new tests passed: AboutClientRow (SO1 grouping),
  ShareLinkViewModel (resetDraft), WorkplaceViewModel (addressDetail).
- Not verified: no batch-2 UI test and no re-capture has run. Every batch-2 row says "re-capture pending".

**Still to run, in order** (from the worktree root; one xcodebuild at a time):

1. The batch-2 UI classes, the pt-BR dark re-capture of the walks behind every committed fix, and six audit methods,
   in one run:
```
RC=$PWD/build/final-capture/recap; mkdir -p $RC/ptBR-dark/app $RC/ptBR-dark/forms $RC/services $RC/review
TEST_RUNNER_PROTOTYPE_DIR=$RC/ptBR-dark/app TEST_RUNNER_PROTOTYPE_LOCALE=pt-BR TEST_RUNNER_PROTOTYPE_THEME=dark \
TEST_RUNNER_FORMS_SHOTS_DIR=$RC/ptBR-dark/forms TEST_RUNNER_FORMS_SHOTS_LOCALE=pt-BR TEST_RUNNER_FORMS_SHOTS_THEME=dark \
TEST_RUNNER_FORMS_SHOTS_VARIANTS=default TEST_RUNNER_SHOTS_DIR=$RC/services TEST_RUNNER_SHOTS_LOCALES=pt-BR,en \
TEST_RUNNER_SCREENSHOT_DIR=$RC/review TEST_RUNNER_SCREENSHOT_LOCALES=en TEST_RUNNER_AUDIT_WALKS=workplace \
TEST_RUNNER_BELLO_A11Y=1 TEST_RUNNER_SHEET_ONLY=break-editor,day-off-editor,consent,ready-link \
scripts/test.sh only \
  BelloHubUITests/HomeUITests \
  BelloHubUITests/BookingSetupUITests \
  BelloHubUITests/PublishUITests \
  BelloHubUITests/OnboardingUITests \
  BelloHubUITests/AvailabilityUITests \
  BelloHubUITests/TreatmentPlanUITests \
  BelloHubUITests/ClientAboutUITests \
  BelloHubUITests/ClientRecordUITests \
  BelloHubUITests/HealthUITests \
  BelloHubUITests/FormTemplatesUITests \
  BelloHubUITests/FormPageUITests \
  BelloHubUITests/DeleteSwipeColorUITests \
  BelloHubUITests/RecordUITests/testExportBuildsAClientCopyWithoutPrivateNotes \
  BelloHubUITests/BookingPageReviewUITests \
  BelloHubUITests/PrototypeShotsUITests/testCanvasBookingPage \
  BelloHubUITests/PrototypeShotsSecondUITests/testCanvasMoreSettings \
  BelloHubUITests/PrototypeShotsUITests/testCanvasRecord \
  BelloHubUITests/PrototypeShotsSecondUITests/testCanvasVisit \
  BelloHubUITests/PrototypeShotsUITests/testTrackC1Boards \
  BelloHubUITests/PrototypeShotsSecondUITests/testTrackBBoards \
  BelloHubUITests/PrototypeShotsUITests/testCanvasEntryAndAccount \
  BelloHubUITests/PrototypeShotsSecondUITests/testCanvasClients \
  BelloHubUITests/PrototypeShotsUITests/testDevicesBoards \
  BelloHubUITests/PrototypeShotsSecondUITests/testW5Closing \
  BelloHubUITests/FormsShotsUITests/testPaper \
  BelloHubUITests/FormsShotsUITests/testLibrary \
  BelloHubUITests/FormsShotsUITests/testRecordDocuments \
  BelloHubUITests/ServicesShotsUITests/testBookingShots \
  BelloHubUITests/BookingSetupAuditUITests/testBookingPageAtDefaultSize \
  BelloHubUITests/BookingSetupAuditUITests/testPublishStatesAtDefaultSize \
  BelloHubUITests/BookingSetupAuditUITests/testPublishFailureAtDefaultSize \
  BelloHubUITests/BookingSetupAuditUITests/testAvailabilityAtDefaultSize \
  BelloHubUITests/AccessibilityAuditUITests/testDefaultSize \
  BelloHubUITests/SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge \
  --parallel 2
```
2. Compare `build/final-capture/recap/ptBR-dark/{app,forms}` and `recap/services` with the boards
   (`build/final-capture/boards/`). For each "committed … re-capture pending" row, set "verified" or reopen it. Check
   that "consent.subtitle" is not cut in the consent sheet's bar (if it is, move it into the content as on ReadyLinkSheet).
3. Only if there is time: Run 2 (English, light), limited to the walks with boards drawn in English light
   (MR-M2, M2b, M7, BB18, CV-TP5, NA12). Same command with `--no-build`, `TEST_RUNNER_PROTOTYPE_DIR=$PWD/build/final-capture/en-light/app`,
   `TEST_RUNNER_PROTOTYPE_LOCALE=en`, `TEST_RUNNER_PROTOTYPE_THEME=light`, ids
   `BelloHubUITests/PrototypeShotsUITests/testCanvasMoreSettings BelloHubUITests/PrototypeShotsSecondUITests/testW5Closing
   BelloHubUITests/PrototypeShotsUITests/testCanvasBookingPage BelloHubUITests/PrototypeShotsSecondUITests/testCanvasRecord
   BelloHubUITests/PrototypeShotsUITests/testCanvasAppointments`. The lead's call: cut Run 2 before the pt-BR re-capture.
4. `scripts/test.sh fast`, then `scripts/check-warnings.sh`.
5. Cleanup: `scripts/clean-worktrees.sh`; `xcrun simctl --set testing delete all` if clones remain; delete
   `build/final-capture/fail-attach`.

## Canvases

| Canvas | Source | Boards | In scope (no "hoje", no pointer, no "sai") |
|---|---|---|---|
| More | `design/prototype/mais-2026-12` (docs/plans/more-canvas-2026-12.md) | 135 | 111 |
| Client and visit | `design/prototype/cliente-atendimento-2026-12` (docs/plans/client-visit-canvas-2026-12.md) | 138 | 98 |
| Services editor | `design/prototype/servicos-editor-2026-12` (docs/plans/services-editor-canvas-2026-12.md) | 55 | 48 |
| Devices and keys (MD step 6) | `aparelhos-chaves-2026-12`, branch `design/multi-device-keys-canvas` | 23 | 23 |
| Forms and flows | `formularios-fluxos-2026-12`, branch `design/forms-flows-canvas` (docs/plans/forms-flows-build-2026-12.md) | 105 | 104 |

Out of this pass by nature: the client's web pages other than the forms link (the forms W* boards were shot with
`web/test/e2e/forms-capture.spec.ts` in WebKit, `WEB_SHOTS_DIR=build/final-capture/web-forms`; CV-LK*, MR-O6, MR-O7, CV-NT13, services W1 to W5), the push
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

Counts: 14 high, 15 medium, 39 low.

| # | Board | Screen | What differs | Severity | File | Status |
|---|---|---|---|---|---|---|
| FD-01 | MR-B5 | Pause bookings sheet | "Pausar" is a big button at the bottom, against D271 ("the pause sheet says Pause in the corner"); the return date is a switch "Escolher uma data de volta", against D274 (the canvas: a checked list "Volta em": Ainda não sei / Escolher uma data, then a Data row) and the live line reads "Os clientes veem" where the canvas has "A cliente lê" | high | BelloHub/Screens/BookingSettings/Sheets/PauseSheet.swift | committed 6c54f7a9c; **verified** 2026-12-14: Pausar in the corner, "Volta em" a checked list with Ainda não sei / Escolher uma data, the live line under it (MA-07). "Os clientes veem" vs the board's "A cliente lê" is copy; Copy decided 2026-12-14 (copywriter): keep "Os clientes veem" / "Clients see" (bookingSettings.live.quote). The board's "A cliente lê" puts the client in the feminine, which LANG-01 (docs/07 §4.3) rules out, and every live line in the app (buffer, link, WhatsApp, services) opens with the same words; the meaning is the board's. Closed |
| FD-02 | MR-B9 | Where you see clients | "Salvar endereço"/"Salvo" is a big button at the bottom; D271 puts "Salvar" in the corner, dimmed until a change, with Back turning into Cancel. The address is four inline fields under a search field (canvas: one address row that opens the native search, plus "Como chegar") | high | BelloHub/Screens/BookingSettings/Workplace/WorkplaceView.swift | committed 27a699dc9 (corner Save, mist), 76ec40b20 (one address row with the system search, How to get there in the card); **verified** 2026-12-14: Salvar in the corner dimmed until a change and ✕ after one, the three ways a checked list, one address row with the system search and "Como chegar" in its card (MA-16, MA-17). New FD-68 for the "Como chegar" alignment |
| FD-03 | MR-O5, MR-B7 | Your link sheet (setup Ready and Share your link) | The sheet ends in a big "Usar este link" button under an X, with no availability check and no live line; the canvas (the same sheet as B7) has Cancel and "Salvar" in the corner, "Disponível" under the field and "A cliente abre: bellohub.app/…" | high | BelloHub/Screens/Onboarding/…/ReadyLinkSheet.swift, Shared/BookingLink/LinkAddressField | committed dd8920201; **verified** 2026-12-14: the Ready link sheet is the shared sheet: Salvar in the corner, the live line "Os clientes abrem: …" (EN-15) |
| FD-04 | MR-O3, MR-BB3 | Readiness checklist (setup Ready and Booking page) | No "Seu nome" row (canvas: "Seu nome · Maria Silva" with its check, "hoje sem linha") | high | BelloHub/Screens/Shared/Readiness/ (ReadinessChecklist) | committed 5e0309cb7; **verified** 2026-12-14: "Seu nome · Maria Silva" with its check in the readiness list (EN-14, long/MA-08/1) |
| FD-05 | MR-O4 | Setup, About you | Under the WhatsApp field a static "Aparece na sua página para os clientes." where the canvas has the live line of B10 ("A cliente vê: um botão "Falar no WhatsApp" com (11) 98765-4321"), which the booking page's WhatsApp row already shows | high | BelloHub/Screens/Onboarding/Steps/ About step; Cards/WhatsAppPartRow.swift has the line | committed ca9a97be3; **verified** 2026-12-14: with no name, About you keeps the static note (EN-05); new test testAboutYouShowsTheWhatsAppButtonClientsSee (03d1b623f) types a name and finds the live WhatsApp button with her name and number (passed) |
| FD-06 | CV-CL2 | New client | No "Salvar" in the corner: a big "Salvar" plus "Salvar e agendar" at the bottom (canvas and D271: Save in the corner, dimmed until she types; only "Salvar e agendar" stays at the bottom, and only from the Clients tab). Same sheet from New appointment (AD-35) shows the big "Salvar". Allergies are an inline "+ Nova opção" (canvas: an "Alergias · Látex" row next to Etiquetas) | high | BelloHub/Screens/Clients/NewClient/ (NewClientView) | committed 33f2f20cb; **reopened and fixed** 2026-12-14: Save in the corner and the bottom "Salvar e agendar" verified (CL-07, CL-08), but Allergies was still the inline "+ Nova opção" list; now an "Alergias" row that opens the checked list (502a18aa5), test 6619514dc (passed) |
| FD-07 | CV-DP3 | Register a reaction (new) | The new-reaction sheet saved with a big "Salvar na ficha" at the bottom; the canvas and D271 put "Salvar" in the corner. The live line "Aparece em: Histórico e no atendimento de 12 nov." was missing. (Severity stays a checked list, as the caption says; "Grave" vs "Forte" goes to the copywriter.) | high | BelloHub/Screens/ClientRecord/Incident/ (IncidentSheet) | committed 9344bb474; **verified** 2026-12-14: Salvar in the corner on the client mist, the live line "Aparece em: Histórico." (no visit linked in the walk) (FC-26, long/FC-26/3); Copy decided 2026-12-14 (copywriter), 2c6fd2ccf: incident.severity.severe pt-BR/pt-PT "Forte" (was "Grave"), es/es-MX "Fuerte", it/fr "Forte", de "Stark", hi "तेज़" (ca65cd0a5): her own rating, not a clinical grade; en keeps "Severe" |
| FD-08 | MR-H1 | Availability | Two "+ Adicionar" links inside the Pausas and Folgas e férias sections; D272 and the canvas put one "Adicionar" in the corner with a native menu (Nova pausa / Folga ou férias). Empty sections still show ("Sem pausas…", "Nenhuma folga programada"; canvas: no Pausas section when there are none). The buffer has a description where the canvas has the live line "A cliente vê: 15 min livres depois de cada atendimento". Plain black ground where the board says "Na névoa" | high | BelloHub/Screens/Availability/AvailabilityContentView.swift | committed 0566d03ae (mist), 5c89ba336 (one Add menu, buffer live line); **verified** 2026-12-14: one "Adicionar" in the corner, no empty Pausas section, the live line under the buffer, on the mist (MA-30) |
| FD-09 | MR-H2, MR-H3, MR-H4 | Availability sheets (day, new break, day off) | Each sheet saves with a big bottom button ("Salvar horários", "Salvar pausa", "Salvar"); D271 and the canvas put "Salvar" in the corner ("era Salvar horários embaixo"). The day-off sheet is titled "Adicionar folgas" (canvas "Folga ou férias") | high | BelloHub/Screens/Availability/Sheets/DayHoursSheet.swift, BreakSheet.swift, DayOffSheet.swift | committed 6b461ba73; **verified** 2026-12-14: Save in the corner on the day, new break and day-off sheets (MA-32, MA-33, MA-34). The day-off title "Adicionar folgas" vs the board's "Folga ou férias" is pending copy; Copy decided 2026-12-14 (copywriter), 8bc039c94: availability.dayOffSheet.addTitle "Folga ou férias" / "Day off or vacation" (en-GB "Day off or holiday"), the board and its Add menu item |
| FD-10 | CV-SO1, MR-O10 | Record › About | One card "Bom lembrar" holds everything with chip values; the canvas and copy-client-visit (line 19: "the two groups of MR-O10") have "Importante saber" (allergies in red, sensitivities, the note) and then "O que lembrar" (preferences, skin type, her fields), each a row with a chevron that opens its sheet | high | BelloHub/Screens/Clients/Profile/ (About / knowledge section) | committed b6cd40019 (Important to know / What to remember, rows with chevron); **verified** 2026-12-14: "Importante saber" (Alergias in red, Sensibilidades, Observação) then "O que lembrar", each a row with a chevron, "+ Adicionar" in the first title's corner (FC-77, FC-79). The seeded skin field shows under Importante saber because her template marks it important |
| FD-11 | CV-DP5, CV-NT10 | Add correction and Visit day sheets | Big "Salvar correção" / "Salvar dia do atendimento" at the bottom on a plain ground; the canvas: "Salvar" in the corner, on the mist ("hoje botão embaixo, fundo liso"), D271 | high | BelloHub/Screens/ClientRecord/ correction and visit-day sheets | committed ead8e914d; **reopened and fixed** 2026-12-14 in fb0c8ef77: the corner read "Salvar correção" and cut the title to "Adicionar correç…", on the plain page (FC-24). Now "Salvar" (dimmed until a field and a reason are set), the whole title, on the client mist; the visit-day sheet too. Re-shot FC-24/FC-25 at fb0c8ef77: verified; Copy decided 2026-12-14 (copywriter), 796b49699: recordHistory.correction.title "Correção" / "Correction", the board; the opening button keeps "Adicionar correção" |
| FD-12 | CV-SO7 | Treatment plan editor | "Salvar plano" big at the bottom (canvas and D271: "Salvar" in the corner, "era embaixo"); the plan page books with a big "Agendar sessão 1" at the bottom where the canvas has "Agendar sessão 4" as an action inside the sessions' dot line (D163) | high | BelloHub/Screens/ClientRecord/SessionPlan/ | committed da5e70b52 (corner Save), 8fd2bb811 (dot line, Book session under the bookable step); **verified** 2026-12-14: Salvar in the corner of the plan editor and the plan page, dimmed until a change, on the mist; "Agendar sessão 1" is an action inside the dot line (FC-32, FC-33) |
| FD-13 | CV-DO4 | Client › Documents (error) | The Documents tab's load error reads "Não foi possível carregar as informações de saúde. Tente de novo." (health information) on a list of documents | high | BelloHub/Screens/Clients/Profile/Documents/ | committed 8b0a09374; **verified** 2026-12-14: "Não foi possível carregar os documentos. Tente de novo." (CV-DO4) |
| FD-14 | A21b (forms) | Signed paper: keep | The sheet saves with a big "Salvar" at the bottom (canvas and D271: "Guardar"/Save in the corner, dimmed until ready); the other kept-document sheets (A22a file, A22b patch test) already have it in the corner | high | BelloHub/Screens/Clients/Profile/Documents/ (signed paper sheet) | committed b452d9b5b; **verified** 2026-12-14: Save in the corner; "consent.subtitle" was cut in the bar, moved into the content as a ScreenIntro (5aa06461a), re-shot at fb0c8ef77: the title whole in the bar, the subtitle one line (A21b-default); SecondaryTextFitTests passes with the key added |
| FD-15 | MR-B6, MR-B7 | Share your link | The link field, "Salvar link"/"Salvo" and "Entrar no ar" still sit inside the page (a third Save on a screen that saves itself); the canvas has a "Seu link" row that opens the "Seu link" sheet with Save in the corner. Compartilhar and Copiar link are stacked full width (canvas: side by side under the QR); "Onde colocar" texts end in a big Copiar button (canvas: one row each with a trailing Copiar) | medium | BelloHub/Screens/BookingSettings/ShareLink/ShareLinkView.swift, Cards/CopyTextCard.swift | committed 3b9b25c0f (Your link row + shared LinkAddressSheet, Share/Copy under the QR, Where to put it rows); **verified** 2026-12-14: "Seu link" row opens the shared sheet with Salvar in the corner, Disponível and the live line, and asks "Mudar o link da sua página?" when online (MA-09, MA-11, MA-15); "Onde colocar" rows end in a trailing Copiar (long/MA-10/1). Compartilhar and Copiar link stack in pt-BR because `FittingRow` finds no room side by side at the real button size (no cut text) |
| FD-16 | MR-B6, MR-B9 | Share your link, Where you see clients | Plain Palette.bg where the boards say "Na névoa" (every screen opened from More stands on the mist, D164, D270) | medium | ShareLinkView.swift, WorkplaceView.swift (`.background(Palette.bg)` instead of `.screenMist()`) | committed 27a699dc9, 0566d03ae; **verified** 2026-12-14: Share your link and Where you see clients stand on the mist (MA-11, MA-16) |
| FD-17 | MR-BB5 | Booking page, How clients book | Maximum notice shows "60 dias de antecedência" in accent on its own line under the title (stacked), where minimum notice shows "2 horas" inline; the canvas has "60 dias" inline. The native menu options split "antecedên-cia" across lines | medium | BelloHub/Screens/BookingSettings/Cards/HowClientsBookSection.swift, MenuPickerRow.swift (value text) | committed cd32f5d18; **verified** 2026-12-14: "60 dias" inline like "2 horas" (long/MA-08/4); the open menus show whole words (MA-81, MA-82) |
| FD-18 | MR-BB13, MR-BB14, B2 (services) | Booking page, online | "Ver minha página" is a secondary button (canvas: the primary orange action when online); Copiar link and Compartilhar are stacked full width (canvas: side by side) | medium | BelloHub/Screens/BookingSettings/Cards/BookingReadinessSection.swift / status card | committed 79be080ac; **verified** 2026-12-14: online, "Ver minha página" is the orange action with Copiar and Compartilhar side by side under it (W5-BB14) |
| FD-19 | K15 | Privacy and security, Devices row | The device count "3" is drawn as the amber attention chip under the subtitle (SettingsRow `badge`, StatusPalette.pending); the canvas shows a plain trailing "3". Tiles are grey (`area: .rest`) where the canvas colors them | medium | BelloHub/Screens/Privacy/Devices/DevicesSection.swift (SettingsRow badge used for a count) | committed c8275904c; count **verified** 2026-12-14. Tile colors **built a6b79ae04** (D358: Devices agenda blue, Recovery key forms pink), verified 2026-12-14 (pt-BR dark, build/w9-capture) on K15 |
| FD-20 | CV-DO1, A23a | Record › Documents | The Add menu reads "Adicionar" in plain white with no plus (canvas: the accent "+ Adicionar" every section title uses). AddMenu with `fillsTarget` (W8) draws a bare Text, not SectionHeader's `.add` label | medium | BelloHub/DesignSystem/Components/AddMenu.swift (fillsTarget label) | committed 1c1440e0f; **verified** 2026-12-14: the accent "+ Adicionar" in the title's corner (A23a-signedByLink) |
| FD-21 | CV-DP2 | Visit details | "Anotar uma reação" is a row at the bottom of "Depois do atendimento" (canvas and D272: "+ Adicionar" in the section title's corner) | medium | BelloHub/Screens/ClientRecord/VisitDetail/ | committed 3918eaaa2; **verified** 2026-12-14: "Depois do atendimento" has "+ Adicionar" in its title's corner, like Fotos (long/FC-73/1) |
| FD-22 | CV-NT6, CV-NT1 | About › the client's note sheet | Titled "Observação" with no "Aparece em" line; the canvas (one note component, CV-NT1) titles it "Importante saber" and ends with "Aparece em: Sobre › Importante saber e no topo de Antes de começar, em todo atendimento" | medium | ClientNoteSheet | committed 427a834c0; **verified** 2026-12-14: titled "Importante saber", ends with "Aparece em: Sobre › Importante saber e no topo de Antes de começar, em todo atendimento." (FC-78) |
| FD-23 | CV-DU3, CV-DU4 | Register visit: Service sheet and the writing page | Both close with an orange ✓ in the corner; the canvas and MR-R4 (D271: what saves as she taps or types has no button) close them with the system X and no ✓. The writing page lacks the allergy line, "Anterior"/"Próximo" and the live line "Aparece em: este atendimento, no Histórico. Só você vê." (only "Só você vê") | medium | BelloHub/Screens/Visit/ (VisitServiceSheet, VisitWritingPage) | committed f5558e741 (X close, mist, live line); Previous/Next live above the keyboard and the allergy line shows when she has one: both absent in the capture only (hardware keyboard, client without allergy); **verified** 2026-12-14: the Service sheet and the writing page close with the system ✕ and no ✓, on the mist; the writing page has its live line (RA-08, RA-39) |
| FD-24 | MR-C5, MR-C8 | What to record › a built-in item's sheet (Allergies, Reaction) | The first letter of "Na ficha aparece assim:" and of "Nome" is cut at the leading edge (the labels sit a few points left of the content margin); the canvas shows the locked rows Nome / Na ficha / Em Importante saber with a lock | medium | BelloHub/Screens/RecordTemplate/Sheets/BuiltInThingSheet.swift | built 4a6a61f85 (Name, On the record, In Important to know as locked rows with a lock, `LockedValueRow`); clipping verified earlier (520efd351); **verified** 2026-12-14 on MR-C5 (Nome / Na ficha / Em Importante saber, each 🔒 with its value, one card) |
| FD-25 | CV-DO5, CV-DO6 | A kept file / patch test (detail) | Each value breaks one word per line in a narrow column at the trailing edge ("8 de / dez. / de / 2026", "Calming / serum", "48 / h"). Cause: the value is a WordFitTitle, whose ideal width is its widest word (WordFitLayout), and LabelValueLayout decides "side by side" from that ideal width and places it there | medium | BelloHub/DesignSystem/Components/WordFitTitle.swift, LabelValueLayout.swift; Screens/Clients/Profile/Documents/Detail/DocumentDetailFacts.swift | committed f965c6be5; **verified** 2026-12-14: each value on one line at the trailing edge ("8 de dez. de 2026", "Calming serum", "48 h") (CV-DO5, CV-DO6) |
| FD-26 | CV-SO3, CV-SO4 | Client › About › Allergies sheet | After she unticks a word this client alone has (not one of her saved words), the word vanishes from the list, so a second tap cannot bring it back and after a failed save (SO4) the sheet says "O que você marcou continua aqui" over an empty list. (First read as two owners of the suggestions: checked, both lists are her saved, non-archived words in her order, since allergies have no profession words; the capture's client walk simply seeds no saved allergy words, so Látex/Lidocaína/Dipirona are absent there.) | medium | BelloHub/Screens/Clients/Profile/Info/AboutListSheet.swift; Screens/Clients/Support/KnowledgeChoice.swift | committed 663ff2b53; **verified** 2026-12-14: an unticked word stays in the list; after the failed save (SO4) it is there, unticked, under "O que você marcou continua aqui" (CV-SO3, CV-SO4) |
| FD-27 | H2 (services) | Home › "Your booking page is not online yet" card | For about 2 s after every launch, Home offers a one-tap "Colocar minha página no ar" while prices are missing (canvas: "Defina os valores dos seus serviços…" with "Definir valores"). missingMinimums starts empty and is read only after the 2 s debounce of the first vault change, so HomePageOffer gives .goOnline until then; the walk shot it in that window | medium | BelloHub/Managers/Booking/PublishingService.swift, PublishingService+Minimums.swift | committed 553f07d9b; **verified** 2026-12-14: Home offers "Colocar valores" while prices are missing, never the one-tap go-online (services `pt-BR-dark-H2-home`). "Colocar" vs the board's "Definir" is the copy already chosen; Copy decided 2026-12-14 (copywriter): keep "Colocar valores" / "Set prices"; the services board's own copy note chose it over "Definir valores" (salon speech); the key comment now says so |
| FD-28 | A19-detalhe (forms) | Health form detail | Only "Enviar": no "Preencher aqui" beside it (fill in person on her iPhone, the forms' two modes) and no "Ver como o cliente vê" row under the questions | medium | BelloHub/Screens/Forms/ (form detail, health form) | committed 21c88f589; **verified** 2026-12-14: "Enviar" and "Preencher aqui" stacked like F6, and "Ver como o cliente vê" under the questions (A19-detalhe) |
| FD-29 | A23d/A23e (forms) | Signed paper and file detail | The date value wraps one word per line ("3 de / dez. / de / 2026") in the facts list | medium | BelloHub/Screens/Clients/Profile/Documents/DocumentDetailFacts.swift | committed f965c6be5 (same rule as CV-DO5/DO6); **verified** 2026-12-14: the date stays on one line beside its label (A23d, A23e) |
| FD-30 | MR-BB5 | Booking page, guests | Guests per booking is a −/+ stepper with "Sem acompanhantes" under it; canvas: a menu "Até 1" | low | HowClientsBookSection.swift | **built c091732dc**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-04: a menu row like the notice rows ("Sem acompanhantes" with the seed's 0; the value goes under the long title by the ROW-1 rule) |
| FD-31 | MR-BB1 | Booking page thumbnail | No pencil on each part (the canvas uses it to say the part is tappable); drawn on the dark surface instead of the page's own paper with its address bar | low | BelloHub/Screens/BookingSettings/Cards/PageThumbnailCard.swift | **built 8808ef72f**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-04: the page's light paper under its address bar (lock + link), a pencil on each card part, WhatsApp as the page's outlined button |
| FD-32 | MR-BB3 | Booking page, On your page | No "Seu nome" row (canvas: name · business · "em Conta"); the photo row has no icon tile or avatar preview | low | PagePartsCard.swift | **built ab5444546** (+ test 47306ab3d), verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-04: "Seu nome" row with "Em Conta"; the photo row has its clients tile and her avatar before the switch. The seed has no business name, so "· Studio Bella" is covered by the unit test, not the picture; copy decided (copywriter, 2026-12-14): "In Account" / "Em Conta" kept; hi now खाते में, the Account title's word |
| FD-33 | MR-BB7 | What clients see | Time chips are accent-tinted; canvas draws them neutral (they are not buttons) | low | SlotPreviewSection.swift | **built 13d68a678**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-04 (ink chips on sunken) |
| FD-34 | CV-NA5 | Booked: tell the client | Title "Agendamento confirmado." (canvas "Agendado"); "Agora não" is a capsule button (canvas: a plain link); no pencil on "Editar texto" | low | BelloHub/Screens/Calendar/NewAppointment success view | **built ba5ab992e** (layout only; title is the copywriter's), verified 2026-12-14 (pt-BR dark, build/w9-capture) on AD-07: "Agora não" a plain link, pencil on "Editar texto"; copy decided (copywriter, 2026-12-14): the board's "Booked" / "Agendado" (newAppointment.booked.title, every localization); "confirmed" is the client's own answer in this app, so the old title misstated the status |
| FD-35 | MR-A1 | Account | Name, business and Instagram are label-above bordered fields (canvas: inline label-value rows); the booking link row has no Copiar when a link exists (not seen: the seed has no link) | low | BelloHub/Screens/Account/AccountContentView.swift | **built 21f2161c3**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on W5-A1: label · value rows edited in place; Copiar has its icon in code, not seen (the seed has no link) |
| FD-36 | CV-CL4 | Edit client | Archive, Merge, Export data and Delete data are four separate cards with large tiles (canvas: one grouped list); birthday is three menus Dia/Mês/Ano (canvas: one "Aniversário 12 mar" row); Edit client is a sheet with X (canvas: pushed from the record, Back turning into Cancelar on a change) | low | BelloHub/Screens/Clients/Edit/ | built df19d8ba6: Back until a change then Cancel (`editorToolbar(presentation: .pushed)`), the birthday one row that opens in place (its value written like every birthday in the app, "12 de março"), Export, Merge, Archive and Delete data the rows of one card; **verified** 2026-12-14 on CL-11, CL-11b, CL-27: Back then Salvar dimmed, Aniversário one row opening its menus, Exportar / Mesclar / Arquivar / Excluir dados one card. Left from CV-CL4: Aniversário and Etiquetas are two cards (board: one), the two switches two cards (board: one), titles keep today's words ("Mesclar com outra ficha", "Exportar dados") |
| FD-37 | CV-TP2 | Record right after adding | The health form card ends in two text links "Enviar · Depois" (canvas: "Depois" and a filled "Enviar" button) | low | HealthFormNotice (shared) | built 3762e7364, verified 2026-12-14 (CL-09: "Depois" + filled "Enviar" under the text) |
| FD-38 | CV-HI1 | Record history | A draft shows a "Rascunho" chip; the canvas row says "Continuar" (opens the form) | low | BelloHub/Screens/ClientRecord/ timeline row | built 5f950c8fa, 12337ce46: a draft row says "Continuar" and opens the visit form on it; VisitStateChip removed; functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-39 | CV-CL1 | Clients list | The "para voltar" strip shows only after filtering "Para voltar", not on the full list (CL-01 has a client away over 2 months and no strip); search sits behind the toolbar magnifier (canvas: the search field on the page) | low | BelloHub/Screens/Clients/ClientsContentView.swift | built 28ec5b432: the strip shows over the whole list (and Para voltar), hidden while searching or on another filter (`ClientsWinBackStrip`); the search field open on the page (`belloSearchField`). Deviates from D151 (search = the magnifier) because the newer CV-CL1 draws the field: coordinator to record it; **verified** 2026-12-14 on CL-01: the field on the page, "Sem voltar há mais de 2 meses: 1 cliente · Ver" over the whole list. Left: the free-plan line sits above the strip (board: a footnote under the list, already listed as intended for CV-CL1) |
| FD-40 | MR-P2 | Cancellations and no-shows | "Cancelar com menos de 24 h conta" breaks between "24" and "h" (canvas keeps "24 h" together) | low | Localizable (non-breaking space in the "24 h" strings) | copy decided (copywriter, 2026-12-14): a no-break space between the number and the hour unit in every localization of bookingPolicy.counts.lateCancel, bookingPolicy.free.value, bookingSettings.policy.value.free, sendQueue.timing.hoursAfter, plan.legal.billing, bookingSettings.rules.noticeExample, and fr's "9 h 15" / "21 h" forms (slotStepExample, sendQueue.settings.footer); the four Swift defaultValues follow. The web has no "N h" string |
| FD-41 | K4, K20, K8 | Approve on your other iPhone (new device and approver) | The number stands bare and left-aligned: no card around it, no two-iPhones picture, no spinner on "Esperando a aprovação" | low | BelloHub/Screens/Privacy/Devices/ (DeviceAccess / approval views) | **built 49207fd96**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on K4, K8, K20: number card, two-iPhones picture, spinner on the waiting line |
| FD-42 | K10, K11, K17, K22 | Device approval outcomes, spare key offer, device detail, no key | Missing the canvas icons and cards around the outcome (refused, offer, detail facts); K11 has no close X | low | BelloHub/Screens/Privacy/Devices/, RecoveryKey/ | **built f0575f968**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on K10, K11, K17, K22: shield circle and note card, key tile + close X + points card, iPhone circle + Find My tile + info footnote, check/amber cards |
| FD-43 | CV-SO6 (AX3) | Record About at the largest text | "+ Adicionar" puts its icon above the word (BelloButtonStyle stacks icon over text at accessibility sizes) where the canvas keeps one line | low | BelloHub/DesignSystem/Styles/BelloButtonStyle.swift | built a1e164304, verified 2026-12-14 (AX-CV-SO6: "+ Adicionar" on one line; the icon goes above only when the line does not fit) |
| FD-44 | CV-TP3 | Record ⋯ menu | "Novo agendamento" and "Anotar uma reação" where the canvas says "Agendar" (the round button's verb, I14) and copy-client-visit says "Registrar reação" | low | BelloHub/Screens/ClientRecord/ menu | copy decided (copywriter, 2026-12-14): clientRecord.menu.book "Book" / "Agendar" (the round button's verb, id "Buat janji" as the wider slot, LANG-44); the reaction verb pt-BR "Registrar reação" in every reaction key (menu, visit chip, check-in button, sheet title, saved title, toast, visit count; pt-BR already said "você registrou uma reação"); en stays "Log a reaction", pt-PT keeps "Anotar" (LANG-45) |
| FD-45 | MR-C15, CV-SO6 (AX3) | Segmented section switches at the largest text | The segment labels stay at a small fixed size (canvas: the labels grow and wrap to two lines) | low | SegmentedChoiceRow | built ef3d9d0e1 + 9bce034f8 (thumb fills a two-line row), verified 2026-12-14 (AX-MR-C15: labels grow and wrap to two lines) |
| FD-46 | MR-A3 | Language and region › Page languages | The pushed list's title is cut: "Idiomas da página de a…" | low | BelloHub/Screens/LanguageRegion/ | **built c4cb90f83**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-73 ("Idiomas da página", whole); copy decided (copywriter, 2026-12-14): "Page languages" / "Idiomas da página" kept in every localization |
| FD-47 | CV-EN2 | Choose client (Home › Register) | Title "Escolher cliente" (canvas "Para quem?"); no "Recentes" group before the full list; the search is a magnifier beside "Adicionar" (canvas: a search field) | low | ClientPickerList | built c901e123b (B): "Recentes" (`RecentClients`, promoted to Models) before everyone, the search field on the page (D361); title: copy decided (copywriter 2026-12-14), Home › Register passes "Para quem?" (formSend.who.title) through ClientPickerSheet's title, the other callers keep "Escolher cliente"; functional UI tests green (32/32); capture pending in the W9 closing pass |
| FD-48 | CV-EN3 | Alerts, nothing to do | "Nenhum alerta / Pedidos de agendamento e lembretes vão aparecer aqui." where the board (fica) reads "Tudo em dia / Quando algo pedir sua atenção, aparece aqui." | low | BelloHub/Screens/Alerts/ empty state | copy decided (copywriter, 2026-12-14): the board's "All caught up" / "Tudo em dia" + "When something needs your attention, it shows up here." / "Quando algo pedir sua atenção, aparece aqui." (alerts.empty.*, every localization) |
| FD-49 | CV-DT8 | Dictation review at the largest text | "Levar para o atendimento" grows to a two-line button that covers half the screen over the list | low | Dictation review view | built ae3214c17: "Levar para o atendimento" stays one line, scaled down through the text sizes, Large Content Viewer on; **verified** 2026-12-14 on CV-DT8 (AX): "Levar para o atendimento" one line, no cut |
| FD-50 | CV-DU1, MR-O9 | Register visit | "Ajustar o que anotar" sits on a "Novo campo" row in the middle of the line (canvas: "Ajustar esta ficha", discreet, at the end of the line) | low | BelloHub/Screens/Visit/ form line | built 3aa809c46: the link is a quiet pencil link at the end of the line, not on the Novo campo row; the words unchanged ("Ajustar o que anotar"); functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-51 | MR-C4 | Edit field | "Tipo de resposta" is a bordered empty-looking field "Escolher uma" (canvas: a locked row "Como responde 🔒 Escolhe uma"); Nome is a bordered field (canvas: an inline row) | low | BelloHub/Screens/RecordTemplate/Sheets/FieldEditorSheet.swift | built f50ff455d: "Como responde 🔒 Escolhe uma" a locked row; Nome typed inline in the same card; ReadOnlyField removed; **verified** 2026-12-14 on MR-C4: Nome an inline row, "Como responde 🔒 Escolher uma" locked in the same card. Left from MR-C4: "Na ficha" and "Em Importante saber" are a separate titled card (board: rows of the same card); the locked value reads the kind's own label "Escolher uma" (board "Escolhe uma", copy not changed) |
| FD-52 | CV-SO3 | Client › About › Allergies sheet | Two footnotes under the live line ("Aparece como alerta no perfil…", "Aparece para você antes de cada atendimento…"); the canvas has the live line only | low | BelloHub/Screens/Clients/Profile/Info/AboutListSheet.swift | built 54b23e847: the allergies sheet has the live line only (`clientKnowledge.allergies.footer` removed); functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-53 | CV-DO3 | Client › Documents (empty, error) | Generic icon art and a small title (canvas: the brand art and the serif title, as A29c) | low | BelloHub/DesignSystem/Components/EmptyState.swift; Screens/Clients/Profile/Documents/ | built f7c764d6e, verified 2026-12-14 (CV-DO3: three brand orbs + serif title). Note: every `.brand` EmptyState now shows the orbs, including empty parts inside a bigger screen (record History, CL-09); those owners may want a quiet line instead (CV-TP2, MR-R9) |
| FD-54 | CV-RE1 | Health form answer | The allergies she noted are a plain row "Alergias na resposta · Fragrância · Guardar na ficha" (canvas: the attention card "Alergias que ela anotou" with Guardar na ficha) | low | BelloHub/Screens/Forms/Health/HealthFormDetailContentView.swift | built a59d49317 in `Health/Answer/HealthAnswerPage.swift` (the row named the wrong file): the attention card (`InlineNotice` safety) with Guardar na ficha; words unchanged; functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-55 | B2 (services), MR-BB2 | Booking page, not online | "Ver o que falta" is plain ink text that does not read as a link (canvas: a quiet accent link above the address) | low | BelloHub/Screens/BookingSettings/ (link card) | **built bedfcc030** (HeroPalette.accent + HeroContrastTests entry), verified 2026-12-14 (pt-BR dark, build/w9-capture) on MA-04 / B2: "Ver o que falta" a quiet accent link above the address |
| FD-56 | MR-G3 | Alerts › To send | No "Quando sugerir" door at the end of To send on Alerts; it sits only at the end of the full queue (Ver tudo). No decision row places it there | low | BelloHub/Screens/Alerts/Sections/SendQueueAlertsSection.swift | **built 08dbbd117**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on W5-G3: the "Quando sugerir" door ends To send on Alerts (shared SendQueueDoor) |
| FD-57 | MR-O10 | Client › About | The quiet link reads "Ajustar o que anotar" (canvas: "Ajustar esta ficha"); copy for the copywriter | low | BelloHub/Screens/Clients/Profile/Info/ | closed 2026-12-14, copy decided (copywriter): keep "Ajustar o que anotar" / "Edit what to record". The link opens More › What to record, which changes every client's record; *ficha* is one client's whole record (glossary), so "Ajustar esta ficha" would say only this client changes. The words also name the screen it opens |
| FD-58 | E2 (services) | Service editor › How it shows on your page (menu) | The four choices have no line under them (canvas: one short line each, "O valor exato, como R$ 60", "Vocês combinam o valor"…) | low | BelloHub/Screens/Services/ (price display menu) | **built 1909257a2, f3394ea40** (MenuRow `wrapsInPicker: false`: toggles whose two texts are the system menu's title and line; a picker option showed only its title), verified 2026-12-14 on services E2 (pt-BR light and dark, build/w9-capture): four choices, each with its line, check on the chosen one; copy decided (copywriter, 2026-12-14): the four lines kept as the board; fixed de "z. B." (was "etwa", "about"), fr no-break spaces inside « », the From line quoting the page's own word and place (id "Mulai dari", tr and hi after the price), "Sem preço na página" / "Sin precio en tu página" |
| FD-59 | L3, V1 (services) | Services after setup › Set prices | The invite button and the screen read "Colocar valores" where the canvas says "Definir valores"; copy for the copywriter | low | Localizable (services.setPrices.*) | closed 2026-12-14, copy decided (copywriter): keep "Colocar valores" / "Set prices", as FD-27 (the board's own copy note) |
| FD-60 | V4 (services) | Services after saving prices | The top invite disappears; the canvas keeps it without its button ("Ajuste o que quiser: retorno, fotos, cuidados") | low | BelloHub/Screens/Services/ (setup invite card) | **built 552681b1f**, verified 2026-12-14 (pt-BR dark, build/w9-capture) on V4: the invite stays without its button ("Ajuste o que quiser…"); copy decided (copywriter, 2026-12-14): "Adjust what you like: follow-up, photos, aftercare." / "Ajuste o que quiser: retorno, fotos, cuidados." kept |
| FD-61 | A22a (forms) | File: keep | "O que é" is a five-row list where the canvas has one segmented line (Exame / Laudo / Receita / Outro) | low | kept file sheet | intended: the newer CV-DO5 (client-and-visit canvas, D274: segmented only for 2-4 short fixed options) draws "O que é" as a checked list, and the kinds follow her profession; no change |
| FD-62 | A23c (forms) | Signed consent detail | Opens straight on the signed PDF; the forms board had a facts page (Signed, How, Image use, Name, signature and selfie, "Ver PDF"). The newer CV-DP2 caption says document rows open the signed copy, so this may be intended; no D-row found | low | consent detail | **closed by D359** (2026-12-14): the newer CV-DP2 caption wins, the signed copy opens straight |
| FD-63 | F15a (forms) | Visit form › Before you start (health form to update, consent to sign) | "Pedir pelo link", "Atualizar aqui", "Assinar aqui" and "Enviar" are four full-width buttons stacked inside the card (canvas: "Atualizar aqui" and "Pedir pelo link" small, side by side) | low | BelloHub/Screens/Shared/BeforeVisit/BeforeVisitCareCard.swift | built 3293143f6 + eb3ce4158, verified 2026-12-14 (F15a: both pairs small and side by side; a pair too wide for the text inset starts at the card edge) |
| FD-64 | A23e (forms) | File detail | The action is "Compartilhar" where the canvas has "Abrir"; the walk's 8-byte test file draws no preview, so the preview could not be compared | low | BelloHub/Screens/Clients/Profile/Documents/ | built 8dda63d7f, 3ec968b6c: "Abrir" opens the file full screen (image, PDF or its name) with Compartilhar in the corner; the walk seeds a real one-page PDF so the preview draws; functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-65 | A23f (forms) | Allergy test detail | A test still waiting for its result opens the edit sheet ("Editar teste de alergia") where the canvas has a detail page with the result; a test with a result was not in the walk | low | BelloHub/Screens/Clients/Profile/Documents/ | built 2becad83f: a test waiting for its result opens its detail (Editar inside), not the editor; functional UI tests green (32/32, test-Full-20261214-172801); no capture: its walk was not in the trimmed run |
| FD-66 | MR-B7 | Your link sheet (Share your link) | "Change your booking address?" (SET-05) opens anchored on the sheet's content, not on Save in the corner as the board says ("confirmação ancorada de hoje"): the corner Save is the shared editorToolbar's, which takes no confirmation of its own yet | low | BelloHub/Screens/Shared/BookingLink/LinkAddressSheet.swift, BelloHub/DesignSystem/Components/Editor/EditorToolbar.swift | built 6e8d080e3 (editorToolbar takes a saveQuestion modifier on the corner Save), verified 2026-12-14 (MA-15: the question opens on Save) |
| FD-67 | MR-B6, MR-B7 | Share your link | A failed address save shows in the sheet (failureNotice) and on the page behind it (ErrorNotice), both reading the editor's one save error; after Cancel the page's notice stays until she dismisses it | low | BelloHub/Screens/BookingSettings/ShareLink/ShareLinkView.swift | built fb6714845: the sheet keeps its own copy of the save error and the shared editor error is dismissed, so nothing stays on the page after Cancel; other booking-setup errors still show on the page. Verified by ShareLinkViewModelTests (no capture walks a failed address save) |
| FD-68 | MR-B9 (capture long/MA-16/1) | Where you see clients | "Como chegar": with its two-line prompt, the label sits about one line above the prompt (the label row aligns on the first text baseline, the plain InlineTextField with `wrappingPrompt` does not give one) | low | BelloHub/Screens/BookingSettings/Workplace/WorkplaceView.swift | built 69a1a9b05 + eb3ce4158 (InlineTextField gives its first baseline from the font ascender), verified 2026-12-14 (long/MA-16/1: "Como chegar" on the prompt's first line) |

## Intended (already decided; not defects)

| Board | Why it differs |
|---|---|
| MR-BB3 | Group title "Na sua página" (copy-more: LANG-01 renamed BB3 "On your page"); the hours row sits in it as part of the readiness checklist (D286); WhatsApp edits in place (D286) |
| MR-BB11 | No per-part Edit over the full web page (D289) |
| CV-NA8 | X instead of "Cancelar" (editorToolbar, D271); the service is a pushed choice row (PICK-1, a48bb8fdf) |
| MR-O1 | Country row and business time zone above the three choices (D115 region row; the time zone row came with D205-era account settings) |
| MR-O3 | "Horários" row with "Conferir" in the checklist (hours are suggested until she checks them, D286 readiness); "Ir para o Início" wording is the copywriter's |
| CV-CL1 | "Todas · 48 / Filtro" is "5 clientes / Filtrar" and the free-plan line is at the top (registration line, D42). The search field is now open on the page as drawn (FD-39, 28ec5b432) |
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
- Forms canvas, replaced by the canvas itself (a newer board says it left): F3a, A26, I5, I6, F9a, F9g, F2a, I1, F2b (F3c "Substitui F3a, A26, I5 e I6"; F9b "F9a saiu"; F9f "F9g saiu"; A20a "F2a saiu"; F1-ia "Substitui I1"; F2b: Novo consentimento opens the consent editor directly, F5a).
- Forms canvas, system screens a walk cannot draw: A21a (the iPhone's document scanner), A27 (the lock-screen notification).
- Forms canvas, not reached by FormsShots: A20c-filtro, A20b, F9d, F15b, A29a, A19b, A23b-espera, F8b, I7 (template filters and consent gallery, a file asked in client mode, a consent's new version for a returning client, the loading skeleton, more than 3 waiting links, Send "here on the iPhone", the link-created sheet).
- Services canvas, not reached by ServicesShots: L2, L7, L9, L13, E8, E10, E11, E13, E16, B4, V3 (empty list, reorder mode, category rename/delete, add-on and option editors, delete confirmation, Booking page with values missing, Set prices with an error); W1-W5 are web booking-page boards.
- Forms canvas, web boards replaced by the canvas itself: W1a, W1b (W1 "Substitui W1a e W1b"), W7a, W7b, W7c (W7 "Substitui W7a, W7b e W7c"), W10a (the booking no longer asks for a signature: the board says "Sai").
- Forms canvas, web boards the web walk (web/test/e2e/forms-capture.spec.ts, WebKit) did not reach: W5 (timed out on the signature row), W3b, W8d and W7-feito (the shot stopped short of the error, the offline draft and the done state: the headless browser has no camera and no network switch), W7-assinar-retrato, W7-selfie, W7d, W7e-1..4 (camera denied per browser), W7f, W7g, W1c (Arabic), W2b, W4, W9, W10b, W10c. Compared: W1, W2a, W3a, W6a, W6b, W7, W7-assinar, W8a, W8b, W8c; no high or medium difference (W8a says 30 days where the board says 7, the link lifetime the server sets).
- Run 2 (English, light) has not run yet: the boards drawn in English light (MR-M2, M2b, M7, BB18, CV-TP5, NA12 and the rest marked "en light" above) are compared only where a pt-BR dark shot exists, or not at all. It runs once after batch 2, together with the re-capture of the walks batch 1 and batch 2 touched, so every "committed" item is checked against its board in one pass.
- Boards with no shot in this pass (no walk reaches them, or out by nature as above). More: MR-R1, MR-R2, MR-R3, MR-R5, MR-R6, MR-R7, MR-R8, MR-R9, MR-R10, MR-R11, MR-M2, MR-M2b, MR-M6, MR-M7, MR-X8, MR-B4, MR-B2, MR-B3, MR-B3b, MR-B3c, MR-B3d, MR-B11, MR-B12, MR-X2, MR-X7, MR-O6, MR-O7, MR-BB4, MR-BB8, MR-BB9, MR-BB6b, MR-BB10, MR-BB11b, MR-BB12, MR-BB15, MR-BB16, MR-BB18, MR-P3, MR-T2, MR-H1b, MR-H6, MR-C2b, MR-C3b, MR-C10, MR-C14, MR-C13, MR-C11, MR-C12, MR-X3, MR-O8, MR-X6, MR-F1, MR-M3, MR-A4, MR-A5, MR-X1. Client and visit: CV-TP4, CV-TP5, CV-TP6, CV-TP7, CV-SO5, CV-HI2, CV-FO3, F7, CV-DO7, F16, CV-RE2, CV-RE4, CV-NA9, CV-NA11, CV-AN2, CV-AN3, CV-MC2, CV-DT2, CV-DT4, CV-DT5, CV-DT7, CV-PE1, CV-PE2, W9, CV-LK1, CV-LK2, CV-NT2, CV-NT5, CV-NT8, CV-NT9, CV-NT11, CV-NT13, CV-NT14, CV-NT15. Services: L2, L7, L9, L13, E8, E10, E11, E13, E16, B4, W1, W2, W3, W4, W5, V3. Devices: K12. Forms: the lists above.
- Low, found while building A19-detalhe: on the health form's "Fill in here", picking a client does nothing when the health form cannot be read (vault closed, no health form): ClientModeWhoSheet's .health branch gets nil from ClientModeHealthStart and says nothing.
- MA-90 (the country list of Where you see clients) is gone with the typed address fields (MR-B9: the system search fills the country); the walk no longer shoots it, and the prototype catalog under design/ keeps the old picture until its next build.

