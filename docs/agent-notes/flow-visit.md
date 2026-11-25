# flow-visit agent notes (branch flow/visit)

Worktree: .claude/worktrees/flow-visit. Strings for this slice are authored in Config/Locale/strings/flow-visit.json
(merge with `python3 scripts/merge-strings.py Config/Locale/strings/flow-visit.json`).

## 1. CALENDAR-APPOINTMENTS-01 (done)
- One owner: `AppointmentTransitions.canMoveOrCancel` (status.holdsTime). `AppointmentService.reschedule/cancel`
  throw `AppointmentTransitions.Refusal.closed` for a closed visit; calendar context menus (VisitBlock, VisitListRow)
  only offer Reschedule/Cancel when the rule allows; RescheduleViewModel gains phase `.closed` (notice
  "reschedule.closed") on load and when a confirm is refused; CancelAppointmentViewModel and AppointmentActionRules
  call the same rule.
- Tests: AppointmentTransitionsTests, AppointmentServiceTests, RescheduleViewModelTests.
- Fast run: everything passed except timing-based suites (BookingSyncService, PublishingService, Policy ViewModels;
  24 s Wait.until timeouts while other agents load the Mac); those three suites pass when run alone.
