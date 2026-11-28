# w5-seg (SEG-1): segmented controls keep every word whole; time zones in her language; Indonesian swipe

Branch `flow/w5-seg`, cut from layout-tweaks a8d91805. Nothing pushed or deployed. Decision row: D113.

## The owner's rule (2026-11-28)

"No word may be cut, squeezed or broken anywhere, in any language; every fix covers the whole app through one shared
component; nothing counts as done until exercised in the simulator."

## 1. Segmented choices

- **Finding.** iOS 26's `UISegmentedControl` draws its words in 13 pt San Francisco (medium when chosen) at every text
  size, in UIKit and SwiftUI alike, and cuts a word ("Wochen…", "Seman…") once it comes within about 3.7 pt of its
  segment's edge. The old `SegmentedChoiceRow` switched to a menu only at the accessibility sizes, so the default size
  cut German, Turkish, Indonesian, Hindi and Portuguese words.
- **Rule.** `SegmentedChoiceRow` is `ViewThatFits(in: .horizontal) { segments; menu row }`. The segments sit in
  `SegmentFitLayout` (new, `DesignSystem/Components/`), which measures a hidden copy of each word in
  `Typography.systemSegmentLabel` (the control's own font) and reports segment count × (widest word + 2 × 6 pt) as
  its ideal width. At the accessibility sizes it is always the menu row. The menu form is the shared `MenuRow`, with
  the same binding and identifier; its container is `<identifier>.menu`, so UI tests and VoiceOver find both forms.
- **The 6 pt.** Apple's own fitted width keeps 9 pt, but at 9 pt the four English record sections became a menu on a
  375 pt iPhone ("Documents" needs 356 pt). At 6 pt the real control shows every word whole, Bold Text included, in
  all fourteen localizations at 335 and 303 pt (`SegmentedChoiceRowTests.everyChoiceKeepsItsWordsWhole`).
- **Options.** `titleStyle` (`.label`, `.rowTitle`, `.menuOnly`, `.header`) and `placement` (`.page`, `.listRow`,
  `.inset`) cover every caller's chrome, so no screen builds its own fallback.
- **Every segmented choice now goes through it:** Calendar Day / Week (`CalendarHeader`), record sections
  (`ClientRecordSectionPicker`), week start and clock (`WeekClockCard`, now two rows), no-show period
  (`NoShowPolicyView`), photo compare mode (`RecordPhotosSection`, `PhotoCompareSheet`; `BeforeAfterCompareView.Mode`
  gained a title), export audience (`ExportRecordContentView`), Add option scope (`OptionAddSheet`), Block time scope
  (`BlockTimeContent`), patch hours and result (`PatchTestSheet`), incident severity (`IncidentContentView`).
- **Guard.** `scripts/check-ui-patterns.py` rule 6: `.pickerStyle(.segmented)` (or `SegmentedPickerStyle()`) only in
  `Screens/Shared/Choice/SegmentedChoiceRow.swift`. A probe file got 2 errors (exit 1). After the probe was deleted,
  the tree passes (exit 0).
- **What it gives on a 375 pt iPhone** (335 pt on the page, 303 pt in a card row). These widths come from a probe test
  that was deleted afterwards.

  | Choice | Width it needs |
  |---|---|
  | Day / Week | 88–150 pt: segments in every language |
  | Week start | at most 297 pt (pt "segunda-feira"): segments everywhere |
  | Clock | at most 168 pt: segments everywhere |
  | Record sections | menu row in pt-BR, pt-PT and es at 364 pt, and in de at 336 pt; en 332, fr 332, it 320 |
  | Export audience | menu row in de (448), it (356) and fr (348) |
  | Patch result | menu row in it (369), de (345), fr (339) and id (339) |
  | Add option scope | menu row in tr (376) |

- **UI test support.** `XCUIApplication+SegmentedChoice` adds `segmentedChoiceForm` and `chooseSegment`, which tap a
  segment or open the menu row and choose. These suites use it: CalendarUITests, MotionUITests,
  CommonTasksAccessibilityUITests, CalendarAuditUITests, AccessibilityAuditUITests, RecordUITests and
  `showRecordSection`.
- **Not touched.** The web booking page's `Segmented` (`web/src/styles/components.css`) wraps its segments onto a
  second row with `overflow-wrap: anywhere`. It is out of this app-only scope and worth a look in a web round.

## 2. Time zones in her language

- **Finding.** `TimeZoneLabel` showed the English city everywhere ("Sao Paulo", "Rome").
- **Now** (`Screens/LanguageRegion/Support/TimeZoneLabel.swift`):
  - The label is the CLDR generic name in her language (`TimeZone.localizedName(for: .generic, locale:)`), with the
    first letter capitalized for her locale.
  - The CLDR exemplar city in her language follows " · " only when another offered zone has the same name, for example
    "Hora da Europa Ocidental · Lisboa" beside "· Madeira".
  - The city comes from public API (`Date.FormatStyle.timeZone(.exemplarLocation)`), so no city table is kept.
- **CLDR's ungrammatical fallbacks.** The bellohub-translator found that CLDR builds the names of London, Dublin,
  Istanbul and Rio Branco from the country or city, which reads badly in pt, es, fr, it and de ("Horário Reino
  Unido", "Heure : Royaume-Uni", "Ora Turchia", "Vereinigtes Königreich (Ortszeit)").
  - They now come from the catalog: `timeZone.name.unitedKingdom`, `.ireland`, `.turkey` and `.acre`.
  - The new batch `Config/Locale/strings/w5-seg.json` holds them. The bellohub-copywriter wrote it and the
    bellohub-translator did the native pass.
- **Tests.** `TimeZoneLabelTests` checks, for every localization and every offered zone (each region preset plus
  Rome):
  - every label is distinct and follows the rule;
  - there is no "_" and the first letter is a capital;
  - the catalog names are used.

## 3. Indonesian swipe

- recordTemplate.answers.footer now reads "Gesek untuk menghapus…".
- The id accessibility statement now reads "dengan menggesek item".
- The translator recorded the term (swipe = gesek) in docs/07-LOCALIZATION.md §4.5.
- No other "geser" meaning swipe remained. "Geser" for moving or dragging stays as it is.

## 4. Copy

The bellohub-copywriter reviewed the picker titles that now show as the menu row's title, and the
bellohub-translator did the native pass (no change). English is unchanged.

- **Rule.** A title never repeats its value's word, reads before every value, and never ends on a dangling
  preposition. It is recorded in docs/07 §4.
- **Changes:**
  - pt "Manter", es "Conservar", tr "Sakla" and ar "الاحتفاظ" for Keep it
  - id "Untuk dipakai lagi"
  - pt "Início da semana"
  - tr "Saat biçimi", id "Format waktu" and ar "نظام الساعة"
  - ar "المستلم"
  - pt-PT "Visualização"

## 5. Commits

| Commit | What |
|---|---|
| aee708a8 | Segmented rule and converted controls |
| 01a8bf51 | Time zone labels |
| f29410f4 | id fix |
| 8de249b5 | Copy and zone names |
| 886532e3 | 6 pt inset, Bold Text checks and docs: DESIGN.md (Row text layout rule 7, choice pattern, components), D113, docs/flows/choices-map.md. MotionUITests now taps a strip day other than the selected one: on a Saturday the strip's last day is today, and the tap changed nothing |

## Verified (2026-11-28)

Runs went through `scripts/test.sh` on an iPhone 17 simulator (402 pt); the unit tests measure at 375 pt. The
screenshots are kept in `build/shots/seg-1/`, exported from `build/results/test-Full-20261128-150301.xcresult`.

| Item | How | Result |
|---|---|---|
| Long German labels at 375 pt give the menu, short ones keep the segments | SegmentedChoiceRowTests: germanAt375, renderedForms (real UISegmentedControl present or absent), designExamples | Pass |
| Where segments show, no word is cut, in every language, Bold Text too | SegmentedChoiceRowTests.everyChoiceKeepsItsWordsWhole, 12 choices × 14 localizations × 335/303 pt × regular/bold, on the real control's labels | Pass |
| The control's font does not scale | SegmentedChoiceRowTests.controlFontIsFixed (Large and XXXL: 13 pt) | Pass |
| Calendar Day / Week, record sections, week start and clock in de and pt-BR | SegmentedChoiceUITests.testSegmentedChoicesKeepEveryWordWholeInGermanAndPortuguese (Vision reads each control: no "…", every word present) | Pass: Day/Week, week start and clock as segments in both; sections as segments in de and as the menu row in pt-BR |
| Time zone in pt-BR, it and de | SegmentedChoiceUITests.testTheBusinessTimeZoneReadsInHerLanguage: Brazil row and options, then Italy | Pass: "Horário Padrão de Brasília", "Ora standard di Brasilia", "Brasília-Normalzeit"; Italy "Horário da Europa Central", "Ora dell’Europa centrale", "Mitteleuropäische Zeit"; no "Sao Paulo", "Rome" or "_" |
| Time zone labels per language | TimeZoneLabelTests, LanguageRegionTimeZoneTests | Pass |
| Converted controls still work in their flows | MotionUITests (Reduce Motion calendar), CalendarUITests week test, RecordUITests export, ClientsUITests allergy (record sections) | Pass, 6 of 6 UI tests |
| check-ui-patterns rule 6 | Probe file: exit 1 with 2 errors. Probe deleted: exit 0 | Pass |
| Strings | scripts/check-strings.sh, with and without --final (3320 keys) | Pass |
| Zero warnings | scripts/build.sh after the last change | Pass: BUILD SUCCEEDED, no warning |
| Unit tests and gates | scripts/test.sh fast at the end (strings, legal, catalogs gates first) | Pass: 3677 of 3677 |
| Language and region rows with the shorter zone names | LanguageRegionRowsUITests (Vision reads title and zone, pt-BR, Brazil and Italy) | Pass |

Screenshots (absolute paths):
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-clock-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-week-start-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-record-sections-photos-menu.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-record-sections-menu.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-calendar-week-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-calendar-day-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-clock-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-week-start-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-record-sections-photos-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-record-sections-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-calendar-week-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-calendar-day-segments.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-timeZone-italy.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-timeZone-brazil-options.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-de-timeZone-brazil.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-it-timeZone-italy.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-it-timeZone-brazil-options.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-it-timeZone-brazil.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-timeZone-italy.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-timeZone-brazil-options.png
- /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w5-seg/build/shots/seg-1/seg-pt-BR-timeZone-brazil.png

Not verified on the simulator:
- tr, id, hi and ar for the segmented choices; the unit tests cover them on the real control.
- The export, patch-test, incident, no-show, compare, Add option and Block time controls on screen; the unit tests
  cover their words in every language.
- The four catalog zone names on screen; they are unit-tested.
