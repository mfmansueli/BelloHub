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
| WORK-13 blocks editable, listed, range up to 180 days | 9a340801 | BlockListViewModelTests, BlockTimeViewModelTests(+Edit), NavigationTitleFitTests, CalendarUITests |
| WORK-20 badge on a refused / unsynced visit block | 4133ff9f | CalendarVisitTextTests |
| WORK-22 Reschedule: no dead button, always Message | c2afa701 | build + fast |
| WORK-21 This week acts, other weeks, waitlist tile (checked complete on resume) | d1db8d03 | WeekGlanceViewModelTests |
| JOURNEY-05 "Your day" opens today; Running late only today | aabea4da | NotificationDestinationTests |
| JOURNEY-09 Follow-ups due reads the record marks; Not back replaces Return due | 639ee968, tests a2d798fe | FollowUpQueueTests, NotificationPlannerFollowUpsTests, ListViewModelsTests |
| WORK-28 copy pass (copywriter) | d348c108 | check-strings --final |
| Tests after JOURNEY-09 / WORK-09 (Not back, sealed cancel reason; docs/05) | a2d798fe | VaultEncryptionTests, ListViewModelsTests |
| JOURNEY-02 client cancel reaches the server as the client's; no e-mail for a past visit | c3720521 | firebase unit ownerRestore (canRestore, cancelEmailGoes), integration ownerBookings + ownerUndo, RemoteInboxRepositoryTests.cancelForTheClient, LinkVisitChangeTests, BookingSyncServiceTests |
| SwiftLint clean (w4-work files) | ef9d0d4a | build |
| JOURNEY-19 her Accept not news; a move offers the freed time to the waitlist | 585e491b | firebase unit freedTime (written first), integration triggersAndPlan, RescheduleRequestViewModelTests.acceptIsNotNews |
| JOURNEY-13 aftercare before the booked end says when the check-in link can go | 2744a2d3 | MessageClientViewModelTests.aftercareBeforeTheEnd |
| JOURNEY-04 close the day: nudge, badge, a year listed | 6b93e761 | DayCloseNudgeTests, NotificationPlannerTests.closeTheDay, AlertsBadgeTests |
| JOURNEY-20 daily-work copy + copywriter pass on w4-work keys | 0f8ca06e | check-strings --final |
| JOURNEY-02 integration tests fixed (late cancels on) | d0eb9d55 | emulator 374/374 |
| SwiftLint + catalog prune | 4dc6c2cc | fast 2862/2862, no warnings |

## Left

- JOURNEY-04: a close still does not reach the server (the client's page reads "Completed" from the clock and offers the
  check-in for a visit she did not come to). Needs a server call (`markVisitClosed`-like); not in this slice's scope.
- JOURNEY-19: "from → to" on the booking activity card, and a moved-then-confirmed booking that still reads
  "rescheduled" (the app does not read `lastClientAction`).
- JOURNEY-20 web keys (bk10.whyText, bk9.late.knows, cl5.closed.text): w4-web.
- docs/strings/message-templates.json (reference prototypes, read by check-strings.py) still has "we missed you today"
  and "a few openings this month" (winBack, noShowFollowUp): shared doc, left for the coordinator.

## Decisions

- WORK-04 was fixed in wave 3 (ded76e96); only the row was stale.
- WORK-09: Block time does not offer the waitlist: the time it closes is not free. Only Cancel's done screen does.
  The private cancel reason is hers (vault, encrypted, now in docs/05 section 1), never sent.
- WORK-13: a long holiday is a From/Until range up to 180 days; Save changes writes the new block before removing the old.
- WORK-14: "Keep them" is the default; cancelling is a deliberate choice; one list with Open WhatsApp per client.
- WORK-22: the "Message on WhatsApp" switch is gone; the done screen always offers Message first.
- JOURNEY-09: a client whose only visit was missed or canceled stays out of To reach out (no visit happened to follow up).
- JOURNEY-02: a client cancel she records sends no e-mail at all (the client asked her, so knows); her own cancel e-mails
  only while the visit is ahead. Late = the booking's own policy (same rule as the page's cancel). Her undo works for a
  recorded client cancel too (recordedByOwner), removes its late mark and sends no "back on" e-mail. The app sends it as
  a new queue case so an older saved queue still decodes. The importer keeps the server's client cancel (late flag from
  the server), as before.
- JOURNEY-04: the nudge rings once per day for that day's open visits (earlier open visits wait in the list and the
  badge); it comes 30 minutes after her last visit of the day, never before 19:00 (no closing hour read). Listed for 365
  days instead of 30.
- JOURNEY-13: the app-only option (the sheet says when the link can go), not a /checkin link before the end: the page
  is w4-web's and an early link would open "No check-in to send".
- JOURNEY-19: only the client's own move (lastClientAction "rescheduled") matches the waitlist on the old time; her
  Accept frees the time too but pushes nothing (her own doing), and the Waitlist board in the app already shows it.

## Keys (for the copywriter) — reviewed by bellohub-copywriter 2026-11-26

Batch: Config/Locale/strings/w4-work.json.

Added: visitForm.unsaved.title, visitForm.unsaved.message, visitForm.unsaved.discard, treatmentFlow.error.reuse,
beforeYouStart.photoReminder, cancelAppointment.reason.title, cancelAppointment.reason.prompt,
cancelAppointment.rescheduleInstead, cancelAppointment.done.waitlist, blockTime.edit.title, blockTime.saveChanges,
blockTime.removed.title, blockTime.range.toggle, blockTime.range.count, blockList.title, blockList.empty.title,
blockList.empty.message, blockList.allDay, weekGlance.previousWeek, weekGlance.nextWeek, weekGlance.backToThisWeek,
weekGlance.tile.waitlist, weekGlance.day.hint, messageClient.aftercare.checkInLater, notification.closeDay.title,
notification.closeDay.body, quickReplies.default.comeBack.text.v1 (old wording, never shown).

Changed: appointment.message.noShow (s6-appointment.json), quickReplies.default.comeBack.text (s5-booking.json), and in
the WORK-28 pass (d348c108): appointment.register.message, visitDetail.group.result, record.field.reaction,
treatmentFlow.saved.reaction.message, appointment.action.undoNoShow, followUpQueue.reason.unfinished,
appointment.manualSync.conflict.title/message, appointment.manualSync.failed.title/message,
appointment.noShowHistory.title, appointment.action.noShow, cancelAppointment.notice.late,
cancelAppointment.notice.lateCounts, noShowMark.title, noShowMark.done.excused, noShowCount.off, noShowHistory.title,
noShowHistory.kind.noShow, noShowHistory.empty.title/message, treatmentFlow.camera.denied.message,
treatmentFlow.camera.private, treatmentFlow.camera.unavailable.message, treatmentFlow.register.manual,
treatmentFlow.register.reason.denied/language/notAvailable, treatmentFlow.register.start, visitForm.section.result.

Removed: blockTime.done.message, reschedule.message.title, reschedule.message.subtitle, reschedule.done.back.

Copywriter's open point (not in this slice): blockTime.reason.holiday says "Holiday" in American English where
availability.dayOff.kind.vacation says "Vacation".

## Shared files touched

- MainNavigation (openCalendar(on:), calendarDay), NotificationDestination (calendarToday), NotificationPlanner input
  (record marks, dayVisits), NotificationTexts (closeDay), NotificationService, FollowUpQueue / FollowUpPlanner,
  WaitlistBoard (freed time first), AgendaDestinations (switch split), MainView (badge).
- Inbox: InboxRepository protocol (`cancelBookingByOwner(id:byClient:)`), OutboundAction (new case
  `cancelBookingForClient`), OutboundQueue, LinkVisitChange (`.cancelled(bookingID:by:)`), RemoteInboxRepository,
  UITestInboxRepository, OfflineInboxRepository, InboxServices, BookingSyncService (Accept marked seen),
  FakeInboxRepository (accept moves the booking).
- Server: contracts/owner.ts + schemas.json (cancelBookingByOwner `by`), docs.ts (`recordedByOwner`),
  cancelBookingByOwner, restoreBookingByOwner, lib/waitlistMatch.ts (`freedTimeOf`), triggers/handleBookingWritten,
  API.md. Not deployed.

## Tests

- Resume: fast after the merge crashed in ListViewModelsTests (JOURNEY-09 test not updated): fixed in a2d798fe.
- Second fast: 2853/2854, BookingImporterTests.cancelDetails (an importer change of mine, reverted) and SwiftLint
  warnings (fixed in ef9d0d4a). Firebase unit 1043 passed; emulator could not start (port taken by another worktree).
- Third run (2026-11-26, after the last merge of flow-completeness, already up to date): fast 2862/2862, no
  warnings (4dc6c2cc fixed two SwiftLint lines and pruned the four removed keys from the catalog); Firebase unit
  1046/1046; emulator rules 67 + use cases 374 passed (d0eb9d55: the JOURNEY-02 cases turn late cancels on, the seed
  has them off); UI only ClientRecordUITests + InboxUITests 11/11; check-strings --final passed.

## Open questions

- none (money, legal or account).
