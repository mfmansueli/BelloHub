# w5-cal: the Calendar tab redesign (CAL-1, D118)

Branch `flow/w5-cal` from `layout-tweaks` (05f8cb74). Worktree `.claude/worktrees/w5-cal`. Brief: the owner approved
the Calendar canvas on 2026-11-28 ("eu gostei pode implementar ... varra o app para q tudo se encaixe"). Parallel:
flow/w5-anchor and flow/w5-busy (their work was not redone). Nothing pushed, merged or deployed.

## What changed (DESIGN.md "Calendar tab", docs/09-MOTION.md 8.5, D118)

| Item | Where |
|---|---|
| Days and weeks are pages of the native paging scroll view; jumps crossfade; `DaySlide` and `MotionChange.slide` removed | `DesignSystem/Components/PagedScroller`, `Screens/Calendar/CalendarPager`, `Support/CalendarPaging` |
| Only the page shown is in the accessibility tree (VoiceOver never wanders into a neighbour drawn off screen) | `PagedScroller` |
| Date row removed; the month right under the large title (header's first line; the bar's large subtitle pushed the title into the iPhone SE's status bar) opens the graphical date picker; toolbar Today, ⋯ (This week, Block time, Blocked time), + | `Header/CalendarMonthButton`, `CalendarContentView` |
| Week strip swipes by week; up to three occupancy dots (40 % / 80 %), muted on past days, none on days off; VoiceOver value "24 clients, almost full" | `Header/CalendarWeekStrip`, `Header/CalendarStripDay`, `Support/DayOccupancy` |
| One line under the strip: count and free time | `Header/CalendarDayLine`, `Support/DayBrief`, `Support/DayBriefText` |
| Free time = the booking page's rule; dashed blocks book the time under the finger; "Free slots" rotor | `Support/FreeWindows`, `Day/FreeTimeBlock`, `Day/DayTimelineView`, `Day/DayAgendaList` |
| "Remember" on visits with a "Remember next time" note | `Managers/Agenda/VisitRemindersReader`, `Day/RememberChip` |
| Empty working day: "Fill this day" (Send link / Open Booking page); day off: neutral view, Book anyway, Change working days | `Day/CalendarLinkCard`, `Day/CalendarDayOffView` |

## Redundancies removed in the sweep

- The date row (pill, Today, arrows) and its strings; the big Add button and "Nothing booked this day" (the free block
  and + do it); the free-hour "+" and the "Tap a free hour" hint (`freeHourIndices`, `calendar.day.freeHourHint`).
- `CalendarVisitText.daySummary` and the week grid's own heading text: the week heading reads `DayBriefText.heading`.
- Two builders of the share message: `ShareTexts(profile:link:)` now serves Quick access and the link card.
- Two ways into More: `MainNavigation.openMore(_:)` serves Home's Booking page and the Calendar's cards.
- Home's week row and the toolbar named the same screen differently: both say "This week" (`weekGlance.title`).
- Two copies of "next working day of the seeds" in the UI tests: `SeedWorkingDays`.
- Strings: 8 obsolete rows pruned; `w5-japp1.json` emptied and deleted.

## Tests

- Unit (Swift Testing): CalendarPagingTests, DayOccupancyTests, FreeWindowsTests, DayBriefTests, DayBriefTextTests
  (new); CalendarViewModelTests, CalendarRotorEntriesTests, CalendarVisitTextTests, CalendarDayLayoutTests,
  MotionChangeTests, AccessibilityMotionTests, CalendarContrastTests (updated: the dashed outline and the dots at 3:1,
  Remember, the month, the line, the cards at 4.5:1 in every appearance, with and without Increase Contrast).
- UI: CalendarUITests (swipes, month picker, ⋯ menu, empty day card and free block to New appointment, day off and
  Book anyway), MotionUITests calendar tests, CalendarAuditUITests (⋯ before This week and Block time),
  CalendarReviewUITests (screenshots only, skipped by every plan).

## Follow-ups (not in this slice)

- Translator notes: Arabic feminine imperatives in `record.field.nextVisitReminder` and
  `beforeYouStart.rememberToday`; Indonesian "hari ini" in 9 older rows; week-glance slot titles in de, tr and ar.
- At accessibility sizes the header lives inside each page (one swipe on one thing), so it moves with the page.
- iPhone SE (iOS 27.0), dark review run: on launch the day pager sometimes rested on a page far from the selected day
  (skeleton cards under "Heute 2 Personen"); light runs and every iPhone 17 run were right. Re-centring the pager fixed
  the picture, but any `ScrollViewReader` around the paging scroll view made the toolbar ⋯ menu ignore the tap on
  "Block time" (CalendarUITests.testABlockIsListedOpenedAndRemoved, reproduced 4 times, isolated to the reader alone),
  so it was reverted. Next try: re-set `position` through the binding when `onScrollTargetVisibilityChange` reports
  a page at rest that is not `position`.
- The "crashed or ran past its time allowance" line in test.sh after a failed UI test is xcodebuild relaunching the
  runner, not an app crash.

## Verification

- `scripts/test.sh fast`: 3778 passed. CalendarUITests, MotionUITests calendar tests, CalendarAuditUITests (default and
  largest size) passed. `check-ui-patterns.sh` and `check-strings.sh --final` pass.
- Screenshots (CalendarReviewUITests, dark and light): iPhone 17 in pt-BR, en, de, ar; iPhone SE in en, de.
