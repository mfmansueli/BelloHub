# w4-plans: treatment plans (wave 4, 2026-11-26)

Branch `flow/w4-plans` (worktree `.claude/worktrees/w4-plans`), from flow-completeness. The first session stopped at the
usage limit and saved its work as `docs/agent-notes/w4-plans.patch`; this session merged flow-completeness (b3c76d73),
applied the patch cleanly, built it, fixed the five SwiftLint warnings, wrote the tests, the strings batch and the docs.

## Items

| Item | Commit | Tests |
|---|---|---|
| Treatment plans (WORK-01, D62-9): plan on the client (service, sessions, interval, sessions done before, sealed notes, reminder), visits linked from New appointment and the visit form (record + booking), session n of N on the record, the appointment, Before you start and the visit details, "Book session n" with the plan's day, rebook reminder in To reach out, finish / stop / resume, plans in the one-client export | 15bdb651 | SessionPlanProgressTests, SessionPlanRebookTests, SessionPlanChoiceTests, SessionPlanCodingTests, SessionPlanRulesTests, SessionPlanViewModelTests, FollowUpPlannerPlansTests, FollowUpQueuePlanTests, FollowUpReasonTextTests, ClientProfileBuilderTests, RecordExportPlansTests, TreatmentRecordBuilderTests, TreatmentRecordDecodingTests, NewAppointmentPlanTests; UI TreatmentPlanUITests |
| Strings: sessionPlan.* moved to Config/Locale/strings/w4-plans.json, new keys in every localization | 37aa3b1d | check-strings --final, NavigationTitleFitTests (sessionPlan.newTitle inline) |
| Unit and UI tests | see the commit list below | scripts/test.sh fast: running |
| DESIGN.md "Treatment plans, wave 4", daily-work.md WORK-01 / WORK-18 / 3.2 / 3.3 / 4.8 / queue rows, clients.md CLI-07 note | see the commit list below | - |

Row check: WORK-01 was not stale (no screen created a plan, `Appointment.sessionPlanID` was never set). WORK-18 is a
decision (D62-9): "only through treatment plans", marked with 15bdb651. CLI-07 stays open; its "session plan card not
tappable" part is fixed by 15bdb651 (noted in the row).

## Design (what 15bdb651 does)

- Model (shared files, small): `SessionPlan` + `serviceID?`, `serviceName?` (copied), `sessionsBefore?`, `notes?`,
  `endedAt?`, `ending?` (`SessionPlanEnding` finished/stopped; an unknown raw value reads as stopped); `title` = her
  name else the service's; all new fields optional, older plans decode. Sealed keys `name`, `notes` (index textKey =
  serviceName, statusRaw = ending); docs/05 updated. `TreatmentRecord.sessionPlanID?` and `RecordMark.sessionPlanID?`
  (clear, like returnWeeks). `SessionStepState.booked`.
- Pure rules: `SessionPlanProgress` (done = completed linked bookings + finalized linked records, one visit once;
  booked = linked bookings that hold time; the rest suggested at the interval), `SessionPlanStatus`,
  `SessionPlanChoice` (one owner for which plans are offered), `SessionPlanRebook` (due: reminder on, not ended,
  nothing booked, no upcoming visit of the plan's service, day reached), `SessionPlanRules` (form), `VisitPlanSession`.
- Shared services touched (small): `ClientRepository.allSessionPlans()` (SwiftData, in-memory, FlakyHealthRepository
  fake), `AgendaDigestService.sessionPlans`, `AgendaDigest.Input.plans`, `FollowUpPlanner.dueFollowUps(plans:)`,
  `FollowUpReason.planSessionDue`, `FollowUpItem.serviceID/sessionPlanID/suggestedDay`, `FollowUpAction.booking(for:)`
  (FollowUpRowCard.onBook now passes the item: w4-work's WORK-16 only has to set `item.serviceID` for plain returns),
  `AppointmentService.setSessionPlan`, `NewAppointmentPrefill.sessionPlanID/day`, `AppointmentBuilder.Choice.sessionPlanID`,
  `ClientsRoute.sessionPlan`, `AgendaRoute.sessionPlan(clientID:planID:)`. The confirmation-message extension of
  NewAppointmentViewModel moved to `NewAppointmentViewModel+Messages` (file length).
- Screens: 4.8 rebuilt (SessionPlanContentView, SessionPlanFormFields, SessionPlanTimelineCard), ClientPlansSection +
  "New treatment plan" in the record menu, NewAppointmentPlanSection, VisitPlanCard, VisitPlanRow; DESIGN.md has the
  paragraph.
- Lint fixes in this session: `VisitPlanSession.make` reads the record's booking from the client's appointments (5
  parameters); the plan screen's timeline is `SessionPlanRules.plan` + `SessionPlanProgress.make` in the view model
  (`SessionPlanRules.timeline` removed); `TreatmentFlowViewModel.issue(forNumberField:)` moved to +Draft (type body).

## Decisions (small, reversible; decided)

- A plan needs a service or her own name; the steppers' start values are not advice: the weeks take the service's
  own follow-up interval when it has one. No app-proposed numbers anywhere.
- "Sessions done before" exists so a series begun before the app is not lost; locked old records are not relinked.
- An upcoming visit of the plan's service counts as booked for the reminder, even unlinked.
- The plan's name is sealed (it can name what is treated).
- Ended plans can be resumed; all-done plans stay as cards until she marks them finished.
- tr title "Seans planı" and ar "خطة الجلسات" instead of *tedavi* / *العلاج* (clinical words; organizer, not clinic).
- it uses *seduta* in the new keys (the trade word); the older `clientProfile.plan.progress` (s4-clients-ui.json)
  and `appointment.plan.progress` (s6-appointment.json) still say *sessione*: left for the copywriter / translator
  pass, since those batches belong to other slices.
- The plan name prompt is "Legs, spring" (an area and a season), not a goal ("Skin barrier repair").

## Strings (for the bellohub-copywriter review)

Batch: Config/Locale/strings/w4-plans.json (65 keys, all 12 authored languages; es-419 and en-GB derived).
Moved from s6-appointment.json (unchanged unless said): sessionPlan.title (tr, ar changed), .subtitle (changed),
.name (changed: optional), .name.prompt (changed), .sessions, .interval, .timeline, .step, .state.done, .state.current,
.state.upcoming, .remind (ar changed to a verbal noun, pt-BR "reagendar"), .remind.detail (changed), .save, .saved,
.error.load, .error.save. Removed: sessionPlan.startNew (no reader; pruned from the catalog).
New: sessionPlan.newTitle, sessionPlan.service, sessionPlan.service.none, sessionPlan.service.empty, sessionPlan.before, sessionPlan.before.detail, sessionPlan.notes, sessionPlan.notes.prompt, sessionPlan.progress, sessionPlan.step.before, sessionPlan.step.around, sessionPlan.state.booked, sessionPlan.details, sessionPlan.saveChanges, sessionPlan.book, sessionPlan.menu.label, sessionPlan.finish, sessionPlan.stop, sessionPlan.stop.confirm.title, sessionPlan.stop.confirm.message, sessionPlan.resume, sessionPlan.ended.finished, sessionPlan.ended.stopped, sessionPlan.ended.message, sessionPlan.allDone.title, sessionPlan.allDone.message, sessionPlan.missing.title, sessionPlan.missing.message, sessionPlan.ending.finished, sessionPlan.ending.stopped, clientProfile.plan.allDone, clientProfile.plan.openHint, clientProfile.plans.past, clientProfile.plans.pastLine, clientRecord.menu.newPlan, appointment.plan.next, newAppointment.section.plan, newAppointment.plan.none, newAppointment.plan.option, visitForm.plan.title, visitForm.plan.none, visitForm.plan.session, visitDetail.plan.session, visitDetail.plan.partOf, followUpQueue.reason.planSession, exportRecord.doc.plans, exportRecord.doc.plan.progress, exportRecord.doc.plan.started.
Unchanged keys the feature reads from other batches: appointment.plan.progress, appointment.plan.finished
(s6-appointment.json), clientProfile.plan.progress (s4-clients-ui.json).

## Left

1. Export all (PRIV-04) has no plans.
2. The local "returns due" notification and the client list's "due" filter do not read plans yet (the queue, Home's
   count and Alerts do).
3. Edit appointment cannot link a visit to a plan (New appointment and the visit form can).
4. Copywriter review of the keys above; translator pass on it *seduta* / *sessione*.

No open money, legal or account questions.
