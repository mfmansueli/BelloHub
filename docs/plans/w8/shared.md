# Shared rows: post, defects, whole-delivery gates

Stream of docs/plans/prototype-to-app-2026-12.md. What belongs to no single stream. The nine defects are the ones seen in
the prototype's pictures (flow/w7-fixes).

| code | asks | kind | where | proof | status |
|---|---|---|---|---|---|
| P1 | Square, Feed, Story; Square chosen | change | PostFormat.swift | PostTemplateTests, PhotoPostUITests | done |
| P2 | Create post beside Compare, with the latest pair | new | ClientPhotosCompareBar.swift, PhotoPostRequestRules.swift | LatestPostRequestTests, RecordPhotosUITests | done |
| P3 | The date of each photo, with a switch; an imported photo keeps the day it was taken | new | PhotoPostViewModel.swift, ImportedPhotoDateRules.swift, PhotoTakenDate.swift | PhotoPostDatesTests, ImportedPhotoDateRulesTests, PhotoTakenDateTests | done |
| X1 | Sample messages sign with her business, never {business} | fix | QuickReplyRenderer.swift | QuickReplyRendererTests | done |
| X2 | The words in braces are in her language on screen | fix | QuickReplyWords.swift | QuickReplyWordsTests, QuickReplySnapshotTests | done |
| X3 | No control is system blue | fix | Palette.swift | AccentColorTests | done |
| X4 | Who bills the plan is said once when deleting the account | fix | DeleteAccountSheet.swift | AccountUITests | done |
| X5 | The help address is on the page, never cut | fix | HelpNoMailNotice.swift | HelpNoMailNoticeSnapshotTests, HelpUITests | done |
| X6 | Phone numbers are grouped as people write them | fix | PhoneFormatter+App.swift, check-ui-patterns.py | PhoneFormatterTests | done |
| X7 | The test stand-in of the Apple button speaks the app language | fix | UITestAppleOverlay.swift | SessionExpiredUITests | done |
| X8 | A correction says what is missing before any tap, and can empty a field | fix | RecordCorrectionSheet.swift, SheetPrimaryBar.swift | RecordHistoryViewModelTests, RecordUITests | done |
| X9 | A realistic beauty question in the sample web form | fix | fixtures.ts | web tests (form page), design/prototype/app/web/prototype.spec.mts | done |
| F4.5 | Photos stay tied to visits and dates; a comparison says which versions differ | keep | PhotoComparisonRules.swift | LatestPostRequestTests, PhotoTakenDateTests | done |
| F13.1 | Baseline recorded before the changes | process | docs/plans/client-record-forms-usability-review.md | 6902e706 | open. Done: map of the old paths, read in the code (30 Nov); failures that were there before, in prototype-to-app-2026-12.md. Missing: the old paths were not walked in the app before the changes, and that can no longer be done |
| F13.3 | Places and words; nothing existing lost | process | docs/plans/client-record-cover-map.md, home-card-map.md, register-forms-map.md | 8fdea810, fcfe4847, cac04ac2, ba3aa243 | open. Done: old controls have their new place in the maps; words reviewed in every language (LANG-42 to LANG-47). Missing: the new screens beside the canvas. Only a person: a professional who has not seen the app tries it |
| F13.8 | One visual review, batched fixes, one recapture | process | docs/plans/w8/shared.md | ba8308f9, 84187177 | open. Done: 179 pictures beside their boards, one batch, compared again (3 Dec). Missing: the same for the screens that D161 to D163 drew again |
| F13.9 | All validators and test plans, with results | process | - | - | open. Done: "Test runs" below. Missing: Full, snapshots, warnings and Audit on the final branch |
| F13.10 | DESIGN, data, privacy, progress, honest report | process | DESIGN.md | 661d8eee, 7dbd3b31, 40f74ac9 | open. Done: DESIGN, decisions, flow map, progress. Missing: the final report, after the long tests |
| M4 | Each stream reviewed by someone who did not write it | process | docs/plans/w8/shared.md | four reviews, their fixes with tests | done |
| M5 | New-screen tests on the wired iPhone 15 Pro | process | - | - | open. Only DeviceCheckUITests ran there, on the app of main (3 Dec: 4 passed, 1 skipped). Only a person: the unlocked iPhone on the cable |

## Test runs (F13.9; results read in build/logs of each worktree)

| When | Where | Run | Result |
|---|---|---|---|
| 3 Dec 10:34 | w8-records | Fast | 4750 passed |
| 3 Dec 11:23 | w5-camera | Full, unit part | 4768 passed, 9 known issues |
| 3 Dec 11:32 | w5-camera | Full, screen part | stopped before the end: about 128 passed, 6 or 7 failed |
| 4 Dec 00:45 | flow/all | unit | 5152 tests, 57 issues |
| 4 Dec 00:55 | flow/all | Full, screens | 119 run, 8 failed |
| 4 Dec 03:23 | flow/fix | Fast | 5153 tests, 29 issues, 19 of them known; fix in 2b1e0167, not run again in full |
| 4 Dec | flow/next | web and firebase (phone/plan.md P9.8) | web 591 passed; firebase 1155 unit and 469 rules/integration passed |

No complete green Full run was found.

## Reviews (M4)

- **Onboarding, post, defects (2026-12-03):** reviewed a70b504d..be22c28c; 5 real defects fixed with tests (e28493f7,
  2808da59, 72cea3e0, 0dc5f68b, 2558ffff), dead code removed, a whole-store upgrade test added (SetupUpgradeTests).
  Decided here: imported photo dates (D143r) and the latest pair of one visit (D143q); a suggestion edited and then
  switched off goes with its country or profession, said in the toast with Undo (D-ONB-7 and D-ONB-8 mean what she edited
  and left on); a chosen suggestion of an unfinished setup takes its new name; an own service with a suggestion's name
  saves both if she chooses both; a typed price goes when the currency changes (owner's decision).
- **Forms (2026-12-03):** 16 problems fixed (c5577706..f7379377), then 5 decided points: Export all carries the forms,
  an older draft never overwrites a newer version, a client is not deleted while the links cannot be read, the send
  sheet never picks another form, a title typed during a save stays.
- **Records (2026-12-03):** 7 problems fixed (739abf58..dd833fcd), among them Undo after the sheet closed, the day of a
  remembered line, an older copy saved over a newer one, the new data in both exports, spreadsheet formulas escaped once.
  Decided here: the short summary keeps the order of boards 9A and 10B (requests before her marked fields; everything is
  one tap away); a switched-off field leaves the summaries and stays in About; the client's own PDF copy leaves out her
  fields about the client; code only tests used was removed, and the services to choose have one owner.
- **Boards compared twice (2026-12-03):** 179 pictures beside their boards, one list of differences per stream, one batch,
  compared again. Found then: Save was light in some sheets and dark in others (SheetConfirmButton has the confirm role).
