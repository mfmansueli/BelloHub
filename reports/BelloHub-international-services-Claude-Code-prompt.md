# Claude Code implementation prompt: market-specific onboarding services

Implement the following researched service-suggestion refinement in Bello Hub. The final deliverable is working, tested repository code, not another research plan. Read this entire prompt, including its country catalog appendix, before changing anything. The appendix supplies the proposed six services and starting durations for every supported business region and profession; do not ask the owner to choose them again.

## Objective and authorized scope

Offer exactly SIX editable service suggestions for EACH of the nine existing professional profiles in EACH of the 24 configured business regions. Respect each market's commercial vocabulary and appointment patterns. Preserve Bello Hub's calm, native iPhone experience, existing customization, and all existing user-created services. Suggested names and durations are starting points, not mandatory services or guaranteed treatment lengths.

This task concerns onboarding service suggestions and their shared consumers. Do not expand it into implementing the earlier forms/canvas redesign, adding professions, medical features, financial operations, or changing regional App Store availability. The owner's earlier forms discussion is context, not additional scope here.

Research snapshot: 30 November 2026. These are editorial shortlists informed by real provider menus. They are NOT statistically ranked national bestsellers, population averages, or verified professional licensing advice. Some durations and names are editorial adaptations. Preserve that distinction in engineering documentation; do not expose research bookkeeping to app users.

## Read the repository first

Follow AGENTS.md / CLAUDE.md. Read docs/00-START-HERE.md, docs/02-DECISIONS.md, docs/07-LOCALIZATION.md, docs/16-MARKETS.md and DESIGN.md. Read docs/06-PRIVACY-SECURITY.md before persistence or logging changes. Respect the repository's English-first master-copy workflow and the bellohub-copywriter and bellohub-translator agent responsibilities. Do not mark generated language work as human/native-reviewed.

Inspect the current implementation rather than assuming filenames or behavior remain unchanged:

- BelloHub/Resources/Professions/professions-*.json
- BelloHub/Resources/Regions/regions.json
- BelloHub/Models/Business/ProfessionID.swift
- BelloHub/Models/Professions/{ProfessionCatalog,ProfessionEntry,SuggestedService}.swift
- BelloHub/Managers/Locale/ProfessionCatalog+Bundle.swift
- BelloHub/Screens/Onboarding/OnboardingViewModel.swift and its extensions
- BelloHub/Screens/Onboarding/Support/{OnboardingSuggestions,OnboardingBuilder}.swift
- BelloHub/Screens/Onboarding/SetupView.swift
- All other callers loading ProfessionCatalog, including professional editing and record configuration
- scripts/check-professions.py, scripts/derive-locales.py, Config/Locale/overrides/
- BelloHubTests/Models/Professions/ProfessionCatalogTests.swift and onboarding tests
- Earlier evidence in research_notes/Serviços Brasil e Estados Unidos/ and research_notes/Serviços internacionais/ if present. The appendix is self-contained; these files provide additional provenance.

## Confirmed current coverage

Profiles, whose persisted raw values must remain stable:

esthetician, hair, lash, nail, makeup, tattoo, barber, massage, other.

The tattoo profile currently combines tattoo and PMU. Do not create a tenth profession silently. Six suggestions means SIX TOTAL for that profile, not six tattoo plus six PMU. Market-specific mixtures are supplied below; they do not assert that every professional performs both. Keep custom service creation and deselection easy. Arabic-market PMU-focused shortlists are curation choices, not claims about the law or authorization to practice.

Markets and their primary service-catalog language:

- US → en; BR → pt-BR; PT → pt-PT; ES → es; MX → es-MX.
- AR, CO, CL, PE → es-419, with country-specific terminology and timing where supplied.
- IT → it; FR → fr; DE, AT, CH → de, with national variants where supplied.
- GB, IE, AU, NZ, ZA → en-GB, with country-specific catalogs.
- IN → hi, with familiar commercial loanwords where appropriate; en-GB is also supported by the app.
- TR → tr; ID → id; SA, AE → ar, with country-specific catalogs.

Fourteen supported localizations: en, en-GB, pt-BR, pt-PT, es, es-MX, es-419, it, fr, de, tr, id, hi, ar. A country and a language are different axes. The 24-country catalog below covers all fourteen primary localizations; it does not imply that a French-speaking business in Switzerland belongs to France's market.

## Research findings to preserve

1. The app currently loads profession catalogs by interface localization, falling back to English. That cannot express different services or durations for countries sharing a language. Resolve service membership, order and suggested timing from the business region; keep UI localization a separate concern.
2. The current profession validator compares service keys, minutes, follow-up and selection across languages. Preserve language invariants for the SAME market and concept, but explicitly model and validate legitimate differences BETWEEN markets. Do not simply remove checks to make the build green.
3. Existing catalog sources generally have six services per specific profession and only three generic Other starters. This task intentionally expands Other to six neutral operational starters. They are not market-demand findings.
4. The requested quantity is six SUGGESTIONS, not six automatically created services. Keep the professional's choice, editable names/minutes and custom-service flow. Two selected starter services per specific profile is a reasonable default; choose one neutral starter for Other and a cautious default for the mixed tattoo profile. Preserve repository rules requiring at least one valid initial selection unless the current product contract explicitly changed.
5. Full service, maintenance/refill, removal and add-on are distinct concepts. Never assign a full booking slot to an add-on without identifying its scope. Hair time may include processing; appointment duration is not always hands-on time. Existing prep/cleanup/processing capabilities should retain their meaning.
6. Separate root color from full color and full from partial highlights. Length, density and finishing affect duration. Do not infer processing gaps from the total minutes alone.
7. Brazilian fiber nail extensions, acrylic, builder gel and soft-gel tips are different systems. Never translate one into another under the same concept merely to force equal catalog shapes.
8. Brazilian volume lashes are not automatically US hybrid lashes. Full sets and technique-specific fills need separate concepts. Lift alone differs from lift plus tint.
9. Social Makeup is an awkward literal US preset; use locally appropriate makeup-application vocabulary. Bridal application, trial and bridal-party makeup per person are different offerings. A wedding-day package is not one application's duration. Lessons may occupy much longer than a standard makeup appointment.
10. PMU initial touch-up differs from annual color refresh; name the procedure. Nanoblading and machine nano brows must not be treated as guaranteed technical equivalents. Tattoo size does not provide a universal duration; fixed session-length suggestions are clearer starting points.
11. Massage menus commonly sell 30/60/90-minute variants. Brazilian body-contouring massage is not deep-tissue massage. Avoid couples treatments as default suggestions for a solo professional's booking model.
12. Use generic service names; do not imply the professional owns a branded device, holds specialist certification or may perform medical procedures. Advanced services remain optional suggestions, not an entitlement created by choosing a profession. No national ranking, safety clearance, efficacy promise or automatic follow-up clinical rule is established by these menus.
13. Portugal needs its own vocabulary, including pestanas, verniz gel and maquilhagem. Italian, French, German, Spanish variants and regional English need native commercial terminology, not literal translations from Brazil. Arabic must render correctly RTL. Hindi/Indonesian/Turkish names must remain readable and commercially natural.
14. Brow design is relevant to the audience but is not currently a separate profile. Do not silently add a brow profession or overload lash with unrelated defaults to satisfy a count.

## Required behavior and language decisions

Separate the service concept from its localized label and market availability. A practical design is a stable concept dictionary, per-market six-item selections with timing, and localized display labels; choose the smallest implementation consistent with the existing architecture. Keep IO in Managers, data/rules in Models or feature Support, and views free of file access.

The appendix gives each region's default commercial labels, NOT a complete translation matrix of every regional concept into every UI language. Finish language coverage during implementation through the required copywriter/translator workflow using these supplied concepts and market evidence; no new market research is required to translate an already selected concept. Preserve explicit country terminology when the language is shared. Never satisfy a missing translation by changing the service technique. If an app-language translation is unavailable, use the region's supplied commercial label rather than changing market membership or silently swapping in another country's services. Record pending review truthfully.

Do not change saved services' names, minutes, prices, identifiers, follow-up settings or photo preferences when the owner changes locale or region. Research-catalog updates affect new suggestions only. Newly materialized services keep the name the professional confirmed; they are not automatically translated later. Region change during unfinished onboarding should refresh suggestions while retaining user-entered/custom work wherever valid and explaining genuinely incompatible selections through existing localized feedback patterns.

Concept labels in the research appendix are not persisted-key migration instructions. Map them to existing stable keys when truly equivalent, document genuinely new keys, and preserve old draft selections through aliases/versioning where needed. Never reuse a removed key to mean a different technique. Investigate current draft and profession-edit persistence before deciding a migration is unnecessary.

Existing categories, tags, fields, reactions and aftercare presets remain intact except for necessary wiring fixes. Do not fabricate followUpWeeks or enable photos for every service; carry verified current settings forward for equivalent concepts and use nil/off for unsupported inferences. All six suggestions must support ordinary editing before creation. Unknown regions and missing-resource fallbacks must be explicit, deterministic and tested.

## Implementation plan

1. Audit and checklist: inspect current checkout, instructions and call sites. Record a compact plan with each requested behavior, data file, test and migration implication. Reuse the current suitable checkout unless instructions require isolation. Preserve unrelated edits.
2. Data contract: implement the smallest region-aware service-catalog representation. Author English master concept definitions first, then adapt names using the supplied market vocabulary and the project's language leads. Keep translated labels consistent for the same concept within a market; allow intentional country differences in selection and duration. Supply exactly six entries per region/profile. Store source/provenance separately from runtime product data.
3. Catalog generation and review: import the appendix's selections and suggested minutes as curated input. Ensure all 24 configured regions and nine current profiles resolve successfully. Keep fourteen locales complete, including derived-locale override/generation rules. Do not overwrite regional behavior when deriving en-GB/es-419 strings. Respect current label-length limits (the existing profession validator uses 48 characters); shorten with language review rather than truncating the UI.
4. Wiring: update onboarding and legitimate shared suggestion consumers to resolve the professional's business region. Preserve normal profession/catalog labels and record fields. Confirm the chosen service name/minutes reach OnboardingBuilder and the saved Service unchanged except for explicit user edits. Preserve multi-profession selection, deduplication and first-service ordering.
5. Compatibility: existing users and in-progress onboarding must retain owned data. Handle stored selection keys, restored drafts, region changes and interface-language changes. Do not rewrite existing clinical data or custom services. Keep already entered timing and optional prices.
6. Verification: extend meaningful Swift Testing and relevant UI tests. Validate exact 6×9×24 membership, unique stable keys, nonempty localized names/categories, positive valid minutes, supported region/locale mappings and fallback behavior. Test shared-language countries, BR versus US, Indian/Arabic rendering, custom services, multi-profession selection, user-edited duration, restored drafts and saved-service preservation. Test translations cannot change timing within one market. Keep source evidence status separate from copy review status.
7. Run repository wrappers: scripts/check-professions.sh and updated catalog validators, required localization checks, scripts/build.sh, scripts/test.sh fast, focused onboarding UI or smoke, then required final Full/check-project-settings/check-warnings gates per repository instructions. One xcodebuild at a time. Fix warnings you observe. Never claim unrun checks passed.
8. Documentation and handoff: update the relevant source-of-truth docs, DESIGN.md if visible behavior changes, and progress notes. Report exact completed counts, selected schema, migration behavior, checks run and any genuine gaps. Leave the app ready for review. Follow existing Git instructions, but do not deploy backend/hosting, publish App Store changes or rewrite remote history as part of this service-catalog task.

If credentials or device-only checks are unavailable, complete all independent work and identify the precise unresolved check; do not label the entire task complete while hiding gaps. Do not ask for routine selections already specified in the appendix.

## Definition of done

- Exactly six editable suggestions per existing profile in every configured region: 24 × 9 × 6 = 1,296 market/profile entries, including 144 explicitly generic Other starters. This is a catalog-entry count, not a claim of 1,296 independently observed services.
- The fourteen localizations and twenty-four market assignments work without conflating business region and UI language.
- Existing user services remain untouched; custom creation, draft recovery and multi-profession onboarding work.
- Names are reviewed through the project's copy/language workflow; review limitations are reported honestly.
- Source provenance and editorial timing are documented outside the product UI; relevant tests and required gates pass, with actual results reported.

## Country catalog appendix

The following lists are the concrete six-service input for implementation. All times are editable starting durations in minutes. Evidence status, source coverage and limitations are preserved per item/market; an editorial entry is not made factual by copying its source URL.

<!-- GENERATED MARKET APPENDIX -->

Validation: 24 configured regions, 14 primary localizations, 9 profiles and 6 entries each; 1,296 total. Exactly observed label/time pairs: 15. Editorial entries: 1281. Many editorial entries use locally observed durations but normalized or translated names; consult the evidence notes. Native human language review has NOT been claimed.

Notation: **O** = supplied label and minutes recorded literally in a menu; **E** = editorial label, selection or duration. A contextual source does not establish every entry in a category. See limitations per market. The JSON companion preserves concept IDs and item-level provenance; it is research input, not the runtime schema.

### US — United States — en

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Customized facial — 60 [E]; Hydrating facial — 75 [E]; Acne facial — 75 [E]; Express facial — 30 [E]; Chemical peel — 30 [E]; Dermaplaning facial — 60 [E] |
| hair | Haircut — 60 [E]; Blowout — 60 [E]; Root touch-up — 90 [E]; All-over color — 120 [E]; Full highlights — 180 [E]; Updo — 90 [E] |
| lash | Classic full set — 120 [E]; Hybrid full set — 120 [E]; Volume full set — 135 [E]; Classic fill — 90 [E]; Lash lift and tint — 75 [E]; Lash extension removal — 30 [E] |
| nail | Classic manicure — 30 [E]; Classic pedicure — 45 [E]; Gel manicure — 45 [E]; Builder gel overlay — 60 [E]; Acrylic full set — 90 [E]; Acrylic fill — 60 [E] |
| makeup | Natural makeup — 60 [E]; Soft glam makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 120 [E]; Bridal makeup trial — 90 [E]; One-on-one makeup lesson — 150 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 150 [E]; Powder brows — 120 [E]; Lip blush — 180 [E]; Initial brow touch-up — 90 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Buzz cut — 20 [E]; Beard trim — 20 [E]; Haircut and beard — 60 [E]; Hot towel shave — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Lymphatic drainage massage — 60 [E]; Sports massage — 60 [E]; Hot stone massage — 60 [E]; Reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; 30-minute session — 30 [E]; 60-minute session — 60 [E]; 90-minute session — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [esthetician market menu](https://www.vivadayspa.com/treatments/facials/) — esthetician. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [hair market menu](https://sullivanandmain.glossgenius.com/services) — hair. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [lash market menu](https://booksy.com/en-us/580915_lash-avenue_brows-lashes_18229_chicago) — lash. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [nail market menu](https://nicenailsparkridge.glossgenius.com/services) — nail. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [makeup market menu](https://booksy.com/en-us/681016_dc-beauty-trends_makeup_134763_orlando) — makeup. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [tattoo market menu](https://booksy.com/en-us/677154_beauty-browfection_brows-lashes_16063_sanford) — tattoo. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [barber market menu](https://krutbarberstudio.glossgenius.com/services) — barber. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [massage market menu](https://www.wellstarfitness.org/services/massage/menu-of-services/) — massage. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.

Limitations:

- Selected six and durations are editorial suggestions, not national sales rankings or measured averages. Some final labels/variants inferred from the wider menu research.
- Other contains six neutral operational starters, not six market findings.
- Tattoo and PMU share one six-item mixed selection. Users may deselect all inappropriate items and create their own.
- Terminology and technique equivalence remain subject to Bello copywriter/translator review.

### BR — Brazil — pt-BR

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpeza de pele — 90 [E]; Hidratação facial — 30 [E]; Tratamento para acne — 90 [E]; Facial express — 30 [E]; Peeling químico — 60 [E]; Dermaplaning facial — 60 [E] |
| hair | Corte de cabelo — 60 [E]; Escova — 45 [E]; Retoque de raiz — 90 [E]; Coloração completa — 120 [E]; Mechas — 180 [E]; Penteado — 90 [E] |
| lash | Extensão de cílios fio a fio — 150 [E]; Extensão de cílios híbrida — 150 [E]; Extensão de cílios volume russo — 150 [E]; Manutenção de cílios fio a fio — 60 [E]; Lifting e tintura de cílios — 90 [E]; Remoção de extensão de cílios — 60 [E] |
| nail | Manicure — 45 [E]; Pedicure — 60 [E]; Esmaltação em gel — 75 [E]; Banho de gel — 90 [E]; Alongamento de fibra de vidro — 150 [E]; Manutenção de fibra de vidro — 120 [E] |
| makeup | Maquiagem natural — 60 [E]; Maquiagem social — 60 [E]; Maquiagem glam — 90 [E]; Maquiagem para noiva — 120 [E]; Teste de maquiagem para noiva — 120 [E]; Aula de automaquiagem — 180 [E] |
| tattoo | Avaliação de micropigmentação — 30 [E]; Microblading de sobrancelhas — 120 [E]; Micropigmentação shadow — 120 [E]; Micropigmentação labial — 150 [E]; Retoque inicial de sobrancelhas — 90 [E]; Sessão de tatuagem — 2 horas — 120 [E] |
| barber | Corte de cabelo — 30 [E]; Corte degradê — 40 [E]; Corte à máquina — 20 [E]; Aparar barba — 20 [E]; Corte e barba — 60 [E]; Barba com toalha quente — 30 [E] |
| massage | Massagem relaxante — 60 [E]; Massagem profunda — 60 [E]; Drenagem linfática — 60 [E]; Massagem desportiva — 60 [E]; Massagem com pedras quentes — 75 [E]; Reflexologia podal — 30 [E] |
| other | Avaliação inicial — 30 [E]; Avaliação ampliada — 60 [E]; Sessão de 30 minutos — 30 [E]; Sessão de 60 minutos — 60 [E]; Sessão de 90 minutos — 90 [E]; Retorno — 30 [E] |

Local sources and coverage:

- [esthetician market menu](https://www.jungfacial.com.br/book-online) — esthetician. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [hair market menu](https://booksy.com/pt-br/131845_l-g-fashion-hair_saloes-de-beleza_1047773_sao-paulo) — hair. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [lash market menu](https://booksy.com/pt-br/47375_atelie-das-gurias_sobrancelhas-cilios_804125_porto-alegre) — lash. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [nail market menu](https://booksy.com/pt-br/310379_fabiana-mendes-nail-designer_manicure-nail-designer_978208_barueri) — nail. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [makeup market menu](https://booksy.com/pt-br/426854_marilayne-morais-studio_make-up_517433_pocos-de-caldas) — makeup. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [tattoo market menu](https://booksy.com/pt-br/185476_studio-fattima-leao_sobrancelhas-cilios_984720_osasco) — tattoo. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [barber market menu](https://booksy.com/pt-br/99716_barbers-in-barbearia_barbearias_583853_curitiba) — barber. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.
- [massage market menu](https://www.spaterapiadocorpo.com.br/agendamento) — massage. Contextual source. Final six and timings are editorial curation; consult earlier BR US notes for observed offerings and exact durations.

Limitations:

- Selected six and durations are editorial suggestions, not national sales rankings or measured averages. Some final labels/variants inferred from the wider menu research.
- Other contains six neutral operational starters, not six market findings.
- Tattoo and PMU share one six-item mixed selection. Users may deselect all inappropriate items and create their own.
- Terminology and technique equivalence remain subject to Bello copywriter/translator review.

### GB — United Kingdom — en-GB

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Skin consultation — 30 [E]; Express facial — 30 [E]; Personalised facial — 60 [E]; Hydrating facial — 60 [E]; Deep-cleansing facial — 60 [E]; Facial massage — 30 [E] |
| hair | Cut and finish — 60 [E]; Blow-dry — 45 [E]; Root colour — 90 [E]; Full-head colour — 120 [E]; Full-head highlights — 180 [E]; Conditioning treatment — 45 [E] |
| lash | Classic lash extensions — 120 [E]; Hybrid lash extensions — 135 [E]; Volume lash extensions — 120 [E]; Classic lash infill — 90 [E]; Lash lift and tint — 60 [E]; Lash extension removal — 30 [E] |
| nail | Manicure — 45 [E]; Pedicure — 60 [E]; Gel manicure — 60 [E]; Builder gel overlay — 75 [E]; Soft gel extensions — 120 [E]; Gel polish removal — 30 [E] |
| makeup | Natural makeup — 60 [E]; Occasion makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 120 [E]; Bridal makeup trial — 90 [E]; One-to-one makeup lesson — 90 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 120 [O]; Powder brows — 150 [E]; Lip blush — 120 [E]; Initial brow top-up — 60 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Beard trim — 20 [E]; Haircut and beard trim — 60 [E]; Hot towel shave — 30 [E]; Children’s haircut — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Back, neck and shoulder massage — 30 [E]; Hot stone massage — 75 [E]; Aromatherapy massage — 60 [E]; Foot reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; Session — 30 minutes — 30 [E]; Session — 60 minutes — 60 [E]; Session — 90 minutes — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [Marnis Salon, Kensington](https://marnissalon.com/services) — hair, nail, esthetician, massage. Opened provider menu. Haircuts35–60, blowdry35–60, treatments20–25; several chemical entries appear active/process only, not complete booking slots.
- [Named London lash-provider menus](https://www.fresha.com/lp/en/tt/eyelash-extensions/in/gb-london/camden) — lash. Search-indexed direct-provider offers include classic90–120, Russian120, infill75–90, removal20–25. Aggregate not ranking evidence.
- [Bright Smiles, Bridgwater](https://www.brightsmilesbeauty.co.uk/treatments/semi-permanent-make-up/) — tattoo. Provider menu: consultation30, microblading120, first top-up60, lip blush120.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Makeup, barber and specialty massage defaults lack direct country-specific duration evidence in this pass.

### IE — Ireland — en-GB

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Skin consultation — 30 [E]; Express facial — 30 [E]; Personalised facial — 60 [E]; Hydrating facial — 60 [E]; Deep-cleansing facial — 60 [E]; Facial massage — 30 [E] |
| hair | Cut and finish — 60 [E]; Blow-dry — 45 [E]; Root colour — 90 [E]; Full-head colour — 120 [E]; Full-head highlights — 180 [E]; Conditioning treatment — 45 [E] |
| lash | Classic lash extensions — 120 [E]; Hybrid lash extensions — 135 [E]; Volume lash extensions — 150 [E]; Classic lash infill — 75 [E]; Lash lift and tint — 60 [E]; Lash extension removal — 30 [E] |
| nail | Manicure — 45 [E]; Pedicure — 60 [E]; Gel manicure — 60 [E]; Builder gel overlay — 75 [E]; Soft gel extensions — 120 [E]; Gel polish removal — 30 [E] |
| makeup | Natural makeup — 60 [E]; Occasion makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 120 [E]; Bridal makeup trial — 90 [E]; One-to-one makeup lesson — 90 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 120 [E]; Powder brows — 150 [E]; Lip blush — 150 [E]; Initial brow top-up — 60 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Beard trim — 20 [O]; Haircut and beard trim — 60 [E]; Hot towel shave — 30 [E]; Children’s haircut — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Back, neck and shoulder massage — 30 [E]; Hot stone massage — 75 [E]; Aromatherapy massage — 60 [E]; Foot reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; Session — 30 minutes — 30 [E]; Session — 60 minutes — 60 [E]; Session — 90 minutes — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [Beauty at Eden, Dublin](https://beautyateden.ie/services-and-prices/) — esthetician, massage, nail, lash. Provider menu indexed; full open blocked by anti-bot. Treat named offers as vocabulary/context; do not claim all times verified.
- [Named Dublin barber menus](https://www.fresha.com/lp/en/bt/barbershops/in/ie-dublin) — barber, hair. Haircut30–40, skin fade30–40, beard15–20, cut/beard45–60, hot towel shave30. Aggregate not ranking.
- [Named Dublin PMU provider menus](https://www.treatwell.ie/places/treatment-permanent-semi-permanent-makeup/offer-type-local/in-dublin-ireland/) — tattoo. SPY brows120, touchup60; Aurum microblading90–135 and lips135. Other techniques vary.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Hair colouring, makeup, lash and nail slot defaults largely editorial; Beauty at Eden open was blocked.

### AU — Australia — en-GB

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Skin consultation — 30 [E]; Express facial — 30 [E]; Personalised facial — 60 [E]; Hydrating facial — 60 [E]; Deep-cleansing facial — 60 [E]; Facial massage — 30 [E] |
| hair | Cut and finish — 30 [E]; Wash and blow wave — 60 [E]; Root colour — 90 [E]; Full-head colour — 120 [E]; Full-head foils — 120 [E]; Conditioning treatment — 60 [E] |
| lash | Classic lash extensions — 75 [E]; Hybrid lash extensions — 135 [E]; Volume lash extensions — 90 [E]; Classic lash infill — 75 [E]; Lash lift and tint — 40 [E]; Lash extension removal — 15 [E] |
| nail | Manicure — no colour — 30 [E]; Pedicure — 45 [E]; Gel manicure — 60 [O]; Builder gel overlay — 75 [E]; Soft gel extensions — 80 [E]; Gel polish removal — 30 [E] |
| makeup | Natural makeup — 60 [E]; Occasion makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 120 [E]; Bridal makeup trial — 90 [E]; One-to-one makeup lesson — 90 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 120 [E]; Powder brows — 150 [E]; Lip blush — 150 [E]; Initial brow top-up — 90 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Beard trim — 20 [E]; Haircut and beard trim — 60 [E]; Hot towel shave — 30 [E]; Children’s haircut — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Back, neck and shoulder massage — 30 [E]; Hot stone massage — 75 [E]; Aromatherapy massage — 60 [E]; Foot reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; Session — 30 minutes — 30 [E]; Session — 60 minutes — 60 [E]; Session — 90 minutes — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [Get Lash and Beauty, Sydney](https://getlashandbeauty.com.au/services) — lash, nail, esthetician. Opened menu: classic75, light volume90, removal15, lift+tint40; gel manicure60, bare manicure30, extensions80. Specialist fast provider, not median.
- [Rose Petals Beauty Salon](https://www.rosepetalsbeautysalon.com.au/pages/services.php) — hair, nail, makeup, massage, esthetician. Opened provider menu: cleanup30, hydrating60, haircut30, hair spa60, wash/blow60; mani30,pedi45,occasion makeup60,full body massage60.
- [RZB salon](https://rinzindivinebeauty.com.au/services) — hair, makeup. Provider menu indexed: half/full foils120, soft glam60, full glam70, bridal makeover180 includes broader scope than face-only.
- [ESB Hair and Beauty](https://www.esbhairandbeautysalon.au/services/) — makeup, massage. Provider menu: lessons60 or90; specials scope varies.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- PMU, barber and some advanced facial/massage defaults are editorial; tourist/Indian-origin salon samples are not nationally representative.

### NZ — New Zealand — en-GB

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Skin consultation — 30 [E]; Express facial — 30 [E]; Personalised facial — 60 [E]; Hydrating facial — 45 [E]; Detoxifying facial — 45 [E]; Facial massage — 30 [E] |
| hair | Cut and finish — 60 [E]; Wash and blow wave — 30 [E]; Root colour — 90 [E]; Full-head colour — 120 [E]; Full-head highlights — 180 [E]; Conditioning treatment — 45 [E] |
| lash | Classic lash extensions — 120 [E]; Hybrid lash extensions — 120 [E]; Volume lash extensions — 120 [E]; Classic lash infill — 60 [E]; Lash lift and tint — 60 [E]; Lash extension removal — 30 [E] |
| nail | Manicure — 45 [E]; Pedicure — 60 [E]; Gel manicure — 60 [E]; Builder gel overlay — 75 [E]; Soft gel extensions — 120 [E]; Gel polish removal — 30 [E] |
| makeup | Natural makeup — 60 [E]; Occasion makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 90 [E]; Bridal makeup trial — 90 [E]; One-to-one makeup lesson — 90 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 120 [E]; Powder brows — 150 [E]; Lip blush — 150 [E]; Initial brow top-up — 90 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Beard trim — 20 [E]; Haircut and beard trim — 60 [E]; Hot towel shave — 30 [E]; Children’s haircut — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Back, neck and shoulder massage — 30 [E]; Hot stone massage — 75 [E]; Aromatherapy massage — 60 [E]; Foot reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; Session — 30 minutes — 30 [E]; Session — 60 minutes — 60 [E]; Session — 90 minutes — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [The Corner Beauty, Auckland](https://www.thecornerbeauty.co.nz/rates---prices) — esthetician, hair, makeup, massage. Opened menu: express30, hydration45, dermaplaning35, cut/style40 or washcut60, blow30, root50,fullcolour45,highlights115,occasion60,bridal90. Colour may exclude full elapsed slot.
- [Eyes on You, New Zealand](https://www.eyesonyou.nz/) — lash. Opened provider menu: hybrid/volume120, classic label ambiguous 1.45 minutes likely1h45; do not treat classic as observed105. Infill60. No national generalisation.
- [Glow and Go Auckland](https://www.glowngo.co.nz/pricing) — tattoo, hair, nail. Provider menu indexed: microblading120. Other names vocabulary only when no exact duration verified.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Nails, PMU beyond microblading, barber and massage defaults largely editorial; classic lash duration text ambiguous.

### ZA — South Africa — en-GB

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Skin consultation — 30 [E]; Express facial — 30 [E]; Personalised facial — 60 [E]; Hydrating facial — 60 [E]; Deep-cleansing facial — 60 [E]; Facial massage — 30 [E] |
| hair | Cut and finish — 60 [E]; Wash and blow wave — 45 [E]; Root colour — 90 [E]; Full-head colour — 120 [E]; Full-head highlights — 180 [E]; Conditioning treatment — 45 [E] |
| lash | Classic lash extensions — 120 [E]; Hybrid lash extensions — 135 [E]; Volume lash extensions — 150 [E]; Classic lash infill — 75 [E]; Lash lift and tint — 60 [E]; Lash extension removal — 30 [E] |
| nail | Express manicure — 30 [O]; Pedicure — 45 [E]; Gel polish application — 30 [E]; Builder gel overlay — 75 [E]; Soft gel extensions — 80 [E]; Gel polish removal — 20 [E] |
| makeup | Natural makeup — 60 [E]; Occasion makeup — 60 [E]; Full glam makeup — 90 [E]; Bridal makeup — 120 [E]; Bridal makeup trial — 90 [E]; One-to-one makeup lesson — 90 [E] |
| tattoo | Permanent makeup consultation — 30 [E]; Microblading — 150 [E]; Powder brows — 150 [E]; Lip blush — 150 [E]; Initial brow top-up — 120 [E]; Tattoo session — 2 hours — 120 [E] |
| barber | Haircut — 30 [E]; Skin fade — 40 [E]; Beard trim — 20 [E]; Haircut and beard trim — 60 [E]; Hot towel shave — 30 [E]; Children’s haircut — 30 [E] |
| massage | Swedish massage — 60 [E]; Deep tissue massage — 60 [E]; Back, neck and shoulder massage — 45 [E]; Hot stone massage — 75 [E]; Aromatherapy massage — 60 [E]; Foot reflexology — 30 [E] |
| other | Initial consultation — 30 [E]; Extended consultation — 60 [E]; Session — 30 minutes — 30 [E]; Session — 60 minutes — 60 [E]; Session — 90 minutes — 90 [E]; Follow-up — 30 [E] |

Local sources and coverage:

- [Skin Studio Cape Town](https://skinstudiocapetown.com/pages/treatment-pricelist) — esthetician, massage, nail, tattoo. Opened menu: Swedish60, backneckshoulders45, hotstones45/75; microblading150, touchup120; see page for facial/nail details.
- [Eve Mobile Beauty, Cape Town](https://evemobilebeauty.co.za/pricing.html) — nail, lash, massage, esthetician. Opened menu: mani30,pedi45,gelpolish30,softtips80,gelremoval20,lashremoval30,deep/sweden/aroma60,expressfacial30. Some services are polish-only or express; do not infer full manicure60.
- [Named Cape Town hair-provider menus](https://www.fresha.com/lp/en/tt/blow-dries-and-blowouts/in/za-cape-town/cape-town-cbd) — hair, barber. Search-indexed named offers include trim+blow45, blowdry45–60, headshave40. Broad texture-dependent menu diversity; no representative share.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Makeup, barber and colouring defaults largely editorial. Hair texture/extension services are underrepresented and need practitioner validation.

### PT — Portugal — pt-PT

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpeza de pele — 90 [E]; Tratamento facial hidratante — 60 [E]; Tratamento facial expresso — 30 [E]; Tratamento para pele com imperfeições — 60 [E]; Massagem facial — 30 [E]; Peeling enzimático — 45 [E] |
| hair | Lavagem, corte e brushing — 60 [E]; Brushing — 45 [E]; Coloração de raízes — 90 [E]; Coloração completa — 120 [E]; Madeixas completas — 180 [E]; Penteado apanhado — 60 [E] |
| lash | Extensão de pestanas clássica — 120 [E]; Extensão de pestanas volume russo — 90 [E]; Manutenção de pestanas clássicas — 90 [E]; Manutenção de pestanas volume russo — 75 [E]; Lifting de pestanas — 60 [E]; Remoção de extensões de pestanas — 30 [E] |
| nail | Manicure — 45 [E]; Pedicure — 60 [E]; Manicure com verniz de gel — 60 [E]; Extensão de unhas em gel — 120 [E]; Manutenção de unhas em gel — 90 [E]; Remoção de gel — 30 [E] |
| makeup | Maquilhagem natural — 45 [E]; Maquilhagem de festa — 55 [E]; Maquilhagem de noiva — 90 [E]; Prova de maquilhagem de noiva — 90 [E]; Aula individual de automaquilhagem — 120 [E]; Maquilhagem para sessão fotográfica — 60 [E] |
| tattoo | Avaliação de micropigmentação — 30 [E]; Microblading — 120 [E]; Sobrancelhas com efeito sombreado — 120 [E]; Micropigmentação de lábios — 150 [E]; Retoque inicial de sobrancelhas — 90 [E]; Sessão de tatuagem — 2 horas — 120 [E] |
| barber | Corte de cabelo — 30 [E]; Corte degradê — 40 [E]; Aparar a barba — 20 [E]; Corte e barba — 60 [E]; Barbear com toalha quente — 30 [E]; Corte de criança — 30 [E] |
| massage | Massagem de relaxamento — 60 [E]; Massagem de tecidos profundos — 60 [E]; Drenagem linfática — 60 [E]; Massagem desportiva — 60 [E]; Massagem com pedras quentes — 75 [E]; Reflexologia podal — 30 [E] |
| other | Avaliação inicial — 30 [E]; Avaliação alargada — 60 [E]; Sessão de 30 minutos — 30 [E]; Sessão de 60 minutos — 60 [E]; Sessão de 90 minutos — 90 [E]; Acompanhamento — 30 [E] |

Local sources and coverage:

- [Lisbon multi-provider booking menus](https://www.fresha.com/lp/en/bt/beauty-salons/in/pt-lisbon) — esthetician, hair, nail, makeup, barber. Provider listings on aggregate: cleansing75–120; hydrating60; makeup45–60; cut30–90. No national ranking.
- [Lisbon eyelash menus](https://www.fresha.com/lp/pt-PT/tt/eyelash-extensions/pt-lisboa) — lash. Classic120 observed; volume90; fill75–120; removal20–35.
- [Lisbon lash lift menus](https://www.fresha.com/lp/pt-PT/tt/lash-lift/pt-lisboa) — lash, tattoo. Lift50–90, microblading+shadow90 is combined protocol, not used as standalone evidence.
- [Massoterapia & SPA Lisboa](https://www.fresha.com/a/massoterapia-spa-lisboa-avenida-5-de-outubro-16-d2jiqa1b) — massage. Relaxing60–120; deep tissue60–120; lymphatic60.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### ES — Spain — es

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial — 60 [E]; Tratamiento facial hidratante — 60 [E]; Tratamiento facial exprés — 30 [E]; Tratamiento para piel con imperfecciones — 60 [E]; Masaje facial — 30 [E]; Peeling enzimático — 45 [E] |
| hair | Lavar, cortar y peinar — 60 [E]; Lavado y peinado — 45 [E]; Tinte de raíces — 90 [E]; Coloración completa — 120 [E]; Mechas en toda la cabeza — 210 [E]; Recogido — 60 [E] |
| lash | Extensiones de pestañas clásicas — 90 [E]; Extensiones de pestañas volumen ruso — 120 [E]; Relleno de pestañas clásicas — 60 [E]; Relleno de pestañas volumen ruso — 60 [E]; Lifting de pestañas — 60 [E]; Retirada de extensiones de pestañas — 30 [E] |
| nail | Manicura — 45 [E]; Pedicura — 60 [E]; Manicura semipermanente — 60 [E]; Extensiones de uñas de gel — 120 [E]; Relleno de uñas de gel — 90 [E]; Retirada de gel — 30 [E] |
| makeup | Maquillaje natural — 45 [E]; Maquillaje de fiesta — 60 [E]; Maquillaje de novia — 90 [E]; Prueba de maquillaje de novia — 90 [E]; Clase individual de automaquillaje — 120 [E]; Maquillaje para sesión de fotos — 60 [E] |
| tattoo | Valoración de micropigmentación — 30 [E]; Microblading — 90 [E]; Micropigmentación de cejas efecto polvo — 120 [E]; Micropigmentación de labios — 120 [E]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje — 2 horas — 120 [E] |
| barber | Corte de pelo — 30 [E]; Corte degradado — 40 [E]; Arreglo de barba — 20 [E]; Corte y barba — 60 [E]; Afeitado con toalla caliente — 30 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje de tejido profundo — 60 [E]; Drenaje linfático — 60 [E]; Masaje deportivo — 60 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Valoración inicial — 30 [E]; Valoración ampliada — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [Care Beauty Place Barcelona](https://www.treatwell.es/establecimiento/care-beauty-place/) — esthetician, hair, nail. Facial hygiene+hydration105; highlights wholehead210/120 by length; partial90; balayage150/210. Do not conflate inclusions.
- [Katherine González Badalona](https://www.treatwell.es/establecimiento/katherine-gonzalez-estetica/) — lash, nail, tattoo. Classic90, volume90, Russian120, fills60, removal30, lift60. Other category names visible but not all timings.
- [Beladié Mallorca](https://www.beladie.com/) — tattoo. Microblading/nanoblading90; lip protocols120–150, not all same technique.
- [Barcelona provider barber menus](https://www.treatwell.es/establecimientos/tratamiento-corte-de-pelo-hombre/oferta-tipo-local/en-barcelona-es/) — barber. Candes haircut30 and haircut+beard60 observed; other values editorial.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### MX — Mexico — es-MX

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial profunda — 90 [E]; Facial hidratante — 60 [E]; Facial express — 30 [E]; Facial para piel con acné — 60 [E]; Masaje facial — 30 [E]; Evaluación facial — 30 [E] |
| hair | Corte de cabello — 40 [E]; Secado con cepillo — 45 [E]; Retoque de raíz — 90 [E]; Coloración completa — 120 [E]; Balayage — 240 [E]; Hidratación capilar — 60 [E] |
| lash | Extensiones de pestañas clásicas — 120 [E]; Extensiones de pestañas híbridas — 150 [E]; Extensiones de pestañas volumen — 150 [E]; Retoque de pestañas clásicas — 90 [E]; Lifting de pestañas — 60 [E]; Retiro de extensiones de pestañas — 30 [E] |
| nail | Manicure tradicional — 45 [E]; Pedicure tradicional — 60 [E]; Manicure con gel semipermanente — 60 [E]; Uñas acrílicas — 120 [E]; Relleno de uñas acrílicas — 90 [E]; Retiro de extensiones de uñas — 30 [E] |
| makeup | Maquillaje social — 60 [E]; Maquillaje express — 30 [E]; Maquillaje de novia — 120 [E]; Prueba de maquillaje de novia — 90 [E]; Maquillaje de quinceañera — 90 [E]; Clase de automaquillaje — 120 [E] |
| tattoo | Evaluación de micropigmentación — 30 [E]; Microblading de cejas — 120 [E]; Micropigmentación de cejas efecto polvo — 150 [E]; Micropigmentación de labios — 150 [E]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje de 2 horas — 120 [E] |
| barber | Corte de cabello — 30 [E]; Corte degradado — 45 [E]; Arreglo de barba — 30 [E]; Corte y barba — 60 [E]; Corte a máquina — 20 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje descontracturante — 60 [E]; Drenaje linfático manual — 60 [E]; Masaje deportivo — 90 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Consulta inicial — 30 [E]; Consulta extendida — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [Shená Luxury Studio, Mexico City](https://www.fresha.com/es/a/shena-luxury-studio-juarez-havre-44-m67226nj) — hair, nail, esthetician, makeup, massage. Direct menu: gel polish30, Russian manicure40, gel removal20, haircut40. Other category availability is contextual only.
- [Mexico City provider listings](https://www.fresha.com/lp/es/bt/salones-de-belleza/mx-ciudad-de-m%C3%A9xico) — esthetician, makeup, nail. Provider excerpts: hydrating facial50 at Shena; makeup + hair90 is a COMBO, not standalone makeup.
- [Mexico City named PMU menus](https://www.fresha.com/lp/es/tt/maquillaje-permanente/mx-ciudad-de-m%C3%A9xico/ciudad-de-m%C3%A9xico) — tattoo. Sample microblading90–180; lip120–180; not national means. Tattoo body session timing unverified.
- [Mexico City named massage menus](https://www.fresha.com/lp/es/tt/masaje-relajante/mx-ciudad-de-m%C3%A9xico) — massage. Lemnoz relaxation/decontracting60–90 and sports90; provider primary excerpts in platform index.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; five PMU entries plus one adjustable two-hour body-tattoo session is a curation compromise. Local body-tattoo duration is not verified.

### AR — Argentina — es-419

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial profunda — 90 [E]; Facial hidratante — 60 [E]; Facial express — 30 [E]; Facial para piel con acné — 60 [E]; Masaje facial — 30 [E]; Evaluación facial — 30 [E] |
| hair | Corte de pelo — 45 [E]; Brushing — 45 [E]; Retoque de raíz — 90 [E]; Coloración completa — 120 [E]; Balayage — 240 [E]; Hidratación capilar — 60 [E] |
| lash | Extensiones de pestañas clásicas — 120 [E]; Extensiones de pestañas híbridas — 150 [E]; Extensiones de pestañas volumen — 150 [E]; Retoque de pestañas clásicas — 90 [E]; Lifting de pestañas — 60 [E]; Remoción de extensiones de pestañas — 30 [E] |
| nail | Manicuría tradicional — 60 [E]; Pedicuría tradicional — 60 [E]; Esmaltado semipermanente — 60 [E]; Uñas acrílicas — 120 [E]; Service de uñas acrílicas — 90 [E]; Retiro de extensiones de uñas — 30 [E] |
| makeup | Maquillaje social — 60 [E]; Maquillaje express — 30 [E]; Maquillaje de novia — 120 [E]; Prueba de maquillaje de novia — 90 [E]; Maquillaje de quinceañera — 90 [E]; Clase de automaquillaje — 120 [E] |
| tattoo | Evaluación de micropigmentación — 30 [E]; Microblading de cejas — 120 [E]; Micropigmentación de cejas efecto polvo — 150 [E]; Micropigmentación de labios — 150 [E]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje de 2 horas — 120 [E] |
| barber | Corte de pelo — 35 [O]; Corte degradado — 45 [E]; Arreglo de barba — 30 [E]; Corte y barba — 60 [E]; Corte a máquina — 20 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje descontracturante — 60 [E]; Drenaje linfático manual — 60 [E]; Masaje deportivo — 60 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Consulta inicial — 30 [E]; Consulta extendida — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [Look y Arte Espacio Creativo, Buenos Aires](https://www.fresha.com/es/a/look-y-arte-espacio-creativo-buenos-aires-arcos-2140-gtkbx03z) — hair, nail, makeup. Direct menu and contextual category list; compare scope before assigning duration.
- [Buenos Aires named-provider menus](https://www.fresha.com/lp/es/ar-buenos-aires) — barber, esthetician, tattoo, massage. Miller haircut35, beard30, combo60; Mujeres del Reino PMU brows150; Pelu-terapia massage60.
- [Buenos Aires lash provider menus](https://www.fresha.com/lp/es/tt/lifting-de-pesta%C3%B1as/ar-buenos-aires) — lash. Pelu-terapia lifting45, Gali Artist60, Belash75; all show variability.
- [Buenos Aires manicure menus](https://www.fresha.com/lp/es/tt/manicure/ar-buenos-aires) — nail. Gali Artist semi60 and capping75; Look y arte traditional60, semi90; softgel150.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; five PMU entries plus one adjustable two-hour body-tattoo session is a curation compromise. Local body-tattoo duration is not verified.

### CO — Colombia — es-419

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial profunda — 90 [E]; Facial hidratante — 60 [E]; Facial express — 30 [E]; Facial para piel con acné — 60 [E]; Masaje facial — 30 [E]; Evaluación facial — 30 [E] |
| hair | Corte de cabello — 45 [E]; Cepillado — 45 [E]; Retoque de raíz — 90 [E]; Coloración completa — 120 [E]; Balayage — 240 [E]; Hidratación capilar — 60 [E] |
| lash | Extensiones de pestañas clásicas — 120 [E]; Extensiones de pestañas híbridas — 150 [E]; Extensiones de pestañas volumen — 150 [E]; Retoque de pestañas clásicas — 90 [E]; Lifting de pestañas — 60 [E]; Retiro de extensiones de pestañas — 30 [E] |
| nail | Manicure tradicional — 60 [E]; Pedicure tradicional — 90 [E]; Uñas semipermanentes — 90 [E]; Uñas acrílicas — 120 [E]; Retoque de uñas acrílicas — 90 [E]; Retiro de extensiones de uñas — 30 [E] |
| makeup | Maquillaje social — 60 [E]; Maquillaje express — 30 [E]; Maquillaje de novia — 120 [E]; Prueba de maquillaje de novia — 90 [E]; Maquillaje de quinceañera — 90 [E]; Clase de automaquillaje — 120 [E] |
| tattoo | Evaluación de micropigmentación — 30 [E]; Microblading de cejas — 120 [E]; Micropigmentación de cejas efecto polvo — 120 [E]; Micropigmentación de labios — 150 [E]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje de 2 horas — 120 [E] |
| barber | Corte de cabello — 45 [E]; Corte degradado — 45 [E]; Arreglo de barba — 30 [E]; Corte y barba — 60 [E]; Corte a máquina — 20 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje descontracturante — 60 [E]; Drenaje linfático manual — 60 [E]; Masaje deportivo — 60 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Consulta inicial — 30 [E]; Consulta extendida — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [Guapísimas Spa, Bogotá](https://www.fresha.com/es/a/guapisimas-spa-alameda-mirador-bogota-calle-17c-135-66-h2rb7cv6) — nail, esthetician, lash, tattoo, makeup. Direct menu semi90, rubber120, traditional pedicure90; snippets also microblading90, simple makeup60, cleansing90.
- [GUT Spa, Bogotá](https://www.fresha.com/es/a/gut-spa-bogota-carrera-19-53-71-hclg2xgb) — massage. Relaxation single-person60; couples packages excluded.
- [Bogotá named-provider menus](https://www.fresha.com/lp/en/bt/beauty-salons/in/co-bogot%C3%A1) — hair, barber, esthetician, makeup. Barber haircut50 at Arcaicos, combined services vary. Do not use15-min barber face cleanse as full facial.
- [Bogotá PMU provider menus](https://www.fresha.com/lp/es/tt/microblading/co-bogot%C3%A1) — tattoo. Holy Beauty powder120 and touchup90; Guapisimas microblading90; Moon Lash135.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; five PMU entries plus one adjustable two-hour body-tattoo session is a curation compromise. Local body-tattoo duration is not verified.

### CL — Chile — es-419

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial profunda — 60 [O]; Facial hidratante — 60 [E]; Facial express — 30 [E]; Facial para piel con acné — 60 [E]; Masaje facial — 30 [E]; Evaluación facial — 30 [E] |
| hair | Corte de cabello — 45 [E]; Brushing — 60 [E]; Retoque de raíz — 90 [E]; Coloración completa — 120 [E]; Balayage — 240 [E]; Hidratación capilar — 60 [E] |
| lash | Extensiones de pestañas clásicas — 120 [E]; Extensiones de pestañas híbridas — 150 [E]; Extensiones de pestañas volumen — 150 [E]; Retoque de pestañas clásicas — 90 [E]; Lifting de pestañas — 60 [E]; Retiro de extensiones de pestañas — 30 [E] |
| nail | Manicure tradicional — 45 [E]; Pedicure tradicional — 60 [E]; Manicure permanente — 60 [E]; Uñas acrílicas — 120 [E]; Relleno de uñas acrílicas — 90 [E]; Retiro de extensiones de uñas — 30 [E] |
| makeup | Maquillaje de fiesta — 60 [E]; Maquillaje express — 30 [E]; Maquillaje de novia — 120 [E]; Prueba de maquillaje de novia — 90 [E]; Maquillaje de quinceañera — 90 [E]; Clase de automaquillaje — 120 [E] |
| tattoo | Evaluación de micropigmentación — 30 [E]; Microblading de cejas — 120 [E]; Micropigmentación de cejas efecto polvo — 150 [O]; Micropigmentación de labios — 150 [O]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje de 2 horas — 120 [E] |
| barber | Corte de cabello — 30 [E]; Corte degradado — 45 [E]; Arreglo de barba — 30 [E]; Corte y barba — 60 [E]; Corte a máquina — 20 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje descontracturante — 60 [O]; Drenaje linfático manual — 60 [E]; Masaje deportivo — 60 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Consulta inicial — 30 [E]; Consulta extendida — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [Mario’s Salon, Santiago](https://www.fresha.com/es/a/marios-salon-santiago-claudio-gay-2169-o3r206hv) — hair, barber. Men cut30; highlights150; brushing + straightening60; colour bath60.
- [Luzmery Leon, Santiago](https://www.fresha.com/a/luzmery-leon-salon-de-belleza-santiago-avenida-independencia-542-ve39crzt) — nail, lash, makeup, tattoo, hair. Direct provider with category list; index shows event makeup60. Not every category has timed items exposed.
- [Mantis Masajes, Santiago](https://www.fresha.com/es/a/mantis-masajes-santiago-bombero-adolfo-ossa-1010-e5t92kdq) — massage, esthetician. Deep/decontracting40–90. Basic face40 and deep face60 in indexed provider excerpt.
- [Levi Estudio, Providencia](https://www.fresha.com/es/a/levi-estudio-providencia-padre-mariano-10-vhy6zmin) — tattoo, lash. Powder brows150 and lip150; combined lash/brow110 not single lifting duration.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; five PMU entries plus one adjustable two-hour body-tattoo session is a curation compromise. Local body-tattoo duration is not verified.

### PE — Peru — es-419

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Limpieza facial profunda — 90 [E]; Facial hidratante — 60 [E]; Facial básico — 45 [O]; Facial para piel con acné — 60 [E]; Masaje facial — 30 [E]; Evaluación facial — 30 [E] |
| hair | Corte de cabello — 45 [E]; Cepillado — 45 [E]; Retoque de raíz — 90 [E]; Coloración completa — 120 [E]; Balayage — 240 [E]; Hidratación capilar — 60 [E] |
| lash | Extensiones de pestañas clásicas — 120 [E]; Extensiones de pestañas híbridas — 150 [E]; Extensiones de pestañas volumen — 150 [E]; Retoque de pestañas clásicas — 90 [E]; Lifting de pestañas — 60 [E]; Retiro de extensiones de pestañas — 30 [E] |
| nail | Manicure tradicional — 45 [E]; Pedicure tradicional — 60 [E]; Manicure con gel semipermanente — 45 [E]; Uñas acrílicas — 120 [E]; Relleno de uñas acrílicas — 90 [E]; Retiro de extensiones de uñas — 30 [E] |
| makeup | Maquillaje social — 60 [E]; Maquillaje express — 30 [E]; Maquillaje de novia — 120 [E]; Prueba de maquillaje de novia — 90 [E]; Maquillaje de quinceañera — 90 [E]; Clase de automaquillaje — 120 [E] |
| tattoo | Evaluación de micropigmentación — 30 [E]; Microblading de cejas — 120 [E]; Micropigmentación de cejas efecto polvo — 150 [E]; Micropigmentación de labios — 150 [E]; Retoque inicial de cejas — 90 [E]; Sesión de tatuaje de 2 horas — 120 [E] |
| barber | Corte de cabello — 30 [E]; Corte degradado — 45 [E]; Arreglo de barba — 30 [E]; Corte y barba — 60 [E]; Corte a máquina — 20 [E]; Corte infantil — 30 [E] |
| massage | Masaje relajante — 60 [E]; Masaje descontracturante — 60 [E]; Drenaje linfático manual — 60 [E]; Masaje deportivo — 60 [E]; Masaje con piedras calientes — 75 [E]; Reflexología podal — 30 [E] |
| other | Consulta inicial — 30 [E]; Consulta extendida — 60 [E]; Sesión de 30 minutos — 30 [E]; Sesión de 60 minutos — 60 [E]; Sesión de 90 minutos — 90 [E]; Seguimiento — 30 [E] |

Local sources and coverage:

- [GOBeauty!, Lima](https://www.fresha.com/es/a/gobeauty-lima-centro-comercial-la-marina-open-plaza-avenida-la-marina-2355-uq1n6kcx) — hair, nail, makeup, lash, esthetician. Extension promo100; makeup60 in provider excerpt; categories for hair and nails.
- [Glam Studio, Lima](https://www.fresha.com/es/a/glam-studio-lima-calle-berlin-153-t7z57zl6) — nail, lash, esthetician. Gel manicure45, gel pedi45, acrylic120; basic face45 and lash removal20 in indexed excerpt.
- [Aura Studio, Lima](https://www.fresha.com/es/a/aura-studio-lima-calle-manuel-bonilla-122-vl353mlo) — lash, tattoo. Brows PMU120, lips60, lift60, extension fill75; lip duration varies strongly across providers.
- [Lima named-provider menus](https://www.fresha.com/lp/es/pe-lima-lima) — barber, massage. Monarca scissor40, beard20; La Femme reflexology45; Fisiorelax reflexology20. Thin massage sample.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; five PMU entries plus one adjustable two-hour body-tattoo session is a curation compromise. Local body-tattoo duration is not verified.

### IT — Italy — it

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Pulizia del viso — 60 [E]; Trattamento viso idratante — 60 [E]; Trattamento viso express — 30 [E]; Trattamento per pelli impure — 60 [E]; Massaggio viso — 30 [E]; Peeling enzimatico — 45 [E] |
| hair | Shampoo, taglio e piega — 75 [E]; Shampoo e piega — 45 [E]; Colore ricrescita — 90 [E]; Colore completo — 120 [E]; Colpi di sole completi — 180 [E]; Acconciatura raccolta — 60 [E] |
| lash | Extension ciglia one to one — 90 [E]; Extension ciglia volume — 90 [E]; Ritocco extension ciglia one to one — 60 [E]; Ritocco extension ciglia volume — 60 [E]; Laminazione ciglia — 60 [E]; Rimozione extension ciglia — 30 [E] |
| nail | Manicure — 45 [E]; Pedicure estetico — 60 [E]; Manicure con semipermanente — 60 [E]; Ricostruzione unghie in gel — 120 [E]; Refill unghie in gel — 90 [E]; Rimozione gel — 30 [E] |
| makeup | Trucco naturale — 45 [E]; Trucco sera — 60 [E]; Trucco sposa — 90 [E]; Prova trucco sposa — 90 [E]; Lezione individuale di autotrucco — 120 [E]; Trucco fotografico — 60 [E] |
| tattoo | Consulenza trucco permanente — 20 [E]; Microblading — 120 [E]; Sopracciglia effetto sfumato — 120 [E]; Trucco permanente labbra — 150 [E]; Primo ritocco sopracciglia — 90 [E]; Seduta tatuaggio — 2 ore — 120 [E] |
| barber | Taglio uomo — 30 [E]; Taglio sfumato — 40 [E]; Regolazione barba — 20 [E]; Taglio e barba — 60 [E]; Rasatura con panno caldo — 30 [E]; Taglio bambino — 30 [E] |
| massage | Massaggio rilassante — 60 [E]; Massaggio dei tessuti profondi — 60 [E]; Linfodrenaggio — 60 [E]; Massaggio sportivo — 60 [E]; Massaggio con pietre calde — 75 [E]; Riflessologia plantare — 30 [E] |
| other | Consulenza iniziale — 30 [E]; Consulenza approfondita — 60 [E]; Seduta di 30 minuti — 30 [E]; Seduta di 60 minuti — 60 [E]; Seduta di 90 minuti — 90 [E]; Appuntamento di controllo — 30 [E] |

Local sources and coverage:

- [Patrizia Farina Milano](https://www.treatwell.it/salone/estetica-benessere-di-patrizia-farina/) — esthetician, nail, massage. Cleansing ultrasound60; blemish60; dry skin60; antiage60; manicure45. Massage kinds visible, not all timing.
- [Meryon Padova](https://www.treatwell.it/salone/meryon/) — lash, nail, makeup, tattoo, massage. Classic90; volume90; fills60; lash lift60; tint30. Other categories visible, times not all verified.
- [L ments Milano](https://www.treatwell.it/salone/l-ments-milano/) — hair, barber. Cut styling+blowdry75, blowdry45, mens cut30, baby cut30.
- [Victoria Johnson Cuneo](https://www.treatwell.it/salone/victoria-johnson/) — tattoo, lash. PMU consultation20; removal lashes30.
- [Nait Hair Milano](https://www.treatwell.it/salone/nait-hair/) — hair, barber, makeup. Day/evening light makeup40; blowdry30–50. Consultation-only placeholders5–15 for technical services must not be used as treatment duration.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### FR — France — fr

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Nettoyage de peau — 60 [E]; Soin du visage hydratant — 60 [E]; Soin du visage express — 30 [E]; Soin pour peaux à imperfections — 60 [E]; Massage du visage — 30 [E]; Peeling enzymatique — 45 [E] |
| hair | Shampooing, coupe et brushing — 60 [E]; Shampooing et brushing — 45 [E]; Coloration des racines — 90 [E]; Coloration complète — 120 [E]; Mèches tête entière — 180 [E]; Chignon — 60 [E] |
| lash | Extensions de cils cil à cil — 135 [E]; Extensions de cils volume russe — 195 [E]; Remplissage cil à cil — 75 [E]; Remplissage volume russe — 75 [E]; Rehaussement de cils — 60 [E]; Dépose des extensions de cils — 30 [E] |
| nail | Manucure — 45 [E]; Beauté des pieds — 60 [E]; Manucure avec vernis semi-permanent — 60 [E]; Extensions des ongles en gel — 120 [E]; Remplissage gel — 90 [E]; Dépose du gel — 30 [E] |
| makeup | Maquillage naturel — 30 [E]; Maquillage soirée — 45 [E]; Maquillage mariée — 90 [E]; Essai maquillage mariée — 90 [E]; Cours individuel d’auto-maquillage — 120 [E]; Maquillage pour séance photo — 60 [E] |
| tattoo | Consultation maquillage permanent — 30 [E]; Microblading — 120 [E]; Sourcils poudrés — 120 [E]; Maquillage permanent des lèvres — 120 [E]; Première retouche des sourcils — 90 [E]; Séance de tatouage — 2 heures — 120 [E] |
| barber | Coupe homme — 30 [E]; Coupe dégradée — 40 [E]; Taille de barbe — 20 [E]; Coupe et barbe — 60 [E]; Rasage à la serviette chaude — 30 [E]; Coupe enfant — 30 [E] |
| massage | Massage relaxant — 60 [E]; Massage des tissus profonds — 60 [E]; Drainage lymphatique — 60 [E]; Massage sportif — 60 [E]; Massage aux pierres chaudes — 75 [E]; Réflexologie plantaire — 30 [E] |
| other | Consultation initiale — 30 [E]; Consultation approfondie — 60 [E]; Séance de 30 minutes — 30 [E]; Séance de 60 minutes — 60 [E]; Séance de 90 minutes — 90 [E]; Rendez-vous de suivi — 30 [E] |

Local sources and coverage:

- [Le Salon & Institut by BC Mâcon](https://www.planity.com/le-salon-linstitut-by-bc-71000-macon) — hair, barber, esthetician, lash, nail, makeup. Multi-service direct provider menu; washing/blowdry30–45; face signature45. Hair-length informational rows1min excluded.
- [Belmary Paris](https://www.planity.com/belmary-hydrafacial-massage-kobido-extensions-rehaussement-de-cils-75016-paris) — lash, tattoo, esthetician, massage. Classic135, hybrid135, volume195; fills75; PMU combination105. Treatment duration and booking duration differ by15 in PMU.
- [La Ritournelle Paris](https://www.planity.com/la-ritournelle-paris-nails-extension-de-cils-75005) — esthetician, nail, lash, tattoo, massage. Express facial30; facials55; deep tissue60; reflexology30; PMU microblading120 and lips120. Simultaneous combo timing is not standalone duration.
- [La Belle Porteloise](https://www.planity.com/la-belle-porteloise-62480) — makeup. Day makeup30; evening45. Wedding package non-bookable placeholders30 excluded.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### DE — Germany — de

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Gesichtsreinigung — 45 [E]; Feuchtigkeitsbehandlung — 60 [E]; Express-Gesichtsbehandlung — 30 [E]; Gesichtsbehandlung für unreine Haut — 60 [E]; Gesichtsmassage — 30 [E]; Enzympeeling — 45 [E] |
| hair | Waschen, Schneiden und Föhnen — 60 [E]; Waschen und Föhnen — 45 [E]; Ansatzfarbe — 90 [E]; Komplettfarbe — 120 [E]; Strähnen ganzer Kopf — 180 [E]; Hochsteckfrisur — 60 [E] |
| lash | Wimpernverlängerung 1:1 — Neuanlage — 120 [E]; Wimpernverlängerung Volumen — Neuanlage — 60 [E]; Wimpern auffüllen 1:1 — 75 [E]; Wimpern auffüllen Volumen — 90 [E]; Wimpernlifting — 60 [E]; Wimpernverlängerung entfernen — 30 [E] |
| nail | Maniküre — 45 [E]; Kosmetische Pediküre — 60 [E]; Maniküre mit Gellack — 60 [E]; Nagelverlängerung mit Gel — 120 [E]; Gelnägel auffüllen — 90 [E]; Gel entfernen — 30 [E] |
| makeup | Tages-Make-up — 30 [E]; Abend-Make-up — 60 [E]; Braut-Make-up — 90 [E]; Braut-Probe-Make-up — 80 [E]; Einzel-Schminkkurs — 120 [E]; Foto-Make-up — 60 [E] |
| tattoo | Beratung zu Permanent Make-up — 30 [E]; Microblading — 120 [E]; Powder Brows — 90 [E]; Lippenpigmentierung — 150 [E]; Erste Nachbehandlung der Augenbrauen — 90 [E]; Tattoo-Sitzung — 2 Stunden — 120 [E] |
| barber | Herrenhaarschnitt — 30 [E]; Fade-Haarschnitt — 40 [E]; Bart trimmen — 30 [E]; Haarschnitt und Bart — 60 [E]; Rasur mit heißem Handtuch — 30 [E]; Kinderhaarschnitt — 30 [E] |
| massage | Entspannungsmassage — 60 [E]; Tiefengewebsmassage — 60 [E]; Lymphdrainage — 60 [E]; Sportmassage — 60 [E]; Hot-Stone-Massage — 75 [E]; Fußreflexzonenmassage — 30 [E] |
| other | Erstberatung — 30 [E]; Ausführliche Beratung — 60 [E]; Sitzung — 30 Minuten — 30 [E]; Sitzung — 60 Minuten — 60 [E]; Sitzung — 90 Minuten — 90 [E]; Folgetermin — 30 [E] |

Local sources and coverage:

- [Beautyby mdl Munich](https://www.treatwell.de/ort/kosmetikstudio-beautyby-mdl/) — esthetician, lash, tattoo. Basic facial45, acid facial60; lash lift60; volume full60 advertised. Full duration is provider-specific, not national average.
- [Ladies & Gents Hamburg](https://www.treatwell.de/ort/ladie-s-gent-s-friseure/) — hair, barber. Wash cut blowdry30–60 by length; haircut30; beard30.
- [Classic Barbershop Berlin](https://www.treatwell.de/ort/classic-barbershop-berlin/) — barber. Haircut30–45, beard30, combo60, kids30.
- [Beauty INN Leipzig](https://beautyinn-leipzig.de/visagistik/) — makeup. Natural/day30; event/evening60; trial80.
- [Alexandra Köhler Berlin](https://www.treatwell.de/ort/alexandra-koehler-permanent-make-up/) — tattoo, lash. Powder brows90; lips60; lift+tint60. Editorial PMU timing keeps more buffer.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### AT — Austria — de

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Gesichtsreinigung — 60 [E]; Feuchtigkeitsbehandlung — 60 [E]; Express-Gesichtsbehandlung — 30 [E]; Gesichtsbehandlung für unreine Haut — 60 [E]; Gesichtsmassage — 30 [E]; Enzympeeling — 45 [E] |
| hair | Waschen, Schneiden und Föhnen — 60 [E]; Waschen und Föhnen — 45 [E]; Ansatzfarbe — 90 [E]; Komplettfarbe — 120 [E]; Strähnen ganzer Kopf — 180 [E]; Hochsteckfrisur — 60 [E] |
| lash | Wimpernverlängerung 1:1 — Neuanlage — 60 [E]; Wimpernverlängerung Volumen — Neuanlage — 150 [E]; Wimpern auffüllen 1:1 — 45 [E]; Wimpern auffüllen Volumen — 90 [E]; Wimpernlifting — 60 [E]; Wimpernverlängerung entfernen — 15 [E] |
| nail | Maniküre — 45 [E]; Kosmetische Pediküre — 50 [E]; Maniküre mit Gellack — 75 [E]; Nagelverlängerung mit Gel — 120 [E]; Gelnägel auffüllen — 50 [E]; Gellack entfernen — 15 [E] |
| makeup | Tages-Make-up — 45 [E]; Abend-Make-up — 60 [E]; Braut-Make-up — 90 [E]; Braut-Probe-Make-up — 90 [E]; Einzel-Schminkkurs — 120 [E]; Foto-Make-up — 60 [E] |
| tattoo | Beratung zu Permanent Make-up — 30 [E]; Microblading — 120 [E]; Powder Brows — 120 [E]; Lippenpigmentierung — 150 [E]; Erste Nachbehandlung der Augenbrauen — 90 [E]; Tattoo-Sitzung — 2 Stunden — 120 [E] |
| barber | Herrenhaarschnitt — 30 [E]; Fade-Haarschnitt — 40 [E]; Bart trimmen — 20 [E]; Haarschnitt und Bart — 40 [E]; Rasur mit heißem Handtuch — 30 [E]; Kinderhaarschnitt — 30 [E] |
| massage | Entspannungsmassage — 60 [E]; Tiefengewebsmassage — 60 [E]; Lymphdrainage — 60 [E]; Sportmassage — 60 [E]; Hot-Stone-Massage — 75 [E]; Fußreflexzonenmassage — 30 [E] |
| other | Erstberatung — 30 [E]; Ausführliche Beratung — 60 [E]; Sitzung — 30 Minuten — 30 [E]; Sitzung — 60 Minuten — 60 [E]; Sitzung — 90 Minuten — 90 [E]; Folgetermin — 30 [E] |

Local sources and coverage:

- [Art of Beauty Vienna](https://www.treatwell.at/ort/art-of-beauty-kosmetik/) — esthetician, lash, makeup, tattoo. Skin analysis30; facial45; classic full60, fill45, removal15; lift60; microblading60 and followup45. Editorial defaults deliberately not those short PMU slots.
- [Kamm & Seele Graz](https://www.treatwell.at/ort/kamm-seele-frisoersalon/) — hair, barber. Mens cut20–30; wash cut style30; beard20; machine15; combo30–40.
- [Beautique Vienna](https://www.treatwell.at/ort/beautique-vienna/) — nail. Gel manicure75–90 with/without removal; cosmetic pedicure50–90.
- [Ilona Vlay Vienna](https://www.treatwell.at/ort/heilmassage-praxis-ilona-vlay/) — massage. Commercial classic massage30/45/60/90; prescribed medical massage and lymph drainage are explicitly separate. Do not offer medical massage from this source.
- [BeeStudioWien](https://www.treatwell.at/ort/beestudiowien-fuss-care/) — nail. Pedicure35; manicure+color+removal45; gel fill50; removal15. Suggested generic slots may be longer.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### CH — Switzerland — de

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Gesichtsreinigung — 60 [E]; Feuchtigkeitsbehandlung — 60 [E]; Express-Gesichtsbehandlung — 30 [E]; Gesichtsbehandlung für unreine Haut — 60 [E]; Gesichtsmassage — 30 [E]; Enzympeeling — 45 [E] |
| hair | Waschen, Schneiden und Föhnen — 60 [E]; Waschen und Föhnen — 45 [E]; Ansatzfarbe — 90 [E]; Komplettfarbe — 120 [E]; Strähnen ganzer Kopf — 180 [E]; Hochsteckfrisur — 60 [E] |
| lash | Wimpernverlängerung 1:1 — Neuanlage — 120 [E]; Wimpernverlängerung Volumen — Neuanlage — 150 [E]; Wimpern auffüllen 1:1 — 75 [E]; Wimpern auffüllen Volumen — 60 [E]; Wimpernlifting — 60 [E]; Wimpernverlängerung entfernen — 30 [E] |
| nail | Maniküre — 45 [E]; Kosmetische Pediküre — 60 [E]; Maniküre mit Gellack — 60 [E]; Nagelverlängerung mit Gel — 120 [E]; Gelnägel auffüllen — 90 [E]; Gel entfernen — 30 [E] |
| makeup | Tages-Make-up — 30 [E]; Abend-Make-up — 45 [E]; Braut-Make-up — 90 [E]; Braut-Probe-Make-up — 90 [E]; Einzel-Schminkkurs — 120 [E]; Foto-Make-up — 60 [E] |
| tattoo | Beratung zu Permanent Make-up — 30 [E]; Microblading — 120 [E]; Powder Brows — 120 [E]; Lippenpigmentierung — 150 [E]; Erste Nachbehandlung der Augenbrauen — 90 [E]; Tattoo-Sitzung — 2 Stunden — 120 [E] |
| barber | Herrenhaarschnitt — 30 [E]; Fade-Haarschnitt — 40 [E]; Bart trimmen — 20 [E]; Haarschnitt und Bart — 50 [E]; Rasur mit heissem Handtuch — 30 [E]; Kinderhaarschnitt — 30 [E] |
| massage | Entspannungsmassage — 60 [E]; Tiefengewebsmassage — 60 [E]; Lymphdrainage — 60 [E]; Sportmassage — 60 [E]; Hot-Stone-Massage — 60 [E]; Fussreflexzonenmassage — 30 [E] |
| other | Erstberatung — 30 [E]; Ausführliche Beratung — 60 [E]; Sitzung — 30 Minuten — 30 [E]; Sitzung — 60 Minuten — 60 [E]; Sitzung — 90 Minuten — 90 [E]; Folgetermin — 30 [E] |

Local sources and coverage:

- [Perfect Cosmetics & Nails Winterthur](https://www.treatwell.ch/ort/perfect-cosmetics-nails/) — esthetician, lash, nail, tattoo. Classic facial40; lash volume fill60–90; gel newset45–70, fill45–70, variable finish.
- [Ajlos Hair & Beauty Basel](https://www.treatwell.ch/it/salone/ajlos-hair-beauty/) — hair, barber. Wash cut blowdry45–75; mens cut+beard50. German service wording remains even Italian interface.
- [Portofino Beauty Zürich provider menu](https://www.treatwell.ch/orte/behandlung-gruppe-gesicht/angebot-typ-lokal/in-zuerich-kreis-2-ch/) — makeup. Day makeup30 and evening45 observed in aggregate.
- [Zürich massage provider menus](https://www.treatwell.ch/orte/behandlung-hot-stone-massage/angebot-typ-lokal/in-zuerich-ch/) — massage. Hot stone60/90/120 at LWZ, other providers90–120;60 is available but not universal.

Limitations:

- Convenience sample, not national popularity or transaction ranking.
- Six entries are implementation candidates; editorial rows are inferred defaults, not verified local service/timing observations.
- Names are native-oriented draft wording, pending Bello Hub copywriter/translator review; no human native review claimed.
- Minutes are total proposed appointment slots, editable. Scope, finish, processing and preparation differ by provider.
- No licensing assessment; listing a profession never authorizes every suggested specialty.
- Tattoo/PMU is one existing profile: six mixed options, not six per sub-specialty; do not preselect all.
- Other entries are neutral operational starters, not market-ranked findings.

### IN — India — hi

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | स्किन कंसल्टेशन — 30 [E]; फेस क्लीनअप — 30 [E]; कस्टम फेशियल — 60 [E]; हाइड्रेटिंग फेशियल — 60 [E]; डीप क्लींज़िंग फेशियल — 60 [E]; फेस मसाज — 30 [E] |
| hair | हेयरकट और स्टाइलिंग — 45 [E]; ब्लो-ड्राय — 25 [E]; रूट टच-अप — 90 [E]; फुल हेयर कलर — 120 [E]; फुल हेयर हाइलाइट्स — 180 [E]; हेयर स्पा — 60 [E] |
| lash | क्लासिक लैश एक्सटेंशन — 120 [E]; हाइब्रिड लैश एक्सटेंशन — 135 [E]; वॉल्यूम लैश एक्सटेंशन — 150 [E]; क्लासिक लैश रिफिल — 75 [E]; लैश लिफ्ट और टिंट — 60 [E]; लैश एक्सटेंशन रिमूवल — 30 [E] |
| nail | मैनीक्योर — 45 [E]; पेडीक्योर — 60 [E]; जेल मैनीक्योर — 45 [E]; बिल्डर जेल ओवरले — 75 [E]; सॉफ्ट जेल नेल एक्सटेंशन — 90 [E]; जेल पॉलिश रिमूवल — 30 [E] |
| makeup | पार्टी मेकअप — 60 [E]; एंगेजमेंट मेकअप — 90 [E]; रिसेप्शन मेकअप — 90 [E]; ब्राइडल मेकअप — 180 [E]; ब्राइडल मेकअप ट्रायल — 120 [E]; पर्सनल मेकअप क्लास — 120 [E] |
| tattoo | परमानेंट मेकअप कंसल्टेशन — 45 [E]; माइक्रोब्लेडिंग — 180 [E]; पाउडर ब्रोज़ — 150 [E]; लिप ब्लश — 150 [E]; आइब्रो का पहला टच-अप — 90 [E]; टैटू सेशन — 2 घंटे — 120 [E] |
| barber | हेयरकट — 30 [E]; स्किन फेड — 40 [E]; दाढ़ी ट्रिम — 20 [E]; हेयरकट और दाढ़ी ट्रिम — 60 [E]; हॉट टॉवल शेव — 30 [E]; बच्चों का हेयरकट — 30 [E] |
| massage | स्वीडिश मसाज — 60 [E]; डीप टिश्यू मसाज — 60 [E]; पीठ, गर्दन और कंधों की मसाज — 30 [E]; हॉट स्टोन मसाज — 75 [E]; अरोमाथेरेपी मसाज — 60 [E]; फुट रिफ्लेक्सोलॉजी — 30 [E] |
| other | पहला कंसल्टेशन — 30 [E]; विस्तृत कंसल्टेशन — 60 [E]; सेशन — 30 मिनट — 30 [E]; सेशन — 60 मिनट — 60 [E]; सेशन — 90 मिनट — 90 [E]; फॉलो-अप — 30 [E] |

Local sources and coverage:

- [YLG Chennai first-visit guide](https://ylgchennai.in/first-time-salon-visit-guide-chennai/) — hair, esthetician, makeup. Provider guide, not live booking menu: haircut30–45, blowdry25,classicfacial60,premium75,bridal2–3h. English is source language; Hindi draft is adaptation.
- [Guns and Inks, India](https://www.gunsandinks.com/faqs?appDefId=14c92d28-031e-7910-c9a8-a670011e062d&categoryId=9d649f02-a4d6-400e-9682-3563d148416e) — tattoo. Provider FAQ: PMU consultation45, microblading2–4h; numbing included. Followup duration not verified.
- [Kritika Ladies Beauty Parlour, Patna](https://kritikasalonpatna.com/) — hair, nail, makeup, esthetician. Provider menu indexed: softglam60,reception90,gelmani45,extensions90,spa pedicure60,haircut60. Single-provider sample; claims/promotions not reused.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Lash, barber, massage and several nail defaults editorial. Hindi labels adapted from mostly English menus, not proof of Hindi menu usage. Chennai/Patna samples are not nationwide.

### TR — Turkey — tr

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Cilt analizi görüşmesi — 30 [E]; Ekspres cilt bakımı — 30 [E]; Klasik cilt bakımı — 60 [E]; Nemlendirici cilt bakımı — 60 [E]; Derin temizleyici cilt bakımı — 60 [E]; Yüz masajı — 30 [E] |
| hair | Saç kesimi ve şekillendirme — 50 [E]; Yıkama ve fön — 45 [E]; Dip boya — 90 [E]; Komple saç boyama — 120 [E]; Röfle — 180 [E]; Saç bakımı — 45 [E] |
| lash | Klasik ipek kirpik — 120 [E]; Hibrit ipek kirpik — 135 [E]; Volume ipek kirpik — 120 [E]; Klasik ipek kirpik bakımı — 75 [E]; Kirpik lifting ve boyama — 60 [E]; İpek kirpik çıkarma — 30 [E] |
| nail | Manikür — 60 [O]; Pedikür — 60 [O]; Manikür ve kalıcı oje — 90 [E]; Jel güçlendirme — 120 [O]; Jel tırnak uzatma — 120 [E]; Kalıcı oje çıkarma — 45 [O] |
| makeup | Gündüz makyajı — 60 [E]; Gece makyajı — 90 [E]; Nişan makyajı — 90 [E]; Gelin makyajı — 90 [E]; Gelin makyajı provası — 90 [E]; Birebir makyaj dersi — 90 [E] |
| tattoo | Kalıcı makyaj ön görüşmesi — 30 [E]; Microblading — 180 [O]; Pudralama kaş — 180 [E]; Dudak renklendirme — 180 [E]; İlk kaş rötuşu — 90 [E]; Dövme seansı — 2 saat — 120 [E] |
| barber | Saç kesimi — 40 [E]; Fade kesim — 45 [E]; Sakal düzeltme — 25 [E]; Saç ve sakal kesimi — 60 [E]; Sıcak havlulu ustura tıraşı — 35 [E]; Çocuk saç kesimi — 30 [E] |
| massage | İsveç masajı — 60 [E]; Derin doku masajı — 60 [E]; Sırt, boyun ve omuz masajı — 30 [E]; Sıcak taş masajı — 75 [E]; Aromaterapi masajı — 60 [E]; Ayak refleksolojisi — 30 [E] |
| other | İlk görüşme — 30 [E]; Uzun görüşme — 60 [E]; Seans — 30 dakika — 30 [E]; Seans — 60 dakika — 60 [E]; Seans — 90 dakika — 90 [E]; Takip görüşmesi — 30 [E] |

Local sources and coverage:

- [Şule Kırk, Istanbul](https://www.randevumuz.com/firma/385/%C5%9Fule-k%C4%B1rk-g%C3%BCzellik-salonu) — esthetician, lash, nail, tattoo. Opened named-provider menu: classicfacial60,lift90,classic/higher-volume extensions120; wetmani60,pedi90,gelpolish60,extensions120,gelstrengthening120,gelremoval45; microblading/lip90. Prices historic irrelevant.
- [Yasemin Deniz, İzmir](https://www.randevumuz.com/firma/1536/yasemin-deniz-beauty-studio-) — massage, makeup, tattoo, nail, lash, esthetician. Named-provider indexed menu: massage60,faceconsult30,lashlift60,lashes120,mani60,pedi60,gelpolish60,bridal90,day/evening90,PMU180.
- [Celalettin Çelik, Kadıköy](https://www.celalettincelik.com/) — barber. Opened/search provider menu haircut40,fade45,beard25,shave35,cut/beard60,child30. No template demo sources used.
- [BK Kuaför and Beauty](https://www.bkkuafor.com/services) — hair, makeup. Provider menu: washblow45,cut50,creativecut60; bridalhair+makeup180 is combo not face-only.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Specialist massage, lash upkeep, root/full colour and lesson defaults editorial. PMU durations vary90–180min across sampled providers.

### ID — Indonesia — id

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | Konsultasi kulit — 30 [E]; Facial ekspres — 30 [E]; Facial sesuai kebutuhan kulit — 60 [E]; Facial hidrasi — 60 [E]; Facial deep cleansing — 60 [E]; Pijat wajah — 20 [E] |
| hair | Potong dan tata rambut — 60 [E]; Cuci dan blow — 45 [E]; Pewarnaan akar rambut — 90 [E]; Pewarnaan seluruh rambut — 120 [E]; Highlight seluruh rambut — 180 [E]; Creambath — 60 [E] |
| lash | Eyelash extension classic — 90 [E]; Eyelash extension hybrid — 120 [E]; Eyelash extension volume — 150 [E]; Refill eyelash classic — 60 [E]; Lash lift dan tint — 60 [E]; Lepas eyelash extension — 30 [E] |
| nail | Manikur — 45 [E]; Pedikur — 40 [E]; Manikur gel — 60 [E]; Builder gel overlay — 75 [E]; Ekstensi kuku soft gel — 100 [E]; Lepas kuteks gel — 15 [E] |
| makeup | Makeup natural — 60 [E]; Makeup pesta — 60 [E]; Makeup full glam — 90 [E]; Makeup pengantin — 120 [E]; Trial makeup pengantin — 90 [E]; Kelas makeup pribadi — 90 [E] |
| tattoo | Konsultasi sulam wajah — 30 [E]; Microblading alis — 120 [E]; Sulam alis powder — 150 [E]; Lip blush — 150 [E]; Retouch awal sulam alis — 90 [E]; Sesi tato — 2 jam — 120 [E] |
| barber | Potong rambut — 30 [E]; Skin fade — 40 [E]; Rapikan janggut — 20 [E]; Potong rambut dan rapikan janggut — 60 [E]; Cukur dengan handuk hangat — 30 [E]; Potong rambut anak — 30 [E] |
| massage | Pijat tradisional Jawa — 60 [E]; Pijat deep tissue — 60 [E]; Pijat punggung, leher, dan bahu — 30 [E]; Pijat batu panas — 90 [E]; Pijat aromaterapi — 60 [E]; Refleksi kaki — 60 [E] |
| other | Konsultasi awal — 30 [E]; Konsultasi mendalam — 60 [E]; Sesi — 30 menit — 30 [E]; Sesi — 60 menit — 60 [E]; Sesi — 90 menit — 90 [E]; Kunjungan tindak lanjut — 30 [E] |

Local sources and coverage:

- [Five Senses Indonesia salon](https://www.fivesenses.co.id/salon) — hair, nail, massage. Opened provider menu: creambath60,hairspa35,reflexology60/90; cut/blowcolour names but no times.
- [Five Senses Indonesia facial](https://www.fivesenses.co.id/facial) — esthetician. Opened provider menu branded full facials90,face massage20. Generic versions editorial; no branding or efficacy claims copied.
- [Five Senses Indonesia spa](https://www.fivesenses.co.id/spa) — massage. Opened menu Javanese/deep tissue60/90/120,hotstone90,prenatal60/90/120.
- [Ashari, Bali](https://www.ashari.co/salon-menu) — lash, nail. Opened menu classic60–90,hybrid/fullvolume120–150,classicrefill45–60; gelmani60,baremani45,barepedi40,extensions100,refill60,gelremoval15. English-facing tourist-area menu, Indonesian label adaptation.

Limitations:

- Convenience sample; not a ranking or measured national mean.
- Exactly six candidate presets are a product shortlist. Unobserved names/times are editorial, not verified local market facts.
- Displayed names are draft localization and have not received native human review.
- Other has six operational starters, not top-selling services.
- PMU and tattoo share one current profession; six mixed suggestions do not imply every practitioner offers both.
- No legal/licensing or medical scope review; no implied authorization or efficacy claims.
- Makeup, PMU/tattoo, barber and several hair/facial defaults editorial. Bali English-facing menus cannot establish nationwide Indonesian vocabulary.

### SA — Saudi Arabia — ar

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | تنظيف عميق للبشرة — 60 [E]; جلسة ترطيب البشرة — 60 [E]; تنظيف سريع للبشرة — 30 [E]; عناية بالبشرة المعرضة لحب الشباب — 60 [E]; تدليك الوجه — 30 [E]; استشارة العناية بالبشرة — 30 [E] |
| hair | قص الشعر — 45 [E]; سشوار — 45 [E]; صبغة الجذور — 90 [E]; صبغة كاملة للشعر — 120 [E]; بالياج — 240 [E]; جلسة ترطيب الشعر — 60 [E] |
| lash | تركيب رموش كلاسيك — 120 [E]; تركيب رموش هايبرد — 150 [E]; تركيب رموش فوليوم — 150 [E]; تعبئة رموش كلاسيك — 90 [E]; رفع الرموش — 60 [E]; إزالة الرموش الصناعية — 30 [E] |
| nail | مانيكير كلاسيك — 45 [E]; باديكير كلاسيك — 60 [E]; مانيكير جل — 60 [E]; تركيب أظافر أكريليك — 120 [E]; تعبئة أظافر أكريليك — 90 [E]; إزالة تركيب الأظافر — 30 [E] |
| makeup | مكياج مناسبات — 60 [E]; مكياج خفيف — 45 [E]; مكياج عروس — 120 [E]; تجربة مكياج العروس — 90 [E]; مكياج العيون — 30 [E]; درس مكياج فردي — 120 [E] |
| tattoo | استشارة المكياج الدائم — 30 [E]; مايكروبليدنج الحواجب — 120 [E]; تظليل الحواجب — 120 [E]; توريد الشفاه — 150 [E]; رتوش الحواجب الأولية — 90 [E]; رتوش لون الحواجب السنوية — 120 [E] |
| barber | قص الشعر — 30 [E]; قص شعر تدريجي — 45 [E]; تشذيب اللحية — 25 [E]; قص الشعر وتشذيب اللحية — 30 [E]; قص الشعر بالماكينة — 20 [E]; قص شعر الأطفال — 25 [E] |
| massage | مساج استرخائي — 60 [E]; مساج الأنسجة العميقة — 60 [E]; مساج التصريف اللمفاوي — 60 [E]; مساج رياضي — 60 [E]; مساج بالأحجار الساخنة — 75 [E]; مساج انعكاسي للقدمين — 30 [E] |
| other | استشارة أولية — 30 [E]; استشارة مطولة — 60 [E]; جلسة لمدة 30 دقيقة — 30 [E]; جلسة لمدة 60 دقيقة — 60 [E]; جلسة لمدة 90 دقيقة — 90 [E]; متابعة — 30 [E] |

Local sources and coverage:

- [Dar Madawi, Riyadh](https://www.fresha.com/a/dar-madawi-i-dr-mdwy-riyadh-dar-madawi-salon-turki-ibn-ahmad-al-sudairi-lcqcok9b) — hair, makeup, nail. Arabic/English menu: styling60, blowdry20–45, full makeup50, plain polish15. Bridal index40–60.
- [Beauty Care Salon, Riyadh](https://www.fresha.com/a/beauty-care-salon-an-nuzha-riyadh-beauty-care-salon-turki-ibn-ahmad-as-sadiri-rc8taha2) — esthetician, hair, nail, massage, lash. Provider category menu; indexed hydrating facial60 and radiance45. Published bundles excluded.
- [Blade and Fade, Riyadh](https://www.fresha.com/a/blade-and-fade-riyadh-blade-and-fade-barbershop-blyd-nd-fyyd-prince-sultan-ibn-abdulaziz-ofwo9bet) — barber, nail. Hair30, beard25, combo30, kids25, manicure30; do not assume universal combo duration.
- [Riyadh named massage menus](https://www.fresha.com/lp/en/tt/swedish-massages/in/sa-al-riyadh/riyadh) — massage. Fusion Swedish60, SolMolo Swedish60–90 and feet30.
- [Riyadh named PMU menus](https://www.fresha.com/lp/en/tt/permanent-makeup-tattooing/in/sa-al-riyadh/%D8%A7%D9%84%D8%B1%D9%8A%D8%A7%D8%B6) — tattoo. Diva microshading120; Ombre microblading90; Arum lips90 and retouch60. No body tattoo preset inferred.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; six options are a curation compromise. SA and AE currently propose PMU only due insufficient body-tattoo menu evidence, without asserting local law.

### AE — United Arab Emirates — ar

| Profile | Six suggestions — editable minutes; evidence |
|---|---|
| esthetician | تنظيف عميق للبشرة — 60 [E]; جلسة ترطيب البشرة — 60 [E]; تنظيف سريع للبشرة — 30 [E]; عناية بالبشرة المعرضة لحب الشباب — 60 [E]; تدليك الوجه — 30 [E]; استشارة العناية بالبشرة — 30 [E] |
| hair | قص الشعر — 45 [E]; سشوار — 45 [E]; صبغة الجذور — 90 [E]; صبغة كاملة للشعر — 120 [E]; بالياج — 240 [E]; جلسة ترطيب الشعر — 60 [E] |
| lash | تركيب رموش كلاسيك — 120 [E]; تركيب رموش هايبرد — 150 [E]; تركيب رموش فوليوم — 150 [E]; تعبئة رموش كلاسيك — 90 [E]; رفع الرموش — 60 [E]; إزالة الرموش الصناعية — 30 [E] |
| nail | مانيكير كلاسيك — 45 [E]; باديكير كلاسيك — 60 [E]; مانيكير جل — 60 [E]; تركيب أظافر أكريليك — 120 [E]; تعبئة أظافر أكريليك — 90 [E]; إزالة تركيب الأظافر — 30 [E] |
| makeup | مكياج مناسبات — 60 [E]; مكياج خفيف — 45 [E]; مكياج عروس — 120 [E]; تجربة مكياج العروس — 90 [E]; مكياج العيون — 30 [E]; درس مكياج فردي — 120 [E] |
| tattoo | استشارة المكياج الدائم — 30 [E]; مايكروبليدنج الحواجب — 120 [E]; تظليل الحواجب — 120 [E]; توريد الشفاه — 150 [E]; رتوش الحواجب الأولية — 90 [E]; رتوش لون الحواجب السنوية — 120 [E] |
| barber | قص الشعر — 30 [E]; قص شعر تدريجي — 45 [E]; تشذيب اللحية — 30 [E]; قص الشعر وتشذيب اللحية — 60 [E]; قص الشعر بالماكينة — 20 [E]; قص شعر الأطفال — 30 [E] |
| massage | مساج استرخائي — 60 [E]; مساج الأنسجة العميقة — 60 [E]; مساج التصريف اللمفاوي — 60 [E]; مساج رياضي — 60 [E]; مساج بالأحجار الساخنة — 75 [E]; مساج انعكاسي للقدمين — 30 [E] |
| other | استشارة أولية — 30 [E]; استشارة مطولة — 60 [E]; جلسة لمدة 30 دقيقة — 30 [E]; جلسة لمدة 60 دقيقة — 60 [E]; جلسة لمدة 90 دقيقة — 90 [E]; متابعة — 30 [E] |

Local sources and coverage:

- [Beauty Icon Salon, Dubai](https://www.fresha.com/a/beauty-icon-salon-dubai-dby-beauty-icon-salon-dubai-al-wasl-road-opp-safa-park-dubai-shraa-lwsl-jn4k7u5o) — lash, hair, nail, makeup, esthetician, massage. Lashes120, fill90, removal30 on direct English menu; Arabic output wording is candidate localization.
- [Eyelash Secret, Dubai](https://www.fresha.com/a/eyelash-secret-ladies-salon-silicon-oasis-dubai-eyelash-secret-ladies-salon-radisson-blu-residence-m17snnb4) — lash, nail. Published category list with partial multilingual labels; translations inconsistent, do not copy blindly. Indexed manicure90.
- [Reborn Spa, Dubai](https://www.fresha.com/a/reborn-spa-salons-dubai-ramee-rose-hotel-barsha-heights-s86o1775) — massage. Swedish60–90, Thai60–90; hammam excluded from solo massage defaults.
- [Blushedpmu, Dubai](https://www.fresha.com/de/a/blushedpmu-dubai-damac-park-towers-a-office-110-al-mustaqbal-street-rmbqk1sa) — tattoo. PMU menu categories and consultation20 in indexed provider excerpt; Arabic names editorial.
- [Dubai named-provider menu excerpts](https://www.fresha.com/lp/en/bt/beauty-salons/in/ae-dubai) — barber, hair, makeup, esthetician. Express facial30; full makeup60; barber haircut+beard55. Broad sample, not popularity data.

Limitations:

- Convenience sample of public provider menus, concentrated in one city; no national top-selling ranking or representative mean duration.
- Exactly six per profession is editorial curation; only evidence=observed rows reproduce an observed service/duration; editorial rows are proposed adjustable defaults, not fully market-validated.
- Names are localized candidates pending Bello Hub copywriter/translator review; no native human review claimed.
- Other six are operational starter examples, not market research findings.
- Tattoo/PMU is one current app profile; six options are a curation compromise. SA and AE currently propose PMU only due insufficient body-tattoo menu evidence, without asserting local law.

## Final execution instruction

Implement from the supplied selections; do not return only a proposed plan or restart the entire market survey. Finish wording/translation review and code integration as described, preserving evidence limitations. If this prompt is supplied without its JSON companion, reconstruct service membership from the tables and map semantic keys deliberately; do not infer persisted identifiers from row position. If catalog-complete.json is available, use it as a structured import aid and retain all richer item-level evidence notes.
