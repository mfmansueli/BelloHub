# International telephone entry: the plan

Ordered by the owner on 2026-12-03 (prompt: `docs/plans/international-phone-input-Claude-Code-prompt.md`, kept in the owner's
checkout). Maps: `map-ios.md`, `map-web-server.md`. Engine study: `engine.md`. Nothing here is deployed or published.

## 1. Decisions

| # | Decision | Why |
|---|---|---|
| A | One engine for iPhone, web and server tests: libphonenumber-js 1.13.17 with Google metadata 9.0.44, plus our strict layer in the same file. The iPhone runs it in Apple's JavaScriptCore, in one Manager behind a protocol. | The only option where the three answer the same. PhoneNumberKit read +999… as a Brazilian number and does not compile in Swift 6 mode; an own engine would have to be kept equal twice. |
| B | New input must be **valid** for its country. Stored numbers and links need only the right **shape** (plus, assigned code, 7 to 15 digits). | An update of the metadata never disables an old contact. |
| C | Floor from 8 to 7 digits, everywhere in the same change (server schemas, Swift copy, web, links). The ten 6-digit Austrian patterns stay refused. | Valid AT, DE and LU fixed lines have 7 digits. Needs the server deployed before an app that accepts 7 is released. |
| D | The server checks shape and assigned code, not numbering plans, and only for **new public input** (booking, waitlist, filling a missing phone). Owner functions keep today's rule. | Old clients must still be deleted, stopped and marked. App, web and server update at different times. |
| E | 00 and 011 are read by the country's own international prefix; 00 is also read as + (today's habit) unless the two readings give two valid numbers: then it asks for +country. | 345 of 599,025 checks changed the number without this. |
| F | Accepted: fixed, mobile, VoIP, personal. Refused with a reason: premium, toll-free, shared cost, pager, company, voicemail, non-geographic codes, emergency and short codes. South African mobile needs 9 digits. | The contacts of clients and of her business. |
| G | A shared code keeps the country she chose (+1, +7, +44, +39, +61, +358, +212). | The code alone does not name the country. |
| H | One country control per form; the confirmation uses it unless its text starts with +. | Decided in the prompt. |
| I | Country list: a searchable sheet (iPhone: the app's choice list; web: the existing dialog sheet), all metadata countries, the suggested one first. | No 200-row menu on each screen. |
| J | iPhone text view: try SwiftUI `TextField(text:selection:)` against a fixed list; a small UITextField wrapper only for the items it fails, named in the file. | CLAUDE.md section 1. |
| K | Web: engine + data of the 24 markets (with every country that shares their codes) in one lazy chunk; the rest of the world in a second one, loaded only when a foreign country appears. Limit set in check-size. | 52 KB at once is too much for a phone field; measured before and after. |
| L | No old number is rewritten. A number stored wrong before stays; a new booking can then make a second client, which she can merge. | Prompt section 7. |
| M | The booking draft keeps the canonical number; proofTarget uses it. The sealed request is cached under a key made of its real content. | Fixes the lost proof, the old number coming back and the double request. |

## 2. Interface (fixed before the slices start)

The engine file exposes, in JS, and `PhoneParsing` mirrors in Swift:

```
parse(text, country | null) -> { ok: true, e164, country, callingCode, kind, national, international }
                             | { ok: false, reason }
format(e164) -> { country, national, international } | null          // structure is enough; falls back to groups
typing(text, country | null) -> { text, country | null, isInternational }   // the mask; same digits in and out
edit(text, start, end, replacement, country) -> { text, caret, country }     // used by both fields
countries() -> [{ country, callingCode, example }]
example(country, 'mobile' | 'fixed') -> national text | null
isCanonical(text) -> Bool                                             // the structure check (no metadata beyond codes)
reasons: empty, incomplete, inputTooLong, unsupportedText, extension, multiplePlus, multipleNumbers, unknownCallingCode,
         tooShort, tooLong, invalidForCountry, notAContactType, nonGeographic, ambiguousPrefix, noCountry
```

`isCanonical` is also plain Swift and TypeScript with the generated list of assigned codes: links, Models and the server need no engine.

## 3. Slices (one writer per file)

| Slice | What | Files | Depends on |
|---|---|---|---|
| E1 | Engine: strict layer, typing, edit, data packs, generator, pinned XML, fixtures, sync script with --check, licenses | web/phone-engine/, generated copies, scripts/sync-phone-engine.sh, NOTICE | - |
| I1 | Swift models and the JavaScriptCore manager; PhoneNormalizer and PhoneFormatter become thin callers | Models/Phone, Managers/Phone, Models/Locale/Phone*, Managers/Locale/PhoneFormatter+Bundle | interface; E1 file |
| I2 | Links, comparisons, display, copy | map-ios section 7, S2 | I1 |
| I3 | Field, country sheet, error words owner | map-ios section 7, S3 | I1 |
| I4 | Imports | map-ios section 7, S4 | I1 |
| I5 | Client form | map-ios section 7, S5 | I3 |
| I6 | Setup, WhatsApp settings, hidden sign-in | map-ios section 7, S6 | I3 |
| W1 | Web wrapper, countries, links, check-size, lazy packs | map-web section 7, A without the engine | E1 |
| W2 | Web PhoneField, confirm field, country sheet, caret | map-web section 7, B | W1 |
| W3 | Web screens, draft, proof, sealed envelope, mock server, e2e | map-web section 7, C | W2 |
| S1 | Server NewPhone, floor 7, docs, tests | map-web section 7, D | E1 codes |
| copy | Copywriter (English first), then translator, 14 localizations | strings JSON, web catalogs | all keys listed by the slices |
| review | Someone who did not write it, against section 4; other number fields | - | all |

Order: E1 + I1 + S1 together (interface above) > I2, I3, W1/W2 > I4, I5, I6, W3 > copy and language > review > one fix batch > runs.
Three writers at a time, one worktree each, one xcodebuild on the Mac.

## 4. Every requirement of the prompt

| Id | Requirement | Slice | Proof | State |
|---|---|---|---|---|
| P1.1 | No SMS, no WhatsApp API, no paid lookup; no SDK, credential, flag or test SMS | all | grep + network test | open |
| P1.2 | Apple sign-in stays; phone sign-in stays hidden (may reuse the engine) | I6 | SignInViewModelTests, AppleSignInUITests | open |
| P1.3 | Web keeps the e-mail code; it proves the e-mail only | W3 | verify-fallback, booking e2e | open |
| P1.4 | WhatsApp stays a manual link, reviewed and sent by the person | I2, W3 | MessageLinksTests, whatsapp.spec | open |
| P1.5 | Required confirmation kept; no new step; no compulsory DDD or extension field | I3, I5, W2 | form tests | open |
| P1.6 | No deploy, data migration, publishing, provider or market change | all | final report | open |
| P2.1 | Coverage checklist of every producer and consumer | plan | map-ios.md, map-web-server.md | open |
| P2.2 | Search for other phone keyboards, tel inputs, digit filters, URL builders | review | grep list in the final report | open |
| P2.3 | Business region, currency and locale data stay apart from phone-country data | E1, I1 | RegionCatalogTests unchanged | open |
| P3.1 | BR "(11) 3123-4567 ramal 9" is refused, text kept | E1 (fixture ext), then every surface | shared fixtures in Swift, web, server | open |
| P3.2 | BR fullwidth +33 keeps the French number | E1 (fixture fwplus), then every surface | shared fixtures in Swift, web, server | open |
| P3.3 | BR +33 inside U+2066/2069 keeps the French number | E1 (fixture isolates), then every surface | shared fixtures in Swift, web, server | open |
| P3.4 | BR tel:+33-6-12-34-56-78 keeps the French number | E1 (fixture tel), then every surface | shared fixtures in Swift, web, server | open |
| P3.5 | +55 abc 11 91234-5678 is refused | E1 (fixture text), then every surface | shared fixtures in Swift, web, server | open |
| P3.6 | +0123456789 is refused in app, web and server | E1 (fixture zero), then every surface | shared fixtures in Swift, web, server | open |
| P3.7 | +999 12345678 is refused | E1 (fixture 999), then every surface | shared fixtures in Swift, web, server | open |
| P3.8 | US 1 (415) 555-2671 is accepted | E1 (fixture us1), then every surface | shared fixtures in Swift, web, server | open |
| P3.9 | AR 011 15 1234-5678 becomes +5491112345678 | E1 (fixture ar15), then every surface | shared fixtures in Swift, web, server | open |
| P3.10 | JP 090 1234 5678 becomes +819012345678 | E1 (fixture jp0), then every surface | shared fixtures in Swift, web, server | open |
| P3.11 | CA 1 416 555 0123 becomes +14165550123 | E1 (fixture ca1), then every surface | shared fixtures in Swift, web, server | open |
| P3.12 | Confirmation: +5511912345678 equals 11912345678 in BR | E1 (fixture confirm), then every surface | shared fixtures in Swift, web, server | open |
| P3.13 | Malformed or 16-digit stored text makes no WhatsApp link | E1 (fixture walink), then every surface | shared fixtures in Swift, web, server | open |
| P3.14 | Setup: changing the business country never rewrites or drops a typed number | I6 | OnboardingWhatsAppTests | open |
| P3.15 | Copy from the record gives plain text; pasted marks never change the number | I2, E1 | ClientInfo copy test, fixtures | open |
| P3.16 | Confirmation never passes for two different numbers with the same digits (+1… vs BR) | I5, W3 | ClientFormRulesTests, booking-machine.test | open |
| P3.17 | BR 0011912345678 never becomes a US number | E1 | fixture | open |
| P3.18 | WhatsApp settings opens empty, not with "+" | I6 | ClientWhatsAppViewModelTests | open |
| P4.1 | One field on iOS, one on web: compact accessible country + one national number; +55 (11) 91234-5678 and (11) 3123-4567 | I3, W2 | snapshots, e2e | open |
| P4.2 | Progressive format of the chosen country; incomplete number stays editable, no error per key | E1, I3, W2 | fixtures asYouType, UI tests | open |
| P4.3 | Phone country independent of business country, language, currency, zone; business country only suggests | I5, I6, W3 | tests | open |
| P4.4 | Same countries in app and web from metadata; clear way to type an international number | E1, I3, W2 | catalog test | open |
| P4.5 | Pasted +number syncs the selector only when sure; +1, +7, +44 keep a compatible choice; no flicker, digit loss or doubled code; country change keeps digits | E1, I3, W2 | editing fixtures | open |
| P4.6 | Country names localized, searchable, with the code; flag never alone; native searchable sheet, not 200 rows per screen | I3, W2 | PhoneCountrySheet tests | open |
| P4.7 | Confirmation independent: same country unless it has +; canonical compare; never mirrored; edit prefill kept; unchanged old numbers kept | I5, W3 | tests | open |
| P4.8 | Country example and DDD hint; label visible; example never inserted as data | I3, W2, copy | snapshots | open |
| P4.9 | On failure: text kept, one useful error, first bad field focused and revealed; kinds told apart; never quotes the number | I3, I5, I6, W2, W3 | UI tests | open |
| P4.10 | Optional and required rules unchanged (D62-2, optional WhatsApp, imports, legacy edits) | I5, I6 | existing tests | open |
| P4.11 | Tokens, heights, borders, focus; stacks at large text; 44 pt; primary action reachable with the keyboard; no truncated country or number | I3, W2 | snapshots, 320 px e2e | open |
| P4.12 | VoiceOver, hardware keyboard, autofill, zoom, light/dark, Increase Contrast, Reduce Motion, Arabic RTL with LTR number; no per-key announcement | I3, W2 | audit, e2e | open |
| P5.0 | One owner per rule; text, selection, country, canonical and state modelled apart; no double truth in View and VM | I1, I3, W2 | review | open |
| P5.0b | Engine choice measured: maintenance, license, Swift 6, strictness, completeness, sizes; recorded | plan | engine.md, D154 | open |
| P5.0c | Library wrapped: one Manager behind a protocol; Views and VMs import nothing | I1 | review | open |
| P5.1 | Canonical ASCII + assigned code, zeros kept, 15 max, never an integer; floor 7 in every layer together; emergency and short codes refused | E1, I1, I2, W1, S1 | fixtures, contracts.test | open |
| P5.2 | Trunk and national prefixes by metadata (US/CA 1, IT zero, AR 15/9); nothing guessed, no ninth digit added | E1 | fixtures | open |
| P5.3 | Whole-input strict: scripts, fullwidth plus, marks; refuse text, two pluses, URLs, two numbers, post-dial, vanity | E1 | fixtures | open |
| P5.4 | Plain tel:+ accepted; parameters and extensions refused with an actionable hint; row kept | E1, I4 | fixtures, import tests | open |
| P5.5 | IDD policy explicit: 00/011/carrier only when metadata is unambiguous; else ask for +country | E1 | fixtures, D155 | open |
| P5.6 | Fixed lines accepted; type is not proof; small tested policy for special and non-geographic numbers | E1 | fixtures | open |
| P5.7 | Caret and selection by digit: middle insert, separators, replace, paste, clear, undo/redo, hardware, composition, autofill; nothing cut; big paste bounded; late data never restores old text | I3, W2 | PhoneEditingTests, caret tests, UI tests | open |
| P5.8 | One comparison contract, shared fixtures, pinned metadata, update notes, license kept; generated files through the generator | E1 | sync script --check | open |
| P5.9 | All local: no API, CDN, analytics or contact permission; CSP kept; load failure recoverable; initial and phone-screen bytes and latency measured | W1, W2 | check-size, e2e | open |
| P6.1 | 24 markets: mobile and fixed examples, incomplete and invalid edges, risks of the table | E1 | fixtures | open |
| P6.2 | CA, JP, FI, NL; +1, +7, +44 shared; every offered country consistent | E1 | fixtures, catalog test | open |
| P6.3 | Unknown code or country is recoverable; region fallback never invents a phone country | E1, I3, W2 | tests | open |
| P6.4 | Examples from metadata, not strings of nines; expectations tied to the pinned version | E1 | fixtures | open |
| P7.1 | Every surface: setup with resumed draft, WhatsApp settings, client create/edit/confirm, import preview/errors, booking, waitlist, missing contact, data request, summaries; hidden sign-in stays hidden | I2-I6, W2, W3 | tests per surface | open |
| P7.2 | National display beside a country; international alone; copy/export unambiguous; LTR; D138 kept | I2, W3 | display tests | open |
| P7.3 | Links validate a stored canonical, never repair; no link for invalid; escaping kept; formatting never changes a destination | I2, W1 | link tests | open |
| P7.4 | Server validates canonical on its own; never turns bad text into another number; old data readable | S1 | contracts.test | open |
| P7.5 | IDs, links, hashes, duplicates, limits, no-show, stop, deletion, retries kept; format-only change writes nothing | I5, I6, W3, S1 | format-only tests | open |
| P7.6 | Unchanged old numbers survive an unrelated edit; no auto-repair, merge or reindex; ambiguous data stays visible | I5, I4 | tests | open |
| P7.7 | Compare apart from search; suffix never merges or authorizes; D82, phoneUnproven, likely match, booking ids, form links kept | I2 | MailboxClientMatcherTests, UnprovenBookingsTests | open |
| P7.8 | proofTarget canonical: format-only keeps the proof, real change drops it; server proofs, devices, idempotency kept; e-mail proof is never phone proof | W3 | booking-machine.test | open |
| P7.9 | Sealed data request rebuilt when phone or country really changes; format-only retry sends the same | W3 | sealAndSend.test, sealed.spec | open |
| P7.10 | Submit never sends an old valid value after the text changed; races and double taps handled; VerifyStep never blank | W3, I5, I6 | tests | open |
| P8.1 | Copywriter then translator; English first; 14 localizations; derive scripts; no literals; no SMS wording | copy | check-strings, i18n | open |
| P8.2 | D124 kept: Western digits by default, chosen system kept; alternate digits accepted; canonical ASCII; price and OTP parsing untouched | E1, I3 | DigitNormalizerTests, digits tests unchanged | open |
| P8.3 | No phone in logs, artifacts, analytics or errors; synthetic fixtures only; no contacts or location permission | all | check-privacy | open |
| P8.4 | Bounded inventory of other number fields; observed related defect fixed, rest listed | review | docs/plans/phone/other-numbers.md | open |
| P9.1 | Regressions with each slice; shared fixtures with region, purpose, version; identity tests marked apart from plan tests | E1 | fixtures | open |
| P9.2 | Imports: bad rows visible, order and duplicates kept, no joined extension, scientific notation and lost zero not reinterpreted | I4 | ImportPhoneRulesTests, SpreadsheetTests | open |
| P9.3 | Back/refresh in the browser, resumed setup draft, confirm field: right state | W3, I6 | tests | open |
| P9.4 | No authorization regression; no enumeration; stale proof or envelope impossible | W3, S1, I2 | tests | open |
| P9.5 | Labels, errors and focus in en, pt-BR, ar; long names; narrow screens; Dynamic Type; WebKit and Chromium | I3, W2 | snapshots, e2e | open |
| P9.6 | Metadata load failure and out-of-order work never send old data nor erase the text | W2, W3 | e2e | open |
| P9.7 | Non-phone numeric tests still pass; e-mail flow and manual links work with mocks | all | full runs | open |
| P9.8 | Runs: fast, Full, web full, firebase demo, snapshots, strings, privacy, contrast, contracts, warnings, audit at the wave end | end | results table | open |
| P10.1 | DESIGN.md, 07-LOCALIZATION, 10-WEB-BOOKING, data contract, decisions, PROGRESS updated | end | docs | open |
| P10.2 | Final report: surfaces, countries, files, metadata choice and version, bundle effect, tests really run, blockers | end | report | open |
| P10.3 | Owner test route: +55 mobile, foreign paste, confirm in another format, edit a saved contact, import an extension, web booking by e-mail | end | report | open |

## 5. Needed later, not with this delivery

- Deploy of firebase/ (floor 7, NewPhone) before an app version that accepts 7 digits is released; deploy of the web.
- A look at `confirmPresence`: it fills a missing phone without the "unproven" mark (existed before; D82).
- Metadata update twice a year (`scripts/sync-phone-engine.sh`); wait two weeks after a release.
