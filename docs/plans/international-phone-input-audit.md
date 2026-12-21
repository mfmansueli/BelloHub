# International phone and numeric entry audit

30 November 2026. Local checkout `layout-tweaks`, `b002d104`. Scope: inspect input, normalization, storage,
confirmation and presentation across the professional app, client web app, imports and server contracts. Selected
edge cases were executed against the actual TypeScript helper. This is not a real-device caret/accessibility audit
and no production code or stored phone numbers were changed.

Re-review: checked current sources again at `18a5e302` and executed additional TypeScript edge cases. The original
metadata comparison below remains the inspected snapshot, not an installed dependency. The owner reaffirmed the
scope in this conversation: **no SMS verification, no WhatsApp Business/Cloud API or paid verification service**.
Keep existing e-mail verification and manual WhatsApp links. Do not activate the dormant phone-auth branch.

## Answer

The app has phone display patterns and normalization, but not live as-you-type phone masking. A country-code picker
does not itself apply a mask. SwiftUI phone keyboards and HTML type=tel improve entry, not validation.

Brazil's ordinary mobile example should be presented as a selected +55 with a national input such as
`(11) 91234-5678`, stored as `+5511912345678`. A normal fixed-line contact such as `(11) 3123-4567` must not be
rejected merely because it has ten national digits. Phone purpose matters: a general contact, SMS sign-in and a
declared WhatsApp contact are not the same capability. Syntax cannot prove reachability, ownership or WhatsApp.

## Current inventory

| Surface | Input behavior today | Main implication |
|---|---|---|
| Dormant phone sign-in | CallingCodeMenu plus independent TextField, phonePad, telephone autofill; submit normalization | FirebaseAuthProvider.supportsPhoneSignIn is false; keep it hidden, do not enable SMS as part of this work |
| Setup > WhatsApp for clients | Shared PhoneNumberField with code picker; raw bound text | No progressive formatting; pasted international prefix overrides selected region in the normalizer without synchronizing picker |
| Booking settings > WhatsApp | ClientWhatsAppView uses a generic BelloTextField; existing value shown internationally | Not the same picker-based experience used in setup, despite the shared component's documentation |
| New/edit client | Two generic phone fields: phone and confirmation; no independent phone-country selector | National input defaults to professional's business region; foreign clients need an explicit international prefix |
| Booking website | Shared PhoneField with over 200 country choices, type=tel, tel-national autofill, dir=ltr | Digit script converted to ASCII while typing; no mask; selector is broader than iOS business presets |
| Waitlist, attending-contact edits and data requests | Shared web phone component in main field; confirmation can be a plain tel input | Reuse exists, but confirmation and canonicalization are not unified |
| Contacts/spreadsheet imports | ImportPhoneRules prefers mobile-labelled valid entry, else first valid; shared normalizer | Same validation weaknesses; extension/CSV ambiguity matters and can affect duplicate detection |
| Read-only contact display | PhoneFormatter uses patterns; several screens show raw E.164 instead | Inconsistent presentation; no need to change stored value to improve it |
| Backend | E164 schema checks `+`, first digit 1–9, eight-to-fifteen total digits | Current product wire-format check, not country/type/reachability validation; its minimum is not a universal E.164 rule |
| Outbound links | PhoneLauncher, MessageLinks and web whatsAppUrl filter digits with different bounds | A malformed stored value can become a plausible destination; web WhatsApp has no maximum-length check |

Evidence files:

- `Screens/Shared/Fields/{PhoneNumberField,CallingCodeMenu}.swift`.
- `Screens/SignIn/SignInView.swift`, `SignInViewModel.swift` and SignInRules.
- `Screens/Onboarding/Steps/AboutStepView.swift`, `OnboardingViewModel.swift`.
- `Screens/BookingSettings/ClientWhatsApp/{ClientWhatsAppView,ClientWhatsAppViewModel}.swift`.
- `Screens/Clients/Form/ClientFormFields.swift`, `Screens/Clients/Support/ClientFormRules.swift`.
- `Models/Locale/{PhoneNormalizer,PhoneFormatter,DigitNormalizer,RegionPreset,RegionCatalog}.swift`.
- `Models/Import/ImportPhoneRules.swift`, import mapper and duplicate/contact consumers.
- `web/src/components/Field.tsx`, `web/src/lib/{phone,digits}.ts`, booking YouStep, manage ManagePage and MyDataPage.
- `firebase/functions/src/contracts/common.ts`, public createBooking/findBookings and phone-verification adapter.

## Existing strengths to retain

- Canonical storage is an ASCII E.164 string, not an integer or formatted display string; leading zero semantics
  are preserved where specified, including Italy's significant fixed-line zero.
- BR ten/eleven-digit lengths and display patterns are already represented. Country code is not part of the national
  digit count. User input can include punctuation and an explicit international plus prefix.
- Arabic-Indic, Extended Arabic-Indic, Devanagari and fullwidth digits have normalization support.
- Core iOS/web logic and region data are already largely shared or mirrored; there are unit tests and generated web
  region tables. Do not fork another regex inside each view.
- Client edits preserve an untouched stored number rather than forcing a metadata migration while editing another
  field. Imports keep invalid rows visible rather than silently deleting them. Keep those data-preservation behaviors.
- E.164 is used for duplicate matching and messaging links; display changes must not break those identities.

Here "identity" means the canonical telephone value, **not the identity of a person**. D82 still applies: a typed
phone is a hint, never permission to disclose or auto-file another person's record. The web verifies e-mail (D46),
not telephone ownership; a new e-mail code also does not by itself prove a relationship to an existing phone.

## Confirmed gaps and priorities

### P0: don't change a phone's identity while cleaning it

Both helpers filter out all nondigits, not just expected separators. An extension can be appended to the main
number; a structurally plausible but wrong number is then accepted. Extensions need their own policy and data
representation, or an actionable refusal. Do not silently include them in WhatsApp/SMS destinations.

International validation currently accepts a leading zero and unknown country-code strings when they happen to
meet the generic length bound. The server rejects the zero-leading case, so client success can become API failure.
Align canonical wire invariants, then use maintained country metadata for semantic checks. Do not confuse an
unknown country with a valid unverified number or an existing legacy contact with new invalid input.

The re-review also reproduced three international-to-national misinterpretations in BR: a fullwidth plus,
directional isolates around a copied number, and an entire `tel:` URI. All three can turn a French destination
into a Brazilian one. Normalize explicitly supported presentation characters before interpreting the prefix;
parse a supported URI deliberately or reject it. Do not scan arbitrary text for digits. Detect extension/post-dial
markers, multiple numbers and unknown letters before a permissive library can extract/convert them.

### P1: unify phone identity and confirmation

ClientFormRules compares strings after `.filter(\.isNumber)`; YouStep/ManagePage compare digit-only strings.
`+5511912345678` and `11912345678` normalize to the same contact in BR but fail this confirmation comparison.
Swift's filter also does not equate ASCII digits and their Arabic/Devanagari forms. Compare two successfully
normalized values with the same explicitly selected phone country, not raw strings or punctuation-stripped strings.
Keep confirmation optionality/requiredness governed by the existing product rule; improve its meaning first.
Do not autofill the second field from the first during editing: that would defeat the approved confirmation step.
An untouched legacy number needs a deliberate equality path so stricter parsing cannot block an unrelated edit.

### P1: separate phone country, business region and interface language

These are different axes. A Brazilian professional can have a foreign client, a foreign telephone or an English
interface. New-client input currently assumes the business region unless + is present. Add a phone-country choice
to that context and unify sign-in/setup/settings/client editors using one purpose-aware component. Do not change
business region, time zone, currency or language when a phone is pasted.

The web offers all countries; the iOS picker uses the 24 business presets. A telephone country list should not be
limited merely because the professional app has fewer storefront presets. Respect separate SMS verification country
allowlists and provider availability in dormant code; do not activate SMS, which the owner excluded.

Pasting +country should update the phone display/selector when unambiguous. A shared calling code (e.g. NANP +1) is
not enough to assert one country; preserve an explicit compatible selection rather than always forcing US.

### P1: maintained numbering metadata, not one length table as validation

PhoneNormalizer checks national length and a simple trunk prefix; it does not validate area-code/subscriber patterns
or distinguish number types. It rejects some valid variable-length fixed numbers and can accept invented prefixes.
The “all nines” preset tests only verify internal table consistency; they do not prove actual numbering-plan validity.

Examples requiring metadata-aware handling: national leading 1 in US; Argentina's local mobile 15/international 9;
Peruvian eight-digit fixed versus nine-digit mobile; Italy's significant zero and variable fixed-line lengths;
German/Austrian/Irish/Indonesian variable area/subscriber lengths. Do not guess missing area codes, add Brazil's 9
to arbitrary contacts, or convert an Argentine fixed number to mobile without evidence.

Existing 00 handling is a product convenience, not a complete international dialing parser. 00 is not the universal
IDD prefix; Brazil may also include a carrier code. Preserve explicitly supported legacy inputs through a deliberate
compatibility policy rather than suddenly changing tests or treating every 00/011 sequence the same worldwide.

### P1: smart live formatting and editing

Use metadata-based as-you-type formatting, not a rigid `(##) #####-####` mask applied to every country. In BR choose
the appropriate ordinary fixed/mobile pattern as input develops, without adding/dropping digits or permanently
classifying an incomplete number. For unknown/special inputs, keep the input editable and surface a precise issue.

Keep raw editing state, displayed text, selected phone country, canonical parsed value and validation state distinct.
Track cursor/selection by logical digit positions; support middle insertion/deletion, selection replacement, paste,
autofill, undo, keyboard composition and an emptied field. Avoid a naive onChange formatter that jumps to the end or
makes separator deletion impossible. Never truncate extra digits just to fit a mask; explain the issue.

Show a region-specific example and a short area-code hint where useful. Incomplete input should not immediately
announce errors on every keystroke. Validate at appropriate blur/submit points; preserve what the user typed for
correction. iOS phone input should be explicitly evaluated in RTL; web already declares dir=ltr. Preserve the user's
digit-display preference while canonical storage stays ASCII. Ensure the country and field are separately accessible.

### P2: consistent display and historical compatibility

PhoneFormatter operates on whole normalized values, not partial typing. It uses a pattern keyed by digit length,
which cannot fully model variable area codes. AT 9/12, NZ 10 and ID 9 have allowed lengths but no display pattern,
so they fall back to groups of three. No configured pattern had a mismatched number of placeholders in this audit.

Use national formatting where a separate country code is visible; use international formatting for standalone
contacts and cross-country contexts. Keep copy/call/WhatsApp/export semantics deliberate, with canonical destinations.
Do not silently rewrite old numbers, merge distinct clients, remove “invalid” historical contacts or reassign records
after a metadata update. Report conflicts and require explicit correction where the actual identity is ambiguous.

## Executed reproduction cases

Executed with the actual `web/src/lib/phone.ts` through the installed local tsx runner. No network request, message
or client write was generated by these cases. Swift helper behavior is mirrored in source but these are not claimed
as newly executed Swift unit results.

| Country/input | Current result | Meaning |
|---|---|---|
| BR `11912345678` | `+5511912345678` | Supported usual national mobile input |
| BR `1131234567` | `+551131234567` | Supported usual fixed-line input |
| BR `+55 (11) 91234-5678` | `+5511912345678` | Correct international normalization |
| BR `(11) 3123-4567 ramal 9` | `+5511312345679` | Extension silently changes main destination |
| BR `+0123456789` | accepted as `+0123456789` | Conflicts with backend E164 first-digit rule |
| US `1 (415) 555-2671` | tooLong | Common national prefix not supported by current table |
| AR `011 15 1234-5678` | tooLong | Local mobile format not converted |
| AR `+54 9 11 1234-5678` | `+5491112345678` | Explicit international mobile format supported |
| CO `1 234 5678` | `+5712345678` | Every eight-digit shape accepted by length; ordinary current dialing needs more context |
| IT `+39 02 12345678` | `+390212345678` | Significant zero correctly retained |
| BR `0055 11 91234-5678` | `+5511912345678` | Existing product convenience supported |
| Confirmation `+5511912345678` versus `11912345678` | normalized values equal, current raw-digit comparison false | False mismatch despite same phone identity |

## Cross-check of all 24 configured regions

Compared the app's nationalLengths against the fixedLine/mobile possibleLengths in Google's libphonenumber
PhoneNumberMetadata.xml fetched on 30 November 2026. These metadata ranges include specialty/legacy distinctions
and are not interchangeable with ordinary contact formats. A matching length set is not proof of correct validation;
a wider metadata set is not permission to accept every sequence of that length. E.164/API length policy still applies.

| Region | App lengths | Metadata fixed | Metadata mobile |
|---|---|---|---|
| BR | 10,11 | 10 | 10,11 |
| PT | 9 | 9 | 9 |
| ES | 9 | 9 | 9 |
| MX | 10 | 10 | 10 |
| US | 10 | 10 | 10 |
| AR | 10,11 | 10 | 10,11 |
| CO | 8,10 | 8,10 | 10 |
| CL | 9 | 9 | 9 |
| PE | 9 | 8 | 9 |
| IT | 9,10 | [6-12] | 9,10 |
| FR | 9 | 9 | 9 |
| DE | 10,11 | [5-15] | 10,11 |
| AT | 9,10,11,12 | [4-13] | [7-13] |
| CH | 9 | 9 | 9 |
| GB | 10 | 9,10 | 10 |
| IE | 9 | [7-10] | 9 |
| AU | 9 | 9 | 9 |
| NZ | 8,9,10 | 8 | [8-10] |
| ZA | 9 | 9 | [5-9] |
| IN | 10 | 10 | 10 |
| TR | 10 | 10 | 10 |
| ID | 9,10,11,12 | [7-11] | [9-12] |
| SA | 9 | 9 | 9 |
| AE | 8,9 | 8 | 9 |

Metadata SHA-256: `92ad96b290d62b0d391d49fc41f7c7b98d2bcb256f1ad4b555c5c32aef7c9e2d`. This fingerprint identifies the inspected snapshot, not an automatically installed app dependency.

Special caution: Colombia's regulator describes ordinary fixed/mobile dialing as ten digits. The consulted metadata
also retains an eight-digit fixed category. Investigate the exact patterns/type before removing all eight-digit
acceptance or assuming every eight-digit string is valid. Similarly, Brazilian metadata lists multiple mobile
lengths; an ordinary cellphone example is not a universal rule covering every telecom category.

## Other numeric fields are a different problem

Selected nonphone input paths were inspected for comparison, not every numeric field in the app:

- Sign-in has a dedicated six-digit code rule and oneTimeCode autofill; retain leading zeros and never apply a phone
  mask. Its codeChanged handler delegates to SignInRules, unlike raw phone entry.
- PriceInput already parses localized decimals/grouping using Decimal, rejects malformed/ambiguous syntax and
  supports normalized Arabic/Hindi digits. Money must not inherit telephone filtering or lose decimal precision.
- Form numeric answers use locale-aware parsing in web customForm.ts, allow negative values where its domain permits
  and reject nonfinite/invalid input; they are not phones and may have units/decimals.
- FormPointsField uses an integer binding and stepper clamped to the domain's 0…999 limit. Duration/count/date
  fields need their own semantic controls and ranges, not a global “numbers mask”.

## Recommended implementation sequence

1. Define a shared phone contract: country selection independent of business region, editable text/selection,
   parse result and canonical telephone value; purpose-specific presentation for contact and declared WhatsApp.
   Keep the dormant phone-auth branch hidden; no new SMS or WhatsApp Business capability.
2. Fix canonical first-digit invariants, extension ambiguity and confirmation comparison. Add cross-stack vectors
   for these reproduced cases before changing formatting. Preserve existing untouched stored contacts.
3. Evaluate maintained libphonenumber-style metadata locally. If a third-party SDK is chosen, wrap behind a protocol
   in Managers and pin/update versions; views and VMs never import it. Consider generated shared metadata versus
   full libraries and measure app/web size, startup, CSP and the existing web bundle budget. No external API or
   CDN lookup of client phone numbers is needed or justified.
4. Implement one accessible as-you-type iOS component and a web counterpart with identical logical vectors. Apply
   them to setup, booking WhatsApp settings, client create/edit/confirmation and all browser contact entry. Reuse in
   the dormant sign-in view only where needed for consistency, without enabling it or changing Apple sign-in.
5. Normalize imports through the same identity rules; retain invalid/conflicting rows and do not infer missing data.
   Harmonize display consumers and server canonical checks without changing existing IDs silently.
6. Add the supported-market plus foreign-country cases and real editing tasks: paste +number, changing country,
   shared calling codes, trunk zeros, fullwidth plus/digits, Arabic/Hindi, middle edit, backspace separator, autofill,
   metadata loading failure, fixed/VoIP contact, extension, old contact edit, duplicate conflict and API rejection.
7. Visual/interaction checks on iPhone, mobile Safari and in-app browsers, light/dark, text sizes and VoiceOver/RTL.
   Run appropriate unit/web/server/UI wrappers and update localization copy, DESIGN.md and data contracts.

Suggested BR experience: one selected country code and one national field with DDD; as the user types, progressively
display the ordinary local pattern. Do not split DDD into a mandatory third input or auto-insert a ninth digit.
The same experience adapts to other countries' actual plans. This is a proposed refinement, not implemented here.

## Primary sources and limitations

- [Google libphonenumber](https://github.com/google/libphonenumber): country/type-aware parsing, formatting,
  validation and AsYouTypeFormatter; a reference implementation, not a mandate to ship its complete metadata eagerly.
- [Its FAQ](https://github.com/google/libphonenumber/blob/master/FAQ.md): Italy's significant zero, variable-length
  parsing ambiguity, region-specific IDD, country-based display and inability to prove reachability without verification.
- [Numbering metadata](https://github.com/google/libphonenumber/blob/master/resources/PhoneNumberMetadata.xml):
  fixed/mobile length comparison above. See snapshot fingerprint in the table footer.
- [Anatel ninth-digit implementation](https://www.anatel.gov.br/Portal/verificaDocumentos/documento.asp?numeroPublicacao=344143):
  historical ordinary mobile expansion; not a current exhaustive validation specification for every Brazilian service.
- [Argentina government](https://www.cancilleria.gob.ar/es/iniciativas/paba/telecomunicaciones): local mobile 15 and
  international +54 9 convention.
- [Colombia CRC](https://www.crcom.gov.co/es/noticias/comunicado-prensa/entra-en-recta-final-etapa-coexistencia-para-implementar-definitivamente):
  ordinary fixed/mobile ten-digit unified dialing.
- [ANACOM numbering plan](https://anacom.pt/render.jsp?categoryId=423086): maintained Portuguese regulator reference.

No carrier database, WhatsApp account check, SMS purchase, real phone ownership verification or source-data migration
was performed. Historical/exotic telephone categories need intentional product scope; strict metadata validation can
still age and must have an update/compatibility policy. Do not advertise regex validity as “verified WhatsApp”.

## Re-review additions: omissions closed

### More executed cases

Executed against the actual TypeScript helpers; synthetic examples only, no requests or stored-data changes:

| Selected country/input | Current result | Required outcome |
|---|---|---|
| BR `＋33 6 12 34 56 78` | `+5533612345678` | Recognize the supported fullwidth plus, preserve `+33612345678` |
| BR `U+2066` + `+33 6 12 34 56 78` + `U+2069` | `+5533612345678` | Handle safe surrounding isolates without losing the explicit international prefix |
| BR `tel:+33-6-12-34-56-78` | `+5533612345678` | Parse the URI deliberately or refuse it; never invent a BR destination |
| BR `+55 abc 11 91234-5678` | accepted as `+5511912345678` | Refuse unsupported text; no silent digit extraction or vanity conversion |
| JP `090 1234 5678` | `+8109012345678` | Respect Japanese national-prefix metadata, although JP is not a business preset |
| CA `1 416 555 0123` | `+114165550123` | Handle national prefix 1; keep compatible explicit CA selection |
| BR `+1 416 555 0123` | `+14165550123` | Keep this international destination; do not assume +1 uniquely means US |
| BR `+999 12345678` | `+99912345678` | Reject an unassigned calling code rather than accepting generic length |
| web WhatsApp `+0123456789` | link generated | Refuse malformed canonical destination |
| web WhatsApp `+55abc11912345678` | digits extracted and link generated | Refuse malformed canonical destination |
| web WhatsApp `+` followed by sixteen `1` digits | link generated | Enforce the canonical maximum before building the link |

The existing web phone unit file passed: 1 file, 13 tests. This is baseline evidence, not proof the gaps are fixed.
No new iOS build, full UI audit or production deployment was performed for this re-review.

### Additional responsibilities for the implementation

- **Canonical output boundaries:** PhoneLauncher, MessageLinks, web whatsAppUrl, copy/export and publishing must
  consume a canonical value, not turn malformed stored text into another destination by filtering it. Stored strings
  are validated, not repaired, at link-building boundaries. Metadata changing must not disable every historical
  contact: distinguish canonical structural safety from new-input semantic validation.
- **Canonical comparisons versus search:** inspect ClientDuplicateRules, BookingImporter, MailboxClientMatcher,
  UnprovenBookings, OnlineBookingSwitch and ClientSearch. Search can intentionally match partial digits; matching,
  deduplication and record ownership cannot. Do not replace every digit-filter call indiscriminately.
- **Changing a destination:** preserve server phone hashes, contact scopes, no-show marks, stop flags, deletion
  requests and the outbound queue. A formatting-only change must cause no phone mutation or new registration. A
  genuine edit follows the existing old/new-number business rules; it does not transfer a person's marks or answers.
- **Proof and cached state:** web booking proofTarget currently contains raw country/input. Autoformatting must not
  invalidate a proof just because punctuation changed. A real destination/e-mail change must keep the existing
  invalidation boundary. Keep authorization server-side; never promote an e-mail proof to phone ownership. Rebuild
  any cached sealed data-request envelope when its phone/country changes, and preserve idempotent retry behavior.
- **Length policy:** ITU E.164 gives a 15-digit maximum; the code's eight-digit minimum is a product restriction,
  not a worldwide minimum. Compare maintained valid fixed/mobile examples, including short European fixed lines,
  against every consumer and schema. If supporting them needs a coordinated contract update, implement and test the
  bounded change across app/web/server/generators; do not just weaken a regex or accept short codes.
- **International defaults and special cases:** incomplete +country text, shared calling codes (+1, +7, +44),
  foreign customers, stale persisted country codes, significant zeros, no local area code, IDD/carrier prefixes,
  non-geographic/special-service numbers and legacy numbering need explicit behavior. Support the offered countries
  with real metadata; do not label them supported while using calling-code-only concatenation.
- **Simple extension policy:** no extension feature is required. Refuse an extension/post-dial sequence with a short
  actionable explanation, retain the input, and keep an import row visible. Do not silently drop it or add a new
  mandatory field. Parse a plain globally qualified `tel:` URI only if safe; reject URI parameters unless deliberately
  supported. Do not enable generic text extraction from arbitrary URLs or sentences.
- **Current localization:** D124 uses Western digits in Arabic by default and preserves an explicitly chosen iOS
  number system. Accept the existing alternate digit scripts; keep canonical storage ASCII. Do not reintroduce
  automatic Arabic-Indic output or change DigitNormalizer globally to fix telephone-only punctuation.
- **Layout/editing:** one national field beside a compact country control, no mandatory third DDD field. Country
  name/code must be accessible without relying on a flag. Large text can stack the controls. Keep the primary action
  and errors reachable above the keyboard; test native selection, composition, undo, autofill, paste, refresh/back and
  lazy-metadata loading failure. No red error on every incomplete keystroke or per-keypress VoiceOver announcement.
- **Operational simplicity:** Apple sign-in remains; existing web e-mail codes remain; WhatsApp remains a manual
  link. No SMS, Meta/WhatsApp Business, reachability lookup, OTP vendor or external phone-validation API is added.
- **Other numbers:** add a bounded inventory of number-like fields (prices, OTP, years, birthdays, durations,
  quantities, form answers and points). Preserve their separate units/precision/leading-zero/domain rules. Fix a
  demonstrable regression in scope, not every number by telephone normalization. Clinical numeric answers stay sealed.

Additional references: [ITU-T E.164](https://www.itu.int/rec/T-REC-E.164/),
[RFC 3966](https://www.rfc-editor.org/rfc/rfc3966.html) for explicit `tel:` syntax, and the
[libphonenumber-js author documentation](https://github.com/catamphetamine/libphonenumber-js) for strict whole-input
parsing and the different capabilities of metadata bundles. Choosing a library does not automatically supply the
product's safe editing, extension or authorization policy.
