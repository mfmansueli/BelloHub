# Form import fidelity, 2026-12-07 (flow/form-import-fidelity)

The owner's 13-page fillable acne anamnesis (114 questions) came in as 44 questions with an endless spinner, and its
form link failed with a generic "try again". Criteria C1-C10 are in docs/plans (the commit "Form import fidelity: the
criteria"); this note holds the cause, the scores and what is left.

## Why the link failed

The server's form schema (zod, createFormLink) refused any question over 240 characters and more than 10 photo/file
items with INVALID_ARGUMENT; the app mapped every server refusal to "try again". Fixed on both sides: caps raised
(docs/plans/forms-link-contract.md section 8), the app checks the caps before it asks (`.needsChanges`, nothing to
retry), a server refusal says it was refused (no retry offered), and the function logs the refused field paths.
Not deployed: the owner deploys functions and hosting.

## Scores, deterministic path (simulator, FormImportCorpusTests)

1.00 is right; "–": nothing of that criterion in the fixture. Questions are expected/found.

| Fixture | Questions (expected/found) | Review | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 | C10 | Mean |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| acne-fillable.pdf | 114/114 | 5 | 1.00 | 1.00 | 1.00 | 1.00 | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| acne-scanned.pdf | 114/121 | 32 | 0.25 | 0.50 | 0.69 | 0.33 | – | 0.50 | 0.28 | 1.00 | 1.00 | 1.00 | 0.62 |
| intake-flat-en.pdf | 10/10 | 4 | 1.00 | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| scan-es.jpg | 7/7 | 2 | – | 0.71 | 0.57 | – | 1.00 | – | 1.00 | 1.00 | 1.00 | 1.00 | 0.90 |
| word-it.docx | 6/6 | 1 | 1.00 | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| two-columns-en.pdf | 7/7 | 0 | 1.00 | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| yesno-table-pt.pdf | 6/6 | 0 | 1.00 | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| grid-es.pdf | 4/4 | 0 | 1.00 | 1.00 | 0.75 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 0.96 |
| scales-pt.pdf | 4/4 | 0 | – | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| diagram-en.pdf | 3/3 | 2 | – | 1.00 | 1.00 | 1.00 | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| consent-signature.pdf | 3/3 | 0 | 1.00 | 1.00 | 1.00 | – | 1.00 | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| office-use-en.pdf | 2/2 | 0 | 1.00 | 1.00 | 1.00 | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| continued-en.pdf | 12/12 | 0 | – | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |
| arabic.pdf | 4/4 | 0 | 1.00 | 0.75 | 1.00 | – | 1.00 | – | 1.00 | 1.00 | 1.00 | 1.00 | 0.97 |
| messy-pt.pdf | 7/7 | 0 | 1.00 | 1.00 | 1.00 | – | – | – | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |

## Scores on the iPhone 15 Pro (FormImportCorpusAITests, scripts/test.sh device)

Mean per fixture; RULE is the parser alone on the device, AI is the parser plus Apple Intelligence on what it flagged.
Fixtures where nothing was flagged never call the model, so both rows are the same.

| Fixture | RULE (device) | AI (device) | Asked the model | Time |
|---|---|---|---|---|
| acne-fillable.pdf | 1.00 (114/114) | 1.00 (114/114) | 5 | 3.4 s |
| acne-scanned.pdf | 0.64 (114/102) | 0.60 (114/97) | 26 | 12.1 s |
| intake-flat-en.pdf | 1.00 | 1.00 | 0 | – |
| scan-es.jpg | 0.98 | 0.98 | 0 | – |
| word-it.docx | 1.00 | 1.00 | 0 | – |
| two-columns-en.pdf | 1.00 | 1.00 | 0 | – |
| yesno-table-pt.pdf | 1.00 | 1.00 | 0 | – |
| grid-es.pdf | 0.96 | 0.96 | 0 | – |
| scales-pt.pdf | 1.00 | 1.00 | 0 | – |
| diagram-en.pdf | 1.00 | 1.00 | 0 | – |
| consent-signature.pdf | 1.00 | 1.00 | 0 | – |
| office-use-en.pdf | 1.00 | 1.00 | 0 | – |
| continued-en.pdf | 1.00 | 1.00 | 0 | – |
| arabic.pdf | 0.61 | 0.61 (no model for Arabic) | 2 | – |
| messy-pt.pdf | 1.00 | 1.00 | 0 | – |

acne-scanned, per criterion (C1..C7): RULE 0.58 0.59 0.80 0.00 – 0.50 0.24; AI 0.75 0.60 0.80 0.00 – 0.00 0.25.
The model turned 4 flagged lines into sections (2 were real headings, C1 up; 2 were OCR fragments of questions) and
left 2 OCR garbage lines out (both listed under left out), so the question count fell 102 to 97. C6 fell from 0.50
to 0.00 on this fixture; not traced yet (the office block's item matched by its OCR words, which differ per run).

## What these numbers say

- A real PDF (the owner's case) is exact on both paths: 114/114, every section, type, photo request and office item.
- Scans depend on Vision OCR, and the device reads differently from the simulator: acne-scanned finds 121 lines on the
  Mac and 102 on the iPhone; the Arabic scan loses "لا" and "مختلطة" on the iPhone (its layout is printed by the test
  as AI-LAYOUT). The parser keeps what OCR gives; it cannot bring back what OCR dropped.
- The model only re-decides flagged items and never writes words (C2 holds by construction). On clean documents it
  is never asked. On a poor scan it helps headings and hurts fragments; every item it changes stays visible in the
  review as "Check this" or under left out, never silently gone from her view.

## Follow-ups of 2026-12-07 (D212 to D214)

- **Progress (D212):** the bar with step and percent sits right above the orange button, which reads Stop while the
  file is read and while the model checks the draft. The UI test checks the bar ends above Stop with under 40 pt
  between them (`build/shots/form-import/import-reading.png`).
- **Scans (D213):** `VisionLayoutReader.Strategy` measured on the iPhone 15 Pro (corpus pictures):

  | Fixture | text (line reader) | documents | combined | Score (all three) |
  |---|---|---|---|---|
  | acne-scanned (13 pages) | 3.3 s, 13 unsure lines | 3.0 s, 46 unsure | 5.7 s, 47 unsure | 0.69, 114/102 |
  | scan-es | 0.1 s, 2 unsure | 0.1 s, 4 | 0.3 s, 4 | 0.98 |
  | arabic | 0.1 s, 2 unsure | 0.1 s, 2 | 0.3 s, 2 | 0.61 (the device OCR loses Arabic words) |

  Same words and scores, so the line reader stays the app's. A line under 0.6 confidence is marked misread: never put
  to the model, never made a heading or left out; it stays a question to check.
- **C6 on the scan (traced):** OCR made "Preenchimento profissional: Registrar ..." taller, so the parser called it a
  section and its lowercase continuation became an unclear professional line that the model called an instruction
  (left out). Now a recognized line with words after a label colon is no heading, a heading keeps the professional
  mark, and a short line with no full stop that the model calls an instruction becomes a heading. acne-scanned C6:
  0.00 -> 1.00 (rules and Apple Intelligence).
- **Device rows after the follow-ups:** acne-fillable RULE 1.00 / AI 1.00; acne-scanned RULE 0.69 / AI 0.69 (asked
  23; it still leaves out two continuation lines of the medication question, "anticoncepcionais, ..." and
  "espironolactona, ..."); scan-es 0.98 / 0.98; arabic 0.61 / 0.61.
- **Her block (D214):** filled in on the client's answer (`FormOfficeCard`), saved sealed in `FormResponse.officeAnswers`.

## Left for later

- OCR on scans (Vision with a higher recognition level per region, or a second pass on low-confidence lines).
- C6 in the answers: the office block is hidden from the client and kept for her, but filling it in from the
  received answers is not built.
- The new strings (w10-form-import.json, web cl10.*) are drafts: copywriter and translator passes are due.
