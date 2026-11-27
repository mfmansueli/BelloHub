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
names ≤ 30, description ≤ 45) and seven screenshot captions. Every length was computed by script when the files were
written; the counts are in the files. If you edit a field, recount (App Store Connect shows the counter). The keyword
field keeps Latin commas in every language, Arabic included (App Store Connect's separator).

Rules the texts follow:

- Copy rules of `docs/06-PRIVACY-SECURITY.md` section 12: "Your records stay on your iPhone" (and in its backup; "your
  iCloud" only once iCloud sync ships, D2),
  "Bello Hub can't read your clients' health forms", "encrypted"; never "GDPR compliant", "unhackable" or an absolute
  claim about Apple or iCloud.
- Only features in this build. Voice notes are not claimed (the app's voice capture is unavailable in v1); the portal and
  check-ins are not claimed either.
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
3. ✅ ST-01 (2026-11-27): the 13 localization files are true to the current build (records on the iPhone and in its
   backup, no iCloud copy; no backup key as a feature, D63; health forms filled in before the visit; the link
   `bellohub.app/<name>`; neutral keywords, LANG-01). If iCloud sync ships (LP-08), the sentences to change are listed
   in `docs/agent-notes/w5-st1.md` §3.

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
   certificates and no App Store Server Notifications URL are needed. The CloudKit schema to Production (H2) only if
   iCloud sync ships in v1 (wave 5 LP-08).
3. App Privacy: paste the answers of `app-privacy.md` once wave 5 ST-02 has re-audited them against the code; the privacy
   manifest (`PrivacyInfo.xcprivacy`) is in the build and `scripts/check-privacy.sh` passes.
4. Export compliance: `ITSAppUsesNonExemptEncryption = NO` is set; whether the sealed mailbox needs "exempt encryption"
   instead is an owner question (wave 5 §7 question 4).
5. Internal testers first (the owners on real iPhones, H3, H19): the VoiceOver pass of
   `docs/agent-notes/accessibility-audit.md` section 3, scrolling 2,000 clients with Instruments (hitches), Face ID,
   camera, contacts import, Apple Calendar switch (a "Bello Hub" calendar appears with the week's visits), push for a
   booking from the web page; the recovery key only as the rescue path (D63).
6. Known limits to tell testers: sign-in is Apple only; voice notes and AI are not in v1 (D53, D69); the booking link is
   `https://bellohub.app/<slug>` and the e-mail code and confirmations are on (Resend, free plan, D77); records stay on
   the iPhone and its backup while iCloud sync is off.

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

Still to do before the first submission: each subscription's review screenshot and review note (needs a build; the
review note waits for the copywriter), App Privacy (no API, docs/14 item 8), app availability (owner).
