# Register, the saved visit, forms and answers on one line (D163)

Source of truth for the look: `design/prototype/formularios-r2-2026-12/index.html` (pages 1 to 9; "Rodada 1" drawings are only for comparison). Words there are drafts: keys stay, new ones go to the copywriter (`docs/plans/register-forms-strings.md`).
Builds on D158 to D161 and D164. Rules: `docs/plans/design-language.md`. Two deliveries, in this order.

## Delivery 1: Register, Saved, the visit

| # | Part | Detail |
|---|---|---|
| R1 | Line | Each field of `VisitFormStepView` is a dot on a line: filled, open or empty. Sections keep their order; their titles leave. Empty field shows its first options in gray ("Oily, dry, combination…"), never the word Add. |
| R2 | One open | Tapping a field opens it in place; one open at a time; the open one scrolls into view. Opening another closes it and keeps the value. Nothing is required to save a draft. |
| R3 | Options | Always a list with a check (native list look), one or several; "New option" and "Write more" at the end. No capsules, no blocks, here or in "How it went". Edit and delete an option as today (swipe, menu). |
| R4 | Last time | An empty field with a value in the last visit offers "Last time: Dry" with Use. Never fills by itself. Notes are never offered. |
| R5 | Bottom bar | "3/7", "Next: Technique" and Finalize. Orange is Next until all is filled, then Finalize. Finalize always works: missing needed fields are marked on the line ("Needed to finalize") and the bar counts them. |
| R6 | New field | A row under notes: name, how she answers (write, one option, several, number with unit), "always show for this service". Appears in place, open. Today's `NewRecordFieldRequest` flow stays. |
| R7 | Top | Client strip (opens About), service and plan with Change, allergy line, photo tiles Before / After / gallery, Dictate and Repeat the last one (with Undo) as today's actions in the new shape. |
| R8 | Products, writing, reaction | Products with quantity and unit in the list; writing sheet with Previous and Next; reaction opens what happened, severity and follow-up. |
| R9 | States | Choose the service first, no camera, draft not saved, locked after finalize, loading, large text, light. |
| S1 | Saved | Title, "you can edit until", photos, remember (one line), "What now" as a line of steps: book the return, send care, create the post, check-in, pending booking. Done steps show a check; steps that do not apply are not shown. |
| V1 | The visit | Same line, read only; round actions Compare, Post, Care, Return; draft, no day, corrected, follow-up, locked. |

## Delivery 2: forms

| # | Part | Detail |
|---|---|---|
| F1 | Answer | One page, no tabs: ring with the score (the last one in white), "3 points more than", her note for the range; answers on a line with "Before: …" under the ones that changed and points beside; Filter menu (all, only what changed, compare with). Remember, remembered, her note, Finish review, next answer. First answer, no points. |
| F2 | Forms | "To see" with faces and points, then her forms, templates with Use, archived. Empty, no Pro, archived. |
| F3 | Form page | Round actions Send, Test, Edit; answers and links in one line by month, Filter. Empty state. |
| F4 | Send | Share creates the link and opens the share sheet in one touch; creating, waiting, expired, offline, page offline. |
| F5 | Build | Each question shows its answers and points; one question; points ranges; test and its end. |

## Rules

- Nothing is lost: first write `docs/plans/register-forms-map.md` with every control and state of today's screens and where each goes.
- Saved data, drafts, templates, field keys, the 24-hour lock, corrections, Pro limits and the form link contract do not change. Only the screens change.
- One owner for the line (D161's `TimelineRow`): extend it, never copy it. Split before ~400 lines.
- Identifiers stay when the element stays; list and fix the rest in the UI tests in the same change.
- Contrast on the mist's worst frame, both themes; 14 localizations, right to left, AX5, snapshots for the line in each state. DESIGN.md in the same change.
- In the same change: docs/09-MOTION.md and the rows of docs/flows that describe these screens. Registering is `Icon.register` (clipboard and pen) everywhere (D167).
