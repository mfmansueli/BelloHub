# New booking, its sheets, and the health pages: where every control goes (D166, D170)

The last two areas of the new look. Read with `design-language.md`. "Same" means the same words, rule, identifier and
destination. Camera and posts stay as approved on 2026-12-01.

**The base.** No canvas of December draws these screens. The approved canvas that names them is `choices-2026-11`
(D108, with `docs/flows/choices-map.md`), and it wins over the general rule:

| It says | So |
|---|---|
| Client and service: one row that opens its list; recent clients are shortcuts | Same rows, same three shortcuts |
| Free times: chips, one touch. Days to block: chips, quick picks | Chips stay, though the general rule is a list with a check |
| Date: the compact native picker | Same |
| Patch test result: segmented. Two or three options: segmented | Segmented stays |
| Visit type, plan, kind of paper, reason: a menu on the row | Same |

The pictures of `design/prototype/app` (AD-01 to AD-09, AG-08, FC-34 to FC-36) are today's app, not a decision. Where a
row below moves a control, it says so.

All of it: the mist (`onClientMist`: the client's colors, or the brand's with no client yet), the main button in the
`FloatingDock`, every box a `belloCard` or `ListCard`. Round actions: none, because each of these is one task with one
button. VoiceOver order, rotors, large text, right to left, Reduce Motion and Increase Contrast come with the shared
pieces. Nothing here works differently offline.

## 1. New appointment (`Screens/Calendar/NewAppointment`)

Touches to book: never more than today (open with the client: choose a time, Confirm). Less to scroll: two sections of
the page become rows of one card, so the times come right after it.

| Today | Identifier | New place | Why |
|---|---|---|---|
| Cancel, its question, no swipe away with choices | `newAppointment.cancelButton`, `.discardButton` | Same | |
| Load error, Try again | `newAppointment.error` | Same | |
| Recent clients | `newAppointment.recent(.<n>)` | Same | Approved shortcut |
| Client row, her list, New client | `newAppointment.clientRow`, `.client.*` | Same row, its own card; the mist takes her colors once chosen | One clear thing on top |
| No active services, Open Services | `newAppointment.service.none`, `.service.openButton` | Same, above the card | |
| "Treatment plan" title and its card | `newAppointment.planPicker` | First row of the card of what is booked, with its title on the row; still only with a plan running | Fewer boxes |
| Service, Add-ons, Visit type, Duration, too long | `newAppointment.serviceRow`, `.addOnsRow`, `.visitTypePicker`, `.durationValue`, `.durationTooLong` | Same rows, same card | |
| "Guests" title, Add a guest, names, remove, note | `newAppointment.guests.addButton`, `.nameField.<n>`, `.removeButton.<n>` | Last rows of the same card; the note is the second line of Add. With four guests Add goes and the note stays as the last line. The title goes | Only what exists: one section less for who never books guests (the open point in `daily-work.md`) |
| Date, times, Next day, Show all, Another time | `newAppointment.datePicker`, `.slot.<n>`, `.noSlots`, `.nextDayButton`, `.showAllTimesButton`, `.anotherTimeButton`, `.timePicker` | Same; Next day takes the link style of the other two | One link style |
| Warnings, some checks missing | `newAppointment.warning.*`, `.notices`, `.incompleteNotice` | Same | |
| Save error, Confirm / Book anyway / Choose another, Choose another and Block instead | `newAppointment.saveError`, `.confirmButton`, `.chooseAnotherButton`, `.blockInsteadButton` | Same, in the floating bar | |
| Booked: seal, title, summary | `newAppointment.booked.*` | Same, on her mist | |
| Booked: message preview | `newAppointment.booked.messagePreview` | Same words in `MessageBubble` | The one shape of a message as the client gets it (forms, board q8) |
| Booked: WhatsApp, Messages, Share, opened, share fallback, page waiting or failed | `newAppointment.booked.*` | Same | |
| Booked: Done | `newAppointment.booked.doneButton` | Same, in the floating bar | |

## 2. Reschedule (`Screens/Calendar/Reschedule`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Box: face, name, service, "Now" in a gray capsule | `reschedule.visit`, `.service` | No box: face, serif name, service, "Now" as quiet text, as the top of the booking | One clear thing on top, D160 |
| Days with room, times, warnings | `reschedule.day.<n>`, `.slot.<n>` ... | Same | Approved chips |
| Confirm, anyway, choose another, save error | `reschedule.confirmButton`, `.saveError` | Same, in the floating bar | |
| Moved: seal, title, time, Message, Done | `reschedule.done(.time/.messageButton/.backButton)` | Same; the two buttons in the floating bar, and the page scrolls at large text | The end of a form is in one place |
| Loading, closed, not found, error, close | `reschedule.*` | Same, on the mist | |

## 3. Edit appointment (`Screens/Appointments/Edit`)

A native form with Cancel and the orange check in the bar, as every editor. It stays. The mist goes behind it, and its
section titles and notes take `ink2`, which is measured on the mist. Every control and identifier: same.

## 4. Block time and blocked times (`BlockTime`, `BlockList`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Intro, load error, range switch, day chips, dates | `blockTime.*` | Same | Day chips: approved |
| How long (segmented), From, Until, empty hours | `blockTime.scopePicker`, `.fromPicker`, `.untilPicker`, `.emptyHoursError` | Same | Two options: segmented |
| Reason and "only you see this" | `blockTime.reasonMenu` | Same | |
| Visits in that time, Keep or Cancel | `blockTime.visit.<n>`, `blockTime.choice.*` | Same two cards | Cancel and No-show ask the same question with the same cards |
| Save, save error, Remove and its question | `blockTime.saveButton`, `.saveError`, `.removeButton` | Same, in the floating bar | |
| Done and removed: seal, notices, clients to tell, back | `blockTime.done.*`, `blockTime.removed(.doneButton)` | Same; the last button in the floating bar | |
| Blocked times: rows, add, empty, loading, error | `blockList.*` | Same, on the mist; the lock on the agenda's blue tile | Icons in the area's color |

## 5. Suggest a time, offer a time (`Screens/Inbox`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Words, calendar and time, error, close | `bookingRequest.suggest.*`, `waitlist.chooseTime.*` | Same, on the mist | |
| Send, Offer | `bookingRequest.suggest.sendButton`, `waitlist.chooseTime.offerButton` | Same, in the floating bar | |
| After it is held: Share in the middle of the page | `bookingRequest.suggest.shareButton` | Same button, in the floating bar, where Send was | The next step does not move |

## 6. Health and consents (`Screens/Health`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| "Private" line, loading, error, retry, pull to refresh | `health.private`, `.loading`, `.retryButton` | Same, on her mist | |
| Three "+ Add ..." rows inside the cards | `health.addFormButton`, `.addConsentButton`, `.recordPatchTestButton` | "+ Add" in each title, with the old words as the hint and as a Voice Control name | One Add in the corner (D167) |
| "2 records" beside each title | none | Gone: Add has the corner, and every record is on the page | |
| Empty words inside a card | `health.forms.empty`, `.consent.empty`, `.patch.empty` | Same words under the title, no empty card | Only what exists |
| Rows of papers and tests, with the status chip | `health.forms.<id>`, `.consent.<id>`, `.patchTest.<id>` | Same rows with the pink tile, as in the record's Documents | One row for one thing |
| Notes under the lists, review line | `health.*.footnote`, `health.review` | Same | |
| Answers: which form, minor notice, question and answer, who answered | `health.answers(.picker)`, `.minorNotice`, `.answer.<key>`, `.minorName`, `.reportedBy` | The line of an answer (D163): pink dot, hollow where there is no answer; the rest same | The answers of a form are a line |

## 7. Patch test, consent and health form sheets

Not a line of dots: the pictures show plain fields, the fields have no order, and the segmented result needs the whole
width to stay one touch in every language. The mist and the floating bar only. Every field, menu, switch, document
button, visit row, delete and its question, close and its question, error: same identifiers (`patch.*`, `consent.*`).

## 8. Health form questions (`Health/FormTemplates`)

Questions are switches (yes or no, approved), review time a menu. Mist and floating bar; every control same
(`formTemplates.*`).

## Checklist

- [x] Every control above read in the code and placed
- [ ] 1 New appointment
- [ ] 2 Reschedule
- [ ] 3 Edit appointment
- [ ] 4 Block time
- [ ] 5 Suggest and offer a time
- [ ] 6 to 8 Health pages
- [ ] DESIGN.md, docs/flows, tests, with each part
- [ ] Look at each screen on the mist: light, dark, Increase Contrast, right to left, the largest text

Words: none changed, none drafted.
