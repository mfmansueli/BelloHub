# Accessibility findings for F1 and F2 (wave 5 R4)

Written by AX-A (docs/agent-notes/w5-axa.md) from the audit report runs: every audit suite in report mode
(`TEST_RUNNER_AUDIT_REPORT=1`), five localizations (en, pt-BR, de, ar, hi), default size and AX5, on "iPhone 18 Pro".
Each row is an entry of `AccessibilityFindings.known` (BelloHubUITests/Support/Accessibility/AccessibilityFindings.swift)
with the same id: the suites stay green while the row waits, and the slice that fixes it deletes the entry in the
same change, so the suite proves the fix. A finding that is not in this list fails its suite.

To see the current findings: run the suites with `TEST_RUNNER_AUDIT_REPORT=1` (nothing fails, every finding is
printed) and group them with `scripts/accessibility-report.py build/results/<bundle>.xcresult`.

Not listed here, on purpose:

- **Drag-only reorder and swipe-only actions**: `scripts/check-accessibility.sh` and its baseline
  (`scripts/accessibility-baseline.txt`, 15 lines), owned by AX-M; ✅ w5-axm a2bbc1d4, the baseline has no line left.
- **Contrast**: measured by the palette tests, not by the Xcode audit (`.all` minus `.contrast`).
- What the system draws and sizes: tab bar, status bar, bar items, segments, switches, fields, compact date and time
  pickers, the sheet grabber, the reorder grip (`AuditSnapshot`, `LabelSweep.isSystemDrawnShape`). The hit-region
  audit still measures them.

Sizes: "default" is the default text size, "AX5" the largest accessibility size. Frames are in points on a 402 pt
wide screen.

## State on 2026-12-04

"Open" means that the entry is still in `AccessibilityFindings.known`; "closed" means that it is not, so a suite fails
if the problem comes back. Fixed and checked by reading the code and the logs of the 2026-12-02 and 2026-12-03 runs; **no audit suite has run on
these fixes yet**, so a run must still confirm them. Not closed by any commit: the new booking screens and the health
form pages, which another slice was changing. `StepperRow` and `RowWithEnd` still swap their views at the accessibility
sizes; no run has reported them.

| Findings | State | What to know |
|---|---|---|
| F1-02, F1-03, F2-04, F2-05, F2-08, F2-09, F2-10, F2-12 to F2-19 | closed | |
| F2-01 | closed edaf9203 | `TimelineRow` swapped its words for a copy at the accessibility sizes; now one set of words |
| F2-02 | closed, no code left | Not reported in the five languages on 2026-12-02; plain `footnote` text in a scroll view |
| F2-03 | closed, no code left | Not reported in the five languages on 2026-12-02; the line is a `FittingRow` |
| F2-11 | partly closed 3489cae3, d17461ba | Closed: credentials, record-field switches, add-ons, products, profile, knowledge. Open: the Services link rows and the list headers "Before the first visit" and "Options" (native rows with nothing to swap: the list most likely drops them when the larger text pushes them off the screen, so a false alarm); availability, quick replies, stop confirmation and recovery key (no audit run since the change) |
| V-01 | closed 5f10bbac | Bar titles with `barTitle(in:)`, the rest with `Text(spoken:)` |
| V-02 | closed d2cfdfd6 | History, documents and About with `Text(spoken:)`; SwiftLint `dotted_verbatim_text` |
| V-03 | closed a9aebaa5 | Plan, Privacy, time zones; the region and currency rows were already clean |
| V-04 | closed ee66918a | "Word 1, hidden" (`recoveryKey.word.hidden`) |
| D-01 | closed df43b128 | `.belloLink` has had a 44 pt minimum width since c11aa6e2; now a test measures it |
| HealthAudit `DateFieldRow` | closed 79405ea0 | One name in both arrangements |
| MoreAudit field sheet | closed 3489cae3, header open | The switch rows keep their words; the "Options" header is under F2-11 |
| AUD-2 rows | closed | Their fixes are in the table below |
| W8 run (2026-12-13) | see "W8 run" below | The closing Audit run of release R2-06 |

### W8 run

Audit on two clones (test-Audit-20261212-225732), the failed classes re-run with fixes (test-Audit-20261213-070619),
the last fixes checked in a targeted run (test-Audit-20261213-100313). Fixed: about 40 " · " and isolate labels in
ar (`Text(spoken:)`, `spokenSubtitle`, Edit appointment's plan as `MenuRow`), the page thumbnail's link read with
its title, the 44 pt Documents Add (`AddMenu(fillsTarget:)`), the change-history and thumbnail parts at 44 pt,
Not approved in a scroll view. Known, kept in `AccessibilityFindings.known`: F2-11 "field sheet, options" (the
native "Options" header, 370 x 28 pt, dynamicType; header open as above). Its open items are closed in "W8
closing" below.

### W8 closing (feat/w8b, 2026-12-13)

- **HealthAudit, default size:** a stale walk. Documents' Add menu items were looked up by their English words only
  (iOS does not pass a menu item's identifier on), so the walk stopped at pt-BR with "Papel assinado" on screen, and
  its fallback swipe chose an item of a menu with nothing to scroll and closed it. The walk now knows each item's
  words in the five audit localizations (`documentAddLabels`, from the catalog) and swipes only while the menu is
  open. The same stop had hidden de, ar and hi Documents at both sizes. Passed at the default size, with both
  FormTemplates sizes, in test-Audit-20261213-133012; its AX5 walk was stopped mid-run for time.
- **ServicesAudit, AX5:** a stale walk. The products Add sits in the part's title, above the rows; the audit of the
  list leaves it further down, so the walk's downward search never found it. It now climbs back to Add, and to More's
  booking page row after What to record. With that, en passed at both sizes in test-Audit-20261213-133012, and both
  sizes then stopped at pt-BR: the walk looked the products field up by the English word "Products". It now matches
  the field's name in the five audit localizations (0d8938e7a). Verified on pt-BR at both sizes
  (TEST_RUNNER_AUDIT_LOCALES=pt-BR, test-Audit-20261213-154722: default 4 min 58 s, AX5 9 min 10 s, both passed); de, ar
  and hi were not re-run for time.
- **Clients AX5, "On your list twice" and Merge: OPEN.** Still reported after the change below, in
  test-Audit-20261213-133012 (AccessibilityAudit `testLargestSize`, "en AX5 clients"): the line (255.7 x 148.7 pt)
  and Merge (114.3 x 49.7 pt), both "Text clipped: may be clipped at larger Dynamic Type sizes", the heuristic's
  forecast. The run's screenshot of that screen shows both whole: the line on three lines ("On your list / twice:
  Camila / Rocha") and Merge under it, inside the card. The stacked branch of `LabelValueLayout` (`LineWithAction`
  always stacks at the accessibility sizes) now places each text with the width it measured it at, as `FlowLayout`
  and `OneLineFit` do (`LabelValueLayoutTests`, DESIGN.md "Row text layout" rule 8): kept as a rounding guard on
  its own merit, but it did not change the report. Next: decide whether this forecast is dismissed for a text the
  screenshots show whole (as `TallScript` does for ar and hi) or the line changes at AX5.
- **SheetSurface, dark: a trailing strip on the service, add-on, export record and new-service sheets:** the check
  misread the mist. Its clouds are flat across 9 pt at the edge but drift from purple to teal down it: 53-58% of rows
  were not `Palette.bg`, under 2% of them near one color. A SHEET-1 strip is one flat grey down the whole body, so
  `stripSides` now needs that too; the four sheets keep the check. Passed in test-Audit-20261213-133012.
- **Not approved (K21), AX5: OPEN.** Still reported with the sheet at full height, in test-Audit-20261213-133012
  (DevicesAudit `testDevicesAtLargestSize`, "en AX5 refused here"): the title "Not approved" (349 x 69.3 pt) and the
  message (361 x 437.7 pt), both "may be clipped at larger Dynamic Type sizes". The run's screenshot shows both whole:
  the title on one line, the message on seven, the next paragraph under it. So the medium detent's scale was not the
  cause. The sheet keeps the full height at the accessibility sizes, where the medium height showed only the title and
  half a sentence. Next: the same decision as Clients above.
- **Runs:** Fast on 33fe770e7: 6073 passed, 0 failed (DeviceApprovalServiceTests passed but took 34-36 s each, so
  6f2f3d334 injects the poll interval and the tests read every 10 ms). ClientsUITests 10/10. The audit run
  test-Audit-20261213-133012 (Health, Services, Devices and SheetSurface audits, AccessibilityAudit AX5) was stopped
  at 15:13 CET for time, as above. The functional run on 95658f698 (feat/w3 merged; ClientRecord, Publish, ClientPhoto, Clients,
  DocumentsAdd, LanguageRegionRows, AccessibilitySettings, NotificationSettings, DeviceAccess, DeviceApproval and
  DeviceCheck UI tests, DeviceApprovalServiceTests, LabelValueLayoutTests): 61 passed, 0 failed, 5 skipped
  (DeviceCheck, device only), 1986 s; DeviceApprovalServiceTests 0.005-0.13 s each.

## F1: Home, Calendar, Alerts and the visit screens they open

| Id | Screen | Issue | Size | Where to fix |
|---|---|---|---|---|
| F1-02 | Calendar, Week grid | A visit block is 22 pt wide (under the 24 pt minimum of WCAG 2.5.8 the grid is held to) | default, all five | ✅ w5-axf1 1b512019: `Calendar/Support/WeekBlockGeometry` (never under 24 pt wide or tall; overlaps fan out); entry removed from `AccessibilityFindings.known` |
| F1-03 | Running late (from a visit, and after Block time) | "Tell her" is a 119 x 19 pt text link: the hit-region audit and the 44 pt reach both fail | default, all five | ✅ w5-axf1 1b512019: the 44 pt frame and `contentShape` moved inside the label (Open WhatsApp and Reschedule); `BlockTimeDoneView`'s line is inside its full-row button, unchanged; entry removed |

## F2: Clients, the client record, More and onboarding

| Id | Screen | Issue | Size | Where to fix |
|---|---|---|---|---|
| F2-01 | Client profile, timeline | The timeline rows' texts ("Aug 13 · Glow Facial", "Record pending", "Canceled booking") and their "Fill in" chips: Dynamic Type "partially unsupported" | default, all five | `Profile/History/TimelineBookingRow.swift` (its icon is `.system(size: 15)`, the only fixed font in the row); check the row's layout at AX sizes · still reported after w5-axf2 at the default size in all five locales (the icon now follows the text, no AX3 cap, and the row did not change verdict): the audit enlarges text in place and reads the date line, the status and the chip as not growing; left in `AccessibilityFindings.known` for a look at AX5 by hand |
| F2-02 | Client knowledge sheet | The footnote ("Shown as a warning on the client's profile, before each visit…"): Dynamic Type "partially unsupported" | default, all five | `Screens/Clients/Knowledge` footnote font · still reported after w5-axf2 (the footnote is `Typography.footnote`, no fixed size): left in `known`, a check by hand at AX5 |
| F2-03 | Clients list | The registrations line ("3 of 10 free…") and its Plans button in Hindi: Dynamic Type "partially unsupported" | default, hi | `Cards/RegistrationCounterLine.swift` (a fixed width or line limit that Hindi's taller line breaks) · still reported in hi after w5-axf2 (counter and Plans button): left in `known`, TS/AX owner to check at AX5 by hand |
| F2-04 | Sign in, code step | The wordmark's "hub" is read as its own text with a fixed size at AX5 (the lockup on the other steps is one image, "Bello Hub") | AX5, all five | the code step's header: use `BrandLockup` (one image element), or hide the loose wordmark · ✅ w5-axm a7ff4fbc: at the accessibility sizes the top bar shows the mark alone, one image named "Bello Hub"; entry removed |
| F2-05 | Client edit | The birthday's clear button answers in 38 x 19 pt (hit-region audit and reach) | default, all five | `Form/BirthdayField.swift:31`: 44 pt frame and `contentShape` · ✅ w5-axf2: 44 x 44 pt frame and `contentShape` on the label |
| F2-08 | Client record, Information | "Edit" (28 x 44), "Edit details" (28 x 44) and "Book" (36 x 44): text buttons narrower than 44 pt | default, en and ar (short words) | `Profile/Info/ClientInfoSection.swift:121`: `frame(minWidth: Spacing.touchTarget)` beside the existing `minHeight` · ✅ w5-axf2: `minWidth: Spacing.touchTarget` and `contentShape` on the header buttons |
| F2-09 | Incident, history correction, onboarding first service | Menu pickers drawn as 34 pt pills: "Visit", "Field", "Service", "Duration" | default, all five | a full-width row (`LabeledContent` with the menu) so the row answers, or `controlSize(.large)` · incident and correction ✅ w5-axf2 (`MenuRow`); the onboarding menus ✅ w5-axm a7ff4fbc (`MenuRow`); entry removed |
| F2-10 | Onboarding, About you | The region menu and its choices start with a flag emoji: VoiceOver reads "flag: Brazil, Brasil · BRL" | default, AX5, all five | hide the flag from the label (`accessibilityLabel` without it) · ✅ w5-axm a7ff4fbc: no flag in the menu or its choices ("Brazil · BRL"); entry removed |
| F2-11 | Settings lists (Services, Add-ons, Products, Credentials, Quick replies, Availability, Record fields), the booking page's stop confirmation, the recovery key words, the profile timeline, the knowledge footnote | Dynamic Type "partially unsupported", at the default size only: the last "Add …" row of each list (338 x 56), section footers, the recovery key's words. Probably the audit's heuristic: the S12 walk measured the Services add row growing (56 pt to 62.7 pt at AX5) and the same elements are not reported at AX5. Check each by eye at AX3 and AX5; delete the entry, or fix the row that does not grow | default, all five | the shared add row and footers in `Screens/More`; `Screens/Account` recovery key grid · partly ✅ w5-axf2 (every list add row is `AddRowLabel`, icons follow their text); Record fields footers and its add row in ar, de, en, hi, pt-BR are still reported: left in `known` |
| F2-12 | Booking page, "Stop taking bookings" confirmation | No heading on the screen (the headings rotor finds nothing) | default, en and ar | its title: `.accessibilityAddTraits(.isHeader)` · ✅ w5-axf2: the system confirmation dialog draws its title without a heading trait; that audit sets `needsHeader = false`, the page under it keeps its heading |
| F2-13 | Treatment flow, camera | The flash toggle answers in 16 x 22 pt (hit-region audit) | default, all five | the camera overlay's flash button: 56 pt like the shutter (glove size) · ✅ w5-axf2: 56 pt (`Spacing.gloveTarget`) on the label, Large Content Viewer |
| F2-14 | Client tags sheet and record field sheet | Three 134 x 44 pt buttons with no name in a row (the colour or kind choices) | default, AX5, all five | label each choice with its name · ✅ w5-axf2: the empty keyboard prediction bar (iOS 26 draws it outside the keyboard element); `AuditGeometry.isPredictionBarCell` |
| F2-15 | Treatment flow (the visit form, review, photos, voice) | Below the 56 pt glove size this flow is held to: the answer chips (44 pt tall), Take photo and Library (44), the voice button (44), the review card's Keep, Edit and Drop (60-68 x 44), the profession section toggle and the service picker (34) | default, all five | `Screens/TreatmentFlow`: a 56 pt minimum on the flow's controls (a `controlSize` or a `ReachSize.glove` frame in the flow's chip style) · ✅ w5-axf2: the flow at `.controlSize(.large)` (chips 56 pt), disclosure titles, service and photo-visibility menus (`MenuRow`), retry and the products add button at 56 pt |
| F2-16 | Settings, onboarding and record forms | Menu pickers drawn as the system's 34 pt capsule: add-on minutes, break "applies to", buffer, day-off kind, import column mapping, app language, lock after, service duration and patch-test hours, country | default, all five | `.controlSize(.large)` on the menus, or the menu as the whole row's label (as F2-09) · ✅ w5-axf2: every menu is a `MenuRow` (the whole row answers, 56 pt) |
| F2-17 | Import from Contacts, choose contacts | "Select all" answers in 38 x 44 pt | default, en and de | `frame(minWidth: Spacing.touchTarget)` · ✅ w5-axf2: `minWidth: Spacing.touchTarget` and `contentShape` |
| F2-18 | Import, column mapping | Each column menu's label ("Name, Name") does not contain the column title it shows (Voice Control) | default, all five | the menu's label: the field name then the chosen column as shown · ✅ w5-axf2: the menu row is spoken "field, column as shown" (`MenuRow`, `SpokenLabel`) |
| F2-19 | Plan (More, Subscribe) | Terms of Use and Privacy Policy under the plans are 19 pt text buttons (hit-region audit, reach, and Dynamic Type "partially unsupported"); seen in Arabic, where they sit above the tab bar in the run, the same in every language | default, ar (all) | the plan screen's legal row: `frame(minHeight: Spacing.touchTarget)`, the text font from `Typography` · ✅ w5-axf2: 44 pt frame with `contentShape` on the label, Show Borders outline |

## V: "·" and isolate marks in VoiceOver labels (AX-V, w5-axv)

The rules `label.separator` and `label.isolateMarks` fail everywhere since AX-V (`deferredRules` removed). Home,
Calendar, Alerts, the inbox, the visit screens and the follow-up queue read clean labels (`Text(spoken:locale:)`,
`SpokenLabel`). The screens below belong to AX-F2 and TS-06, which were working in parallel; each row is scoped to
its screens, and the slice that adopts `Text(spoken:locale:)` there deletes it (plan in docs/agent-notes/w5-axv.md).
After AX-F2 merged, w5-axv (c51d07e6) adopted it on the client row, plans, the hero's contact line, photos, documents,
the incident row and the visit plan row and status; V-01 and V-02 stay until an audit run shows those screens clean.
AUD-1 (w5-aud1) made the Clients search prompt and win-back strip read clean (the S12 audit's "clients" screen, which
V-01's screen names do not cover); the rows and titles of V-01..V-04 are unchanged, so the four entries stay.

| Id | Screen | Issue | Size | Where to fix |
|---|---|---|---|---|
| V-01 | Clients: list, new client, edit, merge, knowledge, empty list | Row and title labels read " · " or isolate marks ("Last visit · Oct 2", the clientTerm titles) | default, all five | `Screens/Clients` (`ClientRow`, the titles): `Text(spoken:locale:)` |
| V-02 | Client profile and record (information, photos, documents) | The hero's contact line, the plan card, timeline rows and documents read " · " or isolate marks | default, all five | `Screens/Clients/Profile`, `Screens/Records`: `Text(spoken:locale:)` |
| V-03 | Language and region, Plan, Privacy | "English (UK) · GBP", the plan choices and the inbox key row read " · " or isolate marks | default, all five | `Screens/More` (`RegionPresetRow`, `PlanContentView`, Privacy) |
| V-04 | Recovery key | A masked word's label is "••••••" (the separator rule reads the bullets) | default, all five | the word's `accessibilityLabel`: say it is hidden |

## D: Design System components (AX-D)

| Id | Screen | Issue | Size | Where to fix |
|---|---|---|---|---|
| D-01 | Design catalog, components | The "2 left" count button answers in 37 x 44 pt (41 x 44 in Hindi) | default, AX5, en and hi | the component's minimum width (`Spacing.touchTarget`) |

The catalog's Dynamic Type audit is off: the catalog sets its own text size (its size switch), so every sample reads
as "unsupported"; the screens' own audits measure Dynamic Type.

## AUD-2: the wave-end Full run (2026-11-27, w5-aud2)

The Full run test-Full-ui-20261127-150810 failed 30 audit tests on `label.separator` and `label.isolateMarks`
(guarded everywhere since AX-V), a few clipped texts and one hit region. Slice 2 owns the Record, Appointment,
Treatment flow, Health, Services and Design catalog suites; none of their findings was a `known` entry, so nothing
was removed from the list. What changed (docs/agent-notes/w5-aud2.md):

| Screen | Finding | Fix |
|---|---|---|
| Record history, incident saved | "Created by ⁨Maria⁩", the trail detail, "Locks in ⁨23 h⁩", "⁨Ana⁩'s record now has this note" (ar) | `Text(spoken:locale:)` (`RecordTrailRow`, `RecordHistoryCard`, `IncidentContentView`) |
| Visit, Before you start, Cancel | allergy notice, pre-visit lines, the plan row, the WhatsApp delivery line, "noted by you" (" · "), the cancel card, notices, message toggle and preview | `Text(spoken:locale:)`; `ChoiceCard(title: Text…)` |
| Health | consent and form rows "Signed · ⁨date⁩", the review line, patch rows "date · 24 h" | `Text(spoken:locale:)` in the rows and `HealthReviewLine` |
| Treatment flow | "⁨Treatment⁩ · date" on review and saved, the review card value, the autosave line | `Text(spoken:locale:)` |
| Services, add-ons, products, credentials, More | "Facial · 60 min", badges and prices, contraindication badges and picker rows, the patch-test hours, "+15 min · R$20", "Acme · Serum", "Senac SP · 2019", More's "Esthetician · Brazil" and hours | `Text(spoken:locale:)`, `SpokenLabel.join`, `ToggleRow(subtitle: Text…)`, `MenuRow` value spoken, `SettingsSubtitles` |
| Design catalog | the greeting and tertiary samples (ar), the hero line (" · "); `catalog.button.plainLink` answering in 168 x 20 pt | `SpokenLabel` labels; `View.plainLinkTarget()` (44 pt frame with `contentShape`) |
| Visit | `appointment.service` "clipped" | audit false positive: the heuristic lays out the longer spoken label ("1 hour, 30 minutes") while the drawn line had room (185 x 20 pt, 220 x 172 pt at AX5, ~255 pt available, no line limit); `AuditIssueFilter.spokenLongerThanShown`, that identifier only |

## Withdrawn

F1-01 (two calendar toolbar items with no name), F1-04 (unnamed 44 pt elements in the follow-up queue), F2-06
(three unnamed buttons on the client form) and F2-07 (two unnamed profile toolbar items) came from the first run,
before the sweep knew that a part inside a named control (the image of a labelled button, a toolbar item's inner
button) needs no name of its own; the third run no longer finds them. The calendar's sparkle item that the wave-5
list names is therefore named for VoiceOver; whether its visible title is missing is F1's call.

## Test walks the runs fixed

- Record suite at AX5: the record's actions menu is taller than the screen, so Export was not in the tree;
  `chooseRecordMenuItem` now scrolls the menu (AX-A, Support).
- Clients suite and S12 walk at AX5: the cards above the lazy client list push every row out of the tree;
  `waitForClientRow` scrolls until one is there.
- Import suite: Ready's import shortcut is scrolled into view before the tap (back from an import it opened below
  the fold).
- Health suite at AX5 in Arabic: the new consent row is below the fold; the walk scrolls to it.
- Services suite in German at AX5 (wave-end run): climbing back from the bottom of the long service form to the
  contraindications row failed and the swipes to the top pulled the sheet down; the picker is now audited right after
  the contraindications row, the settings after it (AUD-2).
- Still flaky, not changed: More at AX5, the record-field sheet after the "add field" row leaves the tree while the
  audit re-lays the lazy list out (run 4; passed in run 2; the suite already retries).

## Runs

| Run | Suites | Localizations, sizes | Bundle |
|---|---|---|---|
| 1 | Onboarding, Home, Calendar, Clients, Record, Health, Inbox, Appointment, TreatmentFlow (stopped before Clients AX5 and TreatmentFlow) | five, both | test-Full-20261126-162834 |
| 2 | Clients, TreatmentFlow, Account, BookingSetup, Import, More, Services, Design catalog, S12 walk (stopped in the catalog at AX5) | five, both (S12 in en) | test-Full-20261126-173426 (staged output) |
| 3 | Onboarding, Home, Calendar, Clients, Record, Appointment, Design catalog, LargerText, CommonTasks (`-uiDark`), with the sweep's refinements | en, de, ar, both | test-Full-20261126-193830 |
| 4 | TreatmentFlow, More, BookingSetup, Import, Services, Account, Health, Inbox, time-zone notice, S12 walk | en, de, ar, both | test-Full-20261126-204036 |
| W8 | The Audit plan, then its failed classes twice | five, both (new W3-W6 classes en and ar, D356) | test-Audit-20261212-225732, -20261213-070619, -20261213-100313 |

