# Phone map: booking web app (web/) and server (firebase/)

Source: worktree w6-photos, branch flow/w8-fix, commit e81d4897. Read only. Nothing was built or deployed.
Checked by running: `npx vitest run` on phone, digits-bidi-base64 and booking-machine tests: 3 files, 48 tests, all pass.
Short names: "canonical" = the stored form (+ and digits). "chunk" = a JS file the page loads later.
Paths are relative to . .
Line numbers are from this commit.

## 0. The main points

1. The web has one parser, web/src/lib/phone.ts:73. All five web phone forms use it. Nothing on the web formats while typing.
2. The server has one rule: `E164 = /^\+[1-9]\d{7,14}$/` (common.ts:51). It never repairs a number (API.md:163). Keep that.
3. No server proof is tied to the phone. E-mail proof = e-mail hash only. Device token = page + e-mail. So formatting cannot break a server proof. Only the client key proofTarget (machine.ts:137) breaks.
4. Two real bugs on "My data" (cached sealed envelope): an edit during sending can bring the OLD number back; a formatting-only edit makes a second request possible. See 2.4.
5. VerifyStep shows a BLANK page when the stored draft phone fails the parser (VerifyStep.tsx:54). Stricter rules make this reachable. Must fix.
6. The server must not make the shared E164 schema smarter. It also guards delete, no-show, stop and publish. A stricter rule would block deleting an old client. Make a second schema for new public input only.
7. Initial JS is 65.1 KB of 80 KB gzip. 14.9 KB is left. A full phone library must be a lazy chunk.
8. Best design for lazy loading: YouStep parses, then saves the canonical number in the draft in one step. Verify and submit read it. Then only the phone screens need the chunk.

## 1. Every producer and consumer

### 1a. Web library and component

| File:line | What it does | Now | Must change | Rule to keep | Tests |
|---|---|---|---|---|---|
| web/src/lib/phone.ts:73 normalizePhone | Text to canonical | trim, keep all digits, drop everything else; "+" or "00" = international | Replace with strict whole-input parser. Returns typed failures (incomplete, too long, unknown code, unsupported text, extension) | Accept 4 digit scripts; pure; same answers as app | test/unit/phone.test.ts (13 tests) |
| phone.ts:45 validateInternational | Length 8 to 15, preset lookup by calling code | Accepts +0..., +999...; +1 always uses the US preset lengths; unknown code passes | Use metadata | 15 max | phone.test.ts |
| phone.ts:59 validateNational | Min 6 national digits (line 62), then preset length | Non-preset country = code + digits (JP keeps 0, CA doubles 1) | Use metadata | No guessed DDD or ninth digit | phone.test.ts:46 locks "any plausible length" for FI; change it |
| phone.ts:33 stripTrunk | Drops a leading trunk prefix | Any leading 0; also after +44 | Metadata does it | IT zero kept | phone.test.ts:27 |
| phone.ts:78 "00" | 00 = international everywhere | Global | Only where metadata says 00 is the IDD; else ask for + | Today's BR 0055 test exists (phone.test.ts:11): keep for BR if metadata allows, else change the test knowingly | phone.test.ts |
| phone.ts:22 phoneRegion | Country code to rules | Preset, else calling code; unknown = '' | Metadata country; unknown = recoverable state | Business region stays separate | phone.test.ts |
| phone.ts:83 whatsAppDigits, :88 lastFour | Digits for wa.me; last four | Strip all nondigits. lastFour has no caller in src (only tests) | whatsAppDigits: validate, no cleaning. lastFour: remove or leave | wa.me wants no plus | phone.test.ts:72-78 |
| web/src/lib/whatsapp.ts:5 whatsAppUrl | Builds wa.me link | Strips; min 8; no max; accepts +0, letters, no plus | Accept only structural canonical (+, 1-9, total 8 to 15); else null | null already means "no button" (MessagePro.tsx:24); encodeURIComponent; manual send | e2e/whatsapp.spec.ts (existing flow). No unit test of the bad cases: add |
| web/src/lib/digits.ts:12 toAsciiDigits | 4 scripts to ASCII; Arabic decimal signs to . and , | Used by phone, OTP and other fields | Do NOT change. Put fullwidth plus and isolates in the phone layer | OTP, prices stay as they are | digits-bidi-base64.test.ts |
| web/src/lib/countries.ts:4 | Calling code table, 223 entries | Hand-written | Generate from pinned metadata | Names from Intl | phone.test.ts:83 |
| countries.ts:37 countryName | Intl.DisplayNames | Builds a NEW Intl.DisplayNames for each name AND twice per sort compare (Field.tsx:242). Thousands of objects | Build one per locale; cache names | Fallback to ISO code | phone.test.ts:93 |
| web/scripts/gen-regions.ts and src/lib/regions.generated.ts | Presets from BelloHub/Resources/Regions/regions.json | Has nationalLengths, trunkPrefix | Keep for business config. Stop using it to validate phones | One source with iOS | phone.test.ts:61 (strings of nines: replace) |
| web/src/components/Field.tsx:233 PhoneField | Country select + tel input | See section 5 | New component | Labels, dir=ltr, 44 pt | screen-reader.test.tsx:112; e2e rtl.spec.ts:68 |
| Field.tsx:282 | Digits to ASCII on every input event | Rewrites the value while typing | Skip during composition; keep caret | Accept 4 scripts | rtl.spec.ts:61 |
| web/src/styles/components.css:160 .input-phone, :20 | 36% / rest grid; RTL alignment | Never stacks | Stack at large text and 320 px | contrast, focus ring | e2e a11y, rtl |
| web/src/i18n/*.json bk5.phone, bk5.phoneCountry, bk5.err.phone, bk5.err.phoneMismatch, bk5.confirmPhone, bk9.attend.*, cl7.form.phone | Words | One error for everything: "needs your area code" (en.json:97), DDD for all countries (pt-BR.json:97), "country code required" (ar.json:109). Mismatch wording differs between bk5 and bk9 in pt-BR and ar | New keys per failure; copywriter + translator | 14 localizations; no SMS wording; each catalog 15 KB max (hi is 11.8) | npm run i18n |

### 1b. Web screens and state

| File:line | What it does | Now | Must change | Rule to keep | Tests |
|---|---|---|---|---|---|
| routes/booking/YouStep.tsx:52-54 | Local state; confirm starts as draft.phoneInput | Prefill on return only | Keep prefill. Confirm shares the country | Confirm stays independent while typing | booking.spec.ts:75; interaction.spec.ts:181 |
| YouStep.tsx:71-76 | Checks phone; compares digit strings | +55... vs national = mismatch | Compare canonical values | Confirm required | booking.spec.ts:82-93 |
| YouStep.tsx:85 | Focus first aria-invalid | Select has no aria-invalid, so it lands on the number: good | Keep | One error at a time where useful | booking.spec.ts |
| YouStep.tsx:89-90 | Dispatches setDetails with raw text | Raw + country, no canonical | Also save canonical, all in one event | Nothing clinical in storage | booking-machine.test.ts |
| YouStep.tsx:91-104 | Trusted device or new e-mail code | Every submit asks for a new code (no check of an existing proof) | No change | D46, D58 | verify-fallback.test.ts |
| routes/booking/VerifyStep.tsx:42,54 | Re-parses the draft; null if bad | Blank page if bad | Use draft canonical; bad = go to "you" | E-mail code only | verify-fallback.spec.ts |
| VerifyStep.tsx:79,100 | proofTarget at success; saves new e-mail | Passes the raw phone through | Pass canonical too | New e-mail voids proof | verify-fallback tests |
| routes/booking/submit.ts:39,50 | Builds createBooking | Re-parses raw text at send | Use canonical from draft, structural check | Fails to "you" (submit.ts:101) | verify-fallback.test.ts:149 |
| app/booking/machine.ts:31-32,137,209,294 | Draft, proofTarget, setDetails, hasDetails | Raw text only | Add phoneE164; proofTarget = phoneE164 + e-mail | Name edit keeps proof; real change voids it | booking-machine.test.ts:81 |
| app/booking/store.ts:39-40 | Reads draft from sessionStorage | Country not checked | Check country is offered; canonical by regex; old drafts (no canonical) keep text and go to "you" | Draft v1 must still load | booking-machine.test.ts:129 area; hold.spec.ts:54 |
| app/booking/recall.ts | Result after reload | No phone or e-mail kept | No change | Keep it phone-free | booking-recall.test.ts |
| routes/booking/WaitlistSheet.tsx:41,49,75 | Waitlist | No confirm field; button busy but no early return in submit | New field; block a second submit (Enter) while busy | No code asked; no new confirm field | booking.spec.ts:148; e2e-local/waitlistOffer.spec.ts |
| routes/manage/ManagePage.tsx:102-104, 173-200, 415-445 | Fills a missing phone | Digit compare; confirm has no dir=ltr; no focus on error; no busy guard at the start | New field; canonical compare; dir; focus; busy guard | Optional; only when missing (WEB-12) | manage.spec.ts:45 (checks e-mail only; add phone) |
| routes/data/MyDataPage.tsx:166,178,190,221 | Sealed data request | See 2.4 | Fix envelope key | Sealed; no storage in sealed routes (check-privacy.ts) | sealed.spec.ts:285-364; security.spec.ts:203; sealAndSend.test.ts |
| crypto/envelope.ts (DataRequestPayload.phone) and crypto/seal.ts | Payload shape | String, not checked | No change | schema 1 | crypto vector tests |
| api/types.ts:192,246,267; api/client.ts:83 | Request types | string | No change | E164 on the wire | api.test.ts |
| api/types.ts:92,294,391,433,471; api/parse.ts:135 | Her WhatsApp number | Optional string, not checked in parse.ts | Leave; whatsAppUrl guards | Absent = calm line, no dead button | api.test.ts, whatsapp.spec.ts |
| Callers of whatsAppUrl: BookingHome:79, FindPage:30, ReviewStep:55,93, VerifyStep:59 (checks presence, not validity), ManagePage:147, CancelPage:95-96, ReschedulePage:139, CheckInPage:211, IntakePage:213, CustomFormPage:240, RebookPage:140, MyDataPage:226 | Links to her | ok | VerifyStep:59 must also need a valid link, else it offers WhatsApp with no link | Manual link | whatsapp.spec.ts, verify-fallback.spec.ts |
| where.ts:67-73, PlaceCard.tsx:49 | Text depends on "has number" | Presence only | Same note as above | - | home-visits.test.ts |

Other tel inputs: only PhoneField and the two confirm TextFields (YouStep:131, ManagePage:431). OTP uses its own CodeField (Field.tsx:198): do not touch. index.html has `format-detection telephone=no`. No `tel:` links in web/src (the search found none).

### 1c. Server

| File:line | What it does | Now | Must change | Rule to keep | Tests |
|---|---|---|---|---|---|
| contracts/common.ts:51 | E164 regex | 8 to 15 digits, first 1-9 | Keep as "structural". Add NewPhone = E164 + assigned calling code | Never repairs | publishedWhatsApp.test.ts:47; contracts.test.ts |
| contracts/public.ts:116 | createBooking client.phone | E164 | NewPhone | Closed schema (D45) | createBooking.test.ts |
| public.ts:192 | findBookings phone (dormant SMS) | E164 | No change | Dormant | not checked in detail |
| public.ts:216 | joinWaitlist phone | E164 | NewPhone | No verification | deletion.test.ts:84, verifyFallback.test.ts |
| public.ts:285 (in), 291 (out) | confirmPresence | E164 | in: NewPhone. out: stay E164 | Fill only (D82) | phoneHint.test.ts:135,142 (e-mail fill only); add phone cases |
| public.ts:236,381,404 | Her whatsappE164 in answers | E164 | No change | Old profiles readable. Outputs are checked only in tests/emulator (invoke.ts:54) | publishedWhatsApp.test.ts |
| contracts/profile.ts:133 | publishProfile whatsappE164 | E164 | No change | A refused number refuses the WHOLE publish | publishedWhatsApp.test.ts |
| contracts/owner.ts:45,56,234,280,290,331,399 | reserveRegistration(s), registerManualBooking, markNoShow, setOnlineBookingStopped, portal rebook client, deleteClientServerData | E164 | No change (old clients must work) | Deletion always possible | registrations, deletion, noShowSignal, manualBooking (audit) tests |
| lib/emailProof.ts:12; lib/crypto.ts:13 | Phone hash = HMAC of the exact string | Any byte change = another person | No change | Never reindex | libraries.test.ts:111 |
| lib/bookingCreate.ts:104-137,165-188,217,291-330 | Rate, contact, proof, fingerprint, stored phone, phoneUnproven | Uses the sent string | No change | D32, D42, D82 | createBooking, phoneHint, verifyFallback tests |
| lib/contacts.ts | contacts/{uid}_{hash}: registered, marks, stop, e-mails | By hash | No change | No phone text | phoneHint, registrations |
| lib/registrations.ts:48,79 | Free-limit count by client id or phone hash | By hash | No change | Same phone counts once | registrations.test.ts:97 |
| lib/bookingAttempts.ts:17 | Note of a paused try | id from hash | No change | - | noShowSignal tests |
| lib/trustedDevices.ts:83 | Stores the phone hash at issue | Used for gate and deletion | No change | Not a proof of phone | verifyFallback.test.ts |
| public/joinWaitlist.ts:31,47 | Entry id includes hash | Same person/service/range = one | No change | - | above |
| public/checkBookingGate.ts:36 | Asks about the device's hash, never a typed number | ok | No change | Cannot test numbers | gate.test.ts |
| token/confirmPresence.ts:54-57 | Fills missing phone + hash | Never replaces | No change; see Q6 | D82 | phoneHint.test.ts:135,142 fills an E-MAIL only; no server test found that fills a phone: add |
| owner/registerManualBooking.ts:74-99 | Writes phone + hash; update replaces them | Old contact row keeps its marks | No change | Marks do not move | test/audit/manualBooking.test.ts |
| owner/markNoShow.ts:30, setOnlineBookingStopped.ts:20, deleteClientServerData.ts:24, lib/deletion.ts:60,81,102 | Act on a hash | Exact string | No change | Accept historic strings | deletion.test.ts, phoneHint.test.ts |
| respondBookingRequest, cancelBooking(ByOwner), restoreBookingByOwner:72, submitSealed:65, getFormContext:33, getBooking:35 | Use the hash stored on the booking | ok | No change | - | ownerBookings etc. |
| getBooking.ts:73 | hasPhone = length > 0 | ok | No change | Value never sent | manageBooking.test.ts |
| jobs/sendReminders.ts:129, messaging/WhatsAppCloudProvider.ts | Dormant WhatsApp send | Off | No change; stays off (D57, D68) | - | messaging.test.ts |
| auth/FirebasePhoneVerifier.ts, createBooking.ts:24, findBookings.ts:33, http/callable.ts:85, lib/account.ts:15 | Dormant SMS path | Off in the page (D46) | No change | - | createBooking.test.ts:77 |
| lib/log.ts:52 | Redacts /^\+?\d{7,15}$/ | Formatted text with spaces is not caught by this, but unknown fields are dropped (scrubFields) | No change | No phone in logs | libraries.test.ts:218 |
| firestore.rules, storage.rules, firestore.indexes.json | - | The search found no phone-format rule. Clients do not write these | None | - | rules tests |
| API.md:155,163,345,435,445,491,661,861,937 | Text of the contract | "8 to 15 digits" | Add NewPhone | - | contracts.test.ts |
| scripts/seed.ts:53; test fixtures | Synthetic numbers | ok | Check they pass NewPhone | Synthetic only | - |
| web/test/mock-server/api.ts:231,656,754,796,863 | Mock server | Own regex copy. confirmPresence (796) REPLACES a phone and checks nothing: differs from the real server (D82). Fingerprint (644) is the whole request, stricter than the server | Align: use structural + calling-code check; fill only; same 6-field fingerprint | Mock must not lie | all e2e |

## 2. The path of a number

### 2.1 Booking
Type (Field.tsx:282) > YouStep state > setDetails (raw) > sessionStorage bh.draft.{slug} > e-mail code > submit.ts:39 parses again > createBooking.
Server order: schema > IP rate > peek e-mail proof or device > phone and owner rates > transaction: replay check, proof, contact by hash, pause, slot, approval, write booking.

proofTarget = country | raw text | e-mail (machine.ts:138).
- FORMATTING-ONLY BREAKS IT: "11987654321" > "(11) 98765-4321", or national > +55 form, or another country chosen beside an explicit + number. Result: proof dropped in setDetails (machine.ts:217). She is sent back to the code.
- In practice Bk-5 always sends a new code anyway (YouStep:101). So the loss shows only when she then goes forward by URL or history. Still fix it.
- Fix: key = canonical + e-mail. No canonical = no proof kept.
- A REAL change (another canonical, another e-mail) must still drop it. Today it does. Keep the test at booking-machine.test.ts:81.
- The proof is in memory only. A reload loses it. Keep.

Must not happen: an old canonical stays after the visible text changed. With the fix, the draft changes only in setDetails, all fields together, after a successful parse at submit. A failed submit must not dispatch. A late parse (chunk loading) must be tied to the text it read; drop the result if the text changed.

### 2.2 Idempotency (booking)
- Server fingerprint includes client.phone (bookingCreate.ts:136), not the e-mail or the name. Canonical in, so FORMATTING does not change it. Good.
- The key is kept in the draft and NOT renewed by setDetails. After a lost answer:
  - same canonical number: replay, same booking (needs the same or a fresh e-mail proof). Good.
  - REAL phone change: CONFLICT (bookingCreate.ts:152), shown as a generic server error (errors.ts:44). The first booking still exists with the old number. This does not book twice, but it is a dead end for that draft.
- Do not renew the key on a phone change by itself. A new key could book a second time slot. Keep CONFLICT and improve the message only if cheap (Q5).
- If a deploy changes the canonical form of the same text between two tries (for example JP 090), the retry is a CONFLICT. Rare. Accept.

### 2.3 Waitlist
Server id = owner + hash + service + days (joinWaitlist.ts:47). Formatting: same entry. Another number: new entry (right). No idempotency key needed. Rate: 3 per day per phone.

### 2.4 My data (sealed request)
Cached envelope in a ref. Any onChange of name, phone, country or note sets it to null (MyDataPage.tsx:220-222).
- FORMATTING-ONLY BREAKS the retry: the envelope is thrown away, a new itemId is made. After a lost answer she sends a SECOND request. With as-you-type formatting this gets easier.
- A REAL CHANGE CAN FAIL to invalidate: fields stay enabled while sending. Edit during sealing (the seal chunk is still loading): onChange sets null; then sealAndSend calls keep(oldEnvelope) (crypto/submit.ts:75) and puts the OLD number back. If that send fails by network, the next tap sends the old bytes (MyDataPage passes envelope.current).
- Fix: keep { envelope, key } where key = JSON of kind, canonical, name.trim, note.trim. Reuse only when the key of the new submit is equal. Same key = same bytes. This handles both bugs. Also return early in submit when busy.
- keyMismatch logic (WEB-09) must stay as it is.
- The server stores by itemId and ciphertext; it never sees the phone. The app matches name + phone as a hint (SEC-04, D82).

### 2.5 Manage and contact confirmation
/m/{token}: the phone fields show only when hasPhone is false (ManagePage:415). Server fills, never replaces (confirmPresence.ts:54). A second call with another phone is silently ignored; the answer returns the stored phone, but the page ignores it.
All server producers require an E164 phone (create, manual, rebook by portal), so hasPhone=false looks like old or test data only. Not checked in production data.
Proof here = the link token. Formatting does not matter.

### 2.6 Manual bookings
App > registerManualBooking: phone + hash written. A phone edit on an existing booking replaces both and leaves the old contact row alone. So marks, stop and e-mails do not move. Keep. The app must send only on a real canonical change (Swift side; not checked here).

### 2.7 Publish
publishProfile carries whatsappE164; absent = removed. The app drops values that fail 8..15 (ClientWhatsApp.swift:44). A stricter server rule here could refuse her whole page. Keep structural.

### 2.8 Hash, registrations, no-show, stop, deletion
All use HMAC("phone", exact string). One canonical string = one person-hint row per professional.
- Formatting cannot change a hash, because only canonical reaches the server.
- A new parser CAN change the canonical for the same typed text. Known: JP +8109012345678 > +819012345678; CA +1 1416... > +1416.... Then the server sees a new phone: counts toward the 10 again, old marks and stop do not apply, "delete client" with the app's old stored string removes only old rows.
- No migration (owner limit). So: the app keeps sending the OLD stored string for an untouched client. deleteClientServerData also takes bookingIds, so bookings made under a new string are removed if the app knows their ids.
- Deletion does not remove waitlist or contact rows of the other string. Accept and write it down.
- BR, PT, US, ES etc. ordinary numbers keep the same canonical. Add a "no drift" test: for valid preset examples, old result = new result, or the line is listed as a known fix.

### 2.9 Trusted device
Browser key: page + e-mail (lib/trustedDevice.ts:36). Server: slug + e-mail hash; phoneHash only for the gate and deletion.
- Formatting: no effect.
- Real phone change: the token stays valid. That is right: it proves the e-mail only. The server then checks if this e-mail belongs to THAT phone's contact (bookingCreate.ts:183); if not, new client + phoneUnproven. Nothing to change.

### 2.10 One more hole
- VerifyStep:54 returns null for a bad phone; allowedStep only checks "not empty" (machine.ts:294). Blank page. Fix: hasDetails needs phoneE164.
- submit.ts:101 goes to "you" with no message. Fix: YouStep shows the local error on arrival when there is text but no canonical.

## 3. The E164 schema

Copies of the 8 to 15 rule:
1. Source: firebase/functions/src/contracts/common.ts:51.
2. Generated: firebase/functions/contracts/schemas.json, 17 places (299, 321, 381, 828, 1018, 1222, 1723, 2123, 2376, 3092, 3184, 3874, 4033, 4786, 5102, 5163, 5518). Made by `npm run gen:schemas` (scripts/generate-schemas.ts). Test: contracts.test.ts:74.
3. Byte copy: BelloHubTests/Resources/ServerContract/schemas.json, 17 places. Made by scripts/sync-server-contract.sh (--check fails on drift). Read by BelloHubTests/Support/ServerContract.swift.
4. Web mock: web/test/mock-server/api.ts:231.
5. Web: phone.ts:46-47, phone.ts:62 (national 6), phone.ts:65, whatsapp.ts:8 (8, no max).
6. Swift: PhoneNormalizer.swift:45-46 and :59, MessageLinks.swift:25, PhoneLauncher.swift:21, ClientWhatsApp.swift:44, PhoneFormatter+Bundle.swift:15. Swift wire models send plain strings (no regex found).
7. Text: firebase/functions/API.md:155.
8. Firestore/Storage rules: none found.
9. Other: lib/log.ts:52 is already 7..15.

What a floor of 7 would break:
- Old app builds: no call/WhatsApp link, raw display, and WhatsApp-for-clients not published for a 7-digit number. No crash expected (not run).
- Order matters: server first, then web, then app. Otherwise the client accepts and the server refuses.
- Both JSON copies and the mock must change together or tests fail.
- A weaker shape check lets more wrong text through where no metadata runs (server, links).
- Hash, limits, rules: no effect.

Who needs less than 8? From memory, to confirm against the pinned metadata: only places like Niue (+683), Saint Helena (+290), Tokelau (+690), which the web does NOT offer, and the very short end of Austrian, German or Luxembourg fixed lines. Short Austrian fixed lines are refused today by the preset lengths (9 to 12 in regions.json), not by the floor of 8: fixing the parser fixes most.

RECOMMENDATION: keep 8 to 15. Add a generator test that fails if any offered country has an example number (fixed or mobile) under 8 digits in the pinned metadata. If that test fails, change the floor to the smallest value found, in one commit, over all of the list above. Remove the extra "6 national digits" rule (phone.ts:62), which metadata replaces.
Add a second schema, do not change the first:
- E164 (structural): all owner input, all output, publish.
- NewPhone = E164 + calling code is assigned: only public.ts:116, 216, 285. Do it with zod refine plus a generated list, so schemas.json keeps the same pattern and the Swift copy does not change. (zod refine is not exported to JSON schema: verify with contracts.test.ts.)
- Do not put number-plan validity on the server. Metadata ages and old apps would be refused.

## 4. Bundle budget, CSP, splitting

Measured in: web/scripts/check-size.ts (run by `npm run build`): initial JS 80 KB, CSS 15, seal chunk 60, each language or legal file 15, all gzip. Other lazy chunks are printed but have NO budget (line 53). So add one for the phone chunk.

Existing build web/dist of 2026-12-03 03:18 (older than the last copy commits of 11:16, so a few bytes off), gzip -9:

| File | gzip | Budget |
|---|---|---|
| index-*.js (all initial JS) | 66,667 B = 65.1 KB | 80 KB (14.9 left) |
| style-*.css | 7.9 KB | 15 |
| seal-*.js (lazy) | 13.5 KB | 60 |
| hi catalog (largest) | 11.8 KB | 15 |
| ar / de / fr / en catalogs | 11.1 / 10.6 / 10.4 / 9.1 KB | 15 |

Docs give older values (48 to 58 KB). The page has grown about 17 KB since October 2026.

Splitting today: three kinds of lazy file: languages (i18n/index.ts glob), legal text, and the seal chunk (crypto/submit.ts:21). ALL routes are in the one initial file (App.tsx imports them all).

Cost of libphonenumber-js, from its README: about 65 kB code + 80 kB "min" or 145 kB "max" metadata. The README does not say if gzip; I think it is minified size. "min" checks length only. Digit rules and type need "max". So "max" data is needed. Gzip size was not measured (no install allowed). My guess, unproven: 35 to 60 KB gzip. It does not fit in 14.9 KB.

Recommendation:
- One lazy chunk "phone-*" = library core + pinned metadata, loaded by import(). Budget 60 KB gzip, checked in check-size.ts by a marker string. Report raw, gzip, and slow-4G load time.
- Start loading when Bk-4 is open (idle) so Bk-5 is ready. Load on opening the waitlist sheet, on My data, and on ManagePage only if hasPhone is false.
- Initial bundle gets only: wrapper, country list (codes + calling codes, about the size of today's table), structural check for links. Target: under +3 KB.
- If loading fails: typing still works as plain text, no mask. Submit tries the load again; if it fails, show a local "try again" error. Never send unparsed text.
- Compatible browsers: build target is chrome87/safari14. Check the library's output against it.

CSP (hosting.json and firebase.json, kept equal by hostingConfig.test.ts:56): script-src 'self', connect-src 'self', default-src 'none', trusted-types 'none'. A same-origin import() works (the seal chunk does). No worker (no worker-src), no eval, no CDN. Importing metadata as a JS module avoids a fetch. No CSP edit needed. The lazy chunk has no SRI (only entry script and css do, vite-integrity.ts); its hash is in .well-known/bellohub-build.txt.
check-privacy.ts allows the dependency (it bans only Firebase) and bans absolute URLs in src.

## 5. PhoneField today (Field.tsx:221-294)

- Events: select onChange gives (country, text). Input onInput gives (country, ASCII text). One parent callback. No blur, paste or beforeinput handling.
- Controlled value: when the ASCII text differs from the DOM text, Preact writes the value again and the caret can jump to the end. Today only for non-ASCII digits; with a mask, always. Need: count digits before the caret, format, restore in useLayoutEffect.
- Backspace over a separator must remove the digit before it. Undo: writing the value by code clears browser undo history in some engines (not tested). Safer option: format only when the caret is at the end, and on blur; leave middle edits alone.
- IME: no isComposing check. A Japanese or Hindi keyboard composing digits gets rewritten mid-composition. Need: do nothing until compositionend.
- dir: input dir="ltr"; RTL aligned by CSS (components.css:20). Select follows the page; "(+55)" inside an Arabic option is not isolated. Wrap with LRI/PDI (lib/bidi.ts isolateLtr). Manage confirm has no dir.
- Autofill: tel-national on the number, none on the country. Browsers may still fill a full +number: parse it as international and set the country when the code gives one country, or keep the chosen one when it shares the code. Add autoComplete="tel-country-code" only if tests show it helps. Confirm fields have no autocomplete.
- A11y: role=group with a span label; the label is not tied by "for", so a tap on it does not focus. No hint slot. Error has role=alert. aria-invalid only on the number. The country is a bare select with a 36% column: long names are cut.
- Country list: default country, the 24 presets, then the other countries sorted by Intl.Collator. Text "Name (+code)". 223 options. Not searchable (except type-ahead). Same list again for each field.
- Missing against libphonenumber regions (my list is from memory): AC AX BL BQ CC CX EH GG IM IO JE MF MP NF NU PM SH SJ TA TK WF YT. Shared codes inside the table: +1 (24 countries), +7 (RU, KZ), +39 (IT, VA). +44 only GB; +358 only FI; +47 only NO.

Where a searchable list fits: the existing native <dialog> Sheet (components/Sheet.tsx), in the style of LanguageSheet, with a search field and lib/choiceSearch.ts (filterChoices; it ignores accents; threshold 8). Search by name, code, and "+55" or "55". Button shows "+55" with the country name in its accessible name ("Country: Brazil, +55").
Watch out:
- WaitlistSheet and MyData are already inside a <dialog>; the list becomes a dialog on top. showModal nests, but test focus return and Escape.
- The list would sit inside the <form>. Enter in the search field would submit the booking form. Stop it. Give every list button type="button".
- 223+ rows: render rows only when open.
- Alternative: keep the native select (best on phones, zero work for a11y) and only show "+55" on top. The request allows "native picker or searchable sheet". Select has no search on iOS. I recommend the sheet.
- Other e2e tests use fill() on testId "phone" and friends: keep the testIds (phone, confirm-phone, wait-phone, attend-phone, request-phone) and phone-country. fill() sends one input event with the whole text: formatting must handle it.

## 6. Risks and open questions

| # | Question | Recommended answer |
|---|---|---|
| Q1 | Library or own rules? | libphonenumber-js/core, exact version pinned, "max" data, always extract:false and our own strict character gate first. The gate handles fullwidth plus, isolates, tel:, extensions, multiple +, max length (about 40 chars) |
| Q2 | Same rules on iOS? | iOS plan must use the same metadata version; shared JSON fixtures decide. Swift choice not checked here |
| Q3 | Server uses the library? | No. Structural + assigned calling codes, generated from the same snapshot |
| Q4 | Floor 7? | Keep 8 unless the metadata test fails (section 3) |
| Q5 | Phone changed after a lost answer = CONFLICT | Keep the key. Do not risk a double booking. Add a server test for "same key, other phone = CONFLICT" and "same key, same phone = replay". Better text: separate task |
| Q6 | confirmPresence fills a phone without setting phoneUnproven | Do not change here (contract change). Note it: it fills only a missing phone on a booking she or the client already owns. Ask for a D82 review |
| Q7 | 00 prefix | Accept only if the chosen country's metadata has 00 as IDD. Else ask for +. Keep BR 00 only if the metadata supports it |
| Q8 | Old draft in sessionStorage | Keep v:1; missing canonical = go to "you" with text kept |
| Q9 | Country list | 223 today + territories that have 8 or more digits; take from metadata. Leave out AC, IO, NU, SH, TA, TK while the floor is 8 |
| Q10 | Non-geographic numbers (+800, +883, satellite) | Refuse as new contact with the "unknown code" error; old stored ones still work in links |
| Q11 | Should the "you" step skip a new code when the proof still fits? | No. It would change the flow. Out of scope |
| Q12 | Version skew: server deployed before web | NewPhone refuses only what the new web refuses. An old open tab sending an unassigned code gets INVALID_ARGUMENT (generic message). Accept |
| Q13 | "WhatsApp number" label on a phone field (en.json:103) used in booking, waitlist and manage | Copywriter decides. Do not add a WhatsApp check |
| Q14 | Public caller can send any valid number | Same as today; phone stays a hint (D82). Rates stay |
| Q15 | Canonical drift for old JP/CA rows | No migration. Document. No-drift test for valid preset examples |
| Q16 | "Valid" number or only "possible" length? | My pick: the web requires "valid" for every country; the server checks only shape and calling code |

## 7. Proposed slices (files do not overlap)

Slice A: engine and data (first)
- web/src/lib/phone.ts (kept as the thin wrapper) and new web/src/lib/phone/*, countries.ts, whatsapp.ts, lib/regions use, new generator web/scripts/gen-phone.ts (writes the web country list, the shared fixtures copy, and firebase/functions/src/lib/callingCodes.generated.ts), web/package.json + lock, web/scripts/check-size.ts, scripts/check-privacy.ts only if needed, shared fixture JSON (one file, also for Swift).
- Tests: phone.test.ts rewritten over fixtures (24 markets, CA JP FI NL, shared codes, all table rows of the request section 3), new whatsapp.test.ts, example-length test (floor 8), no-drift test, 1,000-char paste time bound, load-failure test. digits-bidi-base64.test.ts unchanged.

Slice B: PhoneField and words (after A's interface is agreed)
- web/src/components/Field.tsx (remove PhoneField), new components/phone/{PhoneField,PhoneConfirmField,CountrySheet}.tsx and a pure caret helper, styles/components.css, web/src/i18n/*.json (copywriter + translator, derive-locales), screen-reader.test.tsx.
- Tests: unit for caret (insert, delete at separator, replace, paste, clear, composition), list search in en, pt-BR, ar; Playwright component cases in Chromium and WebKit: RTL, 320 px, 200% text, Increase Contrast, keyboard only, nested sheet.
- Language catalogs are owned by this slice only.

Slice C: screens, state, proof, sealed envelope (after A; B for the component)
- YouStep, VerifyStep, WaitlistSheet, ManagePage, MyDataPage, submit.ts, app/booking/machine.ts, store.ts, test/mock-server/*, e2e specs (booking, manage, sealed, rtl, hold, verify-fallback, interaction, flows.ts), booking-machine.test.ts, verify-fallback.test.ts, sealAndSend.test.ts, web/scripts/screenshots.ts, docs/10-WEB-BOOKING.md.
- Tests: formatting-only keeps the proof; another number or e-mail drops it; old draft loads; bad draft goes to "you" (no blank page); confirm national = international; My data: edit during sending never sends the old number, formatting-only retry sends the same bytes; double tap; reload and back; late chunk result ignored; chunk failure; no request leaves our origin; attend phone canonical reaches the mock.

Slice D: server (independent; needs only the generated calling codes from A)
- firebase/functions/src/contracts/common.ts and public.ts, API.md, scripts/seed.ts and test fixtures if needed, contracts/schemas.json + BelloHubTests/Resources/ServerContract/schemas.json (only if the floor changes).
- Tests: contracts.test.ts cases (+0, +999, 7 and 16 digits, letters, spaces, fullwidth refused; historic odd numbers still accepted for delete, no-show, stop, publish, registerManual); createBooking.test.ts idempotency by phone; joinWaitlist same entry; phoneHint and deletion unchanged and green; a test that an owner function accepts an unassigned but structural number. Run with scripts/test-firebase.sh (demo emulators).

Order: A > (B and D together) > C. Deploy is not part of this work.

## Not checked
- Gzip size of any phone library; real browser caret, undo and autofill behavior; Playwright runs; production data; Swift callers beyond the lines named here; libphonenumber metadata itself (section 3 and the missing-country list are from memory); service and emergency short codes on the server; whether zod refine appears in JSON schema output.
