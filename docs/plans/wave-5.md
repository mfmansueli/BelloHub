# Wave 5: launch readiness, organized (plan only)

Written 2026-11-26 on `flow/w5-plan` (from `flow-completeness` f3a3095f). Planning only: no app code changed. It
gathers every open item from `docs/flows/`, `docs/agent-notes/`, `docs/plans/`, `docs/PROGRESS.md`, the numbered docs,
`docs/store/`, `legal/` and the code, and orders them in rounds of at most five agents (owner rule). The toast plan
(`docs/plans/toasts.md`, D76) and the two accessibility plans (`accessibility-parity.md`, `accessibility-excellence.md`)
stay the detailed specs of their slices; this file says when each runs and what runs beside it. Wave 6 (AI, D69,
docs/12 §9) is out of scope; the only wave-6 item here is hiding what does nothing (LP-03).

## 1. Goal and exit criteria

Wave 5 makes the build that goes to App Review: every journey the maps found broken is finished, every action answers
her (toasts), every common task works with every assistive setting, the backend and the store are the production ones,
and the texts (app, web, legal, store) say only what this build does. **Submit when all of these are true:**
(1) no open P0 or P1 row, and every other open row is either fixed or moved to "after launch" with a D-row;
(2) toasts T1-T7 and accessibility slices D, A, W, S, M, V, F1, F2 merged, with their copy through bellohub-copywriter
and bellohub-translator, `check-strings --final` green; (3) `scripts/test.sh full` and `scripts/check-warnings.sh`
green with zero warnings on the release candidate; (4) the Release build talks to the production Firebase project
(or the owner's "promote bello-hub"), with PITR, delete protection, budget alert, APNs key and monitoring, deployed in
the order functions → hosting → indexes; (5) iCloud sync either shipped and checked on two iPhones, or explicitly out of
v1 with every text saying records stay on the iPhone and its backup; (6) the owner's device passes (H19, H23, H3, H8)
done and their findings fixed; (7) App Store Connect complete: metadata and screenshots in every storefront language
by bellohub-marketing-writer, App Privacy answers that match the code and `PrivacyInfo.xcprivacy`, subscriptions with
review screenshots, review notes with a demo path, age rating, export compliance, Nutrition Labels backed by tests,
working privacy, terms and support URLs; (8) at least one week of external TestFlight with real professionals with no
open crash or data-loss report.

## 2. Inventory

73 rows; rows group duplicates and items that one slice does together (for example CP-01 is 23 strings and a
check). Types: code, copy, test, device check, owner, legal, store, docs, ops, security. Sizes: S up to a day of one
agent, M two to four days, L more. Rounds are defined in section 3.

| Id | Item | Source | Type | Size | Depends on | Round |
|---|---|---|---|---|---|---|
| CL-01 | Wave-4 close: `smoke` on the merged head (f3a3095f or later), install on "Mansuelli iPhone 15 Pro", PROGRESS RESUME HERE updated | docs/PROGRESS.md RESUME HERE (07:32: "still open before the wave-4 close", then D72, D74 and w4-calfix merged with no smoke or install recorded) | test / device check | S | — | R0 |
| CL-02 | Shared contracts committed before any agent starts: the new launch-hook names in `SupportFiles/LaunchOptions.swift` (`-uiToastHold`, `-uiBoldText`, `-uiButtonShapes`, `-uiCrossFade`, `-uiDimFlashing`, `-uiDifferentiateWithoutColor`), and the request and response of the visit-close owner call in `firebase/functions/src/contracts` plus its Swift wire type (`scripts/sync-server-contract.sh`) | this plan §3; toasts.md §1.18; accessibility-excellence.md §4 | code | S | — | R0 · ✅ e1130606, 90700b7d (w5-contracts: `closeBookingByOwner` { bookingId, outcome: completed \| noShow \| reopened } → { status }, a stub answering TRY_AGAIN until SV-01; `BookingClose`; the six hook names; docs/agent-notes/w5-contracts.md) |
| DC-01 | Close stale id rows: JOURNEY-15, 16, 17, 18, 20 ("open" after 790a6c7c, bedcbe20, 56d8ef01, 639ac430 + 164cb8fd, 0f8ca06e), HOME-08 ("tests not run yet", 48927d12), WEB-01, WEB-15, WEB-20 (d663bde4), CLI-25 ("copywriter review pending") | docs/flows/backlog.md, journeys.md J11, client-web.md:205,343,348, clients.md CLI-25 | docs | S | — | R0; done c9fce6f8 (w5-doc) |
| DC-02 | About 150 element rows of the area maps still 🟡 / ⛔ / ❓ / 💡 although their id row is fixed, and the J2 to J11 summaries of journeys.md; re-mark each with its fixing commit | docs/flows/clients.md, daily-work.md, business-settings.md, client-web.md, entry-and-account.md, home-and-alerts.md, journeys.md (list in this sweep's working notes) | docs | M | — | R0; done 3dd7812d (w5-doc; about 190 lines; id rows that claimed too much now say partly) |
| DC-03 | Stale plan and status docs: plan.md wave-3 rows still "next" / "running"; docs/14 H14 (app record exists), H20 (Phone provider off), H22 (key set), "Claude Code's list" `##` headings (fixed cbe3c5a8); PROGRESS "Open questions", "Before the first real client", "Current stage", market tables (pre-D65); docs/store/README TestFlight block (root certificates, syncPlan, preview address, e-mail off, Xcode 27A266a, "Brazil and Europe first") | docs/flows/plan.md wave 3; docs/14; docs/PROGRESS.md:5-80, 268; docs/store/README.md | docs | S | — | R0; done 1d3be4ee (w5-doc) |
| DC-04 | Decision table and policy docs: D43 and D59 have no row; D23 vs D62-11 (AI row); docs/06 §1, §10, §12 and the data table say "her iCloud" while CloudKit is off; BREACH-PLAN §1, §4 (iCloud, recovery words); DESIGN.md:540-550 (Suggest another time and Cancels often are built) and the toasts.md §4.4 list; web motion rule; web.md "superseded" header; flow-audit T2 mark; consent-text history in docs/14 and docs/16 | docs/02; docs/06; docs/BREACH-PLAN.md; DESIGN.md; toasts.md §4.4; web.md §9.7; flow-gate.md; d55-ios.md §3 | docs | S | — | R0; done 46f56cfe and the DC-04 follow-up (w5-doc) |
| CP-01 | Stale Swift `defaultValue`s (22 keys found, not 6, plus `preVisit.consent.signed` through a helper): exportRecord.summary.consent, newAppointment.booked.title, calendar.visit.status.cancelled, cancelAppointment.who.client, cancelAppointment.notice.professional, cancelAppointment.notice.inTime, alerts.activity.cancelled, alerts.activity.moved, alerts.overlap.message, alerts.moveRefused.message, blockTime.choice.keep.subtitle, blockTime.choice.cancel.subtitle, noShowPolicy.counts.late.title, followUpQueue.reason.unfinished, incident.saved.message, import.skipped.title, import.choose.count, import.result.subtitle, scheduling.warning.contraindication.message, treatmentFlow.booking.linked, otherWorkspace.erase.error, bookingSettings.preview.alsoBookable, plus PreVisitChecksCard.swift:140 ("ConsentRecord signed"); then a check in `scripts/check-strings` that every literal defaultValue equals the catalog en | plan.md "Copy follow-ups (end of wave 4)"; this sweep (scratch script over BelloHub/**/*.swift vs Localizable.xcstrings) | code / test | S | — | R0 · done w5-c0 3df5d844 (36 keys; check `check_default_values` in check-strings.py) |
| CP-02 | COPY_PENDING: 10 keys still wait (aiSettings.fields.detail, aiSettings.review.detail, alerts.mailbox.unopened.message, bk11.keepLink, bk6.help.spam, cl3.guestsUnavailable, cl3.offerUnavailable, help.topic.bookingLink.answer, help.topic.deleteClient.answer, ics.page) | backlog COPY-01; scripts/check-strings.py:41 | copy | S | — | R0 · done w5-c0 93e15f6d (COPY_PENDING empty; 8 Arabic drafts for the translator) |
| CP-03 | Translator: fr "Plan de soins" vs "Programme de soins"; tr and hi quick-replies glossary terms; confirm the pt feminine-client rule in check-strings covers help.topic.freeRegistrations.answer and help.topic.whereData.question; en-GB overrides exportRecord.footer and exportRecord.audience.doctorHint still "she authorises" | plan.md copy follow-ups and w4-settings Left; coordinator; flow-lang-pending.json; Config/Locale/overrides/en-GB.json:22-23 | copy | S | — | R0 · en-GB and pt done w5-c0 93e15f6d; fr plan, tr/hi quick replies, "First visit": done w5-copy1 (translator: LANG-07..10 in docs/07 §4, glossary rows "treatment plan", "quick replies", "quick answers", "save", "new (client badge)"; Arabic native pass of the w5-c0 values and of w5-sec.json) |
| CP-04 | Copy rows without an id: calendar.day.empty "Tap a free hour"; This-week tile labels are lower-case fragments; appointment.manualSync.failed.message, appointment.register.message; "Open health and consent" vs "Health and consents"; "Message" header; followUps.empty.message; "Patient tags" title with the client term; More "Forms" vs "Client forms"; booking screens ignore clientTerm; "First visit" for New in pt, es, it, fr, hi, ar; the support line and "{{OPERATOR_NAME}}, Italia" in 14 localizations | daily-work.md:26,67,141,160,208,373; tags-record-template.md, s5-booking.md, clients-ui.md open questions; flow-legal.md §3 | copy | S | — | R0 · drafts in docs/agent-notes/w5-c0.md for the copywriter; manualSync and reason.unfinished already fixed; the calendar hint line `calendar.day.freeHourHint` 🔧 w5-japp1 f89e2638 · copywriter done w5-copy1: tiles are sentence-case labels ("Visits left today", glossary "Haven't returned"), calendar.day.empty names the state only (the hint is the one tap line), Register dialog, "Open health and consents", "Quick replies" / "Message preview", follow-ups empty state, More and the screen both "Forms" (no client term, C0-3; pt-PT/es no longer say fichas), support line "For help, write to %@" (an inbox, D79), no UK representative anywhere (D81); w5-sec offline line and RT-13 camera text checked against the code; en "Suggested answers" and "Answers to common questions" (LANG-08) |
| CP-05 | Localization hygiene: PENDING_ROUTINE_B (6 files still exempt from the literal-key rule); prune unused keys (treatmentFlow.save, treatmentFlow.lock.*, clientRecord.documents.sharing.counts, incident.needsSymptom) | routine-a.md; scripts/check-localization-sources.py; client-records.md; plan.md wave 3 | code | S | — | R0 · done w5-c0 5dc83535; R0; note (w5-doc): `incident.needsSymptom` is already gone from the catalog and the Swift sources |
| SV-01 | JOURNEY-04 server: a new owner call records her close of a link visit (completed, not attended); the client page stops reading "Completed" from the clock and offers the check-in only after a visit that happened | w4-work.md Left; backlog JOURNEY-04; plan.md w4-work | code | M | CL-02 | R1 · ✅ 49a79c98 (w5-jserver: closeBookingByOwner; "Past visit" until her close; check-in only after "Completed") |
| SV-02 | JOURNEY-08 web half: the booking page learns the pause (no-show limit, booking stopped) before the e-mail code when the phone is known | backlog JOURNEY-08; w4-web.md | code | S-M | — | R1 · ✅ 4b35b4ae, 969f669d (w5-jserver: `checkBookingGate` on the trusted-device token, Bk-1 notice, e2e paused-gate.spec; a first-time browser still learns it after the code, no enumeration) |
| SV-03 | JOURNEY-07 server half: a signal when a client at the no-show limit books or tries (product call by the D66 rule; recommended yes, generic lock-screen text per D67) | w4-settings.md Left; backlog JOURNEY-07 | code / decision | S | D-row | R1 · ✅ 15208bcf (w5-jserver: `noShowLimitReached`, `bookingAttempts`, push `push.booking.attempt`; shape in docs/agent-notes/w5-jserver.md for FT-08) |
| SV-04 | Server fixes found in older notes: FCM token not removed from other uids (ENTRY-ACCOUNT-07); "Take page offline" fails with 0 services (`contracts/profile.ts` services.min(1)); public calls answer NOT_FOUND on a moved address; Delete client data cancels her future online bookings without e-mailing the client (J4 step 6); stale `TODO(HUMAN-H14/H17/H7)` in createDeps.ts:103,116,129 | flow-session.md, entry-and-account.md:17; flow-booking.md item 1; flow-web.md §8; journeys.md J4 step 6; docs/14 Claude list | code | M | — | R1 · ✅ 15208bcf (deletion e-mails), 9624cc3b (token de-dup, offline page with no service, moved address, TODOs) |
| SV-05 | Checks: TRUSTED_PROXY_HOPS (log X-Forwarded-For once on dev, 1 or 2 hops; per-IP limits depend on it); the waitlist-offer leg in e2e-local against the real functions; earlier hand-added visits registered when she goes online later (verify against D62-6) | backend-web-integration.md §3, §6.2, §6.3; flow-booking.md item 3 | test / check | S-M | — | R1 · ✅ fae50f12 (waitlist-offer leg in e2e-local, 10 passed), 87ec8a73 (X-Forwarded-For count log; TRUSTED_PROXY_HOPS read after the next dev deploy); D62-6 verified by reading: hand-added visits register on demand when a message needs the link |
| FT-01 | JOURNEY-04 app: Mark completed, close in Visits to close and no-show of a link visit send the new call through the outbound queue | w4-work.md Left | code | S | SV-01 contract | R1 · 🔧 w5-japp1 144d2660 (queue case `closeBookingByOwner`, repository call, close / no-show / undo / no-show corrected; the stub's TRY_AGAIN waits; server SV-01) |
| FT-02 | Treatment plans: Edit appointment links a visit to a plan; the client list "due" filter and the local "returns due" notification read plans; plans in Export all | w4-plans.md Left 1-3; plan.md w4-plans | code | M | — | R1 · Edit appointment 🔧 w5-japp1 ac80c307; the "due" filter (`Screens/Clients`), the notification (`Models/Notifications`) and Export all (`Managers/Export`) are J-app2's files: left for J-app2 or the coordinator (w5-japp1.md); ✅ w5-japp2: due filter and returns-due alert cd6e9e02, Export all `treatment_plans.csv` 8d064a75 |
| FT-03 | Daily-work and record bugs: back from Settings after a denied camera needs a relaunch (RT-13); patch test "not required" in the green tone; RecordMark ignores visit-day corrections; a finalized record edited into an invalid state leaves silently; a field narrowed to services that are all off is asked everywhere | daily-work.md:309; flow-copy.md "For the coordinator"; client-records.md "Known limitations" | code | M | — | R1 · 🔧 w5-japp1 daed268c (the invalid-finalized case was already WORK-10 6f019cc8) |
| FT-04 | Architecture: `Managers/Agenda/AppointmentRecordsReader` and `PreVisitReader` depend on Screens support types (CLAUDE.md golden rule); move the types to Models/ | client-records.md "Known limitations" | code | S | — | R1 · 🔧 w5-japp1 a00113e0 (16 pure types to Models/Agenda, Health, Record) |
| FT-05 | JOURNEY-08 app: the message sheet for a paused or stopped client says she cannot book online and offers Start the count again or a text without the link | backlog JOURNEY-08 | code | S | — | R1; ✅ w5-japp2 d1c43ae1 |
| FT-06 | JOURNEY-14 rest: the check-in reminder opens Incident detail, not the profile (NotificationRoute.swift:103); open follow-ups listed in To reach out | w4-clients.md Left; backlog JOURNEY-14 | code | S-M | — | R1; ✅ w5-japp2 cd6e9e02 |
| FT-07 | JOURNEY-19 rest: "from → to" on the activity card; a moved-then-confirmed booking reads confirmed in the right order | w4-work.md Left; backlog JOURNEY-19 | code | S | SV old start if missing | R1; ✅ w5-japp2 9e7adc06 (the old start is the one the iPhone last read; the server keeps none) |
| FT-08 | JOURNEY-07 app: an Alerts item when a client at the no-show limit books, with Message and Start the count again | w4-settings.md Left | code | S | SV-03 | R1; ✅ w5-japp2 9e7adc06 (reads SV-03 as w5-jserver wrote it) |
| FT-09 | Settings leftovers: SET-14 waitlist count on service delete; SET-06 UI test for the closing-hours review (and breaks checked) | w4-settings.md Left; business-settings.md SET-14 | code / test | S | — | R1; ✅ w5-japp2 f4e29450 |
| FT-10 | CLI-01 rest (row marked ✅ by 704c7a01 but the code does not back it): the check-in (feeling, note, photo, time) never reaches the vault; Log a reaction is not prefilled (AlertsContentView.swift:153 passes ids only); Mark as handled deletes the item and photo with no warning; acknowledgeMailboxItem.ts:9 comment is false | journeys.md J10 steps 12, 15, 16; clients.md CLI-01 | code | M | — | R1; ✅ w5-japp2 8d71c4e1 |
| FT-11 | Small hand-offs: FollowUps "requests" row opens a single request itself; unmatched form "Dismiss" deletes it without asking; a missing or merged profile offers Back to clients or the kept profile; the queue "Check in" button preselects the Aftercare message | w4-home.md Left; clients.md:65,150,291; daily-work.md:362 | code | S | — | R1; note (w5-doc): the unmatched-form Dismiss already asks first (b509ce8f, `MailboxFormCards.swift` confirmation dialog), so that part is done; ✅ w5-japp2 cd6e9e02 (requests line, Check in, missing profile Go back); left: the kept profile after a merge (no merge record) |
| SC-01 | Security review since security-review.md (S12): every callable added in waves 2-4 (owner calls, data requests, check-in, waitlist offers, deletion preview), rules, the rate-limit table against launch traffic (limits.ts, maxInstances 20) while App Check is off; findings become backlog rows | security-review.md; firebase/functions/src/config/limits.ts; docs/14 H5 | security | M | — | R1 · ✅ review done (w5-sec): SEC-01..36 in docs/flows/backlog.md, no P0, six P1 for the coordinator (SEC-01..06); fixed here SEC-12 f604473c (no direct read of publicProfiles); w5-jserver fixed SEC-01 b731a9fb, SEC-02 39331248, SEC-06 0e00bafe and the server half of SEC-05 / D82 0a763cbe |
| SC-02 | Dependency audit: Firebase iOS SDK version and its privacy manifest and signature, SPM pins, `npm audit` for functions and web (web has no audit step; hosting predeploy runs `--no-audit`), one run on Node 22 (engines) | firebase/functions/package.json:24; web/package.json; firebase/firebase.json; backend.md §6.8 | security / test | S | — | R1 · ✅ w5-sec: functions 0 vulnerabilities, web 7 moderate dev-only, vitest 4.1.12 patch 398c3a0c; firebase-ios-sdk 13.0.1 manifests checked; typescript-eslint minor, SDK 13.2.0 and the Node 22 run left (SEC-34..36) |
| SC-03 | Inbox key rotation: no button to rotate a compromised inbox key (only the call and the model exist) | docs/BREACH-PLAN.md §4; docs/06 §4 | code | S-M | — | R1 · ✅ e53ae9dd (w5-sec: Privacy > Advanced > Replace form key; generation kept next to the seed; later served generation adopted) |
| LP-01 | Per-configuration backend: Release reads its own Firebase values (GoogleService-Info per configuration, `BELLO_FUNCTIONS_BASE_URL` and `BELLO_FIREBASE_PROJECT_ID` per configuration in Config/*.xcconfig, `ServerConfig` fallback and its test); Release stays on dev until the prod id exists | code sweep: GoogleService-Info.plist:14,16; Config/App.xcconfig:27,30; ServerConfig.swift:28-36; ServerConfigTests.swift:43 | code | S-M | — | R1 · ✅ 9c84d620 (w5-l0: per-configuration `BELLO_FIREBASE_PROJECT_ID` / `BELLO_FIREBASE_OPTIONS_FILE` / functions URL, placeholder `PRODUCTION_PROJECT_NOT_SET` refused by `scripts/check-backend-config.sh` and `ServerConfigTests`; `GoogleService-Info-Dev.plist`; Release still on bello-hub, D78) |
| LP-02 | Backend prod templates: `.firebaserc` prod alias, `.env.<prod>` (EMAIL_REPLY_TO, ENFORCE_APP_CHECK), prod-rules test pins, CORS site-id rule (`bellohub` / `bello-hub` prefix) written down; deploy scripts with the order functions → hosting → indexes, a git tag per prod deploy, and a rollback runbook (hosting rollback, redeploy the previous tag, contract compatibility with older app builds) | firebase/.firebaserc; prod-rules.test.ts:58-61; callable.ts:16; scripts/deploy-hosting-dev.sh; verify-fallback.md §4 | code / docs | M | — | R1 · ✅ 3342f4af (w5-l0: `prod` alias placeholder `demo-production-project-not-set`, `functions/.env.prod`, prod-rules pins, `scripts/deploy-firebase.sh`, rollback runbook in firebase/README.md) |
| LP-03 | Hide what does nothing before App Review (guideline 2.1): Integrations Google Calendar "Coming soon", Import "Other booking apps, Coming soon", More → AI settings ("Not available yet"); drop `NSMicrophoneUsageDescription` until voice ships (D-row by the D66 rule) | code sweep (MoreView.swift:98-103, AISettingsContentView.swift:72,88, IntegrationsSummary.swift:18, ImportSourceRow.swift:9, Config/App.xcconfig:47); DESIGN.md:461 | code | S | D-row | R1 · ✅ 69271df9 (w5-l0: D83; Google Calendar, Other booking apps and the AI settings row hidden, microphone string and code removed) |
| LP-04 | Crash and hang visibility without a third-party SDK: MetricKit payloads kept on the iPhone, "Send diagnostics" through the share sheet, no client data; docs/04 §8 and docs/06:158 already promise "MetricKit only" but nothing is built | docs/04-ARCHITECTURE.md:162; docs/06:158; docs/store/app-privacy.md:50 | code | M | — | R1 · ✅ a41bae41 (w5-l0: `Managers/Diagnostics`, Help > Send problem reports; no opt-in switch: the share sheet is the consent) |
| LP-05 | Storage lifecycle on the dev bucket (`firebase/storage-lifecycle.json`, inbox/ after 31 days; docs/14 says no input needed) | docs/14 H4 | ops | S | — | R1 · 🟡 w5-l0: `scripts/deploy-firebase.sh dev lifecycle` ready (gcloud, not installed here) or the Cloud Console rule; applying it is a cloud change left to the coordinator at the end of R1 (this slice never deploys) |
| LP-06 | Universal links (`applinks:bellohub.app`), only if links should open the app for her (optional) | docs/14 H1 | code | S | owner word | R1 (optional) · decided not in v1 (w5-l0 notes): her links are her clients' pages; opening them in the app would stop her previewing her own page, and the app has no screen for them |
| TS-01 | Toast T1: contract and component (kinds, service, timing, pill, palette, host, `-uiToastHold`, catalog) plus, from the excellence plan, the `FeedbackKind` haptic table and the assistive-technology lifetime rule | toasts.md §5 T1; accessibility-excellence.md §5 slice T; D76 | code | M | CL-02 | R2 · 🔧 w5-toast1 cb8edbf2 (Models/Feedback, `ToastService` with host stack, `showOnReturn`, results, work, `clear()` on background / stage change, Switch Control keeps an actionable toast, VoiceOver 12 s and paused on focus; `ToastPill`, `ToastPalette`, `ToastMotion`, `ToastHost`, catalog Toasts section with live chips; not wired into features; decisions in docs/agent-notes/w5-toast1.md) |
| AX-D | Accessibility D, DesignSystem settings: Differentiate Without Color (P3), icons that scale and the font-size lint rule (P5), Large Content Viewer (P7), Smart Invert (P11), Bold Text with the custom fonts (D34), Button Shapes, Prefer Cross-Fade, Dim Flashing Lights, dot pulse budget, enhanced Increase Contrast tokens (web too), APCA report, colour-vision test, `SpokenLabel`, Assistive Access full-screen key | accessibility-excellence.md §5 round 1 D; parity 3, 5, 7, 11; docs/02 D34 | code | M-L | CL-02 | R2; ✅ w5-axd 7d077495, 2dba6250, 4d878957, 4062da49, fafb06b3, b73b623f (notes docs/agent-notes/w5-axd.md; Assistive Access key in Config/App-Info.plist, not App.xcconfig, so no overlap with L0; device pass for Bold Text, Smart Invert and Assistive Access stays H23) |
| AX-A | Accessibility A, test infrastructure: full Xcode audit `.all` minus contrast (P2), `assertReach`, deeper large text (P9), label sweep, header check, `CommonTasksAccessibilityUITests`, `scripts/check-accessibility.sh`; the audits never run in pt-BR, de, hi for 7 suites and the clip audit that skips Arabic and Devanagari; the dead `onboarding.permissions.continueButton` fallback; writes the findings list for F1 and F2 | excellence §5 A; parity 2, 9; s4..s7 audit notes; s11-localization.md §5; routine-a.md | test | M | — | R2 · ✅ flow/w5-axa (w5-axa: one shared audit `app.auditAccessibility` for the 17 suites, `.all` minus contrast, label sweep, reach 44/24/56 pt, header check, known-findings baseline and report mode with `scripts/accessibility-report.py`; every suite in en, pt-BR, de, ar, hi; Arabic and Devanagari audited; `LargerTextUITests`, `CommonTasksAccessibilityUITests`, `scripts/check-accessibility.sh` in fast and check-warnings; findings for F1, F2 and D in docs/plans/accessibility-findings.md, backlog A11Y-01..03) |
| AX-W | Accessibility W, web and e-mail beyond AA (forced colours, scroll padding, help slot, hold copy, focus ring, Guidepup, readability; e-mail roles, preheader, dark mode, 14 px, axe) plus the rare WebKit `style-src-elem` CSP timeout on the code step | excellence §5 W; plan.md wave 5; w3-webcal.md:82; w4-web.md:87 | code / test | M | — | R2 · ✅ w5-axw 48aaf0ed (e-mails), b0980fa7 (forced colours, scroll padding, focus ring, CSP flake root cause), 5dd1b4d6 (help slot), d77db7b8 (hold line), 3f73d8aa (readability report), 5e15c3f5 (Guidepup), fc008eb4 (SEC-23, SEC-25); notes docs/agent-notes/w5-axw.md |
| AX-S | Accessibility S plus public pages: `/accessibility` statement, `/terms` (from terms-dpa) and `/help` support page (App Store needs a support URL; store texts link `/legal/terms`, which does not exist), Help row "Accessibility feedback", evidence matrix and the 7 Nutrition Labels in docs/store/README.md, H23 in docs/14, the section-6 decisions as D-rows | excellence §5 S; docs/14 "Claude Code's list"; docs/store/*.md:52-53 | code / docs | S-M | — | R2 · 🔧 w5-axs bfcc9d79 (/help, /terms, /accessibility, statement in 14 localizations, store URLs), 6c65353b (Help "Accessibility feedback"), docs commit (Nutrition Labels draft and evidence matrix in docs/store/README.md, H23 in docs/14, D85-D96); copy waits for the copywriter and translator (docs/agent-notes/w5-axs.md) |
| TS-02 | Toast T2 daily work (W01-W64) plus toasts.md §4.3 rows W07 (booked while registration failed), W10 (discard question), W62 (one-client export with blank health answers) | toasts.md §5 T2, §4.3 | code | L | TS-01 | R3 · 🔧 w5-ts2 bfe6aa66..2dcf1e38 (W01-W57 and W62-W64 built; W58-W61 Records/Incident left to its owner; Undo on W22, W33, W45; W03, W05, W29 false results fixed; W07 line, W10 discard question, W62 export stops; decisions in docs/agent-notes/w5-ts2.md) |
| TS-03 | Toast T3 clients, follow-ups, health, products (C01-C45) plus §4.3 rows C12, C40 and the C loads that swallow errors | toasts.md §5 T3, §4.3 | code | M | TS-01 | R3 · 🔧 w5-ts3 f6b960d4 (follow-ups lose the seal, Undo on Later, Dismiss and I sent it; client form `ClientFormFeedback` with Archive Undo and the sent / waiting forms; delete data "from this iPhone" and the unknown-visits line (C12); patch test discard (C40); merge, knowledge, picker, health, products and W58-W60 reaction notes; C03 and C33 load notices, C02, C19, C34 kept with reasons; docs/agent-notes/w5-ts3.md) |
| TS-04 | Toast T4 inbox, Home, Alerts, Quick access (I01-I40, false successes I13 and I14) plus §4.3 row I40 | toasts.md §5 T4, §4.3 | code | M | TS-01 | R3 · 🔧 w5-ts4 cc1102f9 (three seals removed, 2.10/2.11 outcome announced, I13 / I14 / I27 false successes fixed, refused queue writes reach their screen instead of 2.10's error line, Mark all as seen with Undo, I40 ErrorNotice for Home hours and Quick access; decisions in docs/agent-notes/w5-ts4.md) |
| TS-05 | Toast T5 settings and account (S01-S69) plus §4.3 rows S15 (failed read skips the closing-hours review), S31 (Export all with blank health answers), S03 and S59 (delete dialogs count with `try?`), S64, S26, S51 | toasts.md §5 T5, §4.3 | code | L | TS-01 | R3 · 🔧 w5-ts5 (S01-S69 and 4.3 rows S03, S15, S26, S31, S51, S59, S64: settings toasts with the shared `showSaveFailed` autosave pattern, Undo for break / day off / pause / archive, publish-failure toaster S69 via `PublishChangeFailures`, false successes S13 and S37 fixed; 52 keys; decisions in docs/agent-notes/w5-ts5.md) |
| TS-06 | Toast T6 entry, onboarding, root, seal cleanup (E01-E17; E16 sign-out silently drops unsent changes); deletes `ConfirmationSealModifier` after T3 and T4 | toasts.md §5 T6, §4.3 | code | M | TS-01, T3, T4 merged | R3 · 🔧 w5-ts6 (E04, E07, E09-E14 toasts; E16 sign-out dialog counts unsent changes; `ConfirmationSealModifier` deleted, `ConfirmationCue` trimmed; 12 result steps announce their title; §4.3 rows in docs/flows/backlog.md; decisions in docs/agent-notes/w5-ts6.md) |
| TS-07 | Toast T7: every `toast.*` key read as one voice by bellohub-copywriter, then bellohub-translator; `check-strings --final` | toasts.md §5 T7 | copy | S | TS-02..06 | R3 end |
| AX-M | Accessibility M, motor and voice: `ReorderActions` in the 7 reorderable lists, Voice Control names in 14 languages (P4), custom actions and values (P6), swipe twins, keyboard shortcuts and default / cancel actions, week grid 24 pt, glove targets | excellence §5 round 2 M | code | M | AX-D, TS-01..06 | R4 · 🔧 w5-axm a2bbc1d4, a7ff4fbc, ee377a47: `ReorderActions` in the 7 lists, swipe twins, Escape / Return on sheet toolbars, Voice Control short names, the lock as a window over the open app (a sheet keeps its text), F2-04, F2-09 onboarding, F2-10; week grid and glove targets were AX-F1's and AX-F2's (docs/agent-notes/w5-axm.md) · SEC-2 review of the lock cover ✅ w5-sec2 678c6d54 (R4-01: privacy cover above sheets, cover out of reach, a lock left in the background lets the app go, listeners restart on unlock; SEC-37..41, R4-02, R4-03; device steps in docs/14 H23 step 13; docs/agent-notes/w5-sec2.md) |
| AX-V | Accessibility V, VoiceOver navigation: rotors (Home, Calendar, Alerts, Clients, profile), calendar columns in time order, `.textSelection` on long text, `SpokenLabel` adopted | excellence §5 round 2 V | code | M | AX-D | R4 · 🔧 flow/w5-axv (w5-axv: Appointments / Free times / Needs your answer rotors on Home, Calendar and Alerts; the day timeline and week grid read in time order, week headings with free hours; `Text(spoken:locale:)` on Home, Calendar, Alerts, inbox, visit screens; the audit guards "·" and isolates, F2/TS-06 screens as V-01..V-04; `.textSelection` on notes and legal text; Allergies / Cancels often on Clients and History on the client record after AX-F2; docs/agent-notes/w5-axv.md) |
| AX-F1 | Accessibility F1: fixes from A's findings on Home, Calendar, Alerts (incl. the sparkle toolbar item with no title, colour-only no-show vs completed, free hour not visibly tappable, parity P10 screenshot contrast if time) | excellence §5 F1; daily-work.md:26,35,49 | code | M | AX-A findings | R4 · ✅ flow/w5-axf1 1b512019 (w5-axf1: F1-02 week blocks 24 pt, F1-03 running-late link 44 pt, both out of the known-findings baseline; "This week" toolbar title; completed and no-show always with their symbol; free-hour "+"; Large Content Viewer on the calendar arrows; R2-02 notification prefs from the session's defaults; P10 left) |
| AX-F2 | Accessibility F2: fixes from A's findings on Clients, records, More, onboarding; the lock keeps an open sheet's text | excellence §5 F2 | code | M | AX-A findings | R4 · 🔧 w5-axf2 (F2-05, 08, 12-19 fixed, F2-09 and F2-11 in part; `MenuRow`, `SwipePalette`, `Spacing.gloveTarget`; R2-04, R2-01, SEC-32; F2-01, 02, 03 and the rest of 11 still reported and kept as known; onboarding, sign-in and the lock left to TS-06; docs/agent-notes/w5-axf2.md) |
| QA-01 | StoreKit: `SKTestSession` tests for `StoreKitSubscriptionProvider` (Ask to Buy approve and decline, refund while the paywall is open, billing retry with and without grace) | w4-home.md Left | test | M | — | R4 · ✅ 142ed300, fa5ec000, facddf9c, 33afbcf5 (w5-qa1: `StoreKitSubscriptionProviderTests` over a test-bundle copy of `Config/BelloHub.storekit` kept by `sync-server-contract.sh`; no provider bug found; SEC-33 Keychain snapshot 64361c68; docs/agent-notes/w5-qa1.md) |
| LP-07 | Production Firebase wired: fill LP-01 and LP-02 values, deploy rules, indexes, TTL, functions, hosting, secrets (Resend, Apple sign-in key, pepper), PITR and delete protection, storage lifecycle, daily Firestore export, monitoring alert policies; the iOS app registered; APNs key and budget alert by the owner | plan.md wave 5; docs/14 item 10, H4; code sweep PROD-1..10 | code / ops | M | owner item 10 | R5 |
| LP-08 | iCloud sync of the vault (D2): `VaultService.live` with the container (code exists, off in AppDependencies.swift:76), Sync status UI, UI flow 19 (iCloud full), the legal and in-app texts that say "no iCloud copy" changed in the same change | plan.md wave 5; docs/02 D2; docs/13 §2 flow 19; legal/README facts 2 | code / legal | L | owner H2, question 3 | R5 |
| LG-01 | Legal pass: D73 per-market data-request deadlines (TR, ID, SA, IN, MX, US); texts match the shipped build (iCloud or not, the recovery key off the everyday path); the backups window as a number; es-MX authority (INAI dissolved); US notice at collection and "do not sell or share"; O14 minor age per country; KVKK standard-contract note; optional DACH Impressum; hi वेटलिस्ट → प्रतीक्षा सूची (LANG-18; then drop the hi line of LEGAL_EXEMPT in scripts/check-legal-status.py); pt-PT "página de marcações" and es "páginas de reservas" per the glossary; the "12-word backup key" wording in terms (D63) | docs/02 D73; legal/STATUS points 3, 4, 6, 15, 16, 18; docs/02 O14; w3-lang.md; docs/16 DE row | legal / code | M | LP-08 decision | R5 · ✅ w5-lg1 (D99 per-market answer-by dates in `DataRequestDeadline`; legal `2026-12` where a text changed, D100: backups 7 days, US notice at collection and "do not sell or share", O14 ages, es-MX Secretaría Anticorrupción y Buen Gobierno, KVKK standard contract, id 3 x 24 hours, hi प्रतीक्षा सूची with its LEGAL_EXEMPT line dropped, pt-PT/es glossary words; the 12-word wording was already optional in `2026-11`; Impressum not written, needs the postal address, D84; texts say no iCloud copy, the switch sentences in docs/agent-notes/w5-lg1.md) |
| LG-02 | Operator postal address and the DACH Impressum (D105 d): `{{OPERATOR_ADDRESS}}` = *Via Venasca 25, 10139 Torino (TO), Italia* (D84 superseded for the address); `legal/impressum/de` (DDG § 5, ECG § 5, MedienG § 25), German only, on `/impressum` and the German pages' brand line, and in the app's de Legal texts | docs/02 D84, D105; legal/STATUS | legal / code | S | — | R5 · ✅ w5-imp 39ff5e9b (address), 73c1a941 (Impressum, `ONLY_IN` / `MUST_CARRY` / `KIND_FORBIDDEN` in check-legal-status.py, 'impressum' a reserved slug in web, server and app); no VAT id, register or authority stated (owner questions in docs/agent-notes/w5-imp.md) |
| ST-01 | Store materials by bellohub-marketing-writer, English first then per market: rewrite the 14 store files (iCloud claims in 15 files, 12-word key, health forms before the visit, preview address, D65 market order, LANG-01 nouns in keywords), subscription display names, promotional text, What's New, TestFlight "What to test", screenshot captions; the Appolium Labs /bello pages | docs/store/*.md; docs/MARKETING.md; flow-store.md §5; coordinator | store / copy | L | AX-S URLs, LP-08 decision | R5 · /bello language fixes only (D105 b) applied on site-bello `bello-hub-pages` e751b0b by w5-imp, not deployed (D80) |
| ST-02 | Release readiness: App Privacy answers re-audited against the code and PrivacyInfo.xcprivacy (the work address is published, the WhatsApp-for-clients number, "iCloud" wording); age rating questionnaire; export compliance answer; review notes with the demo path; StoreKit products checked against App Store Connect; localized screenshots from `LocalizationScreenshotUITests` and the subscription review screenshots; `aps-environment` production in the archive; archive, upload, internal TestFlight; an iPad-simulator compatibility pass (sign-in, vault, agenda, client, treatment flow, paywall) and "Apple Silicon Macs" availability off at submission (D98) | docs/store/app-privacy.md §2; docs/14 H14; plan.md wave 5; entry-and-account.md:222 | store | M | R4 merged (final UI) | R5 · 🔧 w5-st2 (no App Store Connect write): App Privacy re-audited (Physical Address added, manifest and `check-privacy.sh` in step), age rating and export compliance answers, review and subscription review notes, StoreKit checked (`StoreKitConfigurationTests`), `aps-environment` production outside Debug, iPad pass (`IPadCompatibilityUITests`, docs/store/ipad-pass/), en and pt-BR screenshots; left for R6/owner: archive, upload, TestFlight, privacy report of the archive, subscription review screenshot from the RC, Apple Silicon Macs off, export answer confirmed (§7 q4); docs/agent-notes/w5-st2.md |
| QA-02 | Final gates: `scripts/test.sh full` and `scripts/check-warnings.sh` once on the release candidate; docs/13 §8 acceptance re-checked on it (last checked on rc1, 2026-10-10) | plan.md header and wave 5; docs/13 §8 | test | M | R5 | R6 |
| QA-03 | Production deploy (functions → hosting → indexes), a booking on the production page, install the TestFlight build on the iPhone | verify-fallback.md §4; this plan | ops / device check | S | LP-07 | R6 |
| DV-01 | Owner device passes on the TestFlight build: H19 (VoiceOver en and pt-BR, hitches with 2,000 clients, 80-visit week, 200 photos, cold start, 12 MP save, Apple Calendar, Face ID, camera framing, contacts and CSV import, push, time-zone change, sandbox purchase and Restore); H23 accessibility pass; manual Switch Control, Voice Control, Reduce Transparency, Bold Text, Smart Invert passes | docs/14 H19; excellence §4; docs/13 §3, §6; photo-framing.md §4; import.md | device check | L | QA-03 | R6 |
| DV-02 | System checks on real iPhones: JOURNEY-03 background push wake (suspended, closed, Low Power Mode); ENTRY-05 two iPhones on one Apple Account; H3 sync and restore (CloudKit); StoreKit Ask to Buy, refund, billing retry (sandbox or Transaction Manager); Sign in with Apple live and the token revoke on Delete account; ENTRY-03 delete with a sandbox plan; registration count with two devices; tz-mismatch travel; manage-link round trip (fix-booking-status); new-iPhone migration from an encrypted backup | w4-home.md, w4-journeys.md, apple-signin.md, routine-b.md, tz-mismatch-notice.md, fix-booking-status.md Left; docs/14 H3 | device check | M | QA-03 | R6 |
| DV-03 | Web and e-mail on real phones: H8 in-app browsers (WhatsApp, Instagram, Facebook; Arabic; Arabic-Indic digits), the `<select>` CSP line, a waitlist offer link, booking e-mails in Apple Mail and Gmail dark, Outlook inbox placement | docs/14 H8, item 12; web.md §5; s9-web.md §6 | device check | M | QA-03 | R6 |
| QA-04 | Fixes from the device passes (X1 Home/Calendar/Alerts, X2 Clients/More/web), then Nutrition Labels created through the API, external TestFlight, submission, phased release | excellence §5 round 3; this plan | code / store | M | DV-01..03 | R6 |
| OW-01 | Book on his own page with his own Gmail and Outlook addresses (proves Resend delivery and inbox placement); accept the Resend DPA and note the domain region | PROGRESS RESUME HERE; docs/14 item 12, H7 | owner | S | — | R0 |
| OW-02 | Cloudflare API token in the Keychain (bellohub.app mailbox for support and Reply-To, DMARC reports then p=quarantine, www redirect) | docs/14 item 5, H6, H7; legal/STATUS point 13 | owner | S | — | R1 |
| OW-03 | Production Firebase: promote bello-hub or create a new project and give the id; then the APNs key upload and the budget alert; yes to PITR and delete protection | docs/14 item 10, H4 (postponed 2026-11-25) | owner | S | question 2 | before R5 |
| OW-04 | CloudKit schema to Production (H2) once LP-08 builds, and the two-iPhone check H3 | docs/14 item 9, H2, H3 | owner | S | LP-08 | R5-R6 |
| OW-05 | OK to deploy the Appolium Labs /bello pages; App Privacy answers entered (after ST-02); yes to publishing the Nutrition Labels; storefronts to open (SA and AE closed until the residency opinion) | coordinator; docs/14 item 8, H15; excellence §6 Q4; docs/16 §1 | owner / publishing | S | ST-01, ST-02 | R5-R6 |
| OW-06 | Breach plan duties (who is on call, where the private incident log lives) before the first real professional, so before external TestFlight | docs/14 item 14, H18 | owner | S | — | R6 |
| OW-07 | Recruit 3 to 5 real professionals for external TestFlight (English and Brazil first, D65) | this plan §6 | owner | S | QA-03 | R6 |
| OW-08 | Business: seller name (Individual or Organization, H16.3); Small Business Program enrolment (15 %) checked; confirm the operator is a microenterprise (EAA); confirm the dev budget alert exists; optional: Mateus on the team, HSTS preload yes | docs/14 H16, H4, H6, H1; excellence §6 Q1 | owner | S | — | any time |
| AL-01 | After launch (owner or D-row): SET-23 a form question of her own (L); price on Bk-9 and Cl-3 (no price snapshot); "what she replied" after Running late; bio, photo and chips on Bk-1; client portfolio field; per-user seed for a second Apple Account on one iPhone; corrections of products and template fields on a locked record; S7 deviations and camera tests; smart-slot shape snapshot and guest processing time; a minor client who turns 18; Account photo, support chat; remove syncPlan / appStoreNotifications; markNoShow under the booking-time policy; calendarLocks under bursts; App Check providers; WhatsApp and SMS (needs a company); Google Calendar (H9) | w3/w4-settings Left; s9-web.md §2; client-messages-location.md; flow-session.md ASSUMPTION-3; s7-record.md; s7-flow.md; smart-slots.md; health-forms.md; s10-account.md; plan-on-device.md; backend-decisions.md §7; backend.md §6.3; docs/14 H5, H9, H13, H21 | code / owner | L | — | after launch |
| AL-02 | After launch unless a wave-5 slice touches the row anyway: element polish rows with no id (booking request links only to No-show history; Important-to-know and Knowledge cards not tappable; Record history only on a DEBUG route; Session plan, No-show history, Health not in the record menu; timeline rows that do not open; phone and e-mail rows not tappable; consent row opens the folder top; Sharing and Portfolio cards are counts; allergies only after the first save; one client from Contacts; Review due and minor notice have no action; Add allergy from a form answer; consent preview has no zoom or share; Visit details has no Book return or Message; Add photo opens the whole form; tags in bulk; Send my booking link after an import; Block time inside ⋯; past-visit long press; Guests always shown; New appointment discard; section order; Book next visit on a completed visit; photo visibility without a consent action; nested full-screen record; avatar photo; contraindications as text; save QR; clients with this tag; waitlist join without e-mail; unknown slug page) | docs/flows/clients.md:19,54,62,63,75,93,104,106,124,129,181-189,205,218,223,279,282; daily-work.md:36,42,103,109,112,135,308,322; business-settings.md:60,105,213,354; client-web.md:114,303 | code | L | — | after launch |
| IM-01 | Owner bug 2026-11-26: importing phone contacts does nothing (Done in the system picker closed the whole import sheet; the picker was the content of a SwiftUI sheet and its self-dismissal went to the import) | owner report; docs/agent-notes/w5-importfix.md | code / test | S | — | 🔧 flow/w5-importfix (picker presented from a UIKit host; `ContactsImportUITests` through the real picker); device UI run waits for "Enable UI Automation" on the iPhone |

## 3. Organization

### 3.1 Order and why

1. **R0, close wave 4 and lay the contracts** (coordinator plus 2 agents): nothing builds on a head that has not passed
   smoke and reached the iPhone; the docs and copy cleanup goes first because every later slice reads those rows and
   strings and would otherwise fix them twice.
2. **R1, finish the features** (5 agents): the journey leftovers and the server calls they need, plus launch plumbing
   that needs no owner input. They come before toasts and accessibility so that the polish passes cover the final
   actions (the visit close that reaches the server gets its toast and its VoiceOver line once).
3. **R2, the polish contracts** (5 agents): toast T1 and the DesignSystem accessibility primitives (D) are what every
   screen pass uses; A, W and S touch only tests, web and new pages, so they run beside them.
4. **R3, toasts on every screen** (5 agents, T2-T6, then T7): split by tab so no file has two owners.
5. **R4, accessibility on every screen** (5 agents: M, V, F1, F2 and the StoreKit tests): after R3, on the same split,
   because M and V need D merged and F1 and F2 need A's findings. Doing toasts and accessibility in one pass per screen
   was considered: each slice would become L+ and block its merge for a week, and the toast plan's T1-first order would
   be lost. Two short passes with one owner per file at a time are safer.
6. **R5, launch plumbing, legal and store** (5 agents): production Firebase and iCloud sync change
   `AppDependencies`, Config and the persistence layer, so they wait until no screen slice is running; store materials
   wait for the final UI (screenshots) and the iCloud decision (texts).
7. **R6, release candidate**: full and check-warnings once, production deploy, TestFlight, the owner's device passes,
   fixes, external beta, submission.

### 3.2 Rounds and slices

Each slice: its own worktree `.claude/worktrees/w5-<slice>`, branch `flow/w5-<slice>`, its own simulator, `fast`
and `only` its UI tests before merge, notes in `docs/agent-notes/w5-<slice>.md`, DESIGN.md updated with the UI. Copy:
the slice drafts keys with an English `defaultValue`, **bellohub-copywriter** writes the English and reviews every
localization, **bellohub-translator** makes the language decisions and the native pass, then `check-strings`
(es-419 and en-GB by `scripts/derive-locales.py`). Merge conflicts to expect every round: `RootView`,
`AppDependencies`, the String Catalog (`python3 scripts/merge-strings.py`), `UISmoke.xctestplan`.

**R0 (about half a day; coordinator + 2 agents)**

| Slice | Scope | Owns | Contract first | Tests | Copy | Duration |
|---|---|---|---|---|---|---|
| coordinator | CL-01 smoke and install on "Mansuelli iPhone 15 Pro"; CL-02 commit the launch-hook names and the visit-close call schema; ask the owner for OW-01 and the section-7 answers | `SupportFiles/LaunchOptions.swift` (names only), `firebase/functions/src/contracts/` | none | `smoke` | none | 0.5 day |
| DOC | DC-01..04 | `docs/flows/`, `docs/02`, `docs/06`, `docs/14`, `docs/PROGRESS.md`, `docs/BREACH-PLAN.md`, `docs/store/README.md`, DESIGN.md stale lines | none | none (docs) | none | 1 day |
| C0 | CP-01..05 | one-line `defaultValue` edits across `BelloHub/`, `scripts/check-strings.py`, `scripts/check-localization-sources.py`, the catalog, `Config/Locale/overrides/` | none | `fast`; the new defaultValue check runs in it | copywriter on CP-02, CP-04; translator on CP-03 | 1 day |

C0 merges before R1 starts, so R1 slices never edit the same `defaultValue` lines.

**R1 (about 2 days; 5 agents)**

| Slice | Scope | Owns | Contract first | Tests | Copy | Duration |
|---|---|---|---|---|---|---|
| J-server | SV-01..05 | `firebase/functions/src` (not `messaging/`), `web/src/routes/book`, `web/src/api`, new e2e files | CL-02 call schema | firebase unit and emulator, `scripts/test-web.sh`, an e2e of the paused gate | web keys of SV-02 | 2 days |
| J-app1 | FT-01..04 (daily work, records, plans in appointments) | `Screens/Calendar`, `Screens/Appointments`, `Screens/Treatment`, `Screens/Records` (not `Incident/`), `Models/Agenda`, `Models/Inbox/LinkVisitChange.swift`, `Managers/Agenda` | CL-02 | VM tests, `only` the Calendar, Appointment and TreatmentFlow UI tests | new keys | 2 days |
| J-app2 | FT-05..11 (clients, follow-ups, Home, Alerts, settings) | `Screens/Clients`, `Screens/FollowUps`, `Screens/Alerts`, `Screens/Home`, `Screens/Shared/ClientMessage`, `Screens/Records/Incident`, `Screens/Services`, `Screens/Availability`, `Models/Notifications`, `Models/FollowUps`, `Managers/Export` | SV-03 signal shape (with J-server, day 1) | VM tests, new SET-06 UI test, `only` Clients, Alerts, Home UI tests | new keys | 2-3 days |
| L0 | LP-01..06 | `Config/*.xcconfig`, `SupportFiles/GoogleService-Info*`, `Models/Booking/ServerConfig.swift`, `firebase/.firebaserc`, `firebase/functions/.env.*`, `scripts/deploy-*`, new `Managers/Diagnostics/`, `Screens/Integrations`, `Screens/AISettings`, the More row, the Import source row | none | `ServerConfigTests`, prod-rules test, MetricKit handler tests, `fast` | hidden rows lose keys; "Send diagnostics" keys | 2 days |
| SEC | SC-01..03 | read-only review (findings into `docs/flows/backlog.md`), `Screens/Privacy` for the inbox rotation | none | firebase unit for anything it fixes, rotation VM tests | rotation keys | 2 days |

End of R1: copywriter and translator passes, merge (C0 already in; J-server first, then J-app1, J-app2, L0, SEC), `fast`
+ `smoke` on the merged head, **deploy to dev** (functions, hosting, indexes), install on the iPhone.

**R2 (about 2-3 days; 5 agents)**: TS-01 (T1), AX-D, AX-A, AX-W, AX-S, exactly as their plans say. Contracts: CL-02 hook
names. AX-D owns `View+UITesting.swift` and the hooks' behaviour; T1 only reads `-uiToastHold`. AX-W owns
`web/src/styles`, `web/src/components`, `web/test`, `firebase/functions/src/messaging`; AX-S owns new
`web/src/routes` pages and `web/src/legal`, `Screens/Help`. End: copy passes (statement, Help row, hold line,
preheaders, toast button titles), merge, `fast` + the touched UI tests, **deploy to dev** (web and e-mail), install.

**R3 (about 2-3 days + half a day for T7; 5 agents)**: T2, T3, T4, T5, T6 per toasts.md §5, each also fixing its
§4.3 rows (TS-02..06 above). Merge T3 and T4 before T6. Then T7 by the coordinator with the two language agents.
End: merge, `fast` + `smoke` + the new toast UI tests, install.

**R4 (about 3 days; 5 agents)**: AX-M, AX-V, AX-F1 (Home, Calendar, Alerts), AX-F2 (Clients, records, More, onboarding),
QA-01 (StoreKit tests: `Managers/Subscription` and `BelloHubTests` only). M and V own the modifiers and the screens'
rotor and action code; F1 and F2 own the screens' remaining fixes; where M or V and F touch the same view, the
coordinator gives the file to F and M or V add their modifier through a one-line extension the F slice applies. End:
copy passes (Voice Control names per language are the translator's decision), merge, `fast` + `smoke`, install;
optionally `check-warnings.sh` here too, to catch a Release-only warning before R5.

**R5 (about 2-3 days, gated by the owner; up to 5 agents)**

| Slice | Scope | Needs first | Tests | Copy |
|---|---|---|---|---|
| P | LP-07 production Firebase | OW-03 (project id) | prod-rules test, `test-firebase.sh`, a deploy to prod of rules and functions, an e2e booking on prod | none |
| CK | LP-08 iCloud sync | question 3 = yes, then OW-04 | vault sync tests, UI flow 19, two-iPhone check by the owner | sync status lines, legal sentence (copywriter) |
| G | LG-01 legal pass | CK decision | `scripts/check-legal-status.py`, `LegalTextValuesTests` | legal texts by the copywriter (D41), translator for the 14 localizations |
| MK | ST-01 store texts | AX-S URLs, CK decision | lengths recounted per field | bellohub-marketing-writer English first, then each market natively |
| R | ST-02 release readiness | R4 merged (final UI) | `LocalizationScreenshotUITests` per locale, `check-privacy.sh` | review notes and subscription review notes (copywriter) |

If OW-03 or question 3 has no answer when R5 starts, P and CK wait and the other three run; launch can go without CK
(the texts already say records stay on the iPhone), never without P.

**R6 (about 2 days of work + 1-2 weeks of beta + review)**: QA-02 `full` and `check-warnings.sh`, QA-03 production
deploy, TestFlight internal, DV-01..03 by the owner with Claude Code reading the findings, QA-04 fix slices (X1, X2,
up to 5 agents split by tab), external TestFlight, Nutrition Labels and App Privacy published on the owner's yes,
availability, submission with manual release, then phased release.

### 3.3 Slices that must not run together

- Any two slices that own the same `Screens/<Feature>`: J-app1 or J-app2 (R1) with any toast slice (R3) or F1/F2 (R4);
  toast T2-T6 with M, V, F1, F2. This is why R1, R3 and R4 are separate rounds.
- AX-D with L0 (both edit `Config/App.xcconfig`: the Assistive Access key and the per-configuration backend): L0 in R1,
  AX-D in R2.
- T6 before T3 and T4 are merged (it deletes `ConfirmationSealModifier`).
- CK with anything that edits `AppDependencies` or `Managers/Persistence` (R5 only).
- AX-W with J-server on the same web files: J-server stays in `routes/book` and `api`, AX-W in `styles`, `components`
  and `test` (R1 and R2 are separate anyway).
- ST-02 screenshots before R4 is merged (they would show a UI about to change).

### 3.4 Where the checks happen

| Check | When |
|---|---|
| `fast` + `only` the slice's UI tests | every slice, before its merge |
| `fast` + `only` the UI tests of the areas the round touched and what connects to them (owner, 2026-11-26: no whole `smoke` per round) | end of every round |
| `scripts/clean-worktrees.sh` (merged worktrees, simulator clones, old logs) | end of every round |
| copywriter, then translator, then `check-strings` | every slice with keys; T7 and the R4 Voice Control names as one-voice passes |
| deploy to dev (bello-hub) | end of R1 (server), R2 (web, e-mail), R5 (anything P or CK changed before prod) |
| install on "Mansuelli iPhone 15 Pro" (`scripts/run-device.sh`) | end of every round |
| `full` + `check-warnings.sh` | once, R6 (optional extra `check-warnings.sh` at the end of R4) |
| deploy to production | R6, after QA-02, functions → hosting → indexes |
| owner device passes | R6 on the TestFlight build |

## 4. Owner tasks that gate the launch, in the order they unblock agent work

1. **Now (R0):** answer the questions of section 7 (Resend plan, production project, iCloud at launch, export
   compliance); book on his own page with Gmail and Outlook and accept the Resend DPA (OW-01).
2. **R1:** the Cloudflare token (OW-02): support mailbox off the personal Gmail (legal point 13), DMARC to quarantine.
3. **Before R5:** production Firebase (OW-03): the id or "promote bello-hub", then the APNs key upload, the budget
   alert, yes to PITR and delete protection. This is the only owner item that blocks submission outright.
4. **R5:** CloudKit schema to Production and the two-iPhone check (OW-04), if iCloud ships in v1; OK to deploy the
   Appolium Labs /bello pages.
5. **R5-R6:** App Privacy answers after ST-02's audit; storefronts to open; yes to the Nutrition Labels (OW-05).
6. **R6:** the device passes DV-01..03 (docs/14 item 13 and H23); breach-plan duties (OW-06); 3 to 5 professionals for
   external TestFlight (OW-07); the final "submit" word.
7. **Any time:** seller name, Small Business Program, microenterprise confirmation, dev budget alert (OW-08).

## 5. Found and not mapped before

Items this sweep found that `docs/flows/plan.md` does not list (its wave-5 row and wave-4 leftovers):

- **CLI-01 rest:** the row says done (704c7a01), but a client's check-in never reaches the vault, Log a reaction is not
  prefilled from it, and Mark as handled deletes it with its photo without asking (`AlertsContentView.swift:153`;
  journeys.md J10 steps 12, 15, 16).
- **23 stale defaultValues, not 6** (CP-01), including the Alerts, Cancel, Block time and Import ones.
- **COPY_PENDING 10 keys** (backlog COPY-01) and **two en-GB overrides** still "she authorises" (flow-lang-pending.json).
- **Server fixes from older notes:** FCM token kept on another uid (flow-session.md, ENTRY-ACCOUNT-07); page offline
  impossible with 0 services (flow-booking.md); public calls dead on a moved address (flow-web.md §8); Delete client
  data cancels online bookings without telling the client (journeys.md J4 step 6); TRUSTED_PROXY_HOPS never confirmed
  (backend-web-integration.md §6.3).
- **Small dead ends:** FollowUps "requests" row (w4-home.md), "Dismiss" on an unmatched form deletes it
  (clients.md:291), the queue "Check in" opens Aftercare (daily-work.md:362), camera denied then back needs a relaunch
  (daily-work.md:309), RecordMark ignores corrections and a finalized edit leaves silently (client-records.md).
- **An architecture break:** `Managers/Agenda` readers depend on Screens support types (client-records.md).
- **Toast plan rows that are bugs, not toasts** (toasts.md §4.3): sign-out silently drops unsent changes; exports
  with blank health answers; a failed read that skips the closing-hours review; delete dialogs that read a failure as
  "0 visits"; "booked" shown while the page registration failed.
- **Launch plumbing nobody listed:** Release hard-wired to bello-hub (Config/App.xcconfig:27,30, ServerConfig,
  GoogleService-Info, tests); no prod alias, no prod or functions deploy script, no rollback (scripts/); storage
  lifecycle not applied (docs/14 H4); stale TODOs in createDeps.ts.
- **No crash visibility:** MetricKit is promised by docs/04 §8 and docs/06:158 and there is no code; Crashlytics is gone.
- **App Review placeholders:** Google Calendar and "Other booking apps" say "Coming soon", More still shows AI settings
  "Not available yet", and `NSMicrophoneUsageDescription` ships with nothing that asks for the microphone.
- **Store and privacy drift:** the 14 store files predate CloudKit off, D63, D60, the live domain and D65 ("your iCloud"
  in 15 files, the 12-word key in 5); `/legal/terms` and `/legal/privacy` do not exist and there is no `/help`
  support URL; app-privacy.md says no physical address although the work address is published, and does not cover the
  WhatsApp-for-clients number.
- **Inbox key rotation** promised by BREACH-PLAN §4, no button.
- **Legal points:** es-MX names no authority (INAI dissolved), US notice at collection, minors' age per country (O14,
  "before launch"), the backups window number, the Gmail support inbox as a sub-processor, the UK representative
  (legal/STATUS 1, 3, 6, 13, 15, 16).
- **Tests:** audits never run in pt-BR, de, hi for seven suites; the clip audit skips Arabic and Devanagari; docs/13 §8
  acceptance last checked on rc1; no SKTestSession test; web has no npm audit; nothing ever ran on Node 22.
- **Docs drift:** about 150 map rows and the journey summaries out of date; D43 and D59 without rows; docs/06,
  BREACH-PLAN and docs/store/README still describe iCloud, the recovery words, root certificates or the preview address.
- **About 40 element rows with no id** (AL-02): kept for after launch unless a slice touches the row.

## 6. Could add before launch

Recommended first.

| # | Addition | Why | Mark | Where |
|---|---|---|---|---|
| 1 | **Review notes and a demo path for Apple's reviewers**: Sign in with Apple works with the reviewer's own account; a seeded demo professional on production with a live booking page the reviewer can book from (with an inbox the review team can read, or a note that the code e-mail arrives at the address they type); how to reach the paywall (11th client or More → Plan); that records are local and the vault locks; where Delete account is; a short screen recording link | Two-sided flows (web client → app) are the classic "we could not review" rejection | recommended | ST-02 + P (demo account on prod) |
| 2 | **No placeholders in the binary** (LP-03) | Guideline 2.1 and 2.3: "Coming soon" rows and an unused microphone purpose string invite a rejection | recommended | R1 L0 |
| 3 | **App Privacy and privacy manifest audited against the code**, including the Firebase SDK's own manifests (Apple's list of commonly used SDKs needs a manifest and a signature) | A mismatch between labels and behaviour is a rejection and a trust problem for a privacy-first app | recommended | ST-02, SC-02 |
| 4 | **New-iPhone migration of the vault end to end**: encrypted Finder backup, iCloud Backup and Quick Start to a different iPhone; the vault key is `AfterFirstUnlock` and may sync (`KeychainKeyStore.swift:42-43`), the free-registration counter is ThisDeviceOnly (`KeychainRegistrationAllowanceStore.swift:45`) | The texts promise records reach a new iPhone through a backup; while iCloud sync is off this is her only way, and it has never been run | recommended | DV-02 |
| 5 | **Crash and hang visibility with MetricKit** (LP-04) plus Xcode Organizer for TestFlight and App Store crashes | No third-party SDK by rule; without it the first crashes are invisible | recommended | R1 L0 |
| 6 | **Production monitoring and cost guards**: Cloud Monitoring alerts on function error rate and latency, a log-based metric for e-mail send failures, an uptime check on bellohub.app, budget alerts at several levels, `maxInstances` kept, daily Firestore export | e-mail is the only verification channel (D57); a silent Resend failure stops every new booking | recommended | LP-07 |
| 7 | **Rollback plan** (LP-02): tag every prod deploy, hosting rollback, redeploy the previous functions tag, and keep the server contract readable by the previous app build | App Store review time means a bad server deploy cannot wait for an app fix | recommended | R1 L0 |
| 8 | **External TestFlight with 3 to 5 real professionals** for one to two weeks (en and pt-BR first, D65) | The flows were audited, never lived through by someone running a real day | recommended | R6 |
| 9 | **Offline and slow-network passes** on the simulator (SimProps network profiles and HTTP faults) for publish, sync, the outbound queue and the booking page on a slow 3G profile | The salon basement case; the outbound queue and toasts' "waiting" kind need proof | recommended | R4 (F slices) or R6 |
| 10 | **Performance tests in the Full plan** (`XCTApplicationLaunchMetric`, `XCTMemoryMetric`, scroll hitch metric on 2,000 clients) next to the H19 Instruments pass | docs/13 §6 has budgets but only device checks measure them | recommended | AX-A or QA-02 |
| 11 | **E-mail deliverability**: DMARC from p=none to quarantine after a week of clean reports, a mail-tester score per template, plain-text parts kept | Outlook already scored a code e-mail SCL 5 once (docs/14 H7) | recommended | OW-02 then L0 or P |
| 12 | **Security review and dependency audit** (SC-01, SC-02) | security-review.md is from S12; waves 2-4 added many callables | recommended | R1 |
| 13 | **Data export and deletion end to end on production**: Export all, one-client export, client data deletion and account deletion (with the Apple token revoke) run once on prod with a test account | Required by guideline 5.1.1(v) and the legal texts; never run on the real backend | recommended | QA-03 |
| 14 | **Rate limits and abuse on the public page**: a scripted burst against the emulator (holds, codes, bookings), the limits table checked against expected launch traffic, App Check for the web left for later (D43) | Without App Check the limits are the only bot protection | recommended | SC-01 |
| 15 | **A minimum-app-version switch** (Remote Config already exists) that asks old builds to update | Lets a breaking server change ship safely after launch | optional | P |
| 16 | **Export compliance answer checked** (sealed mailbox uses HPKE end to end, not only OS transport) | `ITSAppUsesNonExemptEncryption = NO` may need to be "uses exempt encryption" plus an annual self-classification report | recommended (question 4) | ST-02 |
| 17 | **Age rating questionnaire** in the current App Store Connect form (the newer age tiers) | The rating was set through the API with all NONE; confirm the new questions are answered | recommended | ST-02 |
| 18 | **Status and support**: `/help` with the support address and a short FAQ (needed as the support URL); a status page is optional | App Store Connect requires a support URL; a status page helps only at scale | /help recommended, status optional | AX-S |
| 19 | **CI** (GitHub Actions for firebase and web; iOS on macOS runners) as docs/13 §7 promises | Catches a broken server or web change before a deploy; macOS minutes cost money | optional (question 7) | after R1 |
| 20 | **In-app review request** after a few completed visits (`requestReview`) | Early ratings matter for a new app; Apple limits the prompt | optional | after launch |
| 21 | **Phased release and manual release** on the first version | A bad first version reaches fewer people | recommended | R6 |
| 22 | **Universal links** (LP-06) | Her own links open the app instead of Safari | optional | R1 |

## 7. Questions for the owner (money, legal, accounts, publishing only)

1. **Money, Resend plan:** the free plan allows 100 e-mails a day and 3,000 a month (docs/14 H7), and every booking
   sends a code, a confirmation and a day-before reminder. Move to the paid plan (about US$20 a month) before
   external TestFlight?
2. **Account, production Firebase:** "promote bello-hub" or a new project, and when (blocks R5's P slice and the
   submission).
3. **Publishing, iCloud sync at launch:** ship D2 sync in v1 (needs R5 CK, the schema deploy and a two-iPhone check), or
   launch with records on the iPhone and its backup only (the texts already say so) and ship sync in the first update?
4. **Legal, export compliance:** keep "no non-exempt encryption", or declare exempt encryption for the sealed mailbox
   (and file the yearly self-classification report if it applies)?
5. **Legal:** confirm the operator is a microenterprise (EAA); whether to appoint a UK representative now or after
   sales; whether the support inbox can stay a personal Gmail until the Cloudflare mailbox exists.
6. **Publishing:** OK to deploy the Appolium Labs /bello pages; which storefronts open on day one (SA and AE stay
   closed until the residency opinion); yes to publishing the Nutrition Labels.
7. **Money, optional:** GitHub Actions macOS minutes for CI; incentives for the external TestFlight testers; paid
   sessions with disabled testers after launch (excellence §6 Q3).

## Owner answers (2026-11-26)

- Resend: free plan at launch, paid once there are customers (D77). Monitoring watches the daily send count.
- Firebase: everything stays on dev `bello-hub` until the owner sends the production project; then one switch in code (D78). R5's production item waits for it and blocks nothing else.
- Support inbox: the Appolium Labs Gmail (D79).
- appolium.com /bello pages: only after App Review approval (D80).
- UK: opens at launch with the booking page, no representative for now; the owner accepts the risk (D81). The legal pass must not name or imply a UK representative.

## Added 2026-11-26 (owner)

| id | item | source | type | size | depends on | round |
|---|---|---|---|---|---|---|
| FT-12 | Free-registration counter where she works, with the way to the plan: today "x of 10 free registrations used" shows only in New client, Import, More (Plan row subtitle) and the Plan screen (`Screens/Shared/Registration/RegistrationLimitNote.swift`, `SettingsSubtitles.swift`). Add a compact line at the top of the Clients tab ("7 of 10 free · See the plan") from the first registration, and a card on Home once 3 or fewer are left (dismissible per threshold), both opening Plan; at 10 the card says the free registrations are used and offers the plan. Hidden with a plan. One pure rule (`RegistrationNudge`, thresholds and dismissals with `now`), tests, a UI test with `-uiRegisteredClients`. Copy by the copywriter (honest: deleted clients still count, D42; no pressure words). | owner 2026-11-26 | code + copy | S-M | none | R1 (J-app2); ✅ w5-japp2 427c8d59; the UI test failing after its first run fixed in w5-counterfix 8558e41f (the card's dismissals were kept in `.standard`, which a UI-test launch never empties; now `ClientRegistrationService` keeps them in the session's defaults); fast 3150 and Clients, Home and Import UI tests 19/19 green |
| LS-1 | `LocalizationScreenshotUITests.testKeyScreensInEveryLocalization` green in all 14 localizations on the iPhone 17 simulator: chip labels in Cancellations and changes ("3 times", "Nessun limite") reported clipped and "12 hr" broken onto two lines (a chip rounded a hair narrower than its text); the Calendar's bar title "Agenda" (it) reported although whole | last all-locale run (coordinator) | code + test | S | none | R5 · ✅ w5-ls1 b3578f37: `OneLineFit` around every chip label (one line within 1 pt of pixel rounding, wraps below), `OneLineFitTests`; the Calendar bar title filtered in the test's check() (its fit is measured by NavigationTitleFitTests); all 14 localizations, the Arabic and pseudo-language tests and BookingSetupUITests 12/12 green; docs/agent-notes/w5-ls1.md |
