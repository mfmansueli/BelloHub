# docs/store: App Store Connect drafts (S12)

What a human pastes into App Store Connect for H14. Rewritten in wave 5 ST-01 (2026-11-27) by bellohub-marketing-writer,
English first, then each market (D65 order: en, en-GB, pt-BR, then the rest; notes in `docs/agent-notes/w5-st1.md`);
no native review yet (D41: no human language review before launch, so read them once in the languages you know).

| File | Contents |
|---|---|
| `app-privacy.md` | App Privacy answers, data type by data type, and the privacy manifest explained |
| `en.md`, `en-GB.md` | English first: the main market and the master of every text (D65, `docs/16-MARKETS.md`); the record's primary language is English (U.S.) |
| `pt-BR.md` | Brazil, second (D65) |
| `pt-PT.md`, `es.md`, `es-MX.md`, `it.md`, `fr.md`, `de.md`, `tr.md`, `id.md`, `hi.md`, `ar.md` | Every other storefront localization. `es-MX` is App Store Connect's "Spanish (Mexico)" and also serves Latin America (the app's `es-419` is derived from it) |

Each file has the name (≤ 30 characters), subtitle (≤ 30), keywords (≤ 100, comma-separated with no spaces, words not
repeated from the name or subtitle, no duplicates), promotional text (≤ 170, editable without a new build), the
description (≤ 4000), "What's new" (App Store Connect asks for it only from the first update; keep the 1.0 text for
1.0.1 or the launch e-mail), the TestFlight "What to test" notes, the Bello Hub Pro localization (group name, display
names ≤ 30, description ≤ 45) and ten screenshot captions (1.0). Every length was computed by script when the files were
written; the counts are in the files. If you edit a field, recount (App Store Connect shows the counter). The keyword
field keeps Latin commas in every language, Arabic included (App Store Connect's separator).

Rules the texts follow:

- Copy rules of `docs/06-PRIVACY-SECURITY.md` section 12: "Your records stay on your iPhone" (and in its backup; "your
  iCloud" now that iCloud sync ships at launch, D102),
  "Bello Hub can't read your clients' health forms", "encrypted"; never "GDPR compliant", "unhackable" or an absolute
  claim about Apple or iCloud.
- Only features of the build under review. The 1.0 texts (2026-12-11) describe the build that closes the master build plan
  (W8) and list each claim with its source in `en.md` ("Claims and where they rest"). Not claimed: voice notes, dictation,
  AI, the client check-in and "my data" pages, approving a new device. "How did it go?" is a To send message.
- Pro is named wherever a Pro feature is (App Review 2.3.2): the Forms and consents section, the Pro paragraph and the
  consent screenshot's mark.
- No other company's name in the listing (App Review 2.3.7): the client's chat, not WhatsApp or Messages; posts, not
  Instagram. Apple's own (iPhone, iCloud, Apple Calendar, Face ID, Photos) stay. The TestFlight notes are not public.
- Product rule 1: no payments, no invoices; the only charge is Bello Hub Pro, described with the auto-renewal sentence
  Apple expects (first 10 clients free, D42; no trial).
- The description opens with the approved marketing phrase in that language (`docs/MARKETING.md`, 2026-10-11); it is a
  line of tone, not a feature claim.
- Terms in each language follow `docs/strings/glossary.csv` and the screen names the app shows (More > Booking page,
  More > Account > Delete account, Alerts).

Open before submission (updated 2026-11-26; the rewrite of the 14 files is wave 5 ST-01, the release work ST-02):

1. ✅ URLs (wave 5 AX-S, D96): the descriptions link `https://bellohub.app/terms` and `https://bellohub.app/privacy`
   (the old `/legal/terms` and `/legal/privacy` keep working). App Store Connect fields: **Support URL**
   `https://bellohub.app/help`, **Privacy Policy URL** `https://bellohub.app/privacy`, **Accessibility URL** (the
   Nutrition Labels) `https://bellohub.app/accessibility`. Live after the next hosting deploy to dev.
2. Screenshots per localization (`LocalizationScreenshotUITests` produces the raw material), after the final UI (R4).
3. ✅ ST-01 (2026-11-27): the 13 localization files are true to the launch build (no backup key as a feature, D63;
   health forms filled in before the visit; the link `bellohub.app/<name>`; neutral keywords, LANG-01). ✅ ICL
   (2026-11-27, D102): iCloud sync is on at launch, so the description and the TestFlight notes say the records stay on
   the iPhone and in her iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account; TestFlight
   gained step 7 (a second iPhone with the same Apple Account); pt-BR opens with the owner's line (D105a). Swapped
   sentences: `docs/agent-notes/w5-st1.md` §3, notes `docs/agent-notes/w5-icl.md`. These texts are true only with the
   LP-08 build: do not paste them into App Store Connect before it is the build under review.

## 1.0 listing (2026-12-11, branch copy/track-masters)

The 13 files were rewritten for the build that closes the master build plan (W8): the English master first (`en.md`,
with the claim table), then each market adapted from it. Against ST-01:

- Subtitle: the consents join the calendar and the records (en "Calendar, records & consents"). pt-BR names the
  anamnese instead, its own version (`docs/MARKETING.md`, "In the store drafts").
- Keywords changed in en, en-GB, pt-BR and pt-PT only (no word of the new subtitles repeated); the others stand.
- Promotional text: the client's question stays and the health form joins it.
- Description, new: To send, services by category with options and packages, home visits, the page preview, posts, a
  Forms and consents section that says what is Pro, and a Pro paragraph that names what Pro opens (the three benefits of
  the Pro screen, D178). Out, to stay under 4000 characters in the longest languages (fr 3,981 / 4000): the accessibility
  paragraph (the Accessibility URL stays in the links; the Nutrition Labels carry it only once they are declared, item 3
  below), "No money in the middle", the
  24-hour editing line and Undo. The health form's name follows the glossary now (LANG-33: pt-BR, pt-PT, es, es-MX, it,
  fr no longer say ficha, scheda or fiche for it).
- "What's new" for 1.0 names the new features; App Store Connect asks for it only from 1.0.1.
- Kept as they were: the names, the opening phrase, the hook, who it is for, the privacy lines, the Pro legal sentences,
  the links, the TestFlight notes (marked pre-W5) and the subscription localization.

### Screenshots for 1.0

Ten per localization, 6.9-inch iPhone portrait (1320 × 2868; App Store Connect scales them down), in the order of each
file's caption table; the caption sits above the screen. Raw screens from `LocalizationScreenshotUITests`
(`<localization>-<screen>.png`): each language's seeded clients and services, its region's currency and clock (12-hour
for en and hi, 24-hour elsewhere), Arabic right to left, light appearance, no notifications on screen. Screen 7 carries a
small "Bello Hub Pro" mark under its caption (2.3.2). Take them on the W8 release candidate, after the canvas tracks.

| # | Screen | What it shows | Capture |
|---|---|---|---|
| 1 | `booking-page` | More › Booking page, online, the page thumbnail (track A) | exists; retake after track A (booking page B) |
| 2 | `booking-request` | Alerts, a booking request that came in late at night | exists |
| 3 | `home` | Home, the next-visit card | exists; retake after C2 |
| 4 | `before-you-start` | Register visit › Before you start: an allergy she noted, a consent still to sign | new capture to add |
| 5 | `client-profile` | A client record: cover and visit history | exists; retake after C1 |
| 6 | `send-queue` | Alerts › To send, three messages due | new capture to add |
| 7 | `consent-sign` | Client mode, a consent being signed (Sign here); the caption carries the small “Bello Hub Pro” mark | new capture to add |
| 8 | `post-editor` | Create post, a before and after side by side | new capture to add |
| 9 | `calendar` | Calendar, week view with open slots | exists (day); add the Week capture |
| 10 | `privacy` | More › Privacy and security | exists; retake after E and W6 |

### For the owner before pasting (publishing)

1. The subscription's description in App Store Connect still says "Unlimited client registrations" (13 locales, set
   2026-11-25). Pro now also opens her own forms and consents; a new line such as "Unlimited clients and your own forms"
   (36 / 45) would need the 13 locales updated in App Store Connect.
2. The listing is true only for the W8 release candidate; pasting it earlier would promise the page preview (track A)
   and the screens of C1, C2 and E before they exist.
3. Declare the Accessibility Nutrition Labels at 1.0 (OW-05 above): the description no longer lists the accessibility
   features, so the labels are where the product page shows them.

## Accessibility Nutrition Labels (draft; publishing waits for the owner's yes, OW-05)

Wave 5 AX-S, accessibility-excellence.md §2.9, D93. Apple shows the labels on the product page and asks each one to be
true for the app's **common tasks** (its own definition includes first launch, sign-in, purchase and settings). Bello Hub
declares **7 of the 9**; Captions and Audio Descriptions are not declared because the app has no video or audio content.
The **Accessibility URL** is `https://bellohub.app/accessibility` (the statement, D95). The declarations are created
through the App Store Connect API (`accessibilityDeclarations`, key XFAPGN7DQC) only after every row below is green and
the owner says yes; until then nothing is declared.

| Label | Apple's bar, in short | State (2026-11-26) | Evidence (automated) | Device pass |
|---|---|---|---|---|
| VoiceOver | Every common task can be done with VoiceOver; every element is labelled, in a sensible order | ⏳ after AX-A (full audit), AX-V (rotors, time order) and F1/F2 fixes (R4) | the per-feature `*AuditUITests` (`.sufficientElementDescription`, en, pt-BR, de, ar, hi), `AccessibilityAuditUITests` (every audit type, en and pt-BR); web `a11y.spec.ts` | H19 step 1, H23 step 1 |
| Voice Control | Every control can be named and reached by voice, with the name on screen | ⏳ after AX-M (input labels in 14 languages, swipe twins, reorder actions; R4) | planned: the label-starts-with-visible-text sweep (AX-A), `check-accessibility.sh` swipe rule | H23 step 2 |
| Larger Text | Text grows to at least 200 % and stays readable without truncation in common tasks | ✅ evidence exists; re-run on the release candidate | the same audits at AX5 (`.textClipped`), `AccessibilityAuditUITests.testLargestSize`, `FittingLayoutTests`; web 200 % text and 320 px reflow (`interaction.spec.ts`, `rtl.spec.ts`) | H23 step 6 |
| Dark Interface | Common tasks work in a dark appearance | ✅ evidence exists | `ColorReviewUITests.testScreensInLightAndDark`, `PaletteContrastTests` dark pairs, the 9 screen contrast suites in dark; web axe in dark (`a11y.spec.ts`) | H19 step 1 |
| Differentiate Without Color Alone | Color is never the only way information is shown | ⏳ after AX-D (`-uiDifferentiateWithoutColor`, status and chip cues, `ColorCuesUITests`, colour-vision test; R2) | planned: `ColorCuesUITests`, the colour-vision unit test | H23 step 6 (Grayscale) |
| Sufficient Contrast | Text and controls meet contrast minimums, also with Increase Contrast | ✅ evidence exists (AAA with Increase Contrast after AX-D, D89) | `PaletteContrastTests` (33 text and 13 control pairs, light, dark, Increase Contrast), `HeroContrastTests`, `BackdropContrastTests`, `BrandMarkContrastTests`, 9 screen contrast suites; web `check-contrast.ts` and axe | H23 step 6 |
| Reduced Motion | Motion that can cause discomfort is reduced or replaced when Reduce Motion is on | ✅ evidence exists (Prefer Cross-Fade and Dim Flashing Lights after AX-D) | `MotionTests` and `BelloHubTests/DesignSystem/Motion/` (`MotionPolicy`), `MotionUITests` with `-uiReduceMotion` (calendar, answered request, queue, treatment flow), `AccessibilityAuditUITests` with Reduce Motion; web `prefers-reduced-motion` in axe runs | H23 step 6 |

### Evidence matrix (common tasks by label)

Tasks as in accessibility-excellence.md §2.0. ✅ an automated test covers it today; ⏳ covered once the named slice
merges; 👤 only the device pass (docs/14 H23) can prove it. A label is declared only when its whole column is ✅ or 👤
done.

| Task | VoiceOver | Voice Control | Larger Text | Dark | Without color | Contrast | Reduced Motion |
|---|---|---|---|---|---|---|---|
| T1 first launch (Welcome, Sign in with Apple, onboarding) | ✅ OnboardingAudit | ⏳ M · 👤 | ✅ OnboardingAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionPolicy |
| T2 unlock (Face ID, passcode) | ✅ OnboardingAudit (Locked) · 👤 | ⏳ M · 👤 | ✅ OnboardingAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionPolicy |
| T3 today and a visit (Home, Calendar day and week) | ✅ HomeAudit, CalendarAudit · ⏳ V (rotors) | ⏳ M · 👤 | ✅ HomeAudit, CalendarAudit AX5 | ✅ ColorReview, Home/CalendarContrast | ⏳ D | ✅ Home/CalendarContrast | ✅ MotionUITests (calendar) |
| T4 new appointment | ✅ CalendarAudit | ⏳ M · 👤 | ✅ CalendarAudit AX5 | ✅ ColorReview | ⏳ D | ✅ AppointmentContrast | ✅ MotionPolicy |
| T5 reschedule, cancel, no-show | ✅ AppointmentAudit, CalendarAudit | ⏳ M · 👤 | ✅ AppointmentAudit AX5 | ✅ ColorReview | ⏳ D | ✅ AppointmentContrast | ✅ MotionPolicy |
| T6 visit and treatment flow with a photo | ✅ TreatmentFlowAudit, RecordAudit | ⏳ M · 👤 | ✅ TreatmentFlowAudit AX5 | ✅ ColorReview | ⏳ D | ✅ TreatmentFlowContrast, RecordContrast | ✅ MotionUITests (treatment flow) |
| T7 add, find and edit a client, her record history | ✅ ClientsAudit, RecordAudit, HealthAudit | ⏳ M · 👤 | ✅ ClientsAudit AX5 | ✅ ColorReview | ⏳ D | ✅ ClientsContrast, HealthContrast | ✅ MotionPolicy |
| T8 message a client | ✅ HomeAudit (message sheet), AppointmentAudit | ⏳ M · 👤 | ✅ HomeAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionPolicy |
| T9 booking request and waitlist offer (Alerts) | ✅ InboxAudit, HomeAudit (Alerts) | ⏳ M · 👤 | ✅ InboxAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionUITests (answered request) |
| T10 publish and share the booking link | ✅ BookingSetupAudit | ⏳ M · 👤 | ✅ BookingSetupAudit AX5 | ✅ ColorReview | ⏳ D | ✅ BookingSetupContrast | ✅ MotionPolicy |
| T11 plan and paywall (purchase, restore) | ✅ AccountAudit (Plan), AccessibilityAudit (Plan) | ⏳ M · 👤 | ✅ AccountAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionPolicy |
| T12 settings (More, Privacy, Notifications, Language, Help) | ✅ MoreAudit, AccountAudit | ⏳ M · 👤 | ✅ MoreAudit, AccountAudit AX5 | ✅ ColorReview | ⏳ D | ✅ PaletteContrast | ✅ MotionPolicy |

Client side (web and e-mail, not part of the app's labels but stated on the accessibility page): C1 to C4 are covered by
axe WCAG 2.2 AA in en and ar, light, dark and high contrast (`web/test/e2e/a11y.spec.ts`), the keyboard booking and
reflow tests (`interaction.spec.ts`, `rtl.spec.ts`) and the info pages (`info-pages.spec.ts`); C5 (the e-mails)
gets axe in 14 languages with wave 5 AX-W. Re-check this matrix in the release checklist (wave 5 R6) and after H23;
"ColorReview" in the Dark column is a screenshot review of each task's main screen, not an assertion, so H19 step 1
confirms it on the device.

## TestFlight (release candidate)

The per-language "What to test" notes are in each file (rewritten in ST-01). For the build itself (H14, H16):

1. Archive from the release Xcode (Xcode 27.2, build 27B52, docs/14 H16), scheme `BelloHub`, configuration Release,
   team `X5392U638Q`, bundle id `com.bellohub`, after `scripts/test.sh full` and `scripts/check-warnings.sh` are green
   on the release candidate (wave 5 QA-02). The Release build talks to `bello-hub` until the owner sends the production
   project (D78).
2. Before uploading: the Pro plans exist (table below); the plan is verified on the iPhone (D59), so no Apple root
   certificates and no App Store Server Notifications URL are needed. The CloudKit schema to Production (H2, OW-04) before the
   archive: iCloud sync ships in v1 (D102, wave 5 LP-08), and the owner's two-iPhone check (H3) comes before submission.
3. App Privacy: paste the answers of `app-privacy.md` (re-audited by wave 5 ST-02, 2026-11-27: seven types, Physical
   Address new); the privacy manifest (`PrivacyInfo.xcprivacy`) is in the build and `scripts/check-privacy.sh` passes.
4. Export compliance: `ITSAppUsesNonExemptEncryption = NO` is set; ST-02's reading (only Apple's encryption, no
   documentation) is in "Release readiness" section 3 below, for the owner to confirm (wave 5 §7 question 4).
5. Internal testers first (the owners on real iPhones, H3, H19): the VoiceOver pass of
   `docs/agent-notes/accessibility-audit.md` section 3, scrolling 2,000 clients with Instruments (hitches), Face ID,
   camera, contacts import, Apple Calendar switch (a "Bello Hub" calendar appears with the week's visits), push for a
   booking from the web page; the recovery key only as the rescue path (D63).
6. Known limits to tell testers: sign-in is Apple only; voice notes and AI are not in v1 (D53, D69); the booking link is
   `https://bellohub.app/<slug>` and the e-mail code and confirmations are on (Resend, free plan, D77); records stay on
   the iPhone and in the tester's own iCloud (D102); a second iPhone with the same Apple Account should show the same
   clients (TestFlight step 7).

## Release readiness (wave 5 ST-02, 2026-11-27)

Checked on `flow/w5-st2` without touching App Store Connect (no API call, no upload: R6 and the owner do those). Written
true to the launch build: iCloud sync of the records is on (docs/02 D2, D102, LP-08): records stay on the iPhone and in
her own iCloud, encrypted, and in its backup. The sentences that changed are in `app-privacy.md` section 5 and in
`docs/agent-notes/w5-icl.md`.

### 1. App Privacy

Re-audited against the code: `app-privacy.md` (answers, manifest, decisions ST2-1 to ST2-3). Changes from the v1 draft:
**Physical Address is now collected** (her work address, Booking page > Where you work, sent with every publish once she
adds one); Name, Email Address and Phone Number also cover the clients of hand-booked visits (`registerManualBooking`)
and her WhatsApp for clients number; the records' iCloud copy is her own (CloudKit private database, which Bello Hub cannot access), so it is not collected
and the answers stay the same with sync on (section 5 of app-privacy.md); the accessibility feedback mail and the
problem reports stay "not collected" (Apple's optional disclosure). `PrivacyInfo.xcprivacy` gained
`NSPrivacyCollectedDataTypePhysicalAddress`; no required-reason API was missing. `scripts/check-privacy.sh` now also
fails when the manifest's data types and the answers' list differ. Seven types to enter: Name, Email Address, Phone
Number, Physical Address, Other User Content, User ID, Device ID (each linked, not tracking, App Functionality).

### 2. Age rating (the current questionnaire, with its 13+, 16+ and 18+ tiers)

Set through the API on 2026-11-25 with every descriptor NONE / false. Checked again against the questions App Store
Connect asks today; nothing changes. Expected rating: **4+**.

| Section | Question | Answer | Why |
|---|---|---|---|
| Features | Parental controls; age assurance | No; No | Not a kids app, no age gate |
| Features | Unrestricted web access | No | The only web view is `SFSafariViewController` on her own booking page (`Screens/Shared/Web/SafariView`), with no address field; every other link opens Safari outside the app |
| Features | User-generated content | No | Booking requests reach one professional, like a contact form; nothing one user writes is shown to other users of the app. Her booking page is her own business listing |
| Features | Messaging and chat | No | No chat in the app; WhatsApp and Messages open outside it with the text ready |
| Features | Advertising | No | No ads |
| Mature themes | Profanity or crude humor; horror or fear; alcohol, tobacco or drugs | None | |
| Medical or wellness | Medical or treatment information | None | The app gives no medical or treatment information: it organizes the professional's own notes and flags only what she wrote ("organizer, not clinical"). If Apple reads aesthetic records as treatment information, the answer becomes Infrequent, still 4+ |
| Medical or wellness | Health or wellness topics | No | Same reason; beauty services are not a wellness programme |
| Sexuality or nudity | Sexual content, graphic nudity, suggestive themes | None | Treatment photos are private to the professional and never shown to anyone else |
| Violence | Cartoon, realistic, prolonged, graphic | None | |
| Chance-based activities | Simulated gambling, gambling, contests, loot boxes | None / No | |
| Age categories | Made for Kids | No | |

### 3. Export compliance

Answer: **the app uses encryption, only Apple's** ("None of the algorithms mentioned above" in App Store Connect's
question about the algorithms), which keeps `ITSAppUsesNonExemptEncryption = NO` (`Config/App.xcconfig`) correct and
needs no documentation upload. Why: every cryptographic operation in the app goes through the operating system:
CryptoKit (HPKE to open the sealed mailbox, AES-GCM for the vault, HKDF, Curve25519, SHA-256; 15 files import it),
the Keychain (`Security`), and TLS through `URLSession` for the server; the recovery words are a BIP-39 encoding with
no key derivation of our own, and no non-Apple crypto library is linked (Firebase Auth, Core and Messaging use the
system's TLS). The encryption serves the app's purpose (an agenda and a client record), not information security as a
product. Since the 2021 BIS rule, mass-market apps that only use the OS's encryption file no annual self-classification
report. The browser side of the sealed forms (`web/`) is a website, outside the app's export answer.
Engineering reading, not legal advice: this is wave 5 §7 question 4; the owner confirms it (legal) before submission.
If the app ever links its own crypto (a Swift package with AES, libsodium, OpenSSL), the answer becomes "Standard
encryption algorithms instead of, or in addition to, Apple's", the key becomes YES, and the self-classification applies.

### 4. App Review notes (English; App Store Connect > App Review Information > Notes)

No demo account and no review code: the app signs in with Apple only, so any Apple ID creates a new, empty workspace
(a fixed sign-in code exists only in DEBUG builds and never ships, `AuthProviderFactory`). The e-mail code of the
booking page goes to whatever address the reviewer types there. Draft for bellohub-copywriter (internal text for Apple,
not shown to customers):

> Bello Hub is the agenda and private client record of an independent beauty or aesthetic professional. The
> professional uses this app; her clients book on a web page, with no app.
>
> Sign-in: Sign in with Apple only. No demo account is needed: any Apple ID creates a new, empty workspace. Her account
> and booking page are on our server; client records stay on this iPhone and sync to the user's own private iCloud
> (CloudKit private database), with health details encrypted by the app. Bello Hub's servers never hold them.
>
> A five-minute path:
> 1. Tap Continue with Apple, then Continue on the three setup steps (your name, a profession, a first service), then
>    Go to Home.
> 2. Clients tab > Add: a name and a phone number (typed twice; the e-mail is optional), then Save. Tap the client to
>    open her record.
> 3. Home > Register visit, choose the client: take a photo and write a note, then Finalize record.
> 4. Calendar tab: tap + on a free time to book a visit.
> 5. The app locks after 5 minutes in the background (Face ID or passcode). More > Lock now locks it at once.
> 6. The client side (optional): More > Booking page > choose an address > Go online. Open the link in Safari and book a
>    time as a client; the 6-digit code goes to the e-mail address you type on the page. The request appears in the
>    Alerts tab, with a notification if you allowed them.
> 7. Subscription: the first 10 client registrations are free. To see the purchase screen, open More > Your plan, or
>    add an 11th client. Buy with a Sandbox account; Restore purchases, the renewal terms, the Terms of Use and the
>    Privacy Policy are on the same screen. Existing clients stay editable without a plan.
> 8. Delete account: More > Account > Delete account.
>
> Bello Hub makes no clinical judgments: it organizes what the professional writes. Health forms that clients fill
> in on the web are encrypted in their browser, and only her iPhone can open them.
>
> Bello Hub is a business tool. It does not provide healthcare or any other regulated service: the professional runs
> her own business, and her clients' details are hers. Bello Hub cannot read them. Her records sync only to her own
> private iCloud database. Before anything leaves the iPhone, the app encrypts it with a key that stays in her iCloud
> Keychain, so neither Apple nor Bello Hub can read what is stored (guidelines 5.1.1(ix) and 5.1.3(ii)).
>
> The app is for iPhone. On iPad it runs in compatibility mode.

Contact for App Review: the owner's name, phone and the support address (D79), entered by the owner.

**If App Review cites 5.1.1(ix) (individual account) or 5.1.3(ii) (health information in iCloud)** (D191a):
1. Reply in Resolution Center with the paragraph above, and appeal once.
2. For 5.1.3(ii), if they still refuse: health answers and consents leave the iCloud copy. They stay on the iPhone and
   in the export.
3. For 5.1.1(ix), if they still refuse: the owner opens an organization account and transfers the app.

**Subscription review notes** (each product, App Store Connect > Subscriptions > the product > Review Information):

> Bello Hub Pro removes the limit of 10 free client registrations. Monthly and Yearly unlock exactly the same
> features; there is no trial and no introductory offer. To reach the purchase screen: More > Your plan, or add an 11th
> client in Clients > Add. Restore purchases is on the same screen.

**Subscription review screenshot:** the Plan screen with both offers (`store-review/plan.png` once R6 takes it from the
release candidate; the iPhone captures of this pass are in `docs/store/ipad-pass/` only as a layout check).

### 5. StoreKit configuration against App Store Connect and D33 / D42

Compared `Config/BelloHub.storekit` with D33, D42, D59 and the "Created in App Store Connect" table below (no API
call). `StoreKitConfigurationTests` now checks it on every fast run.

| What | `BelloHub.storekit` | App Store Connect (2026-11-25) / decisions | Match |
|---|---|---|---|
| Group | "Bello Hub Pro", one group | "Bello Hub Pro", id 22620005 | ✅ |
| Monthly | `com.bellohub.pro.monthly`, P1M, level 1 | same id, ONE_MONTH, level 1 | ✅ |
| Yearly | `com.bellohub.pro.yearly`, P1Y, level 1 | same id, ONE_YEAR, level 1 | ✅ |
| Ids in the build | `BELLO_PLAN_*_PRODUCT_ID` in `Config/App.xcconfig` | same | ✅ |
| Price (US storefront of the local store) | 14.99 / 149.99 | USD 14.99 / 149.99 (D33); BRL and EUR set in the store only | ✅ |
| Trial, intro or promotional offers | none | none (D33, D42) | ✅ |
| Family sharing | off | off | ✅ |
| Display name and description | were "Bello Hub Pro (monthly)" / "(yearly)", "Unlimited client registrations, monthly." | "Monthly" / "Yearly", "Unlimited client registrations" | ✅ aligned in ST-02 |
| Billing Grace Period | not modelled in the local store | on, 16 days | the app's grace handling is covered by the scripted store and `StoreKitSubscriptionProviderTests` |

### 6. Push in the archive

`aps-environment` now reads `$(APS_ENVIRONMENT)`: **production** in Release (the archive for TestFlight and the App
Store), development only in Debug (simulator, `run-device.sh`), like App Attest. Firebase Messaging takes the APNs
token with `apnsToken =` (type unknown), so it picks the environment from the provisioning profile.
`scripts/check-project-settings.sh` fails if Release stops resolving to production (ENTRY-ACCOUNT-23). To confirm on
the archive (R6): `codesign -d --entitlements :- <the .app in the .xcarchive>` shows `aps-environment = production`.

### 7. Localized screenshots (en, pt-BR)

`LocalizationScreenshotUITests` exists and ran for en and pt-BR in about 5 minutes (iPhone Air simulator,
`TEST_RUNNER_SCREENSHOT_LOCALES=en,pt-BR`, `TEST_RUNNER_SCREENSHOT_DIR=<folder>`; 16 screens per language, plus the Arabic
mirroring and double-length pseudo-language checks, which passed). Every screen passed its clipped-text audit except
one line on Home, in both languages: the next visit's "Next up · in 31 min" ("A seguir · em 30 min") is reported clipped.
The screenshots show it whole: the visible text says "min" and its spoken label says "minutes" (`HomeNextVisitCard`,
`Text(verbatim:spokenAs:)`, wave 5 AX-V), and the audit measures the longer spoken label. A false positive of the test, not
a layout bug; left to the coordinator because the test and Home are not this slice's (an exception in the test's
`check`, or the audit filter of `AuditIssueFilter`, would fix it).
The PNGs are raw material for the native readers and the marketing writer, not store screenshots: the store needs the
6.9-inch iPhone size (1320 x 2868, an iPhone Pro Max simulator) with the captions ST-01 writes, per storefront language.
Still missing for the store: the 6.9-inch captures in all 14 localizations (the same test with no locale filter on an
iPhone Pro Max simulator, about 15 minutes), the captions, and the subscription review screenshot from the release
candidate (R6).

### 8. iPad compatibility pass (D98)

`IPadCompatibilityUITests` on the existing "iPad Pro 11-inch (M5)" simulator (iPadOS 26, default set, nothing created):
the iPhone build runs in compatibility mode as a phone-sized window. **4 of 4 green in 270 s**: sign-in (Welcome, phone
and the development code 123456, the setup, Home), the vault opening (relaunch, Locked, unlock), the agenda (Home,
Calendar day) and a client, both in portrait and landscape, the treatment flow (form, scripted camera, note, Finalize
record), the paywall at the 11th client and the Plan screen from More. Screenshots of the whole screen in
`docs/store/ipad-pass/` (900 px JPEGs, 01 to 19). Rerun on the release candidate with
`SIM_NAME="iPad Pro 11-inch (M5)" TEST_RUNNER_IPAD_PASS_DIR=<folder> scripts/test.sh only BelloHubUITests/IPadCompatibilityUITests`.

What it showed:

| Seen | Where | Also on iPhone? | Done |
|---|---|---|---|
| The day view's hour labels broke in two lines ("12:00 A / M", "10:00 A / M") in a 12-hour locale | Calendar, day | **Yes** (the en screenshot of item 7 shows it) | **Fixed**: one line that shrinks a little when it must, as the week grid already did (`DayTimelineView`); `07-calendar-after-fix-iphone.jpg`, CalendarUITests green |
| The window's own controls (the three dots) sit over the top-left corner of screens with no navigation bar: the Welcome preview card, the setup's progress bar, the check mark of "Record finalized" | Welcome, Setup, Treatment saved | No (an iPhone has no window controls) | Listed for the iPad release (D98 item 4) |
| In landscape the phone-sized window keeps its portrait shape and is taller than the screen: its bottom edge goes past the screen, but the tab bar and every action stay reachable | every screen | No | System behaviour of compatibility mode; nothing to fix in v1 |
| The treatment form shows the visit time in the iPhone's time zone (5:50 AM) and "Record finalized" in the business time zone (1:50 AM) when the two differ | Treatment flow | Yes, when the phone and the business are in different time zones | Not a layout bug: listed in the notes for the backlog (it is the case `TimeZoneNotice` exists for) |

Nothing else broke: no clipped action, every sheet opened and closed, the tab bar works, the paywall shows restore and
the legal links.

## App Store Connect record (exists, checked by the owner on 2026-11-25)

| Field | Value |
|---|---|
| Name | Bello Hub |
| Bundle ID | com.bellohub ("XC com bellohub") |
| SKU | com.bellohub |
| Apple ID (App Store id) | 6820558484 → https://apps.apple.com/app/id6820558484 once it is live |
| Primary language | English (U.S.), which fits the English-first rule (CLAUDE.md section 5) |
| State | 1.0 Prepare for Submission; categories, content rights, age rating and the Pro plans set on 2026-11-25 (below); subtitle, metadata, screenshots, App Privacy and availability still empty |

The account already sells other apps (Cue Studio, Alba), so the Paid Apps agreement, tax, bank and the EU trader
declaration are in place at account level. The App Store Connect API key exists (below, docs/14 item 3).

## App Store Connect API key (checked 2026-11-25)

Key ID `XFAPGN7DQC` ("Claude code", Team key, App Manager), issuer `abe9afd2-7f7e-47d9-b09a-27fe2ad99c27`, created by the
owner for Bello Hub's store work. The private key is `~/.appstoreconnect/private_keys/AuthKey_XFAPGN7DQC.p8` on the owner's
Mac (mode 600), never in the repository. A read-only call (GET /v1/apps?filter[bundleId]=com.bellohub) answered 200.
The other key on the account, `63C526Z998` ("AppLocalizer", Admin), belongs to another tool: do not use it.

## Created in App Store Connect (2026-11-25, by the coordinator with the owner's yes, key XFAPGN7DQC)

| Item | Value |
|---|---|
| Subscription group | "Bello Hub Pro", id 22620005; localized name "Bello Hub Pro" in 13 store locales |
| Monthly | com.bellohub.pro.monthly, id 6839296900, ONE_MONTH, level 1, family sharing off, no offer or trial |
| Yearly | com.bellohub.pro.yearly, id 6839296902, ONE_YEAR, level 1, family sharing off, no offer or trial |
| Display names / description | Monthly / Yearly, "Unlimited client registrations", from the app's own strings, in 13 store locales |
| Availability of the subscriptions | all 175 territories, available in new territories (the app's own availability is untouched: still the owner's, D36, D40) |
| Prices (350, every territory) | USD 14.99 / 149.99 (US); BRL 39.90 / 399.90; EUR 14.99 / 149.99 in the 21 euro-zone storefronts plus BIH, MNE, SRB, XKS (owner); the rest Apple's equalization of the USD price |
| Billing Grace Period | on, 16 days, all renewals, sandbox on |
| Content rights | does not use third-party content |
| Categories | primary Business, secondary Productivity |
| Age rating | every descriptor NONE / false (expected 4+) |

Still to do before the first submission: each subscription's review screenshot (needs the release candidate) and review
note (drafted in "Release readiness" section 4, copywriter review at R5's end), App Privacy (no API, docs/14 item 8;
answers re-audited by ST-02), app availability (owner), "iPhone and iPad apps on Apple Silicon Macs" off (D98, R6).
