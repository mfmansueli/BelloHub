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

## 2. WORK-05 (done, dadc9ba)
- New appointment: under "No active services" an "Open Services" button (`newAppointment.service.openButton`) opens
  ServicesView in a sheet with Done; on dismiss the sheet reloads, so a service switched on or added is offered.
- Fixed in passing: the sheet's Cancel/Close button showed its key ("common.cancel": a String, not a key).
- `-uiNoActiveServices` (CalendarUITestSeeding.switchServicesOffIfRequested, called at the end of UITestSeeding).
- UI test: CalendarUITests.testNoActiveServicesOpensServicesFromNewAppointment (passes).

## 3. WORK-06 (done)
- Cancelled or no-show visit: primary "Book a new time" (`.bookAgain`) opens New appointment for the same client and
  service. Right after she closes a visit (15 min, `AppointmentTransitions.undoWindow`, from `updatedAt`), a link
  "Undo completed" / "Undo no-show" / "Undo cancellation" reopens it (`AppointmentTransitions.canReopen/reopened`,
  `AppointmentService.reopen`, `AppointmentViewModel.reopen`): booked, or confirmed when the client had confirmed;
  cancel and no-show details cleared.
- Server side: undoing a no-show of a link visit reports `LinkVisitChange.noShowForgiven` (existing queue path
  `forgiveNoShow`): the server's count forgets the mark. Undo of a close: no server call (the server never heard of it).
  Undo of a cancel is NOT offered for a visit with a bookingID: the server already freed the time and e-mailed the
  client, and there is no call to restore a booking.
- BookingImporter: a server "noShow" no longer overrides the phone (only she marks no-shows, from this app), so an
  undone no-show is not closed again by the next sync.
- FOR THE SERVER AGENT (firebase/): (a) `markNoShow` action `unmark` (or a flag on `forgive`) that also puts the
  booking back from `noShow` to `confirmed`, so the client's manage page and the count agree after her undo; the app
  would then enqueue it instead of `forgiveNoShow` for an undo. (b) optional `restoreBookingByOwner` to undo her
  cancel of a link visit within minutes (re-holding the slot if still free, e-mailing the client); until then the app
  offers "Book a new time" only.
- ASSUMPTION: 15 minutes is "right after the change"; tapping a stale undo after that shows the action error.
- Tests: AppointmentReopenTests (new), AppointmentActionRulesTests, AppointmentViewModelTests (+ RecordingLinkChanges
  fake), AppointmentUITests.testANoShowOffersANewTimeAndCanBeUndone / testAMistakenCompleteIsUndone. All unit tests
  passed in the same run. Note: on iOS 26 "Register this visit now?" is a popover whose Later is the tap outside.

## 4. CLI-05 + prefilled choices (done)
- Patch test: `PatchTestDraft.result` starts nil; `PatchTestRules.canSave` needs it; the sheet says "Choose the result
  you saw." (`patch.result.choose`) while none is chosen.
- Incident (only the prefill part of WORK-03): `IncidentDraft` starts with no symptom, no severity
  (`IncidentSeverity?`), no area, no action; `canSave` needs a symptom and a severity. The "Follow up" toggle default
  (on) is left to flow-mailbox, who owns that feature.
- Visit result (WORK-26 second half): a result she did not pick is stored as the new `RecordResult.notRecorded`
  (chip "Not recorded"), never as neutral; it reads back as no pick; the picker shows `RecordResult.choices` only.
  Older records saved with no pick stay "neutral" (cannot be told apart). An older app version reads "notRecorded"
  as its fallback (neutral).
- Not done: saved patch-test rows still cannot be opened or edited (second half of CLI-05's text).
- Tests: PatchTestRulesTests, PatchTestViewModelTests, IncidentRulesTests, IncidentViewModelTests,
  TreatmentRecordBuilderTests; UI: HealthUITests (Save waits for the result), RecordUITests incident (Save waits),
  HealthAudit/RecordAudit adapted. All unit tests + HealthUITests, RecordUITests incident and TreatmentFlowUITests pass.

## 5. CLI-03 merge keeps every field (done)
- `ClientMergeField` (name, phone, email, birthday) and `ClientMerger.conflicts(keeping:merging:)`: only fields where
  both profiles have a different value (name compared without case/accents; e-mail without case; the same birthday
  with a year on one side only is one birthday, the one with the year wins). `merged(..., takingFromMerged:)`.
- `ClientRepository.mergeClient(keeping:merging:takingFromMerged:)` (+ extension for the two-argument form); both
  repositories and FlakyHealthRepository updated.
- UI: in the merge sheet, a profile with conflicts pushes "Choose what to keep" (`ClientMergeConflictsView`, native
  inline pickers, the kept profile's value chosen at first, Merge button + "cannot be undone" footer); without
  conflicts the old confirmation dialog stays.
- Tests: ClientMergerConflictsTests (new), ClientMergeViewModelTests, RepositoryClientMergeContractTests,
  ClientsUITests.testMergingProfilesWithTwoPhonesAsksWhichToKeep.
- ASSUMPTION: the value she does not choose is dropped (her choice); it is not copied into the private note.

## 6. CLI-02 / D62-2: e-mail optional (done)
- `ClientFormRules`: `.emailMissing` removed; the phone stays required (typed twice) for a new client; an e-mail she
  types is still checked lightly and must match its confirm field. Field labels already matched (Email "Optional",
  phone with no "Optional"). String `clientForm.email.missing` removed (s4-clients-ui.json, merge --prune).
- Tests: ClientFormRulesTests, ClientFormViewModelTests, ClientsUITests.testANewClientWithoutAnEmailSaves.

## 7. WORK-07 / D62-7: edit a booked visit (done)
- Toolbar "Edit" on 3.2 Appointment while the visit holds its time → `EditAppointmentView` (Screens/Appointments/Edit/):
  service picker, length, overlap warning, time + "Change time" (switches the sheet to Reschedule, which already
  tells the server), private note. Rules: `AppointmentEditRules` (Support/); store: `AppointmentService.edit`.
- The service changes only while `bookingID == nil` (the server does not know the visit yet; a queued
  registerManualBooking reads the visit when it is sent, and a failed one is retried). A link visit or a registered
  manual visit keeps its service. The private note is stored in the vault (sealed key `privateNote`), never sent.
- FOR THE SERVER AGENT (firebase/): to change the service of a visit the server knows, either let
  `registerManualBooking` update an existing doc that the app re-sends (the app skips it today when bookingID is set),
  or add `updateBookingByOwner { bookingId, serviceId, serviceName, serviceMinutes, addOns, timing }` with the same
  occupancy check as moveBookingByOwner and a client e-mail. Then `AppointmentEditRules.canChangeService` drops the
  bookingID condition.
- ASSUMPTION: add-ons and guests stay as booked when the service changes; a longer service that overlaps another
  visit cannot be saved (change the time first).
- Tests: AppointmentEditRulesTests, EditAppointmentViewModelTests, AppointmentUITests.testEditABookedVisitAndWriteHerPrivateNote.

## 8. WORK-08 / D62-8: "She confirmed" button (done)
- flow-web added the server call and the queue (a4b9005); the app part: "She confirmed" in the "No answer yet" row of
  3.2 Appointment (`appointment.sheConfirmedButton`) → `AppointmentViewModel.markClientConfirmed` →
  `AppointmentService.markClientConfirmed` (a link visit reports `LinkVisitChange.clientConfirmed`).
- Tests: AppointmentViewModelTests.sheConfirmed, AppointmentUITests.testSheConfirmedEndsNoAnswerYet.

## Final state (2026-11-25)
- flow-completeness merged in (abb6f2c, one conflict in docs/flows/daily-work.md resolved: ours for WORK-05/06/07,
  theirs for WORK-08). scripts/check-strings.sh --final: no errors (strings rewritten: neutral client, siz in Turkish,
  kamu in Indonesian; nothing added to COPY_PENDING).
- test.sh fast: 2721 passed, 0 failed. UI (only): AppointmentUITests (all), ClientsUITests merge + no-email,
  HealthUITests, RecordUITests incident, TreatmentFlowUITests, CalendarUITests no-active-services: passed.
- Not run, per the owner's cadence: full, ui, check-warnings.sh (after the last wave).
- Left: CLI-05 second half (open/edit saved patch-test rows); WORK-03 follow-up and opening incident rows
  (flow-mailbox); server asks in sections 3 and 7.
