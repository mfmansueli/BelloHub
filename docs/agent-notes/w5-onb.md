# W5 ONB-1: setup with "Where do you see clients?" and settings parity (D115)

Branch `flow/w5-onb`. Contract: `docs/agent-notes/w5-onb-contract.md`. Decision: D115 (no D117: the import
confirmation already says how many free registrations are left after checking who is already in her list,
`ImportPlanSummary`).

## What changed
- **Components (DesignSystem):** `IconTile` (one tile everywhere; `SettingsRow`, Quick access, Services, Team, Products,
  quick replies, Home cards migrated), `ChoiceCard` with leading icon tile, trailing detail and a `.tile` layout
  (`WordFitLayout`; tiles take their grid row's height), `ChecklistRow`; `Icon` cases for the modes and professions.
- **Shared screens:** `PhoneNumberField` + `CallingCodeMenu`, `RegionChoiceRow`, `WorkplaceModeCards`,
  `WorkplaceAddressRow`, `ServiceAreaField`, `AddressSearchSheet` (+ VM), `ProfessionChoiceGrid`,
  `ReadinessChecklist`, `LinkAddressField` + `LinkAddressChecker` (Share your link uses them too).
- **Managers:** `AddressSearching` / `AddressSearchManager` (MKLocalSearchCompleter, addresses only, her country,
  `regionPriority = .required`); `UITestAddressSearch` under `-uiTesting`.
- **Models:** `WorkplaceMode`, `BookingSetup.workplaceMode` / `serviceArea` / `placeSummary`, `TimeBetweenClients`
  (one buffer rule, keeps "Suggested hours"), `BookingReadiness`, `AddressSuggestion`, publish visit fields.
- **Setup:** About (WhatsApp with country code), Where (new), Profession (tiles), Services (Optional price prompt,
  plus icon, duration at the end), Ready (seal, one line, checklist, Change link sheet, no import, no tiles),
  glass back button, progress over four steps.
- **Settings:** Where you see clients (cards, search fills the fields, area, visibility only for her place),
  Booking page readiness = `ReadinessChecklist`, Account › Profession (new `MoreRoute.profession`), Home first-day
  card (Put my page online in one tap with a saved link; otherwise "Choose your link…" + Open Booking page). A
  home-visits-only page publishes no street address.
- **Words:** `Config/Locale/strings/w5-onb.json` (copywriter English master, translator 12 languages); 16 existing
  keys now call the booking link "link" in every language.

## For the lead
- **Flip `PublishPayloads.sendsVisitFields` to true when HOME-1's `publishProfile` schema (visitMode, serviceArea,
  city) is merged**, and update `BelloHubTests/Resources/ServerContract/schemas.json`; `PublishVisitPayloadTests`
  covers the encoder. Until then the server (strict keys) gets none of them.
- The copywriter dropped "Your page shows the city" from `workplace.address.note` because the city is not sent yet;
  add it back with HOME-1.
- Pre-existing failure, not from this branch: `BookingSetupUITests.testPoliciesAndQuickReplies` taps
  `cancelPolicy.window.48`, which PICK-1 (b5a25266) replaced with a menu (`cancelPolicy.windowMenu`).

## Verified
| What | How | Result |
|---|---|---|
| Pure rules: WorkplaceMode, TimeBetweenClients, BookingReadiness, visit payload, WordFitLayout, AddressSuggestion, placeSummary, HomePageOffer.step | unit tests | pass |
| Setup VM: workplace mode/area/address by mode, region drops a foreign address, Ready link (suggestion, checked, taken not stored, chosen, returning kept), WhatsApp region, resume on the new step | `OnboardingWorkplaceTests`, `OnboardingWhatsAppTests`, `OnboardingViewModelTests`, `OnboardingReturningTests` | pass |
| LinkAddressChecker, AddressSearchViewModel (fake), WorkplaceViewModel (home visits, limits, fill), ProfessionEditViewModel, Booking page checklist | unit tests | pass |
| Whole Fast plan | `scripts/test.sh fast` | 3727 passed |
| My place path: address from the search reaches Ready and Booking page | `OnboardingUITests.testMyPlacePathKeepsTheAddressInBookingPage` | pass |
| Home visits path: area reaches Ready and Where you see clients; no address fields | `OnboardingUITests.testHomeVisitsPathKeepsTheArea` | pass |
| Where you see clients in settings: home visits saved, row shows the area; search fills the street | `BookingSetupUITests.testWhereYouSeeClientsHomeVisitsAndSearch` (+ `testWhereYouWork`) | pass |
| Account › Profession edited and saved | `ProfessionEditUITests` | pass |
| Home card: no link says so and opens Booking page; with a saved link one tap goes online and the card leaves | `HomeUITests.testPageNotOnlineCardOpensTheBookingPageAndLeavesOnceLive` | pass |
| Other setup flows with the new step (Back, resume, Apple, WhatsApp) | `OnboardingUITests`, `AppleSignInUITests` | pass |
| Profession fits 390 × 844 without scrolling in pt-BR, en, de | `OnboardingReviewUITests` on iPhone 17e (asserted) | pass; screenshots seen |
| Dark screenshots pt-BR, en, de (About, Where place/homes, Profession, Services, Ready) at 390 and 402 pt, and iPhone SE | `OnboardingReviewUITests` | seen; compared with More, Booking page and Services rows (same tiles, cards and checks) |
| Zero warnings, strings, UI patterns | `scripts/build.sh`, `check-strings.sh --final`, `check-ui-patterns.sh` | clean |

Screenshots: `/private/tmp/claude-502/-Users-iagoxavierdelima-Desktop-Projects-BelloHub/8bdf3d08-9357-4ab9-938a-fa6730d0eaee/scratchpad/w5-onb/`
(`shots-390/` iPhone 17e, `shots/` iPhone 17, `shots-se/` iPhone SE; `<locale>-<n>-<step>.png`).

## Not verified
- The real MapKit search (only the UI-test fake ran); bias to her country and the city from `addressRepresentations`
  need a device or simulator with network.
- The Ready link check against the real server (`isSlugAvailable`); unit tests use a fake.
- Screenshots of the settings screens (Where you see clients, Booking page checklist, Account › Profession, Home card)
  were not taken; their UI tests pass.
- Audit plan (`OnboardingAuditUITests`, `SecondaryTextAuditUITests` now walk the Where step) not run, as agreed.
- On an iPhone SE the Profession step scrolls its last row (the fit rule is for 390 × 844).
