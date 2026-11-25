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

## 4. RECORDS-TREATMENT-01 (done)
- Pure rule `Models/Agenda/BookingForVisit` (candidates: same day, not cancelled/no-show, no record; match: started
  or starting within 60 min). `TreatmentFlowViewModel+BookingLink` (auto-link one, ask when several, "Not this
  booking"; only before the record is first stored), `Form/VisitBookingLinkCard` on the visit form.
- Repair: Visit detail menu "Link to a booking" (`VisitDetailViewModel+BookingLink`, confirmation dialog).
  `TreatmentRecordSaveRule` now lets a locked record gain its booking once when it had none and nothing else changes.
- Tests: BookingForVisitTests, TreatmentFlowBookingLinkTests, RepositoryRecordContractTests (both flavors).
- ASSUMPTION-3: exactly one booking of today that started (or starts within 60 min) and has no record is linked
  automatically, with an undo on the form; two or more are asked; the choice is final once the record is stored.
- ASSUMPTION-4: linking a locked record to a booking is allowed once (metadata, not clinical text); no correction
  entry is logged for it.

## 5. CALENDAR-APPOINTMENTS-05 (done)
- `AppointmentActionRules`: before the start, the record action is a quick action from
  `earlyStartMinutes` (60, same as BookingForVisit.earlyMinutes) before, or whenever a draft exists.
- Before you start: bottom bar shows Register visit / Continue (primary before the start, secondary next to Mark
  completed after it) via `BeforeYouStartViewModel.canStartVisit`; opens the visit form on the booking.
- Tests: AppointmentActionRulesTests rows (-1, -60, -61 min), BeforeYouStartViewModelTests.
- ASSUMPTION-5: "before the booked time" means up to 60 minutes before, so a record is never started days ahead.

## 6. RECORDS-TREATMENT-02/03 + CALENDAR-APPOINTMENTS-11 + BUSINESS-SETUP-06 (partly done)
- Done: `NewAppointmentPrefill` (serviceID, visitType) as a defaulted associated value of
  `AgendaSheet.newAppointment`; NewAppointmentViewModel applies it (falls back to the first active service). Saved
  step "Book return" passes the visit's service (`returnVisitPrefill`); `NextSessionRules.date` rounds to 15 min.
  Incident "Book a check visit" passes .reactionCheck and the linked visit's service (the check links itself to the
  last visit through AppointmentBuilder.visitToCheck). NewAppointmentViewModel.unavailableMessage moved to
  +Messages to stay under the 400-line file limit.
- Tests: NewAppointmentPrefillTests, NextSessionRulesTests (rounding).
- ASSUMPTION-6: the suggested return time rounds to the nearest quarter hour (half way goes forward).
- Not done: "Send aftercare" on the Saved step and the {aftercare} template word (BUSINESS-SETUP-06); session plan
  in the prefill (item 8).

## Pre-existing failure (not from this slice)
- HomeUITests.testRecordsToFollowUpAndRegisterVisitOpenTheVisitForm fails with "no client picker" also on the base
  commit c27cc66 (checked in a temporary worktree, removed after): after the visit form is cancelled, Register visit
  does not present the client picker sheet.

## UI tests (coordinator request)
- HomeUITests: testAPastVisitStillBookedIsClosedFromHome (`-uiVisitToClose` seeds Larissa's visit of yesterday
  still booked), testTheRecordStartsFromBeforeYouStartAheadOfTheBookedTime, testBookReturnFromTheSavedStepOpensNewAppointment.
- ClientsUITests: testAnAllergyWrittenInClientKnowledgeShowsOnHerProfile.
- Root causes they found: the "beforeYouStart.overview" identifier set after safeAreaInset renamed the bottom bar's
  buttons; ClientInfoSection's "clientRecord.info" identifier renamed every button in the section (now a .contain
  element). Both fixed in the views.

## Final state (2026-11-25)
- Fast: passes. check-warnings: zero warnings (simulator, device, Release, test targets). check-strings --final: passes.
- UI classes run: HomeUITests (new tests), ClientsUITests (new test), AppointmentUITests, TreatmentFlowUITests pass;
  only the pre-existing HomeUITests.testRecordsToFollowUpAndRegisterVisitOpenTheVisitForm fails (also on c27cc66).
- Not started: item 7 (RECORDS-TREATMENT-04, next weeks as a number for FollowUpPlanner), item 8 (CA-02, RT-07),
  and the "Send aftercare" part of item 6.
