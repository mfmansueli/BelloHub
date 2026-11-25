# w4-plans: treatment plans (wave 4, 2026-11-26) - STOPPED EARLY (usage limit)

Branch `flow/w4-plans` (worktree `.claude/worktrees/w4-plans`), from flow-completeness 5de48fc0.
No app code is committed. The whole work in progress is saved as one patch, **docs/agent-notes/w4-plans.patch**
(`git apply docs/agent-notes/w4-plans.patch` on this branch; checked with `git apply --check` on 5de48fc0). It was
never built as a whole: the first half (models, rules, repository, digest, queue, New appointment) built clean
(two SwiftLint warnings, both fixed in the patch); the second build waited on another worktree's xcodebuild and was
stopped. No unit or UI tests were written yet, no strings batch, no DESIGN.md / daily-work.md rows.

## Row check

- WORK-01 is not stale: before this slice no screen creates a plan, `Appointment.sessionPlanID` is never set by
  production code, `remindToRebook` has no reader (CA-02). Open.
- WORK-18: decided by D62-9 ("session plans, no repeat engine"); mark "decided: only through treatment plans" when
  WORK-01 lands. CLI-07 (clients.md) includes "session plan card not tappable": the patch makes it tappable (say so).

## Design (what the patch does)

Model (shared files, small changes):
- `SessionPlan`: + `serviceID?`, `serviceName?` (copied), `sessionsBefore?` (done before the plan was written in the
  app, counted as done with no date), `notes?`, `endedAt?`, `ending?` (`SessionPlanEnding` finished/stopped, unknown
  raw reads as stopped); `title` = her name else the service's. Explicit init, all new fields optional (old plans
  decode). Sealed keys `name`, `notes` (index textKey = serviceName, statusRaw = ending); docs/05 table + entity line.
- `TreatmentRecord.sessionPlanID?` and `RecordMark.sessionPlanID?` (clear, like returnWeeks).
- `SessionStepState` + `.booked`. `SessionPlanProgress.make(plan:appointments:marks:calendar:)`: done = completed
  bookings with the plan id + finalized records with it (one visit counts once, keyed by appointment id); booked =
  linked bookings that hold time; rest suggested at interval after the last dated session (first = startDate). Adds
  `bookedSessions`, `sessionToBook`, `sessionNumber(ofAppointment:)`, `sessionNumber(ofRecord:)`; steps carry ids.
- New pure types: `SessionPlanStatus` (active/allDone/finished/stopped), `SessionPlanChoice` (plans offered when
  booking or recording: running ones + the linked one), `SessionPlanRebook` (due: reminder on, not ended, nothing
  booked, no upcoming visit of the plan's service, suggested day reached).
- `ClientRepository.allSessionPlans()` (SwiftData, in-memory, FlakyHealthRepository fake).

Rebook reminder (reuses the queue): `AgendaDigestService.sessionPlans` (loaded with the record marks) ->
`AgendaDigest.Input.plans` -> `FollowUpPlanner.dueFollowUps(plans:)`: a due plan session becomes the client's
FollowUp (`FollowUp.PlanSession`); the single-visit return stays quiet when the last visit belongs to a running plan
with its reminder on. Queue: `FollowUpReason.planSessionDue`, occurrence `planSession:<plan>:<n>`, item carries
serviceID / sessionPlanID / suggestedDay; `FollowUpAction.booking(for:)`; `FollowUpRowCard.onBook` now passes the
item (w4-work's WORK-16 only needs to set `item.serviceID` for plain returns). Notifications and the client list's
"due" filter do not read plans yet (left).

Screens:
- 4.8 plan screen rebuilt: `AgendaRoute.sessionPlan(clientID:planID: = nil)`, `ClientsRoute.sessionPlan` (mapped in
  ClientsTabView and ClientRecordScreen); `SessionPlanViewModel(clientID:planID:)` with service picker, optional
  name, sessions / weeks / done-before steppers, sealed notes, reminder toggle, timeline, "Book session n" (opens New
  appointment with service, plan and suggested day), finish / stop (confirmation) / resume in a toolbar menu,
  listens to vault changes. Files: SessionPlanContentView, SessionPlanFormFields, SessionPlanTimelineCard, Rules,
  Draft. Ranges 2...30 sessions, 1...26 weeks.
- Client record: `ClientPlansSection` (tappable cards for running/all-done plans, "Past plans (n)" DisclosureGroup),
  menu item "New treatment plan"; snapshot `plans: [PlanEntry]`, builder takes marks.
- New appointment: `NewAppointmentPrefill.sessionPlanID/day`, `NewAppointmentViewModel+Plan`,
  `NewAppointmentPlanSection` (menu picker), `AppointmentBuilder.Choice.sessionPlanID`. The confirmation message
  extension moved to `NewAppointmentViewModel+Messages` to stay under 400 lines.
- Visit form: `TreatmentFlowViewModel+Plan`, `VisitPlanCard` (picker, "Session n of N"; preselects the booking's
  plan, else the one running plan of the service); record stores the link, `AppointmentService.setSessionPlan` keeps
  the booking in step (local only).
- Appointment / Before you start: `PreVisitChecklist.Plan` with planID, this visit's session; new key for an unlinked
  visit ("next is session n of N"). Visit details: `VisitPlanSession` + `VisitPlanRow`.
- One-client export: `RecordExportSource.plans/appointments`, `RecordExportContent.Plan`, selector (with treatments;
  notes only where internal notes are allowed), builder "Treatment plans" section.

## Decisions (small, reversible)
- A plan needs a service or her own name; the steppers' start values are not advice: the weeks take the service's
  own follow-up interval when it has one. No app-proposed numbers anywhere.
- "Sessions done before" exists so a series begun before the app is not lost; locked old records are not relinked.
- An upcoming visit of the plan's service counts as booked for the reminder, even unlinked.
- Plan name sealed (it can name what is treated).
- Ended plans can be resumed; all-done plans stay as cards until she marks them finished.

## Left (in order)
1. Apply the patch, build, fix compile errors (second half unbuilt), SwiftLint clean.
2. Unit tests: SessionPlanProgress (booked, records, sessionsBefore, numbers), SessionPlanRebook, FollowUpPlanner plans,
   FollowUpQueue plan item + FollowUpAction.booking, SessionPlanRules, SessionPlanViewModel (rewrite: startNewPlan /
   isFinished are gone; canSave now needs changes), ClientProfileBuilder (plans/currentPlans), export selector/builder,
   TreatmentRecordBuilder + RecordMark sessionPlanID, SessionPlan old-JSON decode and sensitive keys, NewAppointment
   booking with a plan. UI test: create a plan from the record menu, book session 1 from it.
3. Strings batch Config/Locale/strings/w4-plans.json (move sessionPlan.* rows out of s6-appointment.json, change
   subtitle, name/prompt, remind.detail); new keys: sessionPlan.newTitle, .service, .service.none, .service.empty,
   .before, .before.detail, .notes, .notes.prompt, .saveChanges, .book, .state.booked, .step.before, .step.around,
   .progress, .details, .menu.label, .finish, .stop, .stop.confirm.title/.message, .resume, .ended.finished/.stopped,
   .ended.message, .allDone.title/.message, .missing.title/.message, .ending.finished/.stopped; clientProfile.plan.allDone,
   .plan.openHint, .plans.past, .plans.pastLine; clientRecord.menu.newPlan; appointment.plan.next;
   newAppointment.section.plan, .plan.none, .plan.option; visitForm.plan.title, .plan.none, .plan.session;
   visitDetail.plan.session, .plan.partOf; followUpQueue.reason.planSession; exportRecord.doc.plans,
   .plan.progress, .plan.started. Then merge-strings, check-strings --final, copywriter review.
4. DESIGN.md "Treatment plans, wave 4 (w4-plans)", daily-work.md WORK-01 / WORK-18 / 4.8 rows, clients.md CLI-07 note.
5. Not done here: Export all (PRIV-04) has no plans; notifications "returns due" and the client list "due" filter
   do not read plans; Edit appointment cannot link a visit to a plan.

No open money, legal or account questions.
