# docs/store: App Store Connect drafts (S12)

What a human pastes into App Store Connect for H14. Engineering drafts written 2026-10-10 on `s8-leftovers` (to be
rewritten in wave 5 ST-01 by bellohub-marketing-writer, English first); no native review yet (D41: no human language review before launch, so read them once in the languages you know).

| File | Contents |
|---|---|
| `app-privacy.md` | App Privacy answers, data type by data type, and the privacy manifest explained |
| `en.md`, `en-GB.md` | English first: the main market and the master of every text (D65, `docs/16-MARKETS.md`); the record's primary language is English (U.S.) |
| `pt-BR.md` | Brazil, second (D65) |
| `pt-PT.md`, `es.md`, `es-MX.md`, `it.md`, `fr.md`, `de.md`, `tr.md`, `id.md`, `hi.md`, `ar.md` | Every other storefront localization. `es-MX` is App Store Connect's "Spanish (Mexico)" and also serves Latin America (the app's `es-419` is derived from it) |

Each file has the name (≤ 30 characters), subtitle (≤ 30), keywords (≤ 100, comma-separated with no spaces, words not
repeated from the name), promotional text (≤ 170, editable without a new build), the description (≤ 4000), "What's new"
for 1.0 and the TestFlight "What to test" notes. Every length was checked when the files were written; the counts are in
the files. If you edit a field, recount (App Store Connect shows the counter).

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

1. The terms and privacy URLs in the descriptions (`https://bellohub.app/legal/terms`, `/legal/privacy`) do not exist:
   the site has `/privacy`; `/terms` and a `/help` support page come with wave 5 AX-S, then the store texts change.
2. Screenshots per localization (`LocalizationScreenshotUITests` produces the raw material), after the final UI (R4).
3. The 14 files predate CloudKit off, D60, D63 and D65: they still claim "your iCloud" and the 12-word key, and their
   TestFlight notes name the preview address. bellohub-marketing-writer rewrites them, English first (ST-01).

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
