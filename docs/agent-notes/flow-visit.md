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
- Fast run (item 1): everything passed except timing-based suites (BookingSyncService, PublishingService, Policy ViewModels;
  24 s Wait.until timeouts while other agents load the Mac); those three suites pass when run alone.

## 2. CLIENTS-HEALTH-01 (done)
- `KnowledgeSection.allergies` (first list on Client knowledge 4.4, footer says where it shows), new saved-option list
  `OptionContext.allergy` (Personalization shows it), rose chips in KnowledgeSummaryCard. `Client.allergies` was
  already sealed by `ClientSensitiveFields` (VaultEncryptionTests checks SENTINEL-ALLERGY), so no storage change.
- Tests: ClientKnowledgeViewModelTests "Allergies are a list of their own".
- ASSUMPTION-1: allergies are edited on Client knowledge (reached from the profile's knowledge card and its Edit
  button), next to sensitivities; the new/edit client form stays short and does not repeat the list.
- Left: "Add to allergies" from a web intake answer (optional in the audit) is not done.

## 3. CALENDAR-APPOINTMENTS-04 + RECORDS-TREATMENT-10 (done)
- Pure rule `Models/Agenda/VisitsToClose` (past visits still booked/confirmed, last 30 days, active clients, newest
  first) read through `AgendaDigestSource.toClose`; shared `Screens/Shared/Agenda/ToClose/VisitsToCloseSection`
  (+Content, +ViewModel) on Home (3 + See all) and Alerts (all, counts for the empty state). Mark completed goes
  through AppointmentService.complete; No-show and Cancel open the existing sheets.
- Saved step: `AppointmentActionRules.offersCompletionAfterRecord` + `TreatmentFlowViewModel+Booking` offer Mark
  completed when the record's booking is still open and has started (TreatmentFlowViewModel gets an optional
  AppointmentService, from the environment).
- Tests: VisitsToCloseTests, VisitsToCloseViewModelTests, AppointmentActionRulesTests, TreatmentFlowViewModelTests.
- ASSUMPTION-2: "Visits to close" looks back 30 days; older open visits are closed from the visit detail. No
  auto-close (owner decision pending in the audit).
- Left: the records-owed notification routing (RECORDS-TREATMENT-10 first half) is not done.
