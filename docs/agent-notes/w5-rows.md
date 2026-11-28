# w5-rows (ROW-1): one row text layout

Branch `flow/w5-rows`, from `layout-tweaks`. Decision D110; DESIGN.md "Row text layout".

## The owner's report

"Primeira visita" beside a long client name broke one syllable per line. The same thing happened wherever a word
shared a row with a title, and wherever a label and its value split the width ("Região do negócio" beside "Itália",
"Fuso horário do negócio" beside its zone).

## The rule

1. The end of a row holds only short fixed items: a time, a count, a price in digits, an icon, the chevron, a toggle,
   a check.
2. Every word (chips, tags, badges, status words, small actions) goes on its own line under the title, in a wrapping
   `FlowLayout`, left-aligned.
3. A label and a value share a line only while both fit whole on one line; otherwise the value goes under the label.
   The texts decide, never the text size (the old "stack at AX sizes" switches are gone).
4. Never squeezed, truncated or broken letter by letter; titles wrap between words; rows grow (`minHeight`).
5. Groups of buttons or tiles sit side by side only while every label fits its share (`FittingRow`, `FittingGrid`).

## Components

- `DesignSystem/Components/ListRowContent.swift`: leading picture, title, detail lines, badges under them, trailing
  `Accessory` (`.figure`, `.count`, `.icon`, `.chevron`, `.check`; no case for a word). At AX sizes figures and
  counts move under the title.
- `DesignSystem/Components/LabelValueLayout.swift`: the label + value rule (`fitsSideBySide` is pure and tested);
  `labelColumn` for form rows.
- `MenuRow`, `LabeledFieldRow`, `SectionHeader` (now with `actionIdentifier`) are built on `LabelValueLayout`.
- `FittingRow` with `fillsWidth` offers its children the row's height (tiles stay equal).

## Right to left (a real bug found on the way)

SwiftUI mirrors a custom `Layout`'s x positions in right-to-left by itself. `FlowLayout`, `FittingRow` and
`FittingGrid` also flipped by hand, so they mirrored twice: Arabic chips and buttons started on the left. The manual
flips are gone; the RTL tests in `FittingLayoutTests`, `ListRowContentTests` and `LabelValueLayoutTests` failed
before the fix (41 pt and 5 pt off) and pass after. `HomeCountRow`'s chevron also set
`flipsForRightToLeftLayoutDirection` on `chevron.forward` (already mirrored); it now uses the shared chevron.

## Screens changed

- Rows on `ListRowContent`: ClientRow, HomeVisitRow, HomeCountRow, MoreRow, ActionRow, PatchTestRow,
  ConsentRecordRow, client documents rows, incident detail header, AI settings (device and language rows), no-show
  policy and history, week glance days, visit links, welcome preview, session plan steps, record history header,
  block-time done, running late, organize photos, catalog rows.
- Actions moved under the text: running late (Tell, Reschedule), closing hours review (Move), waitlist (Offer, Send,
  Choose time), booking timeline (Fill in), block-time done, organize photos (Place).
- Label + value on `LabelValueLayout`: visit detail header, visit timeline card, incident row, Home "rest of today"
  header and next-up header, consents and patch test headers, session plan header, language and region sets, photo
  viewer header, personalization archived rows, recovery key header, birthday label, compare bar, client info rows
  and headers, habits, health answers, import summary and header, service row price, booking settings return date,
  booking confirmation add-ons, new appointment duration, visit form service, record template count, autosave retry,
  booking activity header (SectionHeader).
- Every label + `Picker(.menu)` now a `MenuRow` (11 files): Personalization, ClientRecordSectionPicker (AX sizes),
  PhotoViewerContentView, RecordPhotosSection, PhotoDetailSheet, NewAppointmentPlanSection, VisitPlanCard,
  LanguageRegionContentView (client term), TimeZoneSection (flow/w5-pick's file as is), ServiceTimingSection,
  FieldEditorSheet. `LabeledFieldRow` and the onboarding price row share the 96 pt label column.
- Tiles: Ready step, week glance, catalog on `FittingRow(fillsWidth:)`. A third of the width leaves about 75 pt and
  "Appointments" (85 pt at 13 pt) broke inside the word in English too.
- Birthday: day, month and year side by side only while the month name fits whole.
- Reminder row's two links on `FittingRow`; booking confirmation's two send buttons on `FittingRow(fillsWidth:)`.

No text changed, so `Config/Locale/strings/w5-rows.json` was not needed.

## Build checks

`scripts/check-ui-patterns.py` rule 4 fails on `.pickerStyle(.menu)` outside `MenuRow`; rule 5 fails on an `HStack` with
text, a `Spacer`, then a word (`Text`, a chip, a link or chip button) outside `ListRowContent` and `LabelValueLayout`.
Proven with a probe file (`Screens/Home/ROW1Probe.swift`: both rules reported it, exit 1), then deleted; the tree is
clean (exit 0).

## Tests

- `BelloHubTests/DesignSystem/ListRowContentTests.swift`: a long German badge ("Sprache nicht unterstützt") beside
  "Maria Aparecida dos Santos Oliveira Ferreira" at 375 pt sits under the title on one line; the title wraps between
  words; AX3 and AX5; Arabic.
- `BelloHubTests/DesignSystem/LabelValueLayoutTests.swift`: the pure rule; "Time zone"/"CET" side by side; "Região do
  negócio"/"Itália" on one line; "Fuso horário do negócio" stacked whole; Arabic; the label column.
- `FittingLayoutTests`: right-to-left for `FittingRow` and `FlowLayout`.
- `BelloHubUITests/RowLayoutAuditUITests.swift` (Audit plan): pt-BR and de sweep of Home, week glance, Clients,
  a client, Services, Personalization, Record fields, Language and region; pt-BR at AX3; clipped-text audit and PNGs.

## For flow/w5-pick (not touched here)

- Language and region, default size: the `ChoiceLink` rows split the width in two and wrap the title beside a short
  value ("Região do / negócio" beside "Brasil", "Region des / Geschäfts" beside "Brasilien"; screenshots below).
  flow/w5-pick's 6a6017c2 (not in layout-tweaks yet) fixes it with its own `ViewThatFits` plus an accessibility-size
  switch in `ChoiceRow`: the same rule as `LabelValueLayout`, written a second time. Once PICK-1 is in
  layout-tweaks, ChoiceRow, ChoiceLink and `SegmentedChoiceRow` should move to `LabelValueLayout` so the rule has one
  owner (planned here: merge, then convert ChoiceRow, ReviewCard, VisitDetailsCard, EditAppointment and the
  NewAppointmentServiceCard rows). Both branches moved the time-zone row to `MenuRow`: expect a small conflict in
  TimeZoneSection.
- layout-tweaks already holds part of PICK-1 (merge b90435ca) whose strings are still only in flow/w5-pick's
  `w5-pick.json`: `scripts/test.sh fast` stops at check-strings on layout-tweaks and on this branch (12 keys such as
  `home.seeAll`, `newAppointment.recent.title`, plus the inline title `home.today.title` for NavigationTitleFitTests).
  New appointment in pt-BR shows the raw key "newAppointment.recent.title" and the English "Choose" until they land.
- Segmented controls with long words (choice controls): OptionAddSheet, RecordPhotosSection mode, PhotoCompareSheet,
  ExportRecord, BlockTime, Calendar Day/Week.

## Verified (2026-11-28)

Simulator runs through `scripts/test.sh` (a 402 pt wide iPhone; the unit tests measure at 375 pt), screenshots saved
by the UI tests (`ROW_SHOTS_DIR`, `SCREENSHOT_DIR`).

| Item | How | Result |
|---|---|---|
| Owner's report: "First visit" beside a client name | Clients in pt-BR ("Primeira visita") and de ("Neu"), RowLayoutAuditUITests + LocalizationScreenshotUITests screenshots; ListRowContentTests with "Sprache nicht unterstützt" beside a 44-letter name at 375 pt, AX3, AX5, Arabic | Pass: the badge sits under the name, whole, left-aligned |
| Clients at AX3 | RowLayoutAuditUITests.testRowsKeepWordsWholeAtAX3, pt-BR | Pass: names and details wrap between words, no clipped text |
| Language and region: time zone row | pt-BR, de and pt-BR AX3 screenshots | Pass: "Fuso horário do negócio" / "Zeitzone des Geschäfts" whole, the zone under it; at AX3 the title's second line starts at the edge (it was indented before f119cd69) |
| Language and region: client term menu, region sets ("Nachrichten / WhatsApp", "Datenschutzgesetz / LGPD"), currency | de screenshots | Pass: side by side on one line, both whole |
| Language and region: region and language rows (`ChoiceLink`, flow/w5-pick) | pt-BR and de screenshots | Not fixed here: the title wraps beside a short value (see "For flow/w5-pick") |
| "Região do negócio" beside "Itália" on one line; "Fuso horário do negócio" stacked | LabelValueLayoutTests | Pass |
| Services (badges, price, "Leistung hinzufügen") | de and pt-BR screenshots, clipped-text audit | Pass after f119cd69 (the audit flagged the add row's label; it now wraps instead of truncating) |
| Record fields (toggles, "8 von 8 an" header) | de and pt-BR screenshots | Pass |
| Personalization list menu | pt-BR and de screenshots | Pass: "Lista / Técnicas" side by side |
| Week glance tiles and day rows | pt-BR and de screenshots | Pass: a pair of tiles stacks when a label would not fit half the width ("Restliche Termine heute") |
| Home: next-up header, rest of today, booking page card | pt-BR and de screenshots | Pass |
| More rows | de screenshot | Pass |
| New appointment (duration, menus) | pt-BR and de screenshots | Pass for the rows; the raw key and English "Choose" are flow/w5-pick's strings |
| Client profile (habits, info rows) | pt-BR and de screenshots | Pass |
| Recovery key header, cancellation policy menu row | de screenshots | Pass: "Deine 12 Wörter / Mit Face ID anzeigen" and "Wie oft pro Termin / 2 Mal" each on one line |
| Arabic mirroring | LocalizationScreenshotUITests (ar client profile); RTL tests in FittingLayoutTests, ListRowContentTests, LabelValueLayoutTests | Pass: chips and buttons start at the right (the double flip is gone) |
| check-ui-patterns rules 4 and 5 | probe file reported by both rules (exit 1), deleted, tree clean (exit 0) | Pass |
| Unit tests | `scripts/test.sh only BelloHubTests` (fast stops at the inherited check-strings failure above) | Pass: 3570 of 3570 |
| Zero warnings | build output of the test runs | Pass: no warning in the logs |

Not verified: tr, id and hi on the simulator (unit tests cover de, pt-BR and ar only); AX5 on the simulator (unit
tests only); dark mode (no colour changed); these converted screens were built and unit-tested but not opened:
running late, closing hours review, waitlist, booking timeline, block-time done, organize photos, incident rows,
health answers, import summary, booking settings, booking confirmation, photo viewer and compare bar, visit timeline,
consents, patch tests, session plan, AI settings, no-show history, documents, birthday field.

## Exception

The calendar timeline's visit blocks keep one line: their height is the visit's length. At AX sizes the day is a
list that shows every word.
