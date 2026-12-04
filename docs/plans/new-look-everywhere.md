# The new look in the rest of the app (D166, D167)

Rules: `design-language.md`. Starts after D161 to D163 are merged (the shared pieces live there). Source: the audit of 2026-12-03. Each part is one builder, one branch, tests and DESIGN.md in the same change.

## Part 1: one thing, one icon, one owner (small, first)

**Built and merged** (7c7f5ccf): N1 to N8 in 952b54fd, N10 in c424fc2f, N11 in 36d33ce6, N9 in the copy passes (e3f5b25f, 513e658f).

| # | Where | Fix |
|---|---|---|
| N1 | AppointmentAction+Display.swift:53 (register, continue), RecordPendingAlertCards.swift:30, AppointmentBeforeVisitSection.swift:36, and every other place that registers a visit | `Icon.register`; the pencil only edits; rule in check-ui-patterns |
| N2 | WeekGlanceContent.swift:137 | Waiting list = clock |
| N3 | IntegrationsContentView.swift:110 | Import = download |
| N4 | VisitPlanRow.swift:16, SessionPlanCard.swift:19, ClientRecordActionsMenu.swift:26 | Treatment plan = layers |
| N5 | BookingRulesSection.swift:162 | No-show never uses the shield |
| N6 | AvatarPhotoMenuItems.swift:24, MainView.swift:71, VisitBlock.swift:74, CalendarContentView.swift:181 | Symbols through `Icon` |
| N7 | HelpView.swift:63, NewAppointmentContent.swift:134, RescheduleContent.swift:203, WeekGlanceContent.swift:127 | Motion through `MotionPolicy` |
| N8 | RequestSummaryCard.swift:22 | Avatar by the client's id when there is one |
| N9 | Words for one action (register, continue, fill in, write that day's notes; record pending, to follow up) | One name each: copywriter |
| N10 | About 50 text keys with no use (aiSettings.*, treatmentFlow.saved.*, treatmentFlow.closing.*, account.save, languageRegion.save, clientRecord.menu.sendHealthForm) | Check (push.* may be the server's), then remove |
| N11 | web/src/styles/components.css:105-108 | Dead styles out |

## Part 2: options as a list, one filter, one Add

**Built and merged** (7c7f5ccf): L1 and L2 in e98bb9d2, L3 in 7afa087a.

| # | Where | Fix |
|---|---|---|
| L1 | IncidentContentView.swift:106 and :128, RecordCorrectionSheet.swift:73, ClientKnowledgeView.swift:154, ChangeConfirmSheet.swift:98, FieldKindChoice.swift:33, FormQuestionEditorSheet.swift:98 | List with a check (D163 replaces the five chips of D144-22) |
| L2 | ClientFilterChips.swift:19, FollowUpsContentView.swift:135 | `FilterMenu` |
| L3 | Big Add rows: Services, Products, Tags, Availability, Credentials, Quick replies, Saved answers, What to record | Add in the header |

## Part 3: area by area

Calendar and booking detail (the visit of D161's shape: cover line, round actions, timeline of the day), Alerts (one list by category), Clients list, More and settings, Plan and paywall (the page on `MistBackdrop`; the approved dark card of `PlanHero` stays), onboarding and sign-in (`GlowBackdrop` goes), empty states (drift, E1).

## Part 4: booking site

**Built and merged** (6a8563dd): 36d33ce6, 797efc07. Not deployed.

| Rule | On the site |
|---|---|
| Options as a list with a check (D163) | Yes: QuestionCard.tsx:64 and :74 |
| Initials gradient (D159) | Yes, where a client or a professional has no photo |
| One color per area (D158) | No: the client sees one area only |
| Lists (D160) | Yes: same air and separators |
| Mist (D164) | Yes, still or very slow, on the first page and on the done page; measured |
| Deploy | Not now: waits for the owner |

Built on `flow/site` (with N11); the result is in DESIGN.md, "Client web app".

## Words

One copywriter pass, then one translator pass, over all the lists together, before the long tests: w8/left-app-strings.md, w8/left-web-strings.md, phone/app-strings.md, phone/web-strings.md, client-record-cover-strings.md, home-card-strings.md, register-forms-strings.md.

## Documents

docs/09-MOTION.md (mist, empty states, launch), docs/flows (clients, home, register, forms), design/prototype/README.md, D-rows replaced by D161 to D163 marked (D145-24, D144-15, D144-22, D128, D123, D145-22): done in ef59f48b.
