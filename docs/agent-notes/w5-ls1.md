# w5-ls1: localization screenshots pass in all 14 localizations (LS-1)

Branch flow/w5-ls1, worktree .claude/worktrees/w5-ls1.

## Findings (first en,it run with screenshots)
- [en/en-GB cancel-policy] "3 times", [it cancel-policy] "Nessun limite": the screenshots show the chips whole, but the
  same screen showed a real bug the audit did not report: "12 hr" / "12 h" broke onto two lines in the Free changes
  chips (en and it). Cause: a chip placed at its natural width is rounded to the pixel grid, and the padding then
  offers the text a hair less than its one-line width, so it wraps ("12 hr") or sits a fraction short ("3 times",
  reported as clipped). The S11 fix (FlowLayout placing one-line children with no proposal) did not reach the text,
  because the chip re-offers its rounded size to its label.
  A ViewThatFits try (fixed one-line label first) did not help: ViewThatFits sees the same short offer.
  Fix: `OneLineFit` (DesignSystem/Components), a one-child layout around every chip label in `BelloButtonStyle`: while
  the offer is within 1 pt of the line it reports the line rounded up to whole points and places the text with no
  proposal; below that it wraps as before (long labels at large sizes). Tests: BelloHubTests/DesignSystem/OneLineFitTests.
- [it calendar] "Agenda": the Calendar's system bar title, drawn whole at the leading edge beside the "This week" group.
  Audit false positive; filtered in check() for the calendar screen only (unidentified element inside the navigation
  bar). Its fit is measured in every localization by NavigationTitleFitTests (main.tab.calendar).

## Done
- OneLineFit + chip style; test filter for the Calendar bar title.

## In progress
- en,it run with OneLineFitTests to confirm.

## Left
- All 14 localizations once + BookingSettings UI tests in one run; merge flow-completeness; fast.

## Decisions
- Chip labels may be up to 1 pt wider than their text (whole-point rounding); not visible, keeps the line whole.

## Keys for the copywriter
- None (no visible text added, changed or removed).
