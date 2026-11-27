# w5-axv: accessibility slice V, VoiceOver navigation (wave 5, R4)

Branch `flow/w5-axv` from `flow-completeness` (f39f50a8). Worktree `.claude/worktrees/w5-axv`. Plan: docs/plans/wave-5.md
row AX-V; docs/plans/accessibility-excellence.md §3 items 1-2 and §5 round 2 V; docs/agent-notes/w5-axd.md (SpokenLabel),
w5-axa.md (the audit's deferred rules), w5-axf1.md. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Rotors: Appointments + Free times (Calendar day), Appointments (week grid, day and week lists, Home), Needs your answer (Alerts) | done | 9d55cc80 | CalendarRotorEntriesTests, HomeRotorEntriesTests, AlertsRotorEntriesTests |
| Calendar read in time order (day timeline layers; week heading then its column) + day summary with free hours | done | 9d55cc80 | CalendarReadingOrderTests, CalendarVisitTextTests (daySummary, Arabic label) |
| SpokenLabel adopted (Home, Calendar, Alerts, Inbox, visit screens, follow-up queue, shared to-close and message title) | done | 9d55cc80 | CalendarVisitTextTests; the audits (coordinator's run) |
| Audit guards "·" and isolates (deferredRules removed; F2/TS-06 screens listed V-01..V-04) | done | 9d55cc80 | AccessibilityAuditRulesTests (unchanged rules); audits at the coordinator's run |
| `.textSelection` on long read-only text (legal notices, the client's request note) | done | 267da3aa, merge | build |
| Reschedule request times, Before you start's result: spoken | done | 0791f963 | fast |
| Clients rotors (Allergies, Cancels often) and client record rotor (History) | done | c51d07e6 | ClientsRotorEntriesTests, ClientHistoryRotorEntriesTests |
| Spoken lines on Clients and the record (row, plans, hero contact, photos, documents, incident, visit plan and status, organize, compare) | done | c51d07e6 | fast; V-01/V-02 kept until an audit run proves them |

## What was built

- **Shared rotor plumbing.** `Models/Accessibility/RotorEntry` (id + spoken label); `Screens/Shared/Accessibility/`:
  `ScreenRotor`, `View.rotors(_:in:locale:)` (drops a rotor with no stop), `View.rotorStop(_:)` +
  `RotorStopModifier`, and `EnvironmentValues.rotorNamespace`, so the many small views a rotor stops on (visit blocks,
  Home rows, every `AlertCard`) need no new initializer parameter.
- **Builders (pure, `Support/`).** `CalendarRotorEntries` (visits by start, with the day on the week; free whole
  working hours from `CalendarDayLayout.freeHourIndices`), `HomeRotorEntries` (next visit, then the rest of today),
  `AlertsRotorEntries` (refused moves, overlaps, booking and reschedule requests, "Is this {client}?", mailbox copy,
  deletion and unmatched items; not the waitlist, activity, check-ins or records).
- **Reading order.** `CalendarReadingOrder`: `accessibilitySortPriority` by minute on the day timeline (visit, then
  band, then hour row at the same minute), the timeline's ZStack a `.contain` container; the week grid a container
  where heading i then column i read before day i+1, each column its own container, its visits by start.
- **Day summary.** `CalendarVisitText.daySummary`: "Thursday, November 26, 3 appointments, 2 free hours" on the week
  heading (free hours only when there are some and the day is open). New key `calendar.week.freeHours` (plural).
- **Spoken text.** `Text(spoken:locale:)` (a String or a `LocalizedStringResource`) and
  `Text(verbatim:spokenAs:locale:)` in `Screens/Shared/Accessibility/Text+Spoken.swift`: the visible text keeps its
  " · " and isolates, the accessibility label goes through `SpokenLabel.join`; a combined card reads its children's
  labels, so the card is clean too. Durations on Home's next card, Reschedule and the visit screen are spoken wide
  (`Formatters.spokenDuration`). `CalendarVisitText.accessibilityLabel` and `addLabel` go through
  `SpokenLabel.clean` (the system wraps arguments in isolates in Arabic).
- **Audit.** `AccessibilityFindings.deferredRules` and the `A11Y-DEFERRED` branch of `AuditReport` are gone:
  `label.separator` and `label.isolateMarks` fail on every screen except the four known rows below.
- `WeekAgendaList` is a `VStack` (was lazy): seven sections, and a rotor only reaches rows that exist.

## Decisions taken (small, reversible)

- **Rotor names**: "Appointments" (not "Visits": the app's glossary word, the same as the week heading's count),
  "Free times", "Needs your answer". Revert = the three `rotor.*` values. (Copy pass w5-copy4: now "Free hours" and
  "Waiting for you"; docs/agent-notes/w5-copy4.md.)
- **Home has no Free times rotor**: Home draws no free time of its own (the week row only counts them); the day view has
  them one tap away. The week grid has no Free times rotor either: its free hours are not elements (one tap gesture
  per column, hidden from VoiceOver); its heading says how many.
- **Needs your answer** holds only the cards that wait for her decision; the waitlist, activity news, check-ins and
  records to write stay out (they are news or her own task, not an answer someone waits for).
- **Free hours said only when there are some**: "0 free hours" on a past or full day is noise.
- **Isolates in the visible text stay**: they keep names and times in order in right-to-left text; only the spoken
  label loses them. The middle dot stays visible too (the design's separator).
- **F2/TS-06 screens are known findings, not deferred rules** (V-01 Clients, V-02 client profile and record, V-03
  Language and region, Plan, Privacy, V-04 the masked recovery-key words, whose "••••••" is the bullet the separator rule
  reads): every other screen is now guarded.

- **No selection on private or clinical text**: her private note on a visit and Before you start's note, "remember
  today" and record details are not selectable (first added in 267da3aa, taken out at the merge with AX-F2's SEC-32:
  docs/06 §4.4 keeps clinical text off the pasteboard). Selectable: the legal notices and the client's own request
  note. The record's non-private fields were already selectable (`VisitFieldsCard`, F2's).

## Files touched outside Home, Calendar, Alerts, Inbox (one line each)

- `Screens/Appointments/` (AppointmentContentView, VisitSummaryRow, RunningLateContentView, BeforeYouStartContentView,
  MessageClientContentView): spoken lines; no F2/TS-06 folder.
- `Screens/FollowUps/Rows/FollowUpRowCard.swift`: the reason line spoken (the queue audit reported its isolates).
- `Screens/Shared/Agenda/ToClose/VisitsToCloseContent.swift`, `Screens/Shared/ClientMessage/ClientMessageContentView.swift`:
  spoken message and title.
- `BelloHubUITests/Support/Accessibility/AccessibilityFindings.swift`, `AuditReport.swift`: the deferral removed.

## Clients and client record rotors (after AX-F2 merged, c51d07e6)

- **Clients list: "Allergies" and "Cancels often"** (`ClientsRotorEntries`): the visible clients (search and filter
  applied) with an allergy she noted ("Ana Costa, Latex, Fragrance") or that the row marks "Cancels often"
  (`HabitsCalculator`), in list order. The list is a lazy `List`, so these use `View.lazyRotor` (the system's
  `accessibilityRotor(_:entries:entryLabel:)`, ids = the `ForEach` row ids, VoiceOver scrolls to rows not drawn
  yet). Offered when any client in the whole list qualifies, not the searched list: switching the modifier on or off
  re-creates the `List` (search focus, scroll position).
- **Client record: "History"** (`ClientHistoryRotorEntries`): the last visit, then every other line newest first
  (visits, pending records, cancelled and missed bookings, reaction notes), past the photos and check-in cards. The
  last-visit card has `.id(ClientTimelineEntry.visit(last).id)`; the lazy rows are found by their ForEach ids.
  `ClientTimeline.linesAfterLastVisit` is now the one owner of "every line but the last visit".
- **Titles reuse existing keys** (no new strings): `clientKnowledge.section.allergies` ("Allergies"),
  `clients.badge.cancelsOften` ("Cancels often"), `clientRecord.section.history` ("History").
- **Decision**: no "Flagged" rotor mixing her tags with allergies; tags are labels, not flags, and the two rotors say
  what each stop is. Revert = the two `lazyRotor` calls in `ClientsView.withRotors`.
- V-01..V-04 stay in `AccessibilityFindings.known`: the spoken lines now cover the rows and cards listed, but the
  titles that use the client term, the knowledge sheet, More (V-03) and the recovery key (V-04) were not checked by an
  audit run (the slice may not run the audits). The coordinator's audit run shows which entries can go.

## Keys for the copywriter

- Added: `rotor.visits` ("Appointments"), `rotor.freeTimes` ("Free times"), `rotor.needsAnswer` ("Needs your answer"),
  `calendar.week.freeHours` (plural, "%lld free hour(s)"; VoiceOver only). Batch `Config/Locale/strings/w5-axv.json`,
  12 hand-written localizations (fr "Attend votre réponse": vous; ar plural as "الساعات المتاحة: %lld" like the
  appointment count).
- Changed, removed: none.

## Test runs

- `scripts/test.sh fast` (at 0791f963): 3405 passed, 0 failed (test-Fast-20261127-024756).
- `scripts/test.sh only` AccessibilityAuditRulesTests, CalendarUITests, HomeUITests, InboxUITests (at 0791f963): the
  runner did not start ("Timed out waiting for AX loaded notification", environment); not rerun with Inbox.
- `scripts/test.sh fast` after the AX-F2 merge and the Clients rotors (c51d07e6 and its test fix): 3412 passed, 0 failed
  (test-Fast-20261127-041737).
- `scripts/test.sh only` AccessibilityAuditRulesTests, CalendarUITests, HomeUITests, ClientsUITests (same head):
  44 passed, 0 failed (test-Full-20261127-043447).
- `scripts/test.sh fast` after merging flow-completeness again (TS-06, T7b, AX-M; f1ca1492): 3433 passed, 0 failed
  (test-Fast-20261127-044922).

## Left

- V-01..V-04 entries: delete after the coordinator's audit run shows them gone (or adopt the rest: client-term titles,
  knowledge sheet, Language and region, Plan, Privacy, the recovery key's masked word).
- Device pass (H23 "rotor" step): XCUITest cannot turn the rotor; the owner checks the rotors on the iPhone (Home,
  Calendar day and week, Alerts, Clients, a client's History), especially that the lazy ones scroll to rows off screen.
