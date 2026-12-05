# Home: where every control of today goes (D162)

Read with `home-card.md`. "Same" means the same words, rule, identifier and destination.

## On top

| Today | Identifier | New place |
|---|---|---|
| Greeting, date | `home.greeting`, `home.date` | Same, over the mist (`Header/HomeHeader`) |
| Avatar, with the iCloud full badge: opens Quick access | `home.avatarButton` | Same |
| Notices: time zone (menu), hours not read (Try again), offline, changes waiting, page out of date (opens Booking page) | `home.timeZoneNotice`, `home.hoursError`, `syncNotice.*` | Same rows; the first only, "+N" at its end (`home.notices.more`) opens the rest |
| Pull to refresh, every-minute clock, "Appointments" rotor | | Same |

## The next visit

| Today | Identifier | New place |
|---|---|---|
| Card | `home.next` | Same container |
| When ("Happening now", "Next up · in 31 min", "Next up · Friday, 2 October") and time | `home.next.when`, `home.next.time` | Same words; a visit tomorrow says "Tomorrow, Friday". Part of `home.next.client`, so the two identifiers go |
| Client row: opened the client's record | `home.next.client` | Same identifier, now the whole upper part of the card (time, face, name, service, chips); opens the booking, whose first row opens the record |
| Chips (not confirmed, at home) | `appointment.statusChip`, `appointment.homeVisitChip` | Inside `home.next.client` (VoiceOver reads them there); during the visit also "until 17:30" |
| What to read: allergies, sensitivities, what to remember, last time; opens the booking | `home.next.summary` | Same; "Last time" only in the ten minutes before (the booking shows it always) |
| Open | `home.next.open` | Round action, same identifier; orange before the visit |
| "Running late? Tell Ana" (today only) | `home.next.runningLate` | Round action Late, same identifier and rule; the sentence is its hint |
| New appointment | `home.quick.newAppointment` | Round action Book, same identifier, also while loading and after an error; orange with nothing today |
| Register visit: client picker | `home.quick.registerVisit` | Round action Register, same identifier; during a visit it registers that visit, otherwise the picker |
| Clear day | `home.empty` | Same |

## The rest of today

| Today | Identifier | New place |
|---|---|---|
| Title, "2 left": opens the day in Calendar | `home.rest.left` | Same |
| A visit: opens the booking | `home.visit.<id>` | Same, a row of the line. "First visit" is quiet text (D160) |
| See all after three | `home.rest.seeAll` | Same |

## What waits: one list, "To sort out"

| Today | Identifier | New place |
|---|---|---|
| Booking requests: one opens itself, several open Alerts | `home.today.requests` | Line 1, same |
| Time for the waiting list | `home.today.waitlist` | Line 2, same |
| Visits to close: up to three cards with Completed, No-show, Cancel | `toClose.visit.<id>` and `.complete`, `.noShow`, `.cancel`, `toClose.error` | Line 3. One visit opens in place with the three buttons (already open when it is the only line); several are a line to Alerts (`home.toSort.visitsToClose`), where each card is |
| "See all in Alerts" (visits) | `toClose.seeAll` | Gone on Home: the line of several opens Alerts |
| Records: up to three rows, each opens the form | `home.records.<kind>:<id>` | Line 4. One record is its own line, same identifier, and opens the form; several are a line to Alerts on the records (`home.toSort.records`, was `home.records.seeAll`) |
| Visits left with Finish later | `home.today.unfinished` | Line 5, same |
| Reminders ready | `home.today.reminders` | Line 6, same |
| (none) | `home.toSort.answers` | New, line 7: answers to see. One client opens her record, several open Clients on To see |
| To reach out: two rows with their direct action | `home.reachOut.row.<id>` | The queue, one tap further, where the same action is the row's button |
| "See everyone" | `home.reachOut.open` | Line 8, same identifier and destination |
| (inside the line above) | `home.reachOut.birthdays` | New, line 9: the queue on Birthdays |
| "See all" (pushed list) | `home.today.seeAll`, `home.todayList` | In the header: Alerts, or the pushed list while there is a line Alerts does not have (answers) |
| A draft put "To follow up" above the rest of the day | | The order of the list is fixed; a draft is a record to finish |

## Offers, one at a time

Order: new clients held, free registrations (both leave with "Not now"), the page, notifications. The page goes before
the card, the others after the list.

| Today | Identifier | New place |
|---|---|---|
| Page offer: go online, working, no link, failed | `home.pageOffline`, `.message`, `.button`, `.openButton` | Same |
| Notifications | `home.today.notifications`, `home.today.notificationsButton` | Same identifiers, its own offer. While the page offer stands, Alerts keeps the way to turn them on |
| Free registrations: See plans, Not now | `home.registrationCard`, `.title`, `.plansButton`, `.dismissButton` | Same |
| Held clients: See plans, See requests, Not now | `home.heldClientsCard`, `.title`, `.message`, `.plansButton`, `.requestsButton`, `.dismissButton` | Same |

## The end and the states

| Today | Identifier | New place |
|---|---|---|
| This week: open slots, opens Week at a glance | `home.quick.weekGlance` | Same, "N open slots" in one line |
| Loading | `home.loading` | The new shape |
| Error, Try again | `home.error`, `home.retryButton` | Same |

## Files that leave

`HomeTodayCard`, `HomeRecordsCard`, `HomeReachOutCard`, `HomeVisitRow`, `HomePendingRow`, `HomePendingListView`,
`HomePending`, `HomeReachOut`. `HomeCountRow` stays (the queue uses it). `HomeNextVisitCard` keeps its name in
`Card/`; only Home and its tests use it.
