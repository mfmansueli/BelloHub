# w5-pick: one native choice pattern for the whole app (PICK-1, D108)

Branch `flow/w5-pick` (worktree `.claude/worktrees/w5-pick`). Never pushed, never deployed. Decision D108
(`docs/02-DECISIONS.md`), with the owner's additions of 2026-11-28. `layout-tweaks` merged in last at 7beaee4d
(COPY-1 / D111 included), and again at ad4d60d0 (ROW-1, PHOTO-2). The full list of converted choices is `docs/flows/choices-map.md` (no "to do" rows left).

## What changed

### The pattern (`Screens/Shared/Choice/`)
- The owner's seven rules (DESIGN.md "Choice pattern"): a growing single choice is a `ChoiceLink` row that pushes
  `ChoiceListView`; a growing multiple choice is the same list with check marks, Done and a summary on the row; 2-3
  peers are `SegmentedChoiceRow`; 4-7 fixed options are `MenuRow`; yes/no is a Toggle; chips only for filters and
  one-tap quick picks (template options up to 6); actions are never chips (`.belloSecondary`).
- `ChoiceListView`: "New ..." first on every list of her data (saves and pre-selects), optional "None", system search from
  8 options, loading/error/empty states (the empty state offers New). Her own rows (`ChoiceOption.isEditable`) have Edit
  and Delete by trailing swipe (`SwipePalette.destructive` / `.neutral`) and long-press menu; the caller uses the same
  question and the same Service call as the item's management screen and drops the item from the choice.
- Rows are `<prefix>.<index>`, or `<prefix>.<code>` when the option has a stable `ChoiceOption.identifier` (region,
  currency, languages, time zones: `languageRegion.region.DE`).
- `ChoiceRow` never clips: the value goes under the title whenever either does not fit one line (`ViewThatFits`), in
  any language; always stacked at accessibility sizes. The time-zone menu is the shared `MenuRow`.
- The swipe Delete has no destructive role (the long-press menu keeps it): with the role the system list removes the
  row before her answer, and a Cancel, or a delete that did nothing, left the list miscounting its rows and the app
  stopped (UICollectionView "invalid number of items", crash log 2026-11-28 12:33).

### Screens
- New appointment is a short fixed form: client (recent clients inline + pushed list with photos), service, add-ons,
  plan as rows. Edit appointment, the visit form (service, products, her template's choices past the chip limit, quick
  answers), the treatment plan's service, Language and region (region, currency, app/business/page languages, time
  zone), workplace country and the onboarding region follow the same pattern.
- Incident: severity is segmented (`incident.severityPicker`), the affected area a menu (`incident.areaPicker`);
  symptoms and actions stay quick-pick chips. The review card's Keep / Edit / Drop are `.belloSecondary` buttons.
- Home caps: Today and the rest of today show three rows, then "See all (N)" (counts in `HomeBlockIDs`).

### Create, edit and delete her items where she picks them
- Tags, services, add-ons, service categories, products, quick replies, saved words and her record-field options and
  answers: "New ..." on the list, Edit and Delete on her rows, the management screen's question and Service call.
- Service categories have a management place: Services > Categories (rename, delete; a category in use leaves its
  services with no category after she confirms). `ServiceCategoryRules` is the one owner of the rule.
- A products list always has her products' model (by the field, not its rows): the first product made with "New
  product" was asked about and then not deleted (found by the UI test, fixed in 0ca7f207).

### Strings and docs
- `Config/Locale/strings/w5-pick.json` (52 rows, every localization; drafts reviewed for D111): the five secondary-text
  keys (`serviceCategories.subtitle`, `services.link.categories.subtitle`, `services.category.rename.message`,
  `recordTemplate.option.delete.message`, `serviceCategories.empty.message`) rewritten to one line by
  bellohub-copywriter, native pass by bellohub-translator. `serviceCategories.subtitle` is a `ScreenIntro` and is measured
  by `SecondaryTextFitTests`. `check-strings.sh --final` passes.
- DESIGN.md (Choice pattern, Services > Categories), D108, `docs/flows/choices-map.md` (columns "She can add new" and
  "She can delete").

### UI tests moved to the pattern (identifiers that changed)
- `newAppointment.client.N` / `newAppointment.service.N` now live in the pushed lists behind `newAppointment.clientRow` /
  `newAppointment.serviceRow` (`XCUIApplication.choose(_:from:)`): CalendarUITests, HomeUITests, TreatmentPlanUITests,
  CommonTasksAccessibilityUITests, CalendarAuditUITests, DeviceCheckUITests. `newAppointment.client.searchField` is the
  list's system search. "No active services" now checks the empty service list and its New service
  (`testNoActiveServicesOffersNewServiceInNewAppointment`).
- `incident.severity.<value>` chips became the segmented `incident.severityPicker` (`selectSegment`): RecordUITests,
  RecordAuditUITests.
- Language and region: region, page languages and app language are pushed lists (`languageRegion.regionRow`,
  `languageRegion.pageLanguagesRow`, `languageRegion.appLanguageMenu`), rows by code: AccountUITests,
  InterfaceLanguageUITests.
- `DeletionDialog`'s Cancel has `deletionDialog.cancelButton` (iOS 26 may show the question as a popover without it).

## Verified
| item | how | result |
|---|---|---|
| Service category: New on the list, swipe Edit/Delete, the delete question; pt-BR words, dark | `CreateAndDeleteUITests.testAServiceCategoryIsCreatedAndDeletedFromItsList` (pt-BR, dark) + `category-swipe-dark.png`, `category-confirm-dark.png` looked at: "Editar", "Excluir" (red), "Nova categoria", "Nenhum", "Excluir categoria", no raw keys | pass |
| Service created and deleted from New appointment | `testAServiceIsCreatedAndDeletedFromNewAppointment` | pass |
| Tag created and deleted from the client form, dark | `testATagIsCreatedAndDeletedFromTheClientForm` + `tag-swipe-dark.png` | pass |
| Product created on the visit form; Cancel keeps it; Delete drops it from the visit and from her list | `testAProductIsCreatedAndDeletedFromTheVisitForm` (failed before 0ca7f207: app crash at 12:33, then the product stayed) | pass |
| Saved field answer created and deleted on the visit form | `testASavedFieldAnswerIsCreatedAndDeletedFromTheVisitForm` | pass |
| Quick reply created and deleted from the message sheet | `testAQuickReplyIsCreatedAndDeletedFromTheMessageSheet` | pass |
| CreateAndDeleteUITests, all cases in one run | `scripts/test.sh only` 13:32 (`test-Full-20261128-131214`) | 6/6 pass |
| Region rows by code (`languageRegion.region.DE`), previews follow, page languages as a list (German stays on, Portuguese left) | `AccountUITests.testChangingTheRegionChangesThePreviews` | pass |
| Time zone shown, Cancel asks before dropping changes | `AccountUITests.testLanguageAndRegionShowsTheTimeZoneAndAsksBeforeDroppingChanges` | pass |
| App language from the pushed list (pt-BR, pt-PT, de) applies everywhere | `InterfaceLanguageUITests` (3 cases) | pass |
| New appointment: client and service from their lists, book, reschedule | `CalendarUITests.testBookFromAFreeHourThenRescheduleIt` | pass |
| No active services: Open Services still there; the empty list offers New service; after switching one on the list offers it | `CalendarUITests.testNoActiveServicesOpensServicesFromNewAppointment` | pass |
| Booking the next visit from the saved step comes with a service | `HomeUITests.testBookReturnFromTheSavedStepOpensNewAppointment` | pass |
| Incident severity as a segment, saved, then edited | `RecordUITests.testIncidentFromTheProfileIsSaved` | pass |
| Strings in every localization | `scripts/check-strings.sh --final` | pass (3306 keys) |
| D111 one-line intros incl. `serviceCategories.subtitle` | `SecondaryTextFitTests` in `test.sh fast` | pass |
| Unit tests (delete rules, Home caps, categories, catalog changes) | `scripts/test.sh fast` | 3615/3616; the one failure (`StoreKitSubscriptionProviderTests.billingRetryWithGrace`, 30 s wait under load) passed alone on rerun |
| After the last `layout-tweaks` merge (ad4d60d0): CreateAndDeleteUITests + the Account region case | `scripts/test.sh only` | 7/7 pass |
| After that merge: unit tests | `scripts/test.sh fast` | 3664/3664 pass |
| Zero warnings | `scripts/build.sh` (Debug, simulator) and the test builds | pass after fixing 4 (line length, two type bodies, one function body) |

## Not verified
- Audit-plan tests that were edited (`CommonTasksAccessibilityUITests`, `CalendarAuditUITests`, `RecordAuditUITests`): not run (Audit at wave end).
- `DeviceCheckUITests`: edited, device only, not run.
- ChoiceRow never clipping in long languages (`ChoiceRowReviewUITests` screenshots in de, tr, hi, ar): not run.
- Home caps (three rows, then See all (N)): unit tests only (`HomeBlockIDsTests`), no UI run or screenshot.
- Edit on the lists and the long-press menu: only the swipe Delete is exercised by UI tests.
- Add-ons, saved words (Personalization) and template choices deleted from a list: unit tests only.
- `check-warnings.sh` (device and Release builds) and the Full UI plan: not run.

## Left for later
- `personalization.delete.message` still says "Records already written keep their words." (outside the D111 five).
- Copy of the other PICK-1 keys: drafts in all localizations, review by bellohub-copywriter before merge to main.

## Leftovers round (2026-11-28, after the merge into layout-tweaks)

1. **Swipe Delete that asks first** (1f9acb65, 3b686bc5). `DeleteSwipeCancelUITests` reproduced the bug before the fix:
   Cancel took the row off the list in Services ("Glow Facial"), Tags ("Sensitive Skin") and Record fields ("Mood"),
   while the data still had it, the state that stopped the app on the products list (0ca7f207). Fix: one shared
   `SwipeDeleteButton` (`DesignSystem/Components`): no role on the swipe, `.destructive` in the long-press menu, always
   `SwipePalette.destructive`. Every list that asks first uses it: Services, Tags, Record fields, Products, Add-ons,
   Credentials, Quick replies, saved words (Personalization), Days off, Service categories, `ChoiceListView`. Deletes that
   remove at once (a client's preferences, suggested answers) keep the role. `check-ui-patterns.py` rule 7 fails a
   `.swipeActions` block (or a function of the same file it calls) whose `role: .destructive` button only sets state;
   before the fix it flagged the ten lists above, after it passes. The three deletion dialogs without one got the shared
   Cancel id `deletionDialog.cancelButton`; `XCUIApplication.cancelDeletion(confirm:)` is the one helper.
2. **Actions are buttons, choices are segments** (27d952eb): Calendar "Add an appointment" and every follow-up action
   (`FollowUpRowCard`: main action, Mark as sent, Book, Bring back) are `.belloSecondary`; the export period
   (`exportRecord.periodPicker`) and the incident edit's severity (`incidentDetail.edit.severityPicker`) use
   `SegmentedChoiceRow` as is (SEG-1's internals untouched). No `ChoiceChips` left outside the incident form's symptoms.
3. **Treatment plan test without the clock** (016b07d7): `-uiNow <ISO 8601>` (DEBUG, `LaunchOptions.uiNow`) is the "now"
   of New appointment; `TreatmentPlanUITests` passes next Tuesday 12:00 UTC (09:00 in the seeds' São Paulo, Mon-Fri
   09-18, 2 h notice) and takes the first free time of that day. The day-chip loop is gone.
4. Test helpers (a9ed1d0d): the empty-day test drags the day out from under the pinned header before the tap;
   `typeIntoNote` taps after the last line, so text is added at the end (a center tap had typed " on the left cheek"
   before "Swelling").

### Verified (this round)

| Item | How | Result |
|---|---|---|
| Bug reproduced before the fix | `DeleteSwipeCancelUITests` on 1f9acb65 | 3 of 4 failed: "Cancel took Glow Facial / Sensitive Skin, 0 people / Mood, Free text off the list"; screenshot shows Tags without the row |
| Swipe Delete -> Cancel keeps the row and the app running, then Delete -> confirm removes it: Services, Tags, Record fields; a client preference goes at once | `DeleteSwipeCancelUITests` (4) on 3b686bc5 | 4/4 pass |
| Products under search and service categories: create, swipe, Cancel, delete | `CreateAndDeleteUITests` (2 cases) | 2/2 pass |
| Delete swipe still red in dark mode (Add-ons, Credentials, Days off, Products, Record fields, Services, Tags, client preference) | `DeleteSwipeColorUITests` (8) | 8/8 pass |
| Rule 7 | `python3 scripts/check-ui-patterns.py` | 10 errors before the conversion, 0 after |
| Empty or closed day: "Add an appointment" is a full-width secondary button under the notice and opens New appointment | new `CalendarUITests.testAnEmptyDayOffersAddThatOpensNewAppointment` + screenshot | pass; screenshot seen |
| Follow-up actions as secondary buttons | `HomeUITests.testTodaysVisitsOpenAndAReminderOpensTheMessageSheet` (taps Send reminder) + screenshot of To reach out | pass; screenshot seen |
| New appointment from Home queue | `HomeUITests.testNewAppointmentIsOneTapAwayAndTheQueueGroupsAClient` | pass |
| Export period segmented, "Last 12 months" chosen, PDF built | `RecordUITests.testExportBuildsAClientCopyWithoutPrivateNotes` + screenshot | pass; screenshot seen |
| Incident edit: severity changed to Severe with the segment, saved, header says Severe; text appended at the end | `RecordUITests.testIncidentFromTheProfileIsSaved` + screenshot | pass; screenshot seen |
| All record flows after the `typeIntoNote` change | `RecordUITests` (5) | 5/5 pass |
| Treatment plan: plan saved, session 1 booked from it on a fixed Tuesday, run on a Saturday | `TreatmentPlanUITests` | pass |
| Unit tests | `scripts/test.sh fast` | 3664/3664 pass |
| Zero warnings | `scripts/build.sh` and the test builds | pass after fixing 3 line lengths and one parameter count |

### Not verified (this round)
- The long-press menu Delete of the converted lists (role kept there) and Edit beside the swipe: not exercised by a UI test.
- Quick replies, Credentials, Add-ons, saved words, Days off, Service categories: Cancel after the swipe is not exercised
  (same component and same fix as the three that are; the colour test covers their swipe).
- `CreateAndDeleteUITests` follow-up reminder case and `HomeAuditUITests` (they tap `followUps.action.*`, ids unchanged): not run.
- Follow-up cards with several actions (Mark as sent + Book) at large text sizes: no screenshot.
- `check-warnings.sh` (device and Release) and the Full plan: not run.

## Empty or closed day: the next step in view (2026-11-28)

`CalendarDayLayout.opening(now:isToday:)` (Support, pure, one owner with `showsNextStepAbove` for "the button shows
above the hours") opens an empty or closed day at the top of the scroll content (`calendar.top`), so the closed notice
or "Nothing booked this day" and "Add an appointment" sit right under the pinned header; a day with visits keeps an hour
before now today, otherwise its first visit. It runs on the first load, on a new day and on Day/Week.

| Item | How | Result |
|---|---|---|
| Opening rule: empty, closed (with or without a visit), visits today / another day / before the hours, only a cancelled visit | `CalendarDayLayoutOpeningTests` (4) | 4/4 pass |
| Closed day (today, Saturday, as the tab opens) and empty working day (Friday, picked on the strip): notice and Add whole between the header and the tab bar without scrolling; Add opens New appointment | `CalendarUITests.testAnEmptyOrClosedDayOpensWithAddInViewAndAddOpensNewAppointment` + two screenshots | pass; both screenshots seen |
| The other calendar flows (book from a free hour, reschedule, blocks, week, moved visits across zones) | `CalendarUITests` (7) | 7/7 pass |

Not verified: accessibility text sizes (the header scrolls with the content there; the day opens at the very top) and
week mode (unchanged: it does not scroll on its own).
