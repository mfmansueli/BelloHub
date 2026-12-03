# Client record: cover and four lighter tabs (D161)

Source of truth for the look: `design/prototype/ficha-2026-12/index.html` (dark; two light drawings in part 7). Words there are drafts: the app's keys stay, new ones go to the copywriter.
Builds on D158 (one color per area), D159 (initials gradient), D160 (lists). Start after `flow/colors` is merged.

## What to build

| # | Part | Detail |
|---|---|---|
| C1 | Cover | Replaces `ClientProfileHero` on this screen. Photo full width to the top edge (behind the native bar), dark fade to the background; name in the display font, one line under it; light mode keeps the dark fade inside a cover with rounded bottom corners. Photo tap keeps the photo menu (`EditablePhotoAvatar` behavior). |
| C2 | No photo | Drifting mist (client's D159 pair plus brand colors) with her initials. Reuse `GlowBackdrop`/`AmbientClock`; still with Reduce Motion, Low Power and static rendering; no mist while the app is inactive. |
| C3 | Line under the name | Today: time and service. Booked: next day, time and state. Otherwise last time, and the suggested return on its own line. Never seen: first time with you. |
| C4 | Four actions | Book, Register (clipboard and pen icon, new `Icon`), Message, Call. Order fixed. Orange = `ClientRecordNextStep.primary`. Message with a booking ahead opens the message about it. No phone: Message and Call are not shown (owner's approved drawing); VoiceOver hint keeps the number. Accessibility sizes: icon beside word, one per line. |
| C5 | Notices | At most two: allergy and sensitivities (red line, opens About) and news (amber line, opens it or History with the new first). `BeforeVisitCard` on this screen goes; the other screens keep it. |
| C6 | Chips | Tags, no-shows, cancels often, booking paused, archived: under the line, same destinations. |
| C7 | Form link | Leaves the cover. Shows in History and at the top of Documents ("waiting for an answer"). |
| C8 | Scroll | The cover shrinks to the native bar: small photo, name, Register button, menu. Native large-to-small behavior where possible; tabs pin under the bar as today. |
| C9 | Menu | Edit, new plan, send form, send booking link, reaction, export stay. |
| C10 | Count | "Visits: 0" beside a last time is wrong: the number counts registered visits too (one rule, one owner, tested), in Habits. |
| H1 | History | Timeline: day and month at the start, colored dot by area, title = service or form, one detail line. Month headers. One Filter menu (native) with the four kinds; its label names the chosen one. |
| H2 | History rows | Every `RecordTimelineItem` case drawn in part 3 of the canvas, plus `VisitSummary` without a day (hollow dot). Same destinations, chips, rotor and identifiers. |
| H3 | Next booking | First line of the timeline; leaves About. |
| P1 | Photos | Latest before and after first, then Compare (opens with first and last, can change) and Create post. One Compare. Visits as titles with a grid; sessions row kept; unlinked photos with Organize. One Filter menu. |
| P2 | Photos states | One photo, choosing two, loading, could not open, none of the kind. Privacy note here; the counts per visibility too. |
| A1 | About | Only filled fields; one Add at the end of the header opens the list of empty ones plus New field. Allergies red, lists as chips, turned-off field chip, highlighted field, sources. |
| A2 | About rest | Plans with a progress bar, past plans folded, contact and details with Edit, habits folded in one row. |
| D1 | Documents | One list: waiting for an answer, to see, kept. One Add with three choices. Health review line. Export at the end. Nothing lost: check each row of `ClientDocumentsSection`. |
| E1 | Empty states | `EmptyState` brand art gets the slow drift (`MotionPolicy`), everywhere at once; the record's four empty tabs sit on the mist. |
| S1 | States | Loading skeleton of the new shape, error, missing, call failed, toasts. |

## Rules

- Native segmented control, menus, bars and sheets. One shared component per pattern (timeline row, Add in the header, Filter menu): other screens reuse them later.
- Every old identifier stays when the element stays; list the ones that change and fix the UI tests in the same change.
- Contrast measured on the worst point of the photo (fade test with a white and a black photo) and of the mist, light and dark, with Increase Contrast.
- 14 localizations, right to left, Dynamic Type to AX5, snapshots for each new row and the cover.
- Split before ~400 lines; new files in `Screens/Clients/Profile/Cover/`, `History/`, `Photos/`, `Info/`, `Documents/`.
- DESIGN.md in the same change. Strings list: `docs/plans/client-record-cover-strings.md`.

## Not in this change

Other people headers (booking detail, home): only if the owner asks.
- In the same change: docs/09-MOTION.md and the rows of docs/flows that describe these screens. Registering is `Icon.register` (clipboard and pen) everywhere (D167).
- The line "Last time" of the cover opens the last visit, or registers it when it was not written (as today).
- Write `client-record-cover-map.md` with every control and where it went. Attach the list of each board and the screen that builds it.
- UI suites of the round: ClientsUITests, ClientAboutUITests, ClientRecordUITests, SegmentedChoiceUITests, ClientArchiveToastUITests, ClientDataDeletionUITests, TreatmentPlanUITests.
