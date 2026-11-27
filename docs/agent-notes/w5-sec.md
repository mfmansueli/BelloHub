# w5-sec: security and dependency review (wave 5, SC-01..03)

Branch `flow/w5-sec` from `flow-completeness` (f2884868). Worktree `.claude/worktrees/w5-sec`. Plan: docs/plans/wave-5.md
rows SC-01, SC-02, SC-03. Engineering review, not legal advice. Nothing was deployed, pushed or run against bello-hub.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| SC-01 review (functions, rules, web, app network and vault) | done: 36 findings in docs/flows/backlog.md "Security review (wave 5)", SEC-01..SEC-36 | this notes commit | read-only (four reviewers, claims spot-checked in the code) |
| SC-01 fix: no direct public read of `publicProfiles` (SEC-12) | done | f604473c | scripts/test-firebase.sh emulator |
| SC-01 fix: rules header says where the rules are deployed (SEC-24 part) | done | notes commit | none (comment) |
| SC-02 dependency audit | done: functions 0 vulnerabilities; web 7 moderate (dev only); vitest 4.1.12 patch taken | 398c3a0c | scripts/test-web.sh quick |
| SC-03 Replace form key on Privacy | done | e53ae9dd | fast (InboxKeyGenerationTests, PublishingInboxKeyRotationTests, InboxKeyViewModelTests, KeychainKeyStoreTests), only InboxKeyRotationUITests |

## Runs

- Before the merge: `scripts/test.sh fast` 3046 passed (76a3c981); `scripts/test.sh only` InboxKeyRotationUITests,
  AccountUITests backup key, PublishUITests (5) passed after the dialog-button fix (c37dbf10);
  `scripts/test-firebase.sh static` (lint, types, build, audit) and `emulator` (70 rules + 379 use-case tests) passed;
  `scripts/test-web.sh quick` passed (54.5 KB gzip).
- Merged `flow-completeness` (af1b34c2: w5-doc, w5-c0) in ff82b2cc; conflicts in docs only (BREACH-PLAN §4 kept the
  button text, backlog kept both the new JOURNEY rows and the SEC section, wave-5 kept the w5-doc FT-11 note and the SC
  rows); merge-strings and check-strings --final green. After the merge: `fast` 3046 passed with no warning,
  `only` InboxKeyRotationUITests and the backup-key UI test passed.

## SC-03: what was built

- Privacy > Advanced > **Replace form key** (`Screens/Privacy/Advanced/PrivacyAdvancedSection.swift`,
  `InboxKeyViewModel.swift`), shown while the vault is open (the same condition as the Form key row). One
  confirmation (it cannot be undone), a spinner with a VoiceOver label, then "Form key replaced. Your booking form now
  shows <keyId> at the bottom." and the Form key row shows the new id. Offline has its own line; every other failure
  reads one general line; nothing changes on a failure.
- `PublishingService.replaceInboxKey()`: next generation (`KeyManager.replacementInboxKey`) -> `updateInboxKey(compromised:
  true)` -> only then `adoptInboxGeneration` -> republish (the server already wrote the key on the page; the republish
  runs the integrity check of docs/06 3.2 again).
- The generation is a second Keychain item next to the seed (`seed.v1.inboxGeneration`, same service, same sync,
  `AfterFirstUnlock`), so a new iPhone on the same Apple ID publishes the replaced key; `deleteSeed` removes both.
- Opening: generations 1 ... current + 3 are searched (`KeyManager.inboxGenerationLookahead`): every earlier key still
  opens, and an iPhone that has not yet received a replacement made on another one still opens the new forms.
- Self-heal: once per session, before the first publish, a page that serves a later generation of her own key makes
  that generation current here (`PublishingService.adoptServedGeneration`). This covers a crash between the server's
  yes and the Keychain write, and a restore from the 12 words without iCloud Keychain after a replacement: without it
  the app would send back a key the server closed as compromised and the page would stay "refused". Only her seed
  derives those keys, so a served key that is not hers is never adopted (the integrity check handles it).

## Decisions taken (small, reversible)

- **The button always marks the old key as compromised** (D51: it stops accepting forms at once). It exists for the
  breach case only (BREACH-PLAN §4); a routine rotation with the 24 h grace has no use in v1. Copy says a client with
  the form open must send it again.
- **Shown whenever the vault is open**, also before her page is online: the call creates the server account if needed,
  and offline the line says so. Hiding it before going online was considered; it would make the breach step depend on
  a page state she may not understand in a hurry.
- **No re-authentication before the replacement.** The lock already asked Face ID to open the app (D63, "confirm only
  the irreversible": one confirmation dialog). SEC-07 suggests the server ask for a recent sign-in on `updateInboxKey`;
  if that lands, the button needs a fresh Apple sign-in first.
- **`publicProfiles` gets no direct read** (SEC-12): nothing reads it (the web has no Firestore SDK, the app reads the
  served key with `getPublicPage`); the public `get` only let anyone skip the per-IP limit through Firestore REST.
  docs/11 updated. Takes effect on the next rules deploy to dev (coordinator, end of R1).
- **Dependency upgrades: patch only.** vitest and @vitest/coverage-v8 4.1.11 -> 4.1.12 taken. typescript-eslint 8.71.1 ->
  8.74.0 (fixes the minimatch advisory) is a minor bump: not taken, listed (SEC-34). Firebase iOS SDK 13.0.1 -> 13.2.0
  is a minor bump: not taken, listed (SEC-35).

## SC-02: dependency audit

- `npm audit` firebase/functions: 0 vulnerabilities (454 packages; `overrides` keeps @grpc/grpc-js at ^1.14.6).
- `npm audit` web: before 10 moderate, after the patch 7 moderate, all dev-only (typescript-eslint <= 8.72.2 through
  minimatch GHSA-g3hv-75wg-m249); production dependencies (preact, the three @hpke packages, pinned exact) have none.
  The web has no audit step: `scripts/test-web.sh` never runs one and the hosting predeploy runs `npm ci --no-audit`.
- iOS: firebase-ios-sdk 13.0.1 (`upToNextMajor`), products FirebaseCore, FirebaseAuth, FirebaseMessaging only.
  GoogleAppMeasurement, Firestore, grpc and abseil binaries are in Package.resolved because the package graph lists
  them, but no linked product uses them. Every linked module ships its PrivacyInfo.xcprivacy (FirebaseCore, CoreInternal,
  CoreExtension, Installations, Auth, Messaging, GoogleUtilities, GoogleDataTransport, nanopb, Promises/FBLPromises,
  GTMSessionFetcher). They are built from source through SPM, so Apple's signature requirement for binary SDKs does not
  apply. Latest is 13.2.0.
- Node 22 (engines): this Mac has only Node 26; the run on Node 22 was not done (left, SEC-36).

## Left for the coordinator (not in this slice's files)

See docs/flows/backlog.md SEC-01..SEC-36. The P1 rows, in the order I would fix them:
1. SEC-03 and SEC-04 (app, mailbox matching and data requests): clinical-record integrity; small, local fixes in
   `Managers/Mailbox`, `Models/Inbox/MailboxClientMatcher.swift`, `Screens/Alerts/Cards/MailboxRequestCard.swift`. J-app2
   touches the mailbox for FT-10, so it should take them, or this slice after J-app2 merges.
2. SEC-01 (e-mail budget across the project, D77) and SEC-02 (IPv6 /64 buckets, TRUSTED_PROXY_HOPS with SV-05):
   J-server, before external TestFlight.
3. SEC-05 (unverified phone as identity): needs a D-row; server and app.
4. SEC-06 (calendar blocking by unverified requests and holds): J-server.

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-sec.json, 12 languages written by this slice, es-419 and en-GB derived):
`privacy.inboxKey.replace`, `privacy.inboxKey.replace.subtitle`, `privacy.inboxKey.replacing`,
`privacy.inboxKey.replace.confirm.title`, `privacy.inboxKey.replace.confirm.message`,
`privacy.inboxKey.replace.confirm.button`, `privacy.inboxKey.replaced`, `privacy.inboxKey.replace.offline`,
`privacy.inboxKey.replace.failed`. Changed: none. Removed: none. Translator: "form key" follows
`privacy.inboxKey.title` / `.subtitle` in each language (de "Bogen-Schlüssel", es-MX "llave", es "clave").
