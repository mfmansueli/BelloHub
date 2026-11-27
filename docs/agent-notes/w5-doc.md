# w5-doc: stale docs (DC-01..04)

Branch `flow/w5-doc` from `flow-completeness`. Docs only: no code, no strings (so no keys for the copywriter).
Plan: docs/plans/wave-5.md DC-01..04. Every row was checked against the code or the fixing commit before it changed.

## Done
| Item | Commit | What |
|---|---|---|
| DC-01 | c9fce6f8 | JOURNEY-15 (parse.ts folds the top-level fields), 16 (lib/openRequest.ts in every cancel and move), 17 (three client e-mails), 18 (BookingImporter clears both reminder marks), 20 (catalog and web en carry the new words); HOME-08 (tests green, 48927d12); WEB-01 (the app publishes whatsappE164, 1a7e0100), WEB-15 (Send health form, 6346e625), WEB-20 (Confirm WhatsApp number, d663bde4); CLI-25 (copywriter pass f86406b0). Same rows in backlog.md, journeys.md, home-and-alerts.md; client-web.md Bk-9 states and copy line |
| DC-02 | 3dd7812d | About 190 element rows, step rows and States / Friction / Copy lines of the seven area maps re-marked with their fixing commit (all 115 shas checked with `git cat-file`); J1-J11 summaries; id rows that claimed too much now say partly: CLI-12 (SV-04), WORK-15 (AL-02), HOME-01 (AL-02), JOURNEY-04 (SV-01, FT-01), 14 (FT-06), 19 (FT-07), SET-14 (FT-09); CLI-01 and JOURNEY-08 name FT-10, SV-02, FT-05 |
| DC-03 | 1d3be4ee | plan.md wave 3 and 4 rows with their merge commits; docs/14 H14, H20, H22, legal headings, D77-D79, the 12 words out of the everyday path; PROGRESS open questions, market tables by D65 (UK row with D81), current stage, the first-real-client block (the old "Open items, all HUMAN" list folded into it: docs/14 is the list), a UK Art. 27 risk row; store README D65 order and the TestFlight block |
| DC-04 | 46f56cfe + 3fa84262 | D43 and D59 rows (D59 was written in dd490791 and lost in a merge); D2 state (CloudKit built, off); D23 narrowed by D53, D62-11, D69; D36 order superseded by D65; docs/06 §1, §2, §7, §10, §12 (iPhone and its backup, no CloudKit copy, App Check off by D43); BREACH-PLAN §1, §4; DESIGN.md 2.10, 2.11, 2.9 and the undo of a cancelled link visit; flow-audit T2 done; flow-gate, d55-ios, web.md (§9 answered, history header); toasts.md §4.4 marked done; business-settings 7.1 states; daily-work Forgive (39ef024f) |

Tests: docs only. After merging flow-completeness (9f57f333, clean): `scripts/test.sh fast` 3022 passed, 0 failed
(includes the legal, profession and health-form checks).

## In progress

## Left (not docs, for other slices)
- Found on the way: the FT-11 "Dismiss deletes without asking" part is already done (b509ce8f); CP-05's
  `incident.needsSymptom` is already pruned. Both noted on their wave-5 rows.
- CLI-05 has no delete of a patch test (never in its scope); a patch-test sheet Close discards silently (clients.md 4.6).
- Rows with no id stay as they are (wave 5 AL-02), listed by the DC-02 sweep: clients.md 19, 54, 63, 65, 75, 93, 97,
  104, 106, 129, 150, 181, 186, 189, 205, 218, 223, 229, 235, 279, 282; daily-work.md 26, 35, 36, 103, 109, 135, 308,
  316; business-settings.md 60, 105, 213, 266, 323, 354, 443, 452; client-web.md 113, 246, 255, 302.
- The 14 store files themselves (iCloud claims, 12-word key, preview address) are ST-01; `/legal/terms` and `/help`
  are AX-S; createDeps.ts TODOs are SV-04.

## Decisions (small, reversible, by the D66 rule)
- D59 restored from its own commit (dd490791), in English only, with D61's replacement of the server count; D43
  written from PROGRESS "Owner decisions" 2026-10-08. No new D-row.
- docs/06 §12 copy rule: "Your records stay on your iPhone" (and "in your iPhone backup"); "your iCloud" only once
  iCloud sync ships (D2). Matches the app copy of PRIV-01.
- The UK appears only as "no UK representative, owner accepts the risk (D81)"; nothing names or implies one.

## Keys for the copywriter
None: no string was added, changed or removed.
