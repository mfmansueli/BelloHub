# w4-work: daily work (wave 4, 2026-11-25/26)

Branch `flow/w4-work` (worktree `.claude/worktrees/w4-work`), from flow-completeness. flow-completeness merged in
at 8a8cbf7b (wave 3 + journeys audit) and again on resume (2026-11-26, w3-lang2 fourth pass). This file was missing at
the usage-limit stop and was rebuilt from the commits on resume.

## Done

| Item | Commit | Tests |
|---|---|---|
| WORK-04 Send aftercare on Saved | stale: ded76e96 (wave 3) | AftercareMessageTests (wave 3) |
| WORK-12 calendar keeps its week, no skeleton | 55dde35f | CalendarViewModelTests |
| WORK-10 closing a record whose last change failed asks | 6f019cc8 | TreatmentCloseRuleTests |
| WORK-19 failed save for next time says so | 2df2165d | TreatmentFlowViewModelTests |
| WORK-16 Book from Follow-ups keeps the service | c3720f4b | FollowUpQueueTests |
| WORK-17 photo reminder in Before you start | b39df6d8 | ClientMessageHealthFormTests |
| WORK-15 No consent / No patch test open the health step | e8d5f1b7 (first half 6346e625, wave 3) | AppointmentUITests |
| WORK-14 Block time keeps visits by default; one list to tell clients | c6736a2e | BlockTimeViewModelTests |
| WORK-09 Cancel: private reason, Reschedule instead, waitlist | 0002ccc6 | WaitlistBoardTests, CancelAppointmentViewModelTests |
| WORK-13 blocks editable, listed, range up to 180 days | 9a340801 | BlockListViewModelTests, BlockTimeViewModelTests, NavigationTitleFitTests, CalendarUITests |
| WORK-20 badge on a refused / unsynced visit block | 4133ff9f | CalendarVisitTextTests |
| WORK-22 Reschedule: no dead button, always Message | c2afa701 | build + fast |
| WORK-21 This week acts, other weeks, waitlist tile | d1db8d03 | WeekGlanceViewModelTests |
| JOURNEY-05 "Your day" opens today; Running late only today | aabea4da | NotificationDestinationTests |
| JOURNEY-09 Follow-ups due reads the record marks; Not back replaces Return due | 639ee968 | FollowUpQueueTests, NotificationPlannerFollowUpsTests |
| WORK-28 copy pass (copywriter) | d348c108 | check-strings --final |

## In progress / left

- JOURNEY-02 (client cancel reaches the server as a client cancel; no e-mail for a past visit)
- JOURNEY-04 (close the day: evening nudge counts visits to close; badge; no vanishing after 30 days)
- JOURNEY-13 (aftercare before the booked end keeps the check-in link or says when)
- JOURNEY-19 (her own Accept is not news; a client's move offers the freed time to the waitlist)
- JOURNEY-20 daily-work copy (appointment.message.noShow, quickReplies.default.comeBack.text)
- Copywriter review of the w4-work keys (below), then the final fast run.

## Decisions

- WORK-09: Block time does not offer the waitlist: the time it closes is not free. Only Cancel's done screen does.
  The private cancel reason is hers (vault, encrypted), never sent.
- WORK-13: a long holiday is a From/Until range up to 180 days; Save changes writes the new block before removing the old.
- WORK-14: "Keep them" is the default; cancelling is a deliberate choice; one list with Open WhatsApp per client.
- WORK-22: the "Message on WhatsApp" switch is gone; the done screen always offers Message first.
- JOURNEY-09: a client whose only visit was missed or canceled stays out of To reach out (no visit happened to follow up).

## Keys (for the copywriter)

Batch: Config/Locale/strings/w4-work.json.

Added: visitForm.unsaved.title, visitForm.unsaved.message, visitForm.unsaved.discard, treatmentFlow.error.reuse,
beforeYouStart.photoReminder, cancelAppointment.reason.title, cancelAppointment.reason.prompt,
cancelAppointment.rescheduleInstead, cancelAppointment.done.waitlist, blockTime.edit.title, blockTime.saveChanges,
blockTime.removed.title, blockTime.range.toggle, blockTime.range.count, blockList.title, blockList.empty.title,
blockList.empty.message, blockList.allDay, weekGlance.previousWeek, weekGlance.nextWeek, weekGlance.backToThisWeek,
weekGlance.tile.waitlist, weekGlance.day.hint.

Removed: blockTime.done.message, reschedule.message.title, reschedule.message.subtitle, reschedule.done.back.

Changed (WORK-28 copywriter pass, d348c108): appointment.register.message, visitDetail.group.result,
record.field.reaction, treatmentFlow.saved.reaction.message, appointment.action.undoNoShow,
followUpQueue.reason.unfinished, appointment.manualSync.conflict.title/message, appointment.manualSync.failed.title/message,
appointment.noShowHistory.title, appointment.action.noShow, cancelAppointment.notice.late,
cancelAppointment.notice.lateCounts, noShowMark.title, noShowMark.done.excused, noShowCount.off, noShowHistory.title,
noShowHistory.kind.noShow, noShowHistory.empty.title/message, treatmentFlow.camera.denied.message,
treatmentFlow.camera.private, treatmentFlow.camera.unavailable.message, treatmentFlow.register.manual,
treatmentFlow.register.reason.denied/language/notAvailable, treatmentFlow.register.start, visitForm.section.result.

## Shared files touched

- MainNavigation (openCalendar(on:), calendarDay), NotificationDestination (calendarToday), NotificationPlanner input
  (record marks), FollowUpQueue / FollowUpPlanner (service of the last visit, Not back replaces Return due),
  WaitlistBoard (freed time first).

## Tests

- Resume: fast run after the merge (result below).

## Open questions

- none (money, legal or account).
