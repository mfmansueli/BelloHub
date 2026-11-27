# w5-lp7: LP-07, bello-hub hardened as the production project (D106)

Branch `flow/w5-lp7` from `flow-completeness` (81b2a848). Worktree `.claude/worktrees/w5-lp7`. Scope: wave 5 LP-07 per
D106 (docs/02): one Firebase project, `bello-hub`, now production. Hard rules kept: nothing destructive, no user, doc or
file deleted, no App Check enforcement, `bello-hub-c6f5b` never touched, no secret value read, printed or copied.

## Status

| Item | State | Commit | Tests / check |
|---|---|---|---|
| 1 PITR 7 days + delete protection | done (cloud change, 2026-11-27 11:58 UTC) | n/a (CLI) | `firestore:databases:get`: POINT_IN_TIME_RECOVERY_ENABLED, DELETE_PROTECTION_ENABLED, retention 604800s |
| 2 TTL and Storage lifecycle vs docs/06 and legal | TTL checked (12 live = 12 in the file); bookings purge via cleanupJob at visit + 7 days; lifecycle = console step | docs commit | `firestore:indexes` read-only |
| 3 LP-01/LP-02 for one project | done | bf0aa763 (app), 09f14432 (server), f205d6e3 + cd179265 (wording) | fast 3453 passed, 0 failed; check-backend-config.sh (also proven to fail on c6f5b / diverging configs); test-firebase unit 1097 + static |
| 4 Monitoring | console steps written (docs/14 H4 "Monitoring") | docs commit | none (no gcloud) |
| 5 Secrets by name | done: PHONE_HASH_PEPPER v1, EMAIL_API_KEY v1-2, APPLE_SIGNIN_PRIVATE_KEY v1-2, all ENABLED | n/a | `functions:secrets:get` (versions only) |
| 6 APNs check | written (docs/14 H4 "Push on a TestFlight build"); key HT789D7SSF uploaded dev + prod (coordinator, owner confirmed) | docs commit | owner device check |
| 7 Test-data removal plan | written, NOT executed (docs/14 H4 "Test data before launch") | docs commit | needs the owner's yes |
| 8 Deploy | not needed: no deployable file changed (functions source, web, rules, indexes are identical) | n/a | test-firebase unit + static green |

## What changed

- **App (bf0aa763).** `Config/App.xcconfig`: one `BELLO_FIREBASE_PROJECT_ID = bello-hub` and
  `BELLO_FIREBASE_OPTIONS_FILE = GoogleService-Info-BelloHub` for every configuration; `BELLO_PROD_FIREBASE_PROJECT_ID`
  and `PRODUCTION_PROJECT_NOT_SET` gone. `GoogleService-Info-Dev.plist` renamed `GoogleService-Info-BelloHub.plist`
  (same bytes). `ServerConfig` lost `unsetProductionProject`; fallback names the new file. `ServerConfigTests`: the
  placeholder test became "an unexpanded build setting falls back"; the build test also checks `current == fallback`.
  `scripts/check-backend-config.sh`: refuses `demo-` and `bello-hub-c6f5b` and Debug/Release on different projects.
- **Server (09f14432).** `.firebaserc` = `default: demo-bellohub`, `prod: bello-hub` (`dev` and `bello-hub-deny-all`
  removed). `functions/.env.prod` removed: with alias `prod` -> bello-hub the CLI refuses `.env.prod` beside
  `.env.bello-hub` ("Can't have both dotenv files", firebase-tools functions/env.js), so the first deploy would have
  failed. `.env.bello-hub` keeps the same values, comments updated. `firebase.prod.json` and `rules/prod/` (deny-all)
  removed: deployed to bello-hub they would now lock the live app out (SEC-24 closed). `prod-rules.test.ts` replaced by
  `test/unit/projectTargets.test.ts`; the prod block of `hostingConfig.test.ts` dropped. `scripts/deploy-firebase.sh`:
  always bello-hub (`prod`/`dev` first word optional, same project), every real deploy needs `--yes` + clean tree,
  runs `test-firebase.sh static`, tags `deploy/prod/<UTC>`. `deploy-hosting-dev.sh` calls it. firebase/README.md
  (layout, safety rule 1, deploy and rollback with a PITR data step, "The project, bello-hub"), functions/README, README.
- **Docs.** docs/14 header, item 10, H4 (rewritten), H22, Claude Code's list; docs/04 §backend; docs/06 §7 (PITR 7 days =
  the legal window); wave-5 LP-07 and LP-05 rows; flows backlog SEC-24.

## Decisions taken (small, reversible)

- **No daily backup schedule.** PITR already keeps 7 days, the window the privacy policy promises; a second copy adds
  cost and nothing inside that window. The one-line command (retention 7d, never more) is in docs/14 H4 for the owner's
  word. (I tried to create it; the permission classifier refused it as outside the asked scope, which matches this.)
- **`APPLE_ENVIRONMENT` stays `Sandbox`.** The server verifier is off since D59 (no root certificates); on one project
  TestFlight is Sandbox and the App Store Production, so switching it on needs a verifier that accepts both, not a value.
- **Every deploy is a production deploy** (`--yes`, clean tree, tag). Old commands `deploy-firebase.sh dev ...` still
  parse (a note says dev = prod) but now need `--yes`.
- **Plist named after the project** (`GoogleService-Info-BelloHub`), not after an environment.
- **Deny-all target removed**, not kept "documented as unused": with bello-hub live it is an outage button.

## Merge

`flow-completeness` had no new commits since 81b2a848 when this slice finished: `git merge flow-completeness` was already
up to date, so fast was not rerun. No UI test: no screen changed.

## Left

- Owner (docs/14 H4): monitoring alerts + budget levels (console), Storage lifecycle rule (console), TestFlight push
  check, the yes for the test-data removal.
- Coordinator: docs/PROGRESS.md "RESUME HERE" point 1 still says "Production Firebase: waits for the owner (D78)"; it is
  D106 now (not edited here to avoid a conflict on the coordinator's file).

## Keys for the copywriter

None: no visible string added, changed or removed.
