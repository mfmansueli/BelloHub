# w5-aud1: wave-end audit failures, slice 1 (wave 5, AUD-1)

Branch `flow/w5-aud1` from `flow-completeness` (14318b37). Worktree `.claude/worktrees/w5-aud1`. Plan:
docs/plans/wave-5.md; input: the wave-end Full run (test-Full-ui-20261127-150810, 30 audit tests failed). Nothing pushed
or deployed.

Classes: OnboardingAuditUITests, ImportAuditUITests, InboxAuditUITests, HomeAuditUITests, CalendarAuditUITests,
MoreAuditUITests, BookingSetupAuditUITests, AccessibilityAuditUITests. The run's summary printed one failure per test;
the result bundle held 425 findings for these classes (all read, grouped below).

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Spoken labels (no " · ", no isolates) on the screens of these classes | done | (pending) | audit batch |
| Calendar audit: New appointment's discard question | done | (pending) | CalendarAuditUITests |
| Home's next line "clipped" (spoken longer than shown) | filtered, proven | (pending) | AccessibilityAuditRulesTests |
| Tag sheet "clipped" texts (medium sheet) | done (sheet at large) | (pending) | MoreAuditUITests |
| Record field sheet did not open (ar AX5) | test retry | (pending) | MoreAuditUITests |
| AccessibilityAudit week grid reach 24 pt | test option (as CalendarAudit) | (pending) | AccessibilityAuditUITests |

## What was found and done

- **Shared parts.** `MenuRow`'s title and value are `Text(spoken:locale:)` (the row's label was already joined, but
  VoiceOver reaches both texts; the audit read "⁨Nome⁩" in the import column menus). `ToggleRow` takes an optional
  `spokenTitle` (the design system cannot use `SpokenLabel`, so the caller passes the cleaned title: No-show's
  "Canceled inside ⁨٢٤ س⁩" in Arabic).
- **Settings lines.** `SettingsSubtitles.availability` ("Mon to Fri · 9:00 AM – 6:00 PM", More and Quick access), the
  More header and Quick access headline ("Esthetician · Brazil"), the booking page's hours row and rules row, Account's
  Language and region row ("Brazil · English (US)"), the availability detail rows: spoken.
- **Onboarding.** The region menu is a `MenuRow` (was a bare `.menu` picker, whose label read "United States · USD");
  the code step's "We sent a 6-digit code to ⁦+1…⁩", Ready's subtitle and import card: spoken.
- **Import.** Entry and preview rows (name, phone, issue), choose title, trial items, skipped title, selection count,
  import button, mapping file line, sources title, result texts: spoken. The navigation title drops the isolates (the bar
  draws a plain string, a spoken label cannot reach it).
- **Inbox.** Booking request subtitle, reasons, plan notice, held suggestion, unverified notice; reschedule request
  subtitle and lines; waitlist lines: spoken.
- **Other text from catalog strings with arguments** in the scope folders (Calendar, BookingSettings, Availability,
  RecordTemplate, Tags, More): every `Text(resource.localized(in: locale))` became `Text(spoken: resource, locale:)`
  (same visible text; the label without isolates). Dialogs left as they were (`TagDeletionDialog`,
  `FieldDeletionDialog`, `DeleteAccountSheet`): not audited and not a `Text` label.
- **Clients (AccessibilityAuditUITests only).** The search prompt drops the isolates (the system field reads its prompt
  as its name); the win-back strip is spoken. The rest of Clients stays V-01.
- **Calendar audit.** Cancel on New appointment with a client chosen now asks first (TS-02); the test never answered,
  so the sheet stayed up and the long press for Reschedule landed under it ("no menu item calendar.visit.menu.reschedule"
  in both tests). The test taps Discard and waits for the sheet to go.
- **Home's next line, clipped.** "Next up, in 31 minutes" is spoken, "Next up · in 31 min" shown: the clipped audit
  measures the label. Proven by LocalizationScreenshotUITests (35bd4222, the line whole in every screenshot) and by the
  frame (128 pt, the width of the shown line). `AuditIssueFilter.spokenLongerThanShown` dismisses only that
  identifier, only for clipped; a rules test pins it.
- **Tag sheet, clipped.** The error ("You already have a tag with this name.") and "Verde-sálvia": every frame on that
  sheet came at 0.96 of its size around the screen's centre (the medium detent's inset card), so lines that fill their
  width read as clipped. The sheet now opens at the large detent like every other editor sheet in the app.
- **Record field sheet, ar AX5.** The tap on Add field found the screen unchanged (the lazy list was still moving after
  the audit): the test brings the row back and taps once more.
- **AccessibilityAuditUITests, calendar week.** Two overlapping visits split a 48 pt column: 24 x 36 pt blocks. The same
  `reachByPrefix = ["calendar.visit.": .grid]` as CalendarAuditUITests (F1-02, WCAG 2.5.8 with the week list one tap
  away).

## Left to others

- Services rows ("Facial · 60 min") in AccessibilityAuditUITests' services screens: AUD-2's ServicesAudit scope
  (w5-aud2 edits `ServiceRow`).

## Decisions taken (small, reversible)

- Tag editor sheet at the large detent only (was medium and large). Revert: `.presentationDetents([.medium, .large])`.
- Navigation title of Import and the Clients search prompt shown without isolate marks (one-word argument at the end).

## Keys for the copywriter

- Added, changed, removed: none (only how existing strings are spoken).

## Test runs

- (pending)
