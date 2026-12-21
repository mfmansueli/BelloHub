# Next session: everything left to build and improve (written 2026-12-08)

The owner will start a new session when the weekly tokens renew. This file is the single entry point. Read it first, then the plans it links. Reply to the owner in pt-BR; repo artifacts stay in English.

## Kickoff prompt (the owner pastes this)
> Leia /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/docs/plans/NEXT-SESSION-2026-12-08.md e siga a ordem. No máximo 2 agentes ao mesmo tempo. Me avise o progresso (feito/total e previsão).

## Where things are (branch, worktree, tip on 2026-12-08)
| What | Branch | Worktree | Tip | Plan / resume |
|---|---|---|---|---|
| Master list, this file | flow/forms | w16-forms | 2d245b2ef | docs/plans/master-plan-2026-12-07.md |
| MD, multi-device + simpler recovery | fix/import-save | w32-import | 159053517 (D216 WIP) | docs/plans/multi-device-2026-12.md › "Resume here" |
| FI, faithful form import | flow/form-import-fidelity | w34-form-import | 87eaa1dd3 (kit WIP) | docs/plans/form-import-fidelity-2026-12.md › "Resume here" |
| Forms & consents canvas, APPROVED 2026-12-08 | design/forms-flows-canvas | w36-forms-canvas | ac47cf285 | docs/plans/forms-flows-build-2026-12.md (phases P0–P8, D217–D231) |
| Cleanup plan | plan/cleanup | w33-cleanup | fccf6d592 | docs/plans/cleanup-2026-12.md |

Canvas: https://claude.ai/artifact/Px7ybWUWqqMqcf5HteGkx4 (the current account; the old one was 7UeVGwbtjM7Ei9jJXqZeDF) (source design/prototype/formularios-fluxos-2026-12). Build from the simplified flow (group 0). The "Removidas" appendix is out of scope.

## Order of work (max 2 agents at a time, opus high, each in its own worktree; agents never push or deploy)

### 0. Done on 2026-12-08 (new account, on flow/form-import-fidelity)
- **P0.2:** "Em branco" in Pedir assinatura opens the consent editor (3330fecf3).
- **P0.3:** iCloud files are read through NSFileCoordinator (CoordinatedFileReader, 60 s timeout), with the new key formImport.error.needsInternet in 14 locales. The key is a draft and needs the copywriter pass (a74cc43df).
- **MD step 1:** D216 is finished, reminderGivenUpInAlerts is back on, and 62/62 targeted tests pass (fix/import-save 570c6604d, 2f52589c9). MD resumes at step 2.
- **MD steps 2+3:** notification choices, check-in reminders and AI preferences are vault-only (one per account, live sync); the permission stays per device; unit tests 37+15+18 pass (fix/import-save d1bf9b14f..5a10b2009). The 15 UI tests that touch those settings pass.
- **MD step 4:** the one-owner sweep is done. remindersReady skips what she decided in Alerts, the dead AgendaDigest.remindersToSend is gone, and the app has no widgets or icon badge (90603f1c4, 15faa3a50). MD step 5 is done: the time zone list is filtered by the business country in the setup and in Language and region; the go-online minimums were already in place (61ff3f55e, 7fad33760, 1a30f7199). The time-zone notice was changed with the owner's yes (58e152eae). MD resumes at step 6 (key steps).
- **P0.1:** the health row opens a new detail (Enviar → send sheet with the health form chosen; "Perguntas que você pede" → FormTemplatesView, retitled). Targeted 17/17 (flow/form-import-fidelity ..ec9986158). Preencher aqui and the counts wait for P4. Zero warnings must be confirmed by the next build.
- **D206 + D208:** the client photo gets one record across iPhones. A second photo, or a phone-only match, waits in Alerts ("Use the new photo?" / "Is this …?") and clears on the other iPhone too. A doubled client gets one quiet line in Clients that opens the merge. 60 unit and 4 UI tests pass. 4 strings need the copywriter, who must align the Merge label from D211 (fix/import-save, 6 commits).
- **S5, W4, L3 (part):**
  - S5: an old answer refused by the server now shows the other device's result ("Already answered on your other device").
  - W4: one "Bello Hub" Apple calendar and one copy of each visit across devices.
  - L3: the delete-account confirmation says that every connected device is erased. Waiting for the owner: a count of connected devices (server) and an "erased on another device" notice (new screen).
  - fix/import-save, 8 commits.
- **FI import:**
  - Vision now reads each page in two overlapping halves, so lines are no longer skipped.
  - Acne scan from 0.69 to 0.82; case 05 from 0.84 to 1.00 (Sim/Não/Não sei header becomes choices, circles ignored); case 04 from 0.95 to 1.00; fillable acne still 114/114 (42ad23819..26e4f7617).
  - Then: the acne scan went from 0.82 to 0.92, C1 headings from 0.17 to 1.00, questions 117 of 114 expected; options stay with their question.
  - Left on the scan: the stool-type grid with no boxes, options with no mark between them, and one extra options line.
- **MD verification:** Fast 5786/0 and check-warnings zero on fix/import-save (76a4c34be fixes a false hit in check-privacy).
- **Installed** the fix/import-save build (tip after cbfbfb53b) on Mansuelli 15 Pro and 18 Pro Max, 2026-12-08 21:26.
- **Ship step 1:** FI is merged into fix/import-save (92cc70b1b). Fast 5802/0, zero warnings. The merged build is installed on all 3 iPhones (2026-12-08 22:13).
- **Copy pass:** all 79 new keys are rewritten in 14 locales; the Merge word matches D211; checks pass (107456703). The translator mark is left in PROGRESS.
- **Web tests:** unit 3322/0; Playwright 691/1 with flaky failures only (Bk-8 slot wait, Bk-6 WebKit offline, Arabic axe before paint), none caused by the branch.
- **2026-12-09:**
  - L3 is done: the device count from previewAccountDeletion (server, to deploy) and the "Erased on another device" screen (D217).
  - The flaky web tests are fixed (Playwright 692/0).
  - Forms build P1 started on flow/forms-p1 (worktree w37-forms-p1). The forms plan's D-numbers shift, because D217 is now L3.
- **Still open:**
  - The iCloud check on a real iPhone, in an owner session.
- **FI kit:** no admin lines leak any more. Case 05 jpg went from 0.68 to 0.84 and case 10 from 0.45 to 0.61, and the acne score stays 114/114. Deterministic continuation joins (32ad4bb2d, b0bc588dd).
  - Still open:
    - trace the 4 acne questions that are lost elsewhere in the scan;
    - 05: the Sim/Não/Não sei header and the circles;
    - 10: the consent path;
    - the on-device AI run.
- **Fixed:** the flaky addDocument helper (ConsentByLinkUITests 4/4 twice). The unused FormImportReview.alreadyKnown is removed. The stale FormImportViewModelTests.questions() is fixed. All on flow/form-import-fidelity 3ad27a1ae..6ca422844.

### 1. Finish the two stopped agents (in parallel)
**MD (w32-import).** Resume from "Resume here":
1. Fix and re-enable `reminderGivenUpInAlerts`; run `test.sh fast` and `check-warnings`; write the D216 row.
2. Notification prefs, vault-only.
3. AI prefs and check-in reminders into the vault.
4. One-owner sweep (the NotificationPlanner remindersReady count, badges, Today cards, widgets) and its rows in the risk map.
5. D215: business country and time zone, explicit; go-online minimums (address for own place or mixed; country + area for home visits; Go online leads to the first missing item); screenshots.
6. Key steps: account fingerprint on the server, new device approved by the old one (code + Face ID), optional recovery key in Apple Passwords. iCloud Keychain is the normal path (the 12 words are already gone, D203).
7. S5, L3, W4 from the risk map.
8. D206: client photo offer and "Is this …?" in Alerts.
9. D208: the doubled-client notice.
10. Install on both Mansuelli iPhones.

**FI (w34-form-import).** Resume from "Resume here":
1. iCloud Drive files fail to open ("Não foi possível abrir", owner video 2026-12-07). Read through NSFileCoordinator, which downloads first, with progress ("Baixando do iCloud…") and an honest offline message. Fix it in EVERY file importer: the build plan's P0 lists 6 places. Do it once, here, and tick it off in P0.
2. Remove the unused "already known" flag.
3. The kit's consent path, the suggested kind, provenance in the review, the device AI run (15 Pro), end to end, D-rows, screenshots.
4. Fix the FormImportKitTests admin leak on case 05 (jpg) and case 10.
5. The 2 acne continuation lines.
6. The builder's Add menu (Signature, Section) and Add at the end of the review are now part of the forms build P2. Don't build them twice.

### 2. Ship round 1 (MD + FI)
**Done 2026-12-09:** full verification green; deployed to bello-hub (tag deploy/prod/20261209-155651; both tags pushed); PR #28 (fix/import-save → main) waiting for the owner's merge. flow/forms-p2 (P1 + P2 + fix/import-save, merge 39731fb7c) installed on the 3 iPhones. Open bug: the owner's iCloud PDF through the P2 "Do seu próprio formulário" › Arquivos ends in "Não foi possível abrir" (unreadable, not needsInternet); agent ad69883b34b70832d is on it in w39-forms-p2.

1. Merge FI into MD.
2. Copywriter, then translator, over the new strings (multi-device.json, fix-import-key.json, w10-form-import.json, web cl10).
3. Run `test.sh full` + `audit`, `test-web full`, `test-firebase all`, and `check-warnings`.
4. Deploy server + web. The deploy MUST include FI, or the raised form caps roll back. It needs a clean tree; tags go under deploy/prod/<UTC>.
5. Push the old tag deploy/prod/20261207-195928.
6. Install on the 3 iPhones (iago Lima, Mansuelli 15 Pro, Mansuelli 18 Pro Max).
7. Open the PR to main; the owner merges.

### 3. Forms & consents build (approved canvas)
**Status 2026-12-10 07:25:** flow/forms-copy (w40) has P0–P7, the consent seen mark, the copy and translator passes for P1–P7, the small fixes, and the flaky test fix (342092882). flow/forms-p8 (w43) has P8 and P9 in progress. W9 (prefill by link) is held at design: privacy, the owner decides. The multi-device step-6 canvas is being drawn in w44 (design/multi-device-keys-canvas). Endgame:
1. P9 merges forms-copy.
2. Copy and translator passes on forms-p8/p9.
3. Full, test-firebase all, full Playwright and check-warnings on the merged tree.
4. The owner deploys via `!`.
5. Install on the 3 iPhones.
6. The owner session: P4's 6 device checks, the W9 decision, the chip words (Aguardando/Expirado or the canvas's Esperando/Vencido).

Installed builds are ahead of prod: consent links, "opened" and the home-visit address fail until the deploy.

**Status 2026-12-10 01:20:** flow/forms-copy (w40) holds P0, P1, P2, P3, P5, P6 and P7, the home-visit address, and the copy passes for P1, P2 and P5. Fast: 5906 passed, 0 failed. Installed on the 15 Pro and the 18 Pro Max. "iago Lima" disconnected, so it needs a reinstall. P4 is in progress on flow/forms-p4 (w42). The follow-up making a signed consent "To review" until seen is being built in w40. Next: merge P4, then ONE copy and translator pass over forms-p3/p4/p6/p7 (app and web), then P8, then the owner session (orientation, Face ID, client mode). Release order: server, then web, then app (deploy needs the owner's ok after the merge). Not deployed yet.

**Status 2026-12-10 09:00:** the integration branch is now **flow/forms-p8 (w43)**, HEAD 209122e38. It holds P0 to P9 and every flow/forms-copy fix (merged at 209122e38). P9 shipped F8a (send several from the record), F6 (services that suggest a consent), Update here, W8b answeredAt and W7f/W7g (the client's own PDF copy). W9 prefill by link is NOT built: proposal D253 waits for the owner, and the shipped default is "by link only what changed, prefill only in person". In progress: the copywriter pass on forms-p8/p9 (app + web drafts), then the translator; the FormSendUITests WhatsApp test that fails since P8 (fix in w45-formsend-fix, branch fix/formsend-whatsapp); test-firebase all. Then: merge the fix, Full, Playwright full, check-warnings, the owner's deploy command, install on the 3 iPhones. Multi-device step-6 canvas published for the owner: https://claude.ai/artifact/Kzu3R8M1m28REvThPdfSTq (source w44-md-canvas design/prototype/aparelhos-chaves-2026-12, 5 open questions in docs/plans/multi-device-keys-canvas-2026-12.md).

**Status 2026-12-10 09:55:** flow/forms-p8 (w43) at ac18d8d8a holds P0-P9, the copy + translator passes for P8/P9 (6ea36d863, b7c32f0b4, LANG-57/58, Italian follow-up photos = "foto del risultato"), the WhatsApp send fix (abe7d8057: no link-ready flash before her chat) and the web first-load fix (7f8cc7424: 84.7 KB to 76.2 KB, manage/portal pages lazy). test-firebase all passed (1215 unit, 589 rules/use cases, 19 transport); test-web full 715/0. Full + check-warnings running. Next: owner's deploy command (server, web, app), install on the 3 iPhones, PR.

Follow docs/plans/forms-flows-build-2026-12.md:
- P0 bugs (health row opens its detail; "Em branco" in Pedir assinatura opens the consent editor; iCloud, done by FI);
- then P1 + P5;
- then P2 + P3 (P2 shares files with FI, so start it after FI is merged);
- then P4 + P6;
- then P7 + P8.

Corrections already applied to the plan:
- links keep 30 days (FORM_LINK_DAYS unchanged);
- D216 is used by MD, so new rows start at D217.

### 4. Home-visit address at booking (approved 2026-12-07)
Branch flow/home-visit-address. The brief is in docs/plans/form-import-fidelity-2026-12.md: required or both ways, country-aware fields, a gentle out-of-area note, sealed end to end, "Open in Maps" in the app, updated on reschedule. It shares the booking page with P7, so build it with or right after P7.

### 5. Cleanup (docs/plans/cleanup-2026-12.md)
Only after the owner's "ok" (he said Wednesday) and his B answers, and after MD and FI are merged. Recommended answers:
- B1: caps, done by FI;
- B2: keep the portal;
- B3: remove the old functions after v1;
- B4: keep the AI code;
- B5: archive the handoff files.

No migrations or compatibility paths: the app is not launched, and all data is test data.

### 6. Leftovers
- FormsReviewUITests skip themselves (XCTSkip) in the 2026-12-10 runs, so the review screen has no running UI test. Find the precondition that is missing and make them run.
- Import reading bar: on the device (2026-12-09, 20:12) the label read "0%" at the "resolving" stage while the bar was about a third full. The bar probably animates back to 0 when the stage changes. Make the progress monotonic across stages (one overall fraction), or reset without animating. Small, with the next import touch.
- The new import notice ("hasn't finished syncing with iCloud…", 418f5ea9d) is only in the form import. The client import and the consent document import still show the generic error: give them the same notice. The copy needs the copywriter.
- import-diag.txt is left in the app's caches on "iago Lima iphone" (harmless; iOS may purge it).
- Web: a link that opens straight on /m/<token>/rebook or /p/<token>/rebook now fetches the token-pages chunk before its data (one extra round trip behind the skeleton, 7f8cc7424). Start the chunk and the data together.
- Copy: Register visit says the health form needs an "update", the appointment screen's preVisit.form.due says "review"; align them in the next copy pass. The tr/ar in-person PDF footer must change together with the F6 sealed-copy footer (tr "adlı kişinin").
- HealthAudit at AX5 in de/hi;
- 178 old catalog link gaps;
- the Arabic AX5 Message button (check with VoiceOver);
- motion ideas, only when the owner picks.

## Decisions taken by default (record D-rows; the owner can change them)
- "Só salvar" on the old I6: gone with the simplification. Saving lands on the detail.
- F1 drops its "···" button (archived items have their own section).
- The selfie returns straight to W7 with no "Usar foto" screen; she redoes it from the thumbnail.
- D200 is replaced: booking never asks for a signature (memory project-consent-at-visit).

## Owner sessions (book a time with him first; batch every step that needs his hands)
1. **After MD:** on the two Mansuelli iPhones, give up an Alerts suggestion on one and check that it clears on the other; then check the page slug and state, the client photo, and the device-approval flow (Face ID).
2. **After forms P6 (~45 min, his iPhone + an Android):**
   - a real iCloud file and a real paper;
   - in-person mode in landscape with Face ID;
   - direct WhatsApp;
   - camera denied and signing on Android and on iPhone Chrome;
   - the "opened" status of a link.

## Rules that stay in force
- CLAUDE.md.
- Only scripts/ builds; one xcodebuild at a time.
- Commit before long tests.
- Zero warnings.
- Copy goes through bellohub-copywriter, then bellohub-translator.
- Canvas first for any new UI.
- Never claim a fix works without exercising its path.
- Production is bello-hub:
  - verified work may be deployed;
  - no data deletes without his yes;
  - never App Check enforcement;
  - never touch bello-hub-c6f5b.
- Install only on physical iPhones (not the iPad); never erase app data on them.
- Don't delete the owner's untracked files:
  - .codex/
  - reports/
  - research_notes/
  - docs/agent-notes/owner-pro-testing-completion-2026-11-30.md
  - docs/plans/*-Claude-Code-prompt.md
  - docs/plans/international-phone-input-*.md
- Round end: `scripts/clean-worktrees.sh`, then delete the scratch files.
