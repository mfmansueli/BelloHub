# firebase/: the server (stage S8)

Operational data for booking, the sealed mailbox, push, plan mirroring and deletion (`docs/11-BACKEND-FIREBASE.md`). It
**never holds clinical data**: a client's health form is encrypted in her browser with the professional's public key and
stored here as an opaque envelope for at most 30 days (`docs/06-PRIVACY-SECURITY.md`). The contract the web app and the
iPhone code against is [`functions/API.md`](functions/API.md).

```
firebase/
  firebase.json            dev target: real rules, functions, Hosting (web/dist + /api rewrites), emulators on the default ports
  firebase.test.json       the same on other ports, used by scripts/test-firebase.sh (parallel sessions never collide)
  firebase.prod.json       the ONLY config that may touch the existing project `bello-hub`: deny-all rules, nothing else
  .firebaserc              default = demo-bellohub (cannot reach the cloud); `dev` = bello-hub; `prod` = a demo- placeholder
                           until the owner sends the production project (D78); `bello-hub-deny-all` is an explicit alias
  firestore.rules          the real rules (dev target)            storage.rules   deny all, permanently
  firestore.indexes.json   the one composite index + the TTL policies (D30)
  storage-lifecycle.json   delete sealed-envelope objects after 31 days (a backstop to the cleanup job)
  rules/prod/              deny-all Firestore and Storage rules + empty indexes (what `bello-hub` has today)
  config/<env>.json        regions: FUNCTIONS_REGION europe-west1, DATA_REGION eu, Firestore eur3 (D29)
  functions/               TypeScript, Node 22, ESM, Cloud Functions 2nd gen (see functions/README.md)
  scripts/                 rules-fixtures/ (Swift oracle), sms-regions.mjs
```

## Safety rules of this folder

1. **Deploys go only to `bello-hub`, which is the dev environment (D43, 2026-10-08), through `scripts/deploy-firebase.sh dev`.**
   A bare `firebase deploy` fails on purpose: the default project is `demo-bellohub`. `scripts/deploy-firebase.sh prod`
   refuses while the `prod` alias is the placeholder (D78). See "Deploy and roll back" below.
2. **All tests run on local emulators** with the project id `demo-bellohub`. A `demo-` id never reaches the cloud.
3. **No personal data in logs**, generic errors to clients, secrets only through parameters and Secret Manager, no analytics.

## Requirements

Node 22 (local runs also work on newer Node; the functions declare `"engines": {"node": "22"}`), Java 17+ (the Firestore
emulator), `firebase-tools` 15, and network access for `npm ci` the first time.

## Run the tests

```
scripts/test-firebase.sh              everything: lint, types, build, audit, unit, rules + use cases, Functions emulator
scripts/test-firebase.sh unit         pure rules and contracts only (seconds, no emulator)
scripts/test-firebase.sh emulator     Firestore rules and every use case on the Firestore/Auth/Storage emulators
scripts/test-firebase.sh transport    the deployed entry points through the Functions emulator
RUN_FIREBASE=1 scripts/test.sh fast   the iOS fast plan plus the server suites (opt in; adds a few minutes)
```

It prints only failures and the result; full logs are in `build/logs/firebase-*.log`.

## Run the emulators for the web or iOS work

See "Local development" in `functions/API.md`: `cd firebase/functions && npm ci && npm run build`, then
`cd .. && firebase emulators:start --project demo-bellohub`, then `npm run seed` for the demo professional.

## Deploy and roll back (LP-02)

`scripts/deploy-firebase.sh <dev|prod> <all|functions|hosting|rules|indexes|lifecycle>... [--dry-run] [--yes]` runs the
steps in one fixed order, whatever order they are given in: **functions → hosting → rules (Firestore and Storage) →
indexes** (with the TTL policies). Why this order: an old page against new functions keeps working because every new
field is optional, but a new page against old functions fails on a field the strict input does not know yet
(`docs/agent-notes/verify-fallback.md` §4); rules and indexes come last because the deployed code never needs them newer.
`lifecycle` applies `storage-lifecycle.json` to `<project>.firebasestorage.app` with `gcloud` (or Cloud Console >
Storage > the bucket > Lifecycle: Delete, age 31 days, prefix `inbox/`). `--dry-run` prints the commands and runs none.
`scripts/deploy-hosting-dev.sh` is the same as `deploy-firebase.sh dev hosting`.

A **production** deploy (only after LP-07 sets the alias) needs `--yes` and a clean tree, runs
`scripts/test-firebase.sh static` first and tags HEAD `deploy/prod/<UTC time>` (a local tag: push it). The tag is what
a rollback goes back to.

**Contract with older app builds.** App Review takes days, so a server deploy cannot wait for an app fix, and the
build on her iPhone may be one or two versions old. Every change to `functions/src/contracts` stays readable by the
previous app build: add optional fields, never rename or remove a field or an error code an older build reads, and
keep an old callable answering until no supported build calls it (`scripts/check-server-contract.sh` keeps the Swift
copy in step).

**Roll back**, from the fastest:
1. **Hosting** (the booking page): Firebase Console > Hosting > the site > Release history > the previous release >
   Rollback. Instant, no build. Or `firebase hosting:clone <site>:live@<previous version id> <site>:live --project <alias>`.
2. **Functions**: deploy the previous tag. `git worktree add ../rollback deploy/prod/<previous>`, then in that
   worktree `scripts/deploy-firebase.sh prod functions --yes` (it tags again, which records the rollback). Functions
   have no console rollback; a redeploy of the previous source is the rollback. Secrets and `.env.prod` values are
   read at deploy time, so check the previous tag's `.env.prod` is still right.
3. **Rules and indexes**: the same, with `rules` or `indexes`. An index that was added and is not needed can stay; a
   TTL policy removed by mistake is restored by redeploying the indexes of the previous tag.
4. After any rollback: a booking on the live page end to end, and a note in `docs/PROGRESS.md` with the tag.

## Setting up a new project (H4, production in LP-07)

Not done by Claude Code: it needs accounts, billing and keys that only the owners have (`docs/14-HUMAN-TASKS.md`).

1. Create the project (Blaze plan) in the same Google account; its id should start with `bellohub` or `bello-hub` (the
   CORS list of `functions/src/http/callable.ts` accepts `*.web.app` and `*.firebaseapp.com` only for those site ids;
   `bellohub.app` is always accepted); create Firestore `(default)` in **`eur3`** and the default Storage bucket in the
   **EU** location.
2. Set its id as the `prod` alias in `firebase/.firebaserc` (in place of the `demo-production-project-not-set`
   placeholder; `test/rules/prod-rules.test.ts` checks the prefix) and review `functions/.env.prod`. In the app, set
   `BELLO_PROD_FIREBASE_PROJECT_ID` and the two `[config=Release]` lines in `Config/App.xcconfig`, and add
   `BelloHub/SupportFiles/GoogleService-Info-Prod.plist` (`scripts/check-backend-config.sh` checks they agree).
3. In each project: Authentication > Phone on, SMS region policy **allow-list** = the output of
   `node firebase/scripts/sms-regions.mjs` (D37), an SMS budget alert; upload the APNs auth key (Cloud Messaging); add the iOS
   app and download its `GoogleService-Info.plist` as `BelloHub/SupportFiles/GoogleService-Info-Prod.plist` (step 2).
4. Secret Manager: `firebase functions:secrets:set PHONE_HASH_PEPPER` (a long random value; never rotate it, every stored
   contact is keyed by it) and `firebase functions:secrets:set EMAIL_API_KEY` (the Resend API key, H7; any placeholder
   until the account exists: the key is only read when `EMAIL_FROM` is set) and `firebase functions:secrets:set
   APPLE_SIGNIN_PRIVATE_KEY` (the `.p8` of a Sign in with Apple key, H17, pasted as PEM; any placeholder until the key
   exists: it is only read when `APPLE_SIGNIN_KEY_ID` is set). Later: the Meta token (H13).
5. Optional deploy parameters in `functions/.env.<project>`: `WEB_BASE_URL`, `WHATSAPP_AUTOMATION` (keep equal to the Remote
   Config flag), `ENFORCE_APP_CHECK` (only after App Check works, H5), `PLAN_PRODUCT_IDS`, `EMAIL_FROM`
   (`Bello Hub <agenda@mail.bellohub.app>`, a sender verified at the vendor; empty keeps email off, H7), `EMAIL_REPLY_TO`
   (`appolium.labs@gmail.com` while bellohub.app receives no mail, D64; empty sends no `Reply-To`), `APPLE_ENVIRONMENT`
   and `APPLE_APP_ID` (H14, see `functions/certs/apple/README.md`), `APPLE_SIGNIN_KEY_ID` (H17: the id of the Sign in
   with Apple key whose `.p8` is the secret above; empty keeps `deleteAccount.appleRevocation` at `skipped`), `TRUSTED_PROXY_HOPS` (default 1; behind the Hosting
   rewrites of `/api/<name>` the client IP is probably the second entry from the end of `X-Forwarded-For`, so log that
   header once on the project and set `2` if so; the Hosting emulator adds no entry, so no local test can decide it).
6. Deploy with `scripts/deploy-firebase.sh prod all --yes` (functions → hosting → rules → indexes, see above). The
   hosting step builds `web/` (which also writes the SRI hashes and `/.well-known/bellohub-build.txt`); the page needs no
   per-project build variable (`web/env.d.ts`: same-origin `/api/<name>` rewrites, so its CSP stays `connect-src 'self'`).
   Then run `scripts/test-firebase.sh` locally once more and make a booking on the live page with a throwaway
   professional.
7. TTL policies come with the indexes file (`ttl: true`). If the CLI rejects that key, enable them in the console: Firestore >
   Time-to-live, collection groups `items`, `holds`, `emailCodes`, `emailProofs`, `rate`, `idempotency`, `audit`, `waitlist`,
   `portal`, field `expiresAt`. The `cleanupJob` deletes the same documents anyway, so a missing policy never breaks a promise.
8. Storage backstop: `scripts/deploy-firebase.sh prod lifecycle --yes` (gcloud), or the console rule of "Deploy and roll back".
9. Budget alerts and a monthly cap; PITR with the shortest window and a note in the privacy policy about backups (docs/06 section 7).
10. `firebase.prod.json` and the `bello-hub-deny-all` alias date from before D43, when `bello-hub` was to stay empty: they
    deploy deny-all rules only and are part of no current deploy (`bello-hub` is the dev project).

## What the humans still owe (see docs/agent-notes/backend.md)

H4 projects and keys, H5 App Check, H6 domain and Hosting, H7 email provider (`ResendEmailProvider` is wired: create the
Resend account in the EU region, sign its DPA, verify the sender domain, then set `EMAIL_FROM` and the `EMAIL_API_KEY`
secret), H13 WhatsApp
Business (code and tests exist, disabled), H14 App Store plan verification (`AppleAppStoreVerifier` is wired; it switches
on when Apple's root certificates are in `functions/certs/apple/`, see the README there, plus `APPLE_ENVIRONMENT` and
`APPLE_APP_ID` for Production; until then it answers `NOT_CONFIGURED`), H17 Sign in with Apple revocation on account
deletion (`AppleSignInTokenRevoker` is wired, D44: Certificates, Identifiers & Profiles > Keys > create a key with
"Sign in with Apple" for the `com.bellohub` App ID, note its Key ID, download the `.p8` once; set `APPLE_SIGNIN_KEY_ID` and
the `APPLE_SIGNIN_PRIVATE_KEY` secret; until then `deleteAccount` reports `appleRevocation: "skipped"`).
