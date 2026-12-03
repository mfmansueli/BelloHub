# Onboarding services: rows, decisions, sources

Stream of docs/plans/prototype-to-app-2026-12.md. Boards: design/prototype/app/proposals/onboarding-2026-12 (15A to 15N,
15BR1 to 15BR9, 15US1 to 15US9). One row per board and per requirement (docs/plans/w8/requirements.json).

## Rows

| code | asks | kind | where | proof | status |
|---|---|---|---|---|---|
| 15A | Where you see clients, as today | keep | WorkplaceStepView.swift | board-15A | done |
| 15B | Country list: the country decides the suggestions | keep | WorkplaceStepView.swift | board-15B. Stays different: the app lists all 24 countries with search; the board draws two | done |
| 15C | Your profession, one or more, as today | keep | ProfessionStepView.swift | board-15C | done |
| 15D | Your services: six suggestions, tap chooses, pencil edits name, time and price | change | ServicesStepView.swift, ServiceChoiceRow.swift | board-15D, testInBrazilSheEditsASuggestionAddsHerOwnAndBothAreSaved. Stays different: the pencil is the kit icon | done |
| 15E | Edit service: the new-service sheet filled in; Restore suggestion only after a change | new | CustomServiceSheet.swift | board-15E. Stays different: aftercare is off on suggestions, as today (D-ONB-3) | done |
| 15F | New service sheet, as today | keep | CustomServiceSheet.swift | board-15F | done |
| 15G | Ready, with the number of services chosen | keep | OnboardingViewModel+Ready.swift | board-15G. Stays different: the phone number is the test account one | done |
| 15H | None chosen: Continue off and a line says why | change | OnboardingStepLayout.swift, OnboardingRules.swift | board-15H, testInBrazilSheEditsASuggestionAddsHerOwnAndBothAreSaved | done |
| 15I | Three professions: a heading each; the same name twice gets another word | change | OnboardingServiceList.swift, ServiceMenu.swift | board-15I, ServiceMenuTests, testInTheUnitedStatesTwoProfessionsAndAnotherCountry | done |
| 15J | Edited service: her time and price on the row | change | OnboardingDraft+Services.swift | board-15J, OnboardingServiceListTests | done |
| 15K | Her own service on top; the pencil edits; delete is inside the sheet | change | OnboardingViewModel+Services.swift | board-15K, testRemovingHerOwnServiceCanBeUndone | done |
| 15L | Country changed: list changes, own and edited stay, prices cleared, toast | change | OnboardingServiceChanges.swift, OnboardingFeedback.swift | board-15L, OnboardingServiceChangesTests. Stays different: the toast has no country (toastKeysTakeOnlyCounts) and names follow the app language (OF1) | done |
| 15M | Your services in dark mode | change | ServicesStepView.swift | board-15M, PaletteContrastTests | done |
| 15N | Your services at the largest text | change | ChoiceCard.swift | board-15N, ServiceChoiceRowSnapshotTests. Stays different: icons stop growing at AX3, as everywhere | done |
| 15BR1 | Suggestions of esthetician in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR1, ServiceCatalogTests (the board list, word for word) | done |
| 15BR2 | Suggestions of hair in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR2, ServiceCatalogTests (the board list, word for word) | done |
| 15BR3 | Suggestions of lash in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR3, ServiceCatalogTests (the board list, word for word) | done |
| 15BR4 | Suggestions of nail in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR4, ServiceCatalogTests (the board list, word for word). Stays different: a long name takes two lines, because the row keeps room for the pencil | done |
| 15BR5 | Suggestions of makeup in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR5, ServiceCatalogTests (the board list, word for word) | done |
| 15BR6 | Suggestions of tattoo in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR6, ServiceCatalogTests (the board list, word for word) | done |
| 15BR7 | Suggestions of barber in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR7, ServiceCatalogTests (the board list, word for word) | done |
| 15BR8 | Suggestions of massage in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR8, ServiceCatalogTests (the board list, word for word) | done |
| 15BR9 | Suggestions of other in BR (pt-BR) | new | service-markets.json, ServicesStepView.swift | board-15BR9, ServiceCatalogTests (the board list, word for word) | done |
| 15US1 | Suggestions of esthetician in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US1, ServiceCatalogTests (the board list, word for word) | done |
| 15US2 | Suggestions of hair in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US2, ServiceCatalogTests (the board list, word for word) | done |
| 15US3 | Suggestions of lash in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US3, ServiceCatalogTests (the board list, word for word) | done |
| 15US4 | Suggestions of nail in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US4, ServiceCatalogTests (the board list, word for word) | done |
| 15US5 | Suggestions of makeup in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US5, ServiceCatalogTests (the board list, word for word) | done |
| 15US6 | Suggestions of tattoo in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US6, ServiceCatalogTests (the board list, word for word) | done |
| 15US7 | Suggestions of barber in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US7, ServiceCatalogTests (the board list, word for word) | done |
| 15US8 | Suggestions of massage in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US8, ServiceCatalogTests (the board list, word for word) | done |
| 15US9 | Suggestions of other in US (en) | new | service-markets.json, ServicesStepView.swift | board-15US9, ServiceCatalogTests (the board list, word for word) | done |
| OO1 | Six editable suggestions for nine professions in 24 countries | rule | service-markets.json | exactMembership | done |
| OO2 | Only onboarding suggestions and what shares them | rule | ServiceMenu.swift | SavedServicesUntouchedTests | done |
| OO3 | Research date and honest wording about it | rule | service-markets.json | noSourcesInTheApp; date and limits are in Sources of the catalog, below | done |
| OF1 | Suggestions follow the business country, not the app language | rule | ServiceCatalog.swift | countryAndLanguage | done |
| OF2 | Same market equal in every language; markets may differ | rule | ServiceCatalog.swift | languageNeverChangesTheMarket, sharedLanguages | done |
| OF3 | Other has six | rule | service-markets.json | exactMembership | done |
| OF4 | Suggestions, never created by themselves | rule | OnboardingServiceList.swift | OnboardingServiceListTests | done |
| OF5 | Full, fill, removal and add-on stay apart | rule | service-markets.json | techniquesStayApart | done |
| OF6 | Root, full colour and highlights stay apart | rule | service-markets.json | techniquesStayApart | done |
| OF7 | Nail systems stay apart | rule | service-markets.json | techniquesStayApart | done |
| OF8 | Lash techniques stay apart | rule | service-markets.json | techniquesStayApart | done |
| OF9 | Makeup wording per market | rule | service-markets.json | techniquesStayApart | done |
| OF10 | PMU first touch-up and yearly refresh apart | rule | service-markets.json | techniquesStayApart | done |
| OF11 | Massage techniques apart, no couples default | rule | service-markets.json | techniquesStayApart | done |
| OF12 | Generic names, no claims | rule | service-names-en.json | genericNames | done |
| OF13 | Regional wording (pt-PT, es, de-CH, en-GB) | rule | service-names-pt-PT.json | sharedLanguages | done |
| OF14 | No brow profession added | rule | service-markets.json | noBrowProfession | done |
| OB1 | Concept, label and market kept apart | rule | ServiceConcept.swift, ServiceMarkets.swift, ServiceNames.swift | countryAndLanguage | done |
| OB2 | Every concept named in fourteen localizations | rule | service-names-en.json | everyName | done |
| OB3 | Saved services never change | rule | OnboardingServiceChanges.swift | SavedServicesUntouchedTests | done |
| OB4 | Stable keys, aliases, no key used again | rule | ServiceCatalog.swift | keysAreNeverUsedAgain, earlierKeys | done |
| OB5 | Other presets intact; no invented follow-up or photos | rule | service-markets.json | carriedSettings | done |
| OP1 | Audit and checklist | rule | check-prototype-rows.py | this table; ServiceCatalogTests runs its data rules | done |
| OP2 | Smallest data contract | rule | ServiceMarkets.swift | exactMembership | done |
| OP3 | Catalog generated from the curated input | rule | check-professions.py | exactMembership, boards | done |
| OP4 | Wiring to the business country | rule | OnboardingViewModel+Services.swift | OnboardingServiceChangesTests, testInTheUnitedStatesTwoProfessionsAndAnotherCountry | done |
| OP5 | Old drafts and region changes | rule | OnboardingServiceMigration.swift | OnboardingServiceMigrationTests | done |
| OP6 | Tests | rule | ServiceCatalogTests.swift | ServiceCatalogTests, OnboardingServicesUITests | done |
| OP7 | Repository checks | rule | check-professions.py | ServiceCatalogTests | not done: check-warnings fails on one warning in AccentColorTests.swift and two unit tests fail (AccentColorTests, HelpNoMailNotice). This branch changed none of those files; flow/w8 fixes them in 494cbcac. Run both again after the merge |
| OP8 | Documentation | rule | check-professions.py | DESIGN.md, docs/05, docs/07 section 5.1, docs/16, docs/flows, onboarding-strings.md; ServiceCatalogTests guards what they state | done |
| OD1 | 1,296 entries | rule | service-markets.json | exactMembership | done |
| OD2 | Fourteen localizations and 24 markets independent | rule | ServiceCatalog.swift | languageNeverChangesTheMarket, scripts | done |
| OD3 | Own services, drafts and several professions work | rule | OnboardingServiceMigration.swift | OnboardingServiceMigrationTests, SavedServicesUntouchedTests | done |
| OD4 | Names through the copy workflow, limits said | rule | service-names-en.json, check-professions.py | everyName; scripts/check-professions.sh (LANG-32). Copywriter and translator agents done (onboarding-strings.md). Every file stays needs_review: no native person reviewed the names | done |
| OD5 | Provenance outside the product | rule | service-markets.json | noSourcesInTheApp; Sources of the catalog, below | done |
| M1 | Data written by main opens intact | rule | OnboardingServiceMigration.swift | VaultMigrationTests (schema untouched by this stream), writtenBefore, OnboardingServiceMigrationTests | done |
| M2 | Backup, merge and deletion cover new data | rule | DefaultsKey.swift | deletedWithTheAccount; no new vault data, so backup and merge are unchanged | done |
| M3 | No new data leaves the iPhone | rule | ServiceCatalog+Bundle.swift | SavedServicesUntouchedTests; the stream changes no network, log, push or server file | done |

## Decisions (D-row drafts, the coordinator numbers them)

- **D-ONB-1, suggestions by country.** The suggested services follow the business country (membership, order, minutes,
  preselected ones); the words follow the app language. 24 countries x 9 professions x 6 services. Data:
  `BelloHub/Resources/Services`.
- **D-ONB-2, one key per technique.** 153 research ids are 93 keys of ours. Keys that meant the same thing stay
  (`hair.cut`, `nail.gel`, `lash.lift`); a key whose meaning went away is retired and never used again.
  `makeup.social` is an alias of `makeup.event`; it keeps its own words and 60 minutes for a draft from before where
  Event Makeup is not offered or she had chosen both. A chosen service from before keeps the minutes she saw.
- **D-ONB-3, follow-up and photos.** Only the services that existed before keep their follow-up weeks and photo
  reminder. Every new one starts with none and off. Aftercare stays off on suggestions, as today.
- **D-ONB-4, what starts chosen.** United States and Brazil: the signed lists of the prototype. Other countries, by the
  same reasoning: two basic services per profession, one for Tattoo/PMU and Other.
- **D-ONB-5, first service.** The list on screen is the order of the saved services: hers on top, then the suggestions in
  profession order. A draft from before keeps its first service first.
- **D-ONB-6, names that repeat.** Hair and Barber both offer a haircut. With both chosen, the barber row takes its own
  wording (`sharedNames`), never a sentence cut in pieces.
- **D-ONB-7, country changed.** What she created, or edited and left on, stays with its name and time; prices go only when the currency
  changes. Suggestions nobody touched become the new country's preselected ones; touched picks stay when still offered,
  and a line on the step names the ones that no longer are. Otherwise a toast says once that the list changed. It names
  no country, because toasts take no text (D76); the line under the title names it. The picks on that line are chosen
  again when she moves to a country that has them.
- **D-ONB-8, profession turned off.** Its untouched picks go (toast with Undo); a suggestion she edited stays as her own
  service.
- **D-ONB-9, own services.** Newest on top. A tap switches one off without deleting it; delete is inside the sheet, with
  Undo and no question first.
- **D-ONB-10, wording of Account, Profession.** The line said it changes the suggested services; after the setup it does
  not (services are hers). The words now say what really changes.
- **D-ONB-11, the names of tests.** UI tests seed fixed services (Glow Facial, Deep Cleansing) that no longer come from
  the catalog, so a change of the catalog never breaks a hundred tests.
- **D-ONB-12, unknown country.** A draft whose country the catalog does not know reads the closest country by language,
  then the United States.

## Sources of the catalog

- Editorial snapshot of 30 November 2026, prepared outside this repository: menus of real providers in 24 countries,
  four or more per profession. It is a shortlist, not a ranking and not sales data. Nothing in the product says otherwise.
- The English and Brazilian names of the 15US and 15BR boards were signed by the copywriter
  (design/prototype/app/proposals/onboarding-2026-12/data.json). The copywriter and translator agents went
  through every other name (status `needs_review` in each file); no native person reviewed them.
- Minutes come from the snapshot, per country. They are starting points she edits.
- Mapping from the snapshot to our keys (only where the plain reading was not enough): Brazil's hair updo row is
  `hair.styling` (the label is any hairstyle), the United States' barber fade row is `barber.skinFade`, Turkey's skin
  fade row is `barber.fade`, the United States' relaxation row is `massage.swedish`, and the "deep" massage row is
  `massage.muscleRelease` in Mexico, Argentina, Colombia, Chile and Peru, where the trade word is about releasing muscles.
- `scripts/check-professions.sh --differences` prints what each country offers that the others do not.

## Differences from the boards that stay

- **15B:** the app lists the 24 countries with search. The board draws two.
- **15D and others:** the pencil and the other icons are the app's own.
- **15E:** aftercare is off on suggestions, as in the app today.
- **15G:** the phone number is the test account's.
- **15L:** the toast names no country, and service names follow the app's language.
- **15N:** icons stop growing at the AX3 text size, as everywhere in the app.
- **15BR4:** a long name takes two lines, because the row keeps room for the pencil.
- **Very large text:** a long German title can be smaller than the line under it, so that its words stay whole.
