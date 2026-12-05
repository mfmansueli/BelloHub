# Telephone engine: choice, proof and rules

- Code read: worktree w6-photos, branch flow/w8-fix.
- Lab: lab: lab
- Measured 2026-12-03 on an Apple M3 Mac, Node 26.11, Swift 6.4.2.
- "Our layer" means a lab prototype (lab: lab/scripts/src/strict.js). It is not product code.

## 1. Recommendation

**Option b: one engine everywhere. libphonenumber-js 1.13.17, Google metadata 9.0.44.**

- Web and server run it directly. The iPhone runs the same file in Apple's JavaScriptCore.
- Our strict rules live inside that same file. All three stacks give the same answer.
- The web loads it only on screens with a phone field, from our own site.

Why:
- Option a has two engines that disagree (section 5).
- Option c means writing two engines and keeping them equal.
- It is fast: about 0.06 ms per key press in JavaScriptCore on this Mac.
- It can be pinned. I built the data from Google's v9.0.44 XML and got exactly the same bytes as 1.13.17 (min, mobile, max).
- No network, no new permission, no new web security rule.

Use 1.13.17, not 1.13.18. 1.13.18 was published today with metadata 9.0.45.

## 2. The three options

| | a) libphonenumber-js + PhoneNumberKit (iOS) | b) libphonenumber-js everywhere | c) own engine, Swift + TypeScript |
|---|---|---|---|
| Version and date | 1.13.17 (2026-11-19) + 5.0.15 (2026-11-21) | 1.13.17 (2026-11-19) | ours |
| Maintenance | Both active. PhoneNumberKit moved to its own org in May 2026; the old marmelroy repo stopped at 4.3.0 | Active, a release every 1 to 5 weeks. One main author, on GitLab | We maintain it twice |
| License | MIT both; metadata Apache 2.0 | MIT; metadata Apache 2.0 | metadata Apache 2.0 |
| Swift 6 | Does not compile in Swift 6 mode (1 unsafe shared variable). The package builds itself in Swift 5 mode; with full checks: 20 warnings. The engine class is not Sendable | A Mutex wrapper compiles for iOS 26 in Swift 6 mode. 8 parallel tasks: 1600 of 1600 right answers | ours |
| Metadata | 9.0.44 in both (same XML hash), two release calendars | 9.0.44, one file | 9.0.44 |
| Parse, validate, type, as-you-type | yes. iOS keeps the national number as an integer (the prompt says never for storage) | yes. Example numbers must be added by our build | parse, validate, type: small (0.9 KB gzip). As-you-type and the Swift half: not built |
| Strict by itself | no | no | ours |
| As-you-type keeps digits | not always: AR 0111523 showed 23 (withPrefix false) | yes: 12,918 steps, 0 digits lost | not built |

Option c prototype: 40 of 3,384 answers differed from libphonenumber-js, mostly the fixed/mobile type.
It would save about 16 KB gzip at most. Not worth two engines.

## 3. Sizes

Bytes. "Engine" = library core + our layer, minified. Metadata 9.0.44.

| Piece | raw | gzip | brotli |
|---|---|---|---|
| Library core, parse only | 38,347 | 9,469 | 8,543 |
| Library core, parse + as-you-type | 72,570 | 15,800 | 14,046 |
| Engine, minified | 75,675 | 17,100 | 15,176 |
| Engine, not minified | 181,246 | 30,901 | 25,007 |
| Data: 24 countries only | 32,558 | 8,638 | 7,848 |
| Data: min (no types) | 83,398 | 19,014 | 16,446 |
| Data: mobile | 98,803 | 23,649 | 20,740 |
| Data: fixed + mobile | 132,080 | 33,670 | 29,604 |
| **Data chosen: fixed, mobile, VoIP, personal; 245 countries** | **142,924** | **35,138** | **30,817** |
| Data: max (all types) | 156,577 | 39,078 | 34,008 |
| **Engine + chosen data** | **218,615** | **52,421** | **46,038** |
| Ready-made bundle min | 178,237 | 42,225 | 35,049 |
| Ready-made bundle mobile | 193,645 | 46,905 | 39,373 |
| Ready-made bundle max | 251,416 | 62,640 | 52,582 |
| google-libphonenumber 3.2.48 | 582,289 | 115,926 | 97,226 |
| PhoneNumberKit data file | 363,089 | not checked | not checked |
| PhoneNumberKit test program, without data | 449,496 | not checked | not checked |

- Not "min": without types it cannot refuse premium or toll-free numbers.
- Not "24 countries": we offer over 200 countries.
- Later option (not built): one data file per calling code. Index 1,016 B gzip, BR 377 B, +1 2,818 B, median 274 B. A first phone screen would cost about 19 KB instead of 52 KB.

## 4. Times and web budget

| | Node 26 | jsc, no JIT (as iOS apps run) | JavaScriptCore inside a Swift program |
|---|---|---|---|
| Create context | - | - | 1.3 to 5.8 ms |
| Load engine | 2.7 ms | 1.8 to 1.9 ms | 2.5 to 5.4 ms |
| Load data | 2.0 ms | 0.9 ms | 1.1 to 1.9 ms |
| First parse | 2.0 ms | 1.0 to 1.1 ms | 1.1 to 1.5 ms |
| Key press BR: median | 0.018 ms | 0.057 ms | 0.059 to 0.078 ms |
| Key press BR: p95 / max | 0.072 / 5.9 ms | 0.082 / 0.67 ms | 0.11 / 0.9 ms |
| Key press DE: median / p95 | 0.024 / 0.15 ms | 0.077 / 0.22 ms | not checked |
| Format 1,000 numbers | 6 ms | 24 ms | 26 to 27 ms |
| Parse 489 examples | 29 ms | 22 ms | 26 to 27 ms |
| Refuse a 100,000-digit paste | 0.01 ms | 0.02 ms | not checked |

- Swift, start to first answer: 6 ms (second run), 15 ms (first run).
- Memory of that Swift program: 5.5 MB before, 28.3 MB after. JavaScriptCore itself is included.
- PhoneNumberKit, same Mac: create 13.0 ms, first parse 2.9 ms, key press 0.069 ms median.
- Real iPhone and real browser: **not checked**.

Web budget:
- Initial limit 80 KB gzip (docs/10-WEB-BOOKING.md:14, web/scripts/check-size.ts:2).
- Main file today: 66,667 B gzip (web/dist, built 3 Dec). 52 KB more does not fit.
- So the engine is a lazy chunk. It costs 0 KB at first load and 52.4 KB gzip on the first phone screen.
- check-size.ts does not limit other lazy chunks; it only prints them. Add a phone limit of 60 KB, or 25 KB if we split by calling code.
- At 1.6 Mbit/s, 52 KB takes about 0.26 s plus one round trip (calculated).
- Security header: script-src 'self' (web/hosting.json:13) already allows it. No eval, new Function or innerHTML in the engine (searched, 0 hits). Put the data inside the JS file.

Offline:
- iPhone: works fully; the files ship inside the app.
- Web: if the chunk does not load, keep the typed text, show no mask, say "try again" on submit. The server checks anyway.

## 5. What each engine gets wrong without our layer

| Input | libphonenumber-js | PhoneNumberKit | Our layer |
|---|---|---|---|
| +33612345678 with x12, ext. 12, ,,9 or ;9 | accepts, splits the extension | accepts | refuses |
| tel:+33612345678;phone-context=x | accepts | refuses | refuses |
| Anna +33 6..., https://wa.me/33... | accepts by default, refuses with extract:false | refuses | refuses |
| +999 12345678 in BR | refuses | **accepts +5599912345678, another number** | refuses |
| Fullwidth plus, BR | wrong: +55336..., invalid | right | right |
| Isolates around +33, BR | right | refuses | right |
| tel:+33-6-12-34-56-78, BR | right | refuses | right |
| 0055 11 91234-5678, BR | wrong: +11912345678, invalid | refuses | right |
| 0 15 11 96123-4567, BR (carrier 15) | right | refuses | right |

- libphonenumber-js with extract:false still accepts 6 bad rows (4 extensions, 2 phone-context). Our gate stops them.
- As-you-type, 168 steps in 28 countries: PhoneNumberKit differs in 43 steps (prefix shown). Example BR: PhoneNumberKit 11 2345-6, ours (11) 2345-6.

## 6. What our thin layer must add (in this order)

1. **Size limit.** Over 64 characters: refuse, keep the text. Never cut.
2. **Digit scripts.** Arabic-Indic, Persian, Devanagari, fullwidth become 0-9. Fullwidth plus becomes +.
3. **Isolates and spaces.** Drop bidi marks (U+2066-2069, 202A-202E, 200E, 200F, 061C) and zero-width marks (FEFF, 200B). Special spaces become a space. Special hyphens become -. A line break in the middle is refused.
4. **tel: URI.** Only tel: + plus sign + digits and ( ) . -. Any ; or , is refused. No other URL.
5. **Extensions.** , ; # * or a word like ramal, ext, x, poste + digits: refuse with its own reason.
6. **Whole input.** Only digits, space, ( ) . - / and one + at the start. No letters, no second plus. One slash is fine after at most 5 digits (030/1234); later it means two numbers, so refuse.
7. **Canonical result.** + and an assigned code, at most 15 digits.
8. **Contact types.** Accept fixed, mobile, fixed-or-mobile, VoIP, personal. Refuse premium, toll-free, shared-cost, pager, company numbers (UAN), voicemail.
9. **Non-geographic codes** (800, 808, 870, 878, 881, 882, 883, 888, 979): refuse with their own reason.
10. **International prefix.** Read it by the region's metadata (US 011, JP 010, AU 0011, BR 00 + carrier). Also read 00 as +, because existing tests do. If the two readings give **different** valid numbers, refuse and ask for +country.
    - Without this rule, 345 of 599,025 checks changed the number. Example, BR: 00995322123456 (Georgia) became +5322123456 (Cuba). With it: 0 changed, 345 refused.
11. **Own code without plus** (55 11 96123-4567). Accept only when the national reading is invalid.
12. **Guard.** The last 6 digits typed must be the last 6 of the result. This also holds for Argentina's 15 and 9.
13. **Shared codes.** Keep the selected country when its code matches. The library renames the country (GB selected, GG number: says GG). In 1,250 sibling tries under +1, the number was right every time, but the country differed 1,200 times. Same for +7, +44, +39, +61, +358, +212.
14. **Mask without the trunk zero.** The plain mask leaves 612345678 bare in FR, GB, DE, AE, AU and others. If there is no grouping, use the international pattern and drop the code: 6 12 34 56 78. Still 0 digits lost.
15. **Two levels of check.** Structure only (+, assigned code, length) for stored numbers and links. Full metadata only for new input. An update must never disable an old contact.

### Minimum length

Today: 8 digits (firebase/functions/src/contracts/common.ts:51; same in web whatsapp.ts and PhoneNormalizer.swift).
These are valid in the metadata but too short for us:

| Country | Example | Digits with code |
|---|---|---|
| AT fixed | +4312345 | 7 |
| DE fixed | +4930123 | 7 |
| LU fixed | +3522712 | 7 |
| NU, TA, TK | +6837012, +2908999, +6907290, +6903101 | 7 |
| AT fixed, 4-digit national | only 10 patterns | 6 |
| KR, SH | metadata allows 7; no example tried | 7 |

- Proposal: minimum 7. The ten AT 6-digit numbers stay refused; tell the owner.
- Change together: server regex and schema generator, web whatsapp.ts, PhoneLauncher, MessageLinks, PhoneFormatter+Bundle.swift, fixtures.
- FI, IT, NZ, IE, ID: the shortest valid cut of the examples has 8 digits or more. No conflict.
- ZA mobile: metadata allows 5 to 9 digits (4,000 five-digit patterns). Add a rule: ZA mobile has 9. The lab did not have it.

### Other results

- Emergency and short codes (112, 190, 911, 000, 999, 1414, 1800, 131444, +49112, +55190, +1911, 116123): all refused.
- Colombia: 8-digit fixed exists in the metadata only as 46xxxxxx. We refuse it too: see section 12.
- Mexico: old 1, 044 and 01 prefixes are refused; 10 digits accepted.
- Brazil: a mobile without the ninth digit is refused. No digit is added.
- Italy: 02 kept; a missing zero is refused.
- DE, AT, IT, ID, NZ, FI have variable lengths. One digit more or less can still be valid. No engine can catch that.

## 7. Where it goes (CLAUDE.md section 1)

The rule: a third-party SDK is allowed only inside one Service or Manager behind a protocol. Views and ViewModels never import it. JavaScriptCore is Apple's; the JS file is third party. So:

- Models/Phone/: PhoneParsing protocol, result, failure and country types. One type per file. Foundation only.
- Managers/Phone/JSPhoneEngine.swift: the only file that imports JavaScriptCore. Sendable class with a Mutex. Loaded on first use.
- Managers/Phone/PhoneEngine+Bundle.swift: reads the files once (pattern: PhoneFormatter+Bundle.swift).
- PhoneNormalizer, PhoneFormatter and web phone.ts call it. Their own length tables go. regions.json keeps business data.
- Long lists: format each number once and keep it (27 ms per 1,000).

## 8. Pin and update

Files (proposal):
- web/phone-engine/: our layer in TypeScript, build script, saved PhoneNumberMetadata-9.0.44.xml. Exact versions in web/package.json.
- Generated and committed copies: BelloHub/Resources/Phone/, a web chunk, firebase/functions/src/phone/ (only that folder is deployed).
- scripts/sync-phone-engine.sh [--check]: rebuilds, fails on drift (pattern: scripts/sync-server-contract.sh).
- NOTICE: MIT text of libphonenumber-js, Apache 2.0 text and Google's copyright line for the metadata. Show it in the app and on the web legal page.

**Trap:** the generator's command line takes only an output path and downloads the newest metadata. It overwrote my saved XML. Call its function instead: generate(xml, { withPhoneNumberTypes: true, phoneNumberTypes: ['mobile','fixed_line','voip','personal_number'] }).

Pinned values:
- Google v9.0.44 XML sha256 92ad96b290d62b0d391d49fc41f7c7b98d2bcb256f1ad4b555c5c32aef7c9e2d (same as the audit's).
- npm libphonenumber-js 1.13.17: sha512-V92dxRHhYTsHF5B6IjR8rtKW6qL7xKuERPFFqZt7XQl8A+NikbwEzjhxGpM+R6JnWjaL7/wokWSdTG/eyYAscQ==
- libphonenumber-metadata-generator 2.0.6 (build tool only, MIT).
- Data file sha256 410e04328e42f15967c02480e1361b430221fafd39239922c3f1405c0dce2d35

Update: save the new XML, rebuild, run the fixtures, read which countries changed, commit. A changed expected result needs a reason in the commit. Wait at least two weeks after a release. Never rewrite stored numbers.

## 9. Shared fixture file

web/phone-engine/fixtures/phone-fixtures.json, copied to the Swift and server tests.

```json
{
  "engine": "libphonenumber-js 1.13.17",
  "metadata": "9.0.44",
  "cases": [
    {"id": "br-ext", "kind": "identity", "input": "(11) 3123-4567 ramal 9", "region": "BR", "ok": false, "reason": "extension"},
    {"id": "br-mobile", "kind": "plan", "input": "(11) 96123-4567", "region": "BR", "ok": true, "e164": "+5511961234567", "country": "BR", "type": "MOBILE", "national": "(11) 96123-4567", "international": "+55 11 96123 4567"},
    {"id": "fr-mask", "kind": "asYouType", "region": "FR", "steps": [["612345678", "6 12 34 56 78"]]},
    {"id": "br-confirm", "kind": "equal", "a": ["+5511912345678", "BR"], "b": ["11912345678", "BR"], "equal": true},
    {"id": "link-bad", "kind": "structure", "value": "+0123456789", "ok": false}
  ]
}
```

- identity: must never become another number, in any metadata version.
- plan: depends on the numbering plan; may change with an update.
- equal: confirmation. asYouType: mask. structure: stored values and links.
- reasons: empty, inputTooLong, unsupportedText, extension, multiplePlus, multipleNumbers, unknownCallingCode, tooShort, tooLong, lengthNotUsed, invalidForCountry, notAContactType, nonGeographic, ambiguousPrefix, identityGuard, noCountry.
- Use only numbers from the prompt or from the metadata examples.

## 10. Result tables

### 10.1 Prompt, audit and extra rows (93)

"see note" = the prompt gives no exact answer, so read the result. In the last column, PhoneNumberKit 5.0.15 is as shipped.
- 416 555 0123 rows: +14165550123, as wanted. The prompt does not give the final string.
- The long Hindi row is my bad fixture (one digit too many). The right example gives +918123456789.
- `+` alone gives unsupportedText, and `+5` gives unknownCallingCode. The final code should call these "incomplete". Reason wording is not final.

| Input | Region | Our layer | Wanted | Match | PhoneNumberKit |
|---|---|---|---|---|---|
| `(11) 3123-4567 ramal 9` | BR | REFUSED extension | refuse | yes | ERR invalidNumber |
| `＋33 6 12 34 56 78` | BR | +33612345678 FR MOBILE | +33612345678 | yes | +33612345678 FR mobile |
| `<isolate>+33 6 12 34 56 78<isolate>` | BR | +33612345678 FR MOBILE | +33612345678 | yes | ERR invalidNumber |
| `tel:+33-6-12-34-56-78` | BR | +33612345678 FR MOBILE | +33612345678 | yes | ERR invalidNumber |
| `+55 abc 11 91234-5678` | BR | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `+0123456789` | BR | REFUSED unknownCallingCode | refuse | yes | ERR invalidNumber |
| `+999 12345678` | BR | REFUSED unknownCallingCode | refuse | yes | +5599912345678 BR mobile |
| `1 (415) 555-2671` | US | +14155552671 US FIXED_LINE_OR_MOBILE codeWithoutPlus | +14155552671 | yes | +14155552671 US fixedOrMobile |
| `011 15 1234-5678` | AR | +5491112345678 AR MOBILE national | +5491112345678 | yes | +5491112345678 AR mobile |
| `090 1234 5678` | JP | +819012345678 JP MOBILE national | +819012345678 | yes | +819012345678 JP mobile |
| `1 416 555 0123` | CA | +14165550123 CA FIXED_LINE_OR_MOBILE codeWithoutPlus | +14165550123? | see note | +14165550123 CA fixedOrMobile |
| `+5511912345678` | BR | +5511912345678 BR MOBILE | +5511912345678 | yes | +5511912345678 BR mobile |
| `11912345678` | BR | +5511912345678 BR MOBILE national | +5511912345678 | yes | +5511912345678 BR mobile |
| `+1 416 555 0123` | BR | +14165550123 CA FIXED_LINE_OR_MOBILE | +14165550123? | see note | +14165550123 CA fixedOrMobile |
| `1131234567` | BR | +551131234567 BR FIXED_LINE national | +551131234567 | yes | +551131234567 BR fixedLine |
| `+55 (11) 91234-5678` | BR | +5511912345678 BR MOBILE | +5511912345678 | yes | +5511912345678 BR mobile |
| `+54 9 11 1234-5678` | AR | +5491112345678 AR MOBILE | +5491112345678 | yes | +5491112345678 AR mobile |
| `1 234 5678` | CO | REFUSED invalidForCountry | ? | see note | ERR invalidNumber |
| `+39 02 12345678` | IT | +390212345678 IT FIXED_LINE | +390212345678 | yes | +390212345678 IT fixedLine |
| `0055 11 91234-5678` | BR | +5511912345678 BR MOBILE idd00 | +5511912345678 | yes | ERR invalidNumber |
| `(11) 91234-5678` | BR | +5511912345678 BR MOBILE national | +5511912345678 | yes | +5511912345678 BR mobile |
| `(11) 3123-4567` | BR | +551131234567 BR FIXED_LINE national | +551131234567 | yes | +551131234567 BR fixedLine |
| `+55abc11912345678` | BR | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `+1111111111111111` | BR | REFUSED lengthNotUsed | refuse | yes | ERR invalidNumber |
| `tel:+33612345678;ext=12` | BR | REFUSED extension | refuse | yes | ERR invalidNumber |
| `tel:+33612345678;phone-context=x` | BR | REFUSED extension | refuse | yes | ERR invalidNumber |
| `tel:612345678;phone-context=+33` | FR | REFUSED extension | refuse | yes | ERR invalidNumber |
| `+33612345678,,9` | FR | REFUSED extension | refuse | yes | +33612345678 FR mobile x,9 |
| `+33612345678;9` | FR | REFUSED extension | refuse | yes | +33612345678 FR mobile x9 |
| `+33612345678 x12` | FR | REFUSED extension | refuse | yes | +33612345678 FR mobile x12 |
| `+33612345678 ext. 12` | FR | REFUSED extension | refuse | yes | +33612345678 FR mobile x12 |
| `++33612345678` | FR | REFUSED multiplePlus | refuse | yes | +33612345678 FR mobile |
| `+33+612345678` | FR | REFUSED multiplePlus | refuse | yes | ERR invalidNumber |
| `https://wa.me/33612345678` | FR | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `+33 6 12 34 56 78 / +33 6 12 34 56 79` | FR | REFUSED multiplePlus | refuse | yes | ERR invalidNumber |
| `+33 6 12 34 56 78\n+33 6 12 34 56 79` | FR | REFUSED multiplePlus | refuse | yes | ERR invalidNumber |
| `Anna +33 6 12 34 56 78` | FR | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `(11) 91234-5678/79` | BR | REFUSED multipleNumbers | refuse | yes | ERR invalidNumber |
| `1-800-FLOWERS` | US | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `٠٥١٢٣٤٥٦٧٨` | SA | +966512345678 SA MOBILE national | +966512345678 | yes | +966512345678 SA mobile |
| `۰۵۱۲۳۴۵۶۷۸` | SA | +966512345678 SA MOBILE national | +966512345678 | yes | +966512345678 SA mobile |
| `०८१२३४५६७८९०` | IN | REFUSED invalidForCountry | ? | see note | ERR invalidNumber |
| `＋９６６ ５１２３４５６７８` | BR | +966512345678 SA MOBILE | +966512345678 | yes | ERR invalidNumber |
| `0 11 96123-4567` | BR | +5511961234567 BR MOBILE national | +5511961234567 | yes | +5511961234567 BR mobile |
| `0 15 11 96123-4567` | BR | +5511961234567 BR MOBILE national | +5511961234567 | yes | ERR invalidNumber |
| `90 15 11 96123-4567` | BR | +5511961234567 BR MOBILE national | +5511961234567 | yes | ERR invalidNumber |
| `0 21 11 2345-6789` | BR | +551123456789 BR FIXED_LINE national | +551123456789 | yes | ERR invalidNumber |
| `00 15 33 6 12 34 56 78` | BR | +33612345678 FR MOBILE idd | +33612345678 | yes | +33612345678 FR mobile |
| `0033 6 12 34 56 78` | BR | +33612345678 FR MOBILE idd00 | +33612345678 | yes | ERR invalidNumber |
| `0033 6 12 34 56 78` | FR | +33612345678 FR MOBILE national | +33612345678 | yes | +33612345678 FR mobile |
| `0033 6 12 34 56 78` | US | +33612345678 FR MOBILE idd00 | +33612345678 | yes | ERR invalidNumber |
| `011 33 6 12 34 56 78` | US | +33612345678 FR MOBILE idd | +33612345678 | yes | +33612345678 FR mobile |
| `011 33 6 12 34 56 78` | BR | REFUSED lengthNotUsed | refuse | yes | ERR invalidNumber |
| `0011 33 6 12 34 56 78` | AU | +33612345678 FR MOBILE idd | +33612345678 | yes | +33612345678 FR mobile |
| `010 33 6 12 34 56 78` | JP | +33612345678 FR MOBILE idd | +33612345678 | yes | +33612345678 FR mobile |
| `+44 (0)7400 123456` | GB | +447400123456 GB MOBILE | +447400123456 | yes | +447400123456 GB mobile |
| `+44 07400 123456` | GB | +447400123456 GB MOBILE | +447400123456 | yes | +447400123456 GB mobile |
| `55 11 96123-4567` | BR | +5511961234567 BR MOBILE codeWithoutPlus | +5511961234567 | yes | +5511961234567 BR mobile |
| `44 7400 123456` | GB | +447400123456 GB MOBILE codeWithoutPlus | +447400123456 | yes | +447400123456 GB mobile |
| `9 11 2345-6789` | AR | +5491123456789 AR MOBILE national | +5491123456789 | yes | +5491123456789 AR mobile |
| `11 15-2345-6789` | AR | +5491123456789 AR MOBILE national | +5491123456789 | yes | +5491123456789 AR mobile |
| `011 15-2345-6789` | AR | +5491123456789 AR MOBILE national | +5491123456789 | yes | +5491123456789 AR mobile |
| `011 2345-6789` | AR | +541123456789 AR FIXED_LINE national | +541123456789 | yes | +541123456789 AR fixedLine |
| `11 2345-6789` | AR | +541123456789 AR FIXED_LINE national | ? | see note | +541123456789 AR fixedLine |
| `02 1234 5678` | IT | +390212345678 IT FIXED_LINE national | +390212345678 | yes | +390212345678 IT fixedLine |
| `2 1234 5678` | IT | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `+39 2 1234 5678` | IT | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `044 668 18 00` | CH | +41446681800 CH FIXED_LINE national | ? | see note | +41446681800 CH fixedLine |
| `+52 1 222 123 4567` | MX | REFUSED lengthNotUsed | ? | see note | ERR invalidNumber |
| `044 222 123 4567` | MX | REFUSED lengthNotUsed | ? | see note | ERR invalidNumber |
| `222 123 4567` | MX | +522221234567 MX FIXED_LINE_OR_MOBILE national | +522221234567 | yes | +522221234567 MX fixedOrMobile |
| `01 222 123 4567` | MX | REFUSED lengthNotUsed | ? | see note | ERR invalidNumber |
| `912345678` | BR | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `2345-6789` | BR | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `112` | DE | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `190` | BR | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `911` | US | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `000` | AU | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `999` | GB | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `1414` | CH | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `+49112` | DE | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `+55190` | BR | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `+1911` | US | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `116123` | DE | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `123456789012345678901234` | BR | REFUSED invalidForCountry | refuse | yes | ERR invalidNumber |
| `+123456789012345678` | BR | REFUSED tooLong | refuse | yes | ERR invalidNumber |
| `999999999999...(5000)` | BR | REFUSED inputTooLong | refuse | yes | ERR tooLong |
| `` | BR | REFUSED empty | refuse | yes | ERR invalidNumber |
| `   ` | BR | REFUSED empty | refuse | yes | ERR invalidNumber |
| `+` | BR | REFUSED unsupportedText | refuse | yes | ERR invalidNumber |
| `+5` | BR | REFUSED unknownCallingCode | refuse | yes | ERR invalidNumber |
| `+55` | BR | REFUSED tooShort | refuse | yes | ERR invalidNumber |
| `+55 11` | BR | REFUSED tooShort | refuse | yes | ERR invalidNumber |

### 10.2 24 markets, then CA, JP, FI, NL, KZ, RU, GG, JE, IM, PR, VA

- "Same number": national, national format and international format all return the same number.
- "One less / one more": the last digit removed, or a 0 added.
- "Mask": the national format's digits typed through the mask.
- IM and VA: a sibling country is named. Rule 13 fixes that.

| Region | Type | Metadata example | Country / type | Same number | With trunk prefix | One less | One more | Mask |
|---|---|---|---|---|---|---|---|---|
| BR | mobile | +5511961234567 | BR/MOBILE | yes | ok | invalidForCountry | lengthNotUsed | (11) 96123-4567 |
| BR | fixed | +551123456789 | BR/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | (11) 2345-6789 |
| PT | mobile | +351912345678 | PT/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 912 345 678 |
| PT | fixed | +351212345678 | PT/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 21 234 5678 |
| ES | mobile | +34612345678 | ES/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 612 34 56 78 |
| ES | fixed | +34810123456 | ES/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 810 12 34 56 |
| MX | mobile | +522221234567 | MX/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 222 123 4567 |
| MX | fixed | +522001234567 | MX/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 200 123 4567 |
| US | mobile | +12015550123 | US/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (201) 555-0123 |
| US | fixed | +12015550123 | US/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (201) 555-0123 |
| AR | mobile | +5491123456789 | AR/MOBILE | yes | ok | invalidForCountry | lengthNotUsed | 011 15-2345-6789 |
| AR | fixed | +541123456789 | AR/FIXED_LINE | yes | ok | lengthNotUsed | invalidForCountry | 011 2345-6789 |
| CO | mobile | +573211234567 | CO/MOBILE | yes | REFUSED invalidForCountry | lengthNotUsed | invalidForCountry | 321 1234567 |
| CO | fixed | +576012345678 | CO/FIXED_LINE | yes | ok | lengthNotUsed | invalidForCountry | (601) 2345678 |
| CL | mobile | +56221234567 | CL/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | invalidForCountry | (2) 2123 4567 |
| CL | fixed | +56600123456 | CL/FIXED_LINE | yes | ok | lengthNotUsed | invalidForCountry | 600 123 456 |
| PE | mobile | +51912345678 | PE/MOBILE | yes | ok | invalidForCountry | lengthNotUsed | 912 345 678 |
| PE | fixed | +5111234567 | PE/FIXED_LINE | yes | ok | tooShort | invalidForCountry | (01) 1234567 |
| IT | mobile | +393123456789 | IT/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 312 345 6789 |
| IT | fixed | +390212345678 | IT/FIXED_LINE | yes | ok | OK +39021234567 FIXED_LINE | OK +3902123456780 FIXED_LINE | 02 1234 5678 |
| FR | mobile | +33612345678 | FR/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 06 12 34 56 78 |
| FR | fixed | +33123456789 | FR/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 01 23 45 67 89 |
| DE | mobile | +4915123456789 | DE/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 01512 3456789 |
| DE | fixed | +4930123456 | DE/FIXED_LINE | yes | ok | OK +493012345 FIXED_LINE | OK +49301234560 FIXED_LINE | 030 123456 |
| AT | mobile | +43664123456 | AT/MOBILE | yes | ok | OK +4366412345 MOBILE | OK +436641234560 MOBILE | 0664 123456 |
| AT | fixed | +431234567890 | AT/FIXED_LINE | yes | ok | OK +43123456789 FIXED_LINE | OK +4312345678900 FIXED_LINE | 01 234567890 |
| CH | mobile | +41781234567 | CH/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 078 123 45 67 |
| CH | fixed | +41212345678 | CH/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 021 234 56 78 |
| GB | mobile | +447400123456 | GB/MOBILE | yes | ok | invalidForCountry | lengthNotUsed | 07400 123456 |
| GB | fixed | +441212345678 | GB/FIXED_LINE | yes | ok | invalidForCountry | lengthNotUsed | 0121 234 5678 |
| IE | mobile | +353850123456 | IE/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 085 012 3456 |
| IE | fixed | +3532212345 | IE/FIXED_LINE | yes | ok | tooShort | invalidForCountry | (022) 12345 |
| AU | mobile | +61412345678 | AU/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 0412 345 678 |
| AU | fixed | +61212345678 | AU/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | (02) 1234 5678 |
| NZ | mobile | +64211234567 | NZ/MOBILE | yes | ok | OK +6421123456 MOBILE | OK +642112345670 MOBILE | 021 123 4567 |
| NZ | fixed | +6432345678 | NZ/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | 03 234 5678 |
| ZA | mobile | +27711234567 | ZA/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 071 123 4567 |
| ZA | fixed | +27101234567 | ZA/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | 010 123 4567 |
| IN | mobile | +918123456789 | IN/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 081234 56789 |
| IN | fixed | +917410410123 | IN/FIXED_LINE_OR_MOBILE | yes | ok | invalidForCountry | invalidForCountry | 074104 10123 |
| TR | mobile | +905012345678 | TR/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 0501 234 56 78 |
| TR | fixed | +902123456789 | TR/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | (0212) 345 67 89 |
| ID | mobile | +62812345678 | ID/MOBILE | yes | ok | invalidForCountry | OK +628123456780 MOBILE | 0812-345-678 |
| ID | fixed | +62218350123 | ID/FIXED_LINE | yes | ok | invalidForCountry | OK +622183501230 FIXED_LINE | (021) 8350123 |
| SA | mobile | +966512345678 | SA/MOBILE | yes | ok | lengthNotUsed | invalidForCountry | 051 234 5678 |
| SA | fixed | +966112345678 | SA/FIXED_LINE | yes | ok | lengthNotUsed | invalidForCountry | 011 234 5678 |
| AE | mobile | +971501234567 | AE/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 050 123 4567 |
| AE | fixed | +97122345678 | AE/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | 02 234 5678 |
| CA | mobile | +15062345678 | CA/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (506) 234-5678 |
| CA | fixed | +15062345678 | CA/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (506) 234-5678 |
| JP | mobile | +819012345678 | JP/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 090-1234-5678 |
| JP | fixed | +81312345678 | JP/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | 03-1234-5678 |
| FI | mobile | +358412345678 | FI/MOBILE | yes | ok | OK +35841234567 MOBILE | OK +3584123456780 MOBILE | 041 2345678 |
| FI | fixed | +358131234567 | FI/FIXED_LINE | yes | ok | OK +35813123456 FIXED_LINE | invalidForCountry | 013 1234567 |
| NL | mobile | +31612345678 | NL/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 06 12345678 |
| NL | fixed | +31101234567 | NL/FIXED_LINE | yes | ok | invalidForCountry | invalidForCountry | 010 123 4567 |
| KZ | mobile | +77710009998 | KZ/MOBILE | yes | ok | lengthNotUsed | invalidForCountry | 8 (771) 000 9998 |
| KZ | fixed | +77123456789 | KZ/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 8 (71234) 5 67 89 |
| RU | mobile | +79123456789 | RU/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 8 (912) 345-67-89 |
| RU | fixed | +73011234567 | RU/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 8 (301) 123-45-67 |
| GG | mobile | +447781123456 | GG/MOBILE | yes | ok | invalidForCountry | lengthNotUsed | 07781 123456 |
| GG | fixed | +441481256789 | GG/FIXED_LINE | yes | ok | invalidForCountry | lengthNotUsed | 01481 256789 |
| JE | mobile | +447797712345 | JE/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 07797 712345 |
| JE | fixed | +441534456789 | JE/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 01534 456789 |
| IM | mobile | +447924123456 | GB/MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | 07924 123456 |
| IM | fixed | +441624756789 | IM/FIXED_LINE | yes | ok | lengthNotUsed | lengthNotUsed | 01624 756789 |
| PR | mobile | +17872345678 | PR/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (787) 234-5678 |
| PR | fixed | +17872345678 | PR/FIXED_LINE_OR_MOBILE | yes | ok | lengthNotUsed | lengthNotUsed | (787) 234-5678 |
| VA | mobile | +393123456789 | IT/MOBILE | yes | ok | invalidForCountry | invalidForCountry | 312 345 6789 |
| VA | fixed | +390669812345 | VA/FIXED_LINE | yes | ok | OK +39066981234 FIXED_LINE | OK +3906698123450 FIXED_LINE | 06 6981 2345 |

### 10.3 All 245 countries

- 489 examples: 0 wrong numbers. 11 report a sibling country (AX, BL, CC, CX, EH, IM, MF, SJ, VA).
- 599,025 identity checks (489 examples, 5 ways to write them, 245 selected countries): 0 wrong, 345 refused, all 00 forms.
- Mask: 12,918 steps, 0 digits lost. Final text = national format in 489 of 489.
- PhoneNumberKit, same 489 examples: 0 wrong.
- Web list (web/src/lib/countries.ts): 223 countries, all in the metadata, all codes equal. 22 more exist there: AC, AX, BL, BQ, CC, CX, EH, GG, IM, IO, JE, MF, MP, NF, NU, PM, SH, SJ, TA, TK, WF, YT.

## 11. Risks

1. **JavaScriptCore is not measured on an iPhone.** Measure cold load and memory there first. The wrapper was run on the Mac and only type-checked for iOS 26.
2. **One main author** for libphonenumber-js. We keep the built file and XML in the repo, so nothing updates by itself.
3. **Metadata ages.** A new number range is refused until we update. App users get it only with an app update, while web and server change at deploy. So the server must accept a structurally valid number that an older or newer client accepted, or the versions must be released together. Decide this in the plan.
4. **52 KB on the phone screen.** Split by calling code if it feels slow.
5. **Extension word list is short** (ramal, ext, x, poste, int, dw, anexo...). It only chooses the error text: any letter is refused anyway.
6. Not checked: VoiceOver, browser speed, real dialing, App Review.

## 12. Built (slice E1, 3 December 2026)

Code: web/phone-engine/. How to call it: engine-api.md. Rebuild: scripts/sync-phone-engine.sh. All numbers below were measured on this Mac.

### Sizes in bytes

| File | raw | gzip |
|---|---|---|
| iPhone engine (phone-engine.js.txt) | 88,039 | 21,473 |
| iPhone data, all 245 countries and all number types (phone-data.json) | 182,663 | 43,664 |
| License text (phone-licenses.txt) | 12,731 | 4,470 |
| Web engine | 86,650 | 20,909 |
| Web engine with the country index | 89,212 | 22,170 |
| Web stored-number check with the code list (no engine) | 1,584 | 746 |
| Shared fixtures (tests only, 1,210 cases) | 211,919 | 16,862 |
| Saved Google XML (build only) | 971,040 | 138,793 |

Web data is split: 215 files, one per calling code.

| Data file | raw | gzip |
|---|---|---|
| Smallest (500) | 186 | 142 |
| Median (961) | 528 | 295 |
| Brazil (55) | 958 | 431 |
| Biggest (1, United States and 24 more) | 16,137 | 3,245 |

- First phone screen on the web, Brazil: 22,170 + 431 = 22,601 bytes gzip. The limit we proposed was 25 KB.
- First load of the web page: nothing more, as long as W1 loads the engine lazily. Today no page imports it.
- Splitting keeps the same answers. Every fixture runs twice (all data, and one code at a time), and a test compares a sample of texts in all 245 countries.
- The data files are plain JSON, not JavaScript chunks. A chunk map for 215 files would add 2,521 bytes gzip.

### Times

| | Node 26 | jsc without JIT (as iPhone apps run) | JavaScriptCore in a Swift program |
|---|---|---|---|
| Load engine | 2.5 to 2.9 ms | 2.6 to 11.7 ms | in the total below |
| Load data | 1.8 to 2.4 ms | 1.9 to 4.1 ms | in the total below |
| First answer | 2.7 to 3.1 ms | 1.9 to 4.0 ms | total from zero: 8.0 to 11.2 ms |
| One key (edit + parse), Brazil: median, p95, max | 0.06, 0.2, 2.8 ms | 0.23, 0.26, 2.9 ms | 0.24, 0.29, 1.5 ms |
| One key, Germany: median, p95 | 0.15, 0.43 ms | 0.50, 0.92 ms | not measured |
| Format 1,000 Brazilian numbers | 4.7 ms | 16.7 ms | 17 to 19 ms |
| Format 1,000 numbers of +1 | not measured | 96 ms | not measured |
| Refuse a paste of 100,000 characters | 0.07 ms | 0.13 ms | not measured |

Memory of the Swift program: 1.6 MB at start, 9.1 MB after the first answer, 19.6 MB after 1,000 formats. The Mac ran other builds at the same time, so loads vary. **A real iPhone and a real browser are not measured.**

### Checks

- 1,210 fixtures: all pass in Node, with all data and one code at a time. The same file ran in jsc with no failure; that run compares fewer fields than the Node tests.
- Property tests pass: no digit lost (482 examples typed digit by digit, 60,000 random edits, every country change), no number read as another, split data gives the same answers, huge pastes are fast, nothing throws. A normal run takes 12 to 30 s with a sample of selected countries. PHONE_ENGINE_FULL=1 takes all 245 (36 s).
- All 482 Google examples are read correctly in their own country, as plain digits and in national format.
- 118,090 texts of the form 00 + foreign number, in every country: 92,498 read as that number, 25,592 refused as ambiguousPrefix, 0 read as another number.

### Choices made while building

1. **Colombia: 8-digit fixed lines are refused.** Resolution CRC 5826 of 2019 made every fixed number 10 digits. The notice sent to the ITU (31 October 2019) shows the old area digit 4 becoming 604. The regulator says the change is in force since 1 September 2021 for dialing. So 46xxxxxx is the old way to write 604 6xxxxxx. New input gets invalidForCountry. A stored old number keeps its link. The current text of Resolution 5050 could not be read (its site failed).
   Sources: https://www.itu.int/dms_pub/itu-t/oth/02/02/T020200002C0002PDFE.pdf and https://www.crcom.gov.co/es/noticias/comunicado-prensa/desde-1-septiembre-cambia-forma-hacer-llamadas-en-colombia
2. **South Africa: a mobile has 9 digits.** The metadata also allows 5 to 8. We do not.
3. **00 is always a possible meaning, in every country.** Only the country's own prefix is accepted as a plus. Guyana dials 001: 0012015550123 there could be +1 201... or +20..., so it is refused.
4. **Brazil, 0055 + area + number.** In 29 of the 67 area codes, some numbers also fit "carrier 55" and are refused as ambiguousPrefix (46 of 268 tried). The plus form always works.
5. **All number types are in the data** (decision F needs company lines). The data grew from 35,138 to 43,664 bytes gzip on the iPhone.
6. **The iPhone file ends in .txt.** Xcode can treat a .js file in a synchronized folder as source to compile. Text files are already copied in this project.
7. `edit` has two more fields than the plan: `callingCode` (what the control shows) and `needsData` (web only). `format` has `needsData` too, and `same` can answer `needsData` on the web.
