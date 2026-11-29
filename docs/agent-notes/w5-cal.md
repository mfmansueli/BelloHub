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
- The "crashed or ran past its time allowance" line in test.sh after a failed UI test is xcodebuild relaunching the
  runner, not an app crash.

## Fixed after the review shots (batch 1: iPhone SE, de and ar, dark and light, default and largest text)

- The day pager sometimes opened a year away from the selected day (skeleton pages under "2 clients today"): one launch
  in eight on the iPhone SE (probe of 8 launches, 1 miss). `PagedScroller` now gives the position again when the page
  at rest is not the one asked for (`onScrollTargetVisibilityChange`); 48 probe launches after it, no miss. A
  `ScrollViewReader` (the first attempt) made the toolbar ⋯ menu ignore "Block time" (isolated by experiment).
- The month in the navigation bar's large subtitle pushed the large title into the iPhone SE's status bar: the month is
  now the header's first line.
- Largest text: the week strip broke weekdays and dates a letter per line; a strip day now stops growing at the first
  accessibility size, shrinks to one line, and shows large on a long press.
- Week grid: a name in a narrow block broke mid-word ("Juli" / "a"); one line, or the first letter under 32 pt.

## Fixed after the confirm shots (batch 2: SE and iPhone 17, pt-BR, en, de, ar, dark and light, default and AX5)

- Largest text, day off: "Book anyway" held to its words was wider than the page, so the page slid half a screen
  sideways (both phones, every language); it now hugs its words only while they fit.
- Largest text: the month's reach under the large title slid it under the inline bar; no reach at those sizes.
- Arabic weekdays shrunk to fill their column ran into each other; a hair of space each side.
- "Free all day" sat in the middle of nine hours, under the tab bar; now at the block's top.
- English with AM/PM: the day's line broke inside a stretch ("12:00 PM–" / "6:00 PM"); word joiners keep each
  stretch whole.
- The pager's correction runs only until the page asked for has been seen once (a later one could fire while a
  visit lifts into its menu). Probe after it: 32 SE launches, no miss.
- CalendarAuditUITests at the largest size: the month's own line made Saturday's visit one drag further down the
  week list, and the header-clearance helper gave up after eight drags, so the press opened the visit instead of its
  menu. The helper now drags up to sixteen times (the app was right: a visible row shows its menu).

- Review tool: menus and popovers close with a tap low on the screen (at the largest text the menu covered the title);
  a shot after a swipe waits for the page to rest.

## Verification (final, 2026-11-29)

- Merged `layout-tweaks` (1ccecb89) into the branch first; `check-ui-patterns.sh` (rule 8 included) and
  `check-strings.sh --final` pass on the merged tree.
- `scripts/test.sh fast`: 3787 passed. CalendarUITests (9), MotionUITests calendar tests (2), CalendarAuditUITests at
  the default and the largest size: passed. No compiler or SwiftLint warning in the runs.
- Review shots (CalendarReviewUITests), batch method: worst cases first (iPhone SE, de and ar, dark and light, default
  and AX5), all defects fixed together, then the full matrix (iPhone 17 and SE; pt-BR, en, de, ar; dark and light;
  AX5 in de and ar), then a last confirm. Every shot looked at.
- SE launch probe: 1 miss in 8 before the pager fix; 0 in 80 after (48 with the first form, 32 with the final one).
- Not done here (another worktree's xcodebuild was running): `scripts/clean-worktrees.sh` and the simulator test
  clones cleanup.
