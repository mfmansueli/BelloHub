# Review of the phone plan

Read: branch flow/phone at ce6f107f. No app code changed since the maps were made (git diff e81d4897..HEAD shows only docs).
Not run: the app, the web, the server, the engine, any build. One Python check was run on the saved Google metadata.
That check is lab: idd_check.py. The file it reads has the same SHA-256 as the plan's pinned data.
Short names: "plan" = docs/plans/phone/plan.md. P-numbers are its rows. "prompt 5.5" = section 5, rule 5.

## 0. Fix these before any slice starts

1. **Decision E can change the number.** It reads 00 as + in every country. Brazil: 00 + area 33 + 987654321 becomes +33987654321, a valid French number.
   - Check: 67 area codes x 3 made-up mobile numbers = 201 inputs. 37 become a valid foreign number, in 19 area codes. With 3 made-up fixed lines: 29 of 201, in 15 area codes.
   - This is a check of the metadata patterns, not a run of the engine. But the lab code does the same step (lab/scripts/src/strict.js:61).
   - P3.17 tests only area 11. That one is refused by luck: +1 191 is not a real US area.
   - engine.md:405 says 0 wrong numbers, because it only tested numbers built from the metadata examples. It never tested a wrong extra zero.
2. **Decision K breaks "same answer everywhere".** The web first loads 24 markets. Rule E must compare with the whole world. With half the data the web and the iPhone can answer differently.
   - Also, `parse` has no answer for "I do not have this country's data yet". It would say "unknown code" for a good Japanese number.
3. **The iPhone interface does not fit the layers.** PhoneNormalizer and PhoneFormatter are in Models. The engine is in Managers. Models may not use Managers (CLAUDE.md section 2). Both are made with only a RegionCatalog at 16 places (for example ClientFormRules.swift:45, ImportClientsViewModel.swift:69). Those files belong to I2 to I6. So I1 cannot keep the old API and still reach the engine.
4. **`edit` cannot tell Backspace from Delete** at a separator. Both remove the same range.
5. **E1's folder is outside every check.** web/tsconfig.json includes "src". vitest.config.ts includes "test/unit". check-privacy.ts walks "src" only. Nothing would test web/phone-engine/.
6. **docs/07-LOCALIZATION.md:55 says "no third-party library" for phones.** Decision A needs a decision row that replaces it. docs/16-MARKETS.md:59 still tells links to strip characters.
7. **The plan does not say which file wins.** The slices point to maps that say the opposite of the plan (section 2).

## 1. Duties the plan does not cover, or covers weakly

Rows use the plan's table format. An id ending in "x" replaces the old row. The others are new.

| Prompt sentence | Problem in the plan |
|---|---|
| 2 "Preserve all unrelated and uncommitted changes." | No row |
| 2 "mapping every telephone producer and consumer to implementation and tests" | P2.1 says "maps". The maps miss files (section 4) |
| 4 "Keep the required confirmation ... unless its text explicitly supplies another code" | H says "starts with +". A pasted tel:+, fullwidth plus or hidden mark does not start with + |
| 4 "Avoid conflicting simultaneous errors" | P4.9 says "one useful error". No test. map-ios says phone and mismatch errors can show together |
| 5 "actual app/web size" | The web is measured. The iPhone app size, memory and first-use time have no row. engine.md risk 1 says "not measured on an iPhone" |
| 5 "shared services in their proper scope" | No one says who creates the engine |
| 5.1 "Validate legitimate shorter fixed-line examples" | C refuses the 6-digit Austrian ones. No row, and no check with the owner |
| 5.5 "otherwise ask for +country locally. No blanket removal of 00" | E reads 00 as + everywhere. P5.5 says the opposite of E |
| 5.5 "country-like leading digits" | engine.md rule 11 (55 11... without plus) is in no decision |
| 5.7 "Bound excessive pasted input" | No number in the plan. engine.md says 64, map-web says about 40 |
| 5.8 "retain attribution/license" | NOTICE is a file. engine.md:181 wants it shown in the app and on the web. No slice, no words |
| 5.8 "Use one canonical comparison contract across app/web/server" | The server has no parser (D). P3.1 to P3.12 promise "shared fixtures in server" |
| 5.9 "measured ... interaction latency" | P5.9 has no limit numbers. Other lazy files have no limit in check-size.ts |
| 6 CO "investigate metadata's special 8-digit category before removing it" | engine.md says "Regulator: not checked" |
| 6 SA, AE "RTL context"; IN "native digit input" | Not named in P6.1 |
| 7 "Preserve clear/remove/save/cancel/restore behavior" | No row |
| 7 "Keep copy/export destinations unambiguous" | P7.2 has no export test |
| 7 "no ... republishing loop"; "unrelated operations functional" | A stricter check in ClientWhatsApp.valid removes her number from the page in silence (map-ios section 3, item 10) |
| 7 "Two people may share a phone; do not broaden trust" | Map Q6 (edit is blocked when two clients share a phone) has no row |
| 7 "Audit comparisons separately from search" | Map Q7 (mailbox compare) changes D82 behavior. Not a decision, no row |
| 7 "Preserve ... outbound retries" | Saved queue entries must be replayed byte for byte. Not stated in P7.5 |
| 7 "one-use codes" | P7.8 leaves them out |
| 9 "fixtures with ... purpose" | P9.1 asks for it. The fixture format in engine.md section 9 has no purpose field |
| 9 "No ... new verification network request" | P1.1 says "network test" with no test named |
| 10.2 "Add failing identity/normalization/link regressions" first | The order in plan section 3 does not say tests first |
| 10 "Explain what happens without requiring SMS or Meta" | P10.3 leaves it out |
| 10 "Do not claim worldwide carrier reachability or real-device accessibility testing" | P10.2 leaves it out |
| 10.6 "relevant contract/localization docs" | P10.1 misses API.md, 04-ARCHITECTURE, 16-MARKETS, 13-TESTING, the flow map, the prototype captures |

Rows ready to paste:

| Id | Requirement | Slice | Proof | State |
|---|---|---|---|---|
| P2.1x | Every producer and consumer has a line with its slice and its test, with the files of plan-review section 4 added | plan | grep list compared with the maps: no file left | open |
| P2.4 | Unrelated and uncommitted changes are kept; the maps are checked again at the start of each slice | all | git diff per slice shows only its own files | open |
| P3.17x | BR 00 + any area code + a mobile or fixed line is never read as a foreign number | E1 | fixtures made from all 67 area codes, checked with plan-review's idd_check.py | open |
| P4.7b | The confirmation has its own country when its text gives one in any supported way: +, fullwidth plus, hidden marks, tel:+, a clear international prefix | I5, W3 | fixtures "equal" in ClientFormRulesTests and booking-machine.test | open |
| P4.9b | Never two phone errors at once: first a bad number, then a mismatch | I5, W2, W3 | form tests and e2e: one visible alert | open |
| P5.0d | One engine, made once as shared infrastructure, given through init; tests can pass a fake; Views and ViewModels never make one | I1 | review, PhoneParsing fake in BelloHubTests/Fakes | open |
| P5.0e | iPhone measured on the Release app: app size before and after, memory, time to first answer, time per key, 1,000 rows formatted. If any is over the limit written in D154, use generated Swift data | I1 | table in engine.md | open |
| P5.1b | 6-digit Austrian lines: supported, or refused with a clear error; the choice is in the owner report | E1, S1 | fixture, final report | open |
| P5.5x | 00 counts as + only where the chosen country's own prefix is 00. Every other 00, 011 or carrier form asks for +country. Two valid readings also ask | E1 | fixtures, D155 | open |
| P5.5b | Own code typed with no plus (55 11 ...) is accepted only when the national reading is not possible; else asked | E1 | fixtures for BR 55, DE 49, AT 43, IT 39 | open |
| P5.7b | Input over 64 UTF-16 units is refused with its own error and stays in the field | E1, I3, W2 | fixture, paste tests | open |
| P5.8b | The license texts are shown to people: a place in Help on the iPhone and a page on the web | I6, W3, copy | UI test, e2e | open |
| P5.8c | Phone data version and engine version are readable from every copy, and a test fails when two copies differ | E1 | sync script --check in scripts/test.sh and test-web.sh | open |
| P5.8d | The server proves the shape and assigned-code fixtures only; plan fixtures run in Swift and web | S1 | contracts.test | open |
| P6.1b | CO 8-digit category: regulator read, choice written. SA and AE shown in RTL. IN typed in Devanagari | E1, I3, W2 | D155, fixtures, snapshots | open |
| P7.1b | Clear, remove, save, cancel, undo and archive work as before on every phone surface | I5, I6, W3 | existing tests plus one test per button | open |
| P7.2b | CSV and data export write the stored number byte for byte | I2 | ExportBundleBuilderTests, CSVTableTests | open |
| P7.4b | A stored WhatsApp number that fails the new shape check is never removed in silence: she sees it and why it is not on the page; nothing is sent again and again | I2, I6 | PublishWhatsAppPayloadTests, ClientWhatsAppViewModelTests | open |
| P7.5b | Saved queue actions keep their phone text byte for byte; none is read again through the parser | I2 | OutboundQueue test with an old odd number | open |
| P7.6b | Two clients with the same phone can both be edited while the phone is not touched | I5 | ClientEditViewModelTests | open |
| P7.7b | Mailbox compare: formatted international text still agrees; text with no plus, or extra words, does not agree and nothing is filed or sent | I2 | MailboxClientMatcherTests, MailboxAlertsTests, D-row | open |
| P7.8b | One-use codes and trusted devices stay as they are | W3 | verify-fallback.test, booking-machine.test | open |
| P9.0 | Each slice starts with tests that fail, then the code | all | commit order | open |
| P9.9 | No request leaves our own site while a phone is typed, pasted or searched | W2, W3 | Playwright request list | open |
| P10.1x | DESIGN.md, 04-ARCHITECTURE, 07-LOCALIZATION, 10-WEB-BOOKING, 13-TESTING, 16-MARKETS, API.md, decisions, flow map rows, prototype captures, PROGRESS updated | end | docs, check-prototype-rows.py | open |
| P10.2x | Final report as before, plus: real reachability and real-device accessibility were not tested (unless they were); no SMS or Meta is needed, and why | end | report | open |

## 2. Contradictions, with the fix

Plan against the prompt:
| Where | Conflict | Fix |
|---|---|---|
| E | Prompt 5.5: if not clear, ask for +country | P5.5x. Keep the 00 habit only where the metadata says 00. The test with 0055 in BR then changes on purpose, or BR gets one exception: 00 + 55 only |
| H | "starts with +" is narrower than the prompt | P4.7b |
| J | Prompt: use UIKit only "for a demonstrated gap". J gives no list and no end | Put the list of map-ios section 5 in the plan. One short try. Who runs it: I3 |
| C | Prompt asks for legitimate short lines. Ten are refused | P5.1b |
| L | Prompt 7 protects limits, marks and stops. L names only the double client | Write the full cost in L (section 5) |

Plan against the repo rules:
| Where | Conflict | Fix |
|---|---|---|
| A | docs/07:55 "no third-party library"; docs/16:59 (links strip characters) and :76 | D154 replaces both lines |
| A, I1 | Models may not use Managers; PhoneNormalizer would need the engine | Section 3, item 1 |
| I | D108: a long list (it names "countries") pushes on the same stack. The plan opens a sheet | Push where a stack exists. Else write a D108 exception: code control beside a field, as choices-map.md:32 already kept for Sign in |
| I3 | Old ids: `<id>.countryMenu` is in PrototypeShotsUITests+Entry.swift:14 and design/prototype/app/catalog.json:328 | Keep the id. Retake EN-39 and EN-41 |
| P10.1 | CLAUDE.md: DESIGN.md changes with the UI, in the same change | Each slice hands its text; the coordinator merges it with that slice, not "end" |
| P7.5, L | D42: each new client uses one of 10 free places | State it in L and tell the owner |
| P7.7 | D82: map Q7 changes when two phones agree | Give it its own D-row |

D44, D46, D57, D62-2, D65, D68, D106, D124, D138: no conflict found in the plan text.
D124 note: every number the engine returns has Western digits. Phones are already shown that way today, so nothing gets worse.

Plan against itself, the maps and engine.md:
| Conflict | Fix |
|---|---|
| E reads 00 as +; P5.5 says only when clear | Use P5.5x |
| C "floor 7 everywhere in the same change"; D "owner functions keep today's rule". They share one schema (common.ts:51) | D: "owner functions use E164, now 7 to 15, with no assigned-code check" |
| C "same change" but the floor is in I1, I2, W1, W3 (mock), S1 | One commit by the coordinator after those slices, or S1 owns all of them |
| P3.7 "+999 is refused" in the server; owner input still accepts it (D) | Say: public input only |
| B and P3.13 need assigned codes for links; map-ios Q4 needs only the shape | Plan wins. Say it |
| map-ios Q5 and map-web Q4 and Q9 keep 8 digits; plan C says 7 | Plan wins. Say it |
| map-ios Q11 (BR 00 asks for +); plan E accepts | Map is safer. Change E |
| map-ios Q2 and S1 want Swift data, PhoneAsYouType and PhoneEditing in Swift; plan A does it in JS | Rewrite S1's file list. "PhoneEditingTests" must run the JS |
| engine.md: all 245 countries in one 52 KB file; plan K: two files, not built, not measured | Measure before choosing K |
| map-web slice A also edits package.json, countries, generator; E1 pins package.json | E1 owns package.json and the lock file |
| "E1 + I1 + S1 together", but I1 needs the E1 file and S1 needs the E1 codes | E1 first gives a stub file plus the code list, half a day before I1 and S1 |
| engine.md section 7: length tables go; P2.3 proof: RegionCatalogTests unchanged. That test reads them (RegionCatalogTests.swift:68-72) | Tables stay as unused business data, or the test changes on purpose. Choose |
| `incomplete` and `tooShort` in the plan; `lengthNotUsed` and `identityGuard` only in engine.md | Section 3 table |
| P5.5 and P5.0b name D154 and D155. They are not in 02-DECISIONS.md (last is D153) | Write them before E1 starts |
| map-web Q10: non-geographic uses "unknown code" error; plan F: its own reason | Plan wins |

Add one line at the top of the plan: "When a map or engine.md disagrees, this plan wins. The maps' Q answers count unless the plan says otherwise."

## 3. Interface gaps

Answer: not yet. E1 and S1 can start. The others need these definitions first.

1. **Layers (Swift).** `protocol PhoneParsing: Sendable` in Models, all calls synchronous, never throws, any thread. PhoneNormalizer and PhoneFormatter take a PhoneParsing in init. A small holder in Managers gives the shared engine. Call sites change from `PhoneNormalizer(catalog:)` to `PhoneNormalizer(phones:)`. I1 makes this change in all call sites in one commit, before I2 to I6 start.
2. **Thread and speed.** One JSContext behind a lock. Import parses 2,000 rows off the main thread (ImportClientsViewModel.swift:197) while a key press waits for the same lock: take the lock once per number, never per batch. Create the engine off the main thread at launch. PhoneFormatter.shown is called while drawing: keep a small cache (number to text).
3. **If the engine cannot load (iPhone).** parse returns `engineUnavailable`. Format falls back to plus and groups of three. Links still work (they need only the code list). A unit test covers it.
4. **Caret units.** Every index is a UTF-16 unit, 0 to length, in the text given. Swift turns them into NSRange or String.Index. A result caret never sits inside a pair of units.
5. **edit.** Needs the action and the old state:
```
edit({ text, start, end, replacement, action, country, chosen }) -> { text, start, end, country, isInternational }
action: insert | backspace | deleteForward | paste | autofill | cut | replaceAll
```
   - backspace with start == end removes the digit before the caret. deleteForward removes the digit after. On a separator, the nearest digit in that direction.
   - Composing text (marked text, isComposing): do not call edit until it ends. Then call replaceAll.
   - Undo: give back the old (text, caret) pair as it was. Do not format again.
   - Bad characters stay in the text. Nothing is dropped.
6. **country and chosen.** `country` = what the control shows, ISO code or null. `chosen` = true after the person picked it or a stored number set it.
   - Text with +: country changes only when the code has one country, or the area digits name one for sure, and `chosen` does not fit that code. If the code is shared and nothing fits, country = null and the control shows "+1" with no country name.
   - After a complete paste with +, the code moves to the control and the field shows the national digits. While the code is not complete, the + text stays in the field.
   - parse returns `country` = the chosen one when it shares the code; `metadataCountry` = what the library says.
7. **null country.** National text gives `noCountry`. Text with + parses as usual.
8. **Unknown country codes.** A code not in the list (old draft, "ZZ", lower case) becomes null. It is never replaced by another. AN, XK and other non-metadata codes: check by list, not by shape.
9. **kind** = fixed | mobile | fixedOrMobile | voip | personal. Nothing else on ok.
10. **isCanonical** = plus, first digit 1 to 9, ASCII digits, 7 to 15 in all, assigned code by longest match. Say if 800, 808, 870, 878, 881, 882, 883, 888 and 979 count as assigned. Suggested: yes for stored numbers and links, no for new input.
11. **format.** The text has no hidden marks. The screen adds LTR marks (PhoneFormatter.shown). Copy uses the bare text. null only when isCanonical is false. Empty text gives null, never "+".
12. **typing** = edit with replaceAll. Drop it, or say it is only for first display.
13. **Data not loaded yet (web).** parse may return `{ ok: false, reason: 'needsData', callingCode }`. Never an error to the person: the field waits, loads and parses again. `isReady(callingCode)`. If it fails twice: `engineUnavailable`, text kept, "try again".
14. **Loading rule (web).** Each load has a number. A result is used only if the text and country are still the same as when it began. Submit waits for it, with a busy button, once.
15. **Versions.** `versions() -> { engine, metadata, rules }`. All copies are tested for equal values. The wire never carries them.
16. **Saved state.** OnboardingDraft: new optional phone country; an old draft uses the country saved in it, once. Web draft stays v:1 with optional phoneE164; missing means go to "you".
17. **Confirmation.** `same(aText, aCountry, bText, bCountry) -> same | different | unreadable(first) | unreadable(second)`. Only `same` passes.
18. **Untouched stored number.** A flag in the form state, set false at the first edit. It skips parse and compare. Clearing and typing the same text again counts as touched.

Reason to words (the copywriter writes; one owner per side: PhoneFailureText and one web helper):
| Message | Reasons |
|---|---|
| (required or optional rule of the form) | empty |
| Number is not complete | incomplete (fits so far), tooShort |
| Number is too long | tooLong, inputTooLong |
| We do not know this country code | unknownCallingCode, nonGeographic |
| Choose the country | noCountry |
| Start with + and the country code | ambiguousPrefix, identityGuard |
| Remove the extension or extra text | extension, unsupportedText, multiplePlus, multipleNumbers |
| This number is not used in {country} | invalidForCountry, lengthNotUsed |
| This kind of number cannot be a contact | notAContactType |
| The numbers do not match | different |
| Could not check the number, try again | engineUnavailable |

## 4. Files in neither map

Names were searched in both maps and the plan. All paths start at the worktree root.

App, must be looked at:
| File:line | What it does | Slice |
|---|---|---|
| BelloHub/Screens/Alerts/Support/MailboxAlerts.swift:25,35,89-111 | Gives the Tell button the number on file and the typed one | I2 |
| BelloHub/Screens/Inbox/BookingRequest/RequestNextStepsRow.swift:48-50 | Builds a wa.me link itself | I2 |
| BelloHub/Screens/Inbox/BookingRequest/Support/UnverifiedRequestBadge.swift:16,29 | The number she compares with the WhatsApp sender | I2 |
| BelloHub/Screens/Appointments/NoShow/NoShowHistoryViewModel.swift:66,139,152-157 | Queues "allow online booking" by phone; tests only "not empty" | I2 |
| BelloHub/Screens/Onboarding/OnboardingViewModel+Ready.swift:80 and Screens/Shared/Readiness/ReadinessChecklist.swift:97 | "WhatsApp shown" depends on ClientWhatsApp.valid | I6 |
| BelloHub/Screens/BookingSettings/BookingSettingsContentView.swift:59 | Passes the sign-in phone | I2 |
| BelloHub/Screens/Account/AccountViewModel.swift:36,70 and Support/AccountRules.swift:37 | Sign-in phone row | I2 |
| BelloHub/Screens/Clients/Support/ClientFormFeedback.swift:28,53 | "needsPhone" feedback | I5 |
| BelloHub/Models/Import/ImportHeaderSynonyms.swift:35, ImportColumnMapping.swift:13, PhoneLabelClassifier.swift:10-23 | Find the phone column and the mobile label | I4 |
| BelloHub/Screens/Clients/Import/Rows/ImportPreviewRow.swift:26, ImportEntryRow.swift:54 | Show "no phone" | I4 |
| BelloHub/Models/Inbox/IncomingBooking.swift:20, WaitlistRequest.swift:22,59, BookingAttempt.swift:26; Models/Agenda/WaitlistEntry.swift:13 | Carry phones from the server | I2, expected no change |
| BelloHub/Models/Messages/ManualBookingRegistration.swift:18; Models/Booking/Publishing/PublishProfileRequest.swift:36 | Send phones to the server | I2, expected no change |
| BelloHub/Managers/Session/AuthUser.swift:12,29, SessionService.swift:84 | Sign-in phone, saved and read back | I6, expected no change |

Server, expected no change but not listed by name: firebase/functions/src/public/getPortal.ts:52, public/getFormLinkContext.ts:48, lib/bookingEmails.ts:62, owner/cancelBookingByOwner.ts:58,72 (writes marks by phone hash), config/smsRegions.ts (second list of calling codes, from regions.json).

Web: web/src/i18n/overrides/es-419.json:12,26 (phone words edited by hand; es-419 is derived, so new keys need a look here). web/tsconfig.json, web/vitest.config.ts, web/scripts/check-privacy.ts (blind to web/phone-engine/).

Tests and tools:
- BelloHubUITests/Support/Accessibility/AuditExceptions.swift:9 ("phonefield" covers ids by part of the name; new ids can be hidden from the audit).
- BelloHubTests/Fakes/FakePhoneLauncher.swift, FakeOnlineBookingSwitching.swift, FakeInboxRepository.swift; BelloHubTests/Support/InboxTestFactories.swift:13,45. Line 45 builds "+55119000" plus a number: 9 digits, not a real Brazilian phone.
- BelloHub/Managers/Inbox/UITestInboxFixtures.swift, SupportFiles/UITestSeeding.swift:14, Screens/Clients/Support/ClientsFixtures.swift, Screens/Appointments/Support/AppointmentFixtures.swift, Managers/Import/FixtureContactsImporter.swift:38 (seed numbers; map-ios says "DEBUG seeds" with no files).
- design/prototype/app/catalog.json:325,328; scripts/check-localization-sources.py:28 (file allowlist for the import region).
- web/test/e2e: focus-obscured, a11y, portal, perf, form-link, home-visits specs mention a phone or WhatsApp. Not read line by line.

Docs: docs/07-LOCALIZATION.md:55,981; docs/16-MARKETS.md:17,59,68,76; docs/04-ARCHITECTURE.md:51; docs/13-TESTING-QUALITY.md:137; docs/flows/choices-map.md:32; docs/flows/clients.md:191; DESIGN.md:484.

Looked at and not a phone: SocialHandle, LegalFileName, TimeZone*, UITestInboxRepository letter filters, PhoneMotionHandle.
Not checked: every string key in Localizable.xcstrings; real vault data; files that use other words for a phone.

## 5. Decisions A to M

| # | Holds? | Strongest objection, and what to do |
|---|---|---|
| A one JS engine | Holds, with a condition | It was never measured on an iPhone (engine.md:412). Memory on the Mac rose from 5.5 to 28.3 MB. It also breaks docs/07:55 and puts a lock under every phone on screen. Do P5.0e first, with a written limit and the fallback |
| B valid for new, shape for old | Holds | "Never disables an old contact" is too strong: a code that leaves the list, or an old +999 number, loses its link. Say it that way. The prompt wants that |
| C floor 7 | Holds in part | Both maps say 8. 7 lets more wrong text through where no metadata runs. 6-digit Austrian lines are still refused, so the prompt is not fully met. Needs the order server, web, app |
| D server: shape and code, new public input only | Holds | registerManualBooking is new input too and accepts +999. And "owner functions keep today's rule" is false once the floor moves. Reword |
| E 00 read as + everywhere | **Fails** | See section 0, item 1. It also goes against prompt 5.5 and P5.5. Use P5.5x |
| F contact types | Holds in part | Refused shared-cost and company numbers are used as public business WhatsApp or contact lines in some markets (not checked by market). Prompt asks for contacts "supported by the product". Keep for clients; decide apart for "WhatsApp for clients". The ZA 9-digit rule is a hand rule: allow it only with a fixture and a note of why |
| G shared code keeps her choice | Holds | Nothing is said when nothing was chosen. Then a library guess may be wrong (Isle of Man mobile says GB, engine.md 10.2). Show "+44", no country name. Never show US by default for +1 |
| H one control per form | Holds, wording fails | "starts with +" misses tel:+, fullwidth plus and hidden marks. P4.7b |
| I searchable list | Holds | D108 says push, not sheet. Web: a dialog in a dialog, and Enter in the search box can send the form (map-web section 5). Both need tests |
| J SwiftUI first | Weak | map-ios already says SwiftUI gives no marked text, no paste event and no control of undo. The try can cost a day and end in UIKit. Allow one hour, or go to the wrapper and write the gap in the file |
| K two web packs | **Fails as written** | Not built, not measured, breaks rule E (section 0, item 2). engine.md offers a better split: one small file per calling code, about 19 KB for a first screen (its own estimate). If 52 KB in one file meets the time limit, choose that: simplest and equal to the iPhone |
| L no rewrite | Holds, cost is hidden | The twin client also uses a free place (D42). "Stopped" and no-show marks do not follow. Deleting one leaves the other's server rows. A data request can become "numbers do not agree" and hide the Tell button (MailboxClientMatcher.numberAgrees). Write all four. Cheap help: show "looks like {name}" for her to confirm, never automatic (D82) |
| M canonical in draft, cache key by content | Holds | The key must not be made from the old ref: sealAndSend calls keep() late and puts the old envelope back (web/src/crypto/submit.ts:75). Check the key when reading, not only when clearing. If the engine cannot load, no canonical exists: the person must see "try again", not go back with no words |

Missing decisions: own code with no plus; mailbox compare with no plus (Q7); import extension and comma rule (Q8, Q9); edit when two clients share a phone (Q6); size limit; who owns the floor change; where the license is shown.
