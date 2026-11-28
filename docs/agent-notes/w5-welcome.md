# WELCOME-1: Welcome layout B, headline C, Apple capsule (D114, 2026-11-28)

Branch `flow/w5-welcome`, contract `docs/agent-notes/w5-onb-contract.md`. Owner approved layout B with headline C,
then added a fourth row (visits followed over time) and asked that the logo be the app's real mark (`BrandLockup`),
never redrawn.

## What changed
- **Welcome** (`Screens/Welcome/`): `WelcomeSampleCard` (decorative record, hidden from VoiceOver), `WelcomeIntro`
  (real `BrandLockup`, headline `welcome.headline`, four rows `welcome.feature.memory|visits|day|link`),
  `WelcomeActions` (Apple capsule + phone button pinned), `WelcomeContent` + `Support/WelcomeColumnLayout` +
  `Support/WelcomeFit` (one rule: the record shows only when it fits above the rest; otherwise it steps aside and the
  rest is centered; content scrolls only past the room). `WelcomePreviewCards` deleted.
- **Why a layout, not `ViewThatFits`:** the first build swapped two columns with `ViewThatFits`; the Welcome audit then
  reported every text as "Dynamic Type partially unsupported" (the swap rebuilt the rows whenever the audit enlarged
  the text) and XCUITest listed the hidden record's texts. With `WelcomeColumnLayout` the audit passes in pt-BR, en,
  de and ar, dark and light.
- **Apple capsule** (`Screens/Shared/AppleSignIn/AppleSignInButton`): Apple's button clipped to a capsule at
  `BelloButtonStyle.standardHeight` (52 pt); `AppleSignInSection` (Welcome, Sign in, Session expired) and
  `DeleteAccountSheet` use it; `SolidStyle` reads the same constant.
- **Icon**: `Icon.record` (`person.text.rectangle`).
- **Review fixes (coordinator, 2026-11-28):** the Apple capsule is white on the dark page and black on the light one in
  every place (it was black on the near-black page: Apple's button keeps its first style, so it now rebuilds per
  appearance), with a 3:1 edge test against `bg`; row 2's line names photos ("Photos, what you did, the next
  follow-up.", pt-BR "Fotos, o que foi feito e o próximo retorno.") and every row line is tested to hold one line on
  an iPhone SE with Bold Text, in all 14 localizations.
- **Words**: new batch `Config/Locale/strings/w5-welcome.json` (copywriter: English master and pt-BR; translator: all
  other localizations); German `onb.apple.usePhone` is now "Mit Telefonnummer anmelden" (the old one wrapped to two
  lines). Removed keys: onb.welcome.today, .pill, .tagline, .subtitle, .getStarted, .sample.service1, .lastVisit,
  .important, .photos, and the en-GB tagline override.
- **Tests**: `WelcomeFitTests` (14 localizations x SE 375 x 667 and 390 x 844 x phone on/off, plus the rule),
  `AppleSignInButtonTests`, `WelcomeUITests` (one plane at default size, VoiceOver order, record not read, AX3
  scroll), `OnboardingAuditUITests.testWelcomeInDarkAndLight` (audit + screenshots), `welcome.tagline` ids replaced in
  LaunchUITests, AccessibilityAuditUITests, OnboardingAuditUITests.

## Verified
| What | How | Result |
|---|---|---|
| Fits on one plane, record shown, 390 x 844, 14 localizations, phone on/off | `WelcomeFitTests` | pass |
| Rows fit without scrolling on SE, record steps aside, 14 localizations | `WelcomeFitTests` | pass |
| Apple capsule = primary height (52 pt), with and without Reduce Transparency; white on dark, black on light, edge 3:1 vs `bg` in 4 appearances | `AppleSignInButtonTests` | pass |
| Every row line one line on SE, regular and Bold Text, 14 localizations | `WelcomeFitTests` | pass |
| Headline, rows, buttons on one plane in VO order; record not read; AX3 scrolls, last row clears the buttons | `WelcomeUITests` on iPhone 17e (390 x 844) | pass |
| Accessibility audit pt-BR, en, de, ar, dark and light | `OnboardingAuditUITests/testWelcomeInDarkAndLight` | pass |
| Apple flows still work (Welcome, Session expired, Delete account) | `AppleSignInUITests`, `SessionExpiredUITests`, `AccountUITests/testDeletingAnAppleAccountConfirmsWithApple`, `LaunchUITests` | pass |
| Screenshots looked at: iPhone 17e pt-BR/en/de/ar dark+light, en AX3 top/end; SE renders (unit-test window 375 x 667, 20 pt status bar) en/pt-BR/de/ar dark+light and AX3 | scratchpad `w5-welcome/` | layout as specified |

## Not verified
- A real iPhone SE simulator (only another project's SE simulator exists; the SE screenshots are a unit-test render of
  the real `WelcomeView` in a 375 x 667 window, where Apple's button shows its English label and the top shows the
  scroll edge effect of the emulated status bar).
- Bold Text at the default size (not part of the rule; the 390 x 844 margin is about 9 pt).

## Follow-ups
- A shared icon tile component (Welcome, Home cards and ONB-1's ChoiceCard tile repeat the same 44 pt rose tile).
- Arabic `beforeYouStart.rememberToday` ("تذكّري اليوم", feminine) breaks COPY-01 (gender-neutral Arabic).
- German headline "Dein Kalender mit allen Akten." says "all records"; the copywriter asked the translator to weigh
  it against "each client's record" (kept).
