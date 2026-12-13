# firebase/: the server (stage S8)

Operational data for booking, the sealed mailbox, push, plan mirroring and deletion (`docs/11-BACKEND-FIREBASE.md`). It
**never holds clinical data**: a client's health form is encrypted in her browser with the professional's public key and
stored here as an opaque envelope for at most 30 days (`docs/06-PRIVACY-SECURITY.md`). The contract the web app and the
iPhone code against is [`functions/API.md`](functions/API.md).

```
firebase/
  firebase.json            the one deploy config: rules, functions, Hosting (web/dist + /api rewrites), emulators
  firebase.test.json       the same on other ports, used by scripts/test-firebase.sh (parallel sessions never collide)
  .firebaserc              default = demo-bellohub (cannot reach the cloud); `prod` = bello-hub, the one project (D106)
  firestore.rules          the rules of bello-hub                 storage.rules   deny all, permanently
  firestore.indexes.json   the one composite index + the TTL policies (D30)
  storage-lifecycle.json   delete sealed-envelope objects after 31 days (a backstop to the cleanup job)
  config/<env>.json        regions: FUNCTIONS_REGION europe-west1, DATA_REGION eu, Firestore eur3 (D29)
  functions/               TypeScript, Node 22, ESM, Cloud Functions 2nd gen (see functions/README.md)
  scripts/                 rules-fixtures/ (Swift oracle), sms-regions.mjs
```

## Safety rules of this folder

1. **`bello-hub` is the one project and it is production (D106, 2026-11-27).** Deploys go there only through
   `scripts/deploy-firebase.sh` (needs `--yes`, a clean tree, tags the deploy). A bare `firebase deploy` fails on
   purpose: the default project is `demo-bellohub`. The empty project `bello-hub-c6f5b` is never used. Firestore has
   point-in-time recovery (7 days) and delete protection on. See "Deploy and roll back" below.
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

## Deploy and roll back (LP-02, D106)

`scripts/deploy-firebase.sh [prod] <all|functions|hosting|rules|indexes|lifecycle>... [--dry-run] [--yes]` deploys to
`bello-hub` (the alias `prod`; the old word `dev` still works and means the same project) in one fixed order, whatever
order the steps are given in: **functions → hosting → rules (Firestore and Storage) → indexes** (with the TTL policies).
Why this order: an old page against new functions keeps working because every new field is optional, but a new page
against old functions fails on a field the strict input does not know yet (`docs/agent-notes/verify-fallback.md` §4);
rules and indexes come last because the deployed code never needs them newer. `lifecycle` applies
`storage-lifecycle.json` to `bello-hub.firebasestorage.app` with `gcloud` (not installed here; the console steps are in
`docs/14-HUMAN-TASKS.md` H4). `--dry-run` prints the commands and runs none. `scripts/deploy-hosting-dev.sh` is the same
as `deploy-firebase.sh hosting`.

Every deploy is a production deploy: it needs `--yes` and a clean tree, runs `scripts/test-firebase.sh static` first and
tags HEAD `deploy/prod/<UTC time>` (a local tag: push it). The tag is what a rollback goes back to; `git tag -l
'deploy/prod/*'` lists what went live and when.

**Contract with older app builds.** App Review takes days, so a server deploy cannot wait for an app fix, and the
build on her iPhone may be one or two versions old. Every change to `functions/src/contracts` stays readable by the
previous app build: add optional fields, never rename or remove a field or an error code an older build reads, and
keep an old callable answering until no supported build calls it (`scripts/check-server-contract.sh` keeps the Swift
copy in step).

**Roll back**, from the fastest:
1. **Hosting** (the booking page): Firebase Console > Hosting > the site > Release history > the previous release >
   Rollback. Instant, no build. Or `firebase hosting:clone <site>:live@<previous version id> <site>:live --project <alias>`.
2. **Functions**: deploy the previous tag. `git worktree add ../rollback deploy/prod/<previous>`, then in that
   worktree `scripts/deploy-firebase.sh functions --yes` (it tags again, which records the rollback; a tag from before
   D106 may still want the word `prod` or `dev` first). Functions have no console rollback; a redeploy of the previous
   source is the rollback. Secrets and `functions/.env.bello-hub` values are read at deploy time, so check the previous
   tag's file is still right.
3. **Rules and indexes**: the same, with `rules` or `indexes`. An index that was added and is not needed can stay; a
   TTL policy removed by mistake is restored by redeploying the indexes of the previous tag.
4. **Data** (a bad write, a bad job): Firestore point-in-time recovery keeps every version of the last 7 days. Read a
   document as it was with a read at that time, or clone the database to a new one at a minute in that window (Console >
   Firestore > Disaster recovery, or `firebase firestore:databases:clone` to a new database id with a snapshot time) and copy back only what is
   needed. Never restore over the live database without the owner's yes: anything deleted on purpose in between (a
   client's deletion request) must stay deleted.
5. After any rollback: a booking on the live page end to end, and a note in `docs/PROGRESS.md` with the tag.

## The project, bello-hub (H4, LP-07, D106)

What is set and how to read it again (read-only commands; the owner-only steps are in `docs/14-HUMAN-TASKS.md` H4):

1. Blaze plan; Firestore `(default)` in **`eur3`**, Standard edition; Storage bucket `bello-hub.firebasestorage.app` in
   **EUROPE-WEST1**; functions in `europe-west1` (D29). The CORS list of `functions/src/http/callable.ts` accepts
   `bellohub.app` and the `*.web.app` / `*.firebaseapp.com` sites whose id starts with `bellohub` or `bello-hub`.
2. **Point-in-time recovery ON (7 days) and delete protection ON** since 2026-11-27 (LP-07):
   `firebase firestore:databases:get "(default)" --project bello-hub` shows `POINT_IN_TIME_RECOVERY_ENABLED`,
   `DELETE_PROTECTION_ENABLED` and a version retention of `604800s`. Seven days is the backups window the legal texts
   promise ("from our server backups within 7 days after that"). A daily backup schedule is not set (PITR already covers
   the same 7 days); if the owner wants one: `firebase firestore:backups:schedules:create --project bello-hub
   --recurrence DAILY --retention 7d` (never a retention above 7 days, or the legal window breaks).
3. TTL policies come with the indexes file (`ttl: true` on `expiresAt` of `audit`, `bookingAttempts`, `emailCodes`,
   `emailProofs`, `holds`, `idempotency`, `items`, `lapsedLinks`, `pagePreviews` (D280), `portal`, `rate`, `trustedDevices`, `waitlist`);
   `firebase firestore:indexes --project bello-hub` lists them. Bookings and reschedule requests have no TTL: `cleanupJob`
   (every 10 minutes) deletes them at `purgeAt` (the visit's end plus 7 days, D30), and it also deletes everything the TTL
   policies cover, so a missing policy never breaks a promise.
4. Storage backstop (`storage-lifecycle.json`, `inbox/` objects after 31 days): the console steps are in docs/14 H4.
   `cleanupJob` deletes expired envelopes and unmatched blobs every 10 minutes anyway.
5. Secrets (Secret Manager): `PHONE_HASH_PEPPER` (never rotate: every stored contact is keyed by it), `EMAIL_API_KEY`
   (the Resend key, reused, D77/D106), `APPLE_SIGNIN_PRIVATE_KEY` (H22). Check by name only:
   `firebase functions:secrets:get <NAME> --project bello-hub` lists versions and states, never the value. Never run
   `functions:secrets:access`.
6. Parameters: `functions/.env.bello-hub` (no secrets; `test/unit/projectTargets.test.ts` pins it). The CLI refuses a
   second file for the same project (`.env.prod` beside `.env.bello-hub`), so there is only one.
7. Deploy with `scripts/deploy-firebase.sh all --yes`. The hosting step builds `web/` (which also writes the SRI hashes
   and `/.well-known/bellohub-build.txt`); the page needs no per-project build variable (`web/env.d.ts`: same-origin
   `/api/<name>` rewrites, so its CSP stays `connect-src 'self'`). Then a booking on the live page.
8. After launch, tests run only on the emulators (`scripts/test-firebase.sh`), never against bello-hub's data (D106).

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
