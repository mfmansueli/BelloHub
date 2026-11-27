# Accessibility parity with Cue Studio (plan for wave 5)

Comparison of 2026-11-26 (read-only, code and tests of both repos, not only docs). Cue Studio is dark-only and caps
Dynamic Type at AX3; Bello Hub is light and dark and grows to AX5. Owner's ask: follow the same standard as Cue Studio
before launch. The toast system (docs/plans/toasts.md) is planned with it, so screens are touched once.

## Where Bello Hub already matches or is ahead (keep)

- Contrast rule (CLAUDE.md §5) and tests that measure every text and control pair: 33 text and 13 control pairs in
  light, dark and both with Increase Contrast (`BelloHubTests/DesignSystem/PaletteContrastTests.swift`, hero, backdrop,
  brand and 9 screen contrast tests); Cue Studio measures more pairs but in two looks only.
- Increase Contrast tokens (`Color(light:dark:lightIncreased:darkIncreased:)`) and UI audits that run with it on
  (`-uiIncreaseContrast`).
- AX5 everywhere (only `InsightTile`, the logo and avatar initials capped); 17 per-feature audits at default and AX5 in
  en, pt-BR, de, ar, hi; `LocalizationScreenshotUITests` in 14 localizations; RTL checks.
- One central `MotionPolicy` for Reduce Motion (and Low Power Mode), with tests.
- Web booking page: axe on every page and sheet (en, ar, dark, high contrast), `web/scripts/check-contrast.ts` from the
  iOS tokens, Lighthouse accessibility ≥ 0.95, RTL, 44 px targets.

## What to do, most valuable for users first

| # | Item | Size | Where |
|---|---|---|---|
| 1 | Tell VoiceOver what happened and move focus: announcements (saves, errors, accept / decline, publish, link copied, sync and offline banners) through the toast system, and `@AccessibilityFocusState` on the first field in error and when a sheet opens. Bello Hub has 1 announcement and 0 focus moves (Cue Studio: 52 and 7 files). | M | `Screens/Shared/Sync/SyncNoticeBanner.swift`, `DesignSystem/Components/OfflineBanner.swift`, `Screens/Clients/Form/ClientEditView.swift`, `Screens/SignIn/SignInView.swift`, Inbox request and waitlist screens, booking setup publish |
| 2 | Full Xcode audit on every audited screen: the 17 `BelloHubUITests/*AuditUITests.swift` run only `.textClipped` and `.sufficientElementDescription`; run `.all.subtracting(.contrast)` (element detection, trait, hit region too), fix what it finds, and add Cue Studio's `assertReach` (a text button answers in 44 pt, which the Simulator audit misses). | S to write, M to fix | `BelloHubUITests/*AuditUITests.swift` |
| 3 | Differentiate Without Color: today docs only (docs/08 line 106, DESIGN.md). Add `-uiDifferentiateWithoutColor`, read `accessibilityDifferentiateWithoutColor` where color carries state (`StatusPalette` / `StatusChip`, selected chips, days and slots `selectionFill`, `TagColor`, the amber badge in `Screens/Calendar/Day/VisitBlock.swift`), port `ColorCuesUITests` (optionally `tools/contrast/color_cues.py`). | M | `SupportFiles/LaunchOptions.swift`, `View+UITesting.swift`, DesignSystem status and chip components |
| 4 | Voice Control names: `accessibilityInputLabels` where the spoken name differs from the screen (icon buttons, "+" rows, avatars, chips with counts). Bello Hub 0, Cue Studio 18 files. | S-M | Screens with icon-only buttons |
| 5 | Icons that grow with the text, enforced: 86 fixed `.system(size:)` in 73 files (e.g. `CalendarHeader.swift`, `AlertCard.swift`, `VisitBlock.swift`) to `@ScaledMetric` or a token; a `loose_font_size`-style custom rule in `.swiftlint.yml` like Cue Studio's. | M (rule alone S) | `BelloHub/Screens`, `.swiftlint.yml` |
| 6 | Custom actions and values: VoiceOver actions for what only a gesture or menu reaches (calendar blocks, slot grids, swipe rows on Clients) and accessibility values for counters and progress (3 named actions and 9 values today). | S | Calendar, Clients rows, plan progress |
| 7 | Large Content Viewer for `DesignSystem/Components/InsightTile.swift` and any bar capped below AX5. | S | DesignSystem |
| 8 | App Store Accessibility Nutrition Labels: decide which to declare (VoiceOver, Larger Text, Dark Interface, Sufficient Contrast, Reduced Motion, Differentiate Without Color once item 3 is done), each linked to the test that backs it, in `docs/store/README.md` and DESIGN.md "Accessibility". Declaring them in App Store Connect is the owner's step. | S | docs |
| 9 | Deeper large-text checks: port Cue Studio's `LargerTextUITests` checks (main action reachable after scrolling, text really grows) and run once on an iPhone SE size. | M | `BelloHubUITests` |
| 10 | Screenshot-based contrast for the few busy surfaces (hero glow, camera reference overlay), porting `tools/contrast/audit.py`. | S-M, lower value | tools |
| 11 | Match docs to code: D34 (docs/02), docs/08:135 and docs/13:29 promise Bold Text and Smart Invert; implement (`accessibilityIgnoresInvertColors()` on client photos: `RecordPhotoImage`, `RecordThumbnail`, `ZoomablePhoto`, `BeforeAfterCompareView`, camera preview) or remove the promise. Beyond Cue Studio's level. | S | docs and photo views |

The manual VoiceOver pass on a real iPhone (docs/14-HUMAN-TASKS.md) stays an owner task in both apps.

The level above parity (rotors, Voice Control in every language, reorder without dragging, Bold Text, the web and
e-mails beyond AA, the statement page and the Nutrition Labels) is planned in
[accessibility-excellence.md](accessibility-excellence.md).
