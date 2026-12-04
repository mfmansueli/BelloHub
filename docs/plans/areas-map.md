# Calendar, booking, Alerts, Follow-ups, Clients list: where every control goes (D166, part 3, first half)

**State, 2026-12-04: built on `flow/areas` (booking detail, Alerts, calendar lists, Clients list). The tests are written and not run.**

Read with `design-language.md`. "Same" means the same words, rule, identifier and destination.
Part 1 and part 2 (icons, `FilterMenu`, Add in headers) belong to `flow/look`: not here.

## 1. The booking's detail (`Screens/Appointments`)

One page on the client's mist (`.onClientMist`), no photo cover. Order: who and when, round actions, notices, what to read, the line of getting ready, extras, one list of links, the red words. At the accessibility sizes the round actions go after what to read (13J: she reads first).

| Today | Identifier | New place | Why |
|---|---|---|---|
| Card: face, name, when and what; opens the record | `appointment.clientRecordLink` | Same button, no box: face, name, one line | One clear thing on top |
| Chip "Confirmed" | `appointment.statusChip` | Gone while confirmed. Every other status shows | It says the normal |
| Chip "First visit" | `appointment.firstVisitChip` | Same identifier, quiet text | D160 |
| Home visit, late, plan chips | `appointment.homeVisitChip`, `.lateChip`, `.sessionPlanRow` | Same, under the line | |
| Orange button pinned at the bottom | `appointment.<action>Button` | Stays pinned with its words, in the shared `FloatingDock` (D169) | D127: the last approved pictures (AD-10, AD-13) are the base. With the top off the screen, the bar shows her face and name |
| "Register the visit now?" after closing | `appointment.registerNowButton`, `.registerLaterButton` | Same question, asked once, from the pinned button | |
| Rows Message, Late, Reschedule, Completed, record, Book again | `appointment.<action>Button` | Round actions, same identifiers | |
| Late during the visit, the undo rows | `appointment.runningLateButton`, `.undo*Button` | Rows of the list at the end | Four round actions at most |
| No-show, Cancel | `appointment.noShowButton`, `.cancelButton` | Same red words at the end | |
| Notices | `appointment.notices` | Same, one at a time | |
| What to read before, its one step | `appointment.beforeVisit*` | Same card | Shared with Home and the form |
| Reminder and its three links | `appointment.reminder*`, `.sheConfirmedButton`, `.remindAgainButton` | First row of the line; a confirmed visit with no reminder has no row | A line of dots |
| Before you start: photos, checks, consent | `appointment.beforeYouStart`, `appointment.photoReminder`, `preVisit.*` | Rows of the same line (`TimelineRow(dot:)`), no card: amber words, sign and dot = asks for her, gray = only says | A box in a page of boxes |
| Add-ons, guests, notes, reason | `appointment.addOns`, `.guests`, `.privateNote`, `.cancelReason` | Same card | Already one box |
| No-show history, Health and consents: two cards | `appointment.noShowHistoryRow`, `.healthLink` | One `ListCard` with the rows above | Two boxes side by side |
| Edit, pull to refresh, loading, missing, error, failed action | `appointment.editButton`, `.detail` | Same | |

Round actions, always in these places (pure rule `AppointmentRoundActions`, from `AppointmentActionRules.layout`, which stays; the main step is pinned and not among them):

| Place | Holds |
|---|---|
| 1 | Register, Continue or Open the record, when the layout has one |
| 2 | Message |
| 3 | Late before the visit; Completed from its start |
| 4 | Reschedule while it can move; Book after a cancel or a no-show |

No round action is orange: the main step is the pinned button; with none (more than an hour ahead) nothing is pinned.
Short words that already exist: `clientRecord.action.register`, `home.action.late`, `clientRecord.action.book`; the full words are the VoiceOver hint, said only when it differs from the word. While the visit runs "Mark as completed" is round: two or three lines in every language but German, where the row becomes the list shape of `RoundActionRow`.

## 2. Alerts (`Screens/Alerts`)

One `ListCard` per category in place of one card per alert; icons on `IconTile` in the area's color; the brand mist behind, as Home and Follow-ups.

| Today | Identifier | New place | Why |
|---|---|---|---|
| Alert with one button that opens something: request, reschedule, suggestion, waiting list, overlap, refused move, coming up, reach out, record | `alerts.<kind>.<id>` and `.action` | The whole row opens it, with a chevron. Identifier `alerts.<kind>.<id>`; the `.action` one goes; its word becomes the VoiceOver hint | A full-width button in every box |
| Alert with a decision: check-in, data request, not matched, not opened, imported form, "Is this Ana?", tried to book, visit to close | all of today's | A row with the same buttons under its words | Nothing lost |
| Booking activity: Open and one more step | `alerts.activity.<id>.followUp`, `.allSeen` | The row opens the visit; the other step is a button under it; Done stays where there is no visit | |
| Visits to close, records, activity, tried to book | | Three lines, then See all opens the rest in place (`home.seeAll`); whole with VoiceOver, and in the rotor | Three lines at most |
| Requests, attention, "Is this Ana?", from your clients | | Always whole | They wait for her; the rotor and a tapped notification must reach every one |
| Permission line, empty, loading, error, pull to refresh, rotor "Waiting for you", `AlertsFocus` | | Same. The scroll anchor goes inside the row, on a clear view: `ListCard` gives its children their own ids | |

`AlertCard` is now `AlertRow` in an `AlertListCard` (`Screens/Shared/Alerts`), also used by `VisitsToCloseContent`.
UI tests that end in `.action` for the first row of this table need the new identifier (request, reschedule, waiting list).

## 3. Follow-ups: already in the language, left

Mist, `FilterMenu`, `PersonRow`, no cards, one list by family, set aside folded. Nothing to change.

## 4. Calendar (`Screens/Calendar`)

| Screen | New | Why |
|---|---|---|
| Day, regular text | Same | A time grid must keep its heights; it is the one clear thing |
| Day and Week as lists (accessibility sizes: `DayAgendaList`, `WeekAgendaList`, `VisitListRow`) | `TimelineRow(isTime:)`, as Home's rest of today: no washes; a chip only when not confirmed; breaks and blocks gray dot, free time hollow dot with the look of what adds (`AddRowLabel`). Same identifiers, menus, rotors, labels | Anything with an order is a line |
| Week grid, month calendar, header, strip, day line, toolbar | Same | Native; one Add in the corner |
| Day off, empty day card | Same | D118: neutral; one step each |
| Mist | None | The header must hide the pages under it; dense times |

Left for the owner: in the grid a booked visit is orange (`StatusPalette.nextUp`) and its chip elsewhere is amber. Changing the grid's colors needs a drawing.
`WeekGlance` is not in this half.

## 5. Clients list (`Screens/Clients/ClientsView`)

| Today | Identifier | New | Why |
|---|---|---|---|
| Page color | | Brand mist, also behind the empty, loading and error states | As the forms library |
| Peach strip "Not back in 2+ months" | `clients.winBack` | `ActionLine`, same words and identifier | One notice shape |
| Skeleton with 48 pt circles | `clients.loading` | `PersonRowMetrics` sizes | Same size as the rows |
| Filter menu | `clients.filters`, `clients.filter.*` | Done by `flow/look` (D167): same | |
| Rows, swipe, long press, search, +, count, free registrations, rotors, no matches | | Same | D160, D151 |

## Checklist

- [x] Every control above read in the code and placed
- [x] 1 Booking detail
- [x] 2 Alerts
- [x] 3 Follow-ups (nothing to build)
- [x] 4 Calendar lists
- [x] 5 Clients list
- [ ] Check each row on the mist: light, dark, Increase Contrast, right to left, Reduce Motion
- [x] DESIGN.md, docs/flows, unit, snapshot, contrast and UI tests, with each part
- [x] The fit of the round words; the ids of `design/prototype/app` (links, catalog). Its pictures come with the next capture

Words: none changed, none drafted.
