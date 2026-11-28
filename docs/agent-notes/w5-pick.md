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
- `TreatmentPlanUITests.testCreateAPlanFromTheRecordAndBookSessionOne`: fails "no open time in the next days". New appointment has the date picker, not day chips (also on main), and at 14:10 no free time was left today, so its helper finds no slot. Not caused by PICK-1; not fixed.
- Audit-plan tests that were edited (`CommonTasksAccessibilityUITests`, `CalendarAuditUITests`, `RecordAuditUITests`): not run (Audit at wave end).
- `DeviceCheckUITests`: edited, device only, not run.
- ChoiceRow never clipping in long languages (`ChoiceRowReviewUITests` screenshots in de, tr, hi, ar): not run.
- Home caps (three rows, then See all (N)): unit tests only (`HomeBlockIDsTests`), no UI run or screenshot.
- Edit on the lists and the long-press menu: only the swipe Delete is exercised by UI tests.
- Add-ons, saved words (Personalization) and template choices deleted from a list: unit tests only.
- `check-warnings.sh` (device and Release builds) and the Full UI plan: not run.

## Left for later
- Rule 7 / rule 3 leftovers, not done: Calendar's "add on this day" (`CalendarContentView` `.belloChip`), the follow-up
  row's actions (`FollowUpRowCard`), the export period (`ExportRecordContentView` `ChoiceChips` -> segmented) and the
  incident detail's severity edit (`IncidentDetailContentView` `ChoiceChips` -> segmented).
- The other management lists (Tags, Services, Record fields, client knowledge) still put `role: .destructive` on a swipe
  that asks first; the same early row removal may bite there on Cancel (not reproduced).
- `personalization.delete.message` still says "Records already written keep their words." (outside the D111 five).
- Copy of the other PICK-1 keys: drafts in all localizations, review by bellohub-copywriter before merge to main.
