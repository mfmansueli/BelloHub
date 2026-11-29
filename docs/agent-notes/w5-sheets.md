# w5-sheets (SHEET-1): sheets are one surface edge to edge

Owner, 2026-11-29 (iPhone 15 Pro, dark, `IMG_7868.PNG`): Clients > Import clients, result step "1 new registration":
grey strips about 30 pt wide down both sides of the sheet, around a darker column; the bottom bar spans the width.
Then: "check if this happens in other places".

## Cause (proved)

Not the contact picker and not the step transition. `ImportResultView` is `ScrollView { StaggeredStack { … } }
.background(Palette.bg).safeAreaInset(edge: .bottom) { bar }`. With nothing under the title (one or three contacts,
no skipped rows, nothing waiting for a plan) the content is only as wide as "1 new registration" plus the gutters,
and the scroll view took that width (measured with a GeometryReader probe on the simulator: scroll view 328.7 pt at
x = 36.7 inside a 402 pt sheet; the bar's container 402 pt). `Palette.bg` painted only that column; the sheet's
own system grey showed beside it. The spreadsheet fixture of the UI tests always had a "2 entries skipped" card
(`maxWidth: .infinity`), so no test saw it. Reproduced through the real system picker (1 contact) and through
`-uiContacts four` + "Try 3" (`build/screenshots/sheet-sweep-before/dark-import-result-short.png`).

## Fix (one place each)

- `DesignSystem/Components/BelloSheet.swift`: `belloSheet(isPresented:|item:)` and `belloFullScreenCover` set the
  sheet's own background to `Palette.bg` (`presentationBackground`), as the system does with its own sheets; all 79
  app presentations use them, the 45 hand-set `.presentationBackground(Palette.bg)` are gone. `systemSheet` /
  `systemFullScreenCover` keep the system background for the share sheet (2), Safari and the document scanner.
- `StaggeredStack` takes the whole width it is offered (`frame(maxWidth: .infinity, alignment:)`), so a short screen
  keeps its text on the gutter.
- `scripts/check-ui-patterns.sh` rule 9: a bare `.sheet(` / `.fullScreenCover(` or a hand-set
  `presentationBackground(Palette.bg)` anywhere outside `BelloSheet.swift` fails.
- Seen in the sweep, fixed too: the choose step's "Before you import" lost its first letter on the list row's edge
  (`ImportPlanSummary`, inset like the card's labels).

## Tests

- `ImportClientsUITests.testASmallGroupCanBeTriedFirst` (Full): on the short result, the title is on the gutter,
  the tallest scroll view spans the sheet, and both edge columns are `Palette.bg` (`XCUIApplication+SheetSurface`).
- `SheetSurfaceAuditUITests` (Audit plan): opens every reachable sheet, cover and pushed screen, waits for it to
  settle, and fails on a strip (a flat band of another color down more than half the body; a card's shadow fades
  and does not count) or a main scroll view narrower than the screen. Partial-height sheets are read inside their
  own edges. `TEST_RUNNER_SCREENSHOT_DIR`, `TEST_RUNNER_SHEET_THEMES`, `TEST_RUNNER_SHEET_ONLY`.

## Every presentation in the code (79 `belloSheet`/`belloFullScreenCover` call sites + 4 system ones)

"Sweep" names the `SheetSurfaceAuditUITests` entry (shots in `build/screenshots/sheet-sweep-before|after/<theme>-<name>.png`).
"Same sheet as" means the presented view is one the sweep already opens from another place. Fixed by: B = `belloSheet`
(sheet background), S = `StaggeredStack` fills the width, R = rule 9 only (not reachable in a UI test).

| Presentation (file:line) | What | Reached by | Strips before | Fixed by |
|---|---|---|---|---|
| Clients/Import (MoreView:46, ClientsTabView:56, NewClientView:93, Integrations:39) | Import: sources, mapping, choose, result, result with nothing under the title | sweep import-*, import-in-new-client, import-in-integrations; ImportClientsUITests | **yes** (result-short) | B + S |
| ImportClientsFlowView:38, NewClientView:92, BookingRequest:34, Home:81, RegistrationCounterLine:35 | Paywall / Your plan | sweep import-paywall, booking-request-paywall, plan-paywall (same `PaywallSheet`) | no | B |
| ClientsTabView:56, ClientPickerSheet:51, NewAppointment:92 | New client | sweep new-client, new-client-in-appointment | no | B |
| Home:80/82, Privacy:59, Alerts:52 | Quick access; Choose client | sweep quick-access, client-picker, privacy-client-picker (mailbox picker: same sheet) | no | B |
| AgendaDestinations:40 (12 cases) | New appointment, reschedule, edit, cancel, message, no-show, before you start, running late, block time, edit block, blocked time, client message | sweep new-appointment, reschedule, edit-appointment, cancel-appointment, message-client, no-show, before-you-start, running-late, block-time, block-list, client-message (edit block = BlockTimeView) | no | B |
| RecordDestinations:32 (4 cases), :49 | Incident, incident detail, export record, organize photos; treatment flow (cover) | sweep incident, export-record, treatment-flow; incident detail / organize photos R | no | B |
| BookingRequest:39 | Suggest another time (partial) | sweep suggest-time | no | B |
| RootView:365, :294 | Session expired (partial); account deleted | sweep session-expired; account deleted R (needs the deletion server) | no | B |
| Services:36, AddOns:44, Products:35, Tags:27, QuickReplies:85, Credentials:51/54, RecordTemplate:43, Personalization:67 | Editors and preview from More | sweep service-editor, add-on-editor, product-editor, tag-editor, quick-reply-editor, credential-editor, credentials-preview, field-editor, option-add | no | B |
| ServiceChoiceActions:43, AddOnChoiceActions:41, NewAppointment:96/99, EditAppointment:53/56, SessionPlanFormFields:57, VisitDetailsCard:67 | Service / add-on editor from a choice list | sweep new-service-in-appointment; the rest same sheets | no | B |
| QuickReplyChoiceList:54, ClientTagList:63, KnowledgeChoiceList:70, TreatmentFieldInput:39, TreatmentOptionList:56, TreatmentOptionActions:46/62/63 | Editors from inside a form | sweep quick-reply-in-message; the rest same sheets (option add, tag, product, field, answers) | no | B |
| RecordTemplate:46/52 | Field services, field answers (partial) | R (open from a swipe action) | - | B |
| Privacy:62, Plan:79 | Legal notice | sweep legal-notice | no | B |
| Account:61, DeleteAccountSheet:45 | Delete account; export everything | sweep delete-account, export-all | no | B |
| BookingSettings:77, Availability:75/76, Waitlist:42 | Pause; hours, break, day off; closing-hours review; offer a time | sweep pause-booking, break-editor, day-off-editor; review and waitlist R (need a pending change / an entry) | no | B |
| Health:51/54 | Patch test; consent | sweep patch-test, consent | no | B |
| RecordHistory:28/31, VisitDetail:46/49/57/60/64, ClientProfile:58/62 | Correction; photo detail, reuse visit, visit day, compare photos, photo viewer (cover) | sweep record-correction; the rest R (need a photo pair or a visit menu item without id) | no | B |
| ClientEditView:89 | Merge | sweep client-merge | no | B |
| ReadyStepView:37, WorkplaceStepView:46, ServicesStepView:34, WorkplaceView:60, SetupPreviewRow:26 | Setup: link, address search, custom service; setup preview (cover) | sweep ready-link, setup-preview; address search and custom service R | no | B |
| EditablePhotoAvatar:54, AvatarPhotoPicker:32 | Avatar viewer, framing (covers, photo on black) | sweep avatar-viewer, avatar-framing (edge content: not read) | - | B |
| LockedView:36 | Restore key | R (needs a missing vault key) | - | B |
| CatalogComponentsSection:51, QuickAccessSheet:232 | DEBUG catalog sample; #Preview | not app UI | - | B |
| ExportRecord:40, PhotoViewer:49 (share sheet), SafariView:47, ConsentRecordSheet:73 (scanner) | System screens | system UI, keeps the system background | - | `systemSheet` / `systemFullScreenCover` |
| Pushed screens: the 16 More rows, client profile, health, record history, appointment, booking request, follow-ups | Screens with a scroll view or a bottom bar | sweep push-* | no | (S where they use StaggeredStack) |

## Results (2026-11-29)

| Run | Screens checked | Strips | Notes |
|---|---|---|---|
| Before the fix, iPhone 17, dark (`sheet-sweep-before/`) | 68 (+3 paths fixed afterwards, 1 photo cover not read) | **1**: import result with nothing under the title | the owner's case; every other screen was one surface |
| After, iPhone 17, dark + light (`sheet-sweep-after/`, 78 entries x 2) | 152 (+4 photo covers not read) | **0** | `SheetSurfaceAuditUITests` 1/1 |
| After, iPhone SE density ("Cue v10 iPhone SE", 750x1334), dark + light (`sheet-sweep-se/`) | 30 | **0** | app uninstalled, simulator shut down |

Also: `ImportClientsUITests` 3/3, `ContactsImportUITests`, `MoreUITests`, `SuggestTimeUITests`, `SessionExpiredUITests`,
`PublishUITests`, `AvatarFramingUITests` 19/19 (+1 device-only skip); Fast 3843/3843; `check-ui-patterns.sh` clean.

Lessons for the sweep itself: a sheet's content exists while the sheet still slides up (the shot now waits for the
ready element to keep its place), partial-height sheets float inside the screen's edges (read inside them), and in
light a card's shadow reaches the edges (a strip is a flat band, a shadow fades).

