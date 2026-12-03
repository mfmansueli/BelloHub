# Register, Saved, the visit: where everything goes (D163, delivery 1)

Every control, message and state of today's screens, read in the code on 2026-12-03, and its place in the new look.
Saved data, drafts, field keys and identifiers stay. "Same" means the same control, words and rule. Delivery 2 (forms)
has its own map.

## Register (`Screens/Treatment/Steps/VisitFormStepView.swift` and `Form/`)

| Today | Identifier | New place |
|---|---|---|
| Close, with its questions (keep, delete asked twice, stay; try again, leave, stay when not saved) | `treatmentFlow.register.cancelButton`, `.keepButton`, `.discardButton`, `.stayButton`, `treatmentFlow.unsaved.*` | Same: top left |
| Title and auto-save words under it | nav subtitle | Same |
| Menu | none | New, top right: Dictate, Repeat the last one, Choose what to repeat, Delete draft (`treatmentFlow.register.menu`) |
| Client strip, opens About | `visitForm.client` | Face and name at the top, with what to be careful about under it in red; a tap opens About |
| Service | `visitForm.servicePicker` | Pill under the name with a chevron; opens today's sheet |
| Service sheet: list, long press Edit and Delete, No service, New service, booking (choose, unlink, none), day and time | `visitService.doneButton`, `visitForm.service.*`, `treatmentFlow.booking.*`, `visitForm.date` | Same sheet; the day is also said beside the service |
| Plan | `visitForm.planPicker`, `visitForm.plan.*` | Pill under the service; same sheet |
| Choose the service first | none | The services as a list on the page, until one is chosen (R9) |
| Locked line, Open details, Done | `visitForm.lockedNotice.openDetailsButton`, `treatmentFlow.form.doneButton` | Same line; Done in the bottom bar |
| Five failures with action and dismiss | `treatmentFlow.failure(.action)` | Same |
| Nothing heard | `treatmentFlow.register.heardNothing` | Same, under the actions |
| Dictate | `treatmentFlow.register.voiceButton` | Same button under the photos, and in the menu |
| Repeat | `treatmentFlow.form.reuseButton` | Card: one touch repeats the default parts, with Undo. Choose what to repeat opens today's sheet (`reuseVisit.*`) |
| Photos: take, library, menu of each (kind, who sees it, delete with Undo), processing, third photo, progress | `treatmentFlow.photos`, `.takeButton`, `.libraryButton`, `.row.<id>`, `.deleteButton` | Two tiles, Before and After; others in the same grid; the library beside; same menu |
| Signed consent line | `treatmentFlow.photos.consent` | Same, under the tiles |
| No camera | camera notice | Same notice, in the camera |
| Section titles | `visitForm.section.profession/.result/.guidance` | The titles leave (R1), and their identifiers with them; the whole line is `visitForm.line` |
| A field and its label, required mark | `treatmentFlow.form.field.<key>` | One row of the line; the row that opens it is `visitForm.row.<key>` (new) |
| Text field | `treatmentFlow.form.field.<key>` | In the open row, with keyboard Previous and Next |
| Number with unit, stepper, number error | `treatmentFlow.form.error.number` | In the open row |
| One option, several, quick answers, products, yes or no | `….option.<word>`, `….<option>`, `….options` | List with a check in the open row (R3); ids of the options stay |
| New option (save for next time), edit and delete an option | `….addOption`, `optionAdd.*`, `optionChips.renameButton/.deleteButton` | Last row of the list; edit and delete by swipe or long press, with today's questions and messages |
| Own words beside a list | `treatmentFlow.form.field.<key>` | "Write more", the last row of the list |
| Missing notice and mark | `visitForm.missingNotice`, `visitForm.required.missing.<key>` | Mark in the row ("Needed to finalize"); the bar says how many; the notice stays above the line |
| Nothing to save | `treatmentFlow.form.emptyError` | Same line, above the bar |
| New field | `visitForm.newField`, `newRecordField.*` | Row under the notes; same sheet flow; the new field opens in place |
| Edit or delete the field she made | More, Record | Also long press on its row |
| More fields | `treatmentFlow.form.moreFields` | Last row of the line |
| How it went | `treatmentFlow.form.result(.<raw>)` | Row "How it went", list with a check |
| Reaction | field | Opens with Reaction: what happened (the field), How strong, Follow up |
| Come back in: weeks, none, a date, own words, service default | `treatmentFlow.next.weeks(.<n>/.none)`, `.note`, `.date` | Row "Come back in", list with a check, then the date and the words |
| Draft not saved, Try again | `visitForm.autosave`, `.retry` | Same line |
| Finalize, Save changes | `treatmentFlow.form.saveButton` | Same id, right side of the bar |
| How much is filled, next field | none | Left side of the bar: `visitForm.nextField` (new) |
| Loading, error, client gone | `treatmentFlow.loading/.error/.missing(.closeButton)` | Same, on the mist |

## Dictate (R10)

| Today | Identifier | New place |
|---|---|---|
| Listening: time, words, wrap-up, cancel, finish | `treatmentFlow.listening.*` | Same, on the mist |
| Organizing: progress, cancel, by hand, retry, keep as notes | `treatmentFlow.organizing.*` | Same, on the mist |
| Review: Use or Don't use, rejected, not mentioned, nothing kept, save | `treatmentFlow.review.*` | A line; each answer is a list of two with a check; same ids |

## Saved (`Steps/SavedStepView.swift`)

| Today | Identifier | New place |
|---|---|---|
| Seal, title, until when it can be edited | `treatmentFlow.saved`, `.lock` | Same, serif title, service and client under it |
| Photos | none | New: the pair, two tiles |
| Remember | `rememberAlways.*` | One line; opens today's list (every suggestion, own words, Undo, See) |
| Pending booking: complete, failed, try again | `.completeBooking`, `.completeBookingError` | Card on top, with its failure |
| Create post, send care, book, report reaction, remind tomorrow | `.createPost`, `.sendAftercare`, `treatmentFlow.next.bookButton`, `.logReaction`, `.remindTomorrow/.reminded` | "What now", a line; done steps show a check when the app knows |
| Recap | `.summary(.<id>)` | Folded under the steps (`treatmentFlow.saved.summaryToggle`, new) |
| Open, Done | `.historyButton`, `.doneButton` | The bar: Open and Done |

## The visit (`Records/Visit/`)

| Today | Identifier | New place |
|---|---|---|
| Menu: remember, report reaction, add correction, set the day, link booking | `visitDetail.menu*`, `visitDetail.linkBooking.<id>` | Same |
| Day, add-ons, state, set the day line | `visitDetail.day/.addOns/.state/.setDayInline` | Under the serif title; "Set the day" a row |
| Plan | `visitDetail.plan` | Under the title |
| Fields, result, next visit, private lock, corrected mark | `visitDetail.fields.*`, `visitDetail.field.<id>` | The line, read only |
| Complete, Continue, Correct | `visitDetail.continueButton/.completeButton` | Draft: the bar. Else: beside "What was done" |
| Use as base and why not | `visitDetail.reuseButton` | Same, at the end |
| History of changes | `visitDetail.history` | Same, under the line |
| Photos: open, kind, who sees, add, compare, post, privacy note | `visitDetail.photosCard/.photo.<id>/.addPhoto/.comparePhotos/.createPost` | Pair as a cover; grid under the line; Compare and Post are round actions |
| Care, Return | none | Round actions (`visitDetail.careButton`, `visitDetail.returnButton`, new) |
| Incidents, report, documents | `visitDetail.links/.reportIncident/.document.<id>` | Rows "After the visit" |
| Loading, missing, error, retry | `visitDetail.loading/.missing/.error/.retryButton` | Same |

## Reaction and correction

| Today | Identifier | New place |
|---|---|---|
| Report (the severity is a list, `incident.severity.<raw>` new, and `incidentDetail.edit.severity.<raw>`): client, symptoms, severity, area, action, visit, notes, follow-up, needs a choice, lock note, save error | `incident.*` | The line; options are lists with a check |
| Saved page: Book a check-up, Done | `incident.saved/.bookCheckButton/.doneButton` | Same |
| Detail and its edit | `incidentDetail.*` | The line, read only; same actions |
| Correction: field, new value, reason, problem, save error, discard question | `recordHistory.correction.*` | Same; the reasons (and the field) are a list with a check |
