# Forms and documents: how we build it (implementation plan, 2026-12-05)

What we build is in `docs/plans/forms-documents-2026-12.md` (sections A to I, H2, and every profession). This file says
**in what order, by whom, in which files, with which tests, and when**.

The owner approved the three canvases on 2026-12-05 (D188):
- `formularios-refino-2026-12`
- `formularios-fotos-2026-12`
- `documentos-adicionar-2026-12`

## 0. When it starts

**It starts only after the current batch is shipped** (the owner, 2026-12-05). That batch is:

1. The services packages:
   - WP1, the foundation;
   - WP2, the app screens;
   - WP3, the booking site;
   - WP4, the catalog.
2. The light hero card (D186) and the squarer segmented control (D187).
3. Shipping the batch:
   - merge everything into `flow/services`;
   - one capture pass and one fix batch;
   - `full`, `audit`, `test-web`, `test-firebase` and `check-warnings`;
   - deploy web and server;
   - install on every iPhone;
   - open the PR to `main`, which the owner merges.

The forms work then gets its own branch, `flow/forms`, made from the tip of `flow/services`. That way it does not wait
for the owner's merge.

## 1. Screens added after the first approval

**Drawn and approved (owner, 2026-12-05).** These are section 12 of `formularios-refino-2026-12`. Each goes to a package:

| Screen | Package |
|---|---|
| 12.1 Import as "Health form" (lines that match a question switch it on; the rest become her own questions; name, date and signature are left out) | F5 |
| 12.2 "Add my own question" in the health form settings (a "Your questions" part; saving makes a new version) | F5 |
| 12.3 The consent page for a client under 18 (who will be seen; guardian's name; "You are": mother, father, other guardian) | F3 (page), F6 (app) |
| 12.4 The PDF copy of a signed consent (text, name, date and time, text code) | F6 |
| 12.5 "Patients" suggested in onboarding for injectors and foot care | F7 (a `clientTerm` suggestion in the profession catalog, and the onboarding line) |

**Approved (owner, 2026-12-05, D191).** This is section 13 of the same canvas:
- **A signature with the finger,** always, on every consent by link.
- **A selfie taken at that moment,** with one rule per profession (`consentSelfie` in the profession catalog):
  - aesthetic injectables: always, and she cannot switch it off;
  - tattoo and PMU: on, and she can switch it off;
  - every other profession: off, and she can switch it on per consent.

  It uses only the front camera inside the page (`getUserMedia`); there is no gallery button. For a minor, the guardian
  who signs takes it. On a computer, the page shows a code to open it on a phone.

The work goes to these packages:
- **F1:** the signature payload carries the signature drawing and the selfie, sealed, with size limits.
- **F3:** the signature pad, and the live camera. The site's headers allow the camera for our own pages only
  (`Permissions-Policy: camera=(self)`).
- **F6:** the switch on each consent (locked for injectables), and both items in the PDF copy.
- **F7:** `consentSelfie` for all 13 professions.
- **Legal:** the privacy policy gets a paragraph. A face photo used to show who signed is sensitive data (biometric
  under LGPD and GDPR), so the paragraph names its purpose. It is kept with the consent and deleted with the client.

## 2. The steps

At most 4 agents at a time, opus at high. Each agent works in its own worktree, and builds go only through `scripts/`.
Builds queue on the Mac-wide lock, so at most 3 packages build at the same time.

### Step 1: contracts (1 agent, about 1 day)

**F1: the shapes that the app, the server and the site share.** Everything else depends on these, so they come first.

- **App** (`BelloHub/Models/`, `BelloHub/Managers/`):
  - `Models/Forms/CustomFormQuestion.swift`: the kinds `photoRequest` (purpose Before, Progress or After; count 1 to 4;
    required; tips) and `fileRequest` (count 1 to 3; required).
  - `Models/Forms/CustomForm.swift`: a form kind, `questions` or `consent`. A consent has its text, version and hash.
  - `Models/Record/ConsentRecord.swift`: `source` (paper or link), `signedName`, `guardian`, `textVersion`,
    `textHash`. Older records read as paper.
  - `Managers/Persistence/VaultKind.swift`: `clientFile`.
  - The photo record gets a "from the client" mark.
- **Server** (`firebase/functions/src/`):
  - `lib/formLinks.ts` and `contracts/`: request items, and the consent content.
  - `triggers/handleInboxItemCreated.ts`: the mailbox kinds `formPhoto`, `formFile` and `consentSignature`.
    Photos and files go to Cloud Storage as large sealed envelopes.
  - `lib/notificationPrefs.ts`: generic push texts.
  - Link limits (SEC-09), the 30-day TTL, and deletion when a client is deleted.
- **Site** (`web/src/routes/form/`): `customForm.ts` and `payload.ts` with the same shapes.
- **Tests:**
  - Swift: encode and decode, old data included.
  - Firebase emulator: the contracts, sizes, TTL, link limits and deletion.

### Step 2: the screens (up to 4 agents in parallel, about 1 day)

| Package | What | Main files |
|---|---|---|
| **F2** App: Forms screen, builder, send, test (A, B, E) | The three doors and the AI button's place; the builder with the Question, Photos and Files tiles; "Next question"; the send picker (recent first, the visit chosen); the test that looks like the client's page | `Screens/Forms/FormsLibrary*`, `Screens/Forms/Builder/*`, `Screens/Forms/Test/*`, `Screens/Forms/Sheets/*`, `Screens/Shared/ClientMessage/ClientSendButton.swift` |
| **F3** Site: the client's side (C, D, G) | Photo and file steps (shrink, remove location, seal one by one, retry one item); the authorization box; the consent page (minor and guardian included); the visit line; "Back to the chat"; Arabic RTL | `web/src/routes/form/CustomFormPage.tsx`, `QuestionCard.tsx`, `LinkStates.tsx`; new `PhotoStep.tsx`, `FileStep.tsx`, `ConsentPage.tsx` |
| **F4** App: Documents and the record (C5, H, H2) | The Add sheet in two parts; Papel assinado (paper first, name read from the sheet); Arquivo; patch test with "See later" and a reminder; the "Waiting" list; the Kept filter (`FilterMenu`); the kind icons; the client's photos in the visit; History lines; Before you start reads the consent status; export and delete include everything | `Screens/Clients/Profile/Documents/*`, `Screens/Shared/AddChoices/*`, `Screens/Health/Sheets/ConsentRecordSheet.swift`, `PatchTestSheet.swift`, a new `ClientFileSheet.swift`, `Screens/Health/Support/*Rules.swift`, the record's timeline and photos |
| **F7** Content for every profession | 6 new templates and the additions to existing ones; `photoPresets` and `fileSuggestions` in `professions-<loc>.json`; 14 localizations through `bellohub-copywriter` then `bellohub-translator`; `scripts/check-form-templates.sh` | `BelloHub/Resources/FormTemplates/*`, `BelloHub/Resources/Professions/*` |

F7 mostly writes text, so it barely uses the build lock. That is why it runs as the fourth agent.

### Step 3: import and consents by link (2 agents, about 1 day)

| Package | What | Main files |
|---|---|---|
| **F5** Her own form: photo, PDF or Word (F) | Reading the text on every iPhone (Vision for photos and scans, PDFKit for PDFs, WebKit then PDF for Word); the line-to-question rule (pure, tested); the Apple Intelligence layer (D189) behind a protocol, with a fake in tests; the review screen; the health form match; "Add my own question"; the AI button component (moving border, still with Reduce Motion, no Apple logo) | `Managers/Documents/` (new `FormTextReader`, `FormDraftModel` protocol, `AppleIntelligenceFormDraftModel`), `Screens/Forms/Import/*`, `Screens/Forms/Import/Support/FormImportRules.swift`, `DesignSystem/Components/IntelligenceButton.swift`, the health form settings |
| **F6** Consents by link (G) | Making a consent from the import (text copied as it is, no AI); versions and hash; "Ask for a signature"; status set automatically when signed (Kept, "Signed", History line, no Alert); booking intake sends it after the health form when her intake asks for a consent; the Terms and privacy policy get new versions after `2026-12`, in 14 localizations | `Screens/Forms/*` (consent kind), `Screens/Clients/Profile/Documents/*`, `web/src/routes/form/IntakePage.tsx`, `legal/terms-dpa/<loc>/`, `legal/privacy-policy/<loc>/` |

F5 needs F2 (the Forms screen). F6 needs F1 and F3 (the consent page).

### Step 4: words (writer agents, during step 3)

Each package lists its new string keys. The copywriter writes them all in English first, in one pass, then the
translator does the other 13 localizations, in one pass. That pass decides two words:
- "consentimento" in buttons and titles;
- the name of the "her own form" door. In pt-BR, "ficha" already means the client record.

### Step 5: ship (me, about 1 day)

This is the production line ([[batch-fix-cycles]]):

1. Merge F1 to F7 into `flow/forms`.
2. Capture every screen once, against the three canvases.
3. Write one list of defects, fix them in one batch, and run once more.
4. Run `full`, `audit`, `test-web full`, `test-firebase all` and `check-warnings` (zero warnings).
5. Update `DESIGN.md` and the `docs/flows/` rows.
6. Deploy the web, the functions and the new legal versions to `bello-hub` ([[deploy-dev-when-ready]]).
7. Install on every iPhone (never the iPad).
8. Open the PR to `main`. The owner merges.

## 3. Tests, per package (written with the code)

| Package | Unit (Swift Testing) | UI (XCUITest, one file per flow) | Other |
|---|---|---|---|
| F1 | Codable round trips, old records as paper, request limits | none | Firebase emulator: contracts, sizes, TTL, link limits, deletion |
| F2 | Builder rules (empty form warning, Next question), send picker order, Pro access | `FormsCreateUITests` (blank, template, test), `FormsSendUITests` | Snapshots: request cards |
| F3 | none | none | `test-web`: steps, box, consent page, Arabic, slow network, retry of one item |
| F4 | Kept filter rules (which kinds show, when the filter shows), patch test waiting state, consent status for Before you start | `DocumentsAddUITests`, `DocumentsKeptFilterUITests`, `ClientAnswerLandsUITests` (photos in the visit, files in To see) | Snapshots: Kept rows, filter, Add sheet |
| F5 | Line-to-question rule with examples in 5 languages, health form match, AI availability branches with a fake (available, not eligible, turned off, not ready, language not supported) | `FormImportUITests` (with `-uiNoAI` and with the fake model) | Snapshots: the AI button, still with Reduce Motion |
| F6 | Versions and hash, auto status, guardian rule | `ConsentByLinkUITests` | `test-web`: the consent page; check-legal-status |
| F7 | Every template and preset in 14 localizations (counts, keys) | none | `check-form-templates.sh` |

Contrast is measured for every new text and background pair. The AI button's moving border is tested at its darkest
point.

## 4. When

Agents start each package as soon as what it needs is done. The current batch finished early (PR on
2026-12-05), so every date moved two days earlier on 2026-12-05. I will move them again as packages land.

| Step | Days | Estimated end |
|---|---|---|
| Current batch (services, hero, segmented, PR) | done early | 2026-12-05 (PR that night; audit overnight) |
| 1. Before it starts: the 5 small screens (me, during the batch) | 0 | 2026-12-06 |
| Step 1: contracts | 1 | 2026-12-06 |
| Step 2: screens and content | 1 | 2026-12-07 |
| Step 3 and 4: import, consents by link, words | 1 | 2026-12-08 |
| Step 5: ship | 1 | 2026-12-09 |

## 5. Risks and how we handle them

- **Apple Intelligence on the simulator.** Tests use a fake model. The real model is checked on the iPhone 15 Pro, in
  English and pt-BR.
- **Word files.** WebKit reads most of them. When one cannot be read, the screen says so and offers to take a photo of
  the page instead.
- **Large uploads.** Each item is sealed and retried on its own, so one failed photo never loses the others. Storage
  cost is small; the files are deleted after delivery or after 30 days.
- **Legal.** Published texts are never rewritten. The Terms and the privacy policy get new versions, and the
  professional accepts the new Terms the way she does today.
- **The build lock.** At most 3 packages build at once. F7 builds very little.

- **App Review, rule 5.1.1(ix).** Apple says apps that need sensitive user information "should be submitted by a legal
  entity", not by an individual developer. Today the account is an individual one (docs/14 H16 item 3). The risk is
  older than this plan: health forms already count. Consents and selfies add to it. The owner decides whether to move
  to an organization account before the first submission.
- **App Review, rule 5.1.3(ii).** Apple says health apps "may not store personal health information in iCloud". The
  vault syncs to her private iCloud (D102). The sensitive part is sealed by the app before it leaves the iPhone, with a
  key Apple does not have (docs/06 §4.5). The review notes must say so. If Apple still refuses, the way out is to keep
  health answers and consents out of the iCloud copy. They would then stay on the iPhone and in the export.

## 6. What the owner still decides

- **Q5:** consents by link are part of Pro, like her forms (D121). That is the default unless the owner says free.
