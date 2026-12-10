# Form import fidelity (2026-12)

Owner: the form-import fidelity line (branch `flow/form-import-fidelity`). Builds on D189 (import on the iPhone),
D188 (photo and file requests, consents by link) and forms-link-contract.md. Written before the code; the code is built
to these rules and proved on the corpus in `BelloHubTests/Resources/FormImport/`.

## Resume here (2026-12-08, budget stop)

Branch `flow/form-import-fidelity`, worktree `.claude/worktrees/w34-form-import`. Last commit is WORK IN PROGRESS (owner's import test kit).

**Done**
- D212 to D214 follow-ups (committed and reported).
- 2026-12-08: forms-flows P0 items 2 and 3 on this branch: Ask for a signature's Blank opens the consent editor (`FormSendCreateDoors`, no form templates there); every file importer reads through `CoordinatedFileReader` (iCloud download first, 60 s timeout, `formImport.error.needsInternet`, copywriter pass pending). Unit + 2 UI tests green; P0 item 1 (health row detail) not started.
- Kit committed as fixtures: `BelloHubTests/Resources/FormImport/Kit/` (10 PDFs, 01 DOCX, 02/05/09 JPG, `kit-gabarito.json`).
- Scorer: `BelloHubTests/Screens/Forms/Import/Kit/` (`FormImportKitCase`, `FormImportKitScore`, `FormImportKitTests`). It scores reading and conversion apart.
- Run: `scripts/test.sh only BelloHubTests/FormImportKitTests`. Output: `build/form-import-kit/scores.md`, plus `<input>.json/.layout.txt/.ordered.txt/.left.txt` for each input.
- Held out: case 09 (PDF and JPG). No rule was tuned on it.
- Generic parser changes, rules only:
  - written cues (`FormLayoutCues`, `FormImportVocabulary+Cues`): "marque todas", "* obrigatória", "uma resposta por linha";
  - instructions and continuation notes are never questions;
  - admin rows are left out as `.personalDetails`, so the parser no longer emits `.alreadyKnown` (the goldens for intake-flat-en, word-it and scan-es were updated);
  - photo requests split their title from the instructions and keep purpose, count and required;
  - file requests (`FormLayoutFiles`);
  - slash options;
  - a table header row becomes the options of each row (`optionsSource`);
  - a heading before options becomes their question;
  - a heading that wraps across two lines;
  - small headings over bigger questions;
  - a title on a page of one size (DOCX);
  - the kicker over a title;
  - trailing sections are dropped;
  - step counters and the repeated title are treated as furniture;
  - column gutter: ignores a table's cells and never splits a table; side-by-side boxes are read in bands;
  - VisionLayoutReader splits a row at wide gaps;
  - recognized "O 0" circles are read as boxes.
- 2026-12-08: `FormImportReview.alreadyKnown` removed with its string key (xcstrings and `w10-form-import.json`); `FormImportViewModelTests.questions` now expects the name line left out as `.personalDetails` (it failed before). The UI helper `addDocument` waits for Add to be hittable and scrolls it into view only if it stays covered; ConsentByLinkUITests passed twice.
- Corpus (FormImportCorpusTests) passes, and acne-fillable still matches its golden exactly.

**Kit, rules on the simulator (reading / conversion)**

| Input | Reading | Conversion (baseline → now) |
|---|---|---|
| 01 pdf | 1.00 | 0.77 → 1.00 |
| 01 docx | 1.00 | 0.75 → 1.00 |
| 02 pdf | 0.93 | 0.77 → 1.00 |
| 02 jpg | 0.89 | 0.45 → 0.96 |
| 03 | 1.00 | 0.76 → 1.00 |
| 04 | 1.00 | 0.90 → 1.00 |
| 05 pdf | 0.94 | 0.54 → 1.00 |
| 05 jpg | 0.94 | 0.46 → 1.00 |
| 06 | 1.00 | 0.81 → 1.00 |
| 07 | 1.00 | 0.67 → 1.00 |
| 08 | 0.86 | 0.63 → 1.00 |
| 09 pdf (held out) | 1.00 | 0.75 → 0.94 |
| 09 jpg (held out) | 0.97 | 0.57 → 0.73 |
| 10 (consent) | 1.00 | 0.45, still scored as questions; needs the consent path |

2026-12-08 (later): `FormImportKitTests` passes; no admin line leaks on any input. Kit and corpus green; acne-fillable 114/114.
- In a scan or photo, a short line with no room for an answer becomes a heading when the next line is a sentence of its own, or asks or instructs in smaller letters (`FormLayoutParser+Headings.swift`, with `closeNumberedHeading` moved there).
- Labels side by side with no colon ("Nome da cliente  Nome da profissional", "Local  Data") are personal details (`FormLayoutParser.sideBySide`); `FormImportVocabulary.place` ("Local", "Local e data"), matched whole only.
- 05 jpg: 0.68 → 0.84; the Sim/Não/Não sei header row and the single circles are still misread (kind and options wrong on 5 rows). 10: 0.45 → 0.61; it still needs the consent path.
- Acne scan: a lowercase line right under an unfinished sentence, at its margin, now goes on it whatever Vision's line height, so the medication question keeps "anticoncepcionais, …" / "que iniciou, trocou ou suspendeu recentemente" and question 9 keeps "espironolactona, …" (rules). A lowercase wrap that asks ("liquidas? Alterna …", "cicatriz nessas regioes?", 5 lines) stays apart: joining them drops the scan's count to 110/114, which means the count leans on those fragments and 4 real questions are lost elsewhere on the scan. Trace those, then drop the `!asks` guard in `continues`.
- Not checked: the Apple Intelligence run of the acne scan on the iPhone (item 5 below).

2026-12-08 (evening):
- The acne scan's "4 lost questions" were lost in reading, not in `FormLayoutParser`: Vision's line reader, on a whole page of form print, skipped most lines of a clean page and kept a few (page 9 gave 3 to 8 of 25 lines; same on the Mac, whatever the language or `minimumTextHeightFraction` on the simulator). `VisionLayoutReader` now reads a page taller than wide as two overlapping halves, each line kept once by the half that owns its middle (`Band`, unit-tested); a picture with a turned EXIF orientation is still read whole. Every question line of the scan is now read.
- In a scan, a short unpunctuated line right over a numbered question ("1. …?") heads it whatever its size (`closeRecognizedHeading`); this keeps arabic.pdf at 1.00 (Vision's heights moved with the halves).
- Corpus: acne-scanned 0.69 → 0.82 (C2 0.51 → 0.88, C3 0.76 → 0.85, C1 0.33 → 0.17), found 115 → 120 of 114: what is left is parser work on the scan (a question with options read as a section plus an options question, about 6 rows; some level-1 sections read as text). The `!asks` guard in `continues` was not dropped (not needed: the fragments it kept apart are gone). Acne-fillable 114/114; every other fixture unchanged.
- Kit 05 jpg: 0.84 → 1.00. `FormLayoutAnswerHeader` (recognized pages, before ordering): a header of short answers ("Sim | Não | Não sei") with two or more questions left of it and below becomes, as a PDF gives it, the intro and header on one line and each row its question plus one ○ per answer; the circles Vision read as "0"/"O" are dropped. `takeHeader` drops header cells that had been added as options of the question above. Unit tests: `FormLayoutAnswerHeaderTests`.

2026-12-08 (night), `FormLayoutParser` on the acne scan (rules, no tuning on 09):
- Acne-scanned: 0.82 → 0.92; questions 120 → 117 of 114; C1 0.17 → 1.00; C2 0.88 → 0.89; C3 0.85 → 0.87; C7 0.45 → 0.49. Every other corpus and kit score unchanged; acne-fillable 114/114.
- A question with its option line stays one question: on a recognized page, the words before the first box under a question that asks ("- Sim • Não • Não sei", "Antes ‖ • Durante …", "Faço força ‖ Dor ‖ • Urgência") are its first options, split at Vision's runs (`adoptsLeadAsOption`, `leadOptions` in `FormLayoutParser+Headings.swift`), instead of the question turning into a level-2 section over a table row.
- Only real headings are sections, in a scan: a short numbered line that asks nothing over a question numbered "1." is a level-1 heading (`closeRecognizedSectionNumber`); a numbered heading is level 1 and an unnumbered one under it level 2 (`recognizedLevel`, used by `emitSection` and `closeRecognizedHeading`); a line that starts in lowercase or after a hyphen is never a heading; a numbered line of more than 10 words is a question (`FormLayoutLines.isHeading`).
- `FormLayoutText.withoutMisreadBoxes`: a mark Vision read for a box before a capital ("L Inchaço", "fria _] Linha", "| Nariz", "J Cera quente") splits options. "-" is not a mark ("3 - Intensa" in kit 03).
- Left on the scan: the fezes grid without boxes (3 columns × 2 rows) is split by `FormLayoutOrder` ("Bolinhas duras" text, "Pastosas" a section, the rest on a later question); options in one run with no mark between them ("Durante Depois", "Com cor Sem cor", "Cólicas Dor abdominal"); "Reaplico ‖ Não reaplico ‖ • Não uso" on its own line after a full option line becomes a second question.

**Half done / not started**
1. Consent path. Planned design:
   - A pure type `FormConsentImport` in `Screens/Forms/Import/Support/Layout/`, built from the ordered elements.
   - It reads paragraphs from vertical gaps and joins a paragraph across a page break, marking the join uncertain.
   - It sets apart from the text: the kicker and title, personal labels (Nome/Local/Data), signature and initials lines, continuation notes, and the image authorization block from its heading to the end (with its photo request).
   - It marks words as uncertain when OCR confidence is below 0.6, or below 0.9 for negation or risk words.
   - The text is the paragraphs joined by a blank line, verbatim.
   - `FormsHost.makeConsent` and `ConsentEditorRules.imported` use it instead of `read.lines.joined`.
   - The consent editor shows "Set apart" and "Check these words" sections (new strings in a batch file, English first; flag them for the copywriter and translator).
   - The kit scores case 10 by its paragraphs in order and its review-separately items.
2. Suggested kind: `FormImportKindView` preselects Health, Form or Consent from the words, with a "Suggested" badge, and she confirms.
3. Provenance: `FormImportQuestionSheet` shows the source snippet, the page and `optionsSource`. Add a kit test that every question's text and options appear in the read text.
4. Unit tests for the new pure types:
   - `FormLayoutCues`;
   - `FormLayoutFiles`;
   - `FormLayoutPhotos.split`, `purpose`, `isRequired`;
   - `FormLayoutLines.slashOptions`, `isStepCounter`;
   - `FormLayoutText.withRecognizedBoxes`;
   - `FormLayoutOrder.bandCuts`, `isCellRow`.
5. Device AI kit run: add a kit test to `FormImportCorpusAITests` with KIT-RULE/KIT-AI rows, then run `scripts/test.sh device 00008130-001068EE3491001C BelloHubTests/FormImportCorpusAITests`.
6. End to end against the emulator: PublicForm fixtures, then a Playwright fill with synthetic photo and file, then open the sealed answer in a Swift test, plus the consent signature.
7. D-rows (next after D214), DESIGN.md, the notes doc, screenshots (review with the source snippet, the consent path), fast tests, FormImportUITests, check-warnings. Then report to the coordinator.

**Next task after the kit: home-visit address.** New branch `flow/home-visit-address` from this branch's tip. The owner approved it; record a D-row.
- At booking, the client gives the address when the service is at her home.
  - Required when the professional works only at clients' homes.
  - "At [name]'s place" / "At my home" choice when both are possible.
- Fields:
  - street and number;
  - complement;
  - neighborhood if the country uses it;
  - city;
  - postal code;
  - notes.
- Formats are country-aware: format validation only, no maps or autocomplete on the web.
- Outside her area: a gentle note, never a block.
- The address travels only inside the sealed booking envelope, never in clear on the server or in logs.
- "Remember on this device" (localStorage) is off by default.
- App:
  - files the address on the client and the visit;
  - "Open in Maps" (Apple Maps; Google Maps or Waze if installed);
  - generic lock-screen text;
  - a reschedule with a new address updates the visit.
- Tests:
  - web unit and e2e;
  - server contract and emulator: sealed only;
  - app: filing, Maps, a UI test.
- Strings go to a batch file, English first.
- Merge the multi-device agent's branch (go-online minimums) before the app side.
- Screenshots: the web step and the app visit.

## Why

On 2026-12-07 the owner imported a 13-page fillable anamnesis (about 114 questions in 9 sections, subsections in one)
with Apple Intelligence. Four things went wrong:

1. A long read showed only an endless spinner.
2. The draft had 44 questions: the reader stopped at 10 pages and the model saw the first 120 lines in one call.
3. Sending it failed with "Couldn't create the link. Try again." The server log shows `createFormLink` answering
   `INVALID_ARGUMENT` (16:18 to 16:21, seven calls, each in under 20 ms, so the input schema refused it): many questions
   of a real anamnesis are longer than the 240 characters the contract allowed, and the app neither enforced the cap
   nor said what to change. `INVALID_ARGUMENT` was mapped to the generic "try again" although retrying can never help.
4. The draft was not faithful: sections lost, words rewritten, kinds guessed, photo requests and the professional's
   block mixed in with the client's questions.

Real documents vary a lot. The rules below are general; the acne PDF is one example among the corpus.

## The criteria (general rules)

Each fixture of the corpus is scored on every criterion (score = items that match the hand-written golden file / items
in it). Anything the importer cannot classify with confidence is **kept** and shown as "Review this" in the import
summary, with the reason. Nothing is ever dropped in silence: what does not become a question is listed under "Left
out" with its reason.

### C1 Structure

- Every section and subsection heading of the document becomes a section of the form, with its exact title, in order.
  Questions keep their order under their section.
- A heading is: a lettered or numbered line that is not a question and starts a new numbering ("A. …", "1. …" followed
  by "1. …"), a line in capitals or in bold that is short and has no question mark, or a short unnumbered line between
  two numbered runs (a subsection, level 2). The first heading-like line of the first page is the form's title.
- A yes/no table's header ("Do you have or have you had:") and a grid's header become a level-2 section over its rows.
- The form model, the link contract, the web page and the app editor carry sections: a question of kind `section`
  (wire `"kind": "section"`, `"section": { "level": 1 | 2 }`), never answered and never counted as a question.

### C2 Words

- Question and option texts are verbatim. Only whitespace and line breaks are fixed (a line broken by the page width is
  joined with one space; a word split by a hyphen at the end of a line is joined). No rewriting, summarizing or
  translating, by the rules or by the model: a model's text is accepted only when it is a substring of the document
  after whitespace folding; otherwise the document's text is kept.
- Numbering ("1.", "A.", "a)") is removed from question texts and kept in section titles.
- Instructions that only make sense on paper or in a PDF reader ("save the file", "Adobe Acrobat", "print", "fill in
  the blank fields", automatic summary boxes) are left out, as are repeated page headers and footers and page numbers.
  They are listed under "Left out" ("Page furniture", "PDF instruction").

### C3 Answer type comes from the document

- An empty box or a fill-in line is a text answer; a box taller than about two lines of text is a long text.
- A list of options is a choice question with the options verbatim and in order.
- Single or multiple: a fillable PDF's radio group is single; a checkbox group is multiple unless the wording makes the
  set mutually exclusive: yes/no/don't know sets, "to be arranged", scales, and options that answer an either-or
  question ("Was it gradual or all at once?"). Lists of symptoms, regions, products or methods are multiple. When
  neither the control nor the wording decides, the question is kept as multiple and flagged "Review this: one answer or
  several?" (the model may resolve it, C8).
- Field groups such as `campo_N_opcao_M` (any `<name>_<option word>_<n>`) are one question.
- A "Details:" / "Detalhes:" / "Detalles:" / "Dettagli:" line, or a text field named `*_detalhes`/`*_details`, after the
  options means the choice question also takes an optional details text (`asksDetails`).
- A table of rows with yes/no boxes ("Diabetes ☐ Yes ☐ No") is one yes/no question per row. A grid (rows × the same
  column headings) is one single-choice question per row with the column headings as options.
- "From 0 to 10", "0-10", "1 to 5" and the like are a scale: a single choice of the numbers, in order. Word scales
  ("mild / moderate / severe") are a single choice.
- A date line ("Date:", "Data de nascimento:", "__/__/____") is a date; a phone line a phone; an e-mail line an e-mail; a
  line asking for a number with a unit or "how many" with a short blank is a number. Text answers carry an input style
  (wire `"input": "long" | "date" | "phone" | "email"`; absent = short text).
- Name, phone, e-mail and address lines are kept (the document asks them) and flagged "Review this: the app already
  has this" so she may remove them.

### C4 Photos

- A question that asks the client to send or take photos becomes a photo request (kind `photo`), with the count and the
  labels the document gives ("one from the front and one of each side" → 3 photos: Front, Left side, Right side). A
  sentence that asks for optional extra photos ("if you have lesions on the chest, back or neck, send them if you are
  comfortable") becomes a second, optional request labelled with those regions.
- A question that asks whether she has photos ("Do you have photos from before…?") keeps its text question and gains an
  optional photo request.
- Limits: a request asks 1 to 6 photos; a form at most 20 photos and files (were 4 and 10). Labels are optional, at most
  one per photo, each up to 60 characters.

### C5 Signature

- A PDF signature field (`/Sig`), or a line such as "Signature", "Assinatura", "Assinatura do(a) cliente", "Firma",
  "التوقيع", becomes a signature step: kind `signature`, whose text is the declaration she signs, verbatim (the paragraph
  above the line, "I declare…"/"Declaro…"). Up to 4,000 characters. The client draws her signature on the page and
  types her name; the answer carries the drawing, the name and the SHA-256 of the exact words (`ConsentTextHash`), and
  is sealed inside the form's answer like every other answer.
- "Initials"/"Rubrica" lines are a short text; the date beside a signature is a date.

### C6 Professional-only blocks

- A block that starts with "For office use", "Professional use", "Preenchimento profissional", "Uso interno", "Para o
  profissional", "Solo para uso profesional", "Riservato al professionista", "للاستخدام المهني" and the like is never shown
  to the client. It becomes a field she fills in the client's record (`isForProfessional`): it is kept in her form,
  never published (`PublicForm` leaves it out) and shown in the answer's review for her to fill.

### C7 Completeness

- The import screen says what was found: "114 questions in 9 sections · 2 photo requests · 1 for you to fill · 3 to
  review". The draft's question count equals the document's.
- Anything not classified with confidence is flagged for her review (with the reason), never dropped in silence. A
  diagram to mark ("mark on the drawing") is kept, flagged, and offered as a photo request she can keep or remove.

### C8 Method

1. A fillable PDF is parsed deterministically first: PDFKit widgets give the type (text, checkbox, radio, signature),
   positions, heights and group names, paired with the text lines by position.
2. A PDF with a text layer but no fields: the same parser on the text lines and their geometry (boxes such as ☐, ( ),
   [ ] and fill-in underscores stand in for widgets; wide gaps split options on a line).
3. A scanned PDF, a photo or a scan: Vision OCR page by page (lines with their boxes), then the same parser.
4. A Word file: rendered to PDF in memory, then 2.
5. Two-column pages are read column by column.
6. The on-device model only resolves what stays ambiguous (one answer or several, the kind of an unclear line), in
   chunks per page or section that fit its context window (about 4k tokens: at most ~1,800 characters of document per
   call). Results are merged back by item id; a question can continue on the next page because chunks are made from
   the parsed items, not from pages. The model never writes words: its text is ignored unless it quotes the document.
7. Every Apple Intelligence call stays on the iPhone (docs/06); no clinical text leaves it.

### C9 Limits

- A real anamnesis must fit. Server, app and page share: 150 questions (sections not counted), 500 characters per
  question, 30 options of 200 characters, title 120, description 1,000, signature text 4,000, and the published form at
  most 512 KiB as JSON (a size test keeps a maximal link document well under Firestore's 1 MiB). The sealed answers of
  a form may take 192 KiB (was 64 KiB), still inline.
- The app enforces the same caps in the editor and in the import (a counter on the question field, a clear message on
  save and in the import summary), never a server refusal. A refusal the server still sends for the content
  (`INVALID_ARGUMENT`) says what to change, never "try again".
- Server and contract changes get emulator tests. Never deployed by this line.

### C10 Progress

- A determinate progress bar with a percentage above the main button while a document is read and built ("Reading page
  4 of 13 · 31%"), driven by pages and chunks processed. It can be cancelled, respects Reduce Motion, and never leaves an
  endless spinner on long work. One shared DesignSystem component (`TaskProgressBar`) used wherever the app reads a
  document (scan, photo, PDF, Word).

## Corpus

`BelloHubTests/Resources/FormImport/`: each fixture with a hand-written golden file `<name>.golden.json`. Synthetic and
generic, with no client data. The owner's PDF is kept with every typed value cleared.

| Fixture | Path | Shows |
|---|---|---|
| acne-fillable.pdf | fillable PDF | sections, subsections, checkbox groups, details, photo requests, professional block, PDF instructions |
| acne-scanned.pdf | OCR | the same document as images |
| consent-signature.pdf | fillable + /Sig | long declaration, signature, initials, date |
| intake-flat-en.pdf | text PDF | date, number, phone, e-mail lines, yes/no table |
| scan-es.png | OCR photo | Spanish, boxes, fill-in lines |
| word-it.docx | Word | Italian, headings, options in a list |
| two-columns-en.pdf | text PDF | two columns |
| yesno-table-pt.pdf | text PDF | one question per row |
| grid-es.pdf | text PDF | a frequency grid |
| scales-pt.pdf | text PDF | 0-10 and word scales |
| diagram-en.pdf | text PDF | "mark on the diagram" |
| office-use-en.pdf | text PDF | for office use only |
| continued-en.pdf | text PDF | a question that continues on the next page |
| arabic.pdf | text PDF | Arabic, right to left |
| messy-pt.pdf | text PDF | inconsistent numbering, unnumbered headings, options in the text |

Scores per fixture and per criterion are written by `FormImportCorpusTests` (deterministic path) and by the device run
(Apple Intelligence path) to `docs/agent-notes/form-import-fidelity-2026-12.md`.
