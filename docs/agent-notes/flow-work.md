# flow-work (daily work items of the flow map)

Branch flow/work, worktree .claude/worktrees/flow-work. Items from docs/flows/daily-work.md and docs/flows/clients.md.

## 1. WORK-02 (done)
- `TreatmentRecord.returnWeeks: Int?` (clear, not sealed: scheduling like the appointment times; `RecordMark` reads
  it without opening the sealed part). Written only when the next-session note is one of the "Come back in" chips
  (`TreatmentFlowViewModel.chosenReturnWeeks`); a note in her own words stores nil. docs/05-DATA-MODEL.md updated.
- `FollowUpPlanner.dueFollowUps/winBack` take `marks`: the last visit is the latest of the completed bookings and the
  finalized records with no booking (walk-ins, `visitDate`); the interval is the record's `returnWeeks`, else the
  service's. Fed from `AgendaDigest.Input.recordMarks` (AgendaDigestService.recordMarks), `ClientListBuilder`
  (`marks:` replaces `walkIns:`), `WeekGlanceViewModel`.
- Tests: FollowUpPlannerRecordsTests (new), TreatmentFlowViewModelTests (returnWeeks), RepositoryRecordContractTests.
- ASSUMPTION: a correction of the next-session note on a locked record does not change `returnWeeks`; records from
  before the field (text "4 wk") are not parsed back.
