# From the approved prototype to the app (December 2026)

The owner approved the clickable prototype on 2026-12-03 ("sobre o protótipo está aprovado") and asked for everything in
the two prompts that led to it, plus his two later requests, in one delivery with one round of full tests.

## Sources, in order of authority
1. The owner's words of 2026-12-03, and D143p / D143q (post formats, "Create post" beside Compare, dates).
2. The drawn boards: `design/prototype/app/proposals/forms-2026-12/boards.json` (codes 1A-14R; tags: `proposta`/`nova` = build,
   `não muda` = keep and check, `hoje` = what it replaces) and `proposals/onboarding-2026-12/` (15A-15N, 15BR, 15US).
3. The prompts, both complete, in the main checkout (untracked, the owner's, read only): 
   `docs/plans/client-record-forms-Claude-Code-prompt.md` and `reports/BelloHub-international-services-Claude-Code-prompt.md`
   (data: `research_notes/Serviços internacionais/catalog-complete.json`).
4. CLAUDE.md, docs/02, 05, 06, 07, DESIGN.md. Where a board and a rule of CLAUDE.md or docs/06 disagree, the rule wins and the row says so.

The boards are in pt-BR; the app is written English first. Board words are drafts for the copywriter, not final strings.

## Decisions (the owner delegated them on 2026-12-03)
- The six open choices of the records and forms proposal are taken as drawn. Switching a client field off (8I) is approved: the value stays.
- Onboarding: two services preselected per profession, one for Tattoo and for Other; a typed price is cleared when the country's
  currency changes; own and edited services are kept on a country change; removing an own service has Undo and no question first;
  hair and barber stay two rows with different names.
- Every change here keeps saved data: no migration rewrites or deletes a record, an answer, a link or a service.
- Server: this delivery prepares code and emulator tests only. Neither prompt authorizes a deploy, so nothing is deployed with it and
  the app must work against the server that is live today. What would need a deploy is listed in the report.

## Streams (one owner per file; a file of another stream is asked for, not edited)
| Stream | Branch | Boards | Owns |
|---|---|---|---|
| Forms | flow/w8-forms | 1B-1Y, 2, 3, 4, 5, 6, 7, 11, 12, and the 13x of those | Screens/Forms, Screens/Shared/FormLink, Managers/Forms, Models of forms, web form, the Clients list's "To see" and the record's news line |
| Records | flow/w8-records | 8, 9, 10, 14, and the 13x of those | RecordTemplate, Treatment, Records, Clients/Profile (except the news line), Home card, appointment summary |
| Onboarding | flow/w8-onboarding | 15 | Screens/Onboarding, Models/Professions, Resources/Professions, scripts/check-professions.py |
| Post | flow/w7-post | - | D143p, D143q |
| Defects | flow/w7-fixes | - | the defects seen in the pictures |

Shared points: the new-field sheet (8E/8F, also 7C, 10I, 14G) belongs to Records; Forms uses it for 7C after merging flow/w8-records.
The More rows (1B) belong to Forms. Strings: each stream adds keys under its own prefixes, so the catalogs merge.

## Rules for every stream
- Shared reliability first (section 13 step 2 of the forms prompt), then screens.
- English first in the catalog with a plain draft in the fourteen localizations; new keys are listed in `docs/plans/w8/<stream>-strings.md`
  for the copywriter and the translator, who pass once over all streams before the merge.
- One row per board and per numbered requirement in `docs/plans/w8/<stream>.md`: requirement, kept/refined/new, where, test or picture, status
  (done / not done and why). A row without proof is not done. The acceptance journeys A-P (forms prompt section 14) are rows too.
- While working: `scripts/test.sh only` or `fast`. Not the full plan. One xcodebuild at a time: queue batches, write first.
- No push, no deploy, no new simulators, synthetic data only.

## What the review of the plan added (2026-12-03, the owner asked for it)
1. Every requirement of both prompts is numbered (docs/plans/w8/requirements.json, 157) and needs a row like a board does;
   scripts/check-prototype-rows.py --final fails on any board or requirement without a row, or open without a reason.
2. Upgrade safety (M1): a vault written by main opens in the new app with everything in it, proved by a test that starts from a store
   made by the main schema. No build of the merged branch is installed on a real iPhone before that test is green.
3. An independent code review of each stream (M4) before the merge, by an agent that did not write it: correctness, privacy (docs/06),
   data loss, concurrency, duplicated components.
4. The xcodebuild lock is the bottleneck: type-check outside it first, then one queued batch. Agents waiting only for tests end; the
   coordinator runs their batch with the merged code.
5. Post and defects are merged into the streams that have not started, so they are tested once with the rest and conflict less.
6. Copy and language passes start as each stream's strings are ready, not after all of them.

## Found, existed before
Seen in the review of the Forms stream (2026-12-03). They existed on main before wave 8 and were not changed here.
1. **A save that fails is not undone** (`BelloHub/Managers/Persistence/SwiftDataClientRecordRepository.swift`, `commit()`): when the
   store refuses a save, the change stays in the context, so the next save that works may write it too. Case: "could not be saved" is
   shown, she leaves, and something else she saves later brings the refused change with it.
2. **A merge leaves patch tests and the message log behind** (`BelloHub/Managers/Persistence/SwiftDataClientRecordRepository+Merge.swift`
   and the in-memory one): `patchTest` and `messageLog` items of the merged profile keep its id. Case: two profiles of the same person
   are merged; the patch test of the one that disappeared is no longer on the one that stays.
3. **Signing out forgets the link cancellations that wait for a connection** (`BelloHub/Managers/Inbox/OutboundQueue.swift`). Case: offline,
   she turns a form link off or deletes a client, then signs out before the connection is back: the link stays open until it expires
   (30 days at most).

## Finish (once, all streams together)
1. Merge the five branches into one; 2. copy and language pass; 3. `scripts/test.sh full`, snapshots, web and emulator tests,
check-project-settings, check-warnings (simulator, device, Release), catalog validators; 4. one fix batch and the re-run of what failed;
5. the audit plan; 6. one full capture of the new app for the prototype; 7. a pull request to main, which the owner merges.
