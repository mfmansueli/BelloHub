# w5-japp1 (wave 5, R1): daily work, records, plans in appointments (FT-01..04)

Branch `flow/w5-japp1` from `flow-completeness` (292f5c2a). Plan: docs/plans/wave-5.md rows FT-01..04 (and the
CP-04 calendar hint line C0 left for this slice). Not pushed, not deployed.

## Done

| Item | Commit | Tests |
|---|---|---|
| FT-01 `closeBookingByOwner` app side: `OutboundAction.Kind.closeBookingByOwner(BookingClose)` (new case, an older saved queue still decodes; aggregate `booking:<id>`, so it keeps its order with her other changes to the booking), `InboxRepository.closeBookingByOwner` (remote, offline, UI-test and fake), `LinkVisitChange.closed` / `.noShowCorrected`; Mark completed and a close in Visits to close send `completed`; undo of a completed visit sends `reopened`; a no-show sends `markNoShow` (when a phone is known) then `noShow`; undo of a no-show sends `unmark` then `reopened`; a no-show corrected into completed sends `unmark` then `completed`; the comment at LinkVisitChange.swift:11 fixed | 144d2660 | `LinkVisitChangeTests` (closes, queue round trip), `RemoteInboxRepositoryTests` (schema, TRY_AGAIN is `busy`), `BookingSyncCloseTests` (6: completed, no-show order, no phone, reopen, undo no-show, TRY_AGAIN waits then goes) |
| FT-02 Edit appointment links a visit to a treatment plan or takes it out (`AppointmentEditRules.PlanLink`, `EditAppointmentPlanSection`) | ac80c307 (+ identifier for "No plan" in the UI-test commit) | `AppointmentEditRulesTests.planLink`, `EditAppointmentViewModelTests` (links, keeps and removes, no plans); UI `AppointmentUITests.testEditTakesAVisitOutOfItsPlan` |
| CP-04 calendar hint "Tap a free hour to book it." under a day with visits (`CalendarViewModel.showsFreeHourHint`) | f89e2638 | `CalendarViewModelTests.freeHourHint`; UI `CalendarUITests.testBookFromAFreeHourThenRescheduleIt` asserts it |
| FT-04 `Managers/Agenda` readers off Screens types: 16 pure types moved unchanged to Models/Agenda, Models/Health, Models/Record; their tests to BelloHubTests/Models; `VisitContext` in its own file | a00113e0 | moved tests unchanged |
| FT-03 RT-13 camera (permission read again on return; visit saved before Settings; text says the draft stays even if Bello Hub restarts), patch test "not required" neutral, RecordMark applies visit-day corrections (`RecordCorrection.visitDay` clear, `RecordCorrectionMark`, `RecordMark.applying`, both repositories), switched-off services keep narrowing a record field (visit form, template summary, services sheet) | daed268c | `RecordMarkTests`, repository contract test (both flavors), `VisitDetailViewModelTests` (mark follows the corrected day), `RecordTemplateRequiredTests`, `RecordTemplateSwitchedOffServicesTests` |
| FT-03 "a finalized record edited into an invalid state leaves silently": already fixed by WORK-10 (6f019cc8, `TreatmentCloseRule`); nothing to do | — | existing |

## Test runs

- `fast` 3043/3043 on 144d2660 (the first FT-01 build). The SwiftLint warnings it showed (three complexity, two body
  lengths, a line, an unused result) were fixed before the FT-01 commit.
- `fast` 3048/3048 on daed268c, zero warnings.
- `only` Calendar, CalendarAudit, Appointment, AppointmentAudit, TreatmentFlow, TreatmentFlowAudit and TreatmentPlan UI
  tests on 57099ee2: 27/28. The one failure: `TreatmentFlowAuditUITests.testFlowAtDefaultSize` in German flagged the
  system compact date picker's own "26.11.2026" as "not human-readable". It is not from this slice (the picker dates
  from 1f4a3aa6 and the heuristic depends on the day's date). The audit now skips a description issue inside a date
  picker (fcc284b0), and the test passes in de and en.
- Merged flow-completeness at af1b34c2 (76bebd43). It brought docs only, with conflicts in three flow/plan rows: both
  sides kept, FT-01's app fix next to w5-doc's 6b93e761 notes. `fast` 3048/3048 after the merge.

## Decisions (owner's delegation, small and reversible)

- J1-1: a no-show sends the count first (`markNoShow`, per phone) and then the close (`noShow`), in the same queue
  aggregate. While the server still has the CL-02 stub (TRY_AGAIN), the close waits and the count already went; a
  no-show with no phone known now reaches the server too (the close only).
- J1-2: a no-show corrected into completed unmarks the count (`unmark`) and closes as completed: the visit happened,
  so it must not count against the client. Undoing a no-show also sends `reopened` after `unmark`, so a booking whose
  phone is unknown is confirmed again too.
- J1-3: a close of a visit she had cancelled is not sent (the server refuses it and keeps the cancel; her own cancel
  already reached it).
- J1-4: choosing a plan in Edit appointment does not change the booked service (on a link visit that would e-mail the
  client); New appointment still picks the plan's service, since nothing is booked yet.
- J1-5: the free-hour hint shows only on the timeline (the accessibility-size list has its own Add button), only on a
  day with visits that is open and not over.
- J1-6: RT-13: iOS restarts an app when its camera permission changes, so the fix is to save first and say so; when
  iOS does not restart it, the screen reads the permission again on return.
- J1-7: a visit-day correction keeps the new day in the clear (`RecordCorrection.visitDay`): the record's own day
  (`performedAt`) is already clear, so nothing new is exposed, and the marks never open a sealed part. Corrections
  written before this keep being read by the record's screens only.
- J1-8: a record field set for services that are all switched off is asked at none of the other services (it waits
  for the service); only deleted services stop narrowing it. Before, it was asked everywhere and a save of its sheet
  dropped the switched-off ids.

## Left

- FT-02 rest, in J-app2's files: the client list's "due" filter (`Screens/Clients/Support/ClientListBuilder.swift`,
  `FollowUpPlanner.dueFollowUps`), the local "returns due" notification (`Models/Notifications/NotificationPlanner`)
  and plans in Export all (`Managers/Export`). The plan rule they need already exists in `Models/Agenda`
  (`SessionPlanRebook`, used by the follow-up queue). For J-app2 or the coordinator.
- Server: SV-01 (J-server) replaces the stub's handler; until it is deployed, closes wait in the queue (by design).
- JOURNEY-19 (FT-07) is J-app2's row (activity card in `Screens/Alerts`), not done here.
- Copywriter and translator pass on the keys below.

## Keys for the copywriter

Batch: Config/Locale/strings/w5-japp1.json.

- Added: `calendar.day.freeHourHint` "Tap a free hour to book it." (CP-04 draft from w5-c0.md; 12 hand-written
  localizations).
- Changed: `treatmentFlow.camera.denied.message` (batch s7-flow.json, all 12): "To take photos here, allow the camera
  in Settings. What you wrote stays saved as a draft, even if Bello Hub restarts. You can also add a photo from your
  library." (was "…, or add a photo from your library instead.").
- Reused, unchanged: `newAppointment.section.plan`, `newAppointment.plan.none`, `newAppointment.plan.option` (Edit
  appointment's plan picker), `services.badge.inactive` ("Switched off", in "Ask this field for…").
- Removed: none.
