# Home: the leaner card, the line of today and one list to sort out (D162)

Source of truth for the look: `design/prototype/inicio-2026-12/index.html`, page 1 (25 situations of option C) and page 2. Words there are drafts: the app's keys stay, new ones go to the copywriter (`docs/plans/home-card-strings.md`).
Builds on D158 (area colors), D159 (initials), D160 (lists), D161 (shared pieces: `MistBackdrop`, `RoundActionRow`, `TimelineRow`, the header Add, `FilterMenu`, from `flow/record` fa285a8c) and D164 (mist). Rules: `docs/plans/design-language.md`.

## What to build

| # | Part | Detail |
|---|---|---|
| H1 | Ground | The mist (D164) behind the whole screen, greeting on top as today (title, date, avatar with the iCloud badge). Still with Reduce Motion, Low Power, static rendering and while the app is inactive. |
| H2 | Card | Replaces `HomeNextVisitCard`: "Up next · in 31 min" / "Now" / "Tomorrow, Friday", time, face or initials, name, service and duration, chips (not confirmed, at home), allergy and sensitivities line. Ten minutes before, also "Last time" (today's before-visit words, `HomeViewModel+BeforeVisit`). Tap opens the booking, as today. |
| H3 | Round actions | `RoundActionRow`: Open, Book, Register (clipboard and pen icon of D161), Late. Order never changes. Orange follows the moment, one pure rule with tests (`HomePrimaryAction`): Open before, Register during, Book when there is nothing today. Late only when running late applies (today's rule). Empty day: Book and Register only. Register during a visit registers that visit; otherwise it asks for the client (today's picker). |
| H4 | Starts | The two stacked buttons (HOME-3) go; Book and Register stay reachable while the day loads or fails. Identifiers `home.quick.newAppointment` and `home.quick.registerVisit` stay on the new buttons. |
| H5 | Rest of today | A timeline (`TimelineRow`): hour at the start, dot in the area's color, name, service, "Not confirmed" chip. Three at most, then See all (Calendar); the count stays in the header. |
| H6 | To sort out | One list by category: requests, free time for the waiting list, visits to close, a record to finish, reminders ready, answers to see, follow-ups, birthdays. Icons in the area's color, count at the end. Three lines at most, then "See all" (Alerts, or the pushed list when only Home has it). Order in one pure rule with tests. It replaces `HomeTodayCard`, `VisitsToCloseSection` on Home, `HomeRecordsCard` and `HomeReachOutCard`. One visit to close opens in place with Completed, No-show, Cancel (canvas "aberto"); several are a line. |
| H7 | Week | "This week, N open slots" last, as today. |
| H8 | Offers | Page offer (first day, going online, failed), notifications, free registrations ending, held new clients: same rules and words, the lighter shape of the canvas, after the list except the page offer (before the card). One offer at a time. |
| H9 | Notices | One line under the greeting, the most important, with "+N" for the others (today's `NoticeStack`). iCloud full stays a badge on the avatar. |
| H10 | States | Loading (skeleton of the new shape), error with Try again, clear day, large text (actions one per line, icon beside the word), light. |
| H11 | Out of Home | To contact, its empty state, the message and Quick access: same pages, new rows (D158 to D160) and the mist on empty states. |

## Rules

- Nothing a person can do on Home today is lost: list every control of today's Home in `docs/plans/home-card-map.md` first, with where it goes.
- Split `HomeContentView` (397 lines) first; new files in `Screens/Home/Card/`, `Today/`, `ToSortOut/`, `Offers/`.
- Same identifiers when the element stays; list the ones that change and fix the UI tests in the same change.
- Rotor, motion of rows, toasts, deep links, refresh and the every-minute clock stay as today.
- Contrast measured on the mist's worst frame, both themes, with Increase Contrast.
- 14 localizations, right to left, Dynamic Type to AX5, snapshots of the card, the line and the list. DESIGN.md in the same change.
- In the same change: docs/09-MOTION.md and the rows of docs/flows that describe these screens. Registering is `Icon.register` (clipboard and pen) everywhere (D167).
- The card is a dark gradient with white text in both themes (as drawn).
- UI suites of the round: HomeUITests, HomeVisitUITests, HeldClientsUITests, FollowUpsToastUITests, TimeZoneNoticeUITests, LockUITests, LaunchOpeningUITests, ICloudSyncUITests, AvatarFramingUITests.
