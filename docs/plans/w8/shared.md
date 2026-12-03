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
| X6 | Phone numbers are grouped as people write them | fix | PhoneFormatter+Bundle.swift, check-ui-patterns.py | PhoneFormatterTests | done |
| X7 | The test stand-in of the Apple button speaks the app language | fix | UITestAppleOverlay.swift | SessionExpiredUITests | done |
| X8 | A correction says what is missing before any tap, and can empty a field | fix | RecordCorrectionSheet.swift, SheetPrimaryBar.swift | RecordHistoryViewModelTests, RecordUITests | done |
| X9 | A realistic beauty question in the sample web form | fix | fixtures.ts | RecordUITests | open |
| F4.5 | Photos stay tied to visits and dates; a comparison says which versions differ | keep | PhotoComparisonRules.swift | LatestPostRequestTests, PhotoTakenDateTests | open |
| F13.1 | Baseline recorded before the changes | process | docs/plans/w8/shared.md | - | open |
| F13.3 | Places and words; nothing existing lost | process | - | - | open |
| F13.8 | One visual review, batched fixes, one recapture | process | - | - | open |
| F13.9 | All validators and test plans, with results | process | - | - | open |
| F13.10 | DESIGN, data, privacy, progress, honest report | process | - | - | open |
| M4 | Each stream reviewed by someone who did not write it | process | docs/plans/w8/onboarding.md | - | open |
| M5 | New-screen tests on the wired iPhone 15 Pro | process | - | - | open |

## Reviews (M4)

- **Onboarding, post, defects (2026-12-03):** reviewed a70b504d..be22c28c; 5 real defects fixed with tests (e28493f7,
  2808da59, 72cea3e0, 0dc5f68b, 2558ffff), dead code removed, a whole-store upgrade test added (SetupUpgradeTests).
  Decided here: imported photo dates (D143r) and the latest pair of one visit (D143q); a suggestion edited and then
  switched off goes with its country or profession, said in the toast with Undo (D-ONB-7 and D-ONB-8 mean what she edited
  and left on); a chosen suggestion of an unfinished setup takes its new name; an own service with a suggestion's name
  saves both if she chooses both; a typed price goes when the currency changes (owner's decision).
