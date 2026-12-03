# What exists today and what is drawn (second check, 2026-12-03)

Read only. Part 1 lists every control of the screens D163 rebuilds; part 2 the boards. The answers to the open rows are in register-forms-line.md.

# Second audit, 2026-12-03 (read only)

Code lines: `w6-photos` (flow/phone, 831fdbde) unless a branch is named. Screens are under `BelloHub/Screens/`.
"Plan" = `docs/plans/register-forms-line.md`. "NOT IN THE PLAN" means no row keeps it by name. The general rules on line 34 ("Nothing is lost: first write the map") and line 37 ("Identifiers stay when the element stays") cover all of it on paper. The map file does not exist yet, so the rows below are what it must hold.

# Part 1. Forgotten controls

## 1.1 Register (Treatment/Steps/VisitFormStepView.swift = VF)

| Today | Id and line | Plan | Sentence to add |
|---|---|---|---|
| Close, and its questions: keep draft, delete draft (asks twice), stay; unsaved: try again, leave, stay | `treatmentFlow.register.cancelButton` VF:39; `treatmentFlow.keepButton/.discardButton/.stayButton`, `.unsaved.*` TreatmentFlowHost.swift:155-183 | NOT IN THE PLAN | R7: Close stays on the left and asks the same questions as today (keep, delete with its second question, stay; and try again, leave, stay when the draft could not be saved). |
| Auto-save words and line with Try again | `visitForm.autosave`, `.retry` | R9 "draft not saved" (the failure only) | R9: the subtitle keeps every auto-save word. The failure is a line in the form with Try again (D145-26), not a toast; the canvas toast is not built. |
| Client strip | VF:109 | R7 | - |
| Service sheet: radio list, long press Edit and Delete, "No service", "New service" | `visitForm.servicePicker` VF:129; VisitServiceSheet.swift:64-77 | R7 says only "with Change"; R9 "choose the service first" | R7: Change opens today's service sheet whole: search, Edit and Delete, No service, New service. |
| Link to a booking: which one, or none | `treatmentFlow.booking.linked/unlink/choice.<id>/none` VisitServiceSheet.swift:84-101 | NOT IN THE PLAN | R7: the booking this visit belongs to stays in the service sheet (choose, unlink, none). |
| Day and time of the visit | `visitForm.date` VisitServiceSheet.swift:109-125 | NOT IN THE PLAN | R7: day and time of the visit are shown beside the service and change in the same sheet. |
| Plan sheet | `visitForm.planPicker` VF:134, `visitForm.plan.<id>/.none` | R7 | - (not drawn in the canvas) |
| Locked line, open details, Done | `visitForm.lockedNotice.openDetailsButton` VF:149, `treatmentFlow.form.doneButton` VF:240 | R9 "locked" | R9: the locked form keeps "Open details" and Done. |
| Five failures: save, photo, delete, organize, reuse, with action and dismiss | `treatmentFlow.failure(.action)` | Only save | R9: all five failures keep their words, action and dismiss. |
| "We heard nothing" after dictating | `treatmentFlow.register.heardNothing` VF:164 | NOT IN THE PLAN | R7: "Nothing was heard" stays under Dictate. |
| Dictate and its three screens: Listening (time, words, wrap-up, cancel, finish), Organizing (cancel, write by hand, retry, keep as notes), Review (Use / Don't use, rejected, not mentioned, save) | `treatmentFlow.register.voiceButton` VF:204; Steps/ListeningStepView, OrganizingStepView, ReviewStepView; capsules ReviewCard.swift:32-39 | R7 names Dictate; the three screens: NOT IN THE PLAN. Dictate is in no r2 board | New row R10: Listening, Organizing and Review keep every control and id; the Review answers become a line with a check instead of the two capsules; the mist goes behind Listening. |
| Repeat: choose which parts (notes, care and next-visit note can be chosen), "never copied" note | `treatmentFlow.form.reuseButton` VF:214; Records/Visit/ReuseVisitSheet; parts in Records/Support/VisitReuse.swift:13-21, defaults :44 | R7 "Repeat the last one (with Undo)" | R7: one touch copies today's default parts (VisitReuse.swift:44) with Undo; "Choose what to repeat" in the same menu keeps the sheet with every part. |
| Photos: take, library, menu of each photo (kind, who sees it, delete with Undo), processing line, more than two, kind "progress" | `treatmentFlow.photos.takeButton/.libraryButton/.row.<id>`; kinds Models/Record/PhotoKind.swift:7-9 | R7 "photo tiles Before / After / gallery" | R7: a third photo and any "progress" photo get a tile in the same row; a tap on a photo opens today's menu (kind, who sees it, delete with Undo); the processing line stays. |
| Signed photo consent line | `treatmentFlow.photos.consent` | NOT IN THE PLAN | R7: the signed consent line stays under the tiles. |
| More fields | `treatmentFlow.form.moreFields` VF:340-353 | NOT IN THE PLAN | R1: fields hidden for this service stay behind "More fields" at the end of the line. |
| How it went | `treatmentFlow.form.result.<raw>` | R3 | - |
| Return: weeks, own date, own words, "no return", service default | `treatmentFlow.next.weeks/.date/.note` VisitNextSessionPicker | NOT IN THE PLAN (drawn as "Voltar em") | R3: "Come back in" is a list with a check (weeks, no return, a date) and its own words; the service's default is offered, as today. |
| Add option with "save for next time" | OptionAddSheet | R3 "New option" | R3: New option keeps the "save for next time" switch and today's messages (saved, deleted, at least two, failed). |
| Yes/no field and number error | FieldKind `yesNo` Models/Business/RecordFieldKind.swift:12-20; `treatmentFlow.form.error.number` | R6 lists 4 kinds of answer; yes/no is missing | R6: five kinds: write, one option, several, number with unit, yes or no. The sheet keeps "appears in these services" and the options list. |
| Missing fields notice and marks | `visitForm.missingNotice` VF:184, `visitForm.required.missing.<key>` | R5 | - |
| "Nothing to save" | `treatmentFlow.form.emptyError` VF:93-95 | Conflicts with R5 "Finalize always works" | R5: Finalize on a form with nothing in it says "nothing to save", as today. |
| "Save changes" when already finalized | `treatmentFlow.form.saveButton` VF:248 | NOT IN THE PLAN | R5: within the 24 hours of a finalized visit the button says Save changes. |
| Loading, error with retry, client missing | `treatmentFlow.loading/.error/.missing(.closeButton)` | R9 "loading" only | R9: error with Try again and "this client is gone" stay. |
| Menu on the top right of every Register board | none today | NOT IN THE PLAN | R7: say what the menu holds (Repeat, Choose what to repeat, Dictate, Delete draft) or leave it out. |
| Products: quantity and unit (R8) | Products are plain text today: `productsUsed: [String]` Models/Record/TreatmentRecord.swift:51, saved joined by a new line RecordCorrectableField.swift:42 | R8 says to add; line 35 says saved data does not change | R8: quantity is written inside the product's text ("Serum, 2 ml"), so saved data does not change. A real quantity field needs an owner yes. |
| Reaction: severity and follow-up (R8) | The visit has one text; severity and follow-up live in `Incident` (Models/Record/Incident.swift:11-25) | R8 adds both; conflicts with line 35 | R8: the reaction opened in the form writes the text, and "How strong" and "Follow up" make or change the visit's Incident on save (not a new record field). |

## 1.2 Saved (Treatment/Steps/SavedStepView.swift, SavedNextSteps.swift)

| Today | Id | Plan | Sentence to add |
|---|---|---|---|
| Report a reaction | `treatmentFlow.saved.logReaction` | NOT IN THE PLAN | S1: "Report a reaction" stays as a step when there was one. |
| Remind me tomorrow | `.remindTomorrow/.reminded` | NOT IN THE PLAN | S1: "Remind me tomorrow" stays in the end bar. |
| Recap of what was written | `.summary(.<id>)` :214-232 | NOT IN THE PLAN | S1: the recap stays, folded, under the steps. |
| Complete the booking failed, retry | `.completeBookingError` :43-48 | NOT IN THE PLAN | S1: a pending booking that could not be completed keeps its message and Try again. |
| Remember: several suggestions, write your own, Undo, See | RememberAlwaysCard.swift, RememberAlwaysChips.swift, RememberWriteSheet.swift | S1 "remember (one line)" | S1: the line opens today's list (every suggestion, write your own, Undo, See). |
| Send care only when there is a booking | `.sendAftercare` | S1 "steps that do not apply are not shown" | - |
| "Return booked", "Care sent" done marks | The app does not know them today | S1 "done steps show a check" | S1: booked = the client has a later booking; sent = she opened the message from this visit (kept on this phone). Say which. |
| Check-in step for any visit | Today only after a reaction | S1 "check-in" | S1: say the rule: check-in for every visit, or only after a reaction. |
| History, Done, lock line, recap ids | `.historyButton/.doneButton/.lock` | Not named | S1: "Open" keeps `treatmentFlow.saved.historyButton`. |

## 1.3 Visit detail (Records/Visit/*)

| Today | Id | Plan | Sentence to add |
|---|---|---|---|
| Menu: remember, report reaction, add correction, set day, link booking | `visitDetail.menu(.remember/.linkBooking)`, `visitDetail.linkBooking.<id>` | V1 names none | V1: the menu keeps its five items. |
| Use this visit again, and why it can't | `visitDetail.reuseButton`, lockedNote | NOT IN THE PLAN | V1: "Use as base" stays at the end. |
| Change history | `visitDetail.history` | NOT IN THE PLAN | V1: the change trail stays under the line. |
| Documents, signed or not | `visitDetail.document.<id>` | NOT IN THE PLAN | V1: documents stay as rows. |
| Plan row, add-ons, day, state, set-day line | `visitDetail.plan/.addOns/.day/.state/.setDayInline` | Only "no day" | V1: plan, add-ons and state stay under the title. |
| Set the day: reason, problem | `visitDay.picker/.reason/.problem/.cancel/.save` | NOT IN THE PLAN | V1: the set-day sheet stays (reason when locked). |
| Field: private lock, copy text, corrected mark | `visitDetail.field.<id>` | Only "corrected" | V1: a private field keeps its lock, text can be copied. |
| Photos: open, kind, who sees, add, compare, post | `visitDetail.photo.<id>/.addPhoto/.comparePhotos/.createPost` | V1 round actions | V1: the photo menu (kind, who sees it) and the privacy note stay. |
| Incidents list, report | `visitDetail.links`, `.reportIncident` | Only "follow-up" | V1: every incident is a row with its state. |
| Complete / add or correct | `visitDetail.completeButton` | Canvas "Corrigir" in the header | V1: one button: Continue (draft), Complete, Correct (locked). Keep `visitDetail.completeButton`. |
| Loading, missing, error, action error | `visitDetail.loading/.missing/.error/.retryButton` | NOT IN THE PLAN | V1: loading, missing, error with Try again and the action's error stay. |
| "Locked" | Two meanings: 24 hours (RecordLockPolicy) and Face ID (drawn) | V1 "locked" | V1: "locked" = 24 hours passed, only corrections. The Face ID board is the vault lock; the same screen as today. |

## 1.4 Incident and correction

No row in the plan for either screen. Only `new-look-everywhere.md` L1 changes their option chips.

| Screen | Ids that must stay | Sentence to add |
|---|---|---|
| Report a reaction (IncidentContentView.swift) | `incident.closeButton/.saveError/.form/.clientName/.symptom.*/.severityPicker/.area.*/.areaPicker/.action.*/.visitPicker/.notesField/.followUpToggle/.saveButton/.saved/.bookCheckButton/.doneButton` | New row V2: report a reaction: options as lists with a check; every field, the visit picker, the "needs a choice" note, the lock note, saved page with Book a check-up and Done stay. |
| Reaction detail (IncidentDetailContentView.swift) | `incidentDetail.*` (edit, message, book check-up, lock line, save error, loading, missing) | V2 (same row): the detail uses the same line, read only. |
| Correction (RecordCorrectionSheet.swift:73) | `recordHistory.correction.form/.fieldPicker/.newValueField/.saveButton/.problem/.saveError/.discardField` | New row V3: correction: field, new value, reason (the three quick ones as a list), problem, save error and the discard question stay. |

## 1.5 An answer (Forms/Review/*)

| Today | Plan | Sentence to add |
|---|---|---|
| Several scores in one form (`formReview.result.<id>`) | F1 draws one ring | F1: one ring per score, the first big, the others in a line. |
| Version of the form; why it can't be compared (first answer, other questions, version missing) | Only "first answer" | F1: each reason why there is no comparison keeps its own words. |
| Reworded, removed, skipped questions, range changed, partial, whole total (compare sheet) | NOT IN THE PLAN | F1: every comparison note stays, under the question or at the end. |
| Points sheet: counted, not counted, ranges, private | "ring, points beside" | F1: tap the ring to see what counted, what did not and the ranges, as today. |
| Her note: unsaved question on back, saved, failed | "her note" | F1: leaving with an unsaved note asks; saving can fail and says so. |
| Finish review becomes "Save note" when reviewed | F1 | F1: a reviewed answer says Save note. |
| Remember sheet: choose which answer, choose field with the reason it fits, new field, no field, edit the value (before and after), source page, unchanged, changed elsewhere, confirm, discard (`formRemember.*`) | "Remember" | F1: the Remember sheet keeps every step and id; only its look changes. |
| "Only you see this", see About, loading, error | NOT IN THE PLAN | F1: the private line, See About, loading and error stay. |
| Tab bar hidden here (FormResponseReviewContentView.swift:34) | Canvas draws both bars | F1: the tab bar stays hidden; the bar of this page is the only one at the bottom. |
| New: compare with any date; next answer | Today compares with the last compatible one only (FormResponseReviewViewModel.swift:44, :150) | F1: "compare with" lists only answers the rule can compare (FormReviewRules). Next answer = the next one to see of any form. |

## 1.6 Forms list, form page

| Today | Plan | Sentence to add |
|---|---|---|
| Search, no match | NOT IN THE PLAN | F2: search stays. |
| Long press: test, edit, duplicate, archive, delete (`forms.action.*`) with questions | NOT IN THE PLAN | F2: the long-press menu and its questions stay. |
| Drafts of forms: continue, discard (`forms.draft.<id>`) | NOT IN THE PLAN, not drawn | F2: drafts are rows under "Your forms" with Continue and Discard. |
| Health form row with its version (`forms.healthRow`) | NOT IN THE PLAN, not drawn | F2: the health form stays, the first row under "Your forms". |
| Counts could not be read, retry; load error | NOT IN THE PLAN | F2: both messages stay with Try again. |
| Plan ended (`forms.ended.seePlans`) | "no Pro" | - |
| Archived page: restore, delete | "archived" | F2: Archived keeps Restore and Delete (with its question). |
| Archive asks first today; canvas draws a toast with Undo | - | F2: archive at once with Undo (no question); delete keeps its question. |
| New: "To see" with faces and "See all" | No screen lists answers of every form today | F2: "See all" opens Clients on To see (the filter Home uses), not a new screen. A form without points shows the date, not a number. |
| Form page menu: duplicate, archive, delete; Send locked without Pro; archived with Restore; counts unknown; `formLinks.row.<id>` states (created, copied, shared, answered, expired, ending, ended, gone); link page | F3 "Send, Test, Edit; answers and links in one line" | F3: the menu keeps duplicate, archive and delete; Send keeps its lock; every link state keeps its words; a link opens its page. |

## 1.7 Send a form

| Today | Plan | Sentence to add |
|---|---|---|
| Client first: search, recents, "has a link" mark, not listed, missing | NOT IN THE PLAN | F4: choosing the client stays as today. |
| Which form: search, create a form, no forms, not offered, refused | NOT IN THE PLAN | F4: choosing the form stays, with Create a form. |
| Copy link; address loading and retry | F4 "share in one touch" | F4: Copy stays beside Share. |
| Link already there (reused), answered meanwhile (raced), ending, cancel with question, See answer, Send another | F4 waiting, expired | F4: every state of the link keeps its words and actions. |
| `formSend.*` and `formLink.*` ids | line 37 | - |
| Canvas "No internet: the link goes when it is back" | The app does not queue a link | F4: offline says it could not be made and offers Try again. No promise to send later (or the owner asks for a queue). |
| Canvas "30 days, one answer" | True: 30 days FormLinkRules.swift:12 | - |
| Canvas shows the address in the message before it exists | - | F4: the message shows the address only after it exists. |

## 1.8 Build a form, one question, scores, test

| Today | Plan | Sentence to add |
|---|---|---|
| Description, language line | NOT IN THE PLAN | F5: title, description and language stay on top. |
| Draft saving, saved, failed with retry; read only without Pro; new version notice; "copy" notice; "returns to client" notice | NOT IN THE PLAN | F5: every notice of today's builder stays. |
| Reorder sheet and VoiceOver moves (`formOrder.*`) | NOT IN THE PLAN | F5: reorder stays, with VoiceOver moves. |
| Duplicate and delete a question, use a template when empty | NOT IN THE PLAN | F5: the question's menu keeps Duplicate and Delete; an empty form offers a template. |
| Points on/off, several scores (`formIndicator.*`) | "points ranges" | F5: the points switch and more than one score stay. |
| Question: kind, options with value stepper, swipe delete, required, delete, discard question, issue messages | "one question" | F5: every control of the question sheet stays; the kind is a list with a check. |
| Saved page: Send now, Later (`formSaved.*`) | NOT IN THE PLAN | F5: the saved page stays. |
| Test: intro, one question at a time, review with Change, Again, Back and save, "nothing was sent" (`formTest.*`) | "test and its end" | F5: the test keeps intro, review with Change, Again, Back and save, "nothing is sent". |

There is no separate "client fills the form in the app" screen; only the test. The client answers on the web page.

## 1.9 Home (branch flow/home, w6-post b72d9752)

Map: `w6-post/docs/plans/home-card-map.md`. Most rows agree with the code.

| Control of flow/phone | Now | Row says so? |
|---|---|---|
| To reach out: each person's own action, one touch | Two touches: Home, then To contact | Yes (map). It is a real loss of one touch |
| Client row of the card opened the record | Opens the booking, then the record | Yes (map) |
| Records: three one-touch rows | One record = one touch; more = a line to Alerts | Yes (map) |
| Visits to close: three with buttons | One with buttons; more go to Alerts | Yes (map) |
| "Last time" always on the card | Only in the ten minutes before | Yes (map and H2) |
| What to remember, two lines, always | Same two lines (HomeNextVisitSummary.swift, `shown = 2`) | Yes (map) |
| `followUps.filter.<raw>` buttons | Inside the menu `followUps.filter` | Not in the map; the tests were changed (XCUIApplication+FollowUps.swift:17-21) |
| `HomePendingListView` title | HomeToSortListView | "Files that leave" |
| Offers: ids now made by HomeOfferCard.swift:30, :35 | Same ids | Yes |

## 1.10 Client record (branch flow/record, w8-records 09a54454)

There is no map file for the record. The agent kept no list of what moved. Rule missing: write `docs/plans/client-record-cover-map.md`.

| Control of flow/phone | Now | Row says so? |
|---|---|---|
| "Last time" card on top: one tap opens that visit (or registers it if nothing was written) (ClientProfileView+BeforeVisit.swift:23-35) | Plain text, no tap (ClientCoverWords.swift `clientProfile.line`) | C5 says the card goes; the tap is lost. Add: the line under the name opens that visit |
| Edit on the cover (`clientProfile.editAction`) | In the menu (`clientRecord.menu.edit`) | C9 "Edit stay"; tests were changed |
| Form link chip (`clientProfile.chip.link`) | History and Documents | C7 |
| "Client since Mar 2025 · Visits: 12" on the cover | Since in Contact, count in Habits | C10 |
| "Nothing booked" and Book in About | Book on the cover | H3 |
| Documents: four sections | One list; consent words on photos moved to Photos (`clientRecord.photos.consented`) | D1, P2 |
| `clientRecord.documents.form/link/answer/consent/patchTest.<id>` | One id `clientRecord.documents.<kind>.<id>`, same text at run time | Not listed anywhere. Say so in the map |
| `clientRecord.photos.firstLast(.compare)` | `clientRecord.photos.latest` | P1 |
| DESIGN.md, docs/09-MOTION.md, docs/flows | Only docs/07-LOCALIZATION.md changed so far | Rule at the end of client-record-cover.md; still to do |
| `docs/plans/client-record-cover-strings.md` | Not there yet | Rule on line 38 of client-record-cover.md |

# Part 2. Picture by picture

(Words on the boards are drafts and are not differences.)

## 2.1 formularios-r2-2026-12

| Page and board | Drawn | Row | Difference or note |
|---|---|---|---|
| 1 Register: Rodada 1 | Old version | - | Only for comparison (plan line 3) |
| 1 Starting | Strip, service, tiles, dots, 0/7, orange Next | R1, R5, R7 | Dictate is not drawn; the menu has no content (see 1.1) |
| 1 Filling | One open, others closed | R2 | - |
| 1 All full | Orange Finalize | R5 | - |
| 2 Options, four forms | Form 2 (list) approved | R3 | - |
| 3 Create field; created open with "new" mark, stepper "8 minutes", 6/8 | (see name) | R6 | The "new" mark and the number stepper are not in R6. Add: number uses a stepper |
| 4 While scrolling: thin bar face + name + allergy + menu; Products | (see name) | R2, R8 | **No row for the thin bar.** Add R7: on scroll the top becomes a thin bar with face, name and allergy icon |
| 4 Writing | Sheet Previous/Next | R8 | - |
| 4 Repeat; after repeat | Toast Undo, "Repeated from 1 Dec" | R7 | The "Repeated from" mark is not in R7; it never copies notes |
| 4 Reaction | What, severity, follow-up | R8 | Data conflict (1.1) |
| 4 Missing fields | Amber bar "2 missing" | R5 | The amber bar is not in R5 |
| 4 Choose the service | Duration, "Ana's last one" | R9 | Both new details, no row |
| 4 No photo, no camera | Tiles with help | R9 | The app has the camera notice (CameraNotices.swift) |
| 4 Draft not saved | Toast with Try again | R9 | D145-26 says a line, not a toast |
| 4 Light; large text | Stacked bar; no photos or allergy | R9 | Allergy must never leave (safety). Say so in R9 |
| 5 Saved; with booking; steps done with no photo | Line of steps | S1 | "No photos: the post does not appear" is a sentence on the board that contradicts "steps that do not apply are not shown": leave it out |
| 5 Visit finalized | Two photos, round Compare/Post/Care/Return, Correct, Photos + Add | V1 | Care needs a booking today; Return is new here |
| 5 Draft; no day; corrected with follow-up; locked | - | V1 | "Locked" = Face ID here (1.3) |
| 6 To see; filter open; only what changed; first; no points; reviewed with next; remember | (see name) | F1 | Remember drawn as half a sheet: today it is a sheet with several steps (1.5) |
| 7 List; none yet; no Pro; archived; page with answers; page empty | (see name) | F2, F3 | Drafts and health form not drawn; "See all" of answers is new (1.6) |
| 8 Send; creating; waiting; expired; offline; page offline | (see name) | F4 | Offline promise is false; menu on Waiting has no content |
| 8 Build; one question; test; end of test | (see name) | F5 | Test draws option blocks in columns (against R3's list rule); "No answer reaches the high range" is new; the end has no "Back and save" |
| 9 Mist: dark and light Home, Register, empty | 4 blobs, 40 to 56 s, blur 64, opacity .28 to .36 | D164 | Boards 8 Build and One question have no mist: say whether those pages have it. The numbers are in D164 (docs/02-DECISIONS.md:287) |

## 2.2 inicio-2026-12 (option C)

| Board | Row | Difference |
|---|---|---|
| Full day; another day; clear; no photo, not confirmed, at home; first day | H2, H3, H5 | - |
| Now, with chip "until 17:30" | H2 | Chip not in H2, but built (`home.next.until`) |
| Ten minutes before: violet line "Last time" | H2 | Built (`home.next.lastTime`) |
| Going online; failed; notifications; free registrations; clients waiting; time zone; two notices; iCloud full | H8, H9 | The free card gets "Not now" as drawn: built |
| A lot waiting; to close open; record to finish | H6 | - |
| Loading; could not open; large text; light | H10 | The card stays a dark gradient in light mode (white text): H2 does not say so. Add to H2 |
| To contact; empty; Message (Change, Open WhatsApp); Quick access (copy, share, page on, 12 services, hours, products, plan) | H11 | Section titles Reminders / Not back / Birthdays: built as families in b72d9752 |

## 2.3 ficha-2026-12

| Board | Row | Difference |
|---|---|---|
| Empty V1 to V3 (V2 approved), four tabs | E1 | Part 6 Photos empty also has a message with the mist; built in 0a8cb2d8. `clientRecord.documents.empty` has Add: as drawn |
| Cover: nothing booked, booked, today | C1 to C4 | - |
| News "3 news: answers and check-in" | C5 | - |
| Tags, no-shows, cancels often; booking paused, archived | C6 | - |
| Long name; no phone; first time, no photo | C1, C2, C4 | No phone: Message moved to the menu in the code (989fa468..fa07e889), so nothing lost |
| Last time line | C3 | Not tappable in the code (1.10) |
| History "All rows": no-note visit with "Write now" | H2 | `clientRecord.visit.writtenThatDay` etc. built |
| "Opened from the news notice": To see first, Before | C5 | Built (`group.toSee`, `group.before`) |
| Filter with nothing; photos without a visit; large text | H1, H2 | - |
| Photos: proposal, empty, one photo, choosing two, loading, filter with nothing | P1, P2 | Filter has "Evolution"; code has the progress kind |
| About: proposal, little, turned-off field, plan done, habits open, saved, removed with Undo, not saved | A1, A2 | - |
| Documents: proposal, empty, waiting, arrived, review overdue | D1 | "Ask again in Jun 2027" line kept |
| Loading, could not open, gone, call failed, light | S1 | - |
| "Adjusted" record 3C: first version without the orange button | - | Older than part 2 of the same canvas; the orange button wins |
| Four jpg "today" pictures | - | Not opened; only comparison |

# UI tests

No plan has one line with the tests to run. Every plan says only "fix the UI tests in the same change". Suites that use the ids of the rebuilt screens (most uses first), with the plan row to name them:

| Screens | Suites to run in the round | Audit or capture only, later |
|---|---|---|
| Register, saved | TreatmentFlowUITests (73 ids), CameraUITests, PhotoFramingUITests, VisitRememberUITests, MotionUITests, CreateAndDeleteUITests, ClientKitUITests | TreatmentFlowAuditUITests, VisitShotsUITests, PrototypeShots+Visit/+VisitBoards/+Photos, BoardsRecords+Visits, ClientFlowsTour+Treatment/+TreatmentSaved, IPadCompatibility |
| Visit, correction, reaction | RecordUITests, ClientRecordUITests, RecordPhotosUITests, MailboxFlowUITests, PerformanceUITests | RecordAuditUITests, SheetSurfaceAudit+Visits, ClientFlowsTour+Visit, PrototypeShots+Record |
| Forms | FormsUITests, FormPageUITests, FormSendUITests, FormAnswerReviewUITests, FormsReviewUITests, ProTestingUITests | BoardsForms*, PrototypeShots+Form*, LocalizationScreenshot |
| Home | HomeUITests, HomeVisitUITests, HeldClientsUITests, FollowUpsToastUITests, TimeZoneNoticeUITests, LockUITests, LaunchOpeningUITests, ICloudSyncUITests, AvatarFramingUITests | HomeAuditUITests, HomeLayoutReviewUITests, CommonTasksAccessibility, LargerText |
| Record | ClientsUITests, ClientAboutUITests, ClientRecordUITests, SegmentedChoiceUITests, ClientArchiveToastUITests, ClientDataDeletionUITests, TreatmentPlanUITests | ClientsAuditUITests, RecordShotsUITests, SheetSurfaceAudit+Pushes |

I searched the UI tests of both branches for every id that left their code. No test still asks for one. (Ids that now come from a shared card, like `home.heldClientsCard.title`, still exist.) The `treatmentFlow.*`, `form*` and `visitDetail.*` ids must be kept word for word or the first two rows fail.

# Table, worst first

| # | What | Where | Line to add (plan) | Size | Ask owner |
|---|---|---|---|---|---|
| 1 | Product quantity cannot be saved without changing saved data | TreatmentRecord.swift:51 | register-forms-line R8: "quantity is written inside the product's text; saved data does not change" | M | Yes if a real field |
| 2 | Reaction severity and follow-up are not in the record | Incident.swift:11-25 | R8: "How strong and Follow up make the visit's Incident on save" | M | No |
| 3 | Dictate, Listening, Organizing, Review have no row and no drawing | Steps/*StepView.swift | New R10 (1.1) | M | Only if Dictate should leave |
| 4 | Report reaction, reaction detail, correction have no row | IncidentContentView.swift, RecordCorrectionSheet.swift | V2, V3 (1.4) | L | No |
| 5 | Day and time, booking link, service edit and delete | VisitServiceSheet.swift:64-125 | R7 lines of 1.1 | S | No |
| 6 | Which parts to repeat | VisitReuse.swift:13-56 | R7: "Choose what to repeat keeps the sheet" | S | No |
| 7 | Photo menu, third photo, "progress", consent line | VisitPhotosSection.swift | R7 lines of 1.1 | M | No |
| 8 | Yes or no field would be lost | RecordFieldKind.swift:20 | R6: "five kinds" | S | No |
| 9 | Return in weeks/date, own words | VisitNextSessionPicker | R3: "Come back in" | S | No |
| 10 | Close questions (keep, delete twice, stay, unsaved) | TreatmentFlowHost.swift:155-183 | R7 | S | No |
| 11 | Draft failure is a line, not the drawn toast | D145-26 | R9 | S | No |
| 12 | Finalize on nothing contradicts "always works" | VisitFormStepView.swift:93-95 | R5 | S | No |
| 13 | Saved: report reaction, remind tomorrow, recap, failed booking, remember list | SavedStepView.swift:43-232 | S1 | M | No |
| 14 | "Booked" and "sent" check marks: app does not know them | SavedNextSteps.swift | S1: say the rule | M | No |
| 15 | Visit: menu, reuse, history, documents, set-day, private lock, errors | Records/Visit/* | V1 | M | No |
| 16 | "Locked" means two things | board 5 "Bloqueado" | V1: "24 hours passed" | S | No |
| 17 | Form answer: several scores, versions, why not compared, unsaved note, save failed | Forms/Review/* | F1 | L | No |
| 18 | Remember sheet steps | `formRemember.*` | F1 | M | No |
| 19 | Tab bar is drawn on the answer page; hidden today | FormResponseReviewContentView.swift:34 | F1: stays hidden | S | No |
| 20 | Forms list: search, drafts, health form, long press, errors | FormsLibraryContentView | F2 | M | No |
| 21 | "See all" of answers is a new list | no screen today | F2: opens Clients on To see | M | No |
| 22 | Form page menu and link states | Page/* | F3 | M | No |
| 23 | Send: Copy, cancel, reused, answered, ending, choose client and form | Shared/FormLink/* | F4 | L | No |
| 24 | Offline board promises to send later | board 8 | F4: "Try again", no promise | S | Yes for a queue |
| 25 | Builder: description, language, reorder, notices, saved page, test review | Builder/*, Test/* | F5 | L | No |
| 26 | Test draws blocks in columns, against the list rule | board 8 Testar | F5: "list with a check" | S | No |
| 27 | Menus on "Register" and "Waiting" boards have no content | r2 boards | R7, F4: say the items | S | No |
| 28 | Thin bar on scroll; "new" mark; number stepper; amber bar; "Repeated from" | r2 boards 3 and 4 | R5, R6, R7 | S | No |
| 29 | Large text board drops the allergy line | board 4 | R9: "the allergy line never leaves" | S | No |
| 30 | Tap on "Last time" of the record is lost | ClientProfileView+BeforeVisit.swift:23-35, ClientCoverWords.swift | client-record-cover C3: "the line opens the last visit, or registers it" | S | No |
| 31 | No map file for the record; D161 DESIGN, motion, flows, strings still to do | w8-records | client-record-cover Rules: "write client-record-cover-map.md" | S | No |
| 32 | Home: a person to contact takes one more touch | home-card-map.md | Keep as decided; tell the owner | S | Yes |
| 33 | Home card stays dark in light mode | inicio canvas | home-card H2: "dark gradient in both themes, white text" | S | No |
| 34 | The points help is in no plan row: the builder's hint, and "Where the points come from" | `formBuilder.points.hint`, `formReview.points.row` | F1 and F5: "keep both" | S | No |
| 35 | Deleting an option by touch has no test (he found it broken on 11-30) | R3 | R3: "a UI test deletes and edits an option in the new list" | S | No |
| 36 | Context sentence of every link | D148 | F4: "keeps D148's sentence" | S | No |
| 37 | Who compares each screen with its board, and where the list is | design-language.md:3 | design-language: "the builder attaches a list of board and screen" | S | No |
| 38 | No plan names its UI suites | plans | one line with the suites above in each plan | S | No |
| 39 | Old text in PROGRESS.md on Firebase and iCloud | docs/PROGRESS.md:33-38 | Replace with D106 and "iCloud yes" | S | No |
| 40 | The service is filled in by itself only from a booking (he asked on 12-03 14:32) | R9 | R7: "from a booking the service is already chosen" | S | No |

# What could not be checked

- No screen was run. No picture of the running app was opened. The four "today" pictures of the ficha canvas and the four of the inicio canvas were not opened; the boards were read as HTML text, so exact colors and spacing on them were not measured.
- The two other agents were still changing files. The record branch had 12 files not committed.
- The gray booking calendar and the Delete of a capsule were not tried, only read.
- The "no proof" list comes from text searches. A thing built under other words could be missed. Rows marked Done were checked in docs or code, not on a phone.
- Section 1.5 to 1.8: ids were read in the code, but not every line number was kept, so some rows name the file or the id only.
- The long prompts pasted by the owner (forms, phones, services by country, canvas) were read in part; the first audit covered them.
- Images he attached ([Image #n]) were not opened.
