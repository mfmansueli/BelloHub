# Release checklist (v1, 2026-12)

Drafted in W8 (R2-07) from docs/14-HUMAN-TASKS.md, docs/13-TESTING-QUALITY.md, docs/plans/master-build-plan-2026-12.md
§2 W8 and §6, and the owner's final session (docs/plans/owner-final-session-2026-12.md). One pass, in order, on the
release candidate: the head of the stacked W2–W8 branch once every lane is merged. The App Store steps wait until
January 2027 (owner decision, launch in January): they are listed apart at the end and are **not** part of this release.

👤 = needs the owner's hands or his yes. 🤖 = Claude Code. Tick each box with the commit, run or date that proves it.

## 1. Code and tests (🤖)
- [ ] Every lane merged into the release branch; `git status` clean; `merge-strings.py --prune` leaves nothing.
- [ ] Copywriter review and translator sweep done for every string added since the last pass (14 localizations, no
      hand-edited xcstrings).
- [ ] `scripts/test.sh full` green (unit, then the functional UI tests on two clones).
- [x] `scripts/test.sh audit` once (R2-06): the `*AuditUITests`, `CommonTasksAccessibilityUITests`,
      `LargerTextUITests`, `LocalizationScreenshotUITests`, `IPadCompatibilityUITests`; SPD-2, HealthAudit AX5 de/hi,
      Arabic AX5 Message button, A11Y-02 rest, A11Y-04 fixed or recorded. W8 (feat/w8-audit, 2026-12-13): one Audit
      run on two clones (test-Audit-20261212-225732, 46 passed, 7 failed), then the failed classes re-run with the
      fixes (test-Audit-20261213-070619: 16 passed, 11 failed of 27; the last fixes checked in one targeted run). What
      stays open is in docs/flows/backlog.md (SPD-2, A11Y-02, A11Y-04) and docs/plans/accessibility-findings.md
      ("W8 run").
- [ ] `scripts/test.sh snapshots` (every card and row, 14 localizations × themes × text sizes × widths).
- [ ] `scripts/check-warnings.sh`: zero warnings for simulator, device and Release, test targets included.
- [ ] `scripts/check-project-settings.sh` and `check-privacy.sh` pass (SEC-31 line-level DEBUG check included).
- [ ] Release compiles with no DEBUG data: no seeding, no `-ui*` hook, no local override outside `#if DEBUG`.
- [ ] R2-05 re-check: `SettingsAppNameTests` holds the iPhone names of the Settings app from the iOS 27.0 runtime;
      if the release iOS (27.2 or later) renames the app, update the table and the 14 lines with the copywriter.
- [ ] SEC-35: firebase-ios-sdk on the newest release at least two weeks old; `PrivacyInfo.xcprivacy` of each Firebase
      product still listed; then `full`.
- [ ] `PrivacyInfo.xcprivacy` matches `docs/store/app-privacy.md` (no new data type, no new required-reason API).
- [ ] DESIGN.md, docs/flows (every row of a removed screen gone), docs/PROGRESS.md "RESUME HERE" current.

## 2. Server and web (🤖 checks, 👤 deploys)
- [ ] `scripts/test-firebase.sh all` and `scripts/test-web.sh full` green (the web's `npm audit --omit=dev` gate
      and the shipped-files check are part of it, SEC-34).
- [ ] SEC-36: one functions run on Node 22 (👤 installs Node 22 or says which tool to use).
- [ ] The deploy point is written in the PR: what ships (MD server W1, page preview D280, F web D281–D282, the
      cancelled-link page, the W6 rules) and what is deleted.
- [ ] 👤 B3: remove the D59 functions after v1? A function deletion needs his explicit yes.
- [ ] 👤 The one deploy, from a clean worktree at `origin/main`: `scripts/deploy-firebase.sh prod all --yes`.
- [ ] 👤 A DNS record for the AutoFill-only host that serves `apple-app-site-association` (security review 2026-12-11).
- [ ] After the deploy: the booking page, a booking, the confirmation e-mail (Gmail and Outlook, not in spam) and a
      push on his iPhone, end to end on production.

## 3. Release candidate on the iPhones (👤, one session booked first)
Before it: `brctl quota` on his iPhone (iCloud nearly full) and a duplicate file for the iCloud import.
- [ ] Install the Release build on the three iPhones (`scripts/run-device.sh`).
- [ ] Two-iPhone approval (W6): the new iPhone asks, the other shows the same 6 digits, Face ID approves; "It's not
      me"; remove a device (local drop only); the recovery key saved through AutoFill (Passwords).
- [ ] Forms device checks (P4, P6): iCloud file, paper, landscape and Face ID signature, WhatsApp hand-off, Android
      camera and signing, the "opened" status; the boards no simulator reaches (A21a, A27, A29a, A29c, F9d, F15b,
      camera, filters).
- [ ] Booking page preview (BB11) on his real page.
- [ ] H19: performance budgets (2,000 clients, the week with about 80 visits, 200 photos under 250 MB, cold start
      1.5 s, 12 MP save 800 ms); iPhone Calendar (More > iPhone Calendar, D324: show appointments, hide names);
      Face ID and the lock grace period; the camera in the treatment flow; contacts and CSV import; a push for a web
      booking; a time-zone change; a sandbox purchase and Restore purchases.
- [ ] **VoiceOver, Voice Control and Switch Control before every release** (R2-07, the promise of
      `legal/accessibility-statement`): H23 steps 1 to 13, in `en` and `pt-BR`. Findings fixed or written into the
      statement's known limits (a new version under `legal/accessibility-statement/`).
- [ ] Device checks still waiting: R4-01 (snapshot with a sheet), JOURNEY-03 (alerts while closed), H23 step 13 /
      DV-01, `import-diag.txt`.
- [ ] Findings go to docs/PROGRESS.md; one fix batch, one re-run of what was fixed.

## 4. Owner's answers and duties (👤)
- [ ] Cleanup B answers: B2 portal (keep), B4 AI code (keep), B5 handoff files (archive).
- [ ] Breach plan (H18): who is on call, where the private incident log lives.
- [ ] Resend (H7): the DPA accepted, `mail.bellohub.app` in the EU region.
- [ ] Monitoring alerts and budget levels in the Firebase console (H4 "Monitoring").
- [ ] His yes for removing the test data before launch (H4 "Test data before launch"; no users yet).

## 5. Close
- [ ] One PR for the wave, never pushed by an agent without the coordinator; the deploy point in it.
- [ ] `scripts/clean-worktrees.sh`; simulator clones gone; temp files outside the repo deleted.
- [ ] docs/PROGRESS.md and docs/flows closed out; memory updated.

## January 2027: App Store (not in this release; owner decision)
Nothing here starts before January 2027, and each step needs the owner's yes.
- [ ] CloudKit schema to Production (H2; before the first TestFlight build), then the first TestFlight build and the
      push check on it (H4 "Push on a TestFlight build"); internal group with the owner and Mateus.
- [ ] App Privacy answers in App Store Connect exactly as `docs/store/app-privacy.md` (no API; H14).
- [ ] Refresh `docs/store/*.md` on the release candidate: step 6 of the kept ST-01 block still says More ›
      Integrations, which became iPhone Calendar (D324).
- [ ] Paste the 1.0 listing (`docs/store/*.md`) only when the release candidate is the build under review; screenshots
      per language from `LocalizationScreenshotUITests`.
- [ ] The Pro subscription description (13 locales) still says "Unlimited client registrations"; proposed: "Unlimited
      clients and your own forms" (copywriter).
- [ ] App Review notes: the paywall path, the sandbox purchase, and that the vault's iCloud copy is sealed with a key
      Apple does not have (H16 item 5, App Review 5.1.3(ii)); the individual account (D191a, 5.1.1(ix)).
- [ ] Accessibility Nutrition Labels declared at 1.0 (H23 evidence, OW-05).
- [ ] Markets opened (H15, docs/16-MARKETS.md) and the EU trader data shown (H16).
- [ ] Submit for review.
