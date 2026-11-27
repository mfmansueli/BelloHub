# 14 · Human tasks (for Iago and Mateus)

Things the code cannot do on its own. Claude Code builds everything around them with fakes and emulators and marks the
integration point `TODO(HUMAN-Hn)`. Each task says **who**, **when it is needed**, **exact steps**, and **what Claude Code
expects as the result**. Claude Code keeps this file current: it checks each task against the repository and the real
services (read-only) and writes down how it checked.

Who is who: **Iago** owns the Apple Developer account (Individual, team `X5392U638Q`), the product, `pt-BR` and the
business side; the Mac that runs Claude Code is his. **Mateus** owns Firebase and engineering support.

Status: ✅ done (how it was checked, and when) · 🤖 Claude Code can do it (and what it needs from you, if anything) ·
👤 only you (identity, money, contracts, Apple or Meta account ownership, a phone in your hand) · ❓ could not check
(and what would settle it). Last full check: **2026-11-25**.

Standing decisions this list respects: `bello-hub` is the one Firebase project and it is production (D106, 2026-11-27); App Check enforcement stays off (D43); legal
texts are Claude's and nobody reviews the languages (D40, D41); no company yet, so no WhatsApp API and no SMS: e-mail
through Resend is the only automatic channel (D57), on the free plan until there are customers (D77); the 12-word recovery
key is out of the everyday path (D63, 94d512bf); the empty project `bello-hub-c6f5b` is never used and the test data in `bello-hub` goes only
with your yes (D106, H4); support stays the Appolium Labs Gmail (D79). Wave 5 (`docs/plans/wave-5.md`) orders what is left.

---

## What is left for you

In order of what unblocks the most. Times are for one person who already has the logins.

1. ✅ **Done (account level, 2026-11-25): the same developer account already sells Cue Studio and Alba.** App Store Connect: agreements, tax and bank (👤, about 30 min).** Without the Paid Apps agreement no subscription
   can be bought, not even in the sandbox. Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com) →
   **Business** → accept **Paid Apps**, then fill in **Tax** (Brazil and the US forms it asks for) and **Bank account**.
   Status shows "Active" when Apple has processed it (can take a day). (H16)
2. ✅ **Done (2026-11-25): Apple ID 6820558484, primary language English (U.S.), SKU com.bellohub.** Create the app record (👤, 5 min).** Apple's API cannot create it. App Store Connect → **Apps** → **+** → **New App**:
   platform iOS, name **Bello Hub**, primary language Portuguese (Brazil), bundle id **com.bellohub** (it is already in
   the list), SKU `bellohub`, full access. Nothing else on that screen. (H14)
3. ✅ **Done (2026-11-25): key XFAPGN7DQC "Claude code", App Manager; the Pro plans, 350 prices, grace period, categories, content rights and age rating were created with it (docs/store/README.md).** An App Store Connect API key for Claude Code (👤, 5 min).** With it Claude Code does the rest of the store work:
   the two subscription products and their prices, Billing Grace Period, metadata in every language, screenshots, review
   notes, age rating, TestFlight groups and the build upload. Steps: App Store Connect → **Users and Access** →
   **Integrations** → **App Store Connect API** → **Team Keys** (if it asks, click **Request Access** first) → **+**,
   name `Claude Code`, access **Admin** → **Generate** → **Download** the `.p8` file (only once). Move the file to
   `~/.appstoreconnect/private_keys/` on this Mac (create the folder; never put it in the repository) and tell Claude
   Code the **Key ID** and the **Issuer ID** shown on that page. (H14)
4. ✅ **Who runs Bello Hub, for the legal texts (done 2026-11-25).** You decided: the same operator as Cue Studio,
   *Appolium Labs (Iago Xavier de Lima)*, `appolium.labs@gmail.com`, `Via Venasca 25, 10139 Torino (TO), Italia` (the
   full postal address since 2026-11-27, D105; `Config/Legal/operator.json`). The web
   pages and the app fill their legal texts from it; the same e-mail is the support address and the `Reply-To` while
   bellohub.app receives no mail (D64). The EU trader declaration (item 7) uses the same data. (H17-operator)
5. **A Cloudflare API token (👤, 5 min).** Lets Claude Code give bellohub.app a mailbox of its own (Cloudflare Email
   Routing forwarding to your Gmail, so support and the `Reply-To` can move off `appolium.labs@gmail.com`, D64), DMARC
   reports and a `www` redirect, without you touching DNS again. Steps: [dash.cloudflare.com](https://dash.cloudflare.com) → **My Profile** → **API Tokens** →
   **Create Token** → **Create Custom Token**; permissions **Zone · DNS · Edit**, **Zone · Email Routing Rules · Edit**,
   **Zone · Zone Settings · Edit**, **Account · Email Routing Addresses · Edit**; zone resources: **Include · Specific zone ·
   bellohub.app** → **Create**. Save the token in this Mac's Keychain
   (`security add-generic-password -s bellohub-cloudflare -a claude -w`, it asks for the token without showing it) and tell
   Claude Code it is there. Afterwards you click one confirmation link Cloudflare e-mails to your Gmail. (H6, H7)
6. ✅ **Done (2026-11-25): key A4PZ46U4AZ, private key in Secret Manager `APPLE_SIGNIN_PRIVATE_KEY` of bello-hub, `APPLE_SIGNIN_KEY_ID` set, functions deployed.** Sign in with Apple key (👤, 5 min).** [developer.apple.com/account](https://developer.apple.com/account) →
   **Certificates, IDs & Profiles** → **Keys** → **+** → name `Bello Hub Sign in with Apple`, tick **Sign in with Apple**
   → **Configure** → primary App ID **com.bellohub** → **Save** → **Continue** → **Register** → **Download** the `.p8` (only
   once). Put it in `~/.appstoreconnect/private_keys/` too and tell Claude Code its **Key ID**. Claude Code stores it in
   Secret Manager without opening it, sets `APPLE_SIGNIN_KEY_ID`, redeploys and deletes the local copy if you want.
   Without it, deleting an account does not revoke the Apple sign-in (D44). (H22)
7. ✅ **Done at account level (2026-11-25, the account already sells in the EU).** EU trader declaration and seller name (👤, 10 min, before any EU storefront).** App Store Connect → **Business** →
   your account → **Compliance** → **Digital Services Act** → declare that you are a **trader** and give the same
   address, phone and e-mail as item 4; Apple shows them on the product page. Decide also whether the seller stays
   *Iago Xavier de Lima* (Individual account) or moves to a company later (needs a D-U-N-S number). (H16)
8. **App Privacy answers (👤, 10 min, or let Claude Code drive your browser).** Apple's API has no endpoint for them.
   App Store Connect → the app → **App Privacy** → **Get Started**, answer exactly as `docs/store/app-privacy.md` says,
   then **Publish**. If you prefer, open Chrome with the Claude extension and Claude Code fills it while you watch. (H14)
<<<<<<< HEAD
9. **CloudKit schema to Production (👤, 5 min, before the first TestFlight build; iCloud sync ships on, D102).**
   First write the schema to Development from your iPhone: `scripts/run-device.sh "iago Lima iphone" -initCloudKitSchema`
   (a Debug build, signed in to iCloud), wait a minute. Then [icloud.developer.apple.com](https://icloud.developer.apple.com)
   → **CloudKit Database** → container **iCloud.com.bellohub** → **Development** → **Schema** → check the record type
   **CD_VaultItem** is there → **Deploy Schema Changes…** → **Deploy**. Repeat whenever Claude Code says the model
   changed. Without it TestFlight and App Store records do not sync. (H2)
10. ⏸ **Postponed by the owner (2026-11-25): keep using bello-hub until he resumes; he started a project and will finish later.** Production Firebase: decide (👤, 2 min; 5 min more for a new project).** Either "promote `bello-hub`" (Claude Code
    turns on point-in-time recovery and delete protection and keeps it), or "new project": create it in the
    [Firebase console](https://console.firebase.google.com) (Blaze plan, your billing account; create nothing else in it) and
    give Claude Code the id; Claude Code does Firestore `eur3`, rules, indexes, TTL, functions, Hosting, the iOS app and
    secrets, except **the APNs key upload** (Project settings → Cloud Messaging → upload the `.p8` you already have) and
    **a budget alert** (Billing → Budgets & alerts → 5 EUR), which stay yours. (H4)
=======
9. **CloudKit schema to Production (👤, 2 min, before the first TestFlight build).**
   [icloud.developer.apple.com](https://icloud.developer.apple.com) → **CloudKit Database** → container
   **iCloud.com.bellohub** → **Deploy Schema Changes…** → **Deploy**. Repeat whenever Claude Code says the model changed.
   Without it TestFlight users' records do not sync. (H2)
10. ✅ **Decided (D106, 2026-11-27): `bello-hub` is production.** Done by Claude Code the same day: point-in-time
    recovery (7 days) and delete protection on, the app and the deploy scripts point at the one project (H4). The APNs
    key (HT789D7SSF) is uploaded for development and production. Left for you, all in H4: **(a)** the monitoring alerts
    and budget levels (👤 about 20 min in the console, exact steps in H4 "Monitoring"; or let Claude Code drive your
    browser), **(b)** the push check on the first TestFlight build (👤 5 min, H4 "Push on a TestFlight build"), **(c)** your
    yes for removing the test data before launch (👤 0 min to say it, the plan is H4 "Test data before launch"). (H4)
>>>>>>> flow-completeness
11. ✅ **Done (2026-11-25): the owner turned the Phone provider off in the console.** Say "yes, turn off phone sign-in in Firebase Auth" (👤, 0 min).** v1 signs in with Apple only and sends no SMS, but
    the Phone provider is still on with a 19-country allow-list, which leaves a door open to SMS-pumping costs. Claude Code
    turns it off on your word. (H20)
12. **Resend: two checks (👤, 5 min).** Accept Resend's Data Processing Agreement (linked from
    [resend.com/legal](https://resend.com/legal); keep the signed copy outside the repository); in the Resend dashboard → **Domains** → `mail.bellohub.app`, note the region shown (EU is the plan).
    Then book a test visit on your own page with a Gmail and an Outlook address and confirm the code lands in the inbox,
    not in spam. (H7)
13. **Real-iPhone checks (👤, 1 to 2 h, after the first TestFlight build; H23 about 2 h more).** The lists in H3, H8, H19 and H23 below: Face ID,
    camera, contacts and CSV import, VoiceOver, scrolling 2,000 clients, Apple Calendar, the booking page opened inside
    WhatsApp and Instagram. Write what you see in `docs/PROGRESS.md` or just tell Claude Code; it fixes them.
14. **Breach plan duties (👤, 20 min, before the first real professional).** Read `docs/BREACH-PLAN.md`, decide who is on
    call and where the private incident log lives (not in the repository). (H18)
15. **Optional, any time:** add Mateus to the Apple team (App Store Connect → Users and Access → **+**, role Admin; 2 min,
    H1); open markets when you decide (H15).

Everything else is either done or Claude Code's job (list at the end).

---

## All tasks

| Id | Task | Status | Needed by |
|---|---|---|---|
| H1 | Xcode signing and capabilities | ✅ signing, App ID and capabilities · 👤 add Mateus (optional) · 🤖 universal links entitlement | done |
<<<<<<< HEAD
| H2 | CloudKit schema to Production (sync ships on, D102) | 👤 (5 min) · ❓ current state | before TestFlight |
| H3 | Two iPhones: iCloud sync, restore without backup | 👤 (1 h) | after H2, before submission |
| H4 | Firebase: projects, billing, Auth, Storage, APNs, TTL, secrets, budgets | ✅ dev complete · 👤 prod decision · 🤖 the rest | before launch |
=======
| H2 | CloudKit schema to Production | 👤 (2 min) · ❓ current state | before TestFlight |
| H3 | Real iPhones: sync, AI and voice checks | 👤 | after TestFlight build |
| H4 | Firebase: the one project bello-hub (D106): billing, Auth, Storage, APNs, TTL, PITR, secrets, monitoring, budgets | ✅ production hardening (PITR, delete protection, TTL, secrets, APNs) · 👤 monitoring alerts, budget levels, Storage lifecycle rule, TestFlight push check, yes for the test-data removal | before launch |
>>>>>>> flow-completeness
| H5 | App Check providers and enforcement | 🤖 providers (post-v1) · enforcement stays off (D43) | before scaling |
| H6 | Domain `bellohub.app`, DNS, Hosting | ✅ | done |
| H7 | Transactional e-mail (Resend) | ✅ dev · 👤 DPA and inbox check | before real clients |
| H8 | In-app browser tests on real phones | 👤 | after TestFlight build |
| H9 | Google Calendar OAuth | optional, v1.1 | — |
| H10 | Native reading of the languages | not planned (D41) | — |
| H11 | Legal review per market | after sales (D40) | — |
| H12 | Fonts | ✅ | done |
| H13 | WhatsApp Business (Meta) | post-v1, needs a company | — |
| H14 | App Store Connect: app record, subscriptions, privacy labels, TestFlight | ✅ app record (6820558484), API key, Pro plans and prices · 👤 App Privacy · 🤖 the rest | before TestFlight |
| H15 | Open markets | 👤 decision (D40: every market possible) | at your discretion |
| H16 | Agreements, tax, bank, EU trader, seller name, release Xcode | 👤 · ✅ release Xcode | before subscriptions / EU |
| H17 | GitHub CLI and push access | ✅ | done |
| H17-operator | Operator name, address and contact for the legal texts | ✅ | done |
| H18 | Breach plan duties | 👤 | before the first real professional |
| H19 | Release-candidate checks on a real iPhone | 👤 | before external TestFlight |
| H20 | Phone sign-in decision | ✅ decided: Apple only in v1 · ✅ Phone provider off (2026-11-25) | done |
| H21 | Automated WhatsApp and SMS | post-v1, needs a company | — |
| H22 | Sign in with Apple key (.p8) | ✅ key A4PZ46U4AZ stored, functions deployed (2026-11-25) | done |
| H23 | Accessibility device pass | 👤 (about 2 h) | before external TestFlight |

---

### H1 · Xcode signing and capabilities
- ✅ **Signing works (checked 2026-11-25).** `xcodebuild -showBuildSettings` gives `DEVELOPMENT_TEAM = X5392U638Q`,
  `PRODUCT_BUNDLE_IDENTIFIER = com.bellohub`, automatic signing, `CODE_SIGN_ENTITLEMENTS` from `Config/`. The installed
  profile "iOS Team Provisioning Profile: com.bellohub" (valid until 2027-10-12) carries iCloud/CloudKit
  (`iCloud.com.bellohub`), Push, Sign in with Apple and App Attest. `BelloHub/SupportFiles/BelloHub.entitlements` has the
  same four.
- 🤖 **No distribution certificate yet** (only "Apple Development" in the keychain). Xcode's automatic signing creates the
  Apple Distribution certificate at the first archive; with the API key of H14 Claude Code archives and uploads itself.
- 🤖 **Universal links are not wired.** `https://bellohub.app/.well-known/apple-app-site-association` is served (app id
  `X5392U638Q.com.bellohub`), but the app has no `com.apple.developer.associated-domains` entitlement, so a booking link
  never opens the app. Decided for v1 (wave 5 LP-06, w5-l0): **not wired**. Every link in v1 is a client's page
  (booking, manage, form, check-in); opening them in the app would stop her previewing her own page as a client sees
  it, and the app has no screen for them. Reversible: add `applinks:bellohub.app` with the paths that need the app
  when such a link exists.
- 👤 **Optional:** add Mateus to the team (App Store Connect → Users and Access → **+**, role Admin, or App Manager plus
  Developer). ❓ whether he is already in: the API key of H14 settles it.

### H2 · CloudKit schema
👤 iCloud sync of the vault ships **on** (D102), so this is needed before the first TestFlight or App Store build, and
again after any build that changes the vault model (it should not: one table, D2). Debug builds sync with the
**Development** environment; TestFlight and App Store builds with **Production**, which only has what you deploy.
1. On your iPhone, signed in to iCloud: `scripts/run-device.sh "iago Lima iphone" -initCloudKitSchema`. The Debug build
   writes every field of the vault's record type to Development (`CloudKitSchemaInitializer`); the mirroring alone
   would only create the fields that happen to have a value, and a field missing in Production breaks sync there.
2. [icloud.developer.apple.com](https://icloud.developer.apple.com) → **CloudKit Database** → container
   `iCloud.com.bellohub` → environment **Development** → **Schema → Record Types**: `CD_VaultItem` is listed, with
   fields such as `CD_plain`, `CD_sealed`, `CD_textKey`, `CD_blob` (most of them marked *Encrypted*: that is the
   end-to-end encryption of docs/06 §4.5; it cannot be changed after the deploy).
3. **Deploy Schema Changes…** → review → **Deploy** to Production.
**Expected:** a line in `PROGRESS.md` with the date and "H2 deployed". ❓ Not checked by Claude Code: reading the
schema needs a CloudKit management token or your login.

### H3 · Real devices: iCloud sync on two iPhones (required before submission, D102)
👤 About 1 hour. What you need: **two iPhones** (iOS 26+) signed in to **the same Apple Account**, with **iCloud** on
for Bello Hub (Settings → your name → iCloud → Saved to iCloud → Bello Hub on, and **Passwords and Keychain** on), both
on Wi-Fi. Phone **A** is the one with your workspace; phone **B** must start **without** Bello Hub (delete the app on B
first). Use a TestFlight build after H2 (Production), or a Debug build from `scripts/run-device.sh` on both (Development:
then run `-initCloudKitSchema` once first). Write each result (✅ or what you saw) in `docs/PROGRESS.md` or tell
Claude Code.

1. **Status on A.** More → Privacy and security → *Where your data lives*: the **In your iCloud** row says *Up to date*
   (or *Syncing* for a moment). Expected: never *Not syncing*.
2. **First copy (restore without a backup).** On A create a test client with a phone, a visit, a treatment record and
   two photos. Install Bello Hub on B and sign in with the same Apple ID. Do **not** restore any backup. On *About you*
   expect the *Welcome back* notice saying your records come back from iCloud, a spinner *Looking for your records in
   iCloud*, then, within a few minutes, **Your records are back** with **Open my workspace**. Tap it: Home opens with
   your profile, no setup to repeat, and Face ID is not asked for the 12 words (the key came with iCloud Keychain).
   The client, the visit, the record and both photos are there. If B shows the setup and no notice after 10 minutes,
   write it down and do not tap Continue (it would make a second workspace).
3. **A to B and back.** Edit the client's note on A; within a minute it shows on B (pull to refresh or reopen the
   screen). Add a visit on B; it shows on A.
4. **Offline on both.** Airplane mode on A and B. Privacy shows *Offline...*. Edit a different client on each. Airplane
   mode off: both edits are on both phones within a few minutes.
5. **Same client on both, offline.** Edit the same client's note differently on A and B while offline, then reconnect.
   Expected: one version wins on both phones (the last one saved), nothing is duplicated, nothing else is lost.
6. **Delete a client.** On A: the client → Edit → Delete data. The dialog says it goes from this iPhone **and your
   iCloud**. On B the client, the visit, the record and the photos are gone within a few minutes; the free-registration
   count does not go down (D42).
7. **iCloud full** (only if you have an account at its quota, or a test Apple Account with the free 5 GB filled):
   Home shows *iCloud is full: new changes stay on this iPhone*; Privacy says the storage is full; the app keeps
   working. Free some space: the line goes away by itself after the next sync.
8. **Signed out of iCloud** (on B only, it asks for the Apple Account password): Privacy says *Not syncing. Sign in to
   iCloud in Settings...*, Home says nothing. Note whether B's records stay on B (iOS may remove the synced copy from
   an iPhone that leaves iCloud; the iCloud copy and A keep everything). Sign in again: the records come back.
9. **Reinstall on A.** Delete the app on A and install again, sign in: as in step 2, *Your records are back* → Open
   my workspace. The free-registration count is the same as before.
10. **12-word key, rescue only (D63).** Only if you want to check it: on B, turn iCloud Keychain off, delete and
    reinstall the app; the Locked screen offers *Use my 12-word backup key*; with the words the records open.
11. **Time and space.** If you have a large test workspace: how long until B had everything, and the iCloud space
    Bello Hub uses (Settings → your name → iCloud → Manage Storage).
**Do not** test with two different Apple Accounts on the same Bello Hub account: the vault follows the iPhone's iCloud
account (docs/06 §4.5). Voice is unavailable in v1 (D53); when it ships, run transcription in Portuguese (Brazil) first
and record results in `docs/spikes/VOICE-LANGUAGE-MATRIX.md`.

### H4 · Firebase (`bello-hub`, the one project, production since D106)
`bello-hub` is the only Firebase project and it is production (D106, 2026-11-27; it replaces "dev project" of D43 and
the separate production project of D78/D103). The empty project `bello-hub-c6f5b` is never used. Debug and Release
builds, `firebase/.firebaserc` (`prod` = `bello-hub`, the default is a `demo-` id) and `scripts/deploy-firebase.sh`
all point at it (wave 5 LP-07). Checked 2026-11-27 with the Firebase CLI (read-only unless said):
- ✅ Blaze billing on (since the start; Google's credit runs to 2027-01-07).
- ✅ **Point-in-time recovery ON, 7 days, and delete protection ON** (turned on by Claude Code 2026-11-27 with
  `firebase firestore:databases:update`; `firebase firestore:databases:get "(default)" --project bello-hub` shows
  `POINT_IN_TIME_RECOVERY_ENABLED`, `DELETE_PROTECTION_ENABLED`, retention `604800s`). Seven days is the window the
  privacy policy promises ("from our server backups within 7 days after that"). No backup schedule (PITR covers the same
  7 days); if you want one, say so: `firebase firestore:backups:schedules:create --project bello-hub --recurrence DAILY
  --retention 7d` (never above 7 days).
- ✅ Firestore `(default)` in `eur3`, rules, indexes and the functions in `europe-west1` deployed.
- ✅ TTL policies **active** on `expiresAt` of `audit`, `bookingAttempts`, `emailCodes`, `emailProofs`, `holds`,
  `idempotency`, `items`, `lapsedLinks`, `portal`, `rate`, `trustedDevices`, `waitlist` (`firebase firestore:indexes
  --project bello-hub`; the same twelve as `firebase/firestore.indexes.json`). Bookings and reschedule requests leave 7
  days after the visit through `cleanupJob` (every 10 minutes, `purgeAt`), as the legal texts say; envelopes within 30
  days.
- ✅ Default Storage bucket `bello-hub.firebasestorage.app` in `EUROPE-WEST1`.
- ✅ Secrets exist (names and version states only, never a value): `PHONE_HASH_PEPPER` (1 version, enabled),
  `EMAIL_API_KEY` (the current Resend key, reused, 2 versions enabled), `APPLE_SIGNIN_PRIVATE_KEY` (2 versions enabled).
- ✅ APNs auth key `HT789D7SSF` (team `X5392U638Q`) uploaded for development and production (owner, in the console);
  Release builds ask for `aps-environment` = production (`Config/App.xcconfig`, pinned by `scripts/check-project-settings.sh`).
- ✅ Sign in with Apple provider enabled in Firebase Auth; Phone provider off (H20).
- 👤 **Storage lifecycle rule (2 min).** `firebase/storage-lifecycle.json` (delete `inbox/` objects after 31 days) is a
  backstop: `cleanupJob` already deletes sealed envelopes within 30 days. gcloud is not installed here, so it is a
  console step: [console.cloud.google.com/storage/browser?project=bello-hub](https://console.cloud.google.com/storage/browser?project=bello-hub)
  → bucket `bello-hub.firebasestorage.app` → **Lifecycle** → **Add a rule** → action **Delete object** → conditions
  **Age: 31 days** and **Object name matches prefix: `inbox/`** → **Create**. ❓ Not read: without gcloud the bucket's
  current rules cannot be read from here; the Lifecycle tab shows them.
- ❓ Budget alert: you created one on 2026-10-08 (5 EUR); the Budget API is off, so it could not be read. See
  "Monitoring" below for the levels to set.

#### Monitoring (👤 about 20 min in the console; gcloud is not installed and the Firebase CLI cannot create alerts)
Everything below sends e-mail to the support inbox. Do the notification channel first.
1. **Notification channel.** [console.cloud.google.com/monitoring/alerting?project=bello-hub](https://console.cloud.google.com/monitoring/alerting?project=bello-hub)
   → **Edit notification channels** → **Email** → **Add new** → `appolium.labs@gmail.com`, name `Support` → **Save**.
2. **Budgets.** [console.cloud.google.com/billing](https://console.cloud.google.com/billing) → the billing account →
   **Budgets & alerts** → edit the 5 EUR budget (or **Create budget**): scope **Projects: bello-hub**, all services;
   **Credits: untick "Promotions and others"** (so the alerts count real usage while Google's credit pays until
   2027-01-07); amount **20 EUR per month**; thresholds **25 % (5 EUR), 50 %, 100 % actual and 100 % forecasted**; e-mail
   to billing admins and users → **Finish**.
3. **E-mail failures (the only verification channel, D57).** [console.cloud.google.com/logs/query?project=bello-hub](https://console.cloud.google.com/logs/query?project=bello-hub)
   → query `resource.type="cloud_run_revision" AND jsonPayload.message=("email.failed" OR "email.budgetReached")` →
   **Run query** → **Actions** → **Create log alert** → name `E-mail not sent`, time between notifications **5 min**,
   channel `Support` → **Save**. `email.budgetReached` means the day's Resend budget (`EMAIL_DAILY_BUDGET`, 100) is
   spent and new clients cannot get a code until tomorrow.
4. **Function failures.** The same page, query `resource.type="cloud_run_revision" AND jsonPayload.message=("call.failed"
   OR "push.failed" OR "ics.failed")` → **Create log alert** `Function failed`, 5 min, `Support`.
5. **Error rate.** Alerting → **Create policy** → metric **Cloud Run Revision › Request count**
   (`run.googleapis.com/request_count`) → filter **response_code_class = 5xx** → rolling window **5 min**, function
   **sum**, across all services → threshold **above 10** → channel `Support`, name `Functions 5xx` → **Create policy**.
6. **Latency.** Create policy → **Cloud Run Revision › Request latencies** → filter **service_name = createbooking**
   (add `getslots`, `holdslot`, `sendemailcode` the same way) → window **10 min**, aggregator **95th percentile** →
   threshold **above 3000 ms** → `Support`, name `Booking slow`.
7. **Uptime.** Monitoring → **Uptime checks** → **Create uptime check** → protocol **HTTPS**, resource **URL**, host
   `bellohub.app`, path `/.well-known/bellohub-build.txt`, frequency **5 min** → response must be **2xx** → create the
   alert with channel `Support` → **Create**.
8. Already set in code: `maxInstances: 20` on every function (`setGlobalOptions`), so a traffic spike cannot run up the
   bill without limit. **Expected:** tell Claude Code when 1 to 7 are done; it writes the date here.

#### Push on a TestFlight build (👤 5 min, the first TestFlight build)
1. Install the TestFlight build on your iPhone (delete the Debug build first: a Debug build registers a sandbox token,
   TestFlight a production one; the same APNs key serves both).
2. Open it, sign in with Apple, allow notifications when asked (or Settings → Bello Hub → Notifications on).
3. In the [Firestore console](https://console.firebase.google.com/project/bello-hub/firestore) open
   `devices/<your uid>/tokens`: a document updated a minute ago is this iPhone (do not copy the token).
4. Lock the iPhone. From a computer, book a visit on your page `https://bellohub.app/<your address>`.
5. **Expected:** within a minute a lock-screen alert with the event only ("New booking"), no client name (docs/06 section 8). Tapping
   it opens the request.
6. If nothing arrives: Logs (query `jsonPayload.message=("push.sent" OR "push.failed" OR "push.skipped")`).
   `push.skipped` = notifications off in the app's settings; `push.sent` with `failed` above 0 = the token was refused
   (an old Debug token: open the TestFlight app once more so it registers again); `push.failed` = Firebase Messaging
   refused the send (check Project settings → Cloud Messaging → Apple app configuration shows the key for production).
   Tell Claude Code what you saw.

#### Test data before launch (a plan, NOT done: it needs your yes)
`bello-hub` holds the data of the test months (your professional accounts, test bookings, test clients' e-mails). Before
launch it goes, reversible first, and only on your word. Nothing here has been run.
1. **What goes.** Firebase Auth: every test user (Authentication → Users); you list any account to keep (for example
   your own professional account, if you want to keep its address and page). Firestore, for each removed account
   (`ownerUid` / document id = its uid): `accounts/{uid}`, `devices/{uid}/tokens`, `registrations`,
   `slugs` and `publicProfiles` of its address, `intakeForms`, `businessLocations`, `availability`, `calendarLocks`,
   `bookings`, `rescheduleRequests`, `waitlist`, `contacts`, `portal`, `inbox/{uid}/items`, `bookingAttempts`,
   `lapsedLinks`, `audit`; plus the short-lived collections that are not per account (`holds`, `emailCodes`,
   `emailProofs`, `trustedDevices`, `idempotency`, `rate`; most expire on their own by TTL) and `emulatorOutbox` (should
   be empty in the cloud). Storage: `inbox/{uid}/` of each removed account. Not touched: rules, indexes, functions,
   Hosting, secrets, the Resend domain.
2. **Export first (reversible).** (a) PITR already keeps every version of the last 7 days: note the UTC minute before
   step 3 starts. (b) Firestore managed export: Firestore → **Import/Export** → **Export** → entire database → a new
   bucket `bello-hub-test-export` in an **EU** location with a lifecycle rule "Delete after 30 days". (c) Auth:
   `firebase auth:export <private folder outside the repo>/auth-users.json --project bello-hub` (it holds e-mail
   addresses; never in the repository, deleted after 30 days).
3. **Remove, preferred path.** For every test account whose iPhone is at hand: sign in, More → Account → **Delete
   account**. That runs the real `deleteAccount` cascade (server data, Storage, the Apple token, the Auth user) and
   tests it. For the rest, Claude Code writes a one-off script that calls the same deletion use case per uid with a
   `--dry-run` that only prints the counts; it runs for real only after you have read the dry run and said yes.
   `firebase firestore:delete` by hand is the last resort, collection by collection, never on `(default)` as a whole.
4. **Verify.** Authentication → Users shows only the kept accounts; the Firestore console shows no document with a removed
   uid in the collections of step 1; Storage `inbox/` has no folder of a removed uid; `firebase firestore:databases:get`
   still shows PITR and delete protection on; a fresh professional account publishes a page and a booking goes end to
   end with the code e-mail and the push. A line in `docs/PROGRESS.md` with the date, the counts and the PITR minute.
5. **After.** Delete the export bucket and the `auth-users.json` after 30 days. From launch on, tests run on the emulators
   (`scripts/test-firebase.sh`), never on bello-hub (D106).

### H5 · App Check
Enforcement stays **off** (D43; the web page sends no App Check token by design). Checked 2026-11-25: the App Check API is
not even enabled in `bello-hub`. 🤖 Post-v1, Claude Code can wire App Attest in the app, register the iOS provider and,
for the web, a reCAPTCHA Enterprise key; turning enforcement on stays a decision of yours, after the web functions are
exempted.

### H6 · Domain
✅ **Done (checked 2026-11-25).** `bellohub.app` is registered with DNS on Cloudflare (`dora`/`quentin.ns.cloudflare.com`);
the Firebase Hosting custom domain is `HOST_ACTIVE`, ownership active, certificate active; `https://bellohub.app` serves
the booking app with HSTS (`max-age=63072000; includeSubDomains; preload`); `BELLO_WEB_BASE_URL = https://bellohub.app` in
`Config/App.xcconfig` and `WEB_BASE_URL` in `firebase/functions/.env.bello-hub` (commit `ad6ba26`, 2026-10-11); the
apple-app-site-association file is served.
Left, all 🤖: `www.bellohub.app` does not resolve (a redirect needs the Cloudflare token of item 5); HSTS preload list
submission at hstspreload.org (on your word); universal links in the app (H1). The App Store texts point at
`https://bellohub.app/legal/terms` and `/legal/privacy`, which the site does not have (see "Claude Code's list").

### H7 · Email provider
✅ **Done for dev (checked 2026-11-25).** Resend domain `mail.bellohub.app`: DKIM `resend._domainkey.mail.bellohub.app`
published, SPF and return path on `send.mail.bellohub.app`, DMARC `v=DMARC1; p=none;` on `bellohub.app`; secret
`EMAIL_API_KEY` exists (version 2, 2026-10-11); `EMAIL_FROM = Bello Hub <agenda@mail.bellohub.app>` in
`firebase/functions/.env.bello-hub` (commit `2b47bb8`). Real e-mails went out: commit `dc5ffdb` (2026-10-11) changed the
format after Outlook scored a code e-mail SCL 5 while SPF, DKIM and DMARC passed. Resend's free plan allows 100 e-mails a
day and 3,000 a month (the reminder the day before, D62, counts too); above that about US$20 a month. The owner keeps
the free plan until there are paying customers (D77); monitoring watches the daily send count.
> **Critical for production (D57):** the e-mail code is the only client verification and e-mail the only automatic channel.

Left:
- 👤 Accept Resend's DPA and note the region of the domain (item 12). ❓ Neither is visible from outside.
- 👤 One inbox check from a Gmail and an Outlook address (item 12). Most "I didn't get the code" cases are the spam folder.
- 🤖 With the Cloudflare token: DMARC reports (`rua=mailto:…`) and, once reports are clean, `p=quarantine`; a
  `Reply-To` on bellohub.app through Cloudflare Email Routing. Until then `EMAIL_REPLY_TO = appolium.labs@gmail.com` in
  `firebase/functions/.env.bello-hub` (D64; in effect at the next functions deploy).

### H8 · In-app browser tests
👤 On real phones, open a booking link **inside** WhatsApp, Instagram and Facebook on iOS and Android and walk through
booking, management, health form and check-in; once in Arabic (right-to-left) and once with an Arabic-Indic digit keyboard.
Record failures in `docs/PROGRESS.md` (Claude Code fixes them).

Checklist (`docs/agent-notes/s9-web.md`, `web.md` section 8): the page renders in the right language; a booking runs to the
confirmation with the e-mail code; the `.ics` and Google links work or the "open in browser" note appears; the personal
link copies; the check-in photo can be taken and chosen (camera and library) and previews; sheets open, trap focus and
close with the back gesture; no horizontal scroll at 320 px; Arabic mirrors; largest text sizes; Low Power Mode; private
mode (storage blocked) still books; WhatsApp links open the app; whether Safari's console prints the WebKit `<select>` CSP
line on the "you" step (cosmetic if so); a waiting-list offer link sent from the app opens on her details with the kept
time; after she goes online, the health form on the page shows her own questions in her language.

Client messages and location (2026-10-11): from "Message <client>" on a visit booked through the page, the WhatsApp message
carries a full `https://bellohub.app/m/…` link on its own line that WhatsApp underlines; tapped inside WhatsApp and inside
Instagram's chat it opens on "Change or cancel"; the confirmation, approval and change e-mails show the link and the "Change
or cancel" button as links (also in Outlook, Gmail and Apple Mail; Outlook disables links of mail in Junk); with an address
saved, "Open in Apple Maps" opens Maps on an iPhone and "Open in Google Maps" the app or page on Android; the calendar file
shows the address as the event location.

### H9 · Google Calendar (optional)
Create an OAuth client in Google Cloud for the app and complete Google's verification; until then the Integrations row says
"Coming soon". Not required for v1.

### H10 · Reading the languages
> **D41 (2026-10-08): not planned.** Kept for the day someone wants to read a language; nothing waits for it.

If it ever happens: `docs/review/<id>.md` lists the screens and strings; `scripts/export-strings.sh <id>` makes the
spreadsheets; the reader edits only the spreadsheet; `scripts/import-strings.sh <id> build/strings-<id>.csv --reviewed` and
`python3 scripts/merge-strings.py` bring it back (round trip in `docs/review/README.md`). Screenshots for a reader:
`TEST_RUNNER_SCREENSHOT_LOCALES=<id> TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots/s11 ONLY_TESTING=BelloHubUITests/LocalizationScreenshotUITests scripts/test.sh full`.

### H11 · Legal review
> **D40 (2026-10-08): after sales appear.** Claude Code writes the texts for every market (`legal/`); not a gate.

When it happens: start with `legal/EUROPE.md` (one GDPR core, Part A, plus a national annex per country) and Brazil (LGPD:
terms and DPA, privacy policy, client notice, data requests, retention per profession, transfer wording, the "sealed in
your browser" claims). Saudi Arabia and the UAE need a written opinion on health-data residency
(`healthDataResidency: blocking-until-reviewed`). Return the final texts; Claude Code replaces the drafts, bumps
`textVersion` and updates `legal/STATUS.md`.

### H12 · Fonts
✅ **Done.** `BelloHub/DesignSystem/Fonts/` has Fraunces and DM Sans (`.ttf` with their OFL licences) and
`web/public/fonts/` the two `.woff2` files (checked 2026-11-25).

### H13 · WhatsApp Business (post-v1, needs a company)
v1 stays manual: the professional opens a `wa.me` link with the prepared text and taps send; clients reach her through her
"WhatsApp for clients" number (D62). Meta requires a registered business, so nothing here is possible yet.
State of the code: `WhatsAppCloudProvider` (`firebase/functions/src/messaging/`) is built and tested with mocks but **not
wired**: `createDeps.ts` always builds `DisabledWhatsAppProvider` (no `WHATSAPP_ACCESS_TOKEN` secret exists, checked
2026-11-25). When a company exists: Meta Business account and verification (👤); a WhatsApp Business app and number (👤);
templates per language (confirmation, reminder, code; utility; Claude Code writes them); the phone number id and a
permanent token as a secret; Claude Code wires the provider; then Remote Config `whatsAppAutomation = true`. Per-message
costs differ by country.

### H14 · App Store Connect
👤 Three things only you can do: the agreements (H16), the **app record** (item 2 of the list; Apple's API cannot create
apps) and the **API key** (item 3). 👤 or Claude Code in your browser: the **App Privacy** answers (item 8; no API).
🤖 With the API key, Claude Code does:
- the subscription group "Bello Hub Pro" with `com.bellohub.pro.monthly` and `com.bellohub.pro.yearly` (the ids in
  `Config/App.xcconfig` and `Config/BelloHub.storekit`), **no free trial, no introductory offer** (D33, D42), prices EUR 14.99
  / 149.99 in the euro storefronts, USD 14.99 / 149.99 in the US, BRL 39.90 / 399.90 in Brazil, Apple's equalized price
  elsewhere; their localized names and review screenshot;
- **Billing Grace Period** on (16 days; the app keeps the plan during it, D59);
- metadata and keywords per language from `docs/store/`, privacy policy URL, support URL, the Terms of Use (Apple's
  standard EULA or Claude Code's `legal/terms-dpa` page), age rating, export compliance (`ITSAppUsesNonExemptEncryption = NO`
  is set);
- the **App Review notes**: "Bello Hub lets you register 10 clients for free. To see the paywall, add an 11th client in
  Clients → +, or open More → Plan. Buy with a sandbox account; Restore purchases is on the same screen. Existing clients
  stay editable without a plan.";
- screenshots per language (from `LocalizationScreenshotUITests`);
- archive, upload, the internal TestFlight group with you and Mateus, and later the external group.
Since D59 the plan is verified on the iPhone: no Apple root certificates, no App Store Server Notifications URL and no
`APPLE_APP_ID` / `APPLE_ENVIRONMENT` are needed. ✅ The app record exists (Apple ID 6820558484, primary language English
(U.S.), SKU com.bellohub; items 2 and 3); the Pro plans, prices, grace period, categories, content rights and age rating
were created with the API key (`docs/store/README.md`).
**Expected:** product ids match `Config/App.xcconfig`; `PrivacyInfo.xcprivacy` matches the App Privacy answers.

### H15 · Open markets
> **D40: open every market possible, formalize later.** Apple still requires a real privacy policy URL, the App Privacy
> answers (H14) and, for the EU, the trader declaration (H16).

👤 App Store Connect → the app → *Pricing and Availability*. Claude Code can set the list through the API on your word, but
opening a market is your call. Waves: `16-MARKETS.md` §2; update the "Market readiness" table in `PROGRESS.md`.

### H16 · Agreements, individual-account duties and release Xcode
1. 👤 **Agreements and tax:** accept the Paid Apps agreement and fill in bank and tax information (item 1). Needed before any
   subscription can be bought, sandbox included. (Apple's payout is the only money in the system, D4.)
2. 👤 **EU trader status:** a seller of subscriptions to EU customers is a "trader" under the Digital Services Act and must
   publish contact details (item 7). Before any EU storefront.
3. 👤 **Seller name:** an Individual account lists *Iago Xavier de Lima*. An Organization account (D-U-N-S, legal entity) can
   come later and the app be transferred; decide before real revenue.
4. ✅ **Release Xcode:** `xcodebuild -version` gives Xcode 27.2, build 27B52, at `/Applications/Xcode.app` (a release build
   number; checked 2026-11-25).

### H17 · GitHub CLI and push access
✅ **Done (checked 2026-11-25).** `gh auth status` shows two logged-in accounts (`iagobotton` active, `mfmansueli`);
`gh api repos/mfmansueli/BelloHub` gives `push: true`; `git ls-remote origin` works over SSH.

### H17-operator · Who runs Bello Hub (legal texts)
✅ **Done (2026-11-25).** `Config/Legal/operator.json` = *Appolium Labs (Iago Xavier de Lima)*, `appolium.labs@gmail.com`,
`Italia` (owner: the same as Cue Studio; since 2026-11-27 the full postal address `Via Venasca 25, 10139 Torino (TO),
Italia`, D105, which the German and Austrian Impressum needs). The web build fills `{{OPERATOR_*}}` from it and `npm run build` now runs with
`BELLO_STRICT_LEGAL=1`, so a missing value fails the build. The app fills its terms and privacy policy from
`LegalOperator`, which `scripts/check-legal-status.py` (run before every `scripts/test.sh`) keeps equal to the JSON, with `{{WEB_BASE_URL}}` from the build and
`{{EFFECTIVE_DATE}}` by the web's rule; `LegalTextValuesTests` fills every bundled notice and finds nothing pending.
`scripts/check-legal-status.py` passes. The operator is in Italy, so no EU representative is needed; a UK one may be
(`legal/STATUS.md`).

### H18 · Breach plan
👤 Read `docs/BREACH-PLAN.md` once together. Decide who is on call, where the private incident log lives (not in the
repository), and keep a short e-mail for professionals ready (facts, data affected, what we did, what she can do).

### H19 · Release-candidate checks on a real iPhone
👤 The simulator cannot measure these; run them on a TestFlight or Release build (iPhone 12-class or newer, iOS 26+):
1. **VoiceOver pass**: `docs/agent-notes/accessibility-audit.md` section 3, in `en` then `pt-BR`, also with Increase
   Contrast, Reduce Motion and the largest text size. Note any stop that reads an identifier, a raw date or nothing.
2. **Performance** (`docs/13-TESTING-QUALITY.md` section 6): Instruments > Animation Hitches while scrolling the Clients list
   with 2,000 clients (`-uiTesting -uiPerfClients 2000` on a Debug build), the week view with about 80 visits, 200 photos
   (memory under 250 MB); cold start on a Release build (budget 1.5 s); a 12 MP photo save (budget 800 ms).
3. **Apple Calendar** (More > Integrations): switch on, allow full access; a "Bello Hub" calendar appears with the week's
   visits titled "Bello Hub appointment"; names on the lock screen (Privacy) make them "Client · Service"; cancel a visit
   and its event goes; switch off and the calendar is gone.
4. Face ID unlock and the lock grace period, the camera in the treatment flow (photos never in the camera roll, the framing
   reference lines up), contacts import and a CSV from Excel and Numbers, a push for a booking made on the web page,
   changing time zone, a sandbox purchase and Restore purchases.
**Expected:** findings in `docs/PROGRESS.md` (Claude Code fixes them).

### H23 · Accessibility device pass
👤 Before external TestFlight, on a TestFlight or Release build (iPhone 12-class or newer, iOS 26+). The automated audits
cannot turn the rotor, drive Switch Control or feel a glove, so these steps back the Accessibility Nutrition Labels
(docs/store/README.md, D93) and the statement page (`bellohub.app/accessibility`, D95). The tasks T1 to T12 and C1 to C5
are listed in docs/plans/accessibility-excellence.md section 2.0.
1. **VoiceOver:** the rotor order of `docs/agent-notes/accessibility-audit.md` section 3 plus the new rotors (Appointments,
   Free hours, Waiting for you, Allergies, Cancels often, History) in `en` and `pt-BR`.
2. **Voice Control** with "Show names" and "Show numbers" on T3, T4, T5, T9, in `en` and `pt-BR`.
3. **Switch Control** (item and point scanning) on T4 and T9; an Undo toast is still there when the scan reaches it.
4. **Full Keyboard Access** with a Bluetooth keyboard on T3, T4, T7.
5. **AssistiveTouch with Dwell** on T4 (Eye Tracking if the iPhone has it).
6. **Bold Text, Show Borders, Smart Invert, Grayscale, Reduce Transparency, Prefer Cross-Fade:** one look at Home,
   Calendar week, a client and the treatment flow with each.
7. **Assistive Access** with the full-screen key (D87): T3, T4, T8 fit and work.
8. **Accessibility Reader and Speak Screen** on Legal, a record and Help; **Guided Access** on the before/after view.
9. **Nitrile gloves:** T4, T5 and the treatment flow with a photo; each result is felt.
10. **Booking e-mails** in Apple Mail (light and dark) with VoiceOver and in the Gmail app in dark mode.
11. **The booking page** on iPhone Safari with VoiceOver and with Zoom at 200 %; also `/help`, `/accessibility` and
    `/terms`. A braille display and Windows (NVDA, contrast themes) only if one is at hand; the automated checks cover
    them otherwise.
12. **Accessibility feedback:** More > Help and support > Accessibility feedback opens Mail with the device and the
    settings in use; send one to the support inbox and check it arrives.
13. **The lock and the app switcher (SEC-2, docs/06 section 4.4):** open a client's record, then New client with the
    name field focused and the keyboard up; swipe to the app switcher: the card shows the Bello Hub mark only (no
    sheet, no keyboard, no suggestion bar). Set Lock after to Immediately, leave and come back: Locked covers the sheet;
    with VoiceOver on, swipe through the Locked screen (nothing of the sheet is read) and with a Bluetooth keyboard press
    Tab, Return and Escape (nothing under it moves); unlock with Face ID and with the passcode (the passcode screen
    shows above the mark): the sheet is back with its text. Then lock, leave from the Locked screen and come back: the
    app opens fresh, without the sheet.
**Expected:** findings in `docs/PROGRESS.md` or told to Claude Code, which fixes them, updates the statement's known
limits (a new version under `legal/accessibility-statement/`) and marks each label's evidence; then the labels are
declared through the App Store Connect API on the owner's yes (OW-05).

### H20 · Phone sign-in
✅ **Decided:** v1 is Apple only (no SMS until a company exists, D57). The app shows "Continue with phone" only where the
provider can send codes (the development provider), so nothing changes in the app.
✅ **Phone provider off:** the owner turned it off in the Firebase console on 2026-11-25 (item 11), so no paid SMS can be
abused.

### H21 · Automated WhatsApp and SMS (post-v1, needs a company)
Meta onboarding requires a **registered business**. Options, cheapest first: (1) **reverse verification**: the page shows
a short code and a button that opens WhatsApp to the Bello Hub number with it prefilled; the Cloud API webhook takes the
sender's number as verified (client-initiated, no template approval expected; needs the Meta account, a number and a
webhook, code by Claude Code); (2) a **WhatsApp authentication template** (per-message fee, approval per language, wiring
as in H13); (3) **SMS** (Firebase phone verification or a vendor behind a protocol; per-message fee, SMS-pumping risk, so
a country allow-list and a budget alert are mandatory). Until then e-mail is the only channel.

### H22 · Sign in with Apple key
✅ **Done 2026-11-25 (item 6):** key `A4PZ46U4AZ`; the private key is in Secret Manager `APPLE_SIGNIN_PRIVATE_KEY` of
`bello-hub`, `APPLE_SIGNIN_KEY_ID` is set in `firebase/functions/.env.bello-hub` (checked 2026-11-26: not empty) and the
functions were redeployed, so deleting an account revokes the Apple token (D44). The live revoke is a device check
(wave 5 DV-02). D106: this is the production project, so nothing more is needed (secret checked by name 2026-11-27).

---

## Claude Code's list (no task for you, or only the input named above)

- ✅ **Store URLs (wave 5 AX-S, D96):** `/terms` (from `legal/terms-dpa`), `/help` (the support URL) and `/accessibility`
  (the statement, D95) are pages; the store drafts link `/terms` and `/privacy`, and the old `/legal/terms` and
  `/legal/privacy` addresses keep working. Live after the next hosting deploy to dev.
- ✅ **Headings on the live privacy page:** `web/scripts/build-legal.ts` renders `##` lines as section headings since
  w3-legal (cbe3c5a8), and the app's `LegalTextRenderer` does the same.
- **Universal links** entitlement `applinks:bellohub.app` (H1), if you want links to open the app.
- **Stale markers:** `firebase/functions/src/app/createDeps.ts` still says `TODO(HUMAN-H14)` for root certificates (gone since
  D59), `TODO(HUMAN-H17)` for the Apple key (it is H22, done) and `TODO(HUMAN-H7)` (done for dev): wave 5 SV-04.
  `docs/store/README.md` and the "Before the first real client" block of `docs/PROGRESS.md` were brought up to date
  in wave 5 (DC-03).
- With the **API key** (H14): every App Store Connect step except the agreements, the trader declaration and App Privacy.
- With the **Cloudflare token** (item 5): a bellohub.app mailbox for support and `Reply-To` (D64), DMARC reports, `www`
  redirect.
- With your **yes**: the test-data removal before launch (H4), a daily Firestore backup schedule if you want one (H4),
  HSTS preload submission (H6). PITR and delete protection: ✅ on since 2026-11-27 (H4). (Phone provider: off, H20.)
- Legal texts in every language stay Claude Code's (D41); screenshots come from the UI-test screenshot plan.

---

## History

- **2026-10-08 · S0:** H1 verified with `xcodebuild -allowProvisioningUpdates`; only one Firebase project existed, later
  declared dev (D43); the owner linked Blaze, created the Storage bucket, enabled Auth Phone with an allow-list, created a
  budget alert and uploaded the APNs key.
- **2026-10-09 to 10-11:** Sign in with Apple through Firebase on the owner's iPhone; secrets created; `bellohub.app`
  connected to Hosting (`ad6ba26`); Resend domain verified and `EMAIL_FROM` set (`2b47bb8`).
- **2026-11-25:** full re-check of every task against the repository and the live services (`docs/agent-notes/flow-human.md`).
