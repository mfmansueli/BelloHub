# w4-plans: treatment plans (wave 4, 2026-11-26)

Branch `flow/w4-plans` (worktree `.claude/worktrees/w4-plans`), from flow-completeness. The first session stopped at the
usage limit and saved its work as `docs/agent-notes/w4-plans.patch`; this session merged flow-completeness (b3c76d73),
applied the patch cleanly, built it, fixed the five SwiftLint warnings, wrote the tests, the strings batch and the docs.

## Items

| Item | Commit | Tests |
|---|---|---|
| Treatment plans (WORK-01, D62-9): plan on the client (service, sessions, interval, sessions done before, sealed notes, reminder), visits linked from New appointment and the visit form (record + booking), session n of N on the record, the appointment, Before you start and the visit details, "Book session n" with the plan's day, rebook reminder in To reach out, finish / stop / resume, plans in the one-client export | 15bdb651 | SessionPlanProgressTests, SessionPlanRebookTests, SessionPlanChoiceTests, SessionPlanCodingTests, SessionPlanRulesTests, SessionPlanViewModelTests, FollowUpPlannerPlansTests, FollowUpQueuePlanTests, FollowUpReasonTextTests, ClientProfileBuilderTests, RecordExportPlansTests, TreatmentRecordBuilderTests, TreatmentRecordDecodingTests, NewAppointmentPlanTests; UI TreatmentPlanUITests |
| Strings: sessionPlan.* moved to Config/Locale/strings/w4-plans.json, new keys in every localization | 37aa3b1d | check-strings --final, NavigationTitleFitTests (sessionPlan.newTitle inline) |
| Unit and UI tests | d7ca1983, 49cf5fff (lint), 0d6488ea (accessibility containers found by the UI test) | scripts/test.sh fast after the final merge of flow-completeness: 2937 passed, 0 failed, no warnings; scripts/test.sh only BelloHubUITests/TreatmentPlanUITests: passed (before and after the merge) |
| DESIGN.md "Treatment plans, wave 4", daily-work.md WORK-01 / WORK-18 / 3.2 / 3.3 / 4.8 / queue rows, clients.md CLI-07 note | 53b4f278 | - |
| Merge of flow-completeness (w4-work): `FollowUpBooking.sheet` is the one owner of the queue's Book, now with the plan and its day; `FollowUpAction.booking` removed; one `serviceID` on FollowUp / FollowUpItem; 4 keys w4-work removed pruned from the catalog | 2e0b7fa0, 3c10e79f | fast + UI test above |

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
  `FollowUpReason.planSessionDue`, `FollowUpItem.sessionPlanID/suggestedDay` (with w4-work's `serviceID`), `FollowUpBooking.sheet(for:)`
  (w4-work's WORK-16 owner, extended with the plan and its day; FollowUpRowCard.onBook passes the item),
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
- it uses *seduta* (the trade word) everywhere a session of a series is meant: the copywriter pass moved
  `clientProfile.plan.progress`, `appointment.plan.progress`, `appointment.plan.finished` and `record.field.nextSession`
  from *sessione* to *seduta*; hi says सेशन (not सत्र) in `record.field.nextSession`, `export.csv.nextSession`,
  `treatmentFlow.saved.session` and the web `cl2.next`. Glossary rows "treatment plan" and "session" added.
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
4. Copywriter review: done (see the copywriter commit); it *seduta* / hi सेशन settled.

No open money, legal or account questions.

## Commits (first parent, oldest last)

```
3c10e79f w4-plans: prune the four catalog keys w4-work removed (the merge kept them; import-strings --self-test warned)
2e0b7fa0 Merge flow-completeness into flow/w4-plans: w4-work's FollowUpBooking.sheet is the one owner of the queue's Book (the plan and its day join WORK-16's service; FollowUpAction.booking removed), FollowUp and FollowUpItem keep one serviceID, rows and DESIGN.md keep both waves
0d6488ea w4-plans: plan timeline, plan list and plan notices are accessibility containers, so their steps, cards and buttons keep their own identifiers (found by TreatmentPlanUITests)
49cf5fff w4-plans: SwiftLint clean (VisitPlanSession line length, FollowUpQueuePlanTests world as a struct)
53b4f278 w4-plans docs: DESIGN.md treatment plans (wave 4), daily-work.md WORK-01 and WORK-18 (decided: only through treatment plans), 3.2 / 3.3 / 4.8 / queue rows, clients.md CLI-07 note, agent notes; the applied work-in-progress patch removed
d7ca1983 w4-plans tests: plan progress (booked, recorded visits, sessions before), rebook reminder, plan choices and status, coding and sealed keys, form rules, the plan view model, the queue's plan session and its Book, the profile's plans, the export, the record's plan link, New appointment in a plan; UI: create a plan from the record and book session 1
37aa3b1d w4-plans strings: sessionPlan.* move to Config/Locale/strings/w4-plans.json with every localization; new keys for the plan screen, the record, New appointment, the visit form and details, the queue reason and the export
15bdb651 w4-plans: treatment plans (WORK-01, D62-9): a plan on the client, visits linked when booked or recorded, session n of N on the record, the appointment and the visit, Book session n from the plan, the rebook reminder in the follow-up queue, finish / stop / resume, plans in the one-client export
```
