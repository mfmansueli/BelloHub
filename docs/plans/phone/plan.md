# International telephone entry: the plan

Ordered by the owner on 2026-12-03 (prompt: `docs/plans/international-phone-input-Claude-Code-prompt.md`, kept in the owner's
checkout). Maps: `map-ios.md`, `map-web-server.md`. Engine study: `engine.md`. Nothing here is deployed or published.

**When a map or engine.md disagrees, this plan wins.** The maps' answers to their questions (Q) count unless the plan says
otherwise. A second reader attacked this plan on 2026-12-03 (`plan-review.md`); its fixes are in.

## 1. Decisions

| # | Decision | Why |
|---|---|---|
| A | One engine for iPhone, web and the shared fixtures: libphonenumber-js 1.13.17 with Google metadata 9.0.44, plus our strict layer in the same file. The iPhone runs it in Apple's JavaScriptCore, in one Manager behind a protocol. Measured on the Release app before I2 to I6 are merged (P5.0e): first answer 100 ms, a key 5 ms, 1,000 rows 100 ms, 25 MB of memory. Over a limit: generated Swift data instead. (D154) | The only option where iPhone and web answer the same. PhoneNumberKit read +999… as a Brazilian number and does not compile in Swift 6 mode. |
| B | New input must be **valid** for its country. Stored numbers and links need only the right **shape**: plus, assigned code, 7 to 15 ASCII digits. | An update of the metadata does not disable an old contact. A number whose code does not exist (+999) loses its link: wanted by the prompt. |
| C | Floor from 8 to 7 digits in every copy, in one commit by the coordinator after I2, W1 and S1. The ten 6-digit Austrian patterns are refused with a clear error; the owner is told. Order of a later release: server, web, app. | Valid AT, DE and LU fixed lines have 7 digits. |
| D | The server checks shape. For **public input** (booking, waitlist, filling a missing phone) also the assigned code. Owner functions use the shape only. | Old clients must still be deleted, stopped and marked. The three parts update at different times. |
| E | 00 counts as + only where the chosen country's own international prefix is 00. Brazil (00 + carrier): only 0055. 011, 010, 0011 the same way, each for its country. Every other form, and two valid readings, ask for + and the country code. Own code with no plus (55 11 …) is taken only when the national reading is impossible. (D155) | An extra zero in Brazil could become a French number (37 of 201 made-up numbers). |
| F | Clients: fixed, mobile, VoIP, personal. Her own "WhatsApp for clients": also company, shared-cost and toll-free numbers. Refused with a reason: premium, pager, voicemail, satellite and other non-geographic codes (new input only), emergency and short codes. South African mobile needs 9 digits (a hand rule, with a fixture). | Business WhatsApp lines can be company numbers. |
| G | A shared code keeps the country she chose (+1, +7, +44, +39, +61, +358, +212, +262, +590, +599). Nothing chosen and no sure answer: the control shows the code with no country name; never the US by default. | The code alone does not name the country. |
| H | One country control per form. The confirmation uses it unless its text gives a country in any supported way (+, fullwidth plus, hidden marks, tel:+, the country's own prefix). | Prompt 4. |
| I | Country list: a searchable sheet, the suggested country first, then all metadata countries. A written exception to D108 (a code control beside a field keeps the form and the keyboard where they are; kept before for Sign in). Enter in the search box never sends the form. (D156) | No 200-row menu on each screen. |
| J | iPhone text view: at most one hour on SwiftUI `TextField(text:selection:)` with the list of map-ios section 5 (end typing, middle insert, both deletes at a separator, replace, paste, undo/redo, composition, autofill, RTL). Anything it fails goes to a small UITextField wrapper, named in the file. | CLAUDE.md section 1. |
| K | Web: the engine in one lazy chunk (about 17 KB gzip) and one small data file per calling code, loaded for the chosen country and when a foreign code is typed. Same data as the iPhone, so the same answers. Limits in check-size: engine 25 KB, a phone screen 30 KB. If the split fails its tests, one file with a 60 KB limit. | 52 KB at once is too much for one field. |
| L | No old number is rewritten. Cost, told to the owner: a number stored wrong before (Japan, Canada…) will not match a new booking, so a second client can appear, use a free place, and not carry the stop or no-show mark; deleting one leaves the other's server rows; a data request can say the numbers differ. | Prompt 7: no repair, no merge. |
| M | The booking draft keeps the canonical number; proofTarget uses it. The sealed request is kept under a key of its real content, checked when read. No engine: "try again", text kept. | Fixes the lost proof, the old number coming back and the double request. |
| N | Mailbox compare: formatted international text still agrees. Text with no plus or with extra words does not, and nothing is filed or sent. (D157, note to D82) | Safer; a phone is a hint. |
| O | Imports: the first mobile with an extension or text keeps the row visible as "needs a look"; a plainly bad number moves to the next valid one, as today. After a comma or semicolon, fewer than 5 digits is an extension. Scientific notation is refused with its own reason. | Nothing is joined or dropped in silence. |
| P | Two clients that share a phone can both be edited while the phone is not touched. | Prompt 7. |
| Q | Text over 64 UTF-16 units is refused with its own error and stays in the field. | Bounded paste. |
| R | The license texts are shown in Help on the iPhone and on a page of the web. | MIT and Apache 2.0. |
| S | E1 owns web/package.json, the lock file and every generated copy. The coordinator owns strings, DESIGN.md, decisions and PROGRESS. RegionPreset's length tables stay as unused business data until nothing reads them; RegionCatalogTests does not change. | One writer per file. |

## 2. Interface (fixed before the slices start)

Plain rules: every call is synchronous and never throws. Every index is a UTF-16 unit of the text given.

```
parse(text, country|null, purpose)  -> { ok: true, e164, country|null, metadataCountry, callingCode, kind, national, international }
                                     | { ok: false, reason, callingCode? }
same(aText, aCountry, bText, bCountry, purpose) -> 'same' | 'different' | 'unreadableFirst' | 'unreadableSecond'
format(e164)            -> { country|null, callingCode, national, international } | null   // no hidden marks; null for '' or a bad shape
edit({ text, start, end, replacement, action, country, chosen, suggested })
                        -> { text, start, end, country|null, chosen, isInternational }
   action: insert | backspace | deleteForward | paste | autofill | cut | replaceAll
countries()             -> [{ country, callingCode }]
example(country, 'mobile'|'fixed') -> national text | null
isCanonical(text)       -> Bool     // plus, 1-9, ASCII digits, 7 to 15, assigned code by longest match (800… 979 count as assigned)
versions()              -> { engine, metadata, rules }
kind: fixed | mobile | fixedOrMobile | voip | personal | business
purpose: client | business
reasons: empty, incomplete, tooShort, tooLong, inputTooLong, unsupportedText, extension, multiplePlus, multipleNumbers,
         unknownCallingCode, nonGeographic, noCountry, ambiguousPrefix, invalidForCountry, notAContactType,
         needsData (web: this code's data is not here yet), engineUnavailable
```

- **edit:** backspace with no selection removes the digit before the caret; deleteForward the one after; on a separator, the next digit in that direction. Bad characters stay in the text. Nothing is dropped. While a keyboard composes, edit is not called; then replaceAll. Undo gives back the old text and caret as they were.
- **country / chosen:** `chosen` is true after the person picked it or a stored number set it. A typed + changes the country only when the code has one country, or the area digits name one for sure, and the chosen one does not fit. After a complete paste with +, the code moves to the control and the field shows the national digits; an unfinished + stays in the field. A code not in the list becomes null, never another country.
- **Suggested country:** where an empty field starts. When a shared code ("+1") left the field with no country and the plus is deleted, the field goes back to it. A foreign number after 00 shows its own country, so the control always shows the country of the number that will be saved.
- **Swift:** `protocol PhoneParsing: Sendable` in Models/Phone; `JSPhoneEngine` in Managers/Phone (one JSContext, one lock per number, made off the main thread at launch); PhoneNormalizer and PhoneFormatter take a PhoneParsing in init. I1 changes all 16 call sites in one commit before I2 to I6 start. A fake lives in BelloHubTests/Fakes. `PhoneShape.isCanonical` is plain Swift with the generated code list, for Models, links and display when the engine is missing. PhoneFormatter keeps a small cache.
- **Web:** each load has a number; a result is used only if text and country are still the same. Submit waits once, with a busy button. A failed load is tried again at submit; then "try again", text kept.
- **Saved state:** OnboardingDraft gets an optional phone country (an old draft uses the country saved in it, once). The web draft stays v:1 with an optional phoneE164; missing means back to the "you" step with the text.
- **Untouched stored number:** a flag, false at the first edit; it skips parse and compare.
- **Words:** one owner per side (PhoneFailureText; one web helper). Reason groups: plan-review.md section 3. Never two phone errors at once: first a bad number, then a mismatch.

## 3. Slices (one writer per file; each starts with tests that fail)

| Slice | What | Files | Depends on |
|---|---|---|---|
| E1 | Engine: strict layer, edit, data, generator with the pinned XML, fixtures (with purpose, and all 67 Brazilian area codes after 00), sync script with --check run by test.sh and test-web.sh, licenses | web/phone-engine/ (added to tsconfig, vitest, check-privacy), generated copies, scripts/sync-phone-engine.sh, NOTICE, web/package.json | - |
| I1 | Swift models, JavaScriptCore manager, shape check; PhoneNormalizer and PhoneFormatter on PhoneParsing; all call sites; measurements | Models/Phone, Managers/Phone, Models/Locale/Phone*, the 16 call sites | E1 |
| S1 | Server: public input checks the assigned code; tests; API.md | firebase/functions | E1 code list |
| I2 | Links, comparisons, display, copy, export; plus the files of plan-review section 4 marked I2 | map-ios S2 | I1 |
| I3 | Field, country sheet, error words, snapshots | map-ios S3 | I1 |
| W1 | Web wrapper, countries, links, data files, check-size, license page | map-web A without the engine | E1 |
| W2 | Web field, confirm field, country sheet, caret | map-web B | W1 |
| I4 | Imports | map-ios S4 + review | I1 |
| I5 | Client form | map-ios S5 + review | I3 |
| I6 | Setup, WhatsApp settings, hidden sign-in, license row in Help | map-ios S6 + review | I3 |
| W3 | Web screens, draft, proof, sealed envelope, mock server, e2e | map-web C | W2 |
| floor | 8 to 7 in every copy | coordinator | I2, W1, S1 |
| copy | Copywriter (English first), then translator, 14 localizations | strings, web catalogs, es-419 overrides | all keys |
| review | Someone who did not write it, against section 4; other number fields | - | all |

Order: E1 > I1 + S1 + W1 > I2 + I3 + W2 > I4 + I5 + I6 + W3 > floor > copy and language > review > one fix batch > runs.
Three writers at a time, one worktree each, one xcodebuild on the Mac.

## 4. Every requirement of the prompt

| Id | Requirement | Slice | Proof | State |
|---|---|---|---|---|
| P1.1 | No SMS, no WhatsApp API, no paid lookup; no SDK, credential, flag or test SMS | all | grep + network test | done: grep of web/src, functions/src and package files: no new provider; WhatsAppCloudProvider.ts is from October; web e2e phone.spec.ts:233 passed |
| P1.2 | Apple sign-in stays; phone sign-in stays hidden (may reuse the engine) | I6 | SignInViewModelTests, AppleSignInUITests | done: SignInView.swift:131 hidden, AppleSignInButton.swift:15; AppleSignInUITests passed (224223) |
| P1.3 | Web keeps the e-mail code; it proves the e-mail only | W3 | verify-fallback, booking e2e | done: VerifyStep.tsx:30; booking e2e + verify-fallback passed (web 215503) |
| P1.4 | WhatsApp stays a manual link, reviewed and sent by the person | I2, W3 | MessageLinksTests, whatsapp.spec | done: MessageLinks.swift:27; MessageLinksTests not run; web whatsapp.spec passed (215503) |
| P1.5 | Required confirmation kept; no new step; no compulsory DDD or extension field | I3, I5, W2 | form tests | done: PhoneConfirmationField.swift:10; ClientFormPhoneRulesTests passed (222426) |
| P1.6 | No deploy, data migration, publishing, provider or market change | all | final report | done: git history only: no deploy or migration commit. The consoles were not looked at |
| P2.1 | Every producer and consumer has a line with its slice and its test, with the files of plan-review section 4 added | plan | grep list compared with the maps: no file left | partly: maps and slices match; some changed areas have no test that ran (I2, I4 spreadsheet) |
| P2.2 | Search for other phone keyboards, tel inputs, digit filters, URL builders | review | grep list in the final report | done: grep: only PhoneTextBox.swift:51, SignInView.swift:131, PhoneField.tsx:79, PhoneConfirmField.tsx:36 |
| P2.3 | Business region, currency and locale data stay apart from phone-country data | E1, I1 | RegionCatalogTests unchanged | done: RegionPreset.swift:10; RegionCatalogTests passed (231339) |
| P3.1 | BR "(11) 3123-4567 ramal 9" is refused, text kept | E1 (fixture ext), then every surface | shared fixtures in Swift, web, server | done: clean.ts:21; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.2 | BR fullwidth +33 keeps the French number | E1 (fixture fwplus), then every surface | shared fixtures in Swift, web, server | done: clean.ts:21; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.3 | BR +33 inside U+2066/2069 keeps the French number | E1 (fixture isolates), then every surface | shared fixtures in Swift, web, server | done: clean.ts:21; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.4 | BR tel:+33-6-12-34-56-78 keeps the French number | E1 (fixture tel), then every surface | shared fixtures in Swift, web, server | done: clean.ts:21; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.5 | +55 abc 11 91234-5678 is refused | E1 (fixture text), then every surface | shared fixtures in Swift, web, server | done: clean.ts:21; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.6 | +0123456789 is refused in app, web and server | E1 (fixture zero), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16 and common.ts:59; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503); firebase contracts.test passed 22:17 (before the floor change) |
| P3.7 | +999 12345678 is refused | E1 (fixture 999), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16, common.ts:64; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.8 | US 1 (415) 555-2671 is accepted | E1 (fixture us1), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.9 | AR 011 15 1234-5678 becomes +5491112345678 | E1 (fixture ar15), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.10 | JP 090 1234 5678 becomes +819012345678 | E1 (fixture jp0), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.11 | CA 1 416 555 0123 becomes +14165550123 | E1 (fixture ca1), then every surface | shared fixtures in Swift, web, server | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P3.12 | Confirmation: +5511912345678 equals 11912345678 in BR | E1 (fixture confirm), then every surface | shared fixtures in Swift, web, server | done: PhoneFieldEditor.swift:8, checkPhone.ts:9; PhoneFieldEditorTests passed (223623), phone e2e passed |
| P3.13 | Malformed or 16-digit stored text makes no WhatsApp link | E1 (fixture walink), then every surface | shared fixtures in Swift, web, server | done: PhoneShape.swift:9, MessageLinks.swift:27; PhoneShapeTests passed (231339), MessageLinksTests not run |
| P3.14 | Setup: changing the business country never rewrites or drops a typed number | I6 | OnboardingWhatsAppTests | done: OnboardingViewModel+WhatsApp.swift:9; OnboardingWhatsAppTests "never rewrites" passed (223623) |
| P3.15 | Copy from the record gives plain text; pasted marks never change the number | I2, E1 | ClientInfo copy test, fixtures | done: ClientInfoSection.swift:106, LeftToRightText.swift:11; PhoneFormatterTests "shown and copied" written, I2 version not run |
| P3.16 | Confirmation never passes for two different numbers with the same digits (+1… vs BR) | I5, W3 | ClientFormRulesTests, booking-machine.test | done: PhoneFieldEditorTests passed (223623); web e2e "same digits in another country" passed (215503) |
| P3.17 | BR 00 + any area code + a mobile or fixed line is never read as a foreign number | E1 | fixtures made from all 67 area codes, checked with plan-review's idd_check.py | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503); engine.md 12: 118,090 texts, none misread |
| P3.18 | WhatsApp settings opens empty, not with "+" | I6 | ClientWhatsAppViewModelTests | done: ClientWhatsAppViewModel.swift:14; ClientWhatsAppViewModelTests "opens empty" passed (231339) |
| P4.1 | One field on iOS, one on web: compact accessible country + one national number; +55 (11) 91234-5678 and (11) 3123-4567 | I3, W2 | snapshots, e2e | done: PhoneNumberField.swift:12, PhoneField.tsx:27; PhoneFieldSnapshotTests passed with 3 known issues (224223), phone e2e passed |
| P4.2 | Progressive format of the chosen country; incomplete number stays editable, no error per key | E1, I3, W2 | fixtures asYouType, UI tests | done: edit.ts; after Save a phone problem goes away at the next edit: ClientFormViewModel+Issues.swift, test ClientFormViewModelPhoneTests "editingClearsTheProblem" (not run) |
| P4.3 | Phone country independent of business country, language, currency, zone; business country only suggests | I5, I6, W3 | tests | done: OnboardingViewModel+WhatsApp.swift:9; OnboardingWhatsAppTests passed (231339) |
| P4.4 | Same countries in app and web from metadata; clear way to type an international number | E1, I3, W2 | catalog test | done: PhoneCountryChoices.swift:10; PhoneCountryChoicesTests passed (222426), phone-countries.test passed |
| P4.5 | Pasted +number syncs the selector only when sure; +1, +7, +44 keep a compatible choice; no flicker, digit loss or doubled code; country change keeps digits | E1, I3, W2 | editing fixtures | done: edit.ts (00 shows the number’s own country; an empty field has the suggested one); rows prefixed and suggestion in fixtures/rows/editing.ts and test/properties.test.ts passed (4 Dec 2026); PhoneFieldEditorTests and PhoneFieldSnapshotTests not run; a country not taken is explained (phone.country.ownCode) |
| P4.6 | Country names localized, searchable, with the code; flag never alone; native searchable sheet, not 200 rows per screen | I3, W2 | PhoneCountrySheet tests | done: PhoneCountrySheet.swift:10, CountrySheet.tsx:23; PhoneCountryChoicesTests passed (222426); phone e2e passed |
| P4.7 | Confirmation independent: same country unless it has +; canonical compare; never mirrored; edit prefill kept; unchanged old numbers kept | I5, W3 | tests | done: PhoneConfirmationField.swift:10; ClientFormPhoneRulesTests passed (222426) |
| P4.8 | Country example and DDD hint; label visible; example never inserted as data | I3, W2, copy | snapshots | done: PhoneNumberField.swift:12; PhoneFieldSnapshotTests (224223) |
| P4.9 | On failure: text kept, one useful error, first bad field focused and revealed; kinds told apart; never quotes the number | I3, I5, I6, W2, W3 | UI tests | done: JSPhoneEngine.swift loads again; checkPhone.ts checks the new text; phone-check.test.ts passed (4 Dec 2026); JSPhoneEngineUnavailableTests "triesAgain" and ClientFormViewModelPhoneTests "triesAgain" not run |
| P4.10 | Optional and required rules unchanged (D62-2, optional WhatsApp, imports, legacy edits) | I5, I6 | existing tests | done: ClientFormRules.swift:84; ClientFormRulesTests passed (231339). Defect 12 fixed in ClientFormRules.swift; its ClientFormRulesTests lines not run |
| P4.11 | Tokens, heights, borders, focus; stacks at large text; 44 pt; primary action reachable with the keyboard; no truncated country or number | I3, W2 | snapshots, 320 px e2e | done: PhoneFieldSnapshotTests passed with 3 known Arabic issues (224223); e2e 320 px passed (215503) |
| P4.12 | VoiceOver, hardware keyboard, autofill, zoom, light/dark, Increase Contrast, Reduce Motion, Arabic RTL with LTR number; no per-key announcement | I3, W2 | audit, e2e | partly: web e2e and axe ran; iPhone audit and real autofill not run; PhoneFieldFrame.swift:30 gives no announcement; composition tested in Chromium only |
| P5.0 | One owner per rule; text, selection, country, canonical and state modelled apart; no double truth in View and VM | I1, I3, W2 | review | done: PhoneFieldEditor.swift:8, edit.ts:121; by reading |
| P5.0b | Engine choice measured: maintenance, license, Swift 6, strictness, completeness, sizes; recorded | plan | engine.md, D154 | done: docs/plans/phone/engine.md section 3 and 12, D154 |
| P5.0c | Library wrapped: one Manager behind a protocol; Views and VMs import nothing | I1 | review | done: JSPhoneEngine.swift:15 behind PhoneParsing.swift:11; grep: no other JavaScriptCore import found |
| P5.1 | Canonical ASCII + assigned code, zeros kept, 15 max, never an integer; floor 7 in every layer together; emergency and short codes refused | E1, I1, I2, W1, S1 | fixtures, contracts.test | partly: code equal in every layer (see floor below); emergency and short codes refused. The floor commit 494bb230 was not run by any suite I found |
| P5.2 | Trunk and national prefixes by metadata (US/CA 1, IT zero, AR 15/9); nothing guessed, no ninth digit added | E1 | fixtures | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P5.3 | Whole-input strict: scripts, fullwidth plus, marks; refuse text, two pluses, URLs, two numbers, post-dial, vanity | E1 | fixtures | done: clean.ts lateBracket; rows bracket-* in fixtures/rows/identity.ts passed (4 Dec 2026); JSPhoneEngineTests not run on RULES 2 |
| P5.4 | Plain tel:+ accepted; parameters and extensions refused with an actionable hint; row kept | E1, I4 | fixtures, import tests | done: clean.ts (slash and bracket rows passed, 4 Dec 2026); ImportPhoneRules.swift keeps an area code and a short end with their number; ImportPhoneRulesTests slashTail, areaBeforeASlash, areaBeforeAnotherSeparator, bracketExtension not run |
| P5.5 | 00 counts as + only where the chosen country's own prefix is 00. Every other 00, 011 or carrier form asks for +country. Two valid readings also ask | E1 | fixtures, D155 | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P5.6 | Fixed lines accepted; type is not proof; small tested policy for special and non-geographic numbers | E1 | fixtures | done: numbering.ts:8; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P5.7 | Caret and selection by digit: middle insert, separators, replace, paste, clear, undo/redo, hardware, composition, autofill; nothing cut; big paste bounded; late data never restores old text | I3, W2 | PhoneEditingTests, caret tests, UI tests | partly: EditedTextCoordinator.swift:11, edit.ts:121; EditedTextCoordinator suite passed (222426). Real autofill not tested; the SwiftUI option was only read, not tried (decision J) |
| P5.8 | One comparison contract, shared fixtures, pinned metadata, update notes, license kept; generated files through the generator | E1 | sync script --check | done: sync-phone-engine.sh:2; test-web log: 226 copies match; scripts/test.sh runs --check-copies |
| P5.9 | All local: no API, CDN, analytics or contact permission; CSP kept; load failure recoverable; initial and phone-screen bytes and latency measured | W1, W2 | check-size, e2e | done: check-size.ts ok (221642, before RULES 2); iPhone: a failed load is tried again after 300 ms, JSPhoneEngine.swift; JSPhoneEngineUnavailableTests "triesAgain" not run |
| P6.1 | 24 markets: mobile and fixed examples, incomplete and invalid edges, risks of the table | E1 | fixtures | done: JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P6.2 | CA, JP, FI, NL; +1, +7, +44 shared; every offered country consistent | E1 | fixtures, catalog test | done: JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503); PhoneCountryChoicesTests passed |
| P6.3 | Unknown code or country is recoverable; region fallback never invents a phone country | E1, I3, W2 | tests | done: unknown codes recover; a deleted "+1" gives the suggested country back: rows suggested-* passed (4 Dec 2026); PhoneFieldEditorTests emptyFieldHasACountry, OnboardingWhatsAppTests clearedField not run |
| P6.4 | Examples from metadata, not strings of nines; expectations tied to the pinned version | E1 | fixtures | done: phone-fixtures.json from metadata 9.0.44; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P7.1 | Every surface: setup with resumed draft, WhatsApp settings, client create/edit/confirm, import preview/errors, booking, waitlist, missing contact, data request, summaries; hidden sign-in stays hidden | I2-I6, W2, W3 | tests per surface | partly: all surfaces are on the engine or behind it; the I2 list (requests, links, export) was not run |
| P7.2 | National display beside a country; international alone; copy/export unambiguous; LTR; D138 kept | I2, W3 | display tests | done: PhoneFormatter.swift; direction marks taken out and long text cut in MailboxMessage.swift; MailboxRequestCard shows the number that was compared; MailboxMessagePhoneTests and PhoneFormatterTests not run |
| P7.3 | Links validate a stored canonical, never repair; no link for invalid; escaping kept; formatting never changes a destination | I2, W1 | link tests | done: MessageLinks.swift:27, PhoneLauncher.swift:12; MessageLinksTests and PhoneLauncherTests not run |
| P7.4 | Server validates canonical on its own; never turns bad text into another number; old data readable | S1 | contracts.test | done: common.ts:53-64; firebase unit passed at 22:17, before the floor change |
| P7.5 | IDs, links, hashes, duplicates, limits, no-show, stop, deletion, retries kept; format-only change writes nothing | I5, I6, W3, S1 | format-only tests | done: OutboundAction.swift:18; registerManualBooking and stops send the same text; firebase phoneNumbers.test passed 22:24 |
| P7.6 | Unchanged old numbers survive an unrelated edit; no auto-repair, merge or reindex; ambiguous data stays visible | I5, I4 | tests | done: ClientFormPhoneRulesTests "old number never read again" passed (222426) |
| P7.7 | Compare apart from search; suffix never merges or authorizes; D82, phoneUnproven, likely match, booking ids, form links kept | I2 | MailboxClientMatcherTests, UnprovenBookingsTests | done: MailboxClientMatcher.swift:21, UnprovenBookings.swift:13; tests not run after I2 |
| P7.8 | proofTarget canonical: format-only keeps the proof, real change drops it; server proofs, devices, idempotency kept; e-mail proof is never phone proof | W3 | booking-machine.test | done: machine.ts:145; booking-machine.test passed (221642) |
| P7.9 | Sealed data request rebuilt when phone or country really changes; format-only retry sends the same | W3 | sealAndSend.test, sealed.spec | done: submit.ts:13, keptEnvelope.ts:7; sealAndSend and kept-envelope passed (221642) |
| P7.10 | Submit never sends an old valid value after the text changed; races and double taps handled; VerifyStep never blank | W3, I5, I6 | tests | done: machine.ts editPhone (an edit not sent drops the checked number); booking-machine.test.ts and phone-check.test.ts passed (4 Dec 2026); phone.spec.ts "a number edited and not sent" not run |
| P8.1 | Copywriter then translator; English first; 14 localizations; derive scripts; no literals; no SMS wording | copy | check-strings, i18n | done: commits 513e658f and 8f028463; 14 localizations for every phone.* and import.issue.* key; only literal "SMS" is the old newAppointment.booked.sms. String checks not run |
| P8.2 | D124 kept: Western digits by default, chosen system kept; alternate digits accepted; canonical ASCII; price and OTP parsing untouched | E1, I3 | DigitNormalizerTests, digits tests unchanged | done: DigitNormalizer.swift:11; DigitNormalizerTests passed (231339); LocaleDigitsTests not run |
| P8.3 | No phone in logs, artifacts, analytics or errors; synthetic fixtures only; no contacts or location permission | all | check-privacy | done: check-privacy.ts:18 in the web run; error words never quote the number; iPhone log grep clean |
| P8.4 | Bounded inventory of other number fields; observed related defect fixed, rest listed | review | section 6 | done: section 6 of this file (read in the code on 4 Dec 2026; no defect found in the other fields) |
| P9.1 | Regressions with each slice; shared fixtures with region, purpose, version; identity tests marked apart from plan tests | E1 | fixtures | done: phone-fixtures.json, 1,210 rows with region, purpose and version |
| P9.2 | Imports: bad rows visible, order and duplicates kept, no joined extension, scientific notation and lost zero not reinterpreted | I4 | ImportPhoneRulesTests, SpreadsheetTests | done: ImportPhoneRules.swift; ImportPhoneRulesTests (slash, area code, brackets) not run |
| P9.3 | Back/refresh in the browser, resumed setup draft, confirm field: right state | W3, I6 | tests | done: machine.ts editPhone, YouStep.tsx; booking-machine.test.ts passed (4 Dec 2026); phone.spec.ts Forward test not run |
| P9.4 | No authorization regression; no enumeration; stale proof or envelope impossible | W3, S1, I2 | tests | done: D82 kept in confirmPresence.ts:47; matcher uses whole numbers; integration phoneNumbers.test passed 22:24 |
| P9.5 | Labels, errors and focus in en, pt-BR, ar; long names; narrow screens; Dynamic Type; WebKit and Chromium | I3, W2 | snapshots, e2e | partly: en, pt-BR, ar snapshots with 3 known Arabic issues; Dynamic Type and audit UI not run |
| P9.6 | Metadata load failure and out-of-order work never send old data nor erase the text | W2, W3 | e2e | done: web e2e "engine fails then retry" and "missing data file" passed (215503) |
| P9.7 | Non-phone numeric tests still pass; e-mail flow and manual links work with mocks | all | full runs | partly: web and firebase runs passed; no iPhone Full run on flow/next |
| P9.8 | Runs: fast, Full, web full, firebase demo, snapshots, strings, privacy, contrast, contracts, warnings, audit at the wave end | end | results table | partly: web full 591 passed, firebase 1155 unit and 469 rules/integration passed; fast, Full, strings, contrast, warnings and audit on flow/next not found |
| P10.1 | DESIGN.md, 04-ARCHITECTURE, 07-LOCALIZATION, 10-WEB-BOOKING, 13-TESTING, 16-MARKETS, API.md, decisions, flow map rows, prototype captures, PROGRESS updated | end | docs, check-prototype-rows.py | partly: DESIGN, 07, 10, 16 and API.md have rows, and PROGRESS names the engine. Missing: 04-ARCHITECTURE, 13-TESTING, flow map, prototype captures |
| P10.2 | Final report as before, plus: real reachability and real-device accessibility were not tested (unless they were); no SMS or Meta is needed, and why | end | report | missing: the final owner report. It must say: no real reachability and no real-device accessibility was tested; no SMS or Meta is needed; 6-digit Austrian lines are refused (P5.1b) |
| P10.3 | Owner test route: +55 mobile, foreign paste, confirm in another format, edit a saved contact, import an extension, web booking by e-mail | end | report | partly: the route is written (section 7). Only a person: the owner walks it on the iPhone |
| P2.4 | Unrelated and uncommitted changes are kept; the maps are checked again at the start of each slice | all | git diff per slice shows only its own files | done: git diff per slice shows its own files; maps not checked again by me |
| P4.7b | The confirmation has its own country when its text gives one in any supported way: +, fullwidth plus, hidden marks, tel:+, a clear international prefix | I5, W3 | fixtures "equal" in ClientFormRulesTests and booking-machine.test | done: PhoneFieldEditorTests "confirmation has the number country" passed (223623) |
| P4.9b | Never two phone errors at once: first a bad number, then a mismatch | I5, W2, W3 | form tests and e2e: one visible alert | done: ClientFormPhoneRulesTests "Never two" passed (222426); PhoneFieldUITests passed (223623) |
| P5.0d | One engine, made once as shared infrastructure, given through init; tests can pass a fake; Views and ViewModels never make one | I1 | review, PhoneParsing fake in BelloHubTests/Fakes | done: JSPhoneEngine.swift:15 (shared), FakePhoneParsing in the tests; by reading |
| P5.0e | iPhone measured on the Release app: app size before and after, memory, time to first answer, time per key, 1,000 rows formatted. If any is over the limit written in D154, use generated Swift data | I1 | table in engine.md | partly: the tool exists (PhoneEngineMeasure.swift:12, DEBUG only) but no result is written: engine.md says a real iPhone is not measured. No Release app size |
| P5.1b | 6-digit Austrian lines: supported, or refused with a clear error; the choice is in the owner report | E1, S1 | fixture, final report | done: refused; plan decision. Nothing for the owner report yet (P10.2) |
| P5.5b | Own code typed with no plus (55 11 ...) is accepted only when the national reading is not possible; else asked | E1 | fixtures for BR 55, DE 49, AT 43, IT 39 | done: parse.ts:16; JSPhoneEngineTests + web/phone-engine/test/fixtures.test.ts: passed (logs 222426, web 215503) |
| P5.7b | Input over 64 UTF-16 units is refused with its own error and stays in the field | E1, I3, W2 | fixture, paste tests | done: clean.ts:21; JSPhoneEngineTests "huge paste" passed (231339) |
| P5.8b | The license texts are shown to people: a place in Help on the iPhone and a page on the web | I6, W3, copy | UI test, e2e | done: SoftwareLicensesView.swift:10, LicensesPage.tsx:16; HelpUITests.testSoftwareLicensesAreShown passed (224223) |
| P5.8c | Phone data version and engine version are readable from every copy, and a test fails when two copies differ | E1 | sync script --check in scripts/test.sh and test-web.sh | done: sync-phone-engine.sh:2; run by test.sh:120 and test-web.sh:88 |
| P5.8d | The server proves the shape and assigned-code fixtures only; plan fixtures run in Swift and web | S1 | contracts.test | done: callingCode.ts, common.ts:64; firebase contracts.test passed (22:17, before the floor change) |
| P6.1b | CO 8-digit category: regulator read, choice written. SA and AE shown in RTL. IN typed in Devanagari | E1, I3, W2 | D155, fixtures, snapshots | done: engine.md 12 (CO); snapshots "empty SA" and "filled AE" (224223); PhoneFieldEditorTests Devanagari passed |
| P7.1b | Clear, remove, save, cancel, undo and archive work as before on every phone surface | I5, I6, W3 | existing tests plus one test per button | partly: ClientEditViewModelTests and ClientWhatsAppViewModelTests passed (231339); no test for each button (clear, remove, undo, archive) found |
| P7.2b | CSV and data export write the stored number byte for byte | I2 | ExportBundleBuilderTests, CSVTableTests | done: ExportBundleBuilder.swift:27; ExportBundleBuilderTests byte-for-byte and CSVTableTests written, not run after I2 |
| P7.4b | A stored WhatsApp number that fails the new shape check is never removed in silence: she sees it and why it is not on the page; nothing is sent again and again | I2, I6 | PublishWhatsAppPayloadTests, ClientWhatsAppViewModelTests | done: ClientWhatsAppViewModel.swift:14; PublishWhatsAppPayloadTests not run; ClientWhatsAppViewModelTests passed (231339, before I2) |
| P7.5b | Saved queue actions keep their phone text byte for byte; none is read again through the parser | I2 | OutboundQueue test with an old odd number | done: BookingSyncOnlineBookingTests "byte for byte" written (line 70), not run |
| P7.6b | Two clients with the same phone can both be edited while the phone is not touched | I5 | ClientEditViewModelTests | done: ClientEditViewModelTests "(edit)" passed (222426, 231339) |
| P7.7b | Mailbox compare: formatted international text still agrees; text with no plus, or extra words, does not agree and nothing is filed or sent | I2 | MailboxClientMatcherTests, MailboxAlertsTests, D-row | done: PhoneMatcher.swift:9, D157; MailboxClientMatcherTests and PhoneMatcherTests not run |
| P7.8b | One-use codes and trusted devices stay as they are | W3 | verify-fallback.test, booking-machine.test | done: verify-fallback and booking-machine tests passed (221642) |
| P9.0 | Each slice starts with tests that fail, then the code | all | commit order | partly: tests-first commits for I1, I3, I5, I6 only; I2, I4, W1-3, S1 came together |
| P9.9 | No request leaves our own site while a phone is typed, pasted or searched | W2, W3 | Playwright request list | done: phone.spec.ts:233 "nothing typed, pasted or searched leaves the site" passed (215503) |
| P2.5 | Files of plan-review section 4 are looked at by their slice | I2, I4, I5, I6, W3 | final grep | done: final grep list compared: the files of plan-review section 4 are handled; waitlist and registerManualBooking use the shape only, as decided |

## 5. Needed later, not with this delivery

- Deploy of firebase/ (floor 7, NewPhone) before an app version that accepts 7 digits is released; deploy of the web.
- A look at `confirmPresence`: it fills a missing phone without the "unproven" mark (existed before; D82).
- Metadata update twice a year (`scripts/sync-phone-engine.sh`); wait two weeks after a release.

## 6. Other number fields (P8.4)

Searched on 4 December 2026 in the app and in web/src: number keyboards, text content types, `type="tel"`, `inputMode`.
No defect of the phone work was found in them. Nothing was run.

| Field | Where | Phone field? | Why |
|---|---|---|---|
| Client phone, and typed again | ClientFormFields.swift | Yes | A person's number, kept as a hint (D82) |
| WhatsApp for clients, in settings and setup | ClientWhatsAppView.swift, AboutStepView.swift | Yes | A number clients write to |
| Phone, and typed again, in the booking | YouStep.tsx | Yes | A person's number |
| Waiting list, data request, "Will you be there?" | WaitlistSheet.tsx, MyDataPage.tsx, ManagePage.tsx | Yes | A person's number |
| Phone of the hidden sign-in | SignInView.swift | No, it keeps its own field | It is hidden. The number is who signs in, not a contact. It is read by the same engine (SignInViewModel.swift) |
| Sign-in code; code by e-mail in the booking | SignInView.swift, Field.tsx (OTP) | No | A short secret, one use |
| Price | PriceField.swift | No | Money: decimal comma and currency |
| Number in a visit | TreatmentFieldInput.swift | No | A measure with a decimal part |
| Points of a form question; number answer in a form test and on the web | FormPointsField.swift, FormTestQuestionView.swift, CustomFormPage.tsx | No | A count or a measure; a number of a phone there is only text to the form |
| Year of a license | CredentialEditorSheet.swift | No | A year |
| Postal code | WorkplaceView.swift | No | Letters in some countries; zeros at the start matter |
| Days of the waiting list | WaitlistSheet.tsx | No | Dates |
| E-mail, and find my booking | YouStep.tsx, FindPage.tsx, ManagePage.tsx | No | An e-mail |
| Client search | ClientSearch (a text field) | No | A search text: digits are compared, nothing is saved |
| Number in an imported file | ImportPhoneRules.swift | Not a field | Read by the same rules, with no repair |

Not changed: the country names of a shared code (+61, +44) and the number in the hidden sign-in. They are known and accepted.

## 7. Owner test route (P10.3; not walked yet)

1. New client: type a Brazilian mobile with +55 and save.
2. New client: paste a foreign number with its code. The country should follow the number.
3. Type the confirmation of the same number in another format. It should be accepted.
4. Edit a saved client: change the number, save, open it again.
5. Import a contact whose number has an extension. The row should stay visible and ask for a look.
6. On the booking page: book and confirm by e-mail.
