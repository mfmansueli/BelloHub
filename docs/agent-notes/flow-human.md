# flow-human: re-check of the owner's task list (2026-11-25)

Branch `flow/human` (from `flow-completeness`). Only `docs/14-HUMAN-TASKS.md` and this file changed. Nothing was
changed in any console, project, DNS record or setting; nothing was deployed; no secret value was read on purpose.

## How each fact was checked (read-only)

| Fact | Check |
|---|---|
| Domain and Hosting | `dig` (A 199.36.158.100, NS Cloudflare, TXT `hosting-site=bello-hub`), `curl` (200 with HSTS and CSP), Hosting API `customDomains` (`HOST_ACTIVE`, `OWNERSHIP_ACTIVE`, `CERT_ACTIVE`) |
| AASA | `curl /.well-known/apple-app-site-association`: `X5392U638Q.com.bellohub`, paths `/*` minus auth paths |
| Legal pages | live JS bundles of `en`, `en-GB`, `pt-BR`: `[OPERATOR_NAME]`, `[OPERATOR_ADDRESS]`, `[OPERATOR_EMAIL]` present; `## 1.` headings stored as paragraphs; router has `/privacy` only (`legal`, `terms` reserved) |
| Mail DNS | DKIM `resend._domainkey.mail`, SPF and MX on `send.mail`, DMARC `p=none` without `rua` on the apex |
| Secrets | `firebase functions:secrets:get` and Secret Manager version metadata: `EMAIL_API_KEY` v1 + v2 (2026-10-11), `PHONE_HASH_PEPPER` v1, `APPLE_SIGNIN_PRIVATE_KEY` v1 only (2026-10-09, placeholder time); no `WHATSAPP_ACCESS_TOKEN` |
| Functions params | `firebase/functions/.env.bello-hub`: `EMAIL_FROM` set, `EMAIL_REPLY_TO` and `APPLE_SIGNIN_KEY_ID` empty |
| Auth | Identity Toolkit config: Apple provider enabled; Phone provider enabled, SMS allow-list of 19 regions; authorized domains do not include `bellohub.app` (unused: the web does not sign in) |
| Firestore | `eur3`, PITR off, delete protection off; TTL active on 10 collection groups |
| Storage | `bello-hub.firebasestorage.app` in `EUROPE-WEST1`, no lifecycle rule (`firebase/storage-lifecycle.json` not applied) |
| Billing | `billingEnabled: true`; budgets unreadable (Budget API off) |
| App Check | API not enabled in the project |
| Projects | `bello-hub` only for Bello Hub; one iOS app |
| Signing | `xcodebuild -showBuildSettings` (team, bundle id, entitlements); profile "iOS Team Provisioning Profile: com.bellohub" until 2027-10-12 with iCloud, Push, Sign in with Apple, App Attest; no associated domains; only an Apple Development identity |
| Xcode | 27.2 (27B52) |
| GitHub | `gh auth status` (two accounts), `gh api repos/mfmansueli/BelloHub` `push: true` |
| APNs | owner's real-iPhone push report in `push-messages.md` (2026-10-11) |

Not checkable from here: App Store Connect (no API key on this Mac), CloudKit Production schema, Resend DPA and region,
budgets, whether Mateus is on the Apple team.

Incident: the Identity Toolkit config response printed the project's password-hash parameters (signer key) into this
session's output. It was not written to any file; the project uses no password sign-in. Rotating it is not possible
and not needed, but future checks should request only the `signIn.*.enabled` fields.

## Follow-ups for Claude Code (code, not owner tasks)

1. `/terms` and `/help` pages; fix `docs/store/*.md` URLs (`/legal/terms`, `/legal/privacy` do not exist).
2. `web/scripts/build-legal.ts`: turn `##` lines into headings (today shown as "## 1. Who we are").
3. Apply `firebase/storage-lifecycle.json` to the default bucket.
4. Optional: `applinks:bellohub.app` entitlement.
5. Stale markers: `createDeps.ts` `TODO(HUMAN-H14)` (root certificates, gone since D59) and `TODO(HUMAN-H17)` (Apple key, now
   H22); `docs/store/README.md` TestFlight section; the "Before the first real client" block in `docs/PROGRESS.md`.
