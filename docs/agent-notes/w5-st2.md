# w5-st2: ST-02 release readiness (wave 5, R5)

Branch `flow/w5-st2` from `flow-completeness` (38304bd0). Scope: ST-02 without anything that writes to App Store
Connect or uploads (no archive upload, no TestFlight, no metadata or availability change: R6 and the owner). Everything
written true to the current build: iCloud sync of the vault is OFF (docs/02 D2), records live on the iPhone and travel in
her iPhone backup.

## Status

| # | Item | State | Commit | Tests |
|---|---|---|---|---|
| 1 | App Privacy re-audit + PrivacyInfo | done | see git log "App Privacy re-audit" | `check-privacy.sh` (new manifest-vs-answers check, negative case tried) |
| 2 | Age rating + export compliance answers | done | README commit | docs |
| 3 | App Review notes + subscription review notes | done (copywriter review at round end) | README commit | docs |
| 4 | StoreKit vs D33/D42 | done; display names aligned | "StoreKit configuration checked" | `StoreKitConfigurationTests` (fast) |
| 5 | Localized screenshots en, pt-BR | done; one false positive reported (Home "Next up", spoken "minutes" vs visible "min") | (run only) | `LocalizationScreenshotUITests` on iPhone Air: 3 of 4 tests green, the key-screens test fails only on that line in en and pt-BR |
| 6 | aps-environment production in Release | done | "aps-environment production" | `check-project-settings.sh` |
| 7 | iPad compatibility pass | done; day-view hour labels fixed (also iPhone); 3 iPad-only findings listed | "IPadCompatibilityUITests", "Calendar day hour labels" | 4/4 green twice on iPad Pro 11-inch (M5) (299 s, 270 s); screenshots docs/store/ipad-pass/ |

Final runs (after merging flow-completeness 4bb55a52): `scripts/test.sh fast` 3450 passed, 0 failed;
`scripts/test.sh only BelloHubUITests/CalendarUITests BelloHubUITests/IPadCompatibilityUITests/testAgendaAndAClient`
7 passed on the iPhone Air simulator (the default iPhone 17 simulator, booted by another session, twice failed to start
the UI test runner: "Timed out waiting for AX loaded notification"). `check-privacy.sh` and
`check-project-settings.sh` green.

## Decisions (small, reversible; owner may overrule)

- **ST2-1** Physical Address is declared collected (her work address goes to the server with every publish once added,
  whatever its visibility) and added to `PrivacyInfo.xcprivacy`.
- **ST2-2** Clients' names, e-mails and phones sent by `registerManualBooking` are covered by the existing Name, Email
  Address and Phone Number types (Apple asks per type, not per person); only the descriptions changed.
- **ST2-3** Customer Support and Diagnostics stay "not collected" under Apple's optional-disclosure criteria (Mail and
  the share sheet send them, by her action, seen first). The conservative alternative is written in app-privacy.md §6.
- **ST2-4** No review sign-in code: Release signs in with Apple only, so the reviewer uses any Apple ID; a fixed code
  stays DEBUG-only (`AuthProviderFactory`, `LocalDevAuthProvider`). The booking page's e-mail code reaches whatever
  inbox the reviewer types.
- **ST2-5** Export compliance: "uses encryption, only Apple's" (CryptoKit, Keychain, URLSession TLS), so
  `ITSAppUsesNonExemptEncryption = NO` stays and no documentation is uploaded. This is legal (wave 5 §7 question 4):
  written as a recommendation for the owner to confirm, not decided.
- **ST2-6** `Config/BelloHub.storekit` display names and description aligned with App Store Connect ("Monthly",
  "Yearly", "Unlimited client registrations"); the app never shows the product's display name (it uses its own
  strings), so only Xcode's local purchase sheet changes.
- **ST2-7** `aps-environment` = `$(APS_ENVIRONMENT)`, production outside Debug, mirroring App Attest.
- **ST2-8** The iPad pass is a UI test (`IPadCompatibilityUITests`) that skips unless `TEST_RUNNER_IPAD_PASS_DIR` is
  set, so it costs nothing in Full and can be rerun on the release candidate in one command.

## If the owner turns iCloud sync on (LP-08): the exact sentences to change

The App Privacy answers do not change (her private CloudKit database is not readable by Bello Hub, so not "collected").
Only these sentences:

1. `docs/store/app-privacy.md` §1 Health: "Health answers, consents, treatment notes and photos live on her iPhone,
   sealed by the app with a key Bello Hub never holds (the key is in her iCloud Keychain, D26, D63); with iCloud Backup
   on they are inside her iPhone backup, still sealed. Bello Hub keeps no copy in iCloud while iCloud sync is off (D2,
   LP-08)." becomes "Health answers, consents, treatment notes and photos live on her iPhone and in her own iCloud,
   sealed by the app with a key Bello Hub never holds (the key is in her iCloud Keychain, D26, D63)."
2. `docs/store/app-privacy.md` §2 Photos or Videos: "Treatment photos stay on the iPhone, encrypted, and travel only in
   her iPhone backup, sealed" becomes "Treatment photos stay on the iPhone and in her own iCloud, encrypted".
3. `BelloHub/SupportFiles/PrivacyInfo.xcprivacy` comment: "it stays on the iPhone, encrypted with a key Bello Hub never
   holds, and travels only inside her own iPhone backup, sealed (iCloud sync of the records is off in this build,
   docs/02 D2)" becomes "it stays on the iPhone and in her own iCloud, encrypted with a key Bello Hub never holds
   (docs/02 D2)".
4. `docs/store/README.md` App Review notes: "Her account and booking page are on our server; client records stay on
   this iPhone, encrypted. There is no iCloud copy in this version: records travel only inside the iPhone's own
   backup." becomes "Her account and booking page are on our server; client records stay on this iPhone and in her
   own iCloud, encrypted; Bello Hub has no copy."
5. `docs/store/README.md` "Release readiness" intro: "iCloud sync of the records is off (docs/02 D2), so every text
   says records stay on the iPhone and travel in its backup." becomes "iCloud sync of the records is on (docs/02 D2,
   LP-08): records stay on the iPhone and in her own iCloud, encrypted."
6. `docs/store/README.md` App Review notes: "There is no iCloud copy in this version" is in item 4 above.
7. Also: the CloudKit schema to Production (H2) before the archive (README TestFlight item 2).

## Found for other slices (not fixed here)

- **Coordinator (tests):** `LocalizationScreenshotUITests.testKeyScreensInEveryLocalization` fails on Home in en and
  pt-BR: "Next up, in 31 minutes" reported clipped. The screenshot shows "Next up · in 31 min" whole; the spoken label
  (`HomeNextVisitCard`, `Text(verbatim:spokenAs:)`, AX-V) is longer than the visible text and the audit measures the
  label. A false positive that will fail Full in R6; fix in the test's `check` (or route it through
  `AuditIssueFilter`).
- **Backlog (time zones):** the treatment form shows the visit time in the iPhone's zone (5:50 AM in the UI test) and
  "Record finalized" in the business zone (1:50 AM, São Paulo) when the two differ. Same visit, two times on two
  consecutive screens.
- **iPad release (D98 item 4):** the window controls overlap the top-left of screens with no navigation bar (Welcome
  preview card, setup progress bar, the check of "Record finalized"); landscape keeps a portrait window taller than the
  screen (system behaviour).
- **Test flake:** `IPadCompatibilityUITests/testPaywallAndPlan` on the iPhone Air simulator lost keyboard focus on the
  phone field after the name (green on the iPad; `AccountUITests` does the same steps on iPhone 17). Only the iPad run
  matters for this test.

- **G (LG-01, legal):** the privacy policy (`legal/privacy-policy/en/2026-11.md` §2) lists "photo, bio, city" in the
  published profile; `PublishProfileRequest` sends none of the three in v1. It also says the address is collected "if
  chosen"; the address is sent once she adds one, and shown publicly only if she picks "Also on my booking page".
- **R6:** archive with Release and confirm `aps-environment = production` with `codesign -d --entitlements`; generate the
  privacy report from the archive and compare with app-privacy.md §2; take the subscription review screenshot from the
  release candidate; "Apple Silicon Macs" off at submission (D98).

## Keys for the copywriter

No String Catalog key was added, changed or removed (no visible app text in this slice; no batch file).
Texts for bellohub-copywriter to review at round end (App Store Connect texts, English only, internal to Apple):
the App Review notes and the subscription review notes in `docs/store/README.md` "Release readiness" §4.
