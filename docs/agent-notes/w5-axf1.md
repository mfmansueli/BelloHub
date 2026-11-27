# w5-axf1: accessibility slice F1, Home, Calendar and Alerts (wave 5, R4)

Branch `flow/w5-axf1` from `flow-completeness` (03c58347), flow-completeness merged in at 9ccd67cf (TS-05, the shared
ToastRig). Worktree `.claude/worktrees/w5-axf1`. Plan: docs/plans/wave-5.md row AX-F1; docs/plans/accessibility-findings.md
F1; docs/plans/accessibility-excellence.md §5; docs/flows/daily-work.md 2.3; docs/agent-notes/w5-axd.md (findings for
F1); backlog R2-02. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| F1-02 week-grid blocks 22 pt wide | done | 1b512019 | WeekBlockGeometryTests; CalendarUITests.testWeekBlocksAreAtLeast24PointsAndThisWeekHasATitle; CalendarAudit guards it (entry removed) |
| F1-03 running-late "Open WhatsApp" 119 x 19 pt | done | 1b512019 | AppointmentAudit guards it (entry removed) |
| Sparkle toolbar item with no visible title | done | 1b512019 | CalendarUITests (label), CalendarAudit |
| Colour-only no-show vs completed | done | 1b512019 | CalendarVisitStyleTests |
| Free hour not visibly tappable | done | 1b512019 | CalendarDayLayoutTests (free hours) |
| Large Content Viewer on icon-only buttons | done | 1b512019 | build (device pass H23) |
| Button Shapes outline on plain text links | checked, nothing to change | — | see Decisions |
| R2-02 notification prefs leak between UI-test launches | done | 1b512019 | NotificationSettingsServiceTests (store shared, in-memory store) |
| Parity P10 screenshot contrast | left | — | — |

## What was built

- `Screens/Calendar/Support/WeekBlockGeometry`: a block's x and width in a week column (24 pt minimum; overlapping
  visits that do not fit side by side fan out, the last ending at the column's edge) and its height (24 pt minimum,
  was 22). `WeekGridView` uses it.
- `RunningLateContentView` (Screens/Appointments, named by F1-03): the 44 pt frame and `contentShape` moved inside the
  labels of Open WhatsApp and Reschedule; on the Button they only grew the layout. `BlockTimeDoneView`'s "Open
  WhatsApp" line is inside its full-row button, so it needed nothing.
- `WeekGlanceContent` "Back to this week": the same frame-inside-label fix; Large Content Viewer on its arrows.
- Calendar toolbar: `Text("weekGlance.title")` ("This week") replaces the sparkle and its VoiceOver-only label.
- `CalendarVisitStyle.showsSymbol`: completed and no-show always draw their status symbol; the rest with DWC.
- `CalendarDayLayout.freeHourIndices(now:)`: whole working hours with no visit, break or block, not over yet; the day
  timeline draws a 13 pt `ink3` "+" at their leading edge (hidden from VoiceOver).
- Large Content Viewer: calendar previous/next, week-glance previous/next, New appointment's guest remove.
- R2-02: `NotificationSettingsService.prefsStore`; HomeView, AlertsView and FollowUpsView pass it to their ViewModels;
  the ViewModels' default is the new `InMemoryNotificationPrefsStore` (also `NotificationService`'s);
  `AgendaDigestSource` requires its store; `DefaultsNotificationPrefsStore(defaults:)` has no `.standard` default.
  `AppDependencies` also gives `NotificationService` the session's `DefaultsCheckInReminderStore`, which leaked the same way.
- `AccessibilityFindings.known`: F1 is empty. `scripts/accessibility-baseline.txt` had no F1 line (all AX-M).

## Decisions taken (small, reversible)

- **"This week" as the toolbar title**, the destination screen's own title, not "Week at a glance" (too long for a
  bar item in fr, de, tr). No icon beside it: a toolbar Label shows the icon only. Revert = the one toolbar line.
- **History statuses always carry their symbol** (completed checkmark, no-show triangle); open statuses only with
  Differentiate Without Color, so an ordinary day keeps its calm look (AX-D's choice for the open ones).
- **Free-hour "+"** only on whole free working hours that are not over (the current hour counts while time is left);
  a half-free hour shows nothing, the tap still works there.
- **Overlaps in the week grid fan out** rather than shrinking under 24 pt; the day view and the week list show them in full.
- **Button Shapes**: no change. The `.buttonStyle(.plain)` buttons in Home, Calendar and Alerts are rows, cards, tiles
  and avatars (chevrons or surfaces), not text links; the text links ("Today", "Show all times", "Another time",
  "All seen", "Use day view", "Open WhatsApp") use the system style, which draws its own shapes when the setting is on.
  Adding `buttonShapeOutline()` to them would draw two shapes on a device.
- Not in this slice: "the lock keeps an open sheet's text" (excellence §5 lists it for F1 and F2; wave-5 gives it to AX-F2).

## Files touched outside the owned folders (one line each)

- `Screens/Appointments/RunningLate/RunningLateContentView.swift`: F1-03 (named by the finding).
- `Screens/FollowUps/FollowUpsView.swift`, `FollowUpsViewModel.swift`, `Screens/Shared/Agenda/Digest/AgendaDigestSource.swift`: R2-02.
- `Managers/Notifications/` (new `InMemoryNotificationPrefsStore`, `DefaultsNotificationPrefsStore`, `NotificationService` default, `NotificationSettingsService.prefsStore`): R2-02.
- `Screens/Main/Support/AppDependencies.swift`: check-in reminders on the session's defaults (two lines).
- `BelloHubUITests/Support/Accessibility/AccessibilityFindings.swift`: F1 entries removed.

## Keys for the copywriter

- Removed: `calendar.toolbar.weekGlance` ("Week at a glance"; the toolbar now shows `weekGlance.title`, "This week").
  Also pruned by `merge-strings.py --prune`: `followUpQueue.error.save` (no batch and no Swift file used it).
- Added or changed: none. Batch `Config/Locale/strings/w5-axf1.json` not needed.
- For review: "This week" is now a toolbar button title in all 14 localizations (reused screen title).

## Test runs

- `scripts/test.sh fast` after the first merge (9ccd67cf): 3389 passed; four SwiftLint warnings of mine fixed in 231e71dc.
- `scripts/test.sh only` (one run): WeekBlockGeometry, CalendarDayLayout, CalendarVisitStyle, NotificationSettingsService,
  HomeViewModel suites, CalendarUITests, HomeUITests, AppointmentUITests (running late), HomeAuditUITests and
  CalendarAuditUITests at the default size: 62 passed, 2 failed:
  - the new week-block UI test read 23.99999 pt (floating point): it now allows half a point, as the audit allows 1 pt
    (fixed in the next commit). Its two reruns could not start: "the test runner failed to initialize for UI testing
    (Timed out waiting for AX loaded notification)", a simulator problem while other worktrees were building; not rerun
    again so the Mac stays free. The coordinator's run will show it.
  - CalendarAuditUITests at the default size: the week audit passed with F1-02 out of the baseline (the reach check sees
    the 24 pt blocks); then the reschedule step's long press found no menu: "Computed hit point {-1, -1} after
    scrolling to visible" for the day's first visit after the walk swiped up (run at 02:20 local; the walk's
    `auditReschedule` scrolls by `isHittable`). A walk problem in AX-A's suite, not the screen; for the coordinator.
- After merging flow-completeness again (22a613ba, T7a): `fast` 3389 passed; three line-length warnings the T7a merge
  brought into Alerts, FollowUps and Records fixed (line wraps only); `check-strings.sh --final` passed; SwiftLint clean.

## Left

- Parity P10 (screenshot contrast) not started.
- HomeAuditUITests / CalendarAuditUITests at the default size: to run once at the end (allowed by the coordinator).
