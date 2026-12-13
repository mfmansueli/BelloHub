<!-- RESUME HERE -->
- **2026-12-13: waves W2–W8 of the master plan are built and merged on feat/w3 (one PR to main; D270–D357).** What the owner still does is in docs/plans/owner-final-session-2026-12.md (deploy, AutoFill host and DNS, two-iPhone approval, new legal version, B3). Nothing for the App Store before January 2027. The leftovers are listed at the top of docs/plans/master-build-plan-2026-12.md.
- **2026-12-10: the plan of record is docs/plans/master-build-plan-2026-12.md** (waves W0–W8, 2 agents). Resume at its first unchecked box. The dated lines below are history; their "pending" passes are either done (forms P0–P9 shipped, PR #29, deploy 20261210-105855) or listed in that plan.
- 2026-12-09 (flow/forms-p2, w39-forms-p2): forms plan P2 "Apple Intelligence" built (D225, D226; progress list at the top of docs/plans/forms-flows-build-2026-12.md): the paper door is a native menu (Scan, Photos, Files), the review is the editor (Type picker suggested by rules, paper snippets, Not used, Add with Section and Signature, also in the builder), a paper consent read verbatim into the consent editor (Scan paper, From a file, Words to check, Found on the paper, not copied), save lands on the detail. **Copywriter + translator pass pending** on Config/Locale/strings/forms-p2.json (`ai.menu.scan`/`photos`/`files`, `formImport.kind.label`/`form`/`suggested`, `formImport.add`/`.hint`, `formImport.unused.title` (plural count)/`hint`, `formImport.review.source`/`sourcePage`, `formBuilder.tile.section`/`signature`, `consentScan.*`: scan, file, check, check.words (plural), keep, words.title/hint, found.title/name/signature/initials/date); removed `formImport.kind.title`/`questions`/`*.detail`, `formImport.leftOut.title`, `formImport.continue`, `formImport.read.scan`/`pages`/`lines`. Left: the record's "From paper" door (F7), initials per page in consents (P3).
- 2026-12-09 (flow/forms-p5, w38-forms-p5): forms plan P5 "Web" done on the branch (D223, D224; progress list at the top of docs/plans/forms-flows-build-2026-12.md). **Copywriter + translator pass pending** on the web keys drafted in 14 localizations: `cl10.part`, `cl10.parts` (plural), `cl10.offline`, `cl11.version`, `cl11.answered.title`/`text`, `cl11.missing` + `.name`/`.relation`/`.agree`/`.signature`/`.selfie`, `cl11.redo`, `cl11.sign.row`/`rowHint`/`rowSelfie`/`ready`/`done`/`turn`, `cl11.selfie.row`/`ready`, `cl11.camera.title`/`intro`/`iosSafari.1`/`iosSafari.2`/`iosApp.1`/`iosApp.2`/`android.1`/`android.2`/`generic`/`app`/`appNote`; changed `cl11.selfie.only`; removed `cl11.selfie.retake`, `cl11.selfie.denied`, `cl10.start`, `cl10.justYou`. The Hindi chunk is at its 15 KB gzip budget (15354/15360 bytes): several hi strings were shortened (`cl11.selfie.sealed`, `cl11.sealed`, `cl10.sealedNote`, `cl10.req.auth.text`, `cl11.phone.text`, `cl11.selfie.whyGuardian`, `cl11.sign.turn`, `cl11.camera.generic`); the copy pass must keep hi within it (or raise the budget). Left for P6 (server): W8a name + WhatsApp on a cancelled link, W8c name on an expired one, W8b signed date, W9 prefill; W7f/W7g.
- 2026-12-09 (flow/forms-p1, w37-forms-p1): forms plan P1 "Organization" built (D218 to D222; D217 is L3's): More › "Forms and consents" with subtitle, F1 (two create buttons + paper door with the `apple.intelligence` symbol, sections, search in the bar, empty state), the gallery with Blank first and the profession filter, one detail with Send + Usage + Edit + "See it as your client does" (forms, consents, health form), "Who is it for?" that sends at once and a record send with no "To" row, the sheet closing once her chat opened. Progress list: docs/plans/forms-flows-build-2026-12.md "P1 progress". **Copywriter + translator pass pending** on Config/Locale/strings/forms-p1.json (more.row.forms.subtitle, forms.create.form, forms.create.consent, forms.empty.form.hint, forms.section.forms, forms.section.consents, forms.section.drafts, formTemplate.filter.all, forms.detail.usage(.answered/.signed/.waiting/.expired), forms.detail.seeAsClient, formSend.who.title, formSend.who.note) and the new value of `more.row.forms` (s4-tags-record-template.json). Left: F8a multi-pick "What", consent templates (A20b), Versions/Suggested on F6 (P3/P8), Fill in here (P4).
- 2026-12-08 (fix/import-save, w32-import): L3 finished (D217): delete confirmation names her device count (server `previewAccountDeletion.devices`, not deployed) and "Erased on another device" on the other device. **Copywriter + translator pass pending** on `account.delete.confirm.devices` (plural), `deletedElsewhere.title`, `deletedElsewhere.message`, `deletedElsewhere.done` (Config/Locale/strings/multi-device.json; drafts by the implementation agent).
- 2026-12-08 (fix/import-save, w32-import): ship-round copywriter pass over this branch's new keys, English master first, every localization adapted: multi-device.json (D209 visit conflict, D211 copies, D206, D208, S5, L3; the D209/D211 rows were English in every language), fix-import-key.json (D201 key mismatch, import errors), go-online-minimums.json (D215), w10-form-import.json (fixes: fr feminine badge, tr client word, Arabic commands, de short imperatives, id tautan), `formImport.error.needsInternet`, `formTemplates.askTitle`/`askHelp`, web `cl10.details` (the field frame already adds "optional") and ar `cl10.signed`. check-strings --final and web i18n pass. **Translator pass pending** on all of them (rule to record in docs/07: the merge verb of D208/D211 is the client merge screen's, and "Keep both" agrees with "copies").
- 2026-12-08 (fix/import-save, w32-import): multi-device rows S5 (stale request answer), W4 (calendar twice) done, L3 half done (proposal in docs/plans/multi-device-2026-12.md Resume here). Copywriter pass done (ship round, 2026-12-08); **translator pass pending** on `inbox.answeredElsewhere`, `account.delete.confirm.otherDevices` (Config/Locale/strings/multi-device.json).
- 2026-12-08 (fix/import-save, w32-import): D206 (client photo in Alerts) and D208 (doubled-client line) built. Copywriter pass done (ship round, 2026-12-08: `duplicates.merge` is the client merge screen's verb in every language and `clients.doubled.message` uses that same word); **translator pass pending** on `alerts.photo.message`, `alerts.photo.likely`, `clients.doubled.line`, `clients.doubled.message` (Config/Locale/strings/multi-device.json).
- 2026-12-08 (flow/form-import-fidelity, w34): forms-flows P0 item 1 done: the health row opens its detail (`Screens/Forms/Health/HealthFormDetailView`, route `.healthDetail`) with Send (send sheet on the health form) and "Questions you ask" › FormTemplatesView (retitled). "Fill in here" and usage counts left for P4 (no in-person path yet). Copywriter pass done on `formTemplates.askTitle`, `formTemplates.askHelp` (ship round; they were only in the catalog, now authored in s4-health-forms.json, where `formTemplates.subtitle` was removed); **translator pass pending**. Tests: FormsHost, HealthFormDetailViewModel, SecondaryTextFit, FormTemplatesUITests 17/17.
- 2026-12-08 (flow/form-import-fidelity, w34): forms-flows P0 items 2 (Blank in Ask for a signature opens the consent editor) and 3 (iCloud files downloaded before reading, CoordinatedFileReader). New key `formImport.error.needsInternet`: copywriter pass done (ship round); **translator pass pending**. Not done: P0 item 1 (health row detail); client import and consent file show their existing "could not open" message when offline.
- 2026-12-09 (fix/import-save, w32-import): translator ship-round pass on the branch's new keys (multi-device, fix-import-key, go-online-minimums, w10-form-import, f5, s4 health form detail, L3, web cl10), 14 localizations: LANG-52 in docs/07 §4.21 (pt-BR device is aparelho; merge is the client merge screen's verb; Keep both agrees with copies; a service's time is its duration; where she sees clients keeps its row's words; ar no verb before a client's name; hi/ar quote screen names; web cl10.details takes cl4.details's noun), glossary rows "device" and "merge", LANG-52 checks in scripts/check-strings.py. check-strings --final, web i18n and the string suites (SecondaryTextFit, NavigationTitleFit, AppLocalization, StringCapitalization: 14/14) pass.
- 2026-12-08 (fix/import-save, w32-import): L3 finished (D217): delete confirmation names her device count (server `previewAccountDeletion.devices`, not deployed) and "Account deleted on another device" on the other device. Copywriter pass done (2026-12-09: English master first; the count line takes the voice of `account.delete.confirm.otherDevices`, the title the glossary's delete verb, the line says what goes from this iPhone; "Got it" as `alerts.mailbox.imported.done`); translator pass done (2026-12-09, docs/07 §4.21 LANG-52) on `account.delete.confirm.devices` (plural), `deletedElsewhere.title`, `deletedElsewhere.message`, `deletedElsewhere.done` (Config/Locale/strings/multi-device.json).
- 2026-12-08 (fix/import-save, w32-import): ship-round copywriter pass over this branch's new keys, English master first, every localization adapted: multi-device.json (D209 visit conflict, D211 copies, D206, D208, S5, L3; the D209/D211 rows were English in every language), fix-import-key.json (D201 key mismatch, import errors), go-online-minimums.json (D215), w10-form-import.json (fixes: fr feminine badge, tr client word, Arabic commands, de short imperatives, id tautan), `formImport.error.needsInternet`, `formTemplates.askTitle`/`askHelp`, web `cl10.details` (the field frame already adds "optional") and ar `cl10.signed`. check-strings --final and web i18n pass. Translator pass done on all of them (2026-12-09): the merge-verb rule (D208/D211 say the client merge screen's verb, "Keep both" agrees with "copies") and the rest are LANG-52 in docs/07 §4.21, with checks in scripts/check-strings.py and glossary rows "device" and "merge".
- 2026-12-08 (fix/import-save, w32-import): multi-device rows S5 (stale request answer), W4 (calendar twice) done, L3 half done (proposal in docs/plans/multi-device-2026-12.md Resume here). Copywriter pass done (ship round, 2026-12-08); translator pass done (2026-12-09, LANG-52) on `inbox.answeredElsewhere`, `account.delete.confirm.otherDevices` (Config/Locale/strings/multi-device.json).
- 2026-12-08 (fix/import-save, w32-import): D206 (client photo in Alerts) and D208 (doubled-client line) built. Copywriter pass done (ship round, 2026-12-08: `duplicates.merge` is the client merge screen's verb in every language and `clients.doubled.message` uses that same word); translator pass done (2026-12-09, LANG-52) on `alerts.photo.message`, `alerts.photo.likely`, `clients.doubled.line`, `clients.doubled.message` (Config/Locale/strings/multi-device.json).
- 2026-12-08 (flow/form-import-fidelity, w34): forms-flows P0 item 1 done: the health row opens its detail (`Screens/Forms/Health/HealthFormDetailView`, route `.healthDetail`) with Send (send sheet on the health form) and "Questions you ask" › FormTemplatesView (retitled). "Fill in here" and usage counts left for P4 (no in-person path yet). Copywriter pass done on `formTemplates.askTitle`, `formTemplates.askHelp` (ship round; they were only in the catalog, now authored in s4-health-forms.json, where `formTemplates.subtitle` was removed); translator pass done (2026-12-09). Tests: FormsHost, HealthFormDetailViewModel, SecondaryTextFit, FormTemplatesUITests 17/17.
- 2026-12-08 (flow/form-import-fidelity, w34): forms-flows P0 items 2 (Blank in Ask for a signature opens the consent editor) and 3 (iCloud files downloaded before reading, CoordinatedFileReader). New key `formImport.error.needsInternet`: copywriter pass done (ship round); translator pass done (2026-12-09). Not done: P0 item 1 (health row detail); client import and consent file show their existing "could not open" message when offline.
- 2026-12-07 11:10: forms wave + welcome loop (D194) ready on flow/forms; PR to main opened (owner merges). Ship tests: firebase, web, UI 392/0, check-warnings zero; unit failures fixed after (fast x3 green; WelcomeLoop sweep 0 findings). Deployed functions, hosting, rules, indexes to bello-hub (tag deploy/prod/20261207-085408; /, /help, /privacy, /accessibility, /f/ answer 200). Installed on the 3 iPhones from cd38b66df (15 Pro and iago Lima were locked: installed, not launched). Running: test.sh audit, result posted on the PR. Next: the owner tests on the iPhones; refinements batch (owner's ideas); D200 (booking consent = the most recently changed consent) for the owner's review.
- 2026-12-07 07:10 (one agent, flow/forms): the final-run list is done: final-run failures fixed (D195), roundEdge only with Increase Contrast (D196), Pro label on the import choices (D197), consent-list empty state, 12.2 Ask details if yes (D198), photo request details end to end (D199), G7 booking consent on app + web + server (D200), the prototype catalog answers every tap (build.py --check clean). Fast 5649/5650 (PolicyViewModelTests.cancelControls, the known flake, passes alone), web quick 3317, firebase all (unit 1192, rules 67 + 508, transport 19), check-warnings zero, HealthAudit 2/2 + SheetSurfaceAudit 1/1. Notes: docs/agent-notes/final-tests-2026-12-06.md "Follow-up 2026-12-07". Not deployed.
- 2026-12-06 17:45 (one agent): F6 merged into flow/forms. It adds: New consent (also shown while she has no form yet), a consent made from an imported paper (FormImportView onConsent), Ask for a signature, the signed copy, ConsentByLinkUITests 3/3, and the docs/06 minors line. Overnight failures fixed (docs/agent-notes/overnight-tests-2026-12-06.md "Fixes"), among them an app bug: opened on Alerts, the send queue used the starter Mon-Fri week (RootView now loads her week). The PDF/CSV export has "No result noted"; 12.2 has the Required switch. Fast 5612 passed, web quick 3308 passed. Left: HealthAudit at AX5 in de/hi (the patch sheet's pinned header covers the result grid, design call); "Ask details if yes" (needs a web detail field and an answer shape); photo-suggestion details in the request text (wire change to FormPhotoRequest plus server contract, deploy first); online-booking consent step G7 (app, web and server); 178 old catalog link gaps; translator pass on the f4, f5 and f6 keys and on the new keys.
- 2026-12-06 02:20 (PAUSED, owner: session out of tokens; only token-spending work stopped): flow/forms (w16-forms) tip has F1, F2, F3 A+B (+ follow-ups), F4, F5, F7 A+B, legal 2026-12-2 (drafts D40, lawyer points in legal/STATUS.md 20-23), the English copy passes on f1/f2/f7/web/legal/templates (LANG-51) and F4. A build of flow/forms was left running (scripts/build.sh). Stopped agents, work saved in their branches: F6 consents by link app side (w25-f6, flow/forms-f6, last 00be50f0: unit tests + f6-consents.json written; to do: merge flow/forms (F4 + F5 hooks: ClientDocumentActions.askSignature, ConsentStatus.make(waitingLinks:), FormImportView(onConsent:)), the Documents parts, ConsentByLinkUITests, test-web + test-firebase for the visit on FormLink, run fast); translator pass (w26-words, flow/forms-words: app f1/f2/f7 done d7b9b0ed, WIP 38830b15 = web strings in progress; left: web cl10/cl11, Resources templates + professions, legal tick-box quotes in 12 locales, the two words of LANG-51 per language); F5 copy pass (w28-words3, flow/forms-words3: not started, f5-import.json 73 keys). Then: translator pass on f4/f5/f6 keys; fix list: PDF export "Check later" for a patch test with no result -> own key; photo suggestion details never reach the request text; 12.2 "Ask details if yes" + "Required" switches (model + intake + web); check Apple Intelligence, document camera and Word import on the 18 Pro Max. Ship: capture vs canvases, one fix batch, full + audit (+ PR #26's) + test-web full + test-firebase all + check-warnings, DESIGN.md/docs/flows, deploy web+functions+legal to bello-hub, install on the 3 iPhones, PR flow/forms -> main. Welcome canvas (2 options) still waiting for the owner's choice; refinement #1 (no 1 pt roundEdge) to build with the owner's other refinements.
- 2026-12-06 01:20: forms wave on flow/forms (w16-forms). Merged: F7 phase A, F3 phase A, F1 final (69ae8a30; web test add/add resolved: F1's file is web/test/unit/form-request-contracts.test.ts). Running (4 agents, opus/high): F2 (w21-f2, Forms screens), F4 (w22-f4, Documents + record; also wires formLinkIds into client deletion), F3 phase B (w18-f3, wire the site steps), F7 phase B (w19-f7, photo/file requests in templates). Next: F5 (import, needs F2) and F6 (consents by link, needs F1+F3), then ONE copywriter + translator pass over f1/f3/f7 keys and template/profession texts, then ship (capture vs canvases, one fix batch, full + audit + web + firebase + check-warnings, deploy, install, PR). Audit of PR #26 deferred to this wave's end. Welcome canvas (2 options, 12 s loop) published https://claude.ai/artifact/JNMV9pmDcocf4vPm34ed9s, waiting for the owner; refinement #1 (no 1 pt edge on FloatingDock, RoundActionRow, cover chips, NoticeStack; kept with Increase Contrast) decided, to build with the owner's other refinements in one batch.
- 2026-12-05 23:50: PR #26 (services, hero, segmented, record tabs 16 pt under the bar) MERGED into main (505d2f20). Overnight in w8-onboarding: `test.sh audit` (ETA ~02:15), then `check-warnings.sh` (ETA ~02:40); post both results as a comment on PR #26; a failure gets a small fix PR. Owner 2026-12-05: "amanhã vamos começar tudo que falta" -> on 2026-12-06 start the forms plan (docs/plans/forms-documents-2026-12-implementation.md) on this branch flow/forms (worktree w16-forms): F1 contracts first (1 agent), then F2/F3/F4/F7. After the audit: scripts/clean-worktrees.sh (w8-onboarding is merged).
- 2026-12-05 22:17: PR #26 (flow/services -> main) opened; owner merges. Full found 4 failures, fixed in 2100d0c9 (chooser closes after New service; LabeledValueRow; confirmationRow); fast 5455, 6 service UI classes 15/15, check-warnings zero. Installed on the three iPhones (18 Pro Max installed while locked, not launched). Running: capture testMoreBusiness (check MA-25 price row), then test.sh audit overnight; post the audit result on PR #26. Next: forms F1 on flow/forms from the tip of flow/services (plan dates moved 2 days earlier).
- 2026-12-05 20:12: fixes verified by capture (EN-53 toast above the dock, AD-04 one Glow Facial, MA-25 package price row, MA-29 add-on words); fast 5455 passed; test-web full and test-firebase all passed; deployed functions, hosting, rules and indexes to bello-hub (tag deploy/prod/20261205-190836; / and /help answer 200). Running: test.sh full (429 UI), then check-warnings, then audit. Then install on the iPhones and the PR to main.
- 2026-12-05 18:30: flow/services has everything merged (services WP1-WP4, hero D192, copy + translator pass, D193 "anti-wrinkle injections" everywhere). The app capture of the changed areas passed (5 tests, 140 pictures); compared with design/prototype/servicos-2026-12. Fix batch ab567e41: Edit visit add-ons follow "Shows with", toasts float above the FloatingDock, add-on editor words (LANG-50), Home seed duplicate, New package capture MA-25. Running: fast, then recapture of testSetupServices/testAppointments/testMoreBusiness. Next: full + audit, test-web full, check-warnings, docs, deploy web+functions, install iPhones, PR to main. Then forms F1-F7 (docs/plans/forms-documents-2026-12-implementation.md).
- 2026-12-05 14:20: flow/services now has the hero (flow/hero-light, D192) and WP4 catalog (flow/svc-catalog, 13 professions, categories, options) merged. Decisions D188-D191a recorded (forms approved; signature by finger, selfie by profession; individual App Store account first). WP1 finishing checks, then WP3 site on flow/svc-site; WP2 on flow/svc-app has 0c3ed9ae to merge, step 11 left. Forms work (docs/plans/forms-documents-2026-12-implementation.md) starts only after this batch ships. Copy pass at integration: WP4 notes (FR/IT injector names suggest a doctor; ES foot-care avoids "podóloga"; flanks, shaping only, bikini names).
- 2026-12-05 12:50: branch flow/services (w8-onboarding). Done: the squarer segmented control (D187, 6b442f75; fast 5357 passed; the UI classes SegmentedChoice/SegmentGrid/Health/RecordPhotos are re-running). Plan written: docs/plans/forms-documents-2026-12.md (forms, client photos and files, consents by link, her own paper form, all 13 professions, review). Canvases waiting for the owner: formularios-refino-2026-12, formularios-fotos-2026-12, documentos-adicionar-2026-12 (the Documents Add sheet). Owner questions Q1-Q5 are in the plan, section 3. Agents running: WP1 flow/svc-core, WP2 flow/svc-app, WP4 flow/svc-catalog, hero flow/hero-light (D186). NEXT: WP3 (site) after WP1; merge the services packages into flow/services; then the forms packages F1-F7 after the owner's answers.
- 2026-12-05 11:20: PR #25 (flow/areas -> main) marked ready at d960f501. Every test that failed in audit run 2 now passes, and fast passes (5365). Installed on Mansuelli iPhone 15 Pro (launched) and 18 Pro Max (installed, not launched: locked); "iago Lima iphone" was not connected. Merged agent worktrees w11-* removed. Open: in Arabic at AX5 the follow-up row's Message button reads as not hittable (the test now taps its point); check it with VoiceOver. NEXT: the services and professions plan (docs/plans/services-categories-2026-12.md, D180/D181): WP1 foundation, then WP2 app / WP3 site / WP4 catalog, then integration and ship. The owner merges PR #25.
- 2026-12-04 18:10: batch merged on flow/areas (send queue D176, client photo D177 app+web+server, Pro D178, reminder hour); fast 5344 passed; installed on 3 iPhones 18:07. Owner: "por hoje é só" — run check-warnings, full, audit, then open the PR to main (owner merges). NOT deployed: web/server since deploy/prod/20261202-233242 hold the photo page AND the phone input + site restyle + forms Back; owner still has to choose A (publish all) or B (photo only).
- 2026-12-04: Plan Pro canvas v4 APPROVED (one lean shared screen, D178); agent flow/plan-pro starts when a slot frees (prompt: scratchpad pro-agent-prompt.md). Owner: install on all iPhones only after the whole batch (queue + client photo + Pro).
**RESUME HERE (2026-12-04 14:30).** The owner approved the new look (D158 to D168) and delegated every decision. **The last approved canvas is the base of everything** (docs/plans/design-language.md): newest wins, compare picture by picture.

- **Branch to ship: flow/areas (w8-onboarding).** Installed on the three iPhones at 11:12 (before the round below). The ContactsImport test is fixed (flow/contacts-test merged: John Appleseed's numbers are toll-free, so the test now ticks Kate Bell and Daniel Higgins).
- **Round of 2026-12-04, owner-approved canvases (all in design/prototype/):**
  1. registrar-compacto-2026-12: lighter register screen (name + allergy in the nav bar, saved time as a short pill, one "Save changes" button when editing a finalized record, service as the first line row). DONE and merged into flow/areas (e28aab73, D172).
  2. saude-resposta-2026-12: tapping a health form opens only that answer; the "Health and consents" folder leaves the app (Documents already has everything). DONE and merged (D173).
  3. ficha-abas-2026-12: the record's four tabs keep one height (tapping a tab folds the top; short tabs leave space below; nav shows name + allergy; Call and Message join the ⋯). DONE and merged (D175). Known limit: the record opens on History and a tap on the tab already chosen cannot fold the top (the system segmented control sends no event).
  4. fundo-2026-12: Appearance in More: background Mist or Plain, and Same as iPhone / Light / Dark. DONE and merged (D174); copywriter + translator pass done.
- **Owner approved the 14:29 install (register, health answer, Appearance, record tabs, opening) on 2026-12-04, and the send queue's late-message windows.** Plan: when the queue is in, ONE pass of `test.sh full` + `audit`, the capture and the prototype publish, then the PR to main with everything (owner merges).
- **Client photo approved (2026-12-04, canvas foto-cliente-2026-12, D177):** agents on flow/client-photo-web (w9-photo-web: web + functions) and flow/client-photo-app (w9-photo-app). The web/server part needs the owner's yes before any deploy.
- **Also done 2026-12-04:** the opening animation keeps the still icon's size all through (70dab642, D165 amended, 7 tests pass).
- **Send queue approved (design only):** canvas fila-envio-2026-12 (artifact EYDXuHBeMnU9gP9bc4ZuGL): Alerts in two parts, "Para enviar" (each client's own time) then "Avisos"; reviewed cases listed in the canvas. Agent on flow/send-queue (worktree w9-queue), decision D176; then copywriter + translator, then a second install (promised about 18:30).
- **When the agents finish:** merge into flow/areas, then the copywriter + translator pass on the new strings (each agent lists them), the screen tests of the changed parts, check-warnings, then install on the three iPhones (`install3b.sh` in the session scratchpad) for the owner to test.

**Next after the owner's ok:** long tests once (`test.sh full`, `audit`), the whole capture (`prototype.sh all`, in the background), compare, publish the prototype once (artifact 2Jdm6pvEaSGNKZFTRDGZ57); docs P10.1-P10.3, F13.x, M5; fast-forward layout-tweaks, PR to main (owner merges). No deploy of web/firebase without the owner.
<!-- /RESUME HERE -->

# PROGRESS

This file is the memory across context resets. Read it first in every session; update it at the end of every stage and whenever something notable happens. Humans read it to see what happened while they were away.

**Latest resume point: `docs/agent-notes/w5-resume.md` (RESUME HERE block at the top).**

## Open questions for humans (top = most urgent)
Updated 2026-11-26 (wave 5, DC-03). The owner's list of what only he can do is `docs/14-HUMAN-TASKS.md` ("What is
left for you"); the launch questions and his answers of 2026-11-26 are in `docs/plans/wave-5.md` §7 (D77-D81).
Nothing here blocks the build; each item has a safe default in use.

1. **Firebase: `bello-hub` is the production project (D106, replaces D43, D78 and D103).** Nothing waits for another
   project. Left for the owner: the alerts, the push check on TestFlight and his yes for the test data (docs/14 item 10).
2. **Resend plan: free at launch (D77).** Paid once there are customers; monitoring watches the daily send count. Still
   open: his own booking with a Gmail and an Outlook address, and the Resend DPA (docs/14 item 12, wave 5 OW-01).
3. **iCloud sync of the vault: on in v1 (D102).** The Production schema was deployed on 2026-11-27 (H2). Left for the
   owner: the check with two iPhones (H3), before the submission.
4. **Export compliance** (sealed mailbox, HPKE): keep "no non-exempt encryption" or declare exempt encryption (wave 5 §7
   question 4).

Closed since S0: one Firebase project (production since D106); the Storage bucket (created 2026-10-08); `gh` logged in with
push access (H17); Crashlytics removed for good (docs/04 §8), crash visibility through MetricKit is wave 5 LP-04; the
support inbox stays the Appolium Labs Gmail (D79); the UK opens with the booking page and no UK representative (D81).

## Owner decisions made during the build
| Date | Decision | Effect on the work |
|---|---|---|
| 2026-10-08 | **D40 Go-to-market:** open every market possible, formalize legal matters only after real sales appear; no gate on native reading or legal review. | Claude Code writes the legal documents of every market now (plan item L below). The market table below is information; the owner opens markets in App Store Connect. |
| 2026-10-08 | **D41 Languages:** no human review is planned; Claude Code does its best. | Every string stays `needs_review` (true, and not a gate). The S11 completeness checks stay; the "awaiting reviewers" list is simply every non-English string. |
| 2026-10-08 | **D42 Monetization:** first 10 client registrations free (cumulative; deleting never restores a slot; across manual, import and booking; duplicates and edits do not count), paywall on the 11th, existing data always accessible, counter at account level; one paid plan, monthly or yearly (EUR 14.99 / 149.99, USD 14.99 / 149.99, BRL 39.90 / 399.90), same features, **no 14-day trial** (D33 revised). | S2 builds `RegistrationQuota`, `PlanSavings` and the vault ledger; S4 the registration gate and the limit message; S8 the server counter and the booking branch; S10 the plan screen and the paywall with StoreKit. |
| 2026-10-08 | **D43 Environment (replaced by D106: `bello-hub` is production):** the owner said `bello-hub` may be used as the **development** environment ("the project is still in development, errors in production do not matter at this stage"): real rules, functions and hosting may be deployed to it. | Supersedes the deploy limits of ASSUMPTION-1 for `bello-hub` only. Still in force: never turn on App Check enforcement, never run destructive commands against existing data, never publish to the App Store or open a market. A real `prod` project must be created and kept deny-all before launch (human task H4). Cloud Functions need the Blaze plan: the owner links billing in the console. |
| 2026-10-09 | **D44 to D52:** Sign in with Apple is the main sign-in of the professional (phone as alternative); no first-visit questions on the booking page (she asks in the app); policies apply from the moment of booking and the app and web say so; e-mail-code verification on the web with the strict CSP; guests as a count; the consent text comes from the server; no manage token in third-party URLs; retired inbox keys stop after 24 h (at once on compromise); forms are reached from the booking link. | Work launched on 2026-10-09: sign-in with Apple (iOS), web and backend alignment (see "Current stage"). `docs/02-DECISIONS.md` has the full text. |
| 2026-10-10 | **D56 Smart slots** (owner's request "se a profissional tem serviços com tempos variados… fazer melhor", spec `docs/tasks/smart-slots.md`): anchored start times, per-service prep/clean-up/processing time, a slot interval setting and "Keep my day compact" with an honest fallback. | Built on `build/v1` after S9 (notes `docs/agent-notes/smart-slots.md`); deployed to dev. |
| 2026-10-12 | **Device-test feedback (owner on his iPhone 15 Pro):** (1) no word may break in the middle in any language; (2) the visit form specialized per niche with quick answers to tap, free text kept; (3) **D60** health forms are her own papers: 4.5 becomes a folder, the in-app questionnaire is removed; (4) the Home avatar opens a quick access sheet. | `FittingRow`/`FittingGrid` replace the accessibility-size stacking; catalog `tags`, `reactionTags`, `aftercareTags` in all 14 catalogs (research in `docs/agent-notes/record-fields-by-niche.md`); health-form records reuse the consent record (D55); `QuickAccessSheet` opens the More screens. Built without a compiler: the owner builds on his Mac. |

**Plan item L (legal drafting pass), right after S2, done 2026-10-08 (98 drafts, see the stage log):** for every market, the terms and data processing agreement, privacy policy, client notice, health-form consent, photo consent, guardian consent (no longer produced since D55: the
consents are the professional's own) and data-subject-request wording, written as carefully as possible in the language of each region set (`docs/07-LOCALIZATION.md` section 8), versioned under `legal/<doc>/<localization>/<version>.md`, with `legal/STATUS.md` and `scripts/check-legal-status.sh`. Refined in S11 once the screens that show them exist. Marked `LEGAL-REVIEW` in the headers, never claiming compliance (`docs/06` section 12).

## Risk register (what opening before legal review leaves open; owner accepted under D40)
| Risk | Where | Mitigation already in the design | Still open |
|---|---|---|---|
| Health data processed without a legal opinion (LGPD art. 11, GDPR art. 9 and equivalents) | All markets | Clinical data never reaches our servers readable (vault, sealed mailbox, on-device AI); the professional is the controller, Bello Hub a processor with a DPA accepted in the app; retention and deletion built in | The texts themselves are unreviewed |
| Apple requirements | All storefronts | Privacy-policy URL and App Privacy answers drafted from `docs/06`; `PrivacyInfo.xcprivacy` in S12 | The policy must be hosted at a public URL (needs the domain, H6) |
| EU trader status for subscriptions | EU storefronts | Instructions in H16 | The owner must declare it in App Store Connect; Apple does not allow skipping it |
| Gulf health-data residency (UAE Federal Law 2/2019, Saudi PDPL) | `SA`, `AE` | No clinical data on servers; only ciphertext in transit for up to 30 days | `healthDataResidency` is `blocking-until-reviewed` in `regions.json`; the owner decides |
| French health-data hosting certification (HDS) | `FR` | Servers cannot read the sealed envelopes | Unconfirmed whether HDS applies |
| German and Austrian legal notice (Impressum) | `DE`, `AT` | Bello Hub's own Impressum (`legal/impressum/de`, `/impressum`, the de row of Privacy and security; D105, w5-imp) with the operator's postal address | A professional's own Impressum for her business page is still hers: no field for it on the booking page yet |
| Minors | All | Guardian flow (D17) and per-country wording in the drafts | Age thresholds differ per country |
| WhatsApp automation and SMS | All | Manual-first sending, SMS allow-list (D31, D37) | Meta onboarding (H13) if automation is wanted |
| UK GDPR Art. 27 representative | `GB` | The operator is in the EU; the UK opens with the booking page | None appointed; the owner accepts the risk and appoints one if the app grows there (D81) |

## Market readiness (keep current; mirrors `legal/STATUS.md`)
Waves follow D65 (English first, then Brazil, then the rest; `regions.json` `wave`, docs/16 §1). Updated 2026-11-26.

| Wave | Market | Language(s) | Strings read by a native | Legal texts reviewed | Open in App Store Connect |
|---|---|---|---|---|---|
| 1 | United States | en | no | no | no |
| 1 | United Kingdom, Ireland | en-GB | no | no | no (the UK opens at launch with no UK representative, D81) |
| 1 | Australia, New Zealand, South Africa | en-GB | no | no | no |
| 2 | Brazil | pt-BR | no | no | no |
| 3 | Portugal | pt-PT | no | no | no |
| 3 | Spain | es | no | no | no |
| 3 | Italy | it | no | no | no |
| 3 | France | fr | no | no | no |
| 3 | Germany, Austria, Switzerland | de | no | no | no |
| 3 | Mexico | es-MX | no | no | no |
| 3 | Latin America (AR, CO, CL, PE...) | es-419 | no | no | no |
| 3 | India | hi, en-GB | no | no | no |
| 3 | Turkey | tr | no | no | no |
| 3 | Indonesia | id | no | no | no |
| 4 | Saudi Arabia | ar | no | no | no (closed until the residency opinion) |
| 4 | United Arab Emirates | ar | no | no | no (closed until the residency opinion) |

Under D40 and D41 the first two columns are not gates: the owner opens markets by his own judgement (H15). They stay `no` because it is true.

### Market readiness by localization (S11, 2026-10-10)
The counts are those of S11; the wave column follows D65 (updated 2026-11-26). Later waves added keys: `scripts/check-strings.sh --final` gives today's numbers.
Strings: all 2,232 app keys + 5 permission texts + 401 booking-page keys present, style-checked and `needs_review` (no native reader, D41). Templates: 16 message kinds (`docs/strings/message-templates.json`) and 7 emails. Professions: 9 per catalog, `check-professions.sh` green. Legal: `2026-10-2` drafts of terms+DPA, privacy policy, client notice, data requests (`draft`, not reviewed). Screenshots: `LocalizationScreenshotUITests` (15 key screens per localization, 213 PNGs in `build/screenshots/s11/`, not committed; green on 2026-10-10 in 33 min, plus Arabic mirroring and the double-length pseudolanguage; navigation titles measured by `NavigationTitleFitTests`).

| Localization | Wave | Strings | Templates | Professions | Legal set | Review doc | Screenshots |
|---|---|---|---|---|---|---|---|
| `pt-BR` | 2 | complete, needs native read | 16 + 7 emails | 9 | LGPD set | `docs/review/pt-BR.md` | 15 screens, no clipped text |
| `pt-PT` | 3 | complete, needs native read | 16 + 7 | 9 | GDPR core + PT annex | `docs/review/pt-PT.md` | 15 screens, no clipped text |
| `es` | 3 | complete, needs native read | 16 + 7 | 9 | GDPR core + ES annex | `docs/review/es.md` | 15 screens, no clipped text |
| `it` | 3 | complete, needs native read | 16 + 7 | 9 | GDPR core + IT annex | `docs/review/it.md` | 15 screens, no clipped text |
| `fr` | 3 | complete, needs native read | 16 + 7 | 9 | GDPR core + FR annex | `docs/review/fr.md` | 15 screens, no clipped text |
| `de` | 3 | complete, needs native read | 16 + 7 | 9 | GDPR core + DE annex (AT, CH notes) | `docs/review/de.md` | 15 screens, no clipped text |
| `en-GB` | 1 | derived from en + 34 overrides | 16 + 7 | 9 | GDPR core + UK annex (IE, AU, NZ, ZA notes) | `docs/review/en-GB.md` | 15 screens, no clipped text |
| `en` | 1 | source language | 16 + 7 | 9 | US set | `docs/review/en.md` | 15 screens, no clipped text |
| `es-MX` | 3 | complete, needs native read | 16 + 7 | 9 | LFPDPPP set | not yet (wave 2) | 15 screens, no clipped text |
| `es-419` | 2 | derived from es-MX + overrides | 16 + 7 | 9 | Latin America set | not yet | 15 screens, no clipped text |
| `tr` | 3 | complete, needs native read | 16 + 7 | 9 | KVKK set | not yet | 15 screens, no clipped text |
| `id` | 3 | complete, needs native read | 16 + 7 | 9 | PDP set | not yet | 15 screens, no clipped text |
| `hi` | 3 | complete, needs native read | 16 + 7 | 9 | DPDP set | not yet | 15 screens, read by eye (the clipped audit skips Devanagari) |
| `ar` | 4 | complete (six plural forms), needs native read | 16 + 7 | 9 | PDPL set | not yet | 15 screens + mirroring test, read by eye (the clipped audit skips Arabic script) |

## Strings awaiting reviewers
Read by `scripts/check-strings.sh --final` (S11): a `needs_review` string is allowed only in a localization listed here. Under D41 no native reviewer is planned, so every non-English localization stays listed until a human reads it and imports the corrections with `scripts/import-strings.sh <id> <file.csv> --reviewed` (how: `docs/review/README.md`).

`pt-BR` `pt-PT` `es-MX` `es-419` `es` `en-GB` `it` `fr` `de` `tr` `id` `hi` `ar`

## Environment (S0, 2026-10-08)
- Xcode 27.0, build 27A266a (a three-digit build number, which looks like a release build and not a beta; confirm in Xcode > About Xcode. If it is a beta, TestFlight uploads need a release Xcode, H16 item 4).
- iOS runtimes: 18.0, 18.1, 18.2, 18.4, 18.5, 26.5, 27.0. Simulator used by the scripts: iPhone 17 on the oldest iOS 26+ runtime (26.5).
- SwiftLint 0.65.1 · Node v26.11.0 (functions target Node 22 in `engines`; local test runs use the installed Node) · npm 11.20.0 · Firebase CLI 15.32.1 · Java OpenJDK 21.0.12 · git 2.54.0 · gh 2.102.0 (not logged in) · no `gcloud`.
- Signing: team `X5392U638Q`, "Apple Development: IAGO XAVIER DE LIMA". `xcodebuild -allowProvisioningUpdates` for a device build produced the profile "iOS Team Provisioning Profile: com.bellohub" with iCloud/CloudKit (`iCloud.com.bellohub`), Push (`aps-environment`) and App Attest entitlements. H1 is verified done.
- Pinned dependencies: firebase-ios-sdk 13.0.1 (Core, Auth) · hpke-js, preact, vite: not yet · firebase-tools 15.32.1.

## Firebase provisioning (S0)
| Item | State |
|---|---|
| Projects | `bello-hub` only (`dev`, `staging`, `prod` do not exist; see open question 1) |
| Firestore `(default)` | Created in S0 in `bello-hub`, location **eur3** (verified with `firestore:databases:get`), type Firestore Native, PITR disabled, delete protection off |
| Rules deployed | Firestore deny-all and empty indexes. Nothing else (no functions, hosting or Storage) |
| Storage | Not created. `storage.rules` committed. H4 |
| Region config | `firebase/config/{dev,staging,prod}.json`: `FUNCTIONS_REGION=europe-west1`, `DATA_REGION=eu`, `FIRESTORE_LOCATION=eur3`, `STORAGE_LOCATION=EU` |
| iOS plist | `BelloHub/SupportFiles/GoogleService-Info.plist` (project `bello-hub`, bundle `com.bellohub`). Per-environment plists go under `Config/Firebase/<Env>/` once the environments exist (ASSUMPTION-6) |
| Layout | `firebase/` holds `firebase.json`, `.firebaserc`, rules and indexes; run the CLI from `firebase/` (ASSUMPTION-5) |

## Baseline (untouched scaffold, before any S0 edit)
`scripts/test.sh full`: `** TEST SUCCEEDED **`. 9 unit tests in 4 suites (Swift Testing) and 1 UI test (`LaunchUITests`), 0 failures.

## RESUME HERE (2026-11-26, flow waves; supersedes older resume notes below)
Branch `flow-completeness` (not main, nothing pushed) is the truth; plan in docs/flows/plan.md, decisions D61-D71.
- Wave 3 merged (w3-server, w3-settings, w3-work, w3-entry, w3-legal, w3-lang, w3-lang2, w3-webcal): fast 2832/0,
  firebase unit 1041, web quick ok; functions + hosting deployed to bello-hub dev 2026-11-26. Smoke 127/3 (3 UI tests expected the old Locked title with a full stop; fixed a98cb3ee, rerun green); installed on
  "Mansuelli iPhone 15 Pro" 2026-11-26 01:36.
  E-mail check left: book on the owner's page with his own e-mail (code e-mail proves Resend delivery).
- Wave 4 running in worktrees `.claude/worktrees/w4-<name>`, branches `flow/w4-<name>`: clients, work, web, settings
  (each also got JOURNEY rows from docs/flows/journeys.md J8-J11); plans and home were stopped early for the usage
  limit: restart them from docs/agent-notes/w4-plans.md and w4-home.md. Translator `flow/w3-lang2` (email spelling,
  more.signOut Apple Account, drop "recordings" from privacy 2026-11) merges when done.
- Per slice at the end: copywriter pass on its keys (agent notes list them), merge, strings check; at wave end fast +
  smoke, deploy dev, install on the iPhone. Owner limit: at most 5 agents at once.
- 2026-11-26 ~01:00: all agents stopped at 95% usage. State per worktree (commits ahead / uncommitted files):
  w4-clients: 4 commits, 75 uncommitted
  w4-work: 15 commits, 0 uncommitted
  w4-web: 14 commits, 6 uncommitted
  w4-settings: 13 commits, 0 uncommitted
  w4-home: 3 commits, 0 uncommitted
  w4-plans: 1 commits, 0 uncommitted
  w3-lang2: 2 commits, 0 uncommitted
  Uncommitted work of w4-clients and w4-web was saved as a last "WIP: stopped at the usage limit" commit on each branch (unbuilt, untested). On resume: for each, read docs/agent-notes/w4-<name>.md (w4-clients, w4-work, w4-web, w4-settings may have no final
  notes: use git log and git status), finish or revert uncommitted edits, run fast + its UI tests, copywriter pass,
  merge. w3-lang2 is finished (merge after a green fast). w4-plans: git apply docs/agent-notes/w4-plans.patch.
  w4-home: run the HOME-08 tests first.
- 2026-11-26 15:47: WAVE 5 R1 CLOSED. Merged R0 (contracts, docs, C0) and R1 (J-server SV-01..05 + SEC-01/02/06 + D82, J-app1 FT-01..04, J-app2 FT-05..12 + SEC-03..05, L0 LP-01..04 + D83, SEC review SC-01..03, contacts import fix CLI-26 verified on the iPhone by UI Automation, copy and language passes LANG-07..14, FT-12 test leak fix). fast 3150; the touched UI tests 73/74 then the counter fix 19/19; Firebase unit 1067, emulator 75 + 421; web quick green; dev deployed (functions, hosting, rules, indexes; EMAIL_DAILY_BUDGET=100); installed on the iPhone. D84 operator address stays "Italia". Disk filled (about 35 worktrees): cleaned, scripts/clean-worktrees.sh + CLAUDE.md "Disk space". Test cadence now per round: fast + touched UI tests only; full once at the end of wave 5. Next: R2 (TS-01, AX-D, AX-A, AX-W, AX-S). Open: LP-05 storage lifecycle needs gcloud; the SEC-01 log-based alert; TRUSTED_PROXY_HOPS after reading the forwarded-address log; notification-settings defaults leak in UI tests (counterfix notes).
- 2026-11-27 00:46: WAVE 5 R2 CLOSED. Merged TS-01 (toast contract and component), AX-D (accessibility settings, Increase Contrast 7:1, SpokenLabel), AX-A (shared audit over 17 suites, check-accessibility gate, findings F1/F2), AX-W (e-mails and web accessibility), AX-S (/help, /terms, /accessibility, statement in 14 languages, Help row), copy3 (copywriter + translator pass, LANG-15/16). Tests on the merged head: fast 3243/3243, touched UI 48/48 (stopped at the 2-hour limit; rest in R2-06), web quick + full 353/356 (2 fixed, 1 time-dependent R2-01), firebase unit 1092. Deployed to dev (functions, hosting, rules, indexes); /help /accessibility /terms /privacy answer 200. Decisions D97 (no booking limit), D98 (Mac off, iPad pass, iPad later). Speed change: R3 started before R2 closed (TS-02..05 + QA-01), agents run fast + 1-3 UI classes (memory feedback-round-speed). Leftovers: backlog "Wave 5 R2 leftovers".
- 2026-11-27 04:25: WAVE 5 R3 CLOSED (overlapping R2's close and part of R4). Merged TS-02..06 (toasts on every screen, ConfirmationSealModifier deleted, false successes fixed), T7a/T7b (one toast voice, translator LANG-17..22), QA-01 (StoreKit tests, SEC-33), AX-F1 and AX-F2 (R4, accessibility fixes; R2-01, R2-02, R2-04), the lib.sh watchdog fix. Tests on the merged head: fast 3401/3401; touched UI 53/53 (one assertion updated to the "Restored" toast); no server or web change since the R2 deploy. Installed on the iPhone. Running: AX-V, AX-M. Waiting on the owner: iCloud at launch (LP-08).
- 2026-11-27 05:35: WAVE 5 R4 CLOSED. Merged AX-M (reorder actions, swipe twins, Escape/Return, Voice Control names, the lock keeps an open sheet), AX-V (rotors, calendar reading order, spoken labels), copy4 (iOS's own words), SEC-2 review (SEC-37 privacy cover as its own window: the app-switcher snapshot showed open sheets; SEC-38/39 lock cover; R4-02/03 regressions). AX-F1/F2 and QA-01 were merged during R3. Tests on the merged head: fast 3442/3442; touched UI 41/41 (Inbox, Home, Calendar, Onboarding, Lock, Services). No server or web change. Installed on the iPhone. Owner device checks added: H23 step 13 (snapshot, lock), rotors by hand. Waiting on the owner: iCloud at launch (LP-08) before R5.
- 2026-11-27 06:55: WAVE 5 R5 (work available without the owner) DONE. Merged LG-01 legal 2026-12 (D99 deadlines by market, D100 versioning; copy5 plain words; D101 US client notice), ST-01 store texts in 13 localizations (true to the build: no iCloud copy), copy6 accessibility statement, ST-02 release readiness (App Privacy re-audit, Physical Address in PrivacyInfo, check-privacy.sh, age rating 4+, export compliance answer pending owner, App Review notes, StoreKit tests, aps-environment per configuration, iPad compatibility pass: 12-hour day labels fixed). Tests: fast 3450/3450; Home + Calendar UI green; LocalizationScreenshotUITests all locales: 3 clip findings (cancel-policy chips en/en-GB/it, it Calendar title) -> LS-1 running. Waiting on the owner: LP-07 production Firebase (OW-03), LP-08 iCloud at launch, export compliance yes, KVKK, postal address, 7-day backups, pt-BR opening line, /bello fix timing.
- 2026-11-27 21:37: H2 deployed: CloudKit schema initialized from a Debug build on Mansuelli iPhone 15 Pro (-initCloudKitSchema) and deployed to Production by the owner in the CloudKit Dashboard (CD_VaultItem, 30 fields, 7 indexes; the default security roles).
- 2026-11-27 22:45: WAVE 5 R5 CLOSED + QA-02 code pass. Merged LP-08 iCloud sync ON (D102) with copy, iCloud texts (legal/store/web), Impressum + operator address (D105), LP-07 bello-hub hardened as production (D106: PITR 7 days, delete protection), AUD-1/AUD-2 audit fixes, SPD-1 (Full split from a new Audit plan, fast waits, live progress, small bundles). Tests on the merged head: fast green (3478); check-warnings: zero warnings on simulator, device, Release and test targets. Full (4 h before SPD-1) had 225/30 failed/16 skipped, the 30 all audits -> fixed by AUD-1/2. Owner: H2 deployed 21:37. Next: PR flow-completeness -> main; Full + Audit runs overnight with results on the PR; owner H3 (two iPhones), test-data removal yes, submission yes.
- 2026-11-26 09:59: WAVE 4 CLOSED. After D72-D80, w4-calfix and w4-smokefix: fast 3022/3022, smoke 143 passed + the one failure
  fixed (PreVisitChecksCard identifiers; AppointmentUITests 9/9), installed on "Mansuelli iPhone 15 Pro". Next: wave 5 per
  docs/plans/wave-5.md (rounds R0-R6). Open owner question: the UK at launch (not open / organizer only / representative).
- 2026-11-26 07:32: all seven wave-4 slices merged (settings, work, web, plans, home, clients, copy leftovers); fast 3008/3008;
  Firebase static/unit 1054/emulator 68+379, web quick green; functions + firestore:indexes (lapsedLinks TTL) + hosting
  deployed to dev. Still open before the wave-4 close: w4-home D74 refused-deletion fix, w4-copy D72 Public holiday chip,
  then smoke and install on the iPhone. Decisions D72-D75 recorded.
- 2026-11-26 02:31: w3-lang2 merged; wave 4 resumed with 5 agents (clients, web, work, settings, home) in their
  worktrees; w4-plans waits for a free slot (git apply docs/agent-notes/w4-plans.patch).
- Wave 5 = launch readiness, wave 6 = AI after launch (D69).

## Current stage
**2026-11-26: wave 5 (launch readiness) is running on `flow-completeness`** (plan `docs/plans/wave-5.md`, rounds R0 to
R6; RESUME HERE above). v1 itself was complete at S12 (2026-10-11, tags `stage-S12`, `v1.0.0-rc1`); the flow waves 1
to 4 (2026-11-25 to 11-26) finished the journeys the flow maps found broken (`docs/flows/`). What is left before App
Review: wave 5 rounds R1 to R6, the owner's items in `docs/14-HUMAN-TASKS.md`, and the production Firebase project
when the owner sends it (D78). The paragraphs below are the October history.

**Owner rule 2026-10-09 (later): at most 2 agents at a time, only `model: fable` at `medium` effort** (replaces the 3 sonnet + 1 fable split). Order: s8-publish and s6-home first, then s7-record, s10-account, D55, S8 inbox. Worktree dirs under `.claude/worktrees/`: s6-home = `agent-a9c2564560a1e27e2`, s7-record = `agent-af16371e7560af324`, s8-publish = `agent-ae6aa117cf4712fe2`, s10-account = `agent-a498cf63dedef1f7d`.

**2026-10-09 night:** the booking link WORKS end to end on the owner's iPhone (Debug builds now sign in through Firebase/Apple by default; `-devLogin` keeps the fake login). `s8-publish` is merged. The owner said "continue the production": continue with at most 2 Fable agents at `medium` (weekly usage was at 92%, resets Wednesday 12:00: expect agents to die at the limit; state is always in worktrees and notes). Running: `s10-account` (12 commits, verifying; worktree `agent-a498cf63dedef1f7d`, sim `581B8F64`; remove its `TmpQuietHoursProbeUITests.swift` if still present) and `d55-web-backend`. S6 is tagged. Next when a slot frees: `s7-record` (worktree `agent-af16371e7560af324`, 1 commit + 7 uncommitted), then D55 (web+backend, then iOS), S8 inbox, S9, S11, S12.

### FIRST THING WHEN A SESSION RESUMES (2026-10-09; SUPERSEDED: read RESUME HERE below)
`build/v1` at `87e45ca` or later is the truth: S0 to S5 tagged; S6 (calendar, appointment) and S7 flow merged; fast 1426+, smoke and `check-warnings` zero warnings on the merged tree; installed on both iPhones. Four agents may have died with the limit: `s6-home`, `s7-record`, `s8-publish` (Sonnet) and `s10-account` (Fable). For each: `git -C .claude/worktrees/<agent dir> log --oneline` and `status`, read its `docs/agent-notes/<slice>.md`, and launch a NEW agent (sonnet or fable, effort `medium` at most) pointed at the same worktree and branch with the original brief shortened to "finish, verify, commit"; then merge each branch (conflicts are always the same: `MainView`, `RootView`, `AppDependencies`, `UITestSeeding`, `UISmoke.xctestplan`: keep both sides; regenerate the catalog with `git checkout --ours BelloHub/SupportFiles/Localizable.xcstrings && python3 scripts/merge-strings.py`), run `scripts/test.sh fast`, `smoke`, `scripts/check-warnings.sh`, tag `stage-S6` when "home" is merged. Then queue: S8 "inbox", D55 consent removal (web+backend with Fable now; iOS after S10 merges), wire the S7 Start/Records/Incident/Export rows, add the AI settings row to More, S9 integration, S10 merge, S11, S12. Deployed: backend and web at `https://bello-hub.web.app` (dev); the app does not publish yet (waits for `s8-publish`).

### RESUME HERE (living block: updated at every milestone; a cut of the session costs little if this is current)
**2026-11-25 (late night): wave 2 done, wave 3 running.** Smoke fixed (d96b13c, 9c3da8a, 8181fd6), fast 2745/0,
installed on Mansuelli iPhone 15 Pro; flow/marketing merged; the 14 merged worktrees removed (23 GB). Wave 3 from
flow-completeness ca60a18, worktrees .claude/worktrees/w3-<name>, branches flow/w3-<name>: server adf0afc3362efbe5f,
work ab102450eca1c3e5a, settings a0b75c7ae053e796c, map-c ab59b41fe0913164a (docs only), legal af7ff47ccba4479c2
(copywriter, legal 2026-11). Each ends with a copywriter pass on its keys, then merge, fast + smoke, deploy dev, device.

**2026-11-25 (night): wave 2 merged on flow-completeness (8672722).** flow/settings 4e10e08, flow/legal 87a9e17,
flow/web ca53e44 (functions + hosting deployed to bello-hub), flow/mailbox 3a1d081, flow/work 8672722; every slice had
its copywriter pass and the language lead's pending rows (LANG_PENDING is empty). docs/14 items 1, 2, 3, 6, 7, 11 marked
done, item 10 postponed. On the merged head: fast 2745/0, check-strings --final passes (2769 keys), firebase unit 1015,
web quick ok; smoke 104 passed, 6 failed (ClientRecordUITests x4 at the first record wait, PhotoFraming at AX XL,
BookingSetup testWhereYouWork): agent ad213e663c7977192 is fixing them on flow-completeness. Next: smoke green, then
`scripts/run-device.sh "Mansuelli iPhone 15 Pro"`, then wave 3 (docs/flows/plan.md; every slice's leftovers are rows
there). Waiting on the owner: pt-BR "o cliente" neutral (A, applied) / "a cliente" (B) / by profession (C); OK for the
service's standard aftercare text in messages (docs/06 §8); confirm every check-in rings while its switch is on.

**2026-11-25 (evening): owner tasks done today, to reflect in docs/14 when flow/legal merges (it edits that file).**
Item 1 and 7 (agreements, tax, bank, EU trader): already active at account level (the account sells Cue Studio and
Alba). Item 2: app record exists (Apple ID 6820558484, primary en-US). Item 3: API key XFAPGN7DQC "Claude code", App
Manager (docs/store/README.md). Item 6: Sign in with Apple key A4PZ46U4AZ in Secret Manager, functions deployed to dev.
Item 11: the owner turned the Phone provider off in bello-hub himself (console). Pro plans, 350 prices, grace period,
categories, content rights and age rating created through the API (docs/store/README.md). Still open: production
Firebase (owner creates the project, gives the id), Resend DPA and region, App Privacy, APNs upload after the prod app.
Wave plan: docs/flows/plan.md (wave 2 running: mailbox, work, settings, web, legal, lang).

**2026-11-25 (end of session, usage limit).** On `flow-completeness` (not on main, nothing pushed): wave 1, flow/copy,
flow/gate (D61, deployed to dev), flow/lighter (D63, renumbered from D61), flow/human (docs/14-HUMAN-TASKS.md rewritten),
flow maps A and B (docs/flows/), D62 (13 owner decisions). Still in worktrees, told to commit and stop: flow-mailbox,
flow-work, flow-settings, flow-web, flow-copy2 (read each docs/agent-notes/flow-*.md, merge, then copywriter on their
strings, then scripts/test.sh full + check-warnings, deploy dev, reinstall on the owner's iPhone). Owner said yes to:
turning OFF the Firebase Auth Phone provider in bello-hub (not done: gcloud is not installed; use the Identity Toolkit
admin API with fields=signIn.phoneNumber so no hash config is printed), and the legal operator = the Cue Studio data:
"Appolium Labs (Iago Xavier de Lima)", appolium.labs@gmail.com, no postal address (Cue publishes none). Not done: write
Config/Legal/operator.json and make OPERATOR_ADDRESS optional in the legal templates (they say "{{OPERATOR_NAME}},
{{OPERATOR_ADDRESS}}"), then redeploy Hosting. Later: map C (entry/account, Home, Alerts, Privacy, journeys), session
plans (D62-9), /terms + support pages, consolidate docs/flows backlog items into backlog.md.

**2026-11-25 (later): wave 1 merged on `flow-completeness` (not on main, nothing pushed).** Branches flow/session,
flow/visit and flow/booking merged (`ffce8a7`, `943f595`, `5286c32`); notes in `docs/agent-notes/flow-{session,visit,booking}.md`.
Approved decisions D-A..D-E applied (D-A: the server no longer holds online approvals for the free registrations).
Test scripts now follow CueStudio (`427b5a7`: Mac-wide xcodebuild lock, shared packages, modes ui/only, --parallel,
xcresult summary). Debug app installed on the owner's iPhone. **Deployed to dev (bello-hub):** all functions and
Hosting, smoke OK (page 200, unknown slug NOT_FOUND). Full + check-warnings on the merged head were paused for the
install and still have to run. Three UI tests already failed before the merge (paywall after the 11th client, "8 fields
on", Register visit client picker). Owner rules added today (memory + CLAUDE.md section 5): every text by the
`bellohub-copywriter` agent; organizer, not clinical; lighter security (no double entry, lock after 5 min, the 12
words leave the everyday path and rely on iCloud Keychain). In progress: worktrees flow-copy (copywriter: health
texts without verdicts, review of wave-1 texts) and flow-lighter (lighter security, the three failing tests, dialog
inventory). Next: merge both, Full + check-warnings, deploy, reinstall, then the deep flow map in `docs/flows/`.

**2026-11-25: flow-completeness audit on `main` at `fc50aa8`** (owner: "no dead ends until each function reaches its
purpose"). Consolidated themes T1-T20 and phases in `docs/review/flow-audit-2026-11-25.md`; area reports with file:line
evidence in `docs/review/flow-audit-2026-11-25/`. Same day: `check-warnings.sh` zero warnings on all four builds (the
gate left open on 2026-11-02 is closed) and Fast passed. `scripts/lib.sh` cannot parse the runtime key
`iOS-27-2-iPhone19-4`; set `SIM_UDID` until it is fixed. `feature/flow-improvements` (254d911) is unfinished web work
(see the audit). Next: owner decisions, then phase 0.

**2026-11-02: resumed on `main` at `627ed06`.** The October 12 resume entries below are historical: client records
were merged through PR #18, and the October 14 functional audit was followed by six production-fix commits
(`b53fa2f` through `627ed06`). These address manual-booking overlap and identity, conflict handling, durable offline
retry, persistent retry failures, offer snapshots, and imported guests/timing. Do not restart the uncompiled branch
or treat the original audit's observations as the current implementation without checking those fixes.

**Paused at the owner's request on 2026-11-02.** Changes remain uncommitted. The clean simulator Debug warning
check passed on the final sources. The device check stalled in its old generated SDK stat cache and was interrupted;
that cache was removed for regeneration. Release was still compiling when the owner requested the pause; its
process tree was stopped. Release, device and test-target warning checks remain unfinished. Resume those checks
before claiming the complete zero-warning gate. Do not automatically continue while paused.

Validation: simulator Debug build passed after regenerating a stalled generated SDK stat cache; Fast passed
**2,544 tests in 378 suites**; web quick passed (initial JavaScript 51.0 KB gzip); backend unit passed **1,005 tests**;
the opt-in server audit passed **12 tests** against demo emulators; project settings and privacy checks passed.
Fixed four existing lint warnings: comment wrapping, excessive nesting of the pending-record kind, live dependency
factory length, and UTF-8 decoding of the Keychain allowance. SwiftLint now passes without warnings. The first Fast
build preceded the final factory extraction; the clean warning gate validates the final sources next.
Logs: `build/logs/{build-Debug-20261102-172535,test-Fast-20261102-172636,test-web-quick-20261102-172305,
firebase-unit-20261102-172356,functional-audit-server-20261102}.log`.
Keep physical-device, two-device iCloud and real delivery checks separate from local automated evidence.

**2026-10-12: Client records and agenda on `claude/practical-dijkstra-hy0d79` (not merged, NOT COMPILED).** Written in a
Linux cloud container without a Swift toolchain at the owner's request; notes, decisions, scenarios and limits in
`docs/agent-notes/client-records.md`, stage log "Client records and agenda". The client record is the center
(History/Photos/Information/Documents, timeline by links, visit details, reuse), the visit form is one screen with
drafts and a visit day, the agenda opens the record and never finalizes it, saved options with Personalization,
Before you start shows the last visit, Home/Alerts list records owed, documents per visit, required and per-service
fields, honest onboarding. **First thing on a Mac:** `scripts/build.sh`, fix what the compiler says, then
`scripts/test.sh fast`, `smoke` and `check-warnings.sh`.

**2026-10-12: Client messages and location done on `build/v1`, tag `client-messages-done`** (task
`docs/tasks/client-messages-and-location.md`, notes `docs/agent-notes/client-messages-location.md`, stage log
"Client messages and location"). Every link in a client message is a full `https://` address on its own line
(`ClientLinkText`); "Message <client>" carries the client's own link to change or cancel (new owner callable
`mintManageLink`, idempotent for 30 minutes without storing the token) with a quiet line saying which link went in; the
waitlist offer finally reaches the person (Send); "Where you work" in Booking settings (optional address, shown to
confirmed clients by default or also on the page) in e-mails, ICS, the confirmation and manage pages and `{address}`;
the manage page opens on "Change or cancel"; e-mails get a place box, a Change or cancel button and an optional
`EMAIL_REPLY_TO`. Merged `origin/push-messages` (fa61667, already deployed by the coordinator). **Needs a deploy of
functions and Hosting** (the coordinator deploys); the app must ship with the functions (it publishes `location`, which
an older server refuses).

**2026-10-11: v1 COMPLETE. S12 done on `build/v1`, tags `stage-S12` and `v1.0.0-rc1` at `9bb014f`** (stage log "S12", notes
`docs/agent-notes/s12-release.md`, acceptance `docs/13-TESTING-QUALITY.md` section 8 checked with evidence). Palette
changed to graphite and orange by PR #1 after S11/S12 measurements; contrast and audits re-run on `9bb014f`.

**2026-10-11: Routine simplification A done on `build/v1`** (task `docs/tasks/routine-simplification.md`, agent A:
items 1 to 8 and 12; agent B did 9, 10, 11 on `routine-b`, merged by the coordinator). Notes, root causes and merge
hints: `docs/agent-notes/routine-a.md`; stage log "Routine simplification A" below. App language chosen in the app and
applied everywhere; the lock screen draws the official icon; the setup is name, profession and a first service (resumes
after a relaunch); Home leads with the day and one "To reach out" card; one follow-up queue (reasons, filters,
snooze/dismiss, honest WhatsApp states); visit closing as one path with Finish later; faster manual record. **Post-v1
item (owner, 2026-10-11): "AI and voice: presentation to match real availability (deferred by the owner on
2026-10-11)"**: the voice and AI part of item 8 was dropped; nothing AI was touched. After merging `routine-b`: convert
the six files in `PENDING_ROUTINE_B` of `scripts/check-localization-sources.py`. Nothing deployed (no server change).

**2026-10-11: verify-fallback merged and deployed (D58, tag `v1.0.0-rc2`).** When the e-mail code does not arrive, the client can correct her address on Bk-6 and, after the first wait, open "I didn't get the code" (spam advice, new code, change address, and "Confirm with <Name> on WhatsApp" when the professional has a public WhatsApp number). That last path creates an unverified request (`verification:'whatsapp'`, always pending, 5-character reference, released by `cleanupJob` after 24 h or at the visit start, no e-mail until approved, capped per IP, e-mail, phone, owner and waiting contact). The app shows it on 2.10 with a "Not verified" badge, the client's phone and the reference. A booking confirmed by code gives the browser a trusted-device token (page + e-mail, 90 days, hashed, 5 max), so a returning client skips the code; the server refuses it (`VERIFICATION_REQUIRED`) whenever approval or the no-show limit applies. "Forget this device" on Bk-9 calls the new `forgetDevice`. `sendEmailCode` stretches the soft hold to the code's 10 minutes. docs/10 is e-mail only, H7 requires SPF/DKIM/DMARC. Measured on the merged head: functions 947 unit / 311 integration / 66 rules / 19 transport, web full green (initial JS 49.8 KB gzip, Lighthouse 0.99/1.00), e2e-local 9, iOS fast green, zero warnings. **Deployed to dev**: functions first, then Hosting and indexes. Notes: `docs/agent-notes/verify-fallback.md`.

**2026-10-11: v1.0.0-rc3 on `build/v1` (routine simplification, reschedule fix, time-zone notice).** (1) **Routine simplification A** (items 1 to 8 and 12, notes `docs/agent-notes/routine-a.md`; the agent hit the usage limit before its final report and its own AX5 audits in en, pt-BR and de were not completed): interface language chosen in the app and applied everywhere (the old `String(localized:)` call sites ignored it), lock screen draws the official icon, shorter setup (name, profession, first service), Home led by the day, one follow-up queue with reason and due date, honest WhatsApp states (ready to send, chat opened, marked as sent by her), visit closing as one path with Finish later, faster manual record, return suggestions with the reason. AI and voice deferred by the owner. (2) **Routine simplification B** (items 9 to 11 and marketing phrases): import plan with free registrations left and a small trial group, agenda setup with More options, profession suggestions and a live preview of client times, camera framing reference (its switch and slider are pinned above the capture button after a real layout bug on 6.1-inch iPhones), `docs/MARKETING.md`. Post-v1: Vision position hints, edge-only overlay, same lens and zoom. (3) **Reschedule one day late** (notes `docs/agent-notes/fix-reschedule-day.md`): calendar ViewModels kept the phone's zone from a first frame without a profile and her hours were read in the zone they were saved in; both now follow the business zone, and her own week start is honoured. (4) **Time-zone notice** (notes `docs/agent-notes/tz-mismatch-notice.md`): Home card and Calendar row when the iPhone's zone differs from the business zone, with use iPhone zone, keep and Language and region. Measured on the head: iOS fast green with the machine idle (2333 tests), `check-warnings` zero warnings, UI suites PhotoFraming, Calendar, TimeZoneNotice and TreatmentFlow green on the default iPhone 17 (TreatmentFlow had one flake, a notes field not yet present, green twice on re-run). One merge (time-zone notice) was pushed before its fast run passed; the later full run was green. Smoke ran green on `9f40dc8` except the camera test, fixed afterwards. Not run: the whole Full plan and agent A's final AX5 audits. Nothing deployed (no firebase/ or web/ change). **Needs a real iPhone:** Face ID and lock screen, scheduling inside WhatsApp, sync, recovery key, subscription, photo overlay alignment, real Contacts import, changing time zone while travelling. **Open:** AI and voice presentation (deferred), `BookingSetupAuditUITests` add-break row hittability (seen by B on its branch).

**2026-10-12: fix-booking-status, with the motion work (`build/v1`, tags `motion-done`).** (fix-booking-status, notes `docs/agent-notes/fix-booking-status.md`.) Two causes of "booking states do not match": (A) the sync found mirrored visits only near the bookings' new times, so a booking the client moved and then cancelled stayed confirmed at its old time (a move alone added a duplicate); (B) cancel, move and no-show of a link visit in the app never reached the server (`cancelBookingByOwner`, `moveBookingByOwner` and `markNoShow` were never called) and the next sync put the server's "confirmed" back, also over a closed visit. Visits are now found by booking id, a visit whose booking left the list is read by id, duplicates are merged, booking reads page past 500, her changes go through the outbound queue and a stale read can no longer undo them. No server or web change; the app must be reinstalled (it repairs stale visits on its first sync). Gates on the merged head: fast 2450 tests, zero warnings, functions 1005 unit / 67 rules / 332 use cases / 19 transport, 15 UI tests. Known gap: no-shows on visits booked by hand never reach the server. Motion 1 to 5 (notes `docs/agent-notes/motion-1-5.md`): numbers that flow, rows that enter and leave, confirmations with seal and haptic, camera flash, calendar day slide; no regression on the 2,000-client list; no drag-to-move because the calendar has no such gesture.

**Before the first real client** (updated 2026-11-26; the owner's steps are `docs/14-HUMAN-TASKS.md` "What is left for
you", the build's are `docs/plans/wave-5.md`): done: the domain (H6), the Resend sender for dev (H7), the App Store
Connect record, API key and Pro plans (H14), the agreements (H16), the Sign in with Apple key (H22), the Phone provider
off (H20). Apple root certificates and the App Store Server Notifications URL are no longer needed (D59). Left: his own
booking with Gmail and Outlook and the Resend DPA (item 12), the production Firebase project (H4, D78), App Privacy
answers (item 8), the CloudKit schema if iCloud sync ships (H2), the real-iPhone checks (H3, H8, H19, H23 in wave 5), the
breach-plan duties (H18).

**2026-10-10 17:45: S12 started on `build/v1` (single agent).** Step 0 done: the `s8-leftovers` merge (`cf9d249`) is green (fast 2179 / 309 suites, check-warnings zero, firebase and web full green) and functions (`suggestBookingTime`) and Hosting are deployed to dev (stage log "S8 leftovers + S12 prep"). Next in S12: calendar past-hour tap, per-client export under Edit, "Created by " on the record-history route, missing `NSCalendarsFullAccessUsageDescription` and the Apple Calendar write-through (the switch promised it, nothing wrote events), audits, performance, security table, final regression, tags `stage-S12` and `v1.0.0-rc1`.

**2026-10-10 17:30: S11 done on `build/v1`, tag `stage-S11`** (stage log "S11", notes `docs/agent-notes/s11-localization.md`, market readiness table above). Green on the head: fast 2095 tests in 295 suites, smoke 48 (47 + 1 skipped tool), screenshots in 14 localizations, all audit suites (S6 to S8 pt-BR/de/hi runs finished), check-warnings zero, web full. Hosting deployed to dev. **Next: S12.** Open from S11: per-client export/delete under Edit (Help and Privacy describe it), a past hour on today's day view did not open New appointment (notes section 5), native readers for every localization (H10/H11).

**2026-10-10 07:45: D56 smart slots done on `build/v1`** (stage log "D56", notes `docs/agent-notes/smart-slots.md`, decision D56). Everything green on the head: iOS fast 2087 tests in 293 suites, smoke 48 (47 passed + 1 skipped tool), check-warnings zero; functions all suites (unit 906, emulator 66 + 286, transport 19); web full green; e2e-local 7 passed. **Functions and Hosting deployed to dev** (page 200, `/api/getSlots` answers). **Next: S11, S12**; S8 leftovers unchanged.

**2026-10-10 06:00: S9 done on `build/v1`, tag `stage-S9`** (stage log "S9", notes `docs/agent-notes/s9-web.md`). Web full green (unit 233, Playwright 191 + 15 skipped, Lighthouse 0.99/1.00 on both pages, initial JS 48.1 KB gzip), e2e-local 6 passed, iOS fast 2056 tests in 288 suites, smoke 45 UI tests passed (+1 skipped tool, 27 min), check-warnings zero warnings. The app now publishes her health form with the page (`profile.intake`). Web deployed to dev Hosting; functions unchanged. **Next: S11, S12**; S8 leftovers (server deletion and subscription swaps, mailbox/push service tests) unchanged.

Last updated 2026-10-10, 01:40, by the single integration agent. **State: `build/v1` is GREEN** with everything merged: `audits-s6-s8`, `s10-account` (incl. its notes commit), `s8-inbox` (all commits up to fff325e, still WIP: services, no screens) and **`d55-ios`**. Measured on the merged head: `scripts/test.sh fast` 2008 tests in 278 suites pass (strings 2142 keys, legal 28 bundled notices, server contract, professions, health forms gates included); `scripts/test.sh smoke` 42 UI tests pass (26 min); `scripts/check-warnings.sh` zero warnings on simulator, device, Release and the test targets (SwiftLint included). Tags `stage-S7`, `stage-S8`, `stage-S10` on that head. **D55 backend and web are DEPLOYED to dev** (2026-10-10: all functions updated, Hosting released; `/api/getPublicPage` NOT_FOUND for an unknown slug, page 200). Rules: owner wants v1 finished end to end; commit before every long build or test ([[feedback-commit-before-tests]]); one xcodebuild at a time.

| Work | Branch | State |
|---|---|---|
| S10 account | `s10-account` | Merged and green; notes `docs/agent-notes/s10-account.md`; DESIGN.md updated |
| D55 iOS | `d55-ios` | Merged (7b8d10d) and green. Resolution: a minimal legal reader stays for `LegalNotice` only (terms + privacy policy): `Models/Legal/{LegalFileName,LegalTextRenderer,LegalTextValues}`, `Managers/Legal/{LegalTextError,LegalTextRenderer+Build,LegalNoticeLibrary,BundleLegalNoticeLibrary}`; `scripts/sync-legal-resources.py` bundles only `terms-dpa` and `privacy-policy` (28 files), `check-legal-resources.sh` stays in `test.sh`; `merge-strings.py` = build/v1's version + D55's `--prune` (run `python3 scripts/merge-strings.py --prune` after deleting keys from a batch); `MailboxService` no longer passes the removed `HealthForm` signature/guardian fields |
| D55 web + backend | merged (`573a50f`) | **Deployed to dev 2026-10-10** |
| S8 inbox | `s8-inbox` merged; screens built on `build/v1` | Services (models, server reads, mailbox opening and import into 4.5, outbound queue, push wiring, UI-test inbox server `-uiInbox fixtures` or `paywall`, built through `InboxServices`) **and screens 2.9 Waitlist, 2.10 BookingRequest, 2.11 RescheduleRequest** (`Screens/Inbox/`, cards at the top of Alerts, `AgendaRoute.bookingRequest/rescheduleRequest/waitlist`), strings `s8-inbox.json`, 30 unit tests (`WaitlistBoard`, `InboxRequestPhase`, `RescheduleTiming`, `InboxAlerts`, three ViewModels over `FakeInboxRepository` incl. queue replay after offline), `InboxUITests` (3 flows, smoke) and `InboxAuditUITests` (Full). Not built: "Suggest another time" (no server call), the waitlist "Cancels often" chip, `MailboxService`/`PushService` unit tests |
| Next | | S8 leftovers: `FirebaseAuthProvider` server deletion and subscription verification swaps, mailbox and push service tests; then S9, S11, S12; the `pt-BR`, `de`, `hi` audit runs of S6 to S8 never finished |

**Later on 2026-10-10 (04:35): approved color refinement done on `build/v1`** (task `docs/tasks/color-refinement.md`, notes and token-to-role mapping `docs/agent-notes/color-refinement.md`). Medium-intensity sage, rose and peach from the hex specification (the reference mockup was not in the repo). New `Palette` roles: `action`/`onAction` (every `.belloPrimary`, check discs, radios, progress; `inkOnFill` is gone), `selectionFill`/`selectionInk` (selected chips, calendar day, week-grid today, region tile, tab bar tint; always with a ring or a check), brand fills + `onBrandCard` + family badges (insight tiles, empty-state shapes, avatar ends), `ivory`, `brandMark` (the mark now matches the app icon). Neutrals, accents, washes, avatars, hero (green-graphite) and shadow tint retinted; amber and coral unchanged. Home's "New appointment" quick action is primary unless the empty state shows it. Web carries the roles (`web/src/styles`, `check-contrast.ts`; `scripts/test-web.sh full` green, 152/152 pairs). New: `-uiDark` UI-test hook (the iOS 27 simulator's appearance switch does not reach apps) and the opt-in `ColorReviewUITests` (screenshots to `TEST_RUNNER_SCREENSHOT_DIR`). Measured on the head: fast 2038 tests in 285 suites; smoke 45 UI tests (+1 skipped tool); `check-warnings.sh` zero warnings. Review screenshots in `build/screenshots/` (not committed). Owner to compare with the approved mockup.

**Later on 2026-10-10 (03:30): S8 inbox screens 2.9 to 2.11 done on `build/v1`.** Measured on the head: fast 2038 tests in 285 suites; smoke 45 UI tests (incl. 3 `InboxUITests`); `InboxAuditUITests` clean in en, pt-BR, de, ar, hi at the default size and AX5; `check-warnings.sh` zero warnings; strings 2212 keys. Fixed on the way: alert cards grow to fit every line; no isolate marks around a bare time in the Alerts request cards (the audit read them as clipped text); the S10 recovery-key UI test flips its switch again when the first tap lands during the scroll (it flaked once in smoke).

Integration fixes made on 2026-10-10 (all committed): `AppDependencies` split through `InboxServices` (SwiftLint body length); `FirestoreDocumentDecoder` integer helper (complexity); orphaned doc comment in `UITestInboxRepository`; the deprecated `Messaging.fcmToken` getter replaced by `TokenContinuations` keeping the last token; the `ConsentRecordViewModelTests` delete-guard test gave the record another client's id.

**Deployed to `bello-hub` (dev, D43) on 2026-10-09 (functions and Hosting redeployed with D55 on 2026-10-10):** Firestore rules and indexes, Storage rules, all Cloud Functions in `europe-west1` (Node 22, 2nd gen; image cleanup policy of 1 day set), Hosting at `https://bello-hub.web.app`; secrets in Secret Manager: `PHONE_HASH_PEPPER` (generated once, never rotate), `EMAIL_API_KEY` and `APPLE_SIGNIN_PRIVATE_KEY` as placeholders (`unset`); parameters in `firebase/functions/.env.bello-hub` (no secrets; `EMAIL_FROM` and `APPLE_SIGNIN_KEY_ID` empty keep e-mail and Apple revocation off). Smoke test passed (page 200, `/api/getPublicPage` answers `NOT_FOUND` for an unknown slug). Redeploy Hosting with `scripts/deploy-hosting-dev.sh`, functions with `cd firebase && firebase deploy --project dev --only functions`. Not done by me: enable the Apple provider in Firebase Auth, the budget alert, App Check stays off. The iOS app does not publish yet (S8 iOS half).

**D55, to apply (owner, 2026-10-09): consents are removed from the app, web and server; only a status record with an optional photo/file of the real document stays.** Work to queue (two slices, Sonnet medium for iOS, Fable medium for web and backend): iOS: delete the consent text, signing and signed-text screens of 4.5, the consent rows and preview of 6.14, `legal.*` strings of the three consent kinds, bundling of consent legal texts (`scripts/check-legal-resources.sh`, `sync-legal-resources`), `ConsentKind` text mapping; replace with a "Consents" status list on 4.5 (label, signed yes/no, date, note, optional photo or file via the vault) with tests, strings and audits. Web and backend: remove `getFormContext.consent`, the consent text and signature from the web form, the `intakeForms` consent text and the consent block of the sealed payload; keep the health questions; update API.md, schemas, tests, e2e. Docs: `docs/05`, `docs/06`, `docs/07`, `legal/STATUS.md` and the legal drafts of the three consent kinds (remove them from the 14-localization bundles).

**Booking link until the domain exists (D54):** base `https://bellohub.web.app` (create the Hosting site `bellohub` in `bello-hub` at the first deploy); `BookingLink.defaultBaseURL` (today `https://bellohub.app`) must read a configuration value (`BELLO_WEB_BASE_URL`), and the booking-page screens must say the link is a preview until she is online. Part of S8 iOS half. Owner tasks: budget alert of about 5 EUR on the Firebase project; enable the Apple provider in Firebase Auth; Apple Sign-In key.

**After the S6 slices:** S7 front end (5.1 to 5.9, 4.7, 4.9, 4.10, 7.5; fakes behind protocols for voice, AI, photos, PDF; manual `Tx-Form` fully real; D53), then S8 iOS half (`RemoteBookingRepository`, `BookingSyncService`, `MailboxService`, outbound queue, `FirebaseAuthProvider` with Apple, FCM and silent push; see `docs/agent-notes/backend.md` section 4 item 2), S9 (web against the app), S10 (9 screens: account, plan with StoreKit, privacy, export, recovery key, help), S11, S12.

**Owner tasks that do not block building** (list in `docs/14-HUMAN-TASKS.md` and the agent notes): Resend account and sender domain, Apple Sign-In key (.p8), Apple root certificates, App Store Connect products and account, domain `bellohub.app`, staging Firebase project, checks on a real iPhone (contact picker, CSV from Excel, Face ID, camera, microphone). Never deploy to Firebase before the backend and web are merged and e2e passes; never enable App Check enforcement.

## Stage log
One block per finished stage (newest last):

```
### S<n> · <name> · done <date> · tag stage-S<n>
Done: files and features (short)
Decisions/assumptions: ASSUMPTION-<n> ...
Deviations from the prototype: ... (reason)
Design additions: ... (screenshot path)
Measured: contrast ..., tests (fast/smoke/full counts), timings ...
Open questions: ...
Human tasks created: H...
```

### S0 · Adopt the repo, preflight, baseline · done 2026-10-08 · tag stage-S0
Done: branch `build/v1`; handoff copied in (`docs/`, `design/`, `repo-patch/`, `PROMPT.md`, `VERSION`); `repo-patch` applied (CLAUDE.md intro, pre-answered decisions, iPhone-only line, languages, sibling folders; `TARGETED_DEVICE_FAMILY = 1`; iPad orientation key removed; bundle ids `com.bellohub`, `.BelloHubTests`, `.BelloHubUITests`; `.gitignore`); no `iagoxavierdelima` id left outside docs; entitlements moved to `SupportFiles/` with iCloud/CloudKit, Push and App Attest (`APP_ATTEST_ENVIRONMENT` per configuration in `App.xcconfig`) and `UIBackgroundModes = remote-notification`; device build signed with `-allowProvisioningUpdates`; Crashlytics removed; `firebase/` with `firebase.json`, `.firebaserc`, deny-all `firestore.rules` and `storage.rules`, `firestore.indexes.json`, `config/{dev,staging,prod}.json`; Firestore `(default)` created in `eur3` in `bello-hub` with deny-all rules deployed; `scripts/check-privacy.sh` (Firebase, SwiftData/CloudKit, print, analytics boundaries) wired into `check-warnings.sh`; `scripts/fetch-fonts.sh`; this file with the market table and 97-row traceability.
Decisions/assumptions: ASSUMPTION-1 to ASSUMPTION-8.
Deviations from the prototype: none (no UI yet).
Design additions: none.
Measured: baseline before edits 9 unit + 1 UI test, all passing; after edits `scripts/test.sh fast`, `smoke` and `full` pass (Fast now has 5 unit tests because the 4 crash-policy tests left with Crashlytics); `scripts/check-warnings.sh` reports zero warnings on simulator, device and Release; `scripts/check-project-settings.sh` clean. One UI smoke run failed once with the simulator reporting `Busy` right after the Fast run; a rerun passed (infrastructure flake, not a code failure).
Open questions: see the top of this file (one Firebase project instead of three; Storage bucket; Crashlytics FYI; `gh` login).
Human tasks created: H17; notes added under H1 and H4.

### S1 · Design system, fonts, motion, catalog, localization infrastructure · done 2026-10-08 · tag stage-S1
Time: about 1 h 10 min (S0 took 20 min; both include reading the docs and a lot of waiting for builds).
Done:
- Tokens: `Palette` (light/dark and Increase Contrast pairs), `StatusPalette`, `AvatarPalette`, `HeroPalette`, `Typography` (Fraunces + DM Sans, variable fonts, `FontRegistry`), `Spacing`, `Radius`, `Elevation`, `Icon`, `Motion`.
- Motion kit: `MotionPolicy`, `MotionArrival`, `StaggeredStack`, `motionBar()`, press and haptics in the button style, `SuccessSeal`, `HeroSurface` (drift and sheen with the limits of `docs/09`), `Directional`.
- Components: `BelloButtonStyle` (variants and chips), `Avatar` + `Initials`, `StatusChip`, `SectionHeader`, `ListCard` + `belloCard()`, `InsightTile`, `HeroCard`, `EmptyState`, `SheetHeader`, `BelloTextField`, `InlineNotice`, `Skeleton`, `OfflineBanner`, `FooterNote`.
- DEBUG Design Catalog (`-designCatalog`, with `-uiLocale`, `-catalogSection`, `-catalogTextSize`, `-catalogDark`) and `LaunchOptions`.
- Localization: `Localizable.xcstrings` and `InfoPlist.xcstrings` with all fourteen localizations, `knownRegions`, `Config/App-Info.plist` (localizations, remote-notification), `scripts/{check-strings,derive-locales,merge-strings,export-strings,import-strings}`, `Config/Locale/` batches and overrides, glossary extended to all localizations (46 terms), `AppLocalization` (resolution rules), `RegionPreset` + `regions.json` (24 regions) + `RegionCatalog`, `PhoneNormalizer`, `PhoneFormatter`, `DigitNormalizer`, `BidiIsolate`, `Formatters`, `WeekConfig`, line-height multiplier for `ar` and `hi`.
- Tooling: `scripts/check-strings.sh` runs inside `test.sh fast`; `check-warnings.sh` also builds the test targets; `check-project-settings.sh` verifies `knownRegions` and the Info.plist fragment; an `xcodebuild` watchdog in `scripts/lib.sh`.
- `DESIGN.md` rewritten (identity, tokens, typography, motion, components, catalog, accessibility).
Decisions/assumptions: ASSUMPTION-9 to ASSUMPTION-15.
Deviations from the prototype: `fieldBorder` darker (3:1, the prototype's is 1.4:1); avatar initials darker for sage and peach (4.0:1 in the prototype); hero secondary text is a solid color instead of cream at 68 %; tab bar tint is `ink` (the prototype's selected tab is graphite).
Design additions: none.
Measured: contrast, every text pair in light, dark and both with Increase Contrast: all at least 4.5:1 and no pair worse with Increase Contrast; UI parts at least 3:1 (`fieldBorder` 3.6 light, 3.9 dark on `bg`); hero text 8.1:1 (primary) and 5.9:1 (secondary) at the lightest glow point. Unit tests: 99 in 16 suites (0.12 s); smoke: 3 UI tests (25 s); Full also runs the accessibility audit of the catalog (clipped text and element description) in `en`, `pt-BR`, `de`, `ar` and `hi` at the default size (112 s) and at AX5 (111 s), and with doubled strings (22 s): all clean. Strings: 34 keys in 14 localizations, check passes (negative-tested: missing language, placeholder, plural category, empty value, stale derived, hard-coded text). `check-warnings.sh`: zero warnings on simulator, device, Release and the test targets.
Findings worth keeping:
- `Font.custom("Fraunces").weight(.medium)` resolves to `wght` 500 (identical to an explicit variation), so no custom font plumbing is needed.
- `INFOPLIST_KEY_UIBackgroundModes` is not a supported key: it produced nothing, so `remote-notification` was missing until the Info.plist fragment was added.
- An `accessibilityIdentifier` on a container replaces the identifiers of its children. Identifiers go on elements.
- Xcode's right-to-left pseudolanguage launch arguments do not flip SwiftUI layout; the real `ar` run (first chip on the right, mirrored hero) is the RTL check.
- Spanish and Portuguese four-digit grouping, French narrow no-break space, Hindi lakh grouping, German and Turkish currency and the documented week-start and clock defaults all matched the doc (asserted, hand-verified quirks).
- Xcode 27 sometimes keeps `xcodebuild test` alive for minutes after the tests finish; the watchdog stops it once the log shows the run is complete and idle.
Open questions: see the top of this file.
Human tasks created: none. H12 (fonts) was not needed: the network allowed the download.

### S2 · Domain, persistence, vault, keys, sync spike · done 2026-10-08 · tag stage-S2
Time: about 45 min of work (17:05 to 17:50), including the D40, D41 and D42 decisions arriving mid-stage.
Done:
- Domain structs and persisted enums with safe fallbacks (`PersistedEnum`: an unknown raw value never crashes, never widens who sees a photo, never blames a client).
- Pure rules, all taking `now`: `RecordLockPolicy`, `HabitsCalculator`, `FollowUpPlanner` (follow-ups, win-back, birthdays), `FreeSlotsCalculator`, `WaitlistMatcher`, `SessionPlanProgress`, `CancellationEvaluator`, `NoShowEvaluator`, `QuietHours`, `Pricing`.
- Vault: `SecretBox` (AES-256-GCM), `KeyDerivation` (root key, vault key, inbox X25519 key pairs per generation), `RecoveryPhrase` (12 words, BIP-39 list fetched and verified by `scripts/fetch-wordlist.sh`), `VaultFieldCodec` (associated data `kind|id|field`), `KeyManager` over `KeychainKeyStore` (iCloud Keychain, synchronizable) with an in-memory store for previews.
- Persistence: one SwiftData table (`VaultItem`, see the spike), `ClientRecordRepository` as three focused protocols (`ClientRepository`, `AgendaRepository`, `TreatmentRepository`), `SwiftDataClientRecordRepository` (an actor), `InMemoryClientRecordRepository` (DEBUG), `VaultMigrationPlan`, `VaultContainerFactory`, change streams.
- D42: `RegistrationQuota` (the only place that knows the number 10), `RegistrationLedgerEntry` (id and date only, never removed by a delete; the repository appends it the first time a client id is saved), `PlanSavings`, `PlanProduct`; strings for the limit message, counter and paywall in all fourteen localizations (`s2-registration-limit.json`).
- `SyncStatus`, `SyncStatusReducer`, `SyncStatusService`, `CloudKitSyncMonitor` (the only file that knows CloudKit error codes).
- `docs/spikes/SPIKE-swiftdata-cloudkit.md` with the verdict (GO) and the two-iPhone checklist; independent known-answer vectors in `scripts/vault-vectors.py`.
Decisions/assumptions: ASSUMPTION-16 to ASSUMPTION-23; owner decisions D40, D41, D42 recorded in `docs/02-DECISIONS.md`.
Deviations from the prototype: none (no UI). Deviations from the docs: the vault is one table instead of one `@Model` per type (reason in the spike and in `docs/05`); `masterKey` is called `rootKey` in code (SwiftLint's inclusive-language rule), with the HKDF label still `"master"` because it pins the keys.
Design additions: see the table below (D42 screens).
Measured: 302 unit tests in 42 suites (2 s); 3 UI smoke tests; `scripts/check-warnings.sh` zero warnings on simulator, device, Release and the test targets; `check-project-settings`, `check-privacy` and `check-strings` clean. Key derivation matches vectors computed without CryptoKit (HKDF from the standard library, X25519 as the RFC 7748 ladder checked against the RFC's own vector); the four published BIP-39 vectors and the list's SHA-256 match; an AES-GCM known answer from the NIST specification matches. The sentinel test scans the database, its write-ahead log and the external-storage folder for 28 sentinel strings across every sensitive field and finds none, while the clear columns do show the name (so the scan is not blind). Daylight saving: 00:00 to 05:00 offers 4 slots on spring-forward days and 6 on fall-back days in Lisbon, Madrid and New York, and 5 on every day in Mexico City and São Paulo.
Findings worth keeping:
- SwiftData's default `.automatic` CloudKit setting switches mirroring on by itself when the app has the iCloud entitlement; the mirroring delegate logged sync errors in a test that used the default. The factory always passes `.none` or `.private`.
- `INFOPLIST_KEY_UIBackgroundModes` was ignored (S1); `masterKey` trips SwiftLint's inclusive-language rule (renamed `rootKey`).
- A wrong key must not look like an empty vault: if every item of a kind is unreadable the call fails; a partial failure skips the damaged record and logs only its id and kind.
- 23:59:59 versus 24:00:00 and the lock being 24 real hours (not a calendar day) are tested, including across a daylight-saving change.
Open questions: ASSUMPTION-18 (re-signing up with the same phone after deleting the account restarts the count of 10).
Human tasks created: none new. H2 (CloudKit schema to Production) and H3 (two iPhones) now have the concrete checklist in the spike report.

### L · Legal drafting pass for every market (D40) · done 2026-10-08 · tag stage-L
Time: about 16 min of wall clock by the machine clock (17:21 commit of S2 to 17:37), writing in seven batches.
Done:
- 98 drafts under `legal/<document>/<localization>/2026-10.md`: terms of use with the data processing agreement, privacy policy, booking-page client notice, health-form consent, photo consent, guardian consent for minors, and the wording of copy and deletion requests, each in all fourteen localizations. About 46,000 words.
- Each text names the law of its market (LGPD, RGPD/LOPDGDD, UK GDPR and the Privacy Acts, LFPDPPP, US state laws including Washington's My Health My Data Act, KVKK, Indonesia's PDP Law, India's DPDP Act, the Saudi and UAE laws) and uses the product facts in `legal/README.md` (clinical data on the iPhone, sealed mailbox, 7-day and 30-day retention, no analytics, on-device AI, the first 10 registrations free).
- `legal/README.md` (layout, fill-in fields, the facts sheet), `legal/STATUS.md` (the generated table plus ten open points for a lawyer), `scripts/check-legal-status.sh` and `.py`, wired into `scripts/test.sh fast` and `full`. The checker fails on a missing file, a missing header field, an unknown placeholder, a header that does not match its folder, or a forbidden claim.
Decisions/assumptions: ASSUMPTION-24 and ASSUMPTION-25 below.
Deviations from the docs: none. Nothing is claimed as compliant anywhere; every header carries `status: draft` and `review: LEGAL-REVIEW`.
Measured: `scripts/check-legal-status.sh` reports 98 documents, 7 kinds x 14 localizations, all present, exit 0.
Findings worth keeping:
- The system Python is 3.9 and rejects a source file with long non-ASCII lines unless it starts with a coding declaration (`# -*- coding: utf-8 -*-`); the generator scripts live in the scratchpad, not the repo.
- Facts that differ by market are written into the market's own text (Brazil 15 days, Mexico 20 business days, Turkey's article 11 rights, the United States HIPAA note), so `legal/STATUS.md` point 4 asks the lawyer to confirm them.
Open questions: the operator identity (H17) fills `{{OPERATOR_NAME}}`, `{{OPERATOR_ADDRESS}}`, `{{OPERATOR_EMAIL}}`, `{{WEB_BASE_URL}}` and `{{EFFECTIVE_DATE}}`; until then the in-app screens must show these texts with the fields visibly pending in DEBUG and block the Release build (S11 gate).
Human tasks created: none new; H17 now also covers the operator fields.

### S3 · Shell, onboarding, session, lock · done 2026-10-08 · tag stage-S3
Time: about 1 h 30 min of work (17:38 to about 19:10 by the machine clock, after plan item L), including a run on the owner's iPhone and three rounds of accessibility audit fixes.
Done:
- State gate: `RootView` over `RootGate` (welcome → sign-in → setup → locked → app), driven by `SessionService`, `AppLockService` and `DefaultsKey`; Services are `@State` at the root and distributed with `.environment`. `AppDependencies` builds the live set, or an in-memory set for UI tests.
- Session: `AuthProvider` protocol, `SessionService`, `LocalDevAuthProvider` (DEBUG: any phone, code 123456), `UnconfiguredAuthProvider` (Release until S8). Phone sign-in screen with the country code menu, auto-verify on the sixth digit, a 30 second resend countdown and every error spoken.
- Lock: `LockPolicy` (grace 0/30/60/300/900 s, default 60), `AppLockService` over `BiometricAuthenticating` (`LocalAuthentication`, device-owner policy so a failed face offers the passcode), the Locked screen (scrollable, auto-prompts once), `PrivacyCover` over everything while the scene is not active, the key cleared from memory on lock.
- Vault additions: `BusinessRepository` (profile, tags, record template, and `saveOnboarding` that stores everything together) in the SwiftData and in-memory repositories, new `VaultKind`s `profile`, `tag`, `recordTemplate`; `VaultService`, `ProfileService`.
- Onboarding: 8 steps in one `OnboardingViewModel` (About you with region, Profession, Services with the custom-service sheet, Terminology with the client term and her own names, Tags, Record fields and intake, Permissions, Ready), pure rules and builder in `Screens/Onboarding/Support/` (`OnboardingRules`, `OnboardingSuggestions`, `OnboardingBuilder`, `PriceInput`).
- Profession catalog as data: `Resources/Professions/professions-<localization>.json` for the 14 localizations (9 professions; 51 services, 49 tags, 63 record fields each), `ProfessionCatalog` loader, `scripts/check-professions.sh` (runs in `test.sh`).
- Shell: five tabs on the system `TabView` (Home, Clients titled with the term she chose, Calendar, Alerts, More), honest empty states, More with her profile card, Lock now and Sign out.
- Design system: `BrandMark`, `BrandLockup`, `ChoiceCard`, `FlowLayout`, `StepProgressBar`, `ToggleRow`, `GlowBackdrop`, `Text.prompt`; `BelloTextField` gained `identifier`.
- Strings: 167 new keys (212 in the catalog) in all 14 localizations (`s3-entry`, `s3-setup`, `s3-shell`, `s3-region`); usage descriptions for Face ID, microphone, camera and contacts localized in `InfoPlist.xcstrings`.
- `scripts/run-device.sh` builds, installs and launches the Debug app on a paired iPhone; `scripts/test.sh` takes `ONLY_TESTING=<suite>`.
Decisions/assumptions: ASSUMPTION-26 to ASSUMPTION-34; the Design additions table has six S3 rows.
Deviations from the docs: the draft is not saved across a killed app (ASSUMPTION-28); the booking link and the import shortcut on Ready wait for S8 and S4; Sign out is in More until S10.
Design additions: see the table below (About you, sign-in without email, terminology term, six-segment progress, Ready link, empty states).
Measured: about 410 unit tests in 64 suites pass in about 2 s (S2 had 302 in 42); the fast and smoke plans pass; `scripts/check-warnings.sh` zero warnings (simulator, device, Release, test targets). Contrast measured by unit tests (the backdrop's strongest point for `ink`, `ink2` and `coralText`; `roseText` stays off the glow). Accessibility audit (clipped text and element descriptions) of every onboarding screen, Home, More and Locked in `en`, `pt-BR`, `de`, `ar` and `hi`, at the default size and at AX5: clean, with two documented false positives (Devanagari text and the phone field).
Findings worth keeping:
- Apple's `.contrast` audit flagged 14:1 buttons (shadow), disabled controls and 5:1 secondary text, so the audit suites skip it and contrast is measured exactly by the unit tests. It did find real problems: the system placeholder gray (about 2:1, now `Text.prompt` in `ink2`), the pale rose "hub" wordmark (2.4:1, now `roseText`) and `roseText` links on a glow (4.0:1; the glow is now small and `roseText` stays below it).
- "Text may be clipped at larger Dynamic Type sizes" is the audit's way of saying a screen does not scroll: the Locked screen needed a `ScrollView` with a minimum height; `ViewThatFits` left an empty zero-size element at AX5, so adaptive rows use `FlowLayout` or `dynamicTypeSize.isAccessibilitySize`.
- The system tab bar does not pass accessibility identifiers to its buttons: UI tests find tabs by position.
- A confirmation dialog's button matches twice in XCUITest; use `.firstMatch`. `Wait.untilMain` is the helper for main-actor state.
- Glossary rule applied to every UI string: neutral forms ("cliente", "Kundschaft"), no feminine plural. The legal drafts still use feminine forms in places (`legal/STATUS.md` point 11).
- Turkish "uygulama" means both app and treatment; treatments are "işlem" in the app and in the legal drafts.
Open questions: none new.
Human tasks created: none.

### S4 · Clients and the client record · done 2026-10-09 · tag stage-S4
Built by four parallel agents on the contract `407427e` (notes in `docs/agent-notes/{clients-ui,import,health-forms,tags-record-template}.md`, which keep the full detail), integrated by the coordinator on 2026-10-09 after a session limit (merge commits `0e5ba77`, `f172479`, `b9912de`, `8285942`).
Done:
- Clients (2.2, 4.1 to 4.4): `ClientsTabView` over `ClientsRoute`, list with search, filter chips (incl. Archived), sort, the win-back strip, 2,000-client performance test; profile (hero, habits, knowledge, health and consent row, session plan card); New client sheet through the D42 gate with an inline duplicate notice; edit with Restore and merge (`ClientMerger`, `mergeClient` on both vaults with contract tests); knowledge editor; `PhoneLauncher`.
- Import (4.6): CSV parser (UTF-8, UTF-16, Windows-1252), column mapper, row rules, system contact picker, file importer, mapping screen, result with the D42 "n more need a plan" card; the import shortcut on the last setup step.
- Health and consent (4.5) and Client forms (6.14): versioned health form model per profession, sealed `patchTest` vault kind, `ConsentKind.guardian` and the minors flow (D17), the legal texts bundled per language with `scripts/check-legal-resources.sh` and `check-health-forms.sh`, signed text kept with version and language.
- Tags (6.12), Record fields (6.13) and More (2.5) with `MoreTab` over `MoreRoute`; `ProfileService` edits; tag deletion that cleans clients in one write.
- Design system: `TagColor`, `TagDot`, `ErrorNotice`, `BelloNoteField`, `FlowLayout(wrapsLongChildren:)`, `SheetHeader(closeIdentifier:)`.
- Integration fixes: `FlakyHealthRepository` gained `mergeClient`; `HealthContrastTests` named a pair that does not exist (`sage on surface`); the health UI helper closes the keyboard before it scrolls to a chip (the drag landed on the keys and the chip was lost); the `legal.draftNote` line was removed from 4.5 and 6.14 because `legal/STATUS.md` says the app never shows the word "draft".
Decisions/assumptions: ASSUMPTION-35 to ASSUMPTION-48.
Deviations from the prototype: see `DESIGN.md` "Changes from the prototype (S4)" and the Design additions table (S4 rows).
Measured: fast 988 unit tests in 131 suites pass; UISmoke 18 UI tests pass (453 s); `scripts/check-warnings.sh` zero warnings on simulator, device, Release and the test targets; `scripts/check-strings.sh` passes (597 keys, 14 localizations). Audits run by the agents at AX5 and default size: Clients in `en`, `ar`; Import in `en`, `pt-BR`, `de`, `ar`, `hi`; Health in `en`, `ar`; More in `en`, `ar`, `hi`, `pt-BR`, `de` (AX5 `pt-BR`, `de`, `ar` for More not rerun after its last test-only scroll change). Not run: `scripts/test.sh full` with every audit in five languages (about 1 h); the tag `stage-S4` also carries the S5 contract commit `78a7317`, made before the last fixes.
Findings worth keeping:
- Swift Testing has its own `Tag`: in test files write `BelloHub.Tag`.
- XCUITest thinks anything inside a scroll view is visible even under a floating bottom bar; drag then hold before a tap (`scrollAboveBottomBar`), and close the keyboard first.
- `Calendar.current` is Islamic under `ar_SA`: take every year from a Gregorian calendar in the business time zone.
- A UTF-16 file without a BOM in ASCII letters is valid UTF-8 (every other byte NUL): test UTF-16 first.
- Bounds on 2,000-row pure code are measured in thread CPU time (`CPUTime.measure`); wall clock under parallel suites on Debug is noisy.
- `-AppleInterfaceStyle Dark` does not switch an XCUITest run; `xcrun simctl ui <udid> appearance dark` does.
- Agents sharing the scratchpad must use slice-specific script names.
Open questions: should the D42 gate own the phone-clash check on edits (today the form checks); phone-less contacts imported twice become two clients; does a minor turning 18 change her form; where `{{OPERATOR_*}}`, `{{WEB_BASE_URL}}`, `{{EFFECTIVE_DATE}}` come from (H17).
Human tasks created: on a real iPhone, check the contact picker (multi-select, labelled phones, birthdays) and the file importer with CSV from Excel for Windows and from Numbers (added to H8).

### S5 · Business setup · done 2026-10-09 · tag stage-S5
Built by two Sonnet agents on the contract `78a7317` (notes `docs/agent-notes/s5-services.md`, `s5-booking.md`); both died once of the session limit and were finished by new agents; integrated by the coordinator (merge commits after `1378a7a`).
Done:
- Services (6.1, 6.2, 6.3), Products (6.4), Credentials (6.10), Team (6.11, static): `Product`, `Credential`, `CatalogRepository` on both vaults, contraindications from the health-form catalog tokens, patch-test flag, reorder through `PositionRules`, price input read the way each language writes it (`PriceInput` fixed for Arabic digits and Brazilian decimals).
- Availability (6.5), BookingSettings (6.7) with pause and return date, ShareLink (6.8, QR with CoreImage), CancelPolicy (6.16), NoShowPolicy (6.15), QuickReplies (6.9): `BookingSetupService` (injected from `RootView`), `BookingSetupRepository` on both vaults, `BookingSlug`, `BookingLink`, `BookingPause`, `PolicyRuleText` (one owner of the client-facing rule text, all 14 localizations), `QuickReplyRenderer`, `BookingRepository` protocol with an offline implementation (the server arrives in S8).
- Decisions/assumptions: ASSUMPTION-49 to ASSUMPTION-58.
Deviations from the prototype: `DESIGN.md` "Changes from the prototype (S5)".
Measured: fast 1362 unit tests in 166 suites pass; UISmoke 21 UI tests pass (631 s); `scripts/check-warnings.sh` zero warnings on simulator, device, Release and the test targets; `scripts/check-strings.sh` passes (1,032 strings merged, 14 localizations). Audits `ServicesAuditUITests` and `BookingSetupAuditUITests` run in `en` and `ar` at default size and AX5; not run: `pt-BR`, `de`, `hi` for them, dark mode, `scripts/test.sh full`.
Open questions: do saved policies apply to bookings already made (today they keep their snapshot, the prototype footer said otherwise; owner); should "Always" return as a no-show counting period (needs a model case and the server's `countingMonths`); should the credentials page switch survive with no credential; should these screens follow `clientTerm` instead of "clients".
Human tasks created: none.

### S6 · Home, calendar and appointments · done 2026-10-09 · tag stage-S6
Built by three slices (notes `docs/agent-notes/s6-calendar.md`, `s6-appointment.md`, `s6-home.md`) on the contract (`AppointmentService`, `AppointmentTransitions`, `AgendaRoute`, `AgendaSheet`); also merged in the same integration: the S7 treatment flow front end (5.1 to 5.9, D53; `docs/agent-notes/s7-flow.md`) and the S8 publish slice (the booking link works end to end, `docs/agent-notes/s8-publish.md`).
Done: day and week calendar with the warnings engine, NewAppointment, Reschedule, BlockTime, WeekGlance; appointment detail with cancel, no-show, running late, before-you-start, messages through WhatsApp, session plan, no-show history; Home, follow-ups, win back, Alerts (local), shared states, local notifications with no names; time blocks in the vault.
Measured: fast 1710+ unit tests pass; UISmoke 48 UI tests pass; `scripts/check-warnings.sh` zero warnings on simulator, device, Release and the test targets; `scripts/check-strings.sh` passes (1596 strings, 14 localizations). Audits (`en`, `ar`, default size and AX5) for Calendar, Appointment, Home; not run: `pt-BR`, `de`, `hi`, dark mode inspected by eye, `scripts/test.sh full`.
Decisions/assumptions: see each notes file (to fold into the table at the next consolidation); Design additions: see each notes file.
Open questions: Home quick actions are "New appointment" and "Week at a glance" only; Alerts holds local alerts until S8 inbox.

### S7 · Treatment record front end (D53) · done 2026-10-10 · tag stage-S7
Merged earlier with S6 (`docs/agent-notes/s7-flow.md`, `s7-record.md`): 5.1 to 5.9 with voice and AI as unavailable stubs, the manual form fully real; 4.7, 4.9, 4.10; 7.5 AISettings (row in More → Preferences). Tagged at the 2026-10-10 integration head (fast 2008, smoke 42, zero warnings).

### S8 · Backend and iOS integration (partial) · tag stage-S8 on 2026-10-10
Done: backend and web (D55 deployed to dev 2026-10-10), the publish slice (booking link live), inbox services (sync, mailbox, outbound queue, push), and after the tag the inbox screens 2.9, 2.10, 2.11 with their Alerts cards, tests and audit (DESIGN.md "Changes from the prototype (S8 inbox)"). Open: `OfflineAccountDeleter` and `OfflineSubscriptionVerifier` swaps to the server, mailbox and push service unit tests. The tag marks the integration head, not the stage exit.

### S10 · Account and settings · done 2026-10-10 · tag stage-S10
Done: 7.1 to 7.4 and 7.6 to 7.10 (`docs/agent-notes/s10-account.md`): account with delete-account cascade, language and region, plan and paywall over StoreKit 2, notification settings, integrations, privacy with the legal notices, export all (ZIP of CSVs and a PDF), recovery key with restore from Locked, help. Also D55 iOS (`docs/agent-notes/d55-ios.md`): consent status records with an optional photo or file replace the consent texts and signing.
Measured: fast 2008 tests in 278 suites; smoke 42 UI tests; `check-warnings.sh` zero warnings; strings 2142 keys in 14 localizations. Audits of the slice (`AccountAuditUITests`, `HealthAuditUITests`) are in the Full plan; not run in this integration.
Decisions/assumptions: see the two notes files (delete-account order, paywall = Plan screen, device settings survive deletion, consents as records). Design additions: DESIGN.md "Changes from the prototype (S10)" and "Changes from D55".

### S9 · Client web app against the real app and backend · done 2026-10-10 · tag stage-S9
Done (`docs/agent-notes/s9-web.md`, gap table of 8.1 to 9.9): the web app built in S8 checked screen by screen against docs/10, docs/06 and the prototype; built what was missing: the waiting-list offer link `/{slug}/time?offer=<key>` (`getHold`, converts her hold), the Bk-1 approval notice, the Bk-8 health card by `intakeRequired`, the Cl-7 "Health form" label (D55). **Found and fixed on the iOS side: the app never published her health form** (`publishProfile.profile.intake` now carries the current template in every booking language; before, `getFormContext` answered NOT_FOUND for every real professional), and check-in and data-request sent times were lost (browser milliseconds; `PayloadInstant`). Shared vectors both ways: the page's own sealed envelopes (`js-sealed.json`, 2 new schema-2 intakes built by the page's form code) opened and read by the app (`EnvelopeOpenerTests`), CryptoKit-sealed envelopes (`swift-sealed.json`, new) opened by the page's suite and Python; the Python cross-check had silently skipped and now runs. Exit tests strengthened: the egress test books, seals and sends a data request; no answer, question key or payload field name in any request; `submitSealed` carries `{token, envelope}` only. Flake fixed: e2e-local picked a slot of the previous day.
Decisions/assumptions: ASSUMPTION: the published form uses the catalog prompt as the label, `choices` as `multiChoice` with `none` last, no `required` flags (the app's form has none); the default template is stored as version 1 at the first publish. Not built on purpose (s9-web.md section 2): her rules list on Bk-9 (same snapshot as the D47 sentences), prices on Bk-9/Cl-3 (no price snapshot), "her reply to late" and the message link on an expired link (no API field), the portfolio switch.
Deviations from the prototype: offer link has no prototype screen (opens on Bk-5; ended offer = full-page state). DESIGN.md "Client web app (S9)".
Measured: web `scripts/test-web.sh full` green: lint, types, i18n (14 localizations, 400 keys), contrast 152/152, privacy gate, unit 233 passed (0 skipped), build, Playwright 191 passed / 15 skipped (Chromium 97, WebKit 82, low-end 12), Lighthouse median of 3 (mobile): `/maria` performance 0.99, accessibility 1.00; `/m/<token>` performance 0.99, accessibility 1.00; initial JS 48.1 KB gzip (budget 80), CSS 7.0 KB, sealing chunk 13.5 KB lazy. `scripts/e2e-local.sh` 6 passed (real functions on the emulators). iOS: fast 2056 tests in 288 suites; smoke 45 UI tests passed (+1 skipped tool, 27 min); `check-warnings.sh` zero warnings (simulator, device, Release, test targets). Deployed: Hosting to dev (`https://bello-hub.web.app`, page 200, CSP and no-store on `/m/**`, `getHold` NOT_FOUND for an unknown slug, SRI hashes in the HTML); functions not redeployed (`firebase/` unchanged).
Open questions: none new; backend fields for price and late-reply snapshots if wanted.
Human tasks created: H8 extended (offer link from WhatsApp; her form on the page after going online).

### D56 · Smart slots · done 2026-10-10 (after S9, before S11)
Done (`docs/agent-notes/smart-slots.md`): `FreeSlotsCalculator` / `freeSlots.ts` plan `all` + `recommended` (anchors, segments with buffered edges, extra and processing time, slot step incl. match-the-service, compact day with per-gap fallback); `getSlots` returns `more`; holds, bookings, reschedules, waitlist offers and matching use it; timing snapshots on bookings and holds; app: service "Time around the visit", Booking settings "Start times" and "Keep my day compact", suggestions and warnings through the same engine, "Show all times" in the app and on the web (Bk-4, Cl-3, Cl-9); 17 app strings and 1 web string in 14 localizations.
Measured: shared fixture 239 free-slot cases (Swift-generated, TS-checked, `all` and `recommended`); functions unit 906, emulator 66 + 286, transport 19; web full green (unit 234, Playwright 191 + 15 skipped, Lighthouse 0.99/1.00); e2e-local 7 passed (new D56 story); iOS fast 2087 tests in 293 suites; smoke 48 UI tests (47 passed + 1 skipped tool); `check-warnings.sh` zero warnings. Deployed: all functions and Hosting to dev; smoke of the deployed page passed.
Fixed on the way: a stale mock server on port 4010 (from 2026-10-09) broke two e2e tests; `InboxRig` first-sync wait 3 s -> 20 s (two Fast-plan flakes).

### S11 · Localization completion and market readiness · done 2026-10-10 · tag stage-S11
Done (`docs/agent-notes/s11-localization.md`): audit of every string in the fourteen localizations against the glossary, the plural rules and the address rules. Main fixes: German app strings in *du* (about 330 were *Sie*), Indonesian in *kamu* (354), Turkish in *siz* (about 180) with client-facing texts kept polite; gender-neutral client wording in de/fr/es/pt/it; pt-PT without *você*, with *desmarcar*; en American and en-GB with 34 overrides; counted nouns through `term.*.count` (Arabic six forms, "12 Kundschaft" gone); one word per glossary term (aftercare, add-ons, patch test, treatment record, follow-up, subscription...); stale facts of D44 to D55 rewritten; profession names without slashes. New gates: `check-strings.sh --final` (style per localization, glossary, templates, navigation-title lists, `needs_review` only where listed), `NavigationTitleFitTests`, `LocalizationScreenshotUITests` (Full plan), `ClientTermCountTests`, functions and web ICS/email tests per localization, `import-strings.sh --self-test`; `merge-strings.py` refuses duplicate keys and merges InfoPlist batches. Reviewer round trip: export → `import-strings.sh <id> <csv> --reviewed` → batches + `Config/Locale/reviewed/` (`docs/review/README.md`, one file per wave-1 language). Message templates 14 × 16 kinds. Legal `2026-10-2` for the four documents in 14 localizations (EU = GDPR core + national annexes, `legal/EUROPE.md`; pt-BR LGPD); versions compared as numbers.
UI fixed: long navigation titles inline on settings-like and request screens (pt-BR 2.10 "Pedido de agendamen…" and ~25 others); FlowLayout keeps one-line chips at their natural width; recovery-key words in two columns (three cut "mountain"); the UI-test seed takes the `-uiLocale` language (More showed the English profession).
Measured: iOS fast 2095 tests in 295 suites (with `check-strings.sh --final`, the import round trip, legal, professions, health forms gates; strings 2232 keys + 5 InfoPlist in 14 localizations); smoke 48 UI tests (47 passed + 1 skipped tool; `CalendarUITests` rerun after its slot fix); `LocalizationScreenshotUITests` 3 tests green in all 14 localizations (213 screenshots, 33 min; de/ar rerun on the final head); every audit suite (14 suites, 38 tests, en/pt-BR/de/ar/hi, default and AX5) green after the fixes; `check-warnings.sh` zero warnings (simulator, device, Release, test targets). Functions unit 943 (ICS and email per localization). Web `test-web.sh full`: i18n 14 localizations 401 keys 0 problems, contrast 152/152, unit 248, Playwright 191 passed + 15 skipped, Lighthouse 0.99/1.00 on both pages, initial JS 48.4 KB gzip.
Deployed: Hosting to dev 2026-10-10 (web strings, legal texts, numeric legal version sort; page 200, `/api/getPublicPage` NOT_FOUND for an unknown slug). Functions not redeployed: only their tests changed.
Open: on today's day view a tap on an hour already past did not open New appointment and the day jumped to Monday (smoke at 11:35 in São Paulo; the UI test now taps an hour ahead; S12); Help and Privacy describe a per-client export/delete under Edit that the Edit screen lacks (`help.topic.deleteClient.answer`, `privacy.perClient.subtitle`; S12); every non-English string stays `needs_review` (no native reader, D41); the clipped-text audit skips Arabic and Devanagari (read by eye in the screenshots); Arabic tab title is the indefinite عملاء because the same plural is used inside sentences.
Human tasks: H10/H11 point at `docs/review/` and `legal/EUROPE.md`.

### S8 leftovers + S12 prep · done 2026-10-10 · merged into build/v1 at cf9d249 (no tag)
**2026-10-10: S8 leftovers, security-review gaps and S12 documentation, performance and accessibility done on
`s8-leftovers`** (notes `docs/agent-notes/s8-leftovers.md`, reviews `docs/agent-notes/security-review.md` and
`docs/agent-notes/accessibility-audit.md`). Server account deletion (resumable after a half-finished attempt) and
server plan verification (`appAccountToken` + `syncPlan`); client data deletion reaches the server through the
outbound queue ("Delete data" in 4.3); the registration count asks `reserveRegistrations` (ledger as cache, offline
replay); the page's inbox key is checked against the derived one (`keyMismatch` stops publishing) and Privacy shows
the form key; store protection set explicitly; recovery words hidden while recorded or shared; "From your clients"
in Alerts (check-ins with their photo, data requests, unopened forms) acknowledges each item; "Suggest another time"
on booking requests (new function `suggestBookingTime`, emulator tests; **needs a functions deploy**); "Cancels
often" on waitlist and requests. Unit suites for `MailboxService`, `PushService`. S12: `PrivacyInfo.xcprivacy`
(+ `check-privacy.sh` rule 7), App Privacy answers, App Store metadata in 13 localizations (`docs/store/`),
`PerformanceUITests` (cold start 1.39 s to Welcome, search over 2,000 clients 12 ms, peak 97 MB with 200 photos;
bounded full-size photo cache), `AccessibilityAuditUITests` (en and pt-BR, default and AX5, Increase Contrast and
Reduce Motion: clean after fixes; VoiceOver pass list for a device), breach plan `docs/BREACH-PLAN.md` (H18).
Fast 2179 tests in 309 suites, check-warnings zero, test-firebase green. Open: App Check (H5), hitch measurement and
the VoiceOver pass on a device, H14 before the server lifts the 10-client limit for a sandbox purchase.

Integration (S12 agent, 2026-10-10 17:10 to 17:45): merge `cf9d249` had no textual conflict; on the merged head `scripts/test.sh fast` 2179 tests in 309 suites passed, `scripts/check-warnings.sh` zero warnings (simulator, device, Release, test targets), `scripts/test-firebase.sh` green (unit 943, rules 66, use cases 289, transport 19), `scripts/test-web.sh full` green (i18n 401 keys, contrast 152/152, unit 248, Playwright 191 + 15 skipped, Lighthouse 0.99/1.00, initial JS 48.4 KB). The server contract changed on the helper's side only, so no regeneration was needed. **Deployed to dev:** all functions (new `suggestBookingTime` created) and Hosting; smoke: page 200, `/api/getSlots` answers (INVALID_ARGUMENT for a bad body), `/api/getPublicPage` NOT_FOUND for an unknown slug.

### S12 · Hardening and release readiness · done 2026-10-11 · tags stage-S12, v1.0.0-rc1
Done (`docs/agent-notes/s12-release.md`): the `s8-leftovers` merge stabilized and deployed (functions incl. `suggestBookingTime`,
Hosting); S11 bugs: the "past hour jumps to Monday" was a UI-test tap under the pinned week strip (the app opens a past
hour; helper fixed, hour-row rule unit-tested), per-client **Export data** under Edit (Help and Privacy now true, 14
localizations), "Created by " name; found and fixed: **Apple Calendar write-through** (the switch promised it; nothing wrote
events) and the missing **`NSCalendarsFullAccessUsageDescription`** (asking EventKit without it ends the app),
`InfoPlistUsageTests`, "Continue with phone" hidden where the provider cannot send codes (H20), launch screen in the page
colour, `BookingImporterTests`; accessibility audit in every Full run (en, Increase Contrast, Reduce Motion); security
re-check table (`security-review.md` section 6); App Store metadata lengths re-checked; TestFlight notes; README; H19 to
H22, D57 (v1 keeps manual WhatsApp and the e-mail code; no SMS, no Cloud API). Merged on the way: PR #1 (graphite and
orange palette, by the co-owner) and `link-copy` (press and hold the booking link on Account to copy it).
Measured on the old palette (head `7adf166`..`c642bdf`): `scripts/test.sh full` 5 h 43 min: unit 2,200 tests in 313
suites passed; UI 103 tests: 94 passed, 6 skipped (5 opt-in performance, 1 opt-in color review), 3 failed, all audit
walks losing a row after an AX5 audit re-laid a lazy list out or dragging a sheet closed (BookingSetup availability,
More record fields, Services catalog); the walks were fixed and the suites re-run on the final head (below).
`LocalizationScreenshotUITests` green (14 localizations 31 min, Arabic mirroring, double-length pseudolanguage).
`AccessibilityAuditUITests` en + pt-BR, default and AX5, Increase Contrast and Reduce Motion: clean.
`PerformanceUITests` (simulator, Debug): cold start 1.26 s to Welcome (budget 1.5), search over 2,000 clients 12 ms
(150), peak memory with 200 photos 96 MB (250); hitches, week render, photo save, vault timing: device (H19).
`check-warnings.sh` zero warnings; `test-firebase.sh` unit 943, rules 66, use cases 289, transport 19; `test-web.sh full`
unit 248, Playwright 191 + 15 skipped, Lighthouse 0.99/1.00, JS 48.4 KB gzip; `e2e-local.sh` 7 passed.
After PR #1 (graphite and orange palette) and the `link-copy` merge, on head `9bb014f`: `scripts/test.sh fast` 2,206
tests in 314 suites (contrast tests included); `check-warnings.sh` zero warnings (simulator, device, Release, test
targets); re-run UI suites all green: `LocalizationScreenshotUITests` (3 tests, 14 localizations, 32 min, 234 PNGs in
`build/screenshots/s12/`, not committed), `ColorReviewUITests` (light and dark), `AccessibilityAuditUITests` (en +
pt-BR, default and AX5, Increase Contrast, Reduce Motion), `BookingSetupAuditUITests` (8), `MoreAuditUITests` (2),
`ServicesAuditUITests` (2), `AccountUITests` (incl. the link copy), `AppleSignInUITests`, `CalendarUITests`,
`ClientDataDeletionUITests`, `MoreUITests`, `OnboardingUITests`, `LaunchUITests`. The three audit-walk failures of the old-palette
Full run were test navigation (a row a person reaches by scrolling: the audit re-lays lazy lists out at AX5, and a
drag past the top of the service form pulled the sheet closed), not app defects. **Final `scripts/test.sh full` on `9bb014f` (new palette): TEST SUCCEEDED in 5 h 50 min: unit 2,206 tests in 314 suites; UI 103 tests, 97 passed, 6 skipped (opt-in performance and color review), 0 failed.**
Deployed to dev: functions (all, `suggestBookingTime` created) and Hosting on 2026-10-10, smoke OK; nothing under
`firebase/` or `web/` changed afterwards, so no redeploy at the end.
Human tasks created: H19, H20, H21, H22; H13 rewritten (post-v1), H7 marked critical.

### Routine simplification A · done 2026-10-11 · tag routine-a-done
Done: item 1 interface language (`InterfaceLanguage`, `InterfaceLanguageService`, `InterfaceLocale`,
`String(interface:)`, root `\.locale` and layout direction, `MainView` rebuilt on a change with `MainNavigation` keeping
the tab and More stack, `AppleLanguages` for the next launch, notifications/push/record field and profession names in
the interface language, 150 `String(localized:)` call sites converted, gate `scripts/check-localization-sources.sh`);
item 2 `BrandMark` from the icon's SVG paths (`BrandPalette`); item 3 setup of three steps + Ready with the first
service and saved progress, word for clients in 7.2; item 4 Home (toolbar New appointment, Today card, To reach out
card, week row); items 5/6/12 `FollowUpQueue` + `FollowUpQueueService` + `MessageDeliveryState` +
`Appointment.reminderMarkedSentAt` (optional) + `MessageLogRepository.messageLogs(since:)`; item 7 visit closing
(`VisitClosing`, Aftercare step, Finish later, resume); item 8 manual form (More fields, Same as last visit).
Decisions: ASSUMPTION-routine-a-1: interface language is a device setting (UserDefaults), not synced; ASSUMPTION-
routine-a-2: "I sent it" rests a suggestion 14 days, "Later" 7; ASSUMPTION-routine-a-3: the aftercare message is the
quick reply, never the record's text (docs/06 section 8); ASSUMPTION-routine-a-4: `RootView` builds
`AppDependencies.shared` once (re-inits wiped UI-test defaults).
Deviations from the prototype: 1.6 to 1.9 no longer in the setup; 2.8 is a filter of 2.7; Home tiles removed.
Measured: fast 2259 tests in 327 suites; smoke 57 UI tests (6 skipped tools), the two failures of the first run fixed
and rerun green (Apple sign-in walk updated; Account flaked once, green on rerun); check-warnings zero; audits in
DESIGN/notes. Contrast: brand mark measured; no new text/background pair.
Open questions: none. Human tasks created: none (real-iPhone checks listed in the notes).

### Client messages and location · done 2026-10-12 · tag client-messages-done
Done: (1) `ClientLinkText` (full address, own line, no glued punctuation, no isolates) used by `QuickReplyRenderer`,
the WhatsApp greeting, the editor and language previews; server e-mail HTML keeps isolates out of `href`, links not
isolated in Arabic; `message-templates.json` puts `{link}` on its own line; the waitlist offer message (`Send` on 2.9,
`WaitlistOfferMessage`). (2) Owner callable `mintManageLink` (API.md 6.3, `ownerLinkMintedAt`, HMAC-derived token,
60/hour, five-token cap), `ClientLinkService` + `ClientLinkPlan` + `ClientLinkChoice`, the 3.6 sheet's "Preparing the
link" and quiet line, retry on Open; manage page "Change or cancel" first. (3) `BookingSetup.location`
(`BusinessLocation`, `LocationVisibility`, `BusinessLocationFormat`), Where you work screen, `PublishPayloads.location`,
`businessLocations/{uid}` + public copy, `lib/location.ts` (one visibility rule), `getBooking.location`, place block in
the confirmation, request-received (public only), approval and change e-mails (approval and change now mint a fresh
personal link), both ICS builders (`getIcs` now carries the page, D50), `PlaceCard` on the web, `{address}` and the
rewritten Confirm and Reschedule built-ins (`QuickReplyUpgrade` upgrades untouched ones). (4) E-mail HTML on the web
tokens, place box, Change or cancel button, `dir="rtl"`, `EMAIL_REPLY_TO`.
Decisions/assumptions: ASSUMPTION-cml-1: a request still waiting for approval never sees a confirmed-only address;
ASSUMPTION-cml-2: the app formats the address and builds the map links (Apple `?address=`, Google Maps URLs API with
the country's English name), the server only checks their shape; ASSUMPTION-cml-3: `{address}` carries the Google
Maps link only (it opens on any phone), e-mails and pages carry both; ASSUMPTION-cml-4: the Instagram bio line keeps
the short address (Instagram never links bio text); ASSUMPTION-cml-5: `mintManageLink` refuses cancelled, declined and
finished visits (the message then carries her booking page).
Design additions: Where you work screen and row; the 3.6 link line; Send on 2.9 (DESIGN.md "Client messages and
location").
Measured: fast 2385+ tests in 348 suites; check-warnings zero; firebase unit 1005, rules 67, use cases 331, transport
19; web unit 260, Playwright 228 passed + 15 skipped (one WebKit flake on the cancel chip, green 3/3 on rerun);
e2e-local 9; UI suites BookingSetup, Inbox, Home, Appointment, Publish, SuggestTime, More 16 passed; accessibility walk
"workplace" clean in en and pt-BR at default size and AX5. Contrast: no new app pair (all measured in
`BookingSetupContrastTests`); e-mail colors measured in `messaging.test.ts`.
Open questions: none. Human tasks: H7 note on `EMAIL_REPLY_TO`; H8 checklist extended (WhatsApp/Instagram opening the
exact link, e-mail links in Outlook/Gmail/Apple Mail, Apple Maps and Google Maps).

### Client records and agenda · written 2026-10-12 · not compiled (no tag)
Branch `claude/practical-dijkstra-hy0d79`, commits `867db07`, `1f4a3aa`, `700dd24`, `ac80c38`, `900f926`, `25e8aeb` and
the docs commit. Data: `TreatmentRecord.performedAt/status/finalizedAt/reaction/nextVisitReminder` (additive, old
records decode as finalized with no visit day), `ConsentRecord.recordID`, `SavedOption` (new vault kind, sealed name),
`RecordFieldSetting.isRequired/serviceIDs`, `NotificationPrefs.recordsToWrite`. Strings: `client-record.json`,
`visit-form.json`, `agenda-records-options.json`, `record-followups.json` and edits in older batches; check-strings,
privacy, localization-sources, professions and health-forms checks green on Linux. Not run: any build or test.

## Assumptions
| # | Assumption | Reason | Stage |
|---|---|---|---|
| ASSUMPTION-1 | `bello-hub` is treated as an environment of unknown role: only the empty database and deny-all rules are deployed to it. Real rules, functions and hosting are never deployed until `dev` and `staging` exist; all S8 and S9 tests run on the emulators | The brief allows real deploys to dev and staging only, and prod only gets the empty database and deny-all | S0 |
| ASSUMPTION-2 | Crashlytics and its dSYM upload phase were removed | `docs/04-ARCHITECTURE.md` section 8: no Analytics and no Crashlytics in v1, so no client text can leak through telemetry | S0 |
| ASSUMPTION-3 | The unused Sign in with Apple entitlement was removed from `BelloHub.entitlements`, and the file moved to `SupportFiles/` | The professional signs in with a phone code (D3, `04` section 3); `CLAUDE.md` section 3 puts entitlements in `SupportFiles/` | S0 |
| ASSUMPTION-4 | `scripts/check-privacy.sh` allows Firebase imports in `Managers/Booking`, `Managers/Session` and `Managers/Firebase` (bootstrap only) | `docs/04` places `FirebaseAuthProvider` in `Managers/Session`, while `docs/13` section 4 lists only `Managers/Booking` | S0 |
| ASSUMPTION-5 | `firebase.json` and `.firebaserc` live in `firebase/`, not the repo root | `docs/11` section 1 repo layout | S0 |
| ASSUMPTION-6 | The single `GoogleService-Info.plist` stays in `SupportFiles/` and keeps the app bundle test working | No per-environment projects exist yet | S0 |
| ASSUMPTION-7 | `2.5 More` (a tab root) is built in S3 with the shell; it appears in no stage list of `03-BUILD-PLAN.md` | The five-tab `MainView` is S3 | S0 |
| ASSUMPTION-8 | Local Node is v26; Cloud Functions will declare Node 22 in `engines` as the docs say | Installed toolchain differs from the target runtime | S0 |
| ASSUMPTION-9 | Pure localization types (`AppLocalization`, `RegionPreset`, `RegionCatalog`, `PhoneNormalizer`, `PhoneFormatter`, `DigitNormalizer`, `BidiIsolate`, `Formatters`, `WeekConfig`) live in `Models/Locale/` (Foundation only); only the bundle loader is in `Managers/Locale/` | `CLAUDE.md` section 2: Models are pure, Managers touch the outside world. `docs/04` draws them all under `Managers/Locale/` | S1 |
| ASSUMPTION-10 | Strings are authored as batch files (`Config/Locale/strings/*.json`, twelve native languages per row) and merged into the catalog by `scripts/merge-strings.py`, which derives `es-419` and `en-GB`. The catalog stays the committed artifact | Writing 14 languages by hand in the catalog JSON does not scale to about 1,500 keys | S1 |
| ASSUMPTION-11 | `Config/App-Info.plist` carries the keys `INFOPLIST_KEY_*` cannot express (`CFBundleLocalizations`, `UIBackgroundModes`) and is referenced by `INFOPLIST_FILE` in `App.xcconfig` | Measured: `INFOPLIST_KEY_UIBackgroundModes` produced nothing | S1 |
| ASSUMPTION-12 | `Palette.accent` is `roseText`; the tab bar tint is `ink` | The prototype's selected tab is graphite; rose is for links and actions | S1 |
| ASSUMPTION-13 | Fonts are registered at launch with `CTFontManagerRegisterFontsForURL` (`FontRegistry`), not through `UIAppFonts` | `UIAppFonts` is an array that xcconfig keys cannot express and the Info.plist fragment would duplicate the list | S1 |
| ASSUMPTION-14 | Strings with arguments use `LocalizedStringResource("semantic.key", defaultValue: "...\(arg)")`, never `Text("key \(arg)")` | The latter looks up the key `key %@`, which does not exist (found in the catalog) | S1 |
| ASSUMPTION-15 | `docs/strings/message-templates.json` is extended in S6, where the messages are first used; the glossary was extended in S1 as the build plan says | The templates have no consumer before S6 | S1 |
| ASSUMPTION-16 | A **new client who books online after the free registrations are used, without a plan**, arrives as "waiting for approval" (`Bk-10-Review`) and the paywall appears when the professional approves | The owner asked for the limit on online booking too, but a professional is not present at booking time; this never loses a request and never blocks existing clients | S2 |
| ASSUMPTION-17 | The server counter is the authority; the iCloud ledger (ids and dates only) backs it up and the app uses the larger count; offline the cached count is used and the server reconciles by client id | Survives reinstall and a new device with the same Apple ID even offline, and cannot be reset by deleting local data | S2 |
| ASSUMPTION-18 | **Open question for the owner:** deleting the whole account and signing up again with the same phone number would start a new count of 10. v1 does not keep a tombstone (a stored hash of the phone and the count) because that would hold data after an erasure request | Avoids retaining personal data after account deletion; say if you prefer the tombstone (needs a line in the privacy policy) | S2 |
| ASSUMPTION-19 | Contact and spreadsheet imports go through the same gate: an import stops at the remaining free slots and offers the paywall for the rest | "Every way a client is created" | S2 |
| ASSUMPTION-20 | The paywall is the `Plan` screen opened as a sheet, not a new screen; other storefronts than EUR, USD and BRL use Apple's equalized price (the owner can set them in App Store Connect) | Keeps the 97-screen scope; the owner gave three regions | S2 |
| ASSUMPTION-21 | The vault is one SwiftData table (`VaultItem`) with clear index columns, plain JSON and a sealed sensitive part | The CloudKit schema only grows; a new kind of record is a new `kindRaw`, not a new CloudKit field | S2 |
| ASSUMPTION-22 | A health form from the mailbox is deduplicated by `importedFromItemID`, kept in a clear index column (an opaque id, not content) | Idempotent import after a crash between import and acknowledge | S2 |
| ASSUMPTION-23 | Concurrent edits of the same record on two devices resolve last-writer-wins for the whole record | One JSON value per record; the second device is usually idle; to be confirmed on two phones (spike checklist step 4) | S2 |
| ASSUMPTION-24 | The legal texts are shipped as bundle resources and shown in the app by `textVersion` (the file name, `2026-10`); a change is a new file and each acceptance stores the version it accepted | Old versions must stay readable for the record, and consent is only meaningful for the exact text shown | L |
| ASSUMPTION-25 | One text per localization serves every market that localization covers (for example `en-GB` for the United Kingdom, Ireland, Australia, New Zealand and South Africa; `de` for Germany, Austria and Switzerland; `ar` for Saudi Arabia and the UAE), with the regulators of each named inside | Fourteen localizations is the product's scope (D41); a text per country would be about 40 sets nobody can review | L |
| ASSUMPTION-26 | The lock grace period defaults to 60 seconds (options 0, 30, 60, 300, 900); a cold launch always locks. The setting screen arrives with Privacy and security (S10); the key exists now (`lock.graceSeconds`) | A professional switching to WhatsApp and back must not be asked for her face every time, yet a borrowed phone must lock quickly | S3 |
| ASSUMPTION-27 | The profile, tags and record template are stored in the clear in the vault (no sensitive keys): field and tag names, region and language are not clinical | `docs/05` lists tags among the unencrypted fields; what she writes in the fields is sealed in `TreatmentRecord` | S3 |
| ASSUMPTION-28 | The setup draft is not saved across a killed app: the setup saves everything together on the last tap and a relaunch before it starts over | There is nothing to protect before a vault key exists, the setup takes a few minutes, and saving partial drafts would create duplicate services on re-run. Revisit if testers lose progress | S3 |
| ASSUMPTION-29 | The first sign-in on a phone creates the vault key (`createIfMissing: true`); a phone that has lost its key after setup shows "No key on this iPhone" on the Locked screen and restores it in S10 | A first sign-in cannot have records to lose; silently starting a new vault later would orphan them | S3 |
| ASSUMPTION-30 | Sign out lives in More until the Account screen exists (S10) | A tester needs to switch users, and the stage list has no earlier home for it | S3 |
| ASSUMPTION-31 | Debug builds sign in with any phone number and the code `123456` (`LocalDevAuthProvider`); Release builds say sign-in is unavailable until S8 adds Firebase | The whole app must be usable before the server exists, and a Release build must never carry a shortcut | S3 |
| ASSUMPTION-32 | The "Aftercare" switch of a custom service stores an empty aftercare template (on, words to be written later) | `Service.aftercareTemplate` is optional text; no separate flag existed | S3 |
| ASSUMPTION-33 | German uses "Kunde/Kundin" for one client and "Kundschaft" for several and for the tab | The glossary's collective noun does not fit a sentence about "each" client; "pro Kunde/Kundin" does | S3 |
| ASSUMPTION-34 | "Use passcode" on the Locked screen runs the same system prompt as the Face ID button: the system offers the passcode after a failed face | `LocalAuthentication` has no call that jumps straight to the passcode | S3 |
| ASSUMPTION-35 | "New" on a client means no completed visit yet | The only list rule not owned by `HabitsCalculator` or `FollowUpPlanner` | S4 |
| ASSUMPTION-36 | Merging two clients: the kept profile wins and the other fills the gaps; lists join without duplicates; two notes become two paragraphs; booking stays stopped if either had it stopped; the registration ledger is never touched | A merge must lose nothing and never change the D42 count | S4 |
| ASSUMPTION-37 | The client form, not the D42 gate, catches a phone clash on an edit | The gate treats the same id as an edit before it looks at the phone | S4 |
| ASSUMPTION-38 | Client edit and knowledge are pushed with Cancel; only New client is a sheet | `ClientsRoute` models them as stack routes | S4 |
| ASSUMPTION-39 | Contacts come from the system contact picker, with no contacts permission flow; only the restricted state is explained | The picker hands over only the ticked contacts, stricter than any access level | S4 |
| ASSUMPTION-40 | Import reads CSV only in v1; the row says so | `.xlsx` needs its own zip and XML reader | S4 |
| ASSUMPTION-41 | One health form template per professional (one version sequence), not per profession | `HealthForm.formVersion` is one number and the mailbox carries one | S4 |
| ASSUMPTION-42 | A patch test is its own sealed vault kind `patchTest` | A health form or consent has no product or result | S4 |
| ASSUMPTION-43 | Health form questions are never pre-answered | A silent "no" on a health form is a clinical risk | S4 |
| ASSUMPTION-44 | A consent text is filled with her current business name when shown, not stored | Placeholders are filled at display; operator fields wait for H17 | S4 |
| ASSUMPTION-45 | The app never shows the word "draft" on legal texts; `legal.draftNote` was removed at integration | `legal/STATUS.md` | S4 |
| ASSUMPTION-46 | Record fields save as she goes; a field with data keeps it when switched off or deleted; S7 keys saved values by field `key` | Nothing lost on Back; saved records stay readable | S4 |
| ASSUMPTION-47 | Titles and counts avoid the client term ("Tags", "2 people") | The term would need several grammatical forms in twelve languages | S4 |
| ASSUMPTION-48 | Deleting a tag removes it from every client, archived included, in one write | The warning count must equal what changes | S4 |
| ASSUMPTION-49 | Contraindications use the health-form catalog's tokens, plus "Under 18"; an unknown token is kept as written | The matcher can decide every offered token in all 14 catalogs | S5 |
| ASSUMPTION-50 | The professional registration number is a `Credential` of kind `registration`; the "show on page" switch is stored per credential | docs/05 stores it per credential | S5 |
| ASSUMPTION-51 | Names of services, add-ons and products (same brand) are unique ignoring case and accents, 60 characters | Avoids two identical rows | S5 |
| ASSUMPTION-52 | A switched-off service stays in her list and is hidden from the agenda and booking page (S6 and S8 read `isActive`) | Deleting would lose history | S5 |
| ASSUMPTION-53 | Until she saves, Availability shows a starting week (Mon to Fri, 09:00 to 18:00) and stores nothing | An empty week would mean nobody can book her | S5 |
| ASSUMPTION-54 | The slug is a local preference until S8; the server decides ownership when she goes online | No networking before S8 | S5 |
| ASSUMPTION-55 | A saved policy applies to bookings made afterwards; each booking keeps its snapshot (the document wins over the prototype footer) | `CancellationEvaluator` | S5 |
| ASSUMPTION-56 | No-show counting period options are 3, 6 and 12 months | The model's `countingMonthOptions` | S5 |
| ASSUMPTION-57 | Quick replies are written in the business language on first open, with fixed ids so devices agree; then they are hers | Locale-aware defaults | S5 |
| ASSUMPTION-58 | A pause with a return date ends the morning of that date in the business time zone; a past return date is dropped | D15 | S5 |

## Conventions learned while building (read before writing code)
- Agent concurrency (owner request): at most 3 agents at a time from the next task on (the six running agents of S4, backend and web finish first); a stage with more slices runs in waves of three.
- Agent effort (owner-approved, from S5): `high` by default, `xhigh` for security and privacy slices (rules, counters, sealed envelopes, health and consent, vault), `medium` for mechanical work (strings, legal sync, lint, docs), `max` only for a hard bug already retried.
- **Agent effort (owner rule, 2026-10-09, overrides the line above): no agent on any model above `medium`** (never `high`, `xhigh` or `max`), to save tokens.
- Parallel work: the owner asked for parallel agents on every stage. Commit a shared contract first (protocols, DTOs, routes, fakes), then one agent per slice with `isolation: worktree`, a distinct existing simulator each (`SIM_UDID`), no edits to PROGRESS.md, DESIGN.md or the generated string catalog (`docs/agent-notes/<slice>.md` instead). Integrate by merging branches, regenerating the catalog with `scripts/merge-strings.py`, deleting `Screens/Clients/Placeholders/`, then fast, smoke and `check-warnings.sh` on the merged result.
- Strings: semantic keys; arguments through `LocalizedStringResource` with a default value; batches in `Config/Locale/strings/`; `scripts/check-strings.sh` is the gate (`Config/Locale/README.md`).
- Accessibility identifiers go on elements, never on containers.
- Tests: Swift Testing for logic, XCUITest through `XCUIApplication.launchedForUITests(locale:largestText:arguments:)`; the heavy audit lives in `DesignCatalogAuditUITests`, skipped by UISmoke.
- UIKit trait mutation in tests needs `@MainActor` (Swift 6 warns otherwise).
- Screenshots of the catalog on the simulator are the fastest way to see a layout: `xcrun simctl launch <udid> com.bellohub -uiTesting -designCatalog -catalogSection components -uiLocale ar`.

## Proposed changes to CLAUDE.md
(none yet)

## Design additions (for the designer to review)
| Screen | Addition | Why | Screenshot |
|---|---|---|---|
| 7.8 ExportAll | Delivery copy changed to Save to Files / share (no email link) | D18 | |
| 7.5 AISettings | "Cloud help" row disabled, "Not available yet"; review toggle locked on | D23 | |
| 2.4 Notifications / 2.1 Home | "Reminders ready" section | D31 | |
| 8.8 Bk-8-Confirmed | Channel-dependent confirmation copy | D31 | |
| 4.2 NewClient / 4.6 ImportClients | The free-registration explainer ("Your first 10 client registrations are free. Deleted clients still count toward this limit.") and the "x of 10 used" counter | D42 | |
| 7.3 Plan | No trial; free usage "x of 10 used"; one plan with monthly and yearly options, localized StoreKit prices, the yearly saving highlighted; opens as the paywall when the 11th client is added | D33, D42 | |
| 7.11 States | "Plan ended" state becomes "Free registrations used" (existing data stays available) | D42 | |
| 2.10 BookingRequest | New reason: a new client waits because the free registrations are used; approving shows the paywall | D42 | |
| 1.x About you (new) | First setup step: name and optional business name; the prototype greets her by name but never asks | S3 | |
| 1.2 SignIn | No "Use email instead" (phone code only, D3); "Create your workspace" heading when she came from Get started | D3, S3 | |
| 1.6 Terminology | A "What do you call the people you see?" choice (client, patient, student, guest) above the names list | docs/07 section 4, S3 | |
| 1.3 to 1.8 | Progress bar has six segments (About to Record) instead of four | S3 | |
| 1.10 Ready | Booking link card says "Ready once you go online" (needs the server, S8); the import shortcut is hidden until S4 | S3 | |
| 2.1 to 2.4 | Honest empty states without a button until each screen is built | S3 | |
| 2.2, 4.1 to 4.4 | Archived chip and Restore row; merge picker; inline duplicate notice; stale-data warning; "no longer here" state; neutral copy ("First visit") | S4, ASSUMPTION-35 to 38 | |
| 4.5 | Review status chip; consent rows open the signed text; minors notice; health form, patch test and signed text sheets; "Send form again" waits for S8 | S4, D17 | |
| 4.6 | Column-mapping screen, "can't be imported" list, partial-import notice, "n more need a plan" card; CSV only | S4, D42 | |
| 6.12, 6.13 | Named tag colors; record fields save as she goes (no Save bar); her own fields renamed, reordered, switched off | S4 | |
| 6.14 | Consent texts read-only and versioned with a language menu; 3/6/12/24 months; no "draft" wording | S4, ASSUMPTION-45 | |

## Screen traceability (97 screens; status: todo / in-progress / done / deferred)
Generated from `docs/screens/SCREENS.md`; stage from `docs/03-BUILD-PLAN.md`.

| Id | Screen | Stage | Status | Notes |
|---|---|---|---|---|
| 1.1 | Onb-1-Welcome | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.2 | SignIn | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.3 | Onb-2-Profession | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.4 | Onb-3-Services | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.5 | Onb-4-CustomService | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.6 | Onb-5-Terminology | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.7 | Onb-6-Tags | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.8 | Onb-6b-Record | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.9 | Permissions | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.10 | Onb-7-Ready | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 1.11 | Locked | S3 | done | `OnboardingUITests`, `OnboardingAuditUITests` |
| 2.1 | Home | S6 | done | `HomeUITests`, `HomeAuditUITests` |
| 2.2 | Clients | S4 | done | `ClientsUITests`, `ClientsAuditUITests` |
| 2.3 | Calendar | S6 | done | `CalendarUITests`, `CalendarAuditUITests` |
| 2.4 | Notifications | S6 | done | local alerts; server alerts in S8 |
| 2.5 | More | S3 | done | Profile card, Lock now, Sign out; Clients section (S4); Business and Messages rows wired to S5 placeholders |
| 2.6 | WeekGlance | S6 | done | `CalendarAuditUITests` |
| 2.7 | FollowUps | S6 | done | `HomeAuditUITests` |
| 2.8 | WinBack | S6 | done | `HomeAuditUITests` |
| 2.9 | Waitlist | S8 | done | `InboxUITests`, `InboxAuditUITests` |
| 2.10 | BookingRequest | S8 | done | `InboxUITests`, `InboxAuditUITests` |
| 2.11 | RescheduleRequest | S8 | done | `InboxUITests`, `InboxAuditUITests` |
| 2.12 | RunningLate | S6 | done | `AppointmentAuditUITests` |
| 3.1 | NewAppointment | S6 | done | `CalendarUITests` |
| 3.2 | Appointment | S6 | done | `AppointmentUITests` |
| 3.3 | BeforeYouStart | S6 | done | `AppointmentAuditUITests` |
| 3.4 | Reschedule | S6 | done | `CalendarUITests` |
| 3.5 | CancelAppointment | S6 | done | `AppointmentUITests` |
| 3.6 | MessageClient | S6 | done | `AppointmentAuditUITests` |
| 6.6 | BlockTime | S6 | done | `CalendarAuditUITests` |
| 3.7 | NoShowMark | S6 | done | `AppointmentUITests` |
| 4.1 | ClientProfile | S4 | done | `ClientsUITests`, `ClientsAuditUITests` |
| 4.2 | NewClient | S4 | done | `ClientsUITests`, `ClientsAuditUITests`; D42 gate |
| 4.3 | ClientEdit | S4 | done | `ClientsAuditUITests`; merge |
| 4.4 | ClientKnowledge | S4 | done | `ClientsAuditUITests` |
| 4.5 | ClientHealth | S4 | done | `HealthUITests`, `HealthMinorUITests`, `HealthAuditUITests`; D55 consent records (`ConsentRecordViewModelTests`) |
| 4.6 | ImportClients | S4 | done | `ImportClientsUITests`, `ImportAuditUITests` |
| 4.7 | RecordHistory | S7 | done | `Screens/Records/History/` (S7 record slice, `docs/agent-notes/s7-record.md`); `RecordUITests`; trail name follows the profile (S12) |
| 4.8 | SessionPlan | S6 | done | `AppointmentAuditUITests` |
| 4.9 | Incident | S7 | done | `Screens/Records/Incident/`; `RecordUITests.testIncidentFromTheProfileIsSaved` |
| 4.10 | ExportRecord | S7 | done | `Screens/Records/Export/`; from the profile and, since S12, from Edit ("Export data"); `RecordUITests.testExportBuildsAClientCopyWithoutPrivateNotes` |
| 4.11 | NoShowHistory | S6 | done | `AppointmentAuditUITests` |
| 5.1 | Tx-1-Register | S7 | done | `TreatmentFlowUITests` |
| 5.2 | Tx-2-Listening | S7 | done | `TreatmentFlowUITests` |
| 5.3 | Tx-3-Organizing | S7 | done | `TreatmentFlowUITests` |
| 5.4 | Tx-4-Review | S7 | done | `TreatmentFlowUITests` |
| 5.5 | Tx-Form | S7 | done | `TreatmentFlowUITests` |
| 5.6 | Tx-5-Saved | S7 | done | `TreatmentFlowUITests` |
| 5.7 | Tx-6-Photos | S7 | done | `TreatmentFlowUITests` |
| 5.8 | Camera | S7 | done | `TreatmentFlowUITests` |
| 5.9 | Tx-7-NextSession | S7 | done | `TreatmentFlowUITests` |
| 6.1 | Services | S5 | done | `ServicesUITests`, `ServicesAuditUITests` |
| 6.2 | ServiceEdit | S5 | done | `ServicesUITests` |
| 6.4 | Products | S5 | done | `ServicesAuditUITests` |
| 6.5 | Availability | S5 | done | `BookingSetupUITests`, `BookingSetupAuditUITests` |
| 6.7 | BookingSettings | S5 | done | `BookingSetupUITests`, `BookingSetupAuditUITests` |
| 6.8 | ShareLink | S5 | done | `BookingSetupUITests`; live in S8 |
| 6.9 | QuickReplies | S5 | done | `BookingSetupUITests` |
| 6.10 | Credentials | S5 | done | `ServicesAuditUITests` |
| 6.11 | Team | S5 | done | static |
| 6.12 | Tags | S4 | done | `MoreUITests`, `MoreAuditUITests` |
| 6.13 | RecordTemplate | S4 | done | `MoreUITests`, `MoreAuditUITests` |
| 6.14 | FormTemplates | S4 | done | `FormTemplatesUITests`, `HealthAuditUITests` |
| 6.3 | AddOns | S5 | done | `ServicesUITests` |
| 6.16 | CancelPolicy | S5 | done | `BookingSetupUITests` |
| 6.15 | NoShowPolicy | S5 | done | `BookingSetupUITests` |
| 7.1 | Account | S10 | done | `AccountUITests`, `AccountAuditUITests` |
| 7.2 | LanguageRegion | S10 | done | `AccountUITests` |
| 7.3 | Plan | S10 | done | `AccountUITests` (buy, paywall at the 11th) |
| 7.4 | NotificationSettings | S10 | done | `AccountAuditUITests` |
| 7.5 | AISettings | S7 | done | stub (D53); row in More → Preferences |
| 7.6 | Integrations | S10 | done | `AccountAuditUITests` |
| 7.7 | Privacy | S10 | done | `AccountAuditUITests` |
| 7.10 | Help | S10 | done | `AccountAuditUITests` |
| 7.11 | States | S6 | done | shared States |
| 7.8 | ExportAll | S10 | done | `AccountAuditUITests` |
| 7.9 | RecoveryKey | S10 | done | `AccountUITests` (reveal, confirm, restore) |
| 8.1 | Bk-1-Page | S9 | done | `booking.spec` (pause, approval notice), `languages`, `a11y`; S9 added the approval notice |
| 8.2 | Bk-2-Service | S9 | done | `booking.spec` @core (add-on + guest count) |
| 8.3 | Bk-3-Professional | S9 | done | Route exists and redirects (no team in v1) |
| 8.4 | Bk-4-DateTime | S9 | done | `booking.spec` (taken, waitlist, **offer link `?offer=`**, S9), `interaction` |
| 8.5 | Bk-5-Info | S9 | done | booking flows, `rtl` |
| 8.6 | Bk-6-Verify | S9 | done | e-mail code only (D46); `booking.spec` |
| 8.7 | Bk-7-Questions | S9 | done | optional note only (D45) |
| 8.8 | Bk-8-Confirmed | S9 | done | `booking.spec` (ICS/Google D50, health card by `intakeRequired`, S9) |
| 8.9 | Bk-9-Appointment | S9 | done | `manage.spec` |
| 8.10 | Bk-10-Review | S9 | done | `booking.spec` (approval, no-show) |
| 8.11 | Bk-11-Find | S9 | done | `booking.spec` (e-mail + code) |
| 9.1 | Cl-1-Reminder | S9 | done | Picture of a WhatsApp message (message templates), not a web page; destinations exist |
| 9.2 | Cl-2-Portal | S9 | done | `portal.spec` (D52: no form links) |
| 9.3 | Cl-3-Rebook | S9 | done | `portal.spec` |
| 9.4 | Cl-4-Intake | S9 | done | `sealed.spec`, vectors both ways; S9: the app now publishes her form (`PublishIntakePayloadTests`) |
| 9.5 | Cl-5-CheckIn | S9 | done | `sealed.spec`; S9: the app reads the sent time (`PayloadInstant`) |
| 9.6 | Cl-6-Cancel | S9 | done | `manage.spec`, e2e-local |
| 9.7 | Cl-7-MyData | S9 | done | `sealed.spec`; label "Health form" (D55) |
| 9.8 | Cl-8-Reminder | S9 | done | Picture of a WhatsApp message (message templates), not a web page; destination `/m/{token}` |
| 9.9 | Cl-9-Reschedule | S9 | done | `manage.spec`, e2e-local |

## Pull request text for phase A (S0 to S2), to open into `main`
`gh` is not logged in (H17), so open it at https://github.com/mfmansueli/BelloHub/pull/new/build/v1 with this body:

> **Phase A: foundation (S0 to S2).** Adopts the handoff, the design system, localization infrastructure and the vault.
> - S0: handoff docs, entitlements (iCloud, push, App Attest), Firestore `eur3` with deny-all rules, privacy and settings checks.
> - S1: tokens, motion kit, components, Design Catalog with accessibility audit, fourteen localizations with check/derive/merge scripts, region presets, phone and digit handling, formatters.
> - S2: domain and pure rules, vault encryption (AES-GCM, key derivation pinned by independent vectors, 12-word recovery), SwiftData vault with contract tests, migration test and on-disk sentinel test, registration quota (D42), sync status, SwiftData and CloudKit spike.
> Decisions recorded: D40 (open every market, legal after sales), D41 (no human language review), D42 (first 10 registrations free, no trial).
> Tests: 302 unit, 3 UI smoke, accessibility audit in five languages at AX5; zero warnings on simulator, device, Release and the test targets.
> Not yet done by a human: see `docs/14-HUMAN-TASKS.md` (Firebase dev and staging projects, domain, App Store Connect, real-device checks).

## Spikes and reports
- `docs/spikes/SPIKE-swiftdata-cloudkit.md`: written in S2 (verdict GO; two-iPhone checklist for H3)
- `docs/spikes/VOICE-LANGUAGE-MATRIX.md`: (S7)

## Release checklist
Done: `docs/13-TESTING-QUALITY.md` section 8 is checked item by item with evidence (S12, 2026-10-11).
