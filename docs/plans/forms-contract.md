# Her own forms: the contract (FORMS-A → FORMS-B, FORMS-C)

Owner: FORMS-A (D131). Decisions in force: D121 (Pro; when Pro ends nothing disappears), D122 (templates: neutral
ranges, empty texts). Spec: `design/prototype/clientes-2026-11/index.html` (`#t-forms`, `#t-builderPoints`,
`#t-qEditor`, `#t-indEditor`, `#t-preview`, `#t-proGate`). This file is what the three packages agree on; change it
only together.

## 1. Model (`BelloHub/Models/Forms/`, pure, Foundation only)

| Type | What it is |
|---|---|
| `CustomForm` | **One version** of one of her forms. `formID` (same for every version), `version` (1, 2, …), `title`, `details` (description the client reads), `questions`, `scoresPoints` ("Result by points"), `indicators`, `templateKey?`, `firstCreatedAt`, `createdAt`, `updatedAt`, `usedAt?`. `id` is derived: `CustomForm.id(formID:version:)`. |
| `CustomFormQuestion` | `id` (stable across versions), `text`, `kind`, `isRequired` ("Required"), `options`. |
| `FormQuestionKind` | `text` / `singleChoice` ("single") / `multipleChoice` ("multiple") / `number` / `yesNo`. Raw values are stored and published: never rename. Unknown → `text`. |
| `FormOption` | `id` (stable across versions; what an answer stores), `text`, `values: [FormOptionValue]` (points per indicator, whole numbers 0…999, only > 0 stored). Yes/no uses the fixed `FormOption.yesID` / `noID` with empty text: the app and the page say Yes/No in the reader's language. |
| `FormIndicator` | `id`, `name` (hers; a new points form starts with one named "Total"), `ranges`. |
| `FormRange` | `id`, `start`, `name` (hers; empty shows "Range N"), `note` (her optional text, only she sees). Stored by start, so **no gaps**: a range covers start … next start − 1, the last is "or more"; the first starts at 0. |
| `FormAnswer` / `FormAnswerValue` | `questionID` + `.text(String)` / `.choices([UUID])` (single and yes/no: one id) / `.number(Double)`. Coded `{"text":…}`, `{"choices":[…]}`, `{"number":…}`. |
| `FormScore` | Per indicator: `points`, `maxPoints`, `range`, `rangeIndex`, `counted` (question, option, points: "answers that counted"). |
| `FormComparison` | `sharedQuestionIDs`, `changedQuestionIDs`, per indicator `points` / `previousPoints` / `change` / `maxPoints`, `coversWholeForm`. |
| `FormIssue` | Why a form cannot be saved or sent (no title, a question with no words or fewer than two answers, an indicator with no name or broken ranges, no questions for sending). |
| `PublicForm` | **What the client's page gets**: `formID`, `version`, `title`, `details`, questions (`id`, `text`, `kind`, `isRequired`, options `id` + `text`). It has no field for values, indicators, ranges or results; `PublicFormTests` pins its JSON keys. |

### Rules (one owner each)

- `FormScoring` (engine): `score(form, answers:, questionIDs:)`; single choice and yes/no count their one pick, multiple
  choice every pick (once each), text and number never; unknown ids count nothing. `maxPoints(for:in:)`,
  `rangeIndex(for:in:)`, `bounds(ofRangeAt:in:)`, `sharedQuestionIDs(current, previous)` (same id, same kind, same option
  ids with the same values on the indicators both have; words may differ), `compare(current:answers:previous:previousAnswers:)`
  (counts only shared questions; nil across forms or with nothing shared).
- `CustomFormRules`: limits, `blank`, `copy(of:templateKey:)` (template → her copy, new ids), points on/off (off keeps
  indicators and values), indicators add/replace/remove (the last stays), ranges (`rangesAreValid`, `addingRange`,
  `movingStart`, `removingRange`), `withKind`, `cleaned`, `saveIssues` / `sendIssues`, versions (below).

### Versions

- A version is **used** once a link was made for it (`usedAt`, set once, never cleared). Only then is it locked.
- `CustomFormRules.edited(current, to: draft, now:)`: same content (questions, kinds, required, answers, values,
  indicators, ranges, range names and texts) → the current version is updated (title/description fixes are allowed on a
  used version). Changed content on a **used** version → version + 1, unused, `createdAt = now`. An unused version is
  edited in place. `editCreatesVersion` tells the builder before she saves.
- Repositories store through `CustomFormRules.merged(incoming, over: existing)`: nil (refuse) when a used version would
  get new content; `usedAt` keeps the earliest date.
- Every answer stores `formID` + `version`; it is always read, scored and shown against that stored version.

## 2. Storage and service (FORMS-A step 2)

- Vault kind `customForm` (raw value `"customForm"`), one record per version, id `CustomForm.id(formID:version:)`,
  index `ownerID = formID`, `dateA = createdAt`, `textKey = "v<version>"`. Stored like `HealthFormTemplate`: in the
  vault, not sealed field by field (her own questions are not a client's data); answers are client data and FORMS-B
  seals them.
- `CustomFormRepository` (protocol, composed into `ClientRecordRepository`): `customForms() async throws -> [CustomForm]`
  (every version) and `save(_ form: CustomForm) async throws` (throws `FormTemplateError.versionLocked` when
  `merged` refuses).
- `FormsService` (`@MainActor @Observable`, created in `MainView`, `.environment`): `forms` (current version of each,
  library order), `versions(of:)`, `version(_:of:)`, `load()`, `save(_ draft:) async throws -> CustomForm` (applies
  `edited`), `markUsed(formID:version:) async throws -> CustomForm`, `templates` (`FormTemplateLibrary` for her
  professions and language), `copy(templateKey:)`.
- Wave 8: `archive` / `restore` (`archivedAt` on the current version), `duplicate` (new form, new ids, kept as a draft
  at once), and drafts (`customFormDrafts`, `saveDraft`, `discardDraft`; vault kind `customFormDraft`). Saving a form
  removes its draft in the same write.
- Pro: `FormsAccess` (pure, from `SubscriptionState`): `canCreate`, `canEdit`, `canSend` need an active plan; reading,
  exporting, previewing and links already sent are never locked; the health form is always free (D121).

## 3. What FORMS-B does with it

1. Before making a link for a version: `try await formsService.markUsed(formID:version:)`, then publish
   `PublicForm(version)` (never the `CustomForm`). Gate the send with `FormsAccess.canSend`; an existing link is never
   revoked when Pro ends.
2. The page shows `PublicForm` questions in order, `isRequired` blocks going on, yes/no shows the page's own Yes/No for the
   fixed ids, number takes a number. It seals answers as `[FormAnswer]`-shaped JSON (`questionID`, `{"text"|"choices"|"number"}`).
3. The app opens the envelope, keeps `formID`, `version` and the answers in a sealed record (FORMS-B owns that type, e.g.
   `FormResponse` in `Models/Forms/`; answers in `sensitiveKeys`), and refuses answers to a version it does not have.
4. Send sheet "Create a new form": present the builder (`FormBuilderView`, FORMS-A) with an `onSaved: (CustomForm) -> Void`
   callback; the sheet comes back with that form chosen.
5. Wave 8: the form can also come first (`FormSendSheet(clientID: nil, formID:)` asks who it is for); archived forms and
   drafts are never offered.

## 4. What FORMS-C does with it

- Result: `FormScoring.score(storedVersion, answers:)`; show `range.name` (or "Range N") and `range.note`, "answers that
  counted" from `counted`, `points` of `maxPoints`. Only she sees it.
- Comparison: the previous answer of the same `formID` for the same client, `FormScoring.compare`; say "compared on N of M
  questions" when `!coversWholeForm`.

## 5. Ids and words

- Accessibility identifiers: `forms.*` (library), `formPage.*`, `formAnswers.*`, `formLinks.*`, `formBuilder.*`,
  `formQuestion.*`, `formIndicator.*`, `formOrder.*`, `formSaved.*`, `formTest.*`, `formsPro.*`.
- Words follow the prototype's table "As mesmas palavras": Formulários, Criar formulário, Modelos da sua profissão,
  Usar, Em branco, Resultado por pontos, Indicador, Faixa, Necessária, Ver como o cliente vê.
