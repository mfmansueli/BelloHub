# Accessibility excellence (the level above parity)

Study and plan of 2026-11-26 (read-only: code, tests and docs of this branch, plus the sources in section 7). It builds
on [accessibility-parity.md](accessibility-parity.md) (items P1 to P11 below are its rows) and on the toast plan
(docs/plans/toasts.md, written in parallel: the toast system owns every VoiceOver announcement of a result). Nothing
here repeats a parity item; where a row extends one, it says so. Owner's ask: "the most complete accessibility we can
have, so Bello Hub stands out".

What Bello Hub already has is strong and is the base of everything below: contrast measured by tests in light, dark and
Increase Contrast (33 text and 13 control pairs, `BelloHubTests/DesignSystem/PaletteContrastTests.swift` and 9 screen
suites), AX5 everywhere, 17 per-feature audits in 5 languages, one `MotionPolicy`
(`BelloHub/DesignSystem/Motion/MotionPolicy.swift`), Sign in with Apple and Face ID with passcode fallback
(`BelloHub/Managers/Lock/LocalAuthenticationBiometrics.swift:26`), and a web booking page that is already beyond most
of the market (axe WCAG 2.2 AA on every page and sheet in en, ar, dark and high contrast in `web/test/e2e/a11y.spec.ts`;
a whole booking by keyboard, focus to the step heading, sheet focus trap, arrow-key calendar, 200 % text and WCAG text
spacing, 320 px reflow in `web/test/e2e/interaction.spec.ts` and `rtl.spec.ts`; one-time-code autofill and any digit
system in `web/src/components/Field.tsx:150-170`).

## 1. The target standard

"Most complete" for Bello Hub means, measurably: **every common task** (Apple's definition, which includes first
launch, sign-in, purchase and settings; listed in section 2.0) can be completed **with each of** VoiceOver (including a
braille display), Voice Control, Switch Control, Full Keyboard Access and AssistiveTouch with Dwell, at the largest
text size (AX5), with Bold Text, Show Borders (Button Shapes before iOS 26), Increase Contrast, Reduce Transparency, Smart Invert, Grayscale, Reduce
Motion with Prefer Cross-Fade, Dim Flashing Lights and Dark Mode, in all 14 localizations including Arabic; each cell
of that task-by-setting matrix is backed by an automated test or a named step of the device pass. The app declares
**7 of the 9 Accessibility Nutrition Labels** (VoiceOver, Voice Control, Larger Text, Dark Interface, Differentiate
Without Color Alone, Sufficient Contrast, Reduced Motion; Captions and Audio Descriptions do not apply because the app
has no video or audio content), each linked to its evidence. The app (read through WCAG2ICT), the booking web pages and
the booking e-mails meet **WCAG 2.2 AA** (the base of EN 301 549 V4.1.1) with **zero** automated violations, plus these
AAA criteria: 1.4.6 Contrast (Enhanced) for primary text by default and for all text with Increase Contrast, 2.2.3 No
Timing (only essential holds, which never lose what she typed), 2.2.4 Interruptions, 2.2.5 Re-authenticating, 2.3.2
Three Flashes, 2.4.10 Section Headings, 2.4.13 Focus Appearance (web), 2.5.5 Target Size (Enhanced, 44 pt / 44 px),
3.1.4 Abbreviations (spoken durations), 3.3.6 Error Prevention (All) and 3.3.9 Accessible Authentication (Enhanced);
3.1.5 Reading Level is a target for client-facing copy (lower secondary). APCA is measured as an advisory second
number. A public accessibility statement in 14 localizations, a feedback channel with a 5-working-day answer, and the
Nutrition Labels are published and re-checked at every release.

## 2. Matrix

### 2.0 The common tasks the matrix is checked against

Professional (app): T1 first launch (Welcome, Sign in with Apple, the 6 onboarding steps) · T2 unlock (Face ID,
passcode) · T3 see today and open a visit (Home, Calendar day and week) · T4 new appointment · T5 reschedule, cancel,
no-show · T6 the visit and treatment flow with a photo · T7 add, find and edit a client, her record history · T8
message a client · T9 answer a booking request and offer a waitlist slot (Alerts) · T10 publish and share the booking
link · T11 the plan and paywall (purchase, restore) · T12 settings (More, Privacy, Notifications, Language).
Client (web and e-mail): C1 book (service, time, details, e-mail code, confirmation) · C2 change or cancel · C3 intake
form and check-in · C4 her data page · C5 read the booking e-mails.

Sizes: S up to a day of one agent, M two to four days, L more. "Today" cites the code; "Pn" is a parity row.

### 2.1 Assistive technologies (Apple, through iOS 26)

| Item | Why it matters for her or her clients | Bello Hub today | Gap | What to build | Size | Test that proves it |
|---|---|---|---|---|---|---|
| **VoiceOver custom rotors** | A blind or low-vision professional jumps visit to visit instead of swiping through every hour row of the day; a busy one with VoiceOver on jumps to "needs your answer" | 0 `accessibilityRotor` in `BelloHub/`; headings exist (about 40 files with `isHeader`); the day timeline is one button per hour (`Screens/Calendar/Day/DayTimelineView.swift:69-90`) plus blocks | No custom rotor anywhere | Localized rotors: "Visits" and "Free times" on Calendar day and week and Home today; "Needs your answer" on Alerts; "Flagged clients" (her own flags: allergy, cancels often) on Clients; "Records" on the client profile. Entries come from a pure `<Screen>RotorEntries` builder in `Support/` | M | Unit tests of each builder (order by time, only her flags, empty day); device pass step "rotor" (XCUITest cannot turn the rotor) |
| **Calendar grid as a VoiceOver structure** | The week grid is the densest screen; overlapping visits are laid out in columns, so swipe order may not be time order | Day headings are buttons with the header trait (`Week/WeekGridView.swift:50-72`); backgrounds, gutter and lines hidden; blocks are offset in a `ZStack` (lines 114-138); the week list is the accessible alternative (docs/08:130) | No container per day, reading order follows the view tree, not the start time | Each day column `.accessibilityElement(children: .contain)` labelled "Tuesday 3, 4 visits, 2 free hours"; blocks ordered by start with `accessibilitySortPriority` from the layout; free hours as one "Add at 14:00" action per column (extends P6) | S | XCUITest reads the elements of one column with two overlapping visits and asserts time order; same in `ar` |
| **Braille displays and Braille Access (iOS 26)** | DeafBlind professionals and clients read the labels on a braille line; every stray symbol costs cells and attention | Labels are composed with " · " and bidi isolates in places (e.g. `DayTimelineView.swift:95` shows "label · span", which VoiceOver reads as the label; `BidiIsolate` wraps names and numbers) | Separators, isolate marks (U+2066 to U+2069), abbreviations ("min", "h") and raw numbers reach the accessibility label | One `SpokenLabel` builder (DesignSystem) that joins parts with the locale's list format, strips isolate marks from accessibility strings only, and uses spoken units; visible text keeps its "·" | S | Unit tests of the builder in 14 localizations; a UI sweep (section 4) fails when any label contains "·", U+2066 to U+2069, an identifier-like string or an ISO date |
| **Voice Control, beyond names** | RSI, gloves, wet hands: she says "Tap Save", "Show numbers", "Swipe left"; a name that differs from the screen fails her | 0 `accessibilityInputLabels` (P4 adds them); swipe actions in 9 files (`Clients/Rows/ClientRowActions.swift`, Services, Products, Personalization, Credentials, Availability, RecordTemplate) | P4 covers icon buttons. Not covered: every label must begin with its visible text (speech engines match the start), every swipe and long press needs a speakable path, and the names exist in all 14 localizations | Input labels written by the copywriter and adapted by the translator for each language (not machine-copied from VoiceOver labels); every swipe action also in a context menu or a named action (with P6) | S-M | UI sweep: for every button with visible text, the label starts with that text; `check-accessibility.sh` flags a file with `swipeActions` and no `contextMenu` or `accessibilityAction(named:`; device pass "Show names" in en and pt-BR |
| **Reorder without dragging (WCAG 2.5.7)** | Drag-to-reorder is impossible with tremor, Dwell, Switch Control and many Voice Control users; WCAG names list reordering as the failure example (F108) | `EditButton` plus `.onMove` in Services (`ServicesContentView.swift:123`), Add-ons (`AddOns/AddOnsContentView.swift:154`), Tags (`TagsView.swift:116`), Record template (`RecordTemplateView.swift:199`), field answers (`FieldAnswersSheet.swift:49`), Personalization (`PersonalizationView.swift:100`), Knowledge (`ClientKnowledgeView.swift:163`); the pure rule exists (`Models/Common/Array+Reorder.swift`) | Drag is the only way | A shared `ReorderActions` modifier: "Move up", "Move down", "Move to top" in each row's context menu and as named accessibility actions (VoiceOver, Switch Control and Voice Control "Show actions"), disabled at the ends, using `movingElements(at:to:)` | M | Unit tests (`moveUp` at index 0 is a no-op, `moveDown` at the end, order persisted); XCUITest reorders add-ons with the context menu only, no drag |
| **Switch Control** | A professional with limited movement scans the screen; anything that disappears on a timer is gone before the scan reaches it | Sheets and menus are system; 3 named actions (P6 adds more); confirmation seals are decorative and hidden (docs/09 section 8.3) | Toasts with an action (Undo) must not time out while an assistive technology is running (WCAG 2.2.1) | The toast plan's lifetime rule reads `UIAccessibility.isSwitchControlRunning` and `isVoiceOverRunning`: actionable toasts stay until dismissed; groups for long lists (`children: .contain`) so group scanning works | S (inside the toast slice) | Unit test of the toast lifetime policy (assistive technology on: no auto-dismiss); device pass with item and point scanning on T4 and T9 |
| **Full Keyboard Access and a hardware keyboard** | RSI makes a keyboard easier than the glass; FKA also drives Voice Control focus | `@FocusState` for fields in 13 files; 0 `keyboardShortcut`; the calendar uses `SpatialTapGesture` with an accessibility action per hour (keyboard reachable through the action) | No shortcuts, no default or cancel action in sheets, FKA order not checked | `.keyboardShortcut(.defaultAction)` and `.cancelAction` on every sheet's Save and Cancel (Return and Escape); four global shortcuts with discoverability titles: New appointment (Command N), Find client (Command F), Today (Command T), Calendar day or week (Command 1, 2) | S-M | XCUITest with `typeKey` on the simulator: Command N opens New appointment, Escape closes it, Return saves; device pass with FKA on T3, T4, T7 |
| **AssistiveTouch, Dwell and Eye Tracking** | Gaze or a head pointer activates by dwelling: hover-only, long-press-only, drag-only and multi-finger gestures fail; small targets fail | 44 pt rule; pinch-zoom has a named "Zoom" action (`Records/PhotoViewer/ZoomablePhoto.swift:36`); no long-press-only gesture found | Drag-only reorder (row above); week-grid blocks can be 22 pt tall (`WeekGridView.swift:134`, `max(..., 22)`) | Covered by the reorder row and WCAG 2.5.8 below; nothing else to build | none extra | Device pass: AssistiveTouch with Dwell on T4 and T9 (Eye Tracking on an iPhone 12 or newer if at hand) |
| **Vocal Shortcuts, Siri and App Shortcuts** | Gloved hands and a client in the chair: "I'm running late" or "Next client" by voice or the Action button | No App Intents in the target | Vocal Shortcuts can only open the app | App Shortcuts for safe, local actions: open Today, New appointment, Running late for the next visit (opens the sheet, never sends by itself), Open Alerts. They require an unlocked device and pass the app lock; nothing is spoken with client names unless "names on the lock screen" is on (docs/06) | M | Unit tests: each intent maps to the same route as `-uiRoute`; XCUITest through the route; device pass with a Vocal Shortcut phrase. **After launch** |
| **Speak Screen, Speak Selection, Accessibility Reader (iOS 26), Hover Text** | Dyslexia and low vision: she listens to a long record note, the consent text or the legal page | Text is real text, not images; `.textSelection` only in 3 files (`Records/Visit/VisitFieldsCard.swift`, `Main/StorageUnavailableView.swift`, `Clients/Profile/Info/ClientInfoSection.swift`) | Long read-only text cannot be selected for Speak Selection | `.textSelection(.enabled)` on long read-only text: record notes and history, legal and policy texts (`Shared/Legal/LegalNoticeSheet.swift`), help answers, client knowledge, consent previews. No in-app reader: the system ones are better | S | Device pass: Accessibility Reader and Speak Screen on Legal, a record and Help |
| **Assistive Access** | A professional with a cognitive disability may use an iPhone set up by a trusted supporter; today the app would run in a reduced frame | No `UISupportsAssistiveAccess` or `UISupportsFullScreenInAssistiveAccess` key; layouts are adaptive (safe areas, AX5 reflow) | Not listed as optimized; reduced frame | **Decided:** add `UISupportsFullScreenInAssistiveAccess` (YES) after a device check of T3, T4, T8 in the Assistive Access frame. Do not build an `AssistiveAccess` scene now: it is a second app; revisit after launch if anyone asks (a three-task scene: today, next client, running late) | S (key) / L (scene) | Device pass in Assistive Access; `InfoPlistUsageTests`-style test that the key is set |
| **Guided Access** | She hands the phone to a client to look at before/after photos; Guided Access keeps the client in that screen | System feature; works on any screen | None needed | **Decided:** nothing to build; document it in Help ("Show photos to a client") later with the copywriter | none | Device pass: Guided Access on the compare view |
| **Live Captions, Sound Recognition, Sensory alerts** | Hearing loss and a noisy salon: nothing may depend on sound | The app plays no sound (0 `AudioServices` and no audio players); pushes use the system sound and haptics; voice capture ships as unavailable (D53) | None today; when voice capture arrives, the live transcript is on screen | Rule in DESIGN.md: no information by sound alone; the voice release shows live text and works with Live Captions | none now | `check-accessibility.sh` fails on `AudioServicesPlaySystemSound` or `AVAudioPlayer` without a visual twin comment |

### 2.2 Display and text settings

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **Bold Text with the custom fonts** | Low vision and dyslexia: thin strokes are the first thing to go. D34 promises it | `Typography` builds every style with `.custom(FontRegistry.sansFamily, ...).weight(...)` (`DesignSystem/Tokens/Typography.swift:62-71`); `legibilityWeight` is read nowhere. Apple's HIG says custom fonts must implement Bold Text themselves | Bold Text almost certainly has no effect on DM Sans or Fraunces (to confirm on device) | P11 says "implement or remove the promise": **decided, implement.** A Typography modifier reads `@Environment(\.legibilityWeight)`: regular to semibold, semibold to bold, serif medium to semibold; register the needed DM Sans weights in `FontRegistry` | S-M | Unit test of the weight mapping; `-uiBoldText` (DEBUG) sets the environment at the root; screenshot pair in `ColorReviewUITests`; AX5 + Bold Text clipping audit on 3 screens |
| **Show Borders** (iOS 26's name for Button Shapes) | With Show Borders on, text buttons must look like buttons; ours are custom | `BelloButtonStyle` variants `.tertiary` and chips (`DesignSystem/Styles/BelloButtonStyle.swift:16-20`); 0 reads of `accessibilityShowButtonShapes` | Tertiary and plain text-link buttons ignore the setting | When `accessibilityShowButtonShapes` is on: tertiary gets an underline, plain link rows a capsule outline (`fieldBorder`, 3:1) | S | `-uiButtonShapes` hook; Design Catalog screenshot; contrast test of the outline |
| **On/Off labels** | Color-blind users read the switch state | 16 system `Toggle`s, no custom switch | None | Keep system toggles only (rule in DESIGN.md) | none | `check-accessibility.sh`: no custom toggle style in `Screens/` |
| **Increase Contrast to AAA (1.4.6)** | Low vision: 4.5:1 is the floor, not comfort | Increase Contrast pairs exist and are measured at 4.5:1 and 3:1 (`PaletteContrastTests.swift`, `HighContrastTraitOverride.swift`); default `ink`/`bg` 14.6:1, `ink2`/`bg` 5.6:1 (docs/08:49) | With Increase Contrast on, secondary text still only needs 4.5:1 | Increased variants reach 7:1 for text under 24 pt and 4.5:1 for large text and UI parts; the web `prefers-contrast: more` tokens follow (they come from the same file through `web/scripts/gen-tokens.ts:123-127`). Design review of the darker values | S-M | `PaletteContrastTests` gains an "enhanced" threshold for every increased pair; `web/scripts/check-contrast.ts` the same |
| **APCA as a second measure** | WCAG 3's contrast method is undecided; APCA predicts readability of thin or small text better, so it catches what 4.5:1 misses | WCAG 2 ratios only (`BelloHubTests/DesignSystem/ContrastRatio.swift`) | No APCA | **Decided:** add APCA Lc to the same pairs as a report (body text Lc 75, other text Lc 60, large and UI Lc 45, the "bronze" levels); it never fails the build until WCAG 3 settles; outliers go to the design review | S | The contrast suites print the Lc table; one test asserts the APCA function against the reference vectors |
| **Color-vision deficiency, beyond Grayscale** | About 1 in 12 men; red and green statuses are the classic failure | P3 adds Differentiate Without Color and `ColorCuesUITests` | P3 checks cues, not the colors themselves | A unit test that simulates protanopia, deuteranopia and tritanopia (Machado 2009 matrices) on `StatusPalette`, `TagColor` and the selection fills and asserts each pair a person must tell apart stays apart (luminance ratio or color difference) | S | The test itself |
| **Reduce Transparency** | Glass behind text hurts low vision | No materials in `Screens/` (0 `.regularMaterial` or `glassEffect`); Liquid Glass only in system bars, which follow the setting. Web sheets blur their backdrop (`web/src/components/Sheet.tsx:1-2`) | Web only | `@media (prefers-reduced-transparency: reduce)` gives the sheet backdrop a solid scrim | S | Playwright with the emulated preference where the engine supports it, else a CSS unit check |
| **Smart Invert** | Light-sensitive users invert; photos must not | P11 (`accessibilityIgnoresInvertColors` on photos and the camera) | Also the brand mark and the client avatar initials | Extend P11 to `BrandLockup` and the before/after slider handle | S | Device pass with Smart Invert |
| **Dark Interface label: keep it dark** | Apple's criterion: no bright flash in any common task | Full dark mode; `-uiDark` screenshots | The capture flash is 20 % white for 0.12 s (`DesignSystem/Motion/CaptureFlash.swift`) | Skip the flash when Dim Flashing Lights is on (next table) and in dark mode show it at half strength; documents and consent previews are her own content (excluded by Apple's rule) | S | `MotionTests` row; device pass in dark |

### 2.3 Motion

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **Prefer Cross-Fade Transitions** | Vestibular disorders: sliding content is the trigger, even small | `MotionPolicy` reads Reduce Motion and Low Power; day and week changes slide 24 pt (`DaySlide`, docs/09 section 8.5) | `accessibilityPrefersCrossFadeTransitions` not read | `MotionPolicy` treats it like Reduce Motion for every horizontal or vertical travel (`DaySlide`, arrival rise, rows) | S | `MotionTests` decision matrix gains the column; `-uiCrossFade` hook |
| **Dim Flashing Lights** | Photosensitive epilepsy and migraine | One flash (capture), no strobe, no video | Setting not read | `MADimFlashingLightsEnabled()` (MediaAccessibility) read in `MotionEnvironment`; the capture flash is skipped (haptic stays) | S | `MotionTests` row |
| **Pause, Stop, Hide (2.2.2) for ambient motion** | Attention and anxiety: something that keeps moving next to the text | Hero glow stops after 60 s, mist freezes, unread dot pulses for 10 s (docs/09 sections 3.7, 3.8) | The unread dot carries information and pulses longer than 5 s | **Decided:** the dot pulses at most twice (5 s). The hero glow is a decorative background, not information, and stays as approved; both stay off with Reduce Motion and Low Power | S | `MotionTests` asserts the pulse budget |
| **Vehicle Motion Cues** | Passengers reading on a bus between clients | System overlay, no API | None | Nothing to build | none | none |

### 2.4 Hearing, haptics, the gloved and noisy salon

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **One confirmation vocabulary: seen, felt, spoken** | Gloves, a client talking, a hair dryer: she must feel that the save worked without looking | Haptics in 7 places (`BelloButtonStyle.swift:43`, `SuccessSeal.swift:39`, `InlineCheck.swift:25`, `ChoiceCard.swift:69`, `CaptureFlash.swift:36`, `AccountContentView.swift:184`, `ClientEditView.swift:71`); most results have no haptic (reschedule, cancel, message marked, request answered) | No single table of result to feedback | In the toast system: one `FeedbackKind` table (saved, sent, undone, failed, needs attention) to a haptic (`.success`, `.warning`, `.error`), a toast and an announcement; every result goes through it, so the same buzz always means the same thing. The system haptics switch is respected by `.sensoryFeedback` | S on top of the toast slice | Unit test: every toast kind has a haptic and an announcement; device pass with nitrile gloves on T4, T5, T6 |
| **Glove-size targets in the session screens** | The treatment flow and camera are used with gloves on | Primary buttons are 56 pt (docs/08:104); the 44 pt rule elsewhere | Small icon buttons in the treatment flow and camera chrome are 44 pt | In `Screens/Treatment/` and the camera, every control is at least 56 pt high; no icon-only control without a text twin | S | The parity `assertReach` helper (P2) with a 56 pt threshold on the treatment and camera screens |
| **No sound-only cue** | Hearing loss | Met (see 2.1) | none | Rule kept by the lint | none | `check-accessibility.sh` |

### 2.5 Cognitive accessibility (W3C COGA; WCAG 2.2 and selected AAA)

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **No time pressure: codes and holds (2.2.1, 2.2.3)** | Anxiety, dyslexia, a slow inbox: a countdown makes a client rush or give up | App sign-in shows a resend wait (`Screens/SignIn/SignInView.swift:178-191`); the web code lives 30 min (`firebase/functions/src/config/limits.ts:55`); choosing a time takes a 5-minute soft hold (`lib/rules.ts:216`), stretched to 10 min while a code is out (`limits.ts:57`); at expiry the booking still goes through if the time is free, otherwise `slotTaken` with alternatives | Nobody tells her that nothing is lost; not proven that her details survive `slotTaken` | Keep holds invisible (no countdown). One line on the time step, written by the copywriter: the time is kept for her for a few minutes and, if someone takes it, the next free times show and what she typed stays. Waitlist offers keep a clear end time in the e-mail (a real-time event, the essential exception) | S | Playwright with the clock moved 11 minutes: the booking succeeds or shows alternatives with name, phone and e-mail kept |
| **Accessible authentication (3.3.8, 3.3.9)** | Memory and transcription are cognitive tests | Sign in with Apple; Face ID with passcode; code field `.textContentType(.oneTimeCode)` (`SignInView.swift:163`), pasted and non-ASCII digits accepted (`SignIn/Support/SignInRules.swift:14`); web `autocomplete="one-time-code"`, paste kept; the code is in the e-mail subject (`messaging/emailTemplates.ts:72`), so it shows in the banner and Mail autofill | The 12-word recovery key restore is a transcription test (exception "alternative" only if another path exists) | Restore accepts the 12 words pasted at once (from a password manager), in any case and spacing, and VoiceOver reads each word with its number; document Face ID plus iCloud as the non-cognitive path | S | Unit test of the phrase parser (pasted with newlines, numbers, extra spaces); XCUITest pastes 12 words |
| **Error prevention and undo (3.3.4, 3.3.6)** | Tremor and fatigue cause wrong taps; "confirm only the irreversible" (owner's rule) | Confirmations for deletes; follow-ups can be restored (docs/09 section 8.2) | Reversible actions have no Undo | Undo in the result toast for reversible actions (dismiss a follow-up, archive a client, remove a waitlist person, delete a tag or quick reply); a confirmation only where it cannot be undone (cancel a visit that notifies the client, delete data) | M (with toasts) | Unit tests per Undo; XCUITest: archive, Undo, the client is back |
| **Plain language and reading level (3.1.5)** | Clients of every education level; dyslexia; second-language readers | The copywriter agent owns every word; no measure | No number to hold the copy to | A report script for en and en-GB (Flesch-Kincaid grade of web i18n strings and e-mail templates, target grade 8 or lower) and pt-BR (Flesch adapted by Martins et al.); the copywriter rewrites the outliers; other languages by the translator's review | M | `scripts/check-readability` in the web test wrapper, report-only first, then a gate for e-mails |
| **Abbreviations spoken in full (3.1.4)** | "1 h 20 min" is read badly by VoiceOver in some languages and fills a braille line | Durations formatted for the eye | No spoken variant | `Formatters` gets a spoken duration (`.units(width: .wide)`) used by `SpokenLabel` | S | `FormattersTests` in 14 localizations |
| **Consistent help (3.2.6)** | She looks for help in the same place on every page | App: Help is always in More (`Screens/Help/HelpView.swift`). Web: `MessagePro` appears on 10 routes (booking, manage, form, check-in, data, portal) at different places | Not in the same relative order on every page | One help slot in `web/src/components/Layout.tsx`: the "message the professional" link sits at the same place (end of the page) everywhere | S | Playwright: on every route the help link is the last link of `main` |
| **Redundant entry (3.3.7)** | Retyping is a barrier for tremor and for memory | Returning clients are recalled (`web/test/unit/booking-recall.test.ts`); New appointment from a profile carries the client | Not checked across the code-expired and `slotTaken` paths | Covered by the time-pressure test above | none extra | as above |
| **Interruptions (2.2.4) and re-authentication (2.2.5)** | Losing work when the app locks while she answers a client | Lock after a grace period she chooses (`Managers/Lock/AppLockService.swift:44-58`); visit drafts | Not proven that an open sheet keeps what she typed after unlock | Keep sheets and drafts across a lock (state stays in the view model; the lock is an overlay) | S to verify, M if it fails | XCUITest: type in New appointment, background past the grace, unlock with fake biometrics, the text is still there |

### 2.6 WCAG 2.2 new criteria not covered above

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **2.4.11 Focus Not Obscured** | Keyboard users lose the focus under a sticky bar | Web bottom bar is `position: sticky` (`web/src/styles/base.css:215`); no `scroll-padding` anywhere; app bottom bars use `safeAreaInset` | A field focused near the bottom can sit under the web bar | `scroll-padding-block-end` equal to the bar's height on the scrolling root | S | Playwright: Tab through every page; the focused element's box never intersects the bar's box |
| **2.5.8 Target Size (Minimum)** and **2.5.5 (Enhanced)** | Tremor; gloves | 44 pt rule; the week grid is the documented exception (docs/08:130) with the week list one tap away | Visit blocks in the week grid can be 22 pt (`WeekGridView.swift:134`): under even the AA 24 pt | Minimum 24 pt for grid blocks (AA); the week list stays the 44 pt equivalent (the AAA exception "equivalent") | S | P2's `assertReach` with 24 pt on the grid and 44 pt elsewhere |
| **2.4.13 Focus Appearance (AAA, web)** | Low vision keyboard users | 3 px outline, 2 px offset, `--focus` (`base.css:117`) | Contrast of the ring against both themes not measured | Add the focus ring to `check-contrast.ts` (3:1 against the page and the surface, light and dark, increased) | S | The contrast script |
| **2.4.10 Section Headings (AAA)** | Navigation by headings rotor | Headers in about 40 files | Not proven on every screen | The UI sweep asserts each audited screen has at least one header | S | Section 4 sweep |

### 2.7 Web booking page beyond AA

| Item | Why it matters | Bello Hub today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **Windows High Contrast / forced colors** | Clients on a Windows PC with a contrast theme: custom chips and slots lose their selected state | No `forced-colors` rule (`web/src/styles/`); selection shown with background colors (`.option`, `.segmented`, slots) | Selected states vanish | `@media (forced-colors: active)`: borders on options and slots, `Highlight` and `HighlightText` for selected, `forced-color-adjust: none` only on the brand mark | S-M | Playwright `forcedColors: 'active'`: the selected slot has a visible outline; axe run in that mode |
| **Screen reader, not only axe** | axe cannot judge announcements or order | axe, focus and keyboard tests | No screen reader in the loop | Guidepup virtual screen reader in Vitest for the booking flow (step heading, errors, slot chosen, confirmation spoken); a nightly Guidepup VoiceOver run on a macOS runner is optional | M | The tests themselves |
| **Accessibility statement page** | EAA Annex V-style information, trust, and the "accessibility URL" of the Nutrition Labels | None (`legal/` has no accessibility text; no `/accessibility` route) | Missing | `/accessibility` in 14 localizations: standard met (WCAG 2.2 AA, EN 301 549 V4.1.1), the settings supported in the app, known limits, how to report a problem, answer time, date of the last check | S-M | axe on the page; `check-i18n` |
| **Accessible client exports** | A client who asks for her data copy gets a PDF; untagged PDFs are hard for screen readers | Records export as PDF (`Managers/Export/PDFRecordExporter.swift`, `SummaryPDFRenderer.swift`); the export-all ZIP has CSV too | The per-client copy is PDF only | Add a plain HTML twin (headings, lists, alt text for photo captions) to the per-client copy | M | Unit test of the HTML (lang, headings, every photo has a caption); axe on the rendered HTML. **After launch** |

### 2.8 Booking e-mails (`firebase/functions/src/messaging/emailHtml.ts`)

| Item | Why it matters | Today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **Structure and language** | Screen readers in mail apps | `lang` and `dir` set (`emailHtml.ts:87-90`), `<title>`, a plain-text twin, no images, no tracking, 16 px body, line height 1.55 | No `role="article"` with `aria-roledescription="email"` and `aria-label` (the subject) on the wrapper; no hidden preheader | Add the wrapper roles and a short preheader written by the copywriter | S | Vitest on every template in 14 languages: wrapper roles present, `lang` matches the template |
| **Dark mode safety** | Apple Mail, Gmail and Outlook recolor e-mails in dark mode; the orange button and links can lose contrast | Light colors only (`EMAIL_COLORS`, lines 17-25) | No `color-scheme` / `supported-color-schemes` meta, no dark styles | Declare `light dark`, add a `prefers-color-scheme: dark` block from the web dark tokens (clients that strip it fall back to light, which passes) | S | Contrast of both palettes through `check-contrast.ts`; device pass in Apple Mail and Gmail dark |
| **Links a screen reader can say** | A bare personal link is read character by character | Every http(s) address becomes an anchor with the URL as its text (`paragraphToHtml`, lines 42-55); the "Change or cancel" button duplicates the personal link | Raw URLs in the HTML part | In the HTML part, the personal link's paragraph uses descriptive text and the button; the plain-text part keeps the address | S | Vitest: no anchor whose text is a URL in the HTML part |
| **Small text** | Low vision | Footer 12 px (`emailHtml.ts:97`), place title 13 px | Under 14 px | 14 px minimum | S | Vitest on the computed styles |
| **Automated audit** | One template can regress the others | None for e-mails | No axe on e-mails | Render every template in every language and run axe-core (jsdom) in the functions test suite | S | The test itself |

### 2.9 Store, statement and feedback

| Item | Why it matters | Today | Gap | What to build | Size | Test |
|---|---|---|---|---|---|---|
| **Nutrition Labels with evidence** | Shown on the App Store for iOS 26; Apple will make them required for submissions; misleading labels are an App Review issue (guideline 2.3) | P8 lists six labels | Voice Control and Dark Interface missing; no evidence matrix; no accessibility URL | Declare 7 labels once their rows above are green; the evidence matrix (common tasks by feature, Apple's recommended form) in `docs/store/README.md`; the statement page as the accessibility URL. The App Store Connect API (4.0, `accessibilityDeclarations`) can create them with the existing key; publishing waits for the owner's word | S | Each label lists its tests; re-checked in the release checklist |
| **Feedback channel** | People who hit a barrier must be able to say so and be answered | Help has e-mail support (`HelpView.swift`) | No accessibility path | A Help row "Accessibility feedback" opening a pre-filled e-mail (device, iOS version, settings in use, screen) and the same address on the statement page; answer within 5 working days; issues tracked in `docs/flows/backlog.md` with an `a11y` tag | S | XCUITest: the row exists and builds the mail; statement page has the contact |

## 3. What would make Bello Hub stand out

Apple's Inclusivity category rewards apps that serve people "from a diversity of backgrounds, abilities and
languages"; recent winners did it with redundancy across senses and real settings, not a checkbox: Art of Fauna (2025:
color themes, thoughtful VoiceOver, a phobia filter, a dyslexia font), oko (2024: walk signal as haptic and audio,
VoiceOver, Dynamic Type), Crayola Adventures (2024: full narration), Speechify (2025, reading), and Tiimo (2024
finalist, a planner for neurodivergent people, the closest to an agenda app). Concretely, for Bello Hub:

1. **"Visits" and "Free times" rotors** on Home and Calendar, and "Needs your answer" on Alerts: a VoiceOver user runs
   her day in a few flicks. Almost no agenda app does this.
2. **A calendar grid that reads in time order** with a summary per day ("Tuesday 3, 4 visits, 2 free hours") and the
   week list one tap away.
3. **Reorder by "Move up / Move down"** everywhere a list can be dragged: the first booking app her tremor or her
   gloves do not lock out of her own service menu.
4. **One feedback vocabulary**: the same haptic, toast and spoken sentence for the same result, so "saved" can be felt
   through gloves and heard through a hair dryer's noise by whoever needs which.
5. **Voice Control names written for each of the 14 localizations** by the copywriter and the translator, not copies
   of VoiceOver labels; "Tap New appointment" works in German and Arabic too.
6. **Bold Text and Show Borders that work with the brand fonts**, which most apps with custom fonts get wrong.
7. **A booking page beyond AA**: forced colors, focus never under the bar, a screen reader in the test loop, no
   countdown anywhere, help in the same place, plain language at grade 8, AAA contrast with Increase Contrast.
8. **E-mails that pass axe** in all 14 languages and stay readable in dark mode.
9. **All 7 applicable Nutrition Labels declared, each with its evidence**, and a public statement page that says what
   is not perfect yet.
10. **An accessibility feedback row in Help** with an answer promise, and every report becomes a test.
11. **App Shortcuts for the salon** (after launch): "running late", "next client", "today" by Siri, Vocal Shortcuts or
    the Action button, locked behind Face ID.

## 4. Testing and enforcement

### Automate

- **XCUITest audits**: P2 runs `.all` minus pixel contrast on every audited screen and adds `assertReach`. On top:
  a **label sweep** helper (`BelloHubUITests/Support/`) on every audited screen that fails on an empty label, a label
  that looks like an identifier, "·", isolate marks, an ISO date or an emoji; a button whose label does not start with
  its visible text; a screen with no header. `assertReach` thresholds: 44 pt everywhere, 24 pt on the week grid, 56 pt
  in the treatment flow and camera.
- **Settings matrix**: new DEBUG launch hooks `-uiBoldText`, `-uiButtonShapes`, `-uiCrossFade`, `-uiDimFlashing` next
  to `-uiIncreaseContrast`, `-uiReduceMotion`, `-uiDark` and P3's `-uiDifferentiateWithoutColor`
  (`SupportFiles/LaunchOptions.swift`, `View+UITesting.swift`). One `CommonTasksAccessibilityUITests` runs T3, T4, T5,
  T7 and T9 under each hook using only taps, typing and menus (no swipe, drag or long press: what Voice Control, Switch
  Control and Dwell can do), in `en` in the Full plan and `ar` weekly.
- **Keyboard**: `typeKey` tests for the shortcuts, Return and Escape in sheets.
- **Contrast**: enhanced thresholds for the increased pairs; APCA report; color-vision simulation of status pairs; web
  focus ring; e-mail palettes light and dark.
- **Lint and grep**: P5 adds the font-size SwiftLint rule. A `scripts/check-accessibility.sh` (like
  `check-privacy.sh`, run in `test.sh fast`) fails when: a file has `.onMove` without `ReorderActions`; `swipeActions`
  without a context menu or named action; a custom `ToggleStyle` in `Screens/`; a sound API without a visual twin;
  `.opacity(` on `Text`; `accessibilityLabel(Text(verbatim:` built with "·".
- **Web**: axe as today plus a `forcedColors: 'active'` run; focus-not-obscured tab walk; Guidepup virtual screen
  reader in Vitest; the readability report; axe on `/accessibility`; the 11-minute hold test.
- **E-mail**: Vitest renders every template in 14 languages and runs axe-core; asserts `lang`/`dir`, wrapper roles,
  `color-scheme` meta, no URL-as-link-text in HTML, minimum 14 px.

### Human pass on a device (to add to docs/14-HUMAN-TASKS.md as one task, "H23 Accessibility device pass", before external TestFlight)

1. VoiceOver: the rotor order of `docs/agent-notes/accessibility-audit.md` section 3 plus the new rotors (Visits,
   Free times, Needs your answer, Flagged clients) in `en` and `pt-BR`.
2. Voice Control with "Show names" and "Show numbers" on T3, T4, T5, T9, in `en` and `pt-BR`.
3. Switch Control (item and point scanning) on T4 and T9; an Undo toast is still there when the scan reaches it.
4. Full Keyboard Access with a Bluetooth keyboard on T3, T4, T7.
5. AssistiveTouch with Dwell on T4 (Eye Tracking if the iPhone has it).
6. Bold Text, Show Borders, Smart Invert, Grayscale, Reduce Transparency, Prefer Cross-Fade: one look at Home,
   Calendar week, a client and the treatment flow with each.
7. Assistive Access with the full-screen key: T3, T4, T8 fit and work.
8. Accessibility Reader and Speak Screen on Legal, a record and Help; Guided Access on the before/after view.
9. Nitrile gloves: T4, T5 and the treatment flow with a photo; each result is felt.
10. Booking e-mails in Apple Mail (light and dark) with VoiceOver and in the Gmail app in dark mode.
11. The booking page on iPhone Safari with VoiceOver and with Zoom at 200 %. A braille display and Windows (NVDA,
    contrast themes) only if one is at hand; the automated checks cover them otherwise.

## 5. Implementation plan

Rules for every slice: its own worktree and simulator, one owner per file set, tests with the code, `fast` and
`smoke` before merge, DESIGN.md "Accessibility" updated in the same change. Copy: every new visible or spoken string
(labels, input labels, rotor names, hints, toasts, statement, e-mail preheaders) is drafted as keys by the slice, written
in English by **bellohub-copywriter**, adapted to each of the 14 localizations by **bellohub-translator** (Voice Control
names per language are the translator's decision), then `check-strings.sh`. At most 5 agents at once, counting the
toast and parity work.

### Wave 5, before launch

**Round 1 (5 agents, no shared files)**

| Slice | Content | Owns | Size | Copy |
|---|---|---|---|---|
| T | The toast system (docs/plans/toasts.md) with P1 announcements and focus, plus from here: the `FeedbackKind` haptic table and the assistive-technology lifetime rule; Undo actions for the reversible results | `DesignSystem/` toast files, the screens the toast plan names | per toast plan + S | toasts, Undo labels |
| D | DesignSystem settings: P3 (Differentiate Without Color), P5 (icons scale, lint rule), P7 (Large Content Viewer), P11 (Smart Invert, extended to the brand mark) and from here Bold Text, Show Borders (Button Shapes), Prefer Cross-Fade, Dim Flashing Lights, the dot pulse budget, enhanced Increase Contrast tokens (with the web tokens), APCA report, color-vision test, `SpokenLabel` and spoken durations, the new launch hooks, the Assistive Access full-screen key | `DesignSystem/` (except toast files), `SupportFiles/LaunchOptions.swift`, `View+UITesting.swift`, `Config/App.xcconfig` (or a partial Info.plist if Xcode does not take `INFOPLIST_KEY_` for it), `BelloHubTests/DesignSystem/`, `web/scripts/gen-tokens.ts`, `check-contrast.ts` | M-L | few (spoken units come from the system) |
| A | Test infrastructure: P2 (full audit, `assertReach`), P9 (deeper large text), the label sweep, the header check, the 24/44/56 pt thresholds, `CommonTasksAccessibilityUITests`, `scripts/check-accessibility.sh`. It writes the findings list for round 2 and does not fix screens | `BelloHubUITests/`, `scripts/` | M | none |
| W | Web and e-mail beyond AA: forced colors, scroll padding and its test, reduced transparency, the help slot, hold copy and the 11-minute test, focus-ring contrast, Guidepup virtual screen reader, readability report; e-mail roles, preheader, dark mode, descriptive links, 14 px, axe on e-mails | `web/src/styles`, `web/src/components`, `web/test`, `web/scripts` (except contrast and tokens), `firebase/functions/src/messaging` | M | hold line, preheaders, link texts |
| S | Statement and labels: `/accessibility` page in 14 localizations (route and text only), the Help row "Accessibility feedback", the evidence matrix and the 7 labels in `docs/store/README.md`, H23 in docs/14, the decisions of section 6 as D-rows in docs/02 | `web/src/routes` new route, `web/src/legal`, `Screens/Help/`, docs | S-M | statement, Help row, mail template |

**Round 2 (after T and D are merged; up to 5 agents, split by screen so no file has two owners)**

| Slice | Content | Size | Copy |
|---|---|---|---|
| M | Motor and voice: `ReorderActions` in the 7 reorderable lists and Quick access, P4 (Voice Control names) and P6 (custom actions and values), swipe twins in context menus, keyboard shortcuts and default/cancel actions, week-grid 24 pt, glove-size targets in the treatment flow, recovery phrase paste | M | Move up/down, shortcut titles, input labels in 14 languages |
| V | VoiceOver navigation: rotors on Home, Calendar, Alerts, Clients and the profile; calendar column containers and time order; `.textSelection` on long text; `SpokenLabel` adopted in the composed labels | M | rotor names, day summaries |
| F1, F2 | Fixes from A's findings, split by tab (F1 Home, Calendar, Alerts; F2 Clients, records, More, onboarding), each also proving the lock keeps an open sheet's text | M each | as found |

**Round 3**: `test.sh full` and `check-warnings.sh` once, H23 by the owner, the fixes from H23, then the labels are
created through the App Store Connect API and published when the owner says yes.

### After launch (v1.1 and later)

1. App Shortcuts, Siri and Vocal Shortcuts for the salon (M).
2. The accessible HTML twin of the client's copy (M).
3. APCA from report to gate, if WCAG 3 settles on it; Guidepup VoiceOver nightly on macOS (S each).
4. An `AssistiveAccess` scene with three tasks, only if a professional or a supporter asks (L).
5. Voice capture (when D53 lifts) ships with live on-screen text and works with Live Captions (part of that feature).
6. Sessions with disabled professionals and clients (COGA's first recommendation), if the owner funds them (question 3).

## 6. Questions (money, legal, accounts) and the decisions taken

### Questions for the owner

1. **EAA reading (legal; flag, no action needed before launch).** The European Accessibility Act applies to services
   provided to consumers after 28 June 2025, including "e-commerce services": services "provided at a distance,
   through websites and mobile device-based services ... at the individual request of a consumer with a view to
   concluding a consumer contract" (Directive 2019/882, Art. 2(2)(f) and 3(30)). My reading:
   - **The app** is sold to professionals for their business; they are not "consumers" (Art. 3(22)), so the app is
     outside the service rules.
   - **The booking page and its e-mails** conclude a consumer contract (an appointment) at a distance, so they look like
     an e-commerce service. The service provider is the professional, and nearly every one is a microenterprise
     (fewer than 10 persons and turnover or balance sheet up to EUR 2 million), which Art. 4(5) exempts from the service
     requirements.
   - If a regulator saw **Bello Hub's operator** as the provider of the page, the exemption would depend on the
     operator's own size. It holds while the operator is a microenterprise and ends once it grows past that.
   - Member states transpose the Act differently, and EN 301 549 V4.1.1 (WCAG 2.2 based) was published in 2026 but may
     not yet be cited in the Official Journal.

   What the plan does either way: build to WCAG 2.2 AA plus the AAA items, and publish the statement voluntarily.
   **Question:** confirm that the operator (H17-operator) is a microenterprise today. A legal opinion can wait until
   the operator approaches 10 people or EUR 2 million, in line with D40 (legal review after sales).
2. **US, UK and Brazil (legal; flag only).**
   - US: the DOJ's 2024 web rule (WCAG 2.1 AA) binds state and local governments (Title II), not private businesses.
     Courts disagree on whether Title III covers websites. A salon is a place of public accommodation, so its booking
     page is the professional's exposure. Section 508 covers only federal procurement and does not apply.
   - UK: the Equality Act's anticipatory duty of reasonable adjustments reaches private service providers, and WCAG
     2.2 AA is the usual benchmark.
   - Brazil: LBI art. 63 requires accessible websites from companies with a seat or commercial representation in
     Brazil, but the technical rules are still pending.

   All three are met by the same standard. No decision needed, only awareness.
3. **Money: testing with disabled people.** Paid sessions with blind, low-vision, motor-impaired and dyslexic
   professionals and clients (a recruiting service or a disability organization), and optionally a paid external audit
   before the statement claims EN 301 549 conformance. Recommended after launch; budget is the owner's call.
4. **Account and publishing: Nutrition Labels.** Claude Code can create the declarations through the App Store Connect
   API with the existing App Manager key. Publishing them on the store page needs the owner's yes, in round 3.

### Decided (small and reversible, to be recorded as D-rows by slice S)

- **Implement Bold Text for the custom fonts**, not drop the promise. D34 already says so and the work is small (P11's open choice).
- **No in-app accessibility settings** that copy system ones. Apple's criteria prefer the system setting, and a second
  switch splits what she has to learn.
- **Assistive Access: full-screen key yes, dedicated scene no.** It is cheap, the layouts are adaptive, and a scene would
  be a second app with no request behind it.
- **APCA is reported, not enforced.** WCAG 3's method is undecided (APCA was removed from the 2023 draft), but it
  catches thin-text problems early.
- **AAA contrast under Increase Contrast, AA by default for secondary text.** Default secondary text at 7:1 would
  flatten the hierarchy for everyone. People who need more contrast already turn the setting on.
- **Holds and codes stay, without a visible countdown, with a promise that nothing is lost.** The hold prevents double
  booking (the essential exception), and the expiry never discards her input.
- **The unread dot pulses for at most 5 s.** It carries information (WCAG 2.2.2). The hero glow is a decorative
  background and stays as the owner approved it.
- **Week grid: 24 pt minimum blocks plus the 44 pt week list.** This meets AA and uses the "equivalent" exception for
  AAA without losing the grid.
- **Captions and Audio Descriptions are not declared.** The app has no video or audio content, and Apple says not to
  claim support without content.
- **Guided Access and Vehicle Motion Cues: nothing to build.** Both are system features that already work.

## 7. Sources

Apple
- Accessibility Nutrition Labels overview and evaluation criteria: https://developer.apple.com/help/app-store-connect/manage-app-accessibility/overview-of-accessibility-nutrition-labels ,
  VoiceOver https://developer.apple.com/help/app-store-connect/manage-app-accessibility/voiceover-evaluation-criteria ,
  Voice Control https://developer.apple.com/help/app-store-connect/manage-app-accessibility/voice-control-accessibility-evaluation-criteria ,
  Larger Text https://developer.apple.com/help/app-store-connect/manage-app-accessibility/larger-text-evaluation-criteria ,
  Dark Interface https://developer.apple.com/help/app-store-connect/manage-app-accessibility/dark-interface-evaluation-criteria ,
  Differentiate Without Color Alone https://developer.apple.com/help/app-store-connect/manage-app-accessibility/differentiate-without-color-alone-evaluation-criteria ,
  Sufficient Contrast https://developer.apple.com/help/app-store-connect/manage-app-accessibility/sufficient-contrast-evaluation-criteria ,
  Reduced Motion https://developer.apple.com/help/app-store-connect/manage-app-accessibility/reduced-motion-evaluation-criteria ,
  Captions https://developer.apple.com/help/app-store-connect/manage-app-accessibility/captions-evaluation-criteria ,
  Audio Descriptions https://developer.apple.com/help/app-store-connect/manage-app-accessibility/audio-descriptions-evaluation-criteria
- WWDC25 "Evaluate your app for Accessibility Nutrition Labels": https://developer.apple.com/videos/play/wwdc2025/224
- App Store Connect API, accessibility declarations: https://developer.apple.com/documentation/appstoreconnectapi/configuring-accessibility-declarations
- Assistive Access: https://developer.apple.com/documentation/accessibility/optimizing-your-app-for-assistive-access and WWDC25 session 238 https://developer.apple.com/videos/play/wwdc2025/238/
- Custom rotors: WWDC20 10116 https://developer.apple.com/videos/play/wwdc2020/10116/ , WWDC21 10119 https://developer.apple.com/videos/play/wwdc2021/10119/ , https://developer.apple.com/documentation/swiftui/view/accessibilityrotor(_:entries:)
- Voice Control input labels: https://developer.apple.com/forums/thread/831725 , https://www.hackingwithswift.com/articles/261/i-screwed-up-one-key-accessibility-behavior-and-now-i-m-on-a-mission-to-do-better
- Full Keyboard Access: WWDC21 10120 https://developer.apple.com/videos/play/wwdc2021/10120/ , https://developer.apple.com/forums/thread/679031
- Bold Text and custom fonts: https://developer.apple.com/design/human-interface-guidelines/typography , https://developer.apple.com/forums/thread/759013
- Prefer Cross-Fade Transitions: WWDC20 10020 https://developer.apple.com/videos/play/wwdc2020/10020/ , https://developer.apple.com/documentation/uikit/uiaccessibility/preferscrossfadetransitions
- Dim Flashing Lights: https://developer.apple.com/documentation/mediaaccessibility/flashing-lights
- Guided Access: https://developer.apple.com/documentation/uikit/uiguidedaccessrestrictiondelegate , WWDC22 10152 https://developer.apple.com/videos/play/wwdc2022/10152/
- iOS 26 features (Braille Access, Accessibility Reader): https://www.apple.com/newsroom/2025/05/apple-unveils-powerful-accessibility-features-coming-later-this-year/ , https://www.afb.org/blog/entry/ios-26-accessibility-features , https://mcmw.abilitynet.org.uk/how-to-make-reading-or-listening-to-content-easier-on-your-iphone-or-ipad-with-accessibility-reader-in-ios-26
- Eye Tracking, Vocal Shortcuts, Vehicle Motion Cues (iOS 18): https://developer.apple.com/forums/thread/759905 , https://9to5mac.com/2024/06/13/ios-18-can-perform-actions-based-on-any-voice-command-you-set/ , https://9to5mac.com/2024/07/05/ios-18-iphone-motion-sickness-feature
- Apple Design Awards: https://developer.apple.com/design/awards/2025/ , https://www.apple.com/newsroom/2025/06/apple-unveils-winners-and-finalists-of-the-2025-apple-design-awards/ , https://www.apple.com/newsroom/2024/06/apple-announces-winners-of-the-2024-apple-design-awards/ , https://www.apple.com/newsroom/2021/06/apple-announces-winners-of-the-2021-apple-design-awards/

W3C
- What's new in WCAG 2.2: https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/
- Understanding 3.3.8: https://www.w3.org/WAI/WCAG22/Understanding/accessible-authentication-minimum ; 2.2.1: https://www.w3.org/WAI/WCAG22/Understanding/timing-adjustable ; 2.5.7: https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements and technique G219 https://www.w3.org/WAI/WCAG22/Techniques/general/G219
- WCAG2ICT (WCAG 2.2 for non-web software): https://www.w3.org/TR/wcag2ict-22/
- WCAG 3 status and contrast: https://www.w3.org/standards/history/wcag-3.0 , https://adrianroselli.com/2026/04/wcag3-contrast-as-of-april-2026.html ; APCA bronze levels https://a11yreadtech.github.io/ARC/tests/bronze-simple-mode
- Cognitive accessibility (COGA): https://www.w3.org/TR/coga-usable/

Law and standards
- Directive (EU) 2019/882: https://eur-lex.europa.eu/eli/dir/2019/882/oj ; articles 2, 3, 4: https://www.legislation.gov.uk/eudr/2019/882/article/2 , https://www.legislation.gov.uk/eudr/2019/882/article/3 , https://www.legislation.gov.uk/eudr/2019/882/article/4 ; Annex V https://www.legislation.gov.uk/eudr/2019/882/annex/V
- Irish regulator's microenterprise guidance: https://www.ccpc.ie/business/enforcement/accessibility/european-accessibility-act-guidelines-for-microenterprises/
- EN 301 549 V4.1.1: https://www.deque.com/blog/en-301-549-v4-1-1-is-final-what-changed-what-it-means-and-what-you-should-do/ , https://nda.ie/news/en301549-published
- US DOJ Title II web rule: https://advocacy.sba.gov/2024/04/25/justice-department-finalizes-rule-requiring-state-and-local-governments-to-make-their-websites-accessible/
- UK Equality Act and digital: https://business.scope.org.uk/uk-law-and-digital-accessibility-what-it-means-for-your-organisation/
- Brazil LBI art. 63: https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2015/lei/l13146.htm , https://www.mpf.mp.br/o-mpf/unidades/pr-sp/noticias/mpf-exige-que-a-uniao-defina-regras-para-garantir-acessibilidade-em-sites-publicos-e-privados

E-mail and tooling
- https://email.designsystem.nsw.gov.au/development/accessibility-for-email-developers , https://resend.com/blog/6-tips-for-accessible-emails
- Guidepup: https://www.npmjs.com/package/@guidepup/playwright
