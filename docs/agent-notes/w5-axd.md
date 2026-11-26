# w5-axd: accessibility slice D, DesignSystem settings (wave 5, R2)

Branch `flow/w5-axd` from `flow-completeness` (8d6efa86). Worktree `.claude/worktrees/w5-axd`. Plan: docs/plans/wave-5.md
row AX-D; docs/plans/accessibility-excellence.md §2.2, §2.3, §5 round 1 D; docs/plans/accessibility-parity.md items 3, 5,
7, 11; docs/02 D34. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| CL-02 hooks: -uiBoldText, -uiButtonShapes, -uiCrossFade, -uiDimFlashing, -uiDifferentiateWithoutColor | done | 7d077495, 3a471846 | AccessibilityMotionTests (parse + environment), AccessibilitySettingsUITests |
| Prefer Cross-Fade, Dim Flashing Lights, dark flash, dot pulse budget | done | 7d077495 | AccessibilityMotionTests, MotionTests, DaySlideTests, MotionChangeTests, ConfirmationCueTests |
| Bold Text with the custom fonts (D34) | done | 2dba6250 | TypographyBoldTextTests (weights, fonts, rendered ink), FontRegistryTests, AccessibilitySettingsUITests |
| Button Shapes | done | 4d878957 | AccessibilitySettingsUITests (screenshot), PaletteContrastTests (fieldBorder 3:1) |
| Differentiate Without Color (P3) | done | 4d878957 | StatusPaletteTests, AccessibilitySettingsUITests (selected chip check) |
| Icons that scale + lint rules (P5) | done | 4062da49 | IconMetricsTests; SwiftLint `loose_font_size` / `loose_custom_font` (0 hits) |
| Large Content Viewer (P7) | done | 4062da49 | build; device pass H23 |
| Smart Invert (P11) | done | 4062da49 | build; device pass H23 |
| Enhanced Increase Contrast tokens (iOS + web check) | done | fafb06b3 | PaletteContrastTests enhanced test, check-contrast.ts 152/152 |
| APCA report | done | fafb06b3 | APCAContrastTests (reference vectors + report attached per appearance) |
| Colour-vision test | done | fafb06b3 | ColorVisionTests |
| SpokenLabel + spoken durations | done | b73b623f | SpokenLabelTests (14 localizations) |
| Assistive Access full-screen key | done | b73b623f | AssistiveAccessTests |

## What was built

- **Hooks.** `DesignSystem/Accessibility/AccessibilityOverrides` + `AccessibilityEnvironment`: `EnvironmentValues`
  `differentiatesWithoutColor`, `showsButtonShapes` (`accessibilityShowBorders`, the iOS 26.1 name), `prefersCrossFade`
  (SwiftUI value from iOS 26.4, UIKit before), `dimsFlashingLights` = system OR override. `View+UITesting` sets the
  overrides and `legibilityWeight = .bold` (only ever on) from the launch options.
- **Motion.** `MotionPolicy.prefersCrossFade`, `.dimFlashingLights`, `allowsTravel`, `allowsFlash`. Travel sites moved
  to `allowsTravel`: MotionArrival, MotionBarModifier, MotionChange (every kind travels; numbers crossfade, rows fade),
  DaySlide, OfflineBanner, HeroSurface sheen, OnboardingView step slide, AlertsContentView scroll. CaptureFlash: off
  with Dim Flashing Lights, half strength in dark. `UnreadPulse` (2 beats of 2.5 s, `Motion.dotPulseCount`,
  `Motion.ambientInformationBudget` 5 s) and `UnreadDot` (in the catalog; no screen had the dot yet).
- **Bold Text.** Measured on a render: `legibilityWeight = .bold` does nothing to DM Sans or Fraunces. `TypographyToken`
  (family, size, text style, weight) replaces `Font` in `Typography`; `View.font(_ token:)` reads `legibilityWeight`.
  The 981 `.font(Typography.x)` call sites compile unchanged (none was in a `Text`-only context). `Typography.tileNumeral`
  (30 pt Fraunces) replaces InsightTile's loose `.custom` font.
- **Button Shapes.** `BelloButtonStyle` tertiary underlined; `View.buttonShapeOutline()` for `.plain` text links (catalog
  sample `catalog.button.plainLink`).
- **Differentiate Without Color.** `StatusStyle.symbol` (new `Icon.nextUp`), `StatusChip` swaps dot for symbol, selected
  chip gets a check, `VisitBlock` shows the status symbol (full and compact).
- **Icons.** `IconMetrics` + `.iconFont(_:weight:)` / `.iconFrame`: all 86 `.system(size:)` in 73 files converted (21 fixed
  frames around them too). Cap at AX3 (a 17 pt glyph is 40 pt there, still inside 44). `.swiftlint.yml` custom rules.
- **Large Content Viewer.** InsightTile (numeral capped at AX2) and the SheetHeader close button.
- **Smart Invert.** `DataImage` (every client photo), `Avatar`, `BrandMark`, `CameraPreview` (UIView property).
- **Contrast.** Increased values: roseText light 0x8A2C06, ink3 0x6A6A67 / 0x9E9E9B, sage light 0x23774A, action light
  0xA33000 with onAction white. Test-only `APCAContrast`, `ColorVision`, `ColorDifference`.
- **SpokenLabel** in `Models/Locale` (not DesignSystem: the isolate marks belong to `BidiIsolate`, and the design system
  depends on nothing). `Formatters.spokenDuration(minutes:)`.
- **Assistive Access.** `UISupportsFullScreenInAssistiveAccess` in Config/App-Info.plist (no INFOPLIST_KEY_ for it).

## Decisions taken (small, reversible)

- **Increase Contrast reaches the enhanced level** (text 7:1, parts 4.5:1), iOS and web. The light primary button under
  Increase Contrast becomes deep burnt orange (0xA33000) with a white label: black on the brand orange tops at 5.4:1 and
  a lighter orange would drop filled progress under 3:1. Revert = two hex values in `Palette.action` / `onAction`.
- **Icons stop growing at AX3**; the words keep growing. Above AX3 a glyph would outgrow its 44 pt button and push text.
- **Status symbols** (DWC): confirmed checkmark.circle, pending clock, next up arrow.forward.circle, completed checkmark,
  attention exclamationmark.triangle. Only with the setting on; the default look is unchanged.
- **Colour-vision threshold** CIEDE2000 5; the one merging pair (pending/attention dots, light, deuteranopia) is listed
  as cue-backed (word + DWC symbol) instead of recolouring: a brighter amber collides with the brand orange.
- **Prefer Cross-Fade keeps presses, the success pop and the loops**; only travel becomes a fade.
- **SpokenLabel separator** is the locale's middle list separator (comma in most languages, "و" in Arabic), never "and".
- **Unread dot**: 2.5 s beats (was 2.6) so two fit the 5 s budget.

## Files touched outside AX-D's set (one line each)

- `Screens/Onboarding/OnboardingView.swift`, `Screens/Alerts/AlertsContentView.swift`: `allowsMovement` -> `allowsTravel` (one line each).
- `Screens/Calendar/Day/VisitBlock.swift`: DWC status symbol (named in parity item 3).
- `Screens/Treatment/Components/CameraPreview.swift`: Smart Invert on the preview view.
- 64 files in `Screens/` (P5, plan scope): `.font(.system(size:))` -> `.iconFont`, fixed frames -> `.iconFrame` (mechanical).
- `Models/Locale/Formatters.swift` (spokenDuration), new `Models/Locale/SpokenLabel.swift`.
- `Config/App-Info.plist` (Assistive Access key).
- `BelloHubUITests/AccessibilitySettingsUITests.swift`: new file in AX-A's folder (no shared helper changed).
- TS-01 (after the merge): `ToastMotion.entrance` reads `allowsTravel` (the drop fades with Prefer Cross-Fade); `ToastGlyph`
  uses `.scaledIconFont` (its size is already a `@ScaledMetric`) so the `loose_font_size` rule stays clean;
  `ToastPalette.action` / `onAction` (the dark-appearance orange in every appearance) for the button and spinner,
  because the enhanced light `Palette.action` is 2.3:1 on the graphite pill (ToastContrastTests caught it);
  ToastPill, ToastGlyph, ToastContrastTests and docs/plans/toasts.md follow.
- Web: only `web/scripts/check-contrast.ts` (AX-D's per the plan). **For AX-W:** the generated tokens change by
  themselves (`gen-tokens.ts` reads Palette.swift): under `prefers-contrast: more` the light primary button is
  0xA33000 with a white label, links 0x8A2C06, `--ink-3` and `--sage` deeper. No CSS change needed; if a web style puts
  `--on-action` on something other than `--action`, it must be checked.

## Keys for the copywriter

None added, changed or removed: the new UI is symbols, shapes and weights; spoken units come from the system
(`Formatters.spokenDuration`), and the Large Content Viewer reads existing labels. The catalog's plain-link sample reuses
`catalog.sample.emptyAction`.

## Findings for other slices

- **F2 (Clients):** `ClientRowActions` swipe action `.tint(Palette.action)`: the system's white label on the light brand
  orange is 3.4:1 (under AA) outside Increase Contrast. Same check for `CameraStepView` `.tint(Palette.action)` (F2/F1).
- **V (R4):** adopt `SpokenLabel.join` in the composed labels (DayTimelineView "label · span", VisitBlock, rows).
- **F1/F2/M:** `.buttonShapeOutline()` on `.buttonStyle(.plain)` text links; `.accessibilityShowsLargeContentViewer()` on
  icon-only buttons in screens.
- **H23 (owner):** device pass for Bold Text, Button Shapes, Smart Invert, Assistive Access (T3, T4, T8 full screen).

## Test runs

- Unit, new and touched suites: 71 tests; two wrong expectations fixed (ff74b2fd: AX2 is `accessibilityLarge`; protan
  red and green keep a lightness gap).
- `scripts/test.sh fast` before the merge: 3191 passed, no warnings.
- UI: AccessibilitySettingsUITests, DesignCatalogUITests, MotionUITests, CalendarUITests, OnboardingUITests: 25 of 26,
  then the Bold Text hook fix (3a471846, `legibilityWeight` set at the root does not cross hosting controllers) and
  30 of 30 with the unit suites.
- `scripts/test-web.sh quick` green; `check-contrast.ts` 152/152 enhanced; `scripts/check-strings.sh --final` passed.
- After merging flow-completeness (6bed1ec6: toasts, AX-S, AX-W) and the toast palette fix (b391f3ce): every unit test
  plus AccessibilitySettingsUITests, ToastCatalogUITests and DesignCatalogUITests, 3254 passed, no warnings;
  `scripts/test-web.sh quick` green (after `npm ci` for AX-W's Guidepup dev dependency); strings check passed.

## Left

- H23 device pass (owner): Bold Text, Button Shapes, Smart Invert, Assistive Access on the iPhone.
- Screens adopting `buttonShapeOutline()`, the Large Content Viewer on icon-only buttons and `SpokenLabel` (F1, F2, V).
