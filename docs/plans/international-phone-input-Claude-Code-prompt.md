# Claude Code implementation prompt — international telephone entry

Implement the complete refinement of telephone entry, normalization, confirmation and display in Bello Hub, across
the professional iPhone app and client website. Deliver working code and validation, not just another audit or plan.
Preserve Bello's calm, simple design and existing business rules. A mask alone does not complete this task.

## 1. Owner decisions and scope

- **No SMS verification. No WhatsApp Business/Cloud API. No paid verification or reachability service.** Do not
  propose or activate them as a solution, install their SDKs, add credentials, change provider flags or send test SMS.
- Keep Sign in with Apple. `FirebaseAuthProvider.supportsPhoneSignIn` is currently false: the dormant phone-sign-in
  path stays hidden. It may reuse corrected shared logic without becoming a product entry point.
- Keep existing e-mail-code verification on the website. It verifies the e-mail, not possession of the phone.
- WhatsApp remains a manual `wa.me` link: the person reviews and sends through her own app. No automated messages,
  recipient lookups, hidden verification, extra registration or new service dependency.
- Use local formatting/validation and a clear country selector. Preserve existing required confirmation fields;
  do not add a new verification step or a compulsory extension/DDD field.
- This task authorizes implementation, local builds/tests and repository documentation. Do not deploy, migrate
  production data, publish, activate providers or change commercial market availability to complete it.

## 2. Read and map before editing

Read `AGENTS.md`/`CLAUDE.md`, `docs/00-START-HERE.md`, relevant decisions in `docs/02-DECISIONS.md`, the architecture,
privacy, localization, markets and quality docs, and `DESIGN.md`. Pay particular attention to D44, D46, D57, D62-2,
D65, D68, D82, D106, D124 and D138. Later decisions supersede older contradictory paragraphs.

Read `docs/plans/international-phone-input-audit.md`, including the re-review additions. Recheck the checkout:
parallel work may have moved files or changed behavior. Preserve all unrelated and uncommitted changes. Use a
suitable current checkout; follow repository rules for any genuinely parallel worktrees.

Build a compact coverage checklist mapping every telephone producer and consumer to implementation and tests.
At minimum inspect these existing areas (paths below are relative to the repository):

- `BelloHub/Models/Locale/`: PhoneNormalizer, PhoneFormatter, DigitNormalizer, RegionCatalog, RegionPreset,
  LocaleDigits and BidiIsolate; `BelloHub/Resources/Regions/regions.json` and its generators.
- `BelloHub/Screens/Shared/Fields/`: PhoneNumberField, CallingCodeMenu and PhoneFailureText.
- Onboarding About/Ready, OnboardingViewModel and onboarding draft persistence; dormant SignInView/VM/rules.
- `Screens/BookingSettings/ClientWhatsApp/` and its summary section.
- `Screens/Clients/Form/` and `Support/ClientFormRules.swift`, ClientFormDraft and related feedback.
- Contacts/spreadsheet imports, ImportPhoneRules, import preview, row errors and duplicate detection.
- PhoneLauncher, MessageLinks, ClientDuplicateRules, ClientSearch, BookingImporter, MailboxClientMatcher,
  UnprovenBookings, OnlineBookingSwitch, server publishing, outbound queue, copy/export and phone display consumers.
- `web/src/components/Field.tsx`, `lib/phone.ts`, `lib/digits.ts`, `lib/countries.ts`, `lib/whatsapp.ts`, generated
  region data; booking YouStep, VerifyStep, submit, WaitlistSheet, ManagePage, MyDataPage and booking state machine/store.
- `firebase/functions/src/contracts/`, common E164 schema, phone hashes, booking creation, manual bookings,
  waitlist, contact confirmation, data deletion, public profile publishing and existing proof/security contracts.
- Existing Swift/web/server unit, integration, mock-server, UI and RTL tests; relevant generated wire schemas.

Search for remaining phone keyboards, tel inputs, digit filtering and URL builders. Do not assume the listed files
are exhaustive. Keep business-region/currency/locale configuration separate from telephone-country data.

## 3. Known gaps to fix

The audit found display patterns and normalization, but no as-you-type mask. Setup, settings, client forms and web
use inconsistent controls. iOS choices are limited to 24 business presets while the website offers over 200 countries.
The web's nonpreset fallback simply concatenates country code and digits, without complete national-prefix rules.

Confirmation compares stripped strings rather than canonical telephone values. Length-only validation misses
country patterns and some valid lengths. Filtering arbitrary text can silently change the destination. Link builders
have different canonical checks. Formatting-only changes can affect dirty checks and the web's raw-input proofTarget.

These behaviors were reproduced with the real TypeScript helper; Swift parity was inspected, not newly unit-tested:

| Context and input | Current incorrect behavior |
|---|---|
| BR `(11) 3123-4567 ramal 9` | Saves `+5511312345679`, another main number |
| BR `＋33 6 12 34 56 78` with fullwidth plus | Saves `+5533612345678` instead of keeping the French number |
| BR same French input inside U+2066/U+2069 isolates | Also becomes a Brazilian number |
| BR `tel:+33-6-12-34-56-78` | Also becomes a Brazilian number |
| BR `+55 abc 11 91234-5678` | Silently removes unsupported text |
| BR `+0123456789` | Client accepts; server rejects |
| BR `+999 12345678` | Accepts unassigned calling code |
| US `1 (415) 555-2671` | Rejects national leading 1 as too long |
| AR `011 15 1234-5678` | Rejects the local mobile convention |
| JP `090 1234 5678` | Produces `+8109012345678`, retaining a trunk zero incorrectly |
| CA `1 416 555 0123` | Produces `+114165550123`, duplicating national prefix 1 |
| Confirmation `+5511912345678` versus `11912345678`, BR | Rejects equivalent telephone values |
| Web WhatsApp malformed canonical text or 16 digits | Generates a link anyway |

The 13 current web phone unit tests pass despite these gaps. Add regressions; do not interpret this baseline as
completion. Test fixtures must be synthetic/metadata examples and must never be dialed, messaged or uploaded.

## 4. Desired experience

Use one consistent iOS field and one web counterpart, adapted to each existing surface:

- A compact, accessible country/code control and one national-number input. For an ordinary BR cellphone, selected
  `+55` plus `(11) 91234-5678`; for an ordinary fixed line, `(11) 3123-4567`. No mandatory third DDD field.
- Format progressively for the selected phone country. Do not hard-code the Brazilian mask globally. An incomplete
  number remains editable and is not declared invalid after every keypress.
- Country selection is independent of business country, language, currency and time zone. Business country may
  suggest the initial telephone country; it must not override a country the person chose or a stored number.
- Offer foreign telephone countries consistently in app and web, using maintained metadata. Do not expose more
  choices while continuing to normalize them by blind concatenation. Keep an unambiguous international-entry path.
- Pasting an explicit international number synchronizes the selector only when justified. Shared codes such as
  +1 do not uniquely identify US; preserve a compatible explicit country. Handle incomplete prefixes without flicker,
  digit loss, a false US assignment or a doubled country code. Changing the country must never silently discard digits.
- Country names are localized, searchable using a native presentation when a long list requires it, and include
  the calling code. Flags may decorate; they cannot be the only identification. Avoid repeating a 200-item menu on
  every screen. Prefer an existing/native picker or searchable sheet over a custom navigation system.
- Keep the required confirmation independent. It uses the same phone country unless its text explicitly supplies
  another code. Compare canonical successful results. Never auto-mirror the first input into confirmation while
  typing. Keep current edit-prefill behavior where appropriate, including unchanged historical numbers.
- Use a concise country-specific example/hint, with DDD guidance where useful. Labels stay visible. A placeholder
  must not be the only instruction, and an example must not be inserted as actual data.
- On validation failure retain the input, show one useful local error and focus/reveal the first failing field.
  Distinguish incomplete/too long, unrecognized code, unsupported text/extension and confirmation mismatch where it
  helps. Avoid conflicting simultaneous errors and error messages that quote the whole phone number.
- Preserve optional WhatsApp, optional contacts in legacy/import/edit cases and required phone/confirmation for
  new manual clients under D62-2. Do not accidentally make a field required or optional while unifying components.
- Use existing tokens, field heights, borders and focus treatment. At large text sizes stack country/input if needed;
  keep 44pt touch targets and primary actions reachable with the keyboard. Avoid truncating countries or long numbers.
- Support VoiceOver, hardware keyboard, autofill, zoom/Dynamic Type, light/dark, Increase Contrast, Reduce Motion and
  Arabic RTL. The telephone value/prefix stays LTR without reversing the surrounding interface. No per-keystroke alerts.

## 5. Telephone engine, metadata and editing contract

Implement one owner for each rule. Separate phone-country data, input editing, parsing, semantic validation,
canonical storage and display. Model raw/displayed text, selection, selected country, canonical result and validation
state deliberately; do not keep duplicated mutable truth in a View and ViewModel.

Evaluate a maintained local libphonenumber-based implementation or generated metadata solution. Choose and implement
the smallest maintainable option that actually covers all offered countries. Do not rebuild worldwide prefix rules
with ad hoc regexes or hand-maintained length tables. Check maintenance, license, Swift 6 concurrency, supported
types, strict parsing, metadata completeness, version alignment and actual app/web size. Record the choice briefly.

Any external library is wrapped according to repository architecture. Views and VMs never import the SDK. Keep pure
domain data/rules without IO, resource wrappers behind protocols, injectable tests and shared services in their proper
scope. Prefer native SwiftUI selection/editing APIs; use a documented UIViewRepresentable only for a demonstrated gap.

Required rules:

1. Canonical telephone storage is an ASCII string with `+` and an assigned calling code, retaining significant
   national zeros and enforcing the 15-digit maximum. Never use an integer. Current 8-digit minimum is an app/API
   restriction, not a universal E.164 minimum. Validate legitimate shorter fixed-line examples from maintained
   metadata; make any necessary minimum-length contract change across all layers/generators/links/tests together.
   Do not accept emergency/service short codes as ordinary personal contacts.
2. Recognize national/trunk prefixes and formatting through country metadata, including US/CA leading 1, Italian
   significant zero and Argentine local mobile 15/international 9. Do not guess missing area codes, add Brazil's ninth
   digit, strip every leading zero or infer that an ambiguous fixed line is a mobile number.
3. Keep parsing strict to the complete input. Normalize the supported alternate digit scripts and a fullwidth plus
   before prefix interpretation. Handle safe copied whitespace/isolates explicitly. Reject unsupported text, repeated
   plus signs, arbitrary URLs, multiple phones and post-dial instructions instead of filtering all nondigits. Avoid a
   library's permissive sentence extraction or automatic vanity-letter conversion bypassing this policy.
4. Support a plain globally qualified `tel:+...` paste only through deliberate URI handling. Reject extension or
   other URI parameters unless explicitly supported; do not concatenate them. Keep this simple: extensions are
   refused with an actionable hint, with input/row preserved. Do not build an extension-management feature.
5. Make the international-prefix policy explicit. Existing `00` inputs have tests and compatibility value, but `00`
   is not a universal IDD prefix. Handle region-specific IDD/carrier forms only when metadata unambiguously supports
   them; otherwise ask for `+country` locally. No blanket removal of `00`, `011`, country-like leading digits or
   Brazilian carrier codes that might alter the destination.
6. Recognize valid contact types supported by the product, including ordinary fixed lines. Metadata's possible,
   valid and type classifications are not proof of ownership, reachability or WhatsApp registration. Do not require
   mobile-only metadata for every field. Specify a small, tested policy for unsupported special/non-geographic
   numbers; it must not silently reinterpret them as a geographic country.
7. Preserve cursor/selection by logical digit positions through inserts, backspace/delete at separators, replacement,
   middle edits, paste, clear, undo/redo, hardware keyboard, composition and autofill. No jumping to the end or
   backspace trap. Never truncate extra digits just to fit a pattern. Bound excessive pasted input with a clear error,
   not a silent cut or a long main-thread parse. Country changes and metadata loading must not restore stale text.
8. Use one canonical comparison contract across app/web/server with shared fixtures and pinned compatible metadata.
   Do not share parsing semantics by copying a regex into every consumer. Describe metadata updates and compatibility
   checks; pin versions/snapshots and retain attribution/license. Generated files are changed through their generator.
9. Keep phone data local during formatting. No external API, CDN phone lookup, analytics or contact permission is
   needed for a mask. Self-host lazy metadata/code if helpful, preserve CSP and fail with an editable recoverable state
   if it cannot load. Measure initial AND phone-screen transferred bytes/interaction latency; do not hide an excessive
   payload behind lazy loading just to satisfy the initial 80KB gzip web budget.

## 6. International coverage

All 24 configured business countries are in scope. Use maintained national examples for mobile and fixed lines,
plus invalid/incomplete boundaries where applicable. These notes identify risks, not complete hand-coded validators:

| Country | Focus |
|---|---|
| BR | DDD, ordinary 10-digit fixed/11-digit mobile, ninth digit, trunk/carrier ambiguity |
| PT | Ordinary 9-digit contact formats; no invented trunk zero |
| ES | Fixed/mobile formats and prefixes, not length alone |
| MX | Current national format; do not revive historical prefixes blindly |
| US | NANP area/exchange rules and national leading 1 |
| AR | Local 0/15 and international +54 9; distinguish fixed/mobile |
| CO | Current ordinary dialing patterns; investigate metadata's special 8-digit category before removing it |
| CL | Current mobile/fixed patterns and international country code |
| PE | Eight-digit fixed versus nine-digit mobile and national prefix |
| IT | Significant zero and variable-length fixed lines |
| FR | National trunk zero versus international display |
| DE | Variable area/subscriber lengths and country/area ambiguity |
| AT | Variable fixed/mobile lengths, including legitimate short fixed lines |
| CH | National trunk zero and local grouping |
| GB | Fixed/mobile differences, national zero and shared +44 territories |
| IE | Variable fixed-line lengths, national zero and mobile format |
| AU | National zero, fixed/mobile format, reject emergency short codes as contacts |
| NZ | Variable mobile lengths and national zero |
| ZA | Ordinary fixed/mobile examples; do not indiscriminately accept specialty short lengths |
| IN | National/international parsing and native digit input |
| TR | National zero and grouping |
| ID | Variable fixed/mobile lengths and country/area ambiguity |
| SA | National zero, ordinary patterns and RTL context |
| AE | Fixed/mobile length differences, national zero and RTL context |

Also test Canada, Japan, Finland and Netherlands as countries outside business presets; shared calling-code cases
such as +1, +7 and +44; and every offered country's country-code data for consistency. Region/language fallbacks
must not fabricate a telephone country or change a stored number. Unknown code/country state must be recoverable.

Use metadata examples/official references rather than inventing strings of nines as validity tests. A wider range
in metadata does not make every sequence of that length valid. Keep all semantic-validation expectations tied to
the pinned snapshot so updates are reviewable.

## 7. Apply end to end without changing authorization or historical data

Cover setup including resumed drafts, WhatsApp settings, client create/edit/confirmation, import previews/errors,
booking details, waitlist, missing attending contact, data requests, summaries and other discovered active phone
surfaces. Preserve clear/remove/save/cancel/restore behavior. Keep the hidden sign-in path hidden.

- Format national values when a separate country control is present; format standalone contacts internationally.
  Keep copy/export destinations unambiguous and phone values LTR. D138 keeps phone out of the record hero; it stays
  in Information > Contact and the existing accessibility hints. Do not reintroduce a removed phone line.
- Harden PhoneLauncher, MessageLinks and web whatsAppUrl: an already stored canonical string is validated, not
  repaired by stripping arbitrary characters. Invalid values do not produce call/message links. Preserve URL
  escaping and manual-send behavior. Formatting changes must never alter the actual link destination.
- Align new-input validation and backend invariants. The server independently validates canonical requests; it
  does not trust a successful mask or client boolean. Do not normalize arbitrary malformed request text server-side
  into a different number. Keep old stored data readable and unrelated operations functional.
- Preserve client UUIDs, record links, server phone hashes, duplicate policy, registration limits, no-show marks,
  stopped-booking flags, deletion scopes and outbound retries. Presentation-only changes cause no phone write,
  duplicate registration, metadata migration, republishing loop or transfer of another phone's state.
- Preserve unchanged historical numbers while editing another property, even if current metadata is stricter.
  Do not auto-repair old data, merge clients or reindex production hashes. A real telephone change follows existing
  old/new-number business rules. Ambiguous history/import data stays visible for explicit correction.
- Audit comparisons separately from search. Partial-digit search is useful; suffix matches are never a basis to
  merge clients, authorize access or attach clinical answers. Preserve D82, phoneUnproven, likely-match confirmation,
  server-bound booking IDs and individual form-link ownership. Two people may share a phone; do not broaden trust.
- The web's proofTarget currently includes raw country/text. Formatting-only changes should not unnecessarily
  invalidate existing proof state; a genuinely different destination or e-mail must still invalidate the relevant
  client state. Preserve server proof scopes, one-use codes, trusted-device rules and idempotent retry behavior.
  E-mail confirmation never becomes proof that an arbitrary phone belongs to the sender.
- Invalidate/rebuild cached sealed data-request payloads when their actual phone/country changes; do not reuse an
  envelope containing a previous destination. Keep retry safety and sealed clinical data intact.
- On submit reject incomplete/invalid state consistently; do not let an earlier valid canonical value survive as
  the payload after the person has changed the visible input. Handle async formatting/loading races and double taps.

## 8. Localization, privacy and other numeric inputs

Every changed visible string needs the repository's bellohub-copywriter review and bellohub-translator native pass.
English master first; adapt all 14 localizations: en, en-GB, pt-BR, pt-PT, es-MX, es-419, es, it, fr, de, tr, id, hi, ar.
Use existing derive scripts for en-GB/es-419. No literal UI prose in views or a translated error that suggests SMS.

Follow D124: Arabic uses Western digits by default; preserve an explicitly chosen iOS numbering system. Continue
accepting Arabic-Indic, Persian, Devanagari and fullwidth input where supported, while canonical data remains ASCII.
Apply telephone-only symbol rules in the phone layer rather than changing price/OTP parsing globally.

No PII in logs, test artifacts, analytics or error reports. No clinical content leaves the vault/sealed mailbox.
Use synthetic fixtures and emulators/mock providers only. A country picker does not request Contacts/location access.

Make a bounded inventory of other number-like inputs: OTP, prices, service durations, quantities, birthday/year,
credential year, treatment/custom-form numeric answers and form points. Retain each domain's precision, signs, units,
range, leading zeros and locale. Do not turn them into telephone masks. Fix an observed directly related defect with
tests; document broader unrelated proposals without expanding this task into a redesign of every numeric field.

## 9. Tests and acceptance

Write regressions alongside each vertical slice. Use shared cross-stack telephone fixtures with explicit expected
canonical results/failures, region, purpose and metadata version. Cover all 24 markets and foreign-country cases.
Where a test protects identity transformation rather than numbering-plan validity, label that distinction.

At minimum prove:

- Ordinary BR mobile/fixed input and international paste work; confirmation accepts equivalent national/international
  forms and normalized digit scripts, rejects a different number, and stays independent while typing.
- Fullwidth plus, safe isolates and supported plain tel URI never change a French number into a Brazilian one.
  Unknown letters, ramal/ext/x markers, URI parameters, commas/pauses, multiple numbers and malformed plus sequences
  never become another destination. Unsupported cases keep an actionable editable error.
- US and CA leading 1; Argentine fixed and local/international mobile; Italian significant zero; Peruvian fixed/mobile;
  short and variable European fixed numbers; Japanese national zero; invalid/unassigned calling codes and length bounds.
- National, explicit international and supported IDD inputs resolve identically where justified; no inferred missing
  DDD/ninth digit. A selected compatible shared-code country is retained. Non-geographic input is handled explicitly.
- Link builders reject malformed stored values, zero-leading/unassigned codes and too-long values without silently
  cleaning them. Canonical valid historical values do not require a live ownership/WhatsApp check to build a link.
- Real editing: middle insert/delete, separators, selection replacement, delete all, country change, paste, autofill,
  undo/redo and composition. Confirm field, browser back/refresh and resumed onboarding drafts preserve correct state.
- Old-contact unrelated edits stay possible; formatting-only edits create no write or registration; true number changes
  preserve stop/deletion/no-show rules. Imports keep invalid rows visible, preserve order and duplicate behavior, and
  never append extensions or silently reinterpret spreadsheet scientific notation/leading-zero loss.
- No authorization regression: phone hint remains unproven, no new record auto-filing/merging or public client
  enumeration. Proof/cached-envelope/idempotency logic works after phone/country changes and harmless formatting.
- Accessible labels/errors/focus in English, pt-BR and Arabic; long country names; narrow iPhone/mobile browser;
  Dynamic Type/zoom; light/dark, Increase Contrast and keyboard-obscured controls. Exercise WebKit and Chromium.
- No SMS, WhatsApp Business, external phone lookup, third-party runtime script or new verification network request.
  Existing e-mail flow and manual WhatsApp links remain functional with mocks. Nonphone numeric tests still pass.
- Metadata load failure and out-of-order work do not submit stale canonical data or erase the editable number.
  Input size and parsing/formatting performance remain bounded; measured bundle budgets are respected.

Use repository wrappers and the current package engines/scripts, not guessed commands. During development use
focused suites, `scripts/test.sh fast`, targeted UI cases and `scripts/test-web.sh quick` as appropriate. At delivery
run relevant build/Full tests, `scripts/test-web.sh full`, affected Firebase checks through `scripts/test-firebase.sh`
with demo emulators, localization/privacy/contrast/contract generators and project/warning checks. Follow the repo's
Audit-plan rule for a completed wave. One xcodebuild at a time; don't kill another session or bypass wrapper locks.
Do not claim a check passed if it was skipped, failed or never ran; describe concrete environmental blockers.

## 10. Execution order and final delivery

1. Reconcile current code and create the coverage checklist, briefly document metadata/compatibility decisions.
2. Add failing identity/normalization/link regressions; implement the shared strict parsing/canonical contract.
3. Implement safe as-you-type editing and accessible country controls; migrate active iOS and web surfaces.
4. Integrate confirmation, imports, display/links, historical compatibility, state machine and backend boundaries.
5. Complete localization reviews, tests, visual/interaction checks, performance measurements and documentation.
6. Update DESIGN.md, relevant contract/localization docs and PROGRESS.md with actual outcomes. Deliver the complete
   implementation; do not stop after the BR mask or ask for approval of routine reversible decisions already in scope.

The final report must list surfaces covered, country/fixture coverage, files changed, the metadata choice/version,
measured bundle effects, tests actually run and any remaining blockers. Include a short owner test route: set +55
and type a DDD/mobile, paste a foreign number, confirm it in another format, edit a saved contact, import an extension
case, and complete a web booking using the existing e-mail flow. Explain what happens without requiring SMS or Meta.
Do not claim worldwide carrier reachability or real-device accessibility testing you did not perform.

Primary implementation references, to consult and pin as needed:

- https://github.com/google/libphonenumber
- https://github.com/google/libphonenumber/blob/master/FAQ.md
- https://github.com/google/libphonenumber/blob/master/resources/PhoneNumberMetadata.xml
- https://github.com/catamphetamine/libphonenumber-js (author documentation; check metadata and strict parsing options)
- https://www.itu.int/rec/T-REC-E.164/
- https://www.rfc-editor.org/rfc/rfc3966.html

Choose routine implementation details autonomously within these constraints, keep working until all checklist items
are implemented and checked, and preserve the simple owner-approved channels throughout.
