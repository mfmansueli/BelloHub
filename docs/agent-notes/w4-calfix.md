# w4-calfix: Reschedule at the largest text size (wave 4, 2026-11-26)

Branch `flow/w4-calfix` (worktree `.claude/worktrees/w4-calfix`), from flow-completeness at 4945f701.

## The failure

`CalendarAuditUITests/testCalendarAtLargestSize` failed 3 of 3 with "no menu item calendar.visit.menu.reschedule".
It failed only in `ar` (the 4th locale): en, pt-BR and de passed. The failure hierarchy showed the appointment
screen: the 1.2 s long press had opened the visit instead of a menu.

## Root cause (two, one in the app, one in the test)

1. **App.** At accessibility sizes the week is `WeekAgendaList`, whose visit rows were a bare `NavigationLink` with
   no `.contextMenu`. The day list (`VisitListRow`) and the grid (`VisitBlock`) both have Reschedule / Cancel, so
   in the week at AX sizes a long press just opened the visit (Reschedule was still reachable from the appointment
   screen, but not from the calendar like everywhere else). Not a wave-4 regression: the row was like this since the
   calendar was built (a6a0646b); wave 4's `VisitListRow` / `VisitBlock` changes did not touch it.
2. **Test.** `auditWeek` swapped the Day/Week segments for right-to-left ("buttons come in visual order"). XCUITest
   lists them in the picker's order in every language (Day is element 0 even when drawn on the right; the
   `AccessibilityAuditUITests` walk already used index 1 for Week everywhere). So in `ar` the "week" step tapped Day,
   the "back to day" tap selected Week, and the reschedule step ran on the week; at the default size that is the grid
   (has the menu, passed), at AX5 the week list (no menu, failed). It also meant the `ar` week was never audited.

Found on the way, also at AX5: in English the date row (compact date picker "Nov 26, 2026" about 335 pt, plus
previous and next) made the whole Calendar tab 495 pt wide on a 402 pt iPhone 17: every line lost its first letters
and Next sat half off the screen. `ar` shows the date as numerals and fit, which is why only some languages showed it.

## Fix (92f1c352)

- `WeekAgendaList` uses `VisitListRow` (same look, label and identifier, plus the menu); `CalendarContentView` passes
  `onReschedule` / `onCancel` as for the day list and the grid.
- `CalendarHeader.dateRow`: `ViewThatFits` between the one-row layout and the date with Today / previous / next
  under it.
- `CalendarAuditUITests`: Day/Week by index 0/1 in every language; at AX5 the week step long-presses a week visit,
  opens Reschedule and closes it (before the audit: the clipped-text audit changes the text size and the list is
  rebuilt for a moment after it); asserts Next lies inside the window. New helper `dragContentUp()` (slow drag with a
  hold) replaces `swipeUp()` there, so the lazy week list does not fling past the visit it found.
- DESIGN.md: "Calendar at accessibility sizes" under wave 4.

## Tests

- `scripts/test.sh only BelloHubUITests/CalendarAuditUITests BelloHubUITests/CalendarUITests`: 7 passed, 0 failed
  (all five audit locales, default and AX5).
- `scripts/test.sh fast`: 3008 passed, 0 failed.
- SwiftLint clean on the touched files; no build warnings.
