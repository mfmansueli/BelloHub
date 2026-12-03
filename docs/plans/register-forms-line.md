# Register, the saved visit, forms and answers on one line (D163)

Source of truth for the look: `design/prototype/formularios-r2-2026-12/index.html` (pages 1 to 9; "Rodada 1" drawings are only for comparison). Words there are drafts: keys stay, new ones go to the copywriter (`docs/plans/register-forms-strings.md`).
Builds on D158 to D161 and D164. Rules: `docs/plans/design-language.md`. Two deliveries, in this order.

## Delivery 1: Register, Saved, the visit

| # | Part | Detail |
|---|---|---|
| R1 | Line | Each field of `VisitFormStepView` is a dot on a line: filled, open or empty. Sections keep their order; their titles leave. Empty field shows its first options in gray ("Oily, dry, combination…"), never the word Add. |
| R2 | One open | Tapping a field opens it in place; one open at a time; the open one scrolls into view. Opening another closes it and keeps the value. Nothing is required to save a draft. |
| R3 | Options | Always a list with a check (native list look), one or several; "New option" and "Write more" at the end. No capsules, no blocks, here or in "How it went". Edit and delete an option as today (swipe, menu). Return uses the same list: "Come back in" 1, 2, 3, 4, 6, 8 weeks, a date, or her own words, as today. A UI test edits and deletes an option by touch in the new list (the owner found delete broken on 2026-11-30). |
| R4 | Last time | An empty field with a value in the last visit offers "Last time: Dry" with Use. Never fills by itself. Notes are never offered. |
| R5 | Bottom bar | "3/7", "Next: Technique" and Finalize. Orange is Next until all is filled, then Finalize. Finalize always works: missing needed fields are marked on the line ("Needed to finalize") and the bar counts them. One thin bar only, the count; nothing else shrinks on scroll unless the board draws it. Finalize with nothing filled keeps today's line that says what is needed. The amber bar of the board is the "Needed" count. |
| R6 | New field | A row under notes: name, how she answers (write, one option, several, number with unit), "always show for this service". Appears in place, open. Today's `NewRecordFieldRequest` flow stays. All five kinds of today stay (text, one option, several, number with unit, yes or no). A new field can be edited and deleted from the form. |
| R7 | Top | Client strip (opens About), service and plan with Change, allergy line, photo tiles Before / After / gallery, Dictate and Repeat the last one (with Undo) as today's actions in the new shape. Kept, each with its place: day and time of the visit, the booking it belongs to, edit and delete of a service, choose what to repeat (its sheet), the photo menu, the third photo, the "progress" kind, the consent line, and the close questions (keep the draft, delete asked twice, stay, not saved). From a booking the service is already chosen. The menu of the board holds today's items. |
| R8 | Products, writing, reaction | Products with quantity and unit in the list; writing sheet with Previous and Next; reaction opens what happened, severity and follow-up. Quantity and unit are written inside the product's text: saved data does not change. "How strong" and "Follow up" make the visit's Incident when it is saved, as Report a reaction does today. |
| R9 | States | Choose the service first, no camera, draft not saved, locked after finalize, loading, large text, light. Draft not saved is a line with Try again, not a toast (D145-26). No camera uses today's camera notice. **The allergy line never leaves, at any text size.** "Locked" here means the 24 hours passed, not Face ID. |
| R10 | Dictate | Listening, Organizing and Review keep what they do today and take the new look (line, list with check, bottom bar). There is no drawing: start from the Register boards. |
| S1 | Saved | Title, "you can edit until", photos, remember (one line), "What now" as a line of steps: book the return, send care, create the post, check-in, pending booking. Done steps show a check; steps that do not apply are not shown. Also kept: report a reaction, remind tomorrow, recap, a failed booking with its Try again, the remember list. A check mark shows only what the app knows (return booked, care sent from here, post saved); a step the app cannot know stays without one. The sentence "No photos: the post does not appear" is not shown: the step is simply absent. |
| V1 | The visit | Same line, read only; round actions Compare, Post, Care, Return; draft, no day, corrected, follow-up, locked. Also kept: menu, repeat this visit, change history, documents, set the day, private lock, errors. Care needs a booking today: without one it opens Message. "Locked" = 24 hours passed. |
| V2 | Report a reaction, reaction detail | Same fields, same data; options as lists with a check; the line for what happened, severity and follow-up. Photos, reminder and resolve stay. |
| V3 | Correction | Reason and text as today; the reasons are a list with a check. |

## Delivery 2: forms

| # | Part | Detail |
|---|---|---|
| F1 | Answer | One page, no tabs: ring with the score (the last one in white), "3 points more than", her note for the range; answers on a line with "Before: …" under the ones that changed and points beside; Filter menu (all, only what changed, compare with). Remember, remembered, her note, Finish review, next answer. First answer, no points. Also kept: several scores (one ring each, or a list), versions, why an answer cannot be compared, unsaved note, save failed, "Where the points come from", all the steps of Remember (its sheet stays). The tab bar stays hidden, as today. |
| F2 | Forms | "To see" with faces and points, then her forms, templates with Use, archived. Empty, no Pro, archived. Also kept: search, drafts, the health form, long press, Undo, errors. "See all" opens Clients on To see; no new screen. |
| F3 | Form page | Round actions Send, Test, Edit; answers and links in one line by month, Filter. Empty state. Also kept: every item of today's menu and every state of a link (waiting, opened, answered, expired, canceled). |
| F4 | Send | Share creates the link and opens the share sheet in one touch; creating, waiting, expired, offline, page offline. Also kept: Copy, cancel, reuse of an open link, answered, ending soon, choosing the client and the form, and the sentence of context of every link (D148). Offline: "Try again" and no promise to send later. The menu of Waiting holds Copy, Share again and Cancel. |
| F5 | Build | Each question shows its answers and points; one question; points ranges; test and its end. Also kept: description, language, reorder, notices, points hint (`formBuilder.points.hint`), saved page, test review. In the test the options are lists with a check, not blocks. The mist is on these pages as on the others, still while she types. |

## Rules

- The full list of what exists today, with the place it was found, is `docs/plans/register-forms-audit.md` (second check, 2026-12-03). Every "NOT IN THE PLAN" there has its row above or in the map.
- Nothing is lost: first write `docs/plans/register-forms-map.md` with every control and state of today's screens and where each goes.
- Saved data, drafts, templates, field keys, the 24-hour lock, corrections, Pro limits and the form link contract do not change. Only the screens change.
- One owner for the line (D161's `TimelineRow`): extend it, never copy it. Split before ~400 lines.
- Identifiers stay when the element stays; list and fix the rest in the UI tests in the same change.
- Contrast on the mist's worst frame, both themes; 14 localizations, right to left, AX5, snapshots for the line in each state. DESIGN.md in the same change.
- In the same change: docs/09-MOTION.md and the rows of docs/flows that describe these screens. Registering is `Icon.register` (clipboard and pen) everywhere (D167).
- The builder attaches to the report a list of each board and the screen that builds it, with every difference and why.
- The words `treatmentFlow.*`, `form*` and `visitDetail.*` of the ids stay exactly as they are.

## Tests of each delivery

| Delivery | UI suites in the round |
|---|---|
| 1 | TreatmentFlowUITests, CameraUITests, PhotoFramingUITests, VisitRememberUITests, MotionUITests, CreateAndDeleteUITests, ClientKitUITests, RecordUITests, ClientRecordUITests, RecordPhotosUITests, MailboxFlowUITests |
| 2 | FormsUITests, FormPageUITests, FormSendUITests, FormAnswerReviewUITests, FormsReviewUITests, ProTestingUITests |
| Later, once, with the audit | TreatmentFlowAuditUITests, RecordAuditUITests, SheetSurfaceAudit, VisitShotsUITests, PerformanceUITests, the capture walks |
