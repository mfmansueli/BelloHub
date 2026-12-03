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

# Delivery 2: the forms (D163, F1 to F5)

The base is `design/prototype/formularios-r2-2026-12` (boards q6, q7, q7b, q8, q8b). Rules: nothing a person can do today
is lost; identifiers stay word for word (new ones are marked *new*); a control that moves keeps what it says and does.

## Answer (`Screens/Forms/Review/`, F1)

| Today | Identifier | New place |
|---|---|---|
| Header: who answered, when, form, To see / Reviewed / Version N | `formReview.header` | Avatar, serif name, "Form · day" with the state in words |
| Loading, failed (Try again), missing | `formReview.loading/.error` | Same |
| Points card per score: points of max, range, her note | `formReview.result.<id>` | The ring of the first score with range, change, note; other scores in a line under it |
| "Where the points come from" | `formReview.pointsRow` -> `formReview.points` | Tap on the ring, same sheet: counted, not counted, ranges, private |
| Compare row and why it cannot compare | `formReview.compareRow`, `.compareGap` -> `formReview.compare` | On the same page: change beside the ring, "Before: …" under an answer; "About the comparison" row opens today's sheet (versions, partial, skipped, removed, ranges changed, whole total); the gap keeps its words |
| No points: offer, Set up | `formReview.noPoints(.setUp)` | One line under the header |
| Answers card | `formReview.answers`, `.answer.<id>` | The line; "Before" in the forms color, points at the end |
| Only changed, compare with another answer | none | Filter menu: `formReview.filter(.<raw>)`, `formReview.compareWith.<id>` *new* |
| Remember one answer | `formReview.remember`, `.remembered.<key>`, `.seeAbout` | Link under an answer that fits no field yet; green "In the record" under a kept one; the same sheet, all its steps |
| Remember sheet: answer, field, why it does not fit, what it will say, source, new field, unchanged, failures, discard | `formRemember.*` | Same; only the look (serif title, list with radio) |
| Note, saved, unsaved question, save failed | `formReview.note/.noteSaved/.back/.discard`, alert | Note field at the end of the line; reviewed shows it as a card with Edit |
| Finish review / Save note, "Only you see this" | `formReview.finish` | The bar |
| Next answer | none | The bar after Finish: `formReview.next` *new*, any form's next one |
| Tab bar hidden, cannot be dismissed by swipe with a note | — | Same |

## Forms (`Screens/Forms/Library/`, F2)

| Today | Identifier | New place |
|---|---|---|
| Create form (toolbar), empty state create | `forms.createButton`, `forms.empty.create` | Same |
| Search, no match | `forms.noMatch` | Same |
| Pro ended card and See plans | `forms.ended(.seePlans)` | Card on top, rows say Pro and Read only |
| Counts failed, retry | `forms.counts.failed/.retry` | Same |
| Draft: Continue, Discard (question) | `forms.draft.<id>(.continue/.discard/.discard.confirm)` | Row with Continue; Discard in the long press and VoiceOver |
| Form row and its long press (test, edit, duplicate, archive, delete, restore) | `forms.form.<id>`, `forms.action.*` | Same, with the count badge of answers to see |
| Health form | `forms.healthRow` | First row under "Your forms" |
| Templates | `forms.template.<key>` | Side by side cards under "Templates", Use |
| Archived | `forms.archivedLink` -> `forms.archived.*` | Last row; same page |
| Archive question | `forms.archive.confirm` | Gone: archives at once, the toast has Undo; delete keeps its question |
| Delete question and what it removes | `forms.delete.confirm` | Same |
| New answers | none | "To see": faces with points `forms.toSee.<id>` *new*, "See all" `forms.toSee.seeAll` *new* opens Clients on To see |
| Home row | — | Same |

## Form page (`Screens/Forms/Page/`, F3)

| Today | Identifier | New place |
|---|---|---|
| Header, Pro lock, archived with Restore, loading, missing | `formPage.header/.sendLocked/.archived/.restore` | Same |
| Send, Test, Edit | `formPage.send/.test/.edit` | Round actions |
| Menu (duplicate, archive, delete, restore) | `formPage.menu`, `forms.action.*` | Same |
| Answers list with To see / All, See all, retry, empty | `formAnswers.*`, `formResponses.*` | One line by month with answers and links; the filter is the same menu (`formAnswers.filter.*`) with Links; See all keeps the old page for many |
| Links row, count, waiting | `formPage.links`, `formLinks.*` | In the line; the page of links stays, reached from the filter; a link row opens its page |

## Send (`Screens/Shared/FormLink/`, F4)

| Today | Identifier | New place |
|---|---|---|
| Choosing the client, search, loading, failed, not listed | `formSend.client*` | Same, on the mist |
| Choosing the form, no forms, not offered, Pro, create form | `formSend.choice.<id>`, `.createForm` | Same, on the mist |
| Create link, offline, page offline, no health form | `formSend.createLinkButton/.error/.notice` | "Share" creates the link and opens the share sheet in one touch |
| Copy, Share again, Cancel (question), See answer, Send another | `formLink.*` | Same; Copy and Cancel in the menu of Waiting |
| Steps: created, copied, shared, answered, expired | `formLink.step.<id>` | Same line |
| Address loading, retry, raced, reused, ending | `formLink.address*/.racedNotice/.reusedNotice/.endingNotice` | Same |

## Build and test (`Screens/Forms/Builder/`, `Test/`, F5)

| Today | Identifier | New place |
|---|---|---|
| Title, copy, details, language, Test, Save, Close | `formBuilder.*` | Same, on the mist; serif title |
| Read only, draft failed, returns, new version notices | `formBuilder.*` | Same |
| Questions, reorder sheet, add, template, duplicate, delete (question) | `formBuilder.question.<n>` ... | Each question a card that shows its answers and points |
| Question page: kind, answers, points, required, discard | `formQuestion.*` | Kind is a list with a check; answers with the points stepper |
| Points switch, scores, ranges, warnings | `formBuilder.pointsToggle`, `formIndicator.*` | Points card with Edit and a band of ranges |
| Saved page | `formSaved.*` | Same |
| Test: intro, question, review with Change, result, again, back and save | `formTest.*` | Same; options are a list with a check |
| Pro gate | `formsPro.*` | Same |

## Boards against the code, written while building

| Board | Drawn | Built, and why |
|---|---|---|
| q6 | Tab bar under the answer | Hidden, as today |
| q8 | Offline: "We send it when you are online" | Not built: nothing is sent later, the button says Try again |
| q8 | A link as a form's draft | A link only exists after Share |
| q8b | Test options as blocks | A list with a check (owner's answer list rule) |
| q7 | Archive asks | Archives at once with Undo |
| none | The form the client fills on the web | No board, so web/ changes nothing |
