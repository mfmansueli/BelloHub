# Toasts: system design, inventory and plan (wave 5, before launch)

Status: **T1 built** (w5-toast1, cb8edbf2: contract, service, pill, host, catalog; decisions that differ from this plan are in docs/agent-notes/w5-toast1.md); **T2 built** (w5-ts2, daily work; decisions in docs/agent-notes/w5-ts2.md); **T5 built** (w5-ts5, settings and account; decisions in docs/agent-notes/w5-ts5.md); **T6 built** (w5-ts6, entry, setup, root and the seal removed; decisions in docs/agent-notes/w5-ts6.md); the rest per their slices. Plan written 2026-11-26 on branch `flow/w5-toast-plan`. Wave 5 in `docs/flows/plan.md`,
before the launch-readiness row. Decision D76 (`docs/02-DECISIONS.md`) records the choices below. Reference app:
Cue Studio (`DESIGN_PROJECT.md` "Avisos (toasts)", `ToastService`, `ToastView`, `ToastIcon`, `Palette.Toast`,
`PaletteContrastTests.theToastReadsOverAnyScreen`), adapted to Bello Hub's rules, identity and privacy.

**In one paragraph.** Today Bello Hub has no toast and posts no VoiceOver announcement for any result. It confirms
with a seal that has no words and is hidden from VoiceOver (`.confirmationSeal`, 4 uses), with full result steps
(`SuccessSeal` on 11 result screens), with an `InlineCheck` beside a label (2 places), and with label swaps ("Saved", "Copied").
68 of the inventoried actions finish silently: a sheet closes, a row vanishes, a switch saves with no word. This
plan adds one small, opaque pill near the bottom of the screen (D147) that answers what she just did, says it to VoiceOver, and
can carry one button (Undo, Try again, Open, Settings). It never names a client and never shows anything from a
record. It is used only where the screen itself does not already show the result.

Numbers (section 2): **235 actions** inventoried (one row each; a few rows group sibling controls of one screen, such
as the nine cancel-policy setters) across every folder under `BelloHub/Screens`; **114 get a toast** (14 of them with
Undo), **32 get a VoiceOver announcement only**, **89 need no toast** (the screen shows the result, a result step
celebrates it, or it is navigation). **82 silent failure points** in 75 rows: 74 failures she never sees and **8 false
successes** (the app says it worked when it did not). **7 slices**: one contract slice first, then five in parallel,
then a copy and consistency slice.

Contents: 1 System design · 2 Inventory · 3 Undo inventory · 4 Silent failures · 5 Implementation slices ·
6 Decisions and open questions.

---

## 1. System design

### 1.1 Why a custom component

iOS 26 has no public toast, snackbar or transient banner API for apps. The candidates were checked: `.alert` and
`.confirmationDialog` block and need a tap; TipKit is for teaching, not for results; a local notification is for when
the app is away, and it would reach the lock screen. So the toast is a custom component, with a comment in
`ToastPill.swift` saying why (CLAUDE.md section 4). Everything around it stays native: the system tab bar, navigation
bars, sheets, the native `ProgressView` for work under way, `.sensoryFeedback` for haptics and
`AccessibilityNotification` for VoiceOver.

### 1.2 The pill and where it sits

- **Shape:** one capsule-like rounded rectangle (`Radius.toast`, 24 pt), as wide as its words and at most the screen
  minus `Spacing.gutter` on each side (560 pt), at least 46 pt high. Content: the kind's icon (a plain 18 pt check or
  plane for done and sent, a 26 pt disc for waiting and problem, `@ScaledMetric` relative to `.subheadline`), the message (`Typography.subheadlineStrong`, new token if missing, up to
  two lines), and at most one button at the trailing end.
- **Surface: opaque, not Liquid Glass.** `ToastPalette.fill` is a graphite that stays dark in both appearances (light:
  `#1F1F1F`; dark: `#333333`, one step above `Palette.surface` so it separates from the near-black page), with an
  ivory message (`ToastPalette.ink`, `#FAFAF9`), a 1 pt rim (`ToastPalette.rim`: white 22 % on dark, stronger with
  Increase Contrast) and the two-layer neutral shadow of `Elevation.e2`. Why opaque: the pill rides over anything
  (the Home hero's orange glow, client photos in the photo viewer, the camera, the glass navigation bar); text on glass
  changes with what is under it, and CLAUDE.md asks for contrast measured at the worst point. An opaque pill gives one
  pair per appearance that a test can measure, and it looks the same with Reduce Transparency. A dark pill in light
  mode also reads as "a message from the app", not as one more card on the page. Exact values are set by the
  contrast tests in slice T1 (section 1.14).
- **Where (changed by D147, the approved prototype):** centered near the bottom, 96 pt from the bottom of the screen, so
  it clears the system tab bar (118 pt in a sheet or a cover, so it clears the one bottom button); 16 pt above the
  keyboard while it is up (`ToastPlacement`). Over a bar with two buttons it covers the upper one for a few seconds, so any toast can be swiped
  down to go (section 1.8).
- **Which screen draws it (hosts):** one `ToastHost` modifier draws the current toast. It is applied (a) once in
  `RootView`, around the stage content and **under** `PrivacyCover` and the Locked screen, so a toast is never shown
  over the privacy cover or carried across a lock; (b) on every sheet root that can raise a toast while it stays open
  (`.toastHost(inPresentation: true)`, list per slice); (c) on the three full-screen covers (two `PhotoViewerView`,
  the consent scanner). The service keeps a **stack of hosts**: only the topmost host that is on screen draws the
  pill, so a toast is never drawn half under a sheet or twice (Cue counts hosts; a stack also handles a medium-detent
  sheet over another sheet, where two hosts are visible at once).
- **Sheets that close on save:** most of Bello Hub's editors are sheets that close when she saves. Their toast is
  raised with `showOnReturn`: it waits until the host in front disappears (the sheet has gone) and then shows on the
  screen beneath, at most 1 s later. Without it the pill would appear in the sheet and slide away with it.
- **Hit testing:** only the pill takes touches; everything around it stays tappable.

### 1.3 Kinds (`ToastKind`)

Five kinds, each with its own round icon, so a glance tells what happened before the words are read. Colors follow
the identity (green only means confirmed or success, red only means attention, amber means waiting).

| Kind | Icon (disc and glyph) | Means | Example (English draft) |
|---|---|---|---|
| `done` (default) | plain ivory check (`CheckShape`, the seal's own check) | What she did is done, here on her iPhone | "Archived", "Service deleted" |
| `sent` (Bello Hub) | plain ivory `paperplane.fill` | Done, and it left the iPhone: the booking page or the client was told | "Approved · the client gets an e-mail" |
| `waiting` (Bello Hub) | amber disc, `clock` | Saved here; it goes to the booking server when she is back online (the outbound queue) | "Saved · it goes out when you're online" |
| `problem` | coral disc, `exclamationmark` | Nothing happened, or only part, and why | "Couldn't save that change" |
| `working` | the native `ProgressView`, tinted `ToastPalette.action` | Work under way; its result takes its place in the same pill | "Preparing your export…" |

Why the two Bello Hub kinds: the app is offline-first and many actions reach a client. "Did she hear about it?" and
"is it still waiting on the network?" are the two questions a solo professional asks after a tap, and the
`SyncNoticeBanner` answers the second one only on Home and Calendar. No `cue` kind (Cue's AI kind): v1 has no AI
(D53, D69); wave 6 can add one.

### 1.4 Icon motion (once, on arrival)

All decided by a pure `ToastMotion` (DesignSystem/Motion), driven by `MotionPolicy`, tested like `MotionChange`:
- **Pill:** enters with a fade and an 8 pt drop from above (`Motion.ease(0.28)`), leaves with a 0.2 s fade, so a new
  toast taking its place never crosses it in flight.
- **Disc:** grows from 50 % with the seal's one overshoot (`Motion.soft()`, allowed because it is a success circle
  for `done` and `sent`; `Motion.ease` for the others), 0.32 s after a 0.05 s delay.
- **done:** the check draws in 0.3 s from 0.2 s (`CheckShape` trim, as `InlineCheck`).
- **sent:** the plane slides 6 pt in the reading direction and fades in (`Directional`, so it flies leftwards in
  Arabic), from 0.15 s, 0.3 s.
- **waiting:** the clock settles with a 30° turn of the symbol (`.symbolEffect(.rotate)` once), from 0.2 s.
- **problem:** the "!" shakes, pinned at its foot: -12°, 9°, -4°, 0° over 0.4 s from 0.2 s.
- **working:** the system spinner; when the work ends, the result's icon arrives in its place and the words cross-fade.
- Everything is over by about 0.65 s. Reduce Motion: the pill fades in 0.2 s and the icons arrive still and finished
  (the spinner stays, it is the system's). `-uiTesting`: no motion at all. Low Power Mode changes nothing (one-shot,
  not ambient).

### 1.5 Haptics

One mapping in a pure `ToastFeedback.haptic(for:endsWork:)`, played by the host with `.sensoryFeedback` at the moment
the glyph lands (0.2 s after arrival):
- `done`, `sent`, `waiting`: `.success` (DESIGN.md: every Bello Hub confirmation has the success haptic).
- `problem`: `.warning`.
- `working`: none; the result that ends it plays its own.
- An `announce` (VoiceOver only, section 1.9) plays a haptic only when the caller asks (the in-place "Copied" gets
  `.success`, which today only Account's copy has).
The press haptic of `BelloButtonStyle` stays; the toast's haptic is the result's, not the tap's.

### 1.6 How long it stays (`ToastTiming`, pure, tested)

| Toast | Stays |
|---|---|
| `done`, `sent`, `waiting` without a button | 3 s |
| `problem` without a button | 4.5 s |
| any toast with a button | 6 s (she may be holding a brush or wearing gloves) |
| message longer than 60 characters in the current language | +1.5 s |
| VoiceOver on and a button | at least 12 s (she hears it, then swipes to the button) |
| `working` | until its result or `endWorking`; never more than 60 s |
| `-uiToastHold` (DEBUG launch argument) | 60 s, so a UI test can read it and tap its button |

WCAG 2.2.1 (timing): a toast button is never the only way to do what it offers. Every Undo has a lasting path (the
15-minute "Undo completion" link, Restore in Archived, "Bring back" in Set aside, the day off added again), and every
"Try again" repeats a control that is still on screen. That is a design rule, checked per row in section 2.

### 1.7 One at a time, replacement and waiting

No queue (Cue's reasoning holds: a queue makes an Undo undo something older than she thinks):
- `show`: the answer to what she just did. It takes the place of whatever is up. The replaced toast's button is gone,
  which is safe because of the rule above.
- `showOnReturn`: the same, after the sheet or cover in front of the host closes (section 1.2).
- `showResult`: what came of work that took a while (an export, a publish after her change, an import). It never takes
  the place of a toast with a button; it waits until that one goes. Only the newest waiting result is kept.
- `showWorking` returns the pill's id; `finish(_:with:)` turns that pill into the result (same pill, new icon, words
  cross-fade, the result's haptic); `endWorking` lets it go when there is nothing to say. A toast from another action
  comes in its own pill and never reads as the end of the work.
- The same message and kind again while it is up only restarts its time (no new pill, no second haptic).
- `clear()` drops the toast, the waiting result and every button closure. Called when the app goes to the background,
  locks or signs out (`RootView` stage changes), so nothing appears minutes later over another screen and no Undo
  outlives its context.

### 1.8 The one button

- At most one button, from a closed list (`ToastAction.Title`, an option enum with localized labels): **Undo**,
  **Try again**, **Open** (go to the thing just made, for example the moved visit), **Settings** (a system
  permission). No second button: Bello Hub has no case for one (Cue's "Change" belongs to its editor).
- Style: a small capsule in `ToastPalette.action` with the `ToastPalette.onAction` label (the app's primary orange as
  the dark appearance draws it, in every appearance, because the pill is always graphite; w5-axd: `Palette.action`
  turns deep burnt orange under light Increase Contrast, 2.3:1 on graphite), 32 pt high inside a 44 pt target. One primary per screen still holds: the toast floats above the
  screen and leaves.
- A tap on the button runs it and dismisses the toast. A tap on the words dismisses a toast without a button; a toast
  with a button ignores taps on its words (a tap meant for the button beneath never throws an Undo away). A swipe down
  dismisses any toast.
- **Undo only where it is true:** the inverse exists in code, the client has not been told, and it runs at once (the
  Undo inventory, section 3). Undo is never offered for something a client was told, a legal deletion, or a merge.

### 1.9 VoiceOver

- Every toast posts `AccessibilityNotification.Announcement` with high priority
  (`AttributedString` with `accessibilitySpeechAnnouncementPriority = .high`), text "message, button" ("Archived,
  Undo"). After a sheet closes the announcement waits for the host change (`showOnReturn`), so the system's focus move
  does not cut it.
- Focus is never moved to the toast (it would pull her away from where she works). The pill is one element with the
  button as a separate element after it; `.accessibilityAction(.escape)` (two-finger scrub) dismisses it.
- Durations with a button go to at least 12 s with VoiceOver on; the lasting path (section 1.6) covers the rest.
- `announce(_:)`: a VoiceOver-only result for changes the screen shows in place (a "Copied" label, a row that changes
  state, a result step). This is how the 2.10 and 2.11 accept, the label swaps and the result steps stop being silent
  for VoiceOver users. Result steps with a `SuccessSeal` post `ScreenChanged` with their title instead.
- Considered and dropped: Magic Tap for Undo (not discoverable, and it would conflict with a screen's own primary).

### 1.10 Privacy: what a toast may say

The toast is in the app only (never a notification, never the lock screen), but it rides over the next screen after a
sheet closes, it can land while she shows her screen to the client in the chair, and it can be screen-recorded.
Decided (D76):
- **No client name, ever**, and no initials, phone, service name, time or price. The screen it lands on already shows
  who and when; Undo does not need a name because it undoes the last thing. It also matches the generic lock-screen
  rule (D67) and keeps a toast about one client from appearing over another client's record.
- **Nothing from a record:** no allergy, reaction, product, consent state, health answer, note, reason or message text.
  For sensitive items the toast names only the kind of thing in the plainest word ("Saved", "Photo saved", "Note
  saved", "Document added").
- **Counts are fine** ("3 clients imported"), and the only allowed string arguments are counts. A test checks it
  (`ToastStringsTests`: every `toast.*` key has no `%@`).
- **Secrets never:** the backup key's words, codes and links are never in a toast; copying them is not offered anyway.
- **Organizer, not clinical:** no toast judges or advises ("Reaction logged", never "Reaction looks mild").
- Toasts are not hidden while the screen is captured (they carry nothing sensitive by the rules above).

### 1.11 Reduce Motion, Reduce Transparency, Increase Contrast, dark

- Reduce Motion: section 1.4 (fade only, still icons, spinner stays).
- Reduce Transparency: nothing changes; the pill is already opaque.
- Increase Contrast: `ToastPalette` has `lightIncreased` / `darkIncreased` values for the rim and the discs; the
  message is ivory on graphite in every case.
- Dark: the fill steps up to `#333333` so the pill does not melt into `Palette.bg` (`#0E0E0E`); the rim carries the
  3:1 edge.

### 1.12 Large text

- Up to `.xxxLarge`: one row, the message up to two lines (never cut: `.fixedSize(horizontal: false, vertical: true)`,
  `minimumScaleFactor(0.9)` only), while the message keeps a column of at least 140 pt (scaled with the text) beside
  the button; a longer button on a narrower pill puts the button under the message as at the accessibility sizes
  (SNAP-1: German "Erneut versuchen" at xxxLarge on an SE left the message 70 pt and broke "Angaben").
- Accessibility sizes (AX1 to AX5): a toast with a button gives the message the whole width with no line limit and puts
  the button under it, trailing (the Cue fix for German, "Look auf…" at AX sizes on an SE). A toast without a button
  just wraps.
- The pill's height is capped at a third of the screen; copy is short (English master at most 40 characters, rule for
  the copywriter), so the cap is a safety net, not a layout.
- Words never break in the middle (the owner's rule from 2026-10-12): the message uses the normal line breaking, no
  hyphenation forced; `LocalizationScreenshotUITests` gets a toast screen (T7).

### 1.13 Right-to-left and the fourteen localizations

- Leading and trailing only: in Arabic the icon is on the right, the button on the left; the plane flies leftwards
  (`Directional`); the pill's vertical motion needs no mirroring.
- No names, phones or times inside the words, so no `BidiIsolate` is needed; counts use the String Catalog plurals
  (six forms in Arabic).
- Keys `toast.<feature>.<event>` with an English default value, every key in all fourteen localizations in the same
  change (es-419 and en-GB derived by `scripts/derive-locales.py`), written by `bellohub-copywriter`, language
  decisions by `bellohub-translator`.

### 1.14 Contrast pairs to test (`ToastContrastTests`, Swift Testing, four appearances each)

| Pair | Minimum |
|---|---|
| `ToastPalette.ink` (message) on `ToastPalette.fill` | 4.5:1 |
| `Palette.onAction` (button label) on `Palette.action` | 4.5:1 (already in `PaletteContrastTests`; repeated here for the toast's size) |
| `Palette.action` (button capsule) on `ToastPalette.fill` | 3:1 |
| each disc (`done`, `sent`, `waiting`, `problem`) on `ToastPalette.fill` | 3:1 |
| each glyph on its disc | 3:1 |
| spinner tint (`Palette.action`) on `ToastPalette.fill` | 3:1 |
| `ToastPalette.rim` composited on the fill, against `Palette.bg`, `Palette.surface`, `Palette.sunken` | 3:1 |
| rim against the worst surfaces it rides on: `HeroPalette.gradientStart` (Home hero), black (photo viewer, camera) | 3:1 |

The pill is opaque, so the text pair is the same over glass, photos and the hero; that is the reason for the opaque
fill (section 1.2), and the test is the proof.

### 1.15 Architecture and API

Layer by layer (CLAUDE.md section 2; nothing depends upward):

| File | Layer | What |
|---|---|---|
| `Models/Feedback/ToastKind.swift` | Models | the five kinds |
| `Models/Feedback/ToastAction.swift` | Models | `Title` enum (undo, tryAgain, open, settings; localized labels) and the `@MainActor` closure |
| `Models/Feedback/Toast.swift` | Models | one toast: id (the pill), message, kind, action, duration |
| `Models/Feedback/ToastTiming.swift` | Models | pure durations (section 1.6) |
| `Managers/Feedback/ToastService.swift` | Managers | `@MainActor @Observable final class`, shared state; posts the announcement through an injected announcer (tests pass a recorder) |
| `DesignSystem/Components/Toast/ToastPill.swift` | Design System | the generic pill: a `Glyph` enum, the message, an optional button label and closure; knows nothing of the service |
| `DesignSystem/Components/Toast/ToastGlyph.swift` | Design System | the round icon and its one gesture |
| `DesignSystem/Tokens/ToastPalette.swift` | Design System | the toast's own colors (area namespace, like `HeroPalette`) |
| `DesignSystem/Motion/ToastMotion.swift` | Design System | the transition and gesture timings, from `MotionPolicy` |
| `Screens/Shared/Toast/ToastHost.swift` | Views | reads the service from the environment, maps `ToastKind` to `ToastPill.Glyph`, plays the haptic, registers in the host stack |
| `Screens/Shared/Toast/Support/ToastFeedback.swift` | Views support | pure kind-to-haptic mapping |

Why the service is in `Managers/` and not `DesignSystem/`: view models call it, and view models may depend on Models
and Managers only; the Design System never knows a Manager. It needs no protocol: it is the app's own state, not an
external resource (the announcer it posts through is injected, so tests need no fake).

```swift
@MainActor @Observable final class ToastService {
    private(set) var current: Toast?
    func show(_ message: String, kind: ToastKind = .done, action: ToastAction? = nil)
    func showOnReturn(_ message: String, kind: ToastKind = .done, action: ToastAction? = nil)
    func showResult(_ message: String, kind: ToastKind = .done, action: ToastAction? = nil)
    @discardableResult func showWorking(_ message: String) -> Toast.ID
    func finish(_ work: Toast.ID, with message: String, kind: ToastKind = .done, action: ToastAction? = nil)
    func endWorking(_ work: Toast.ID)
    func announce(_ message: String, haptic: Bool = false)   // VoiceOver only, no pill
    func dismiss()
    func clear()                                            // background, lock, sign-out
    // hosts (ToastHost only)
    func hostAppeared(_ id: UUID); func hostDisappeared(_ id: UUID); var topHost: UUID? { get }
}
```

Wiring: `RootView` creates it as `@State` (from `AppDependencies`), injects it with `.environment(toasts)` next to the
other app-session services, so every sheet and cover inherits it; `.toastHost()` goes on the stage content under
`PrivacyCover`; `.onChange(of: scenePhase)` and the stage change call `clear()`. View models get it through `init`
from the outer view, like the other services (`FollowUpsView` pattern); tests pass a real `ToastService` with a
recording announcer. Services never call it: a toast answers her own action, so only view models and views raise
one. The one exception is the publish-failure toaster (T5), a screen-level observer of `PublishingService` that shows
a `problem` only for a publish her own change started.

### 1.16 What stays, what goes

| Today | Decision | Why |
|---|---|---|
| `.confirmationSeal` (FollowUps "I sent it", 2.10 Approve, 2.11 Accept, 2.9 Send) and `ConfirmationSealModifier` | **Replace, then delete the modifier** | It has no words and is hidden from VoiceOver. Follow-ups gets a `done` toast (with Undo where `restore` exists), shown only after the save succeeds (today the seal plays before it, a false success). 2.10 and 2.11 already show the result on screen (notice and next steps): they get `announce` with the success haptic. 2.9 Send opens WhatsApp and the row says "Send again": `announce` only, and the false success (marked sent when only the share card opened) is fixed |
| `SuccessSeal` on result steps (visit Saved, Booking confirmation, Reschedule, Cancel, No-show, Block time done and removed, Incident saved, Export ready and shared, Import result, Onboarding Ready, Account deleted) | **Keep** | They are celebrations with the next step on them (Book return, Send aftercare, Message). A toast on top would repeat them. They gain a `ScreenChanged` announcement of their title (T6) |
| `InlineCheck` (client message "Opened in WhatsApp", booking confirmation send) | **Keep** | In place, beside the words that say it; the sheet stays open. They gain `announce` |
| `InlineCheck` in New client's Save | **Remove** | The sheet closes in the same frame, so it is never seen; the new profile that opens is the result. Keep the success haptic (as Edit client has) |
| "Saved" / "Copied" label swaps (Account, Language, Workplace, WhatsApp, Share link, Quick reply editor, Plan, Copy link) | **Keep** | In place; add `announce` and the success haptic where it is missing |
| `OfflineBanner`, `SyncNoticeBanner` | **Keep** | They describe a lasting state, not an event. The `waiting` toast covers the moment she acts offline on a screen without the banner |
| 15-minute "Undo completion / no-show / cancellation" links (WORK-06) | **Keep** | The lasting path behind the toast's Undo (section 1.6). The toast's Undo calls the same `AppointmentService.reopen` |
| `ErrorNotice` / `InlineNotice` errors | **Keep for loads and for forms that stay open** (she has to fix something there) | Errors from rows, swipes, menus and autosave controls become a `problem` toast, because their notice sits at the top of a list she may have scrolled away from, or nowhere |

### 1.17 When to toast (the rule each slice applies)

1. The action finished and **the screen she lands on does not show it** (a sheet closed, a row left, a switch saved, a
   card vanished): `done` / `sent` / `waiting`.
2. The action failed and the place that would show the error is not in view, or there is none: `problem`, with Try
   again when repeating is safe.
3. The screen shows the result in place: no pill, `announce` for VoiceOver.
4. A result step or celebration covers it: nothing new (the step announces itself).
5. Navigation, form state and pickers: nothing.
6. Inbound events (a booking arrived, a client sent a form) are never toasts: they are Alerts and notifications.
7. Undo only per section 3.

### 1.18 UI-test hooks

- Identifiers: `toast.message.<kind>` on the message element (`toast.message.done`, `toast.message.problem`, …), so a
  test asserts the kind without reading text; `toast.action` on the button. Never on a container (DESIGN.md rule).
- `-uiToastHold` (in `LaunchOptions`, DEBUG only): every toast stays 60 s; tapping the words still dismisses.
- `-uiTesting` keeps working: no motion, the pill appears and goes at once.
- A shared helper in `BelloHubUITests` (`// MARK: - Helpers`): `waitForToast(_ kind:)` and `tapToastAction()`, waiting
  on `waitForExistence`, never `sleep`.
- The Design Catalog (DEBUG) gets a Toasts section with every kind, with and without a button, for screenshots in the
  fourteen localizations, AX5 and dark.

---

## 2. Inventory: every action where feedback matters

Walked: every View and ViewModel in every folder under `BelloHub/Screens` and
`docs/flows/` (README, plan, backlog, daily-work, clients, business-settings, home-and-alerts, entry-and-account,
journeys, client-web). Paths are under `BelloHub/Screens/` unless they start with `Managers/`, `Models/` or
`firebase/`.

How to read the columns:
- **Today**: what she gets now. **SILENT** = it finishes with no visible confirmation. **SILENT FAIL** = a failure she
  never sees. **FALSE SUCCESS** = the app says it worked when it did not.
- **Toast**: the kind (`done`, `sent`, `waiting`, `problem`, `working`), `announce` (VoiceOver only, section 1.9) or
  `none` with the reason. "done / problem" = done on success, problem on failure. **(return)** = `showOnReturn`,
  because a sheet closes.
- **Text intent**: an English draft for `bellohub-copywriter`, not final copy. The copywriter writes the master,
  `bellohub-translator` the thirteen others.
- **Button · Undo**: the one button, and for Undo whether it is truly possible in the code and for how long.
- **Haptic**: from the kind (section 1.5): success, warning, or none.
- **Name**: no row names a client, a service, a time or anything from a record (section 1.10); the column is left out
  because every row would say "no".

### 2.1 Daily work: Calendar, Appointments, Visits to close, visit form, records

| ID | Screen | Action | Where | Today | Toast | Text intent | Button · Undo | Haptic |
|---|---|---|---|---|---|---|---|---|
| W01 | Calendar | Long-press a visit, Reschedule or Cancel | `Calendar/Day/VisitBlock.swift:51-57`, `Day/VisitListRow.swift:34-40` | opens a sheet | none (navigation) | | | |
| W02 | Calendar | Tap a blocked band | `Calendar/CalendarContentView.swift:276-279` | opens Block time; a block that is gone does nothing (SILENT FAIL `:277`) | problem | "This time isn't blocked anymore" | | warning |
| W03 | Block time | Block time / Block and cancel N visits | `Calendar/BlockTime/BlockTimeContent.swift:213`, `BlockTimeViewModel.swift:233-269` | done step with SuccessSeal, cancelled and kept lists | none (result step). Fix: in edit mode the new block is written before the old one is removed (`:243-245`), so when only the removal fails "Nothing was changed" is wrong | | | |
| W04 | Block time | Remove block (edit mode) | `BlockTimeContent.swift:73-87, 226-236`, VM `:278-290` | "removed" view with SuccessSeal | none (result step) | | | |
| W05 | Block time done | Tell a cancelled client | `BlockTime/BlockTimeDoneView.swift:66`, VM `:303-317` | row "Opened"; FALSE SUCCESS when only the share card appeared (`:315`); a missing client does nothing (SILENT FAIL `:304`) | announce / problem | "Chat opened" / "Couldn't open the chat" | | success / warning |
| W06 | Blocks list | Open a row, "+" | `Calendar/BlockList/BlockListContent.swift:35, 62, 84` | navigation | none | | | |
| W07 | New appointment | Book / Book anyway | `Calendar/NewAppointment/NewAppointmentContent.swift:260`, `NewAppointmentViewModel.swift:212-240` | confirmation step with SuccessSeal; booking-page registration errors hidden (SILENT FAIL `:253, 263-265`) | none (result step). Fix: the confirmation step says when the page registration waits or failed (a line, not a toast) | | | |
| W08 | Booking confirmation | Send by WhatsApp / Messages | `BookingConfirmationView.swift:173, 185`, `NewAppointmentViewModel+Messages.swift:41-56` | InlineCheck + "WhatsApp is open"; no selected client does nothing (SILENT FAIL `:42, 51`) | announce / problem | "WhatsApp is open" / "Couldn't open the chat" | | success / warning |
| W09 | Booking confirmation | Share | `BookingConfirmationView.swift:198-206` | system share sheet | none (the system sheet answers) | | | |
| W10 | New appointment | Cancel a half-filled form | `NewAppointmentContent.swift:76` | closes, the form is lost (SILENT) | none (needs a discard dialog: backlog, daily-work.md:109) | | | |
| W11 | New appointment | New client, then selected | `NewAppointmentContent.swift:312-315`, VM `:274-282` | the card selects her; `try?` (`:275`) | none (the card shows her) | | | |
| W12 | Reschedule | Confirm new time | `Calendar/Reschedule/RescheduleContent.swift:195-201`, `RescheduleViewModel.swift:179-203` | "Moved" step with SuccessSeal | none (result step); offline, the step says it waits | | | |
| W13 | Appointment | Mark completed (record exists) | `Appointments/AppointmentContentView.swift:340`, `AppointmentViewModel.swift:138-152` | chip changes, undo link appears (SILENT for VoiceOver) | announce | "Marked completed" | (the Undo link is on screen) | success |
| W14 | Appointment | Mark completed (no record) | `AppointmentContentView.swift:45-54` | dialog Register now / Later | none (the dialog leads) | | | |
| W15 | Appointment | Undo completion / no-show / cancellation | `AppointmentContentView.swift:347, 361`, VM `:160-181` | chip back to booked (SILENT); a late tap gets an alert | announce; sent for a link visit's cancel; problem for a late tap (replaces the alert) | "Reopened" / "Reopened · the client gets an e-mail" / "This can only be undone right after the change" | | success / warning |
| W16 | Appointment | She confirmed | `Appointments/Components/AppointmentReminderRow.swift:44`, VM `:209-217` | row says "Confirmed" | announce | "Marked as confirmed" | | success |
| W17 | Appointment | I sent it (reminder) | `AppointmentReminderRow.swift:47`, VM `:191-201` | reminder line changes | announce | "Marked as sent" | | success |
| W18 | Appointment | Keep current time (refused move) | `Appointments/Components/MoveRefusedNotice.swift:58`, VM `:224-236` | notice disappears (SILENT) | done | "Kept at the current time" | | success |
| W19 | Appointment | Retry manual booking | `AppointmentContentView.swift:211-216` → `Managers/Messaging/ClientLinkService.swift:104-106` | nothing; the queue's outcome is never shown (SILENT FAIL) | working → sent / waiting / problem | "Adding it to your booking page…" → "On your booking page" / "It goes out when you're online" / "Couldn't add it to your booking page" | Try again (problem) | success / warning |
| W20 | Appointment | Send health form, pre-visit checks, Register now or later | `AppointmentContentView.swift:48-50, 240-261` | navigation, sheets | none | | | |
| W21 | Edit appointment | Save | `Appointments/Edit/EditAppointmentContent.swift:63`, `EditAppointmentViewModel.swift:159-186` | sheet closes (SILENT); a manual visit is re-queued silently (`:170-172`) | done (return); sent for a link visit (`firebase/functions/src/owner/updateBookingByOwner.ts:90` e-mails); waiting offline | "Saved" / "Saved · the client gets an e-mail" / "Saved · it goes out when you're online" | | success |
| W22 | Before you start | Mark completed (then Register now / Later, or with a record) | `Appointments/BeforeYouStart/BeforeYouStartContentView.swift:251`, `BeforeYouStartViewModel.swift:121-143` | sheet closes (SILENT) | done (return) | "Visit completed" | **Undo**, 6 s: `AppointmentService.reopen`, local only (closing sends nothing, `Models/Inbox/LinkVisitChange.swift:11`); the 15-min link stays | success |
| W23 | Before you start | Send health form | `BeforeYouStartContentView.swift:112-120` | message sheet | none | | | |
| W24 | Cancel | Cancel appointment | `Appointments/Cancel/CancelAppointmentContentView.swift:200`, `CancelAppointmentViewModel.swift:114-138` | done step with SuccessSeal, chat or share card | none (result step) | | | |
| W25 | No-show | Mark no-show | `Appointments/NoShow/NoShowMarkContentView.swift:161`, `NoShowMarkViewModel.swift:121-143` | done step with SuccessSeal | none (result step) | | | |
| W26 | No-show history | Forgive one | `Appointments/NoShow/NoShowHistoryContentView.swift:145`, `NoShowHistoryViewModel.swift:102-114` | chip changes after reload (SILENT for VoiceOver) | announce | "Forgiven" | | success |
| W27 | No-show history | Start the count again | `NoShowHistoryContentView.swift:33-41`, VM `:121-137` | notice "reset done"; repository guard does nothing (SILENT FAIL `:122`) | announce / problem | "Count starts again" / "Couldn't start the count again" | | success / warning |
| W28 | No-show history | Retry online booking | `NoShowHistoryContentView.swift:80`, VM `:140-153` | status note; no phone does nothing (SILENT FAIL `:151`) | problem (no phone) | "Add a phone number first" | | warning |
| W29 | Running late | Tell a client | `Appointments/RunningLate/RunningLateContentView.swift:134`, `RunningLateViewModel.swift:106-123` | row "Opened" whatever the outcome (FALSE SUCCESS `:121`) | announce | "Chat opened" | | success |
| W30 | Treatment plan | Save plan | `Appointments/SessionPlan/SessionPlanContentView.swift:201`, `SessionPlanViewModel.swift:197-235` | label "Saved" or bar "Book session n"; store guard does nothing (SILENT FAIL `:223`) | announce / problem | "Plan saved" / "Couldn't save the plan" | | success / warning |
| W31 | Treatment plan | Finish, Stop, Resume | `SessionPlanContentView.swift:112-161`, VM `:206-214` | status notice changes | announce | "Plan finished" / "Plan stopped" / "Plan resumed" | (Resume is on screen) | success |
| W32 | Message client (3.6) | Open WhatsApp / Share | `Appointments/Message/MessageClientContentView.swift:233`, `MessageClientViewModel.swift:171-188` | "WhatsApp is open" or share card; text guard (SILENT FAIL `:177`); `try? markReminderSent` (SILENT FAIL `:186`) | announce / problem | "WhatsApp is open" / "Couldn't open the chat" | | success / warning |
| W33 | Visits to close | Mark completed | `Shared/Agenda/ToClose/VisitsToCloseContent.swift:75`, `VisitsToCloseViewModel.swift:35-45` | card leaves (SILENT) | done | "Visit completed" | **Undo**, 6 s: `reopen`, local only; the 15-min link on the visit stays | success |
| W34 | Visits to close | No-show / Cancel | `VisitsToCloseContent.swift:78, 81` | opens 3.7 / 3.5 | none | | | |
| W35 | Visit form | Autosave draft | `Treatment/TreatmentFlowViewModel+Draft.swift:89-122` | status line "Draft saved at…"; Try again | none (status line) | | | |
| W36 | Visit form | Finalize record / Save changes | `Treatment/Steps/VisitFormStepView.swift:266`, `+Draft.swift:128-136` | Saved step with SuccessSeal | none (result step) | | | |
| W37 | Visit form | Close (empty or finalized) | `VisitFormStepView.swift:29` → `Treatment/TreatmentFlowHost.swift:93-106` | closes | none (nothing changed, or the Saved step said it) | | | |
| W38 | Visit form | Keep draft | `TreatmentFlowHost.swift:44, 123-127` | closes (SILENT) | done (return) | "Draft kept" | | success |
| W39 | Visit form | Delete draft | `TreatmentFlowHost.swift:46, 117-121`, `+Draft.swift:141-159` | closes (SILENT) | done (return) | "Draft deleted" | no Undo (confirmed in the dialog; its photos go too) | success |
| W40 | Visit form | Close without this change | `TreatmentFlowHost.swift:58` | closes, the last edit is lost | none (she chose it in the dialog) | | | |
| W41 | Camera | Save photo | `Treatment/Steps/CameraStepView.swift:180, 241-243`, `+Photos.swift:33-56` | back to the form, the tile appears; capture flash | announce | "Photo saved" | | success |
| W42 | Visit form | Choose from the library | `Treatment/Form/VisitPhotosSection.swift:43, 99-106` | processing, then the tile | announce | "Photo added" | | success |
| W43 | Visit form | Photo type | `VisitPhotosSection.swift:64, 88-90` | tile label changes | none (in place) | | | |
| W44 | Visit form | Photo "Who can see it" | `VisitPhotosSection.swift:67, 92-97`, `+Photos.swift:58-68` | nothing visible on the tile (SILENT) | done | "Photo updated" | | success |
| W45 | Visit form | Delete photo | `VisitPhotosSection.swift:71`, `+Photos.swift:83-92` | tile vanishes, no confirmation, permanent (SILENT) | done | "Photo deleted" | **Undo**, 6 s: new deferred purge (the tile goes at once, the vault delete runs when the toast leaves; a crash keeps the photo, never loses it) | success |
| W46 | Visit form | Save to reuse (quick answer, product, choice) | `Treatment/TreatmentFlowViewModel+Options.swift:31-118` | the reuse save is silent; options guard does nothing (SILENT FAIL `:38`) | done / problem | "Saved for next time" / "Couldn't save it for next time" | | success / warning |
| W47 | Visit form | Same as last visit, booking link card, plan choice | `VisitFormStepView.swift:169`, `Form/VisitBookingLinkCard.swift:30-53`, `Form/VisitPlanCard.swift:49` | fields and cards change; `try? setSessionPlan` (SILENT FAIL `+Plan.swift:55`) | none / problem (plan link) | "Couldn't link it to the plan" | Try again | warning |
| W48 | Saved step | Mark completed (booking) | `Treatment/Steps/SavedStepView.swift:80`, `+Booking.swift:23-32` | InlineNotice "marked completed" | announce | "Marked completed" | | success |
| W49 | Saved step | Remind me tomorrow | `Treatment/Steps/SavedFollowUpCards.swift:70-73` | label flips | announce | "Reminder set for tomorrow" | | success |
| W50 | Saved step | Send aftercare, Log a reaction, Book a check, Book return, Done | `SavedFollowUpCards.swift:31-55`, `SavedStepView.swift:54-65` | sheets, close | none | | | |
| W51 | Visit details | Set visit day | `Records/Visit/VisitDaySheet.swift:59, 87-92`, `VisitDetailViewModel+VisitDay.swift:37-63` | sheet closes (SILENT); a failure is drawn behind the sheet (SILENT FAIL) | done (return) / problem (in the sheet's host) | "Visit day changed" / "Couldn't change the day" | | success / warning |
| W52 | Visit details | Link to an appointment | `Records/Visit/VisitDetailContentView.swift:54-61`, `VisitDetailViewModel+BookingLink.swift:31-46` | the menu item disappears (SILENT) | done | "Linked to the appointment" | | success |
| W53 | Visit details, Record history | Add correction / Complete information | `Records/History/RecordCorrectionSheet.swift:124`, `VisitDetailViewModel+Corrections.swift:48-73`, `RecordHistoryViewModel.swift:140-169` | sheet closes (SILENT); repository guards (SILENT FAIL `+Corrections.swift:49`, `RecordHistoryViewModel.swift:141`) | done (return) / problem | "Correction added" / "Couldn't add the correction" | no Undo (append-only log by design) | success / warning |
| W54 | Visit details | Continue, Add photo, Use as base, Log a reaction, Compare | `VisitDetailContentView.swift:137-198` | navigation | none | | | |
| W55 | Photo viewer | Who can see this photo | `Records/PhotoViewer/PhotoViewerContentView.swift:122-135`, `PhotoViewerViewModel.swift:99-118` | picker value (SILENT for VoiceOver); guards do nothing | announce / problem | "Photo updated" / "Couldn't change it" | | success / warning |
| W56 | Photo viewer | Share photo | `PhotoViewerContentView.swift:38-52`, VM `:126-140` | share sheet, its completion ignored; unreadable photo does nothing (SILENT FAIL `:127`) | problem (unreadable) | "Couldn't open this photo" | | warning |
| W57 | Record history | Photo visibility | `Records/History/PhotoDetailSheet.swift`, `RecordHistoryViewModel.swift:196-215` | picker (SILENT for VoiceOver) | announce | "Photo updated" | | success |
| W58 | Log a reaction (4.9) | Save to record | `Records/Incident/IncidentContentView.swift:173`, `IncidentViewModel.swift:116-131` | saved step with SuccessSeal; guard does nothing (SILENT FAIL `:117`) | none (result step) / problem | "Couldn't save the note" | | warning |
| W59 | Incident detail | Follow-up switch | `Records/Incident/IncidentDetailContentView.swift:213-217`, `IncidentDetailViewModel.swift:108-128` | switch flips; the reminder is set or removed silently | announce | "Reminder set" / "Reminder off" | | success |
| W60 | Incident detail | Save edit | `IncidentDetailContentView.swift:51`, VM `:146-167` | back to read mode (SILENT) | done | "Note saved" | | success |
| W61 | Incident detail | Message | `IncidentDetailContentView.swift:224-232` | message sheet | none | | | |
| W62 | Export record (4.10) | Export PDF, Share | `Records/Export/ExportRecordContentView.swift:193, 228`, `ExportRecordViewModel.swift:110-171` | ready and shared steps with SuccessSeal; `try?` catalog leaves health-form rows empty (SILENT FAIL `:151`) | none (result steps); the empty rows are a backlog fix | | | |
| W63 | Organize photos | Place a photo in a visit | `Records/Organize/OrganizePhotosContentView.swift:75`, `OrganizePhotosViewModel.swift:62-75` | row leaves after reload (SILENT); repository guard (SILENT FAIL `:63`) | done / problem | "Photo moved to the visit" / "Couldn't move the photo" | no Undo (no inverse API; she can move it again) | success / warning |
| W64 | This week (2.6) | Tiles, day rows, open slot | `Calendar/WeekGlance/WeekGlanceContent.swift:116-203` | navigation | none | | | |

### 2.2 Entry, onboarding and the root

| ID | Screen | Action | Where | Today | Toast | Text intent | Button · Undo | Haptic |
|---|---|---|---|---|---|---|---|---|
| E01 | Welcome | Sign in with Apple | `Welcome/WelcomeView.swift:58` → `Shared/AppleSignIn/AppleSignInViewModel.swift:65-77` | the next stage appears | none (the next screen is the result) | | | |
| E02 | Welcome | Use phone number instead; Account deleted sheet Done | `WelcomeView.swift:60`, `Main/RootView.swift:257-261` | navigation | none | | | |
| E03 | Sign in | Send code, Verify, different number, switch mode, country | `SignIn/SignInViewModel.swift:64-125`, `SignInView.swift:64-230` | step changes, inline errors | none (the step shows it) | | | |
| E04 | Sign in | Send again | `SignIn/SignInViewModel.swift:127-142` | only the countdown restarts (SILENT) | done | "New code sent" | | success |
| E05 | Setup | Progress saved on every change | `Onboarding/OnboardingViewModel.swift:304-307` | none; `try?` encode (SILENT FAIL) | none (invisible by design; backlog) | | | |
| E06 | Setup, About you | Fields, Welcome back check, Continue, Back | `Onboarding/Steps/AboutStepView.swift:24-71`, `OnboardingViewModel.swift:88-142` | fields, inline errors, slide | none | | | |
| E07 | Setup, Profession | Turn a profession off | `Onboarding/Steps/ProfessionStepView.swift:24` → `OnboardingViewModel.swift:167-187` | card deselects; its service and tag picks are dropped (SILENT) | done (only when picks were dropped) | "Its services were taken off" | **Undo**, 6 s: local draft, new small code restores the dropped picks | success |
| E08 | Setup, First service | Menu, duration, price, extras | `Onboarding/Steps/ServicesStepView.swift:45-116` | values change | none | | | |
| E09 | Custom service sheet | Add service | `Onboarding/CustomServiceSheet.swift:144-150` → `ServicesStepView.swift:34` | card appears; a false result is thrown away (SILENT FAIL) | none (card appears) / problem | "Couldn't add this service" | | warning |
| E10 | Setup, First service | Remove a custom service (one tap) | `ServicesStepView.swift:98-104` → `OnboardingViewModel.swift:252` | the card vanishes, no undo (SILENT) | done | "Service removed" | **Undo**, 6 s: local draft, re-add the same service | success |
| E11 | Setup, Ready | Go to Home (saves the workspace) | `Onboarding/Steps/ReadyStepView.swift:20` → `OnboardingViewModel.swift:259-282` | seal on arrival, then Home; the error may be off screen, not announced; the WhatsApp number save swallows errors (SILENT FAIL `:292, 299-301`) | none on success (Ready celebrated, Home is the result) / problem | "Couldn't finish setting up" | Try again | warning |
| E12 | Storage unavailable | Try again | `Main/StorageUnavailableView.swift:22-28` | the spinner stops, nothing else (SILENT FAIL) | problem | "Still can't open your records" | | warning |
| E13 | Storage unavailable | Write to support | `StorageUnavailableView.swift:36, 53-57` | Mail; without Mail nothing (SILENT FAIL) | problem | "Couldn't open Mail" | | warning |
| E14 | Sign in again sheet | Sign in with Apple | `Main/Support/SessionExpiredSheet.swift:16, 28` | the sheet vanishes (SILENT) | done (return) | "Signed in again" | | success |
| E15 | Sign in again sheet | Not now | `SessionExpiredSheet.swift:29` | closes, back in 15 min | none | | | |
| E16 | Anywhere | Sign out | `Main/RootView.swift:275-307` → `RootViewModel.swift:157-164` | Welcome; **unsent queued changes are deleted** (`Managers/Inbox/OutboundQueue.swift:83-87` via `BookingSyncService.swift:150`, SILENT data loss) | none (Welcome is the result). Fix, not a toast: the sign-out dialog says "N changes not sent yet" (backlog) | | | |
| E17 | App | Notification tap opens its item | `Main/MainView.swift:114-121` | tab and screen change | none | | | |

### 2.3 Inbox, Home, Alerts, Quick access, More, shared pieces

| ID | Screen | Action | Where | Today | Toast | Text intent | Button · Undo | Haptic |
|---|---|---|---|---|---|---|---|---|
| I01 | 2.10 Booking request | Approve (also sent after a plan is bought) | `Inbox/BookingRequest/BookingRequestContentView.swift:120`, `BookingRequestViewModel.swift:199-243` | sending row, then seal + notice + next steps; e-mail to the client (`respondBookingRequest.ts:97-106`) | announce (seal removed; the screen shows it) | "Approved · the client gets an e-mail" | | success |
| I02 | 2.10 | Approve → paywall, paywall closed with no plan | VM `:205-208, 246-251` | paywall; closing it leaves the request open (SILENT) | none (the request is still there to answer) | | | |
| I03 | 2.10 | "Start the count from zero" (sent with Approve) | `BookingRequestContentView.swift:278-286`, VM `:280-294` | switch only; two `try?` (SILENT FAIL `:291, 293`); server failure shown only on Edit client | problem | "Couldn't start the count again" | Try again | warning |
| I04 | 2.10 | Decline (after the dialog) | VM `:214-230` | notice "declined"; e-mail | announce | "Declined · the client gets an e-mail" | | success |
| I05 | 2.10 | Suggest another time (send) | `Inbox/BookingRequest/SuggestTimeSheet.swift:42`, VM `:177-189` | the sheet shows "held" + Share; a past time does nothing (SILENT FAIL `:178`) | none (in place) / problem | "That time has passed" | | warning |
| I06 | 2.10 | Open, close, share the suggestion | `SuggestTimeSheet.swift:36`, `SuggestionShareButton.swift:20` | sheets | none | | | |
| I07 | 2.10 | Message / Open visit after an answer | `Inbox/BookingRequest/RequestNextStepsRow.swift:22-49` | opens; no WhatsApp link does nothing (SILENT FAIL `:48`) | problem | "Couldn't open WhatsApp" | | warning |
| I08 | 2.11 Reschedule request | Accept | `Inbox/RescheduleRequest/RescheduleRequestContentView.swift:101-104`, VM `:77-80` | sending row, seal + notice; e-mail (`respondRescheduleRequest.ts:100`) | announce (seal removed) | "Moved · the client gets an e-mail" | | success |
| I09 | 2.11 | Decline (no question asked, unlike 2.10) | `RescheduleRequestContentView.swift:98, 103`, VM `:82-85` | notice; e-mail | announce (and ask first like 2.10: backlog, HOME-04) | "Declined · the client gets an e-mail" | | success |
| I10 | 2.11 | Choose another time | `RescheduleRequestContentView.swift:96-99, 159-162` | opens 3.4 | none | | | |
| I11 | 2.9 Waitlist | Offer / Offer again | `Inbox/Waitlist/WaitlistPersonRow.swift:55`, `WaitlistViewModel.swift:125-175` | row spinner, "Offered until"; guard (SILENT FAIL `:163`) | announce / problem | "Time offered" / "Couldn't offer this time" | | success / warning |
| I12 | 2.9 | Offer to everyone | `WaitlistContentView.swift:165`, VM `:182-187` | each row; stops at the first error | done | "Offered to N people" | | success |
| I13 | 2.9 | Offer a time she chose | `Inbox/Waitlist/WaitlistOfferTimeSheet.swift:39`, VM `:147-157` | sheet closes (SILENT); past time (SILENT FAIL `:148`); a false send closes as success (FALSE SUCCESS `:163`) | done (return) / problem | "Time offered" / "That time has passed" | | success / warning |
| I14 | 2.9 | Send (WhatsApp) | `WaitlistPersonRow.swift:65`, VM `:210-219` | seal; marked sent even when only the share card shows (FALSE SUCCESS `:217`); guard (SILENT FAIL `:212`) | announce (seal removed) | "Chat opened" | | success |
| I15 | 2.9 | Remove a person | `WaitlistPersonRow.swift:73-78`, VM `:221-223` → `Managers/Inbox/BookingSyncService.swift:279-283` | row leaves; a failure lands on 2.10/2.11's notice (SILENT FAIL `:337-338`) | done / problem | "Removed from the waitlist" / "Couldn't remove them" | no Undo (server deletes; no inverse) | success / warning |
| I16 | Alerts | Turn on notifications, Open Settings | `Alerts/Cards/NotificationPermissionNotice.swift:40`, `AlertsViewModel.swift:206-217` | system dialog, card changes | none (the system dialog and the card answer) | | | |
| I17 | Alerts | Booking activity Done / Open; Reply, Message, Offer | `Alerts/Cards/BookingActivityCards.swift:68-93` | card leaves; sheets | none (a notice she read; LayoutChanged is posted) | | | |
| I18 | Alerts | Mark all as seen | `BookingActivityCards.swift:27`, VM `:172-174` → `BookingSyncService.swift:298-301` | the whole section leaves (SILENT) | done | "All marked as seen" | **Undo**, 6 s: new local API puts the previous seen set back (local only) | success |
| I19 | Alerts | Check-in: Mark as handled | `Alerts/Cards/MailboxCheckinCard.swift:70`, VM `:159-165` → `Managers/Mailbox/MailboxService.swift:348-352` | card leaves (SILENT); acknowledgement failure misattributed (SILENT FAIL) | done / problem | "Marked as handled" / "Couldn't mark it as handled" | no Undo (the server item is deleted) | success / warning |
| I20 | Alerts | Check-in: Log a reaction, Book a check, Message | `MailboxCheckinCard.swift:41-55` | sheets | none | | | |
| I21 | Alerts | Choose the client (check-in, data request) | `MailboxCheckinCard.swift:64`, `MailboxRequestCard.swift:42`, VM `:187-191` | the card redraws with actions; guard (SILENT FAIL `MailboxService.swift:376`) | none (card shows) / problem | "Couldn't attach it" | | warning |
| I22 | Alerts | Choose the client (unmatched health form) | `Alerts/Cards/MailboxFormCards.swift:62`, VM `:192-199` | card leaves into her health forms; alert on failure | done | "Added to the record" | Open (the client's health section) | success |
| I23 | Alerts | Dismiss an unmatched item or form (after the dialog); dismiss an unopened item | `MailboxFormCards.swift:68`, `Alerts/Cards/MailboxAlertCards.swift:45` → `MailboxService.swift:355-360` | card leaves (SILENT for the unopened one); acknowledgement failure misattributed (SILENT FAIL) | done / problem | "Removed" / "Couldn't remove it" | no Undo (gone from the server) | success / warning |
| I24 | Alerts | Health form: Got it / Open | `MailboxFormCards.swift:23-32` | card leaves | none (a notice she read) | | | |
| I25 | Alerts | Data request: Export data | `MailboxRequestCard.swift:62-64` | export sheet, card line | none | | | |
| I26 | Alerts | Data request: Delete data, Try again | `MailboxRequestCard.swift:72-76, 120-127` → `MailboxService+DataRequests.swift:20-44` | card lines (deleted here, finishes online, refused) | announce | "Deleted from this iPhone" | never Undo (legal deletion) | success |
| I27 | Alerts | Data request: Tell the client | `MailboxRequestCard.swift:91-116` | WhatsApp; "Chat opened" noted before `openURL` (FALSE SUCCESS `:107`) | announce | "Chat opened" | | success |
| I28 | Alerts | Data request: Mark as handled | `MailboxRequestCard.swift:129-133` → `MailboxService.swift:348` | card leaves into Privacy's answered list (SILENT); acknowledgement failure (SILENT FAIL) | done / problem | "Moved to answered requests" | Open (Privacy's list) | success / warning |
| I29 | Alerts | Records to complete, visits to close, before you start | `Alerts/Cards/RecordPendingAlertCards.swift:42`, `AlertsContentView.swift:120-129, 250` | sheets | none | | | |
| I30 | Home | New appointment, Register visit, Put your page online, rows | `Home/HomeContentView.swift:61-78, 210-214`, `Home/Cards/*` | navigation and sheets | none | | | |
| I31 | Home | Turn on notifications (Today card); same in `NotificationOfferSection` | `Home/Cards/HomeTodayCard.swift:75` → `HomeViewModel.swift:131-136`; `Shared/NotificationOffer/NotificationOfferSection.swift:40-45` | system dialog; denied: the card vanishes with no word (SILENT) | problem (denied) | "Notifications are off" | Settings | warning |
| I32 | Home, Calendar | Time zone: Use my iPhone's time zone | `Shared/TimeZoneNotice/TimeZoneNoticeCard.swift:75`, `TimeZoneNoticeContent.swift:55, 78` → `TimeZoneNoticeViewModel.swift:63-79` | spinner, the notice disappears (SILENT); hours aligned with `try?` (SILENT FAIL `Managers/Booking/BookingSetupService.swift:160-164`) | done / problem | "Time zone changed" / "Saved · your hours didn't move" | Try again (problem) | success / warning |
| I33 | Home, Calendar | Time zone: Keep it, Language and region | `TimeZoneNoticeCard.swift:89`, `TimeZoneNoticeContent.swift:80-111` | the notice fades; navigation | none (she dismissed a notice) | | | |
| I34 | Quick access | Copy link | `Shared/BookingLink/BookingLinkCard.swift:72-76` → `Home/QuickAccess/QuickAccessViewModel.swift:28-37` | label "Copied" 2 s, no haptic | announce + haptic | "Link copied" | | success |
| I35 | Quick access | Go online (publish) | `BookingLinkCard.swift:114-123` → `Managers/Booking/PublishingService.swift:147-157` | spinner, status; a first-publish error reads like "never online" (SILENT FAIL `BookingSettings/Support/PublishStatusText.swift:75-78`) | announce / problem | "Your page is online" / "Your page didn't go online" | Try again (problem) | success / warning |
| I36 | Quick access, More | Share link, View my page, rows, Lock now, Import contacts | `Home/QuickAccess/QuickAccessSheet.swift:65-201`, `More/MoreView.swift:60-214` | system sheets, navigation, lock | none | | | |
| I37 | Shared | Add an option ("+ Add" sheet) | `Shared/Options/OptionAddSheet.swift:142-145` | sheet closes, the chip appears selected | none (the chip is the result) | | | |
| I38 | Shared | Paywall closes itself after a purchase | `Shared/Registration/PaywallSheet.swift:29-31` | SILENT | done (return) | "Plan active" | | success |
| I39 | Shared | Delete and discard dialogs, chips, online-booking note Try again, screen state Try again | `Shared/Confirmation/*`, `Shared/Choice/ChoiceChips.swift:29`, `Shared/OnlineBooking/OnlineBookingStatusNote.swift:27`, `Shared/States/ScreenStateView.swift:27` | the caller's, in place | none | | | |
| I40 | Home, Alerts, 2.9 to 2.11, Quick access, More | Pull to refresh and loads | `HomeViewModel.swift:141`, `QuickAccessSheet.swift:59`, `MoreView.swift:43`, `BookingRequestViewModel.swift:126, 133`, `RescheduleRequestViewModel.swift:69-70`, `WaitlistViewModel.swift:80-81` | `try?`; server read errors not shown (SILENT FAIL) | none (loads keep their `ErrorNotice` rule; the missing ones are backlog rows) | | | |

### 2.4 Clients, the record, follow-ups, health, products

| ID | Screen | Action | Where | Today | Toast | Text intent | Button · Undo | Haptic |
|---|---|---|---|---|---|---|---|---|
| C01 | Clients list | Call, Book, Message (row) | `Clients/ClientsView.swift:208-209`, `ClientsViewModel.swift:119-126` | system call, sheets; alert on a failed call | none | | | |
| C02 | Clients list | Share booking link (empty list) | `ClientsView.swift:113-117` | share sheet; `try?` load hides the button (SILENT FAIL `:47`) | none (backlog) | | | |
| C03 | Clients list | Retry, pull to refresh, chips, search | `ClientsViewModel.swift:182-204`, `ClientsView.swift:147-242` | in place; `try?` on badges (SILENT FAIL `:217, 219`) | none (loads) | | | |
| C04 | New client | Save | `Clients/Form/NewClientView.swift:124-126` → `ClientFormViewModel.swift:191-264` | InlineCheck never seen (the sheet closes in the same frame), the new profile opens | none (the profile is the result); remove the InlineCheck, keep the haptic | | | |
| C05 | New client | Save and book | `NewClientView.swift:138-140` | New appointment opens with her | none | | | |
| C06 | New client | Save after the paywall with still no plan | `ClientFormViewModel.swift:214-220` | guard returns (SILENT FAIL `:218`) | problem | "Not added · choose a plan to add more" | | warning |
| C07 | New and Edit client | New tag | `Clients/Form/ClientTagPicker.swift:42` → VM `:164-186` | the chip appears; a failure shows the "could not load" alert (wrong words) | none / problem (replaces the alert) | "Couldn't add this tag" | | warning |
| C08 | Edit client | Save (incl. online booking switch, reason, reminders) | `Clients/Form/ClientEditView.swift:65` → `ClientFormViewModel.swift:195-264`; `ClientEditBookingSection.swift:30-58` | success haptic and a pop (SILENT); invalid fields only inline, maybe scrolled away | done (return); sent when online booking changed; waiting offline / problem for invalid fields out of view | "Saved" / "Saved · your booking page follows" / "Saved · it goes out when you're online" / "Check the fields marked in red" | | success / warning |
| C09 | Edit client | Archive | `ClientEditView.swift:174`, dialog `:81-87` → `setArchived(true)` | back to the list (SILENT) | done (return) | "Archived" | **Undo**, 6 s: `setArchived(false)`, local; Restore in Archived stays | success |
| C10 | Edit client | Restore | `ClientEditView.swift:164-169` | pop (SILENT) | done (return) | "Restored" | | success |
| C11 | Edit client | Retry online booking | `ClientEditBookingSection.swift:50, 75-78` | note; no phone does nothing (SILENT FAIL `:76`) | problem | "Add a phone number first" | | warning |
| C12 | Edit client | Delete data | `Clients/Form/ClientDeleteDataRow.swift:36, 88-96` → `Managers/Clients/ClientDataDeletionService.swift:37-49` | dialog, back to the list (SILENT); the error alert has a title only; upcoming-visit lookup `try?` hides the warning (SILENT FAIL `:30`) | done (return); waiting offline | "Deleted from this iPhone" / "Deleted here · the booking server finishes when you're online" | never Undo (legal deletion, D30) | success |
| C13 | Edit client | Export data, Cancel, Discard | `ClientEditView.swift:88-94, 184` | sheets, dialogs | none | | | |
| C14 | Merge profiles | Merge (directly or after conflicts) | `Clients/Form/ClientMergeSheet.swift:43`, `ClientMergeConflictsView.swift:52` → `ClientMergeViewModel.swift:88-101` | sheet closes, Edit pops (SILENT); repository guard (SILENT FAIL `:89`); the error alert hangs under the pushed step | done (return) / problem (replaces the hidden alert) | "Profiles merged" / "Couldn't merge them" | never Undo ("cannot be undone") | success / warning |
| C15 | Merge, Conflicts | Pick kept values | `ClientMergeConflictsView.swift:27-39` | check marks | none | | | |
| C16 | Client knowledge | Done (save) | `Clients/Knowledge/ClientKnowledgeView.swift:47` → `ClientKnowledgeViewModel.swift:139-160` | pop (SILENT) | done | "Saved" | | success |
| C17 | Client knowledge | Add, edit, delete, move an entry | `ClientKnowledgeView.swift:154-199` | rows change | none (in place, saved by Done) | | | |
| C18 | Client knowledge | Save an option to the catalog | `ClientKnowledgeView.swift:54-59` | `try? await options?.add` (SILENT FAIL `:58`) | problem | "Couldn't save it for next time" | | warning |
| C19 | Client record | Call, Message, Send booking link, Send health form, Book, New plan, Register visit, Incident, Export, Organize photos, Retry | `Clients/Profile/ClientProfileView.swift:84-261`, `ClientProfileHero.swift:98` | sheets, navigation; photo loads `try?` (SILENT FAIL `ClientProfileViewModel.swift:95, 105-106`) | none | | | |
| C20 | Client message sheet | Open in WhatsApp / Messages / Share | `Shared/ClientMessage/ClientMessageContentView.swift:160` → `ClientMessageViewModel.swift:128-136` | InlineCheck + "Opened in WhatsApp", sheet stays; MessageLog `try?` (SILENT FAIL, the follow-up queue never learns) | announce | "WhatsApp is open" | | success |
| C21 | Client message sheet | Quick reply chip, load, retry, share fallback | `ClientMessageContentView.swift:62-153` | in place | none | | | |
| C22 | Client picker | Pick a client | `Shared/ClientRecord/ClientPickerSheet.swift:76, 111-114` | closes, the caller fills | none | | | |
| C23 | Client picker | New client, then picked | `ClientPickerSheet.swift:117-124` | `try?` (SILENT FAIL `:121`): saved but not picked, the picker stays | problem | "Added · pick from the list" | | warning |
| C24 | Import clients | From Contacts, from a spreadsheet, mapping, choose | `Clients/Import/Steps/*`, `ImportClientsViewModel.swift:97-201` | steps, working overlay; `try? knownClients` (SILENT FAIL `:329`) | none (steps show) | | | |
| C25 | Import clients | Import N | `Clients/Import/Steps/ImportChooseView.swift:157` → VM `:258-272` | Result step with SuccessSeal | none (result step) | | no Undo (no bulk undo) | |
| C26 | Import result | Import the rest, continue after the paywall | `Clients/Import/Steps/ImportResultView.swift:139, 147` | counts change, no seal | announce | "N more imported" | | success |
| C27 | Follow-ups (2.7) | I sent it (reminder) | `FollowUps/Rows/FollowUpRowCard.swift:78` → `FollowUpsViewModel.swift:90-101` | seal plays before the save (FALSE SUCCESS); a missing visit id fails with the seal (SILENT FAIL `:90`) | done (after the save) / problem | "Marked as sent" / "Couldn't save this" | no Undo (no unmark API for a reminder) | success / warning |
| C28 | Follow-ups | I sent it (other kinds) | `FollowUpsViewModel.swift:86-88` → `Managers/FollowUps/FollowUpQueueService.swift:75-81` | seal; decisions not saved without a user id (SILENT FAIL `:136`) | done | "Marked as sent" | **Undo**, 6 s: `restore(_:)`, local | success |
| C29 | Follow-ups | Later | `FollowUpRowCard.swift:98` → VM `:104-107` | the row slides into Set aside (SILENT) | done | "Set aside" | **Undo**, 6 s: `restore(_:)`; "Bring back" stays | success |
| C30 | Follow-ups | Dismiss | `FollowUpRowCard.swift:99` → VM `:109-112` | same (SILENT, no confirmation) | done | "Removed from the list" | **Undo**, 6 s: `restore(_:)` | success |
| C31 | Follow-ups | Bring back | `FollowUpRowCard.swift:61` → VM `:114-116` | the row comes back | none (in place) | | | |
| C32 | Follow-ups | Mark as done (unfinished visit) | `FollowUpRowCard.swift:96` → VM `:119-122` → `FollowUpQueueService.swift:101-107` | the row leaves (SILENT); guards do nothing (SILENT FAIL `:120`, service `:102`) | done / problem | "Marked as done" / "Couldn't mark it as done" | no Undo (no inverse API) | success / warning |
| C33 | Follow-ups | Primary action, Book, refresh | `FollowUpRowCard.swift:73, 83` | sheets; `try?` refreshLogs (SILENT FAIL `FollowUpQueueService.swift:58`) | none | | | |
| C34 | Health (4.5) | Add a form, consent or patch test, open a row, reload | `Health/ClientHealthContentView.swift:51-166` | sheets; `try?` records (SILENT FAIL `ClientHealthViewModel.swift:104`) | none | | | |
| C35 | Consent sheet | Save | `Health/Sheets/ConsentRecordSheet.swift:230` → `ConsentRecordViewModel.swift:167-181` | closes (SILENT), the row appears after reload | done (return) | "Saved" | | success |
| C36 | Consent sheet | Delete | `ConsentRecordSheet.swift:214, 86` → VM `:190-201` | dialog, closes (SILENT) | done (return) | "Deleted" | no Undo (confirmed) | success |
| C37 | Consent sheet | Scan, add a photo, choose a file | `ConsentRecordSheet.swift:58-81, 163-178, 252-265` → VM `:83-154` | preview; `try? loadTransferable` (SILENT FAIL `:263`); importer failure (SILENT FAIL VM `:102`) | none (preview) / problem | "Couldn't add this file" | | warning |
| C38 | Consent sheet | Remove document, Close, Discard | `ConsentRecordSheet.swift:65-71, 147` | in place, dialog | none | | | |
| C39 | Patch test sheet | Save | `Health/Sheets/PatchTestSheet.swift:118` → `PatchTestViewModel.swift:56-67` | closes (SILENT) | done (return) | "Saved" | | success |
| C40 | Patch test sheet | Close | `PatchTestSheet.swift:21` | drops what she typed without asking (SILENT data loss) | none (needs the discard dialog: clients.md:213) | | | |
| C41 | Form templates (6.14) | Save | `Health/FormTemplates/FormTemplatesContentView.swift:152` → VM `:131-145` | label "Saved" | announce | "Questions saved" | | success |
| C42 | Form templates | Question toggles, months chip, retry | `FormTemplatesContentView.swift:71-108` | local until Save | none | | | |
| C43 | Products (6.4) | Add / Save product | `Products/Sheets/ProductEditorSheet.swift:125, 159-167` → `ProductsViewModel.swift:82-95` | closes (SILENT); repository guard (SILENT FAIL `:83-85`) | done (return) / problem | "Product saved" / "Couldn't save the product" | | success / warning |
| C44 | Products | Delete (swipe or editor) | `Products/ProductsContentView.swift:112`, `ProductEditorSheet.swift:119` → VM `:99-110` | dialog; row goes / sheet closes (SILENT); guard (SILENT FAIL `:100`) | done (return from the editor) | "Product deleted" | no Undo (confirmed) | success |
| C45 | Products | Cancel, discard, retry; Share with clients (dead code, D62-5) | `ProductEditorSheet.swift:74-77`, `ProductsViewModel.swift:114-124` | dialogs | none | | | |

### 2.5 Business settings, account, privacy

| ID | Screen | Action | Where | Today | Toast | Text intent | Button · Undo | Haptic |
|---|---|---|---|---|---|---|---|---|
| S01 | Account (7.1) | Save name, business name | `Account/AccountContentView.swift:44` → `AccountViewModel.swift:104-126` | InlineNotice "Saved" 3 s | announce | "Saved" | | success |
| S02 | Account | Copy booking link | `AccountContentView.swift:176-187` | "Copied" + success haptic | announce | "Link copied" | | success |
| S03 | Account | Sign out, open Delete account, Export first, Manage subscription | `AccountContentView.swift:135-142`, `Account/Sheets/DeleteAccountSheet.swift:80-98` | dialogs and sheets; Manage has no error path (SILENT FAIL); the visit count `try?` hides the warning (SILENT FAIL VM `:147`) | none (backlog for the two failures) | | | |
| S04 | Delete account | Delete (phone or Apple) | `DeleteAccountSheet.swift:118, 144-147` → VM `:152-206` | AccountDeletedSheet with SuccessSeal | none (result step) | | never Undo | |
| S05 | AI assistant (7.5) | (switches hidden, D62-11) | `AISettings/AISettingsContentView.swift:80, 150` | none | none | | | |
| S06 | Availability (6.5) | Weekday open/closed switch, buffer picker | `Availability/AvailabilityContentView.swift:128, 177` → `AvailabilityViewModel.swift:103-149, 179-198` | autosave, revert + `ErrorNotice` at the top on failure | none / problem (replaces the top notice) | "Couldn't save that change" | Try again (re-applies the value) | warning |
| S07 | Availability | Day hours: Save | `Availability/Sheets/DayHoursSheet.swift:109` → VM `:109-116` | closes (SILENT) | done (return) | "Hours saved" | | success |
| S08 | Availability | Break: Save | `Availability/Sheets/BreakSheet.swift:122` → VM `:119-126` | closes (SILENT) | done (return) | "Break saved" | | success |
| S09 | Availability | Break: Delete in the sheet | `BreakSheet.swift:111-114` → VM `:128` | closes, no confirmation (SILENT) | done (return) | "Break deleted" | **Undo**, 6 s: save the removed break again (new small code; local, then publish) | success |
| S10 | Availability | Day off: Save | `Availability/Sheets/DayOffSheet.swift:120` → VM `:132-139` | closes (SILENT) | done (return) | "Day off saved" | | success |
| S11 | Availability | Day off: Delete in the sheet | `DayOffSheet.swift:109-112` → VM `:141` | closes, no confirmation (SILENT) | done (return) | "Day off deleted" | **Undo**, 6 s: save it again (new small code) | success |
| S12 | Availability | Day off: swipe delete | `AvailabilityContentView.swift:211` → `Sheets/DayOffDeletionDialog.swift:20` | dialog, the row goes | done | "Day off deleted" | no Undo (confirmed) | success |
| S13 | Closing hours review | Save my new hours | `Availability/Sheets/ClosingHoursReviewSheet.swift:96-101` → VM `:154-158` | dismisses even when the save fails (FALSE SUCCESS) | done (return) / problem (the sheet stays) | "Hours saved · booked visits stay" / "Couldn't save your hours" | | success / warning |
| S14 | Closing hours review | Reschedule a visit, Cancel | `ClosingHoursReviewSheet.swift:52, 78` | sheets | none | | | |
| S15 | Availability | Conflict check before a commit | `AvailabilityViewModel.swift:201-213` | `try?`: a failed read skips the review and saves (SILENT FAIL) | none (backlog: a failed read must block the save) | | | |
| S16 | Booking settings (6.7) | Copy link; Share your link copy texts | `BookingSettings/BookingSettingsContentView.swift:114`, `BookingSettings/Cards/CopyTextCard.swift:37-38` | "Copied" / "Done" label, no haptic | announce + haptic | "Link copied" / "Copied" | | success |
| S17 | Booking settings | Go online, Retry publish, Take page offline | `BookingLinkCard.swift:114`, `BookingSettingsContentView.swift:96, 131` → `PublishingService.swift:147-200` | card state; `PublishFailureNotice` | announce | "Your page is online" / "Your page is offline" | | success |
| S18 | Booking settings | Accepting bookings on, Open bookings again | `BookingSettingsContentView.swift:163-170, 203` → VM `:254` | switch, card; revert + notice on failure | announce / problem | "Bookings open again" / "Couldn't save that change" | Try again | success / warning |
| S19 | Pause sheet | Pause bookings | `BookingSettings/Sheets/PauseSheet.swift:78-84` → VM `:248` | closes (SILENT) | done (return) | "Bookings paused" | **Undo**, 6 s: resume (VM `:254`); the switch stays as the lasting path | success |
| S20 | Booking settings | Return date, confirm new clients, guests, suggested defaults, the five rules, compact day | `BookingSettingsContentView.swift:176-244`, `Cards/BookingRulesSection.swift:31-130` → VM `:184-187, 237-285` | autosave (SILENT), revert + top notice | none / problem | "Couldn't save that change" | Try again | warning |
| S21 | Cancel policy | Nine setters | `BookingSettings/CancelPolicy/CancelPolicyView.swift:76-163` → `CancelPolicyViewModel.swift:59-96` | autosave, "Read as a client" updates; revert + notice | none / problem | "Couldn't save that change" | Try again | warning |
| S22 | No-show policy | Five setters | `BookingSettings/NoShowPolicy/NoShowPolicyView.swift:80-228` → `NoShowPolicyViewModel.swift:39-69` | autosave; revert + notice | none / problem | "Couldn't save that change" | Try again | warning |
| S23 | Where you work | Save address, Remove address | `BookingSettings/Workplace/WorkplaceView.swift:182, 193` → `WorkplaceViewModel.swift:84-114` | label "Saved" / fields clear | announce | "Address saved" / "Address removed" | | success |
| S24 | WhatsApp for clients | Save number, Hide number | `BookingSettings/ClientWhatsApp/ClientWhatsAppView.swift:62, 69` → VM `:48-82` | label "Saved"; missing catalog or region does nothing (SILENT FAIL `:54`) | announce / problem | "Number saved" / "Couldn't save the number" | | success / warning |
| S25 | Share your link | Save address (with the change warning) | `BookingSettings/ShareLink/ShareLinkView.swift:179-191` → `ShareLinkViewModel.swift:162-171` | label "Saved" | announce | "Address saved" | | success |
| S26 | Share your link | Share link, table card, View page; load | `ShareLinkView.swift:89-99, 230-286`, `ShareLinkScreen.swift:31` | share sheet; `try?` load (SILENT FAIL) | none | | | |
| S27 | Credentials (6.10) | Show on my booking page switch | `Credentials/CredentialsContentView.swift:116` → VM `:157-178` | autosave; notice on failure | none / problem | "Couldn't save that change" | Try again | warning |
| S28 | Credentials | Registration number (saved on leaving the field) | `CredentialsContentView.swift:46-48, 211` → VM `:181-206` | nothing at all (SILENT) | done | "Saved" | | success |
| S29 | Credential editor | Save | `Credentials/Sheets/CredentialEditorSheet.swift:127, 158-164` → VM `:125-139` | closes (SILENT); guard returns false, the sheet just stays (SILENT FAIL `:126-129`) | done (return) / problem | "Credential saved" / "Couldn't save it" | | success / warning |
| S30 | Credentials | Delete (sheet or swipe, both confirmed) | `CredentialEditorSheet.swift:121`, `CredentialsContentView.swift:160` | closes / row goes (SILENT) | done | "Credential deleted" | no Undo (confirmed) | success |
| S31 | Export all (7.8) | Prepare my export | `ExportAll/ExportAllContentView.swift:72` → `ExportAllViewModel.swift:28-34` | busy button, then "ready" notice; `try?` catalog exports forms without answers (SILENT FAIL `Managers/Export/DataExportService.swift:80`) | announce | "Your export is ready" | | success |
| S32 | Export all | Save or share, Start over | `ExportAllContentView.swift:92-101` | share sheet | none | | | |
| S33 | Help (7.10) | Write to support, Send feedback, answer links | `Help/HelpView.swift:97-155` | Mail or the no-mail alert | none | | | |
| S34 | Help | Copy e-mail (no-mail alert) | `HelpView.swift:38` | the alert closes (SILENT) | done | "Address copied" | | success |
| S35 | Integrations (7.6) | Apple Calendar on / off | `Integrations/IntegrationsContentView.swift:78-85` → `IntegrationsViewModel.swift:42-55` → `Managers/Calendar/CalendarIntegrationService.swift:62-81` | switch and subtitle; sync and removal errors swallowed (SILENT FAIL `:125-127, 149-152`) | announce / problem | "Your visits are in Apple Calendar" / "Couldn't update Apple Calendar" | Try again | success / warning |
| S36 | Integrations | Open Settings, Import contacts | `IntegrationsContentView.swift:37, 65, 115` | system, sheet | none | | | |
| S37 | Language and region (7.2) | Save | `LanguageRegion/LanguageRegionContentView.swift:61` → `LanguageRegionViewModel.swift:130-151` | "Saved" 3 s; the hours may stay in the old zone (FALSE SUCCESS `BookingSetupService.swift:161-163`) | announce / problem | "Saved" / "Saved · your hours didn't move to the new time zone" | Try again | success / warning |
| S38 | Language and region | Draft fields, App language menu | `LanguageRegionContentView.swift:98-282`, `Cards/AppLanguageSection.swift:22, 43` | preview, the whole app changes language | none | | | |
| S39 | Notifications (7.4) | Seven alert switches, quiet hours, client reminders | `NotificationSettings/NotificationSettingsContentView.swift:80-134` → VM `:70-105` | autosave; server send fire-and-forget (SILENT FAIL `NotificationSettingsService.swift:70-73`) | none / problem | "Couldn't save that change" | Try again | warning |
| S40 | Notifications | Allow, Open Settings | `NotificationSettingsContentView.swift:56, 68` | system | none | | | |
| S41 | Personalization | Add option, Rename, Reorder, Restore | `Personalization/PersonalizationView.swift:56-146` | the row appears or changes | none (in place) | | | |
| S42 | Personalization | Archive (swipe) | `PersonalizationView.swift:94` | the row moves to Archived | done | "Archived" | **Undo**, 6 s: `setArchived(id, false)` (`Managers/Options/OptionCatalogService.swift:99`), local | success |
| S43 | Plan (7.3) | Purchase, Restore purchases | `Plan/PlanContentView.swift:162, 173` → `PlanViewModel.swift:90-119` | notices in place | announce | "Plan active" / "Purchases restored" | | success |
| S44 | Plan | Manage | `PlanContentView.swift:156` → VM `:121-123` | App Store sheet, no error path (SILENT FAIL) | problem | "Couldn't open your subscriptions" | | warning |
| S45 | Plan | Choose period, retry offers, legal | `PlanContentView.swift:77, 126`, `PlanLegalSection.swift:41` | in place | none | | | |
| S46 | Privacy (7.7) | Face ID lock, Lock after, Hide names in Apple Calendar | `Privacy/PrivacyContentView.swift:121-148` | autosave, no failure path | none (in place) | | | |
| S47 | Privacy | One client's data, legal text | `PrivacyContentView.swift:165, 191` | picker, sheet | none | | | |
| S48 | Quick reply editor (6.9) | Save, Reset to original | `QuickReplies/Sheets/QuickReplyEditorSheet.swift:152, 164` → `QuickRepliesViewModel.swift:113-130` | label "Saved", the sheet stays | announce | "Saved" / "Back to the original" | | success |
| S49 | Quick reply editor | Delete (own replies) | `QuickReplyEditorSheet.swift:157` → VM `:134-145` | dialog, closes (SILENT) | done (return) | "Quick reply deleted" | no Undo (confirmed) | success |
| S50 | Record fields (6.13) | Field switches (on, needed to finalize, intake), reorder | `RecordTemplate/RecordTemplateView.swift:153-301` → `RecordTemplateViewModel.swift:154-247` | autosave; revert + notice | none / problem | "Couldn't save that change" | Try again | warning |
| S51 | Record fields | Only for these services | `RecordTemplate/Sheets/FieldServicesSheet.swift:51, 83-85` → VM `:169-176` | closes, the subtitle changes; services `try?` shows an empty list (SILENT FAIL `:130`) | none (subtitle) | | | |
| S52 | Record fields | Quick answers: Save, Restore suggested | `Sheets/FieldAnswersSheet.swift:64-66, 86-88` → VM `:196-205` | closes (SILENT) | done (return) | "Quick answers saved" / "Suggested answers are back" | | success |
| S53 | Record fields | Delete own field (list, confirmed) | `Sheets/FieldDeletionDialog.swift:27` → VM `:239-244` | the row goes (SILENT) | done | "Field deleted" | no Undo (confirmed) | success |
| S54 | Field editor | Add / Save, Delete | `Sheets/FieldEditorSheet.swift:138, 145, 197-214` → VM `:219-236` | closes (SILENT) | done (return) | "Field saved" / "Field deleted" | | success |
| S55 | Backup key (7.9) | Reveal, Print | `RecoveryKey/RecoveryKeyContentView.swift:66, 114` | in place, print sheet | none (secret: never in a toast) | | | |
| S56 | Backup key | Save to Files | `RecoveryKeyContentView.swift:107-113`, `RecoveryKeyViewModel.swift:63-69` | share sheet; `try?` write leaves the row disabled (SILENT FAIL `:67`) | problem | "Couldn't prepare the file" | | warning |
| S57 | Restore sheet | Restore with the 12 words | `RecoveryKey/Sheets/RestoreKeySheet.swift:31` → `RestoreKeyViewModel.swift:34-49` | closes and unlocks | none (the app opening is the result) | | | |
| S58 | Services (6.1) | Add / edit: Save | `Services/Sheets/ServiceEditorSheet.swift:137, 171-177` → `ServicesViewModel.swift:137-150` | closes (SILENT); guard (SILENT FAIL `:138-140`) | done (return) / problem | "Service saved" / "Couldn't save the service" | | success / warning |
| S59 | Services | Delete (editor or swipe, confirmed) | `ServiceEditorSheet.swift:131`, `Services/ServicesContentView.swift:124-139` → VM `:155-166` | closes / row goes (SILENT); the dialog's visit count is `try?` (wrong 0, SILENT FAIL `:104`) | done | "Service deleted · booked visits stay" | no Undo (confirmed) | success |
| S60 | Services | Switch off / on, reorder | `ServicesContentView.swift:123, 141` → VM `:169-206` | badge, row | none / problem | "Couldn't save that change" | Try again | warning |
| S61 | Add-ons (6.3) | Save, Delete | `Services/AddOns/Sheets/AddOnEditorSheet.swift:127, 133`, `AddOnsContentView.swift:150-155` → `AddOnsViewModel.swift:93-121` | closes / row goes (SILENT); guard (SILENT FAIL `:94-96`) | done (return) / problem | "Add-on saved" / "Add-on deleted" | no Undo for delete (confirmed) | success / warning |
| S62 | Add-ons | Offered switch, reorder | `Services/AddOns/Rows/AddOnRow.swift:44` → VM `:124-160` | autosave | none / problem | "Couldn't save that change" | Try again | warning |
| S63 | Tags (6.12) | Save, Delete | `Tags/Sheets/TagEditorSheet.swift:115, 122`, `Tags/TagsView.swift:117-120` → `TagsViewModel.swift:96-129` | closes / row goes (SILENT) | done (return) | "Tag saved" / "Tag deleted" | no Undo (delete is confirmed) | success |
| S64 | Tags | Cancel | `TagEditorSheet.swift:54` | closes with no discard check | none (backlog: SET-14 misses Tags) | | | |
| S65 | Locked | Write to support | `Locked/LockedView.swift:131, 148-152` | nothing without Mail (SILENT FAIL) | problem | "Couldn't open Mail" | | warning |
| S66 | Locked | Unlock, 12-word key, Sign out | `LockedView.swift:44, 56-62, 84, 118` | the app opens, sheets | none | | | |
| S67 | Other workspace | Erase it and start fresh (confirmed) | `OtherWorkspace/OtherWorkspaceViewModel.swift:35-53` | Setup replaces the screen (SILENT) | done (on Setup) | "Erased · you're starting fresh" | never Undo | success |
| S68 | Other workspace, Team | Sign in with another Apple ID; Team (static) | `OtherWorkspace/OtherWorkspaceView.swift:61`, `Team/TeamView.swift:32-35` | | none | | | |
| S69 | Any settings or catalog screen | A change that republishes the page (services, add-ons, credentials, hours, policies, address, WhatsApp) | `Managers/Booking/PublishingService.swift` state `.error` after her change | the failure shows only on Booking settings and Share your link (SILENT FAIL elsewhere) | problem (`showResult`, publish-failure toaster) | "Your booking page didn't update" | Try again (`publishing.retry`) | warning |

---

## 3. Undo inventory

### 3.1 Undo offered on a toast (14 rows)

Each one: the inverse exists or is a few lines of local code, the client has not been told, and a lasting path stays
after the toast goes (section 1.6).

| Row | What is undone | How (code) | Window on the toast | Local or server | Lasting path after the toast |
|---|---|---|---|---|---|
| W22, W33 | Mark completed (Before you start, Visits to close) | `AppointmentService.reopen` via `AppointmentTransitions.reopened` (`Models/Agenda/AppointmentTransitions.swift:97-107`); closing sends nothing to the server (`Models/Inbox/LinkVisitChange.swift:11, 42-73`) | 6 s (12 s with VoiceOver) | local | "Undo completion" on the appointment for 15 min (`AppointmentTransitions.undoWindow`, D66-4) |
| W45 | Delete a photo in the visit form | new: deferred purge, the tile leaves at once and `+Photos.swift:83-92`'s vault delete runs when the toast leaves (Cue's `onLeave` pattern); a crash before that keeps the photo | 6 s | local, clinical (the toast says only "Photo deleted") | none needed: until the record is finalized she can delete it again; nothing is lost by the Undo |
| E07 | Turning a profession off dropped its picks (setup) | new: keep the dropped picks in the draft until the toast leaves | 6 s | local draft | turn the profession on and pick again |
| E10 | Remove a custom service (setup) | new: re-add the removed `OnboardingDraft` service | 6 s | local draft | "Add a service" again |
| I18 | Mark all booking activity as seen | new: `BookingSyncService` keeps the previous seen set and puts it back (local seen marks, `BookingSyncService.swift:298-301`) | 6 s | local | none (the items are still in their visits) |
| C09 | Archive a client | `ClientFormViewModel.setArchived(false)` (`Clients/Form/ClientFormViewModel.swift:200-203`) | 6 s | local vault | Restore in Archived |
| C28, C29, C30 | Follow-up "I sent it" (non-reminder), Later, Dismiss | `FollowUpQueueService.restore(_:)` (`Managers/FollowUps/FollowUpQueueService.swift:84-87`) | 6 s | local (UserDefaults, per user) | "Bring back" in Set aside |
| S09, S11 | Delete a break or a day off from its sheet (no confirmation today) | new: save the removed value again through the same VM save (`AvailabilityViewModel.swift:119-141`) | 6 s | local, then publish | add it again |
| S19 | Pause bookings | `BookingSettingsViewModel` resume (`:254`) | 6 s | server (the page shows paused; no client is e-mailed) | the Accepting bookings switch |
| S42 | Archive an option (Personalization) | `OptionCatalogService.setArchived(id, false)` (`Managers/Options/OptionCatalogService.swift:99`) | 6 s | local | Restore in Archived |

### 3.2 Undo that exists in code but is not put on a toast

| Mechanism | Where | Why no toast button |
|---|---|---|
| Undo cancellation of a link visit | `firebase/functions/src/owner/restoreBookingByOwner.ts:41-110` via `OutboundQueue.swift:206` (server window `OWNER_RESTORE_MINUTES = 60`, app window 15 min) | The client already got "bookingCancelled"; undoing sends a second e-mail ("bookingRestored"). That deserves the considered 15-minute link on the appointment, not a reflex button. Cancel also ends on its own result step |
| Undo no-show (server `unmark`) | `firebase/functions/src/owner/markNoShow.ts:48-54` | No-show ends on its result step; the 15-minute link stays |
| Undo completion on the Appointment screen | `AppointmentContentView.swift:347, 361` | The link is on that same screen; a toast button would duplicate it |
| Treatment plan Finish / Stop ↔ Resume | `SessionPlanViewModel.swift:206-214` | Resume is on screen |
| Booking page Take offline ↔ Go online | `PublishingService.swift:147-200` | The button to go back is on the same card |
| Edit window for records and reaction notes (24 h) | `Models/Record/RecordLockPolicy.swift:15`, D70 | An edit window, not an undo |
| Record template "Restore suggested answers" | `RecordTemplateViewModel.swift:202` | It is a reset, on screen |
| Refused server actions: Try again / discard (D74) | `OutboundQueue.swift:303-328` | A redo, on the card |

### 3.3 Never Undo

- **Account deletion** (`Managers/Account/AccountService.swift:44-62`; clients with upcoming visits are e-mailed,
  `firebase/functions/src/lib/deletion.ts:156`) and **erasing another workspace** (`AccountService.swift:83`).
- **A client's data deletion** (D30, legal; `ClientDataDeletionService.swift:37-48`) and **data-request deletions**
  from Alerts. The toast also never says "deleted" for the server part before the server confirms (D74 wording:
  "Deleted from this iPhone").
- **Merging profiles** ("This cannot be undone", `ClientMergeSheet.swift:146`).
- **Anything the server e-mailed with no inverse call:** approve or decline a request (`respondBookingRequest.ts:97-104`),
  reschedule answers (`respondRescheduleRequest.ts:92, 100`), moves (`moveBookingByOwner.ts:75`), service changes
  (`updateBookingByOwner.ts:90`).
- **Chats opened** in WhatsApp, Messages or the share sheet: she sends them herself (D14); they cannot be recalled.
- **Server actions with no inverse:** mailbox acknowledgement (`MailboxService.swift:246, 351, 358`), waitlist removal
  (`BookingSyncService.swift:282`), no-show count reset (`:276`).
- **Imports** (no bulk undo) and **records after their 24-hour lock** (corrections only).
- **Sign out** (it also wipes the queue: E16).

### 3.4 The outbound queue has no send delay

`OutboundQueue.enqueue` saves the action and flushes at once (`Managers/Inbox/OutboundQueue.swift:108-118`), nothing
public can cancel a pending action (`remove` is private, `:274`), and the server sends its e-mails inside the call
(`firebase/functions/src/lib/bookingEmails.ts:38-78`). So "Undo before it sends" (Gmail's pattern) would need an
artificial delay and a cancel-by-id API. **Not in this phase (D76-8):** a delay would hold every client e-mail and make
the offline-first queue harder to reason about, for actions that are already confirmed by their own result steps.
Reversible later if the owner wants it.

---

## 4. Silent failures and false successes

The inventory marks **74 SILENT FAIL points and 8 FALSE SUCCESS** in 75 rows. They fall in three groups.

### 4.1 False successes (the app says it worked when it did not), fixed by the slices

| Row | What |
|---|---|
| C27 | Follow-ups "I sent it" (reminder): the seal plays before `markReminderSentByHer` finishes; a missing visit id fails with the seal and no error (`FollowUpsViewModel.swift:90-101`) |
| I14 | Waitlist Send: `sent.insert` runs whatever the outcome, so the seal plays when only the share card showed (`WaitlistViewModel.swift:217`) |
| I13 | Waitlist "Offer a time she chose": a false `send` closes the sheet as if the offer was made (`:163`) |
| W05, W29 | Block time "tell" and Running late: the row says "Opened" even when only the share card appeared (`BlockTimeViewModel.swift:315`, `RunningLateViewModel.swift:121`) |
| I27 | Data request "Tell": "Chat opened" is noted before `openURL` (`MailboxRequestCard.swift:107`) |
| S13 | Closing hours review dismisses even when the save failed (`ClosingHoursReviewSheet.swift:96-101`) |
| S37, I32 | Language and region / time zone notice say "Saved" while the hours can stay in the old zone (`BookingSetupService.swift:160-164`, `try?`) |
| W03 (the reverse) | Block time edit says "Nothing was changed" when the new block was written and only the old one's removal failed (`BlockTimeViewModel.swift:243-248`) |

### 4.2 Action failures she never sees, answered by a `problem` toast

W02, W08, W19, W27, W28, W30, W32, W46, W47, W51, W53, W55, W56, W58, W63, E09, E11, E12, E13, I03, I05, I07, I11,
I13, I15, I19, I21, I23, I28, I35, C06, C07, C11, C14, C18, C23, C32, C37, C43, S06, S20 to S22, S24, S27, S29, S35,
S39, S44, S50, S56, S58, S60 to S62, S65, S69. Root cause worth fixing once in T4: `BookingSyncService.lastFailure`
(`:337-338`) is one shared slot drawn only by an open 2.10 or 2.11, so a waitlist removal or a mailbox acknowledgement
that fails is reported on the wrong screen or nowhere. The queue's outcome per action must reach the caller so its
toast can say it.

### 4.3 Not toast-shaped: rows for `docs/flows/backlog.md` (T6 adds them)

| Row | Problem | Fix |
|---|---|---|
| E16 | Sign-out silently deletes unsent queued changes (`OutboundQueue.swift:83-87`) | the sign-out dialog says how many changes are not sent yet |
| W62, S31 | Exports leave health-form answers empty when the catalog read fails (`ExportRecordViewModel.swift:151`, `DataExportService.swift:80`); a data-portability export must be complete | fail the export with a retry instead of exporting blanks |
| S15 | A failed read of upcoming visits skips the closing-hours review and saves (`AvailabilityViewModel.swift:201-213`) | a failed read blocks the save with a retry |
| S59, S03, C12 | Delete dialogs count upcoming visits with `try?`: a failure reads as 0 (`ServicesViewModel.swift:104`, `AccountViewModel.swift:147`, `ClientDataDeletionService.swift:30`) | say "couldn't check booked visits" in the dialog |
| W10, C40, S64 | Close drops typed content with no discard question (New appointment, Patch test, Tag editor) | the shared `discardChangesDialog` |
| W07 | New appointment's confirmation says "booked" while the booking-page registration failed or waits (`NewAppointmentViewModel.swift:253, 263-265`) | a line on the confirmation step |
| I40, C02, C03, C19, C33, C34, E05, S26, S51 | Loads that swallow errors with `try?` | each screen's `ErrorNotice` rule (DESIGN.md "Empty, loading and error states") |

### 4.4 Stale docs found on the way (T6 corrects them)

Done in wave 5 R0 by the DOC slice (w5-doc, DC-02 and DC-04): every line below now says what the code does; T6 has
nothing left here.

`DESIGN.md:974-975` ("no undo for a cancelled link visit": the code now restores it and e-mails "bookingRestored");
`docs/flows/daily-work.md:134` (Mark completed has an undo), `:137` (Edit appointment exists), `:233` (Forgive reaches
the server); `docs/flows/clients.md:126`, `:144`, `:208`, `:225`; `docs/flows/business-settings.md` 6.9, 6.10, 6.13
(the discard check now exists) and 7.1 (an InlineNotice, not a button state).

---

## 5. Implementation plan (wave 5, before launch readiness)

Order: **T1 alone first** (the shared contract), then **T2 to T6 in parallel** (five agents, the owner's maximum),
then **T7** (copy consistency and the wave end). Each slice works in its own worktree
(`.claude/worktrees/w5-toast-<slice>`, branch `flow/w5-toast-<slice>`), runs `scripts/test.sh fast` and `only` its UI
tests, ends with the copywriter pass on its keys and the translator's native pass, then merges into
`flow-completeness`. Merge order for the parallel five: T3 and T4 before T6 (T6 deletes `ConfirmationSealModifier`
after their uses are gone); the rest in any order. Conflicts to expect: `RootView`, `AppDependencies`, the String
Catalog (`python3 scripts/merge-strings.py`), `UISmoke.xctestplan`.

The same steps in every parallel slice:
1. The outer view reads `@Environment(ToastService.self)` and passes it to the view model's `init` (the
   `FollowUpsView` pattern); views that close a sheet call `showOnReturn` themselves.
2. Sheets in the slice that raise a toast while they stay open get `.toastHost(inPresentation: true)`.
3. Each row of the slice's table is built as written, or changed with a one-line reason in the slice notes
   (`docs/agent-notes/w5-toast-<slice>.md`).
4. Keys `toast.<feature>.<event>`, English default value, all fourteen localizations present (`needs_review`), counts
   as plurals, no `%@` (the T1 test enforces it).
5. Unit tests (Swift Testing) on the view models with a real `ToastService` and a recording announcer: the kind, the key,
   the button, and that Undo runs the inverse; fixed `now`; no `sleep`.
6. One XCUITest per flow (below), with `-uiTesting -uiToastHold`, found by `toast.message.<kind>` and `toast.action`.
7. DESIGN.md: the screen's section gets its toasts in the same change.

| Slice | Scope (rows) | Main files | Tests | Copy | Size |
|---|---|---|---|---|---|
| **T1 Contract and component** (first, alone) | Section 1: kinds, service, timing, pill, glyphs, palette, motion, host and host stack, `showOnReturn`, `announce`, `clear()` on background/lock/sign-out, `-uiToastHold`, Design Catalog section, UI-test helpers | `Models/Feedback/{ToastKind,ToastAction,Toast,ToastTiming}.swift`, `Managers/Feedback/ToastService.swift`, `DesignSystem/Components/Toast/{ToastPill,ToastGlyph}.swift`, `DesignSystem/Tokens/ToastPalette.swift` (+ `Radius.toast`), `DesignSystem/Motion/ToastMotion.swift`, `Screens/Shared/Toast/ToastHost.swift`, `Screens/Shared/Toast/Support/ToastFeedback.swift`, `Screens/Main/RootView.swift`, `Screens/Main/Support/AppDependencies.swift`, `SupportFiles/LaunchOptions.swift`, `DesignSystem/Catalog/CatalogToastsSection.swift` | `ToastServiceTests` (replace; onReturn waits for the host and gives up after 1 s; a result waits behind a button; working ends in the same pill; an older work never ends a newer one; same message restarts; `clear` drops closures; topmost host only; the announcement says "message, button"), `ToastTimingTests`, `ToastFeedbackTests`, `ToastMotionTests`, `ToastContrastTests` (section 1.14), `ToastStringsTests`; UI `ToastCatalogUITests` (every kind's id, the button's id, AX5 puts the button under the words, Arabic puts the icon on the right) in UISmoke | the four button titles (Undo, Try again, Open, Settings) and the catalog samples | M |
| **T2 Daily work** | W01 to W64 | `Calendar/*`, `Appointments/*`, `Shared/Agenda/ToClose/*`, `Treatment/*` (deferred photo purge in `+Photos.swift`), `Records/*`; `Managers/Messaging/ClientLinkService.swift` (the retry's outcome for W19) | `VisitsToCloseViewModelTests` (complete → done + Undo reopens), `BeforeYouStartViewModelTests`, `EditAppointmentViewModelTests` (done / sent / waiting), `TreatmentFlowPhotoUndoTests` (Undo puts it back, leaving purges, a relaunch before the purge keeps it), `BlockTimeViewModelTests` (W03 message), `RunningLateViewModelTests` and the block-time tell (W05, W29: "Opened" only when a chat app opened); UI `VisitsToCloseToastUITests`, `VisitPhotoUndoUITests` (`-uiCamera scripted`) | about 45 keys | L |
| **T3 Clients, follow-ups, health, products** | C01 to C45 | `Clients/*`, `Shared/ClientMessage/*`, `Shared/ClientRecord/ClientPickerSheet.swift`, `FollowUps/*` (seal removed), `Health/*`, `Products/*` | `ClientFormViewModelTests` (archive → Undo restores; Restore toast; delete data says "from this iPhone" and waiting offline), `FollowUpsViewModelTests` (Later / Dismiss → Undo; reminder "I sent it" toasts only after the save, problem on failure), `ConsentRecordViewModelTests` (file failure), `ProductsViewModelTests`, `ClientMergeViewModelTests`; UI `ClientArchiveToastUITests`, `FollowUpsToastUITests` | about 30 keys | M |
| **T4 Inbox, Home, Alerts, Quick access** | I01 to I40 | `Inbox/*` (three seals removed, announcements), `Alerts/*`, `Home/*`, `Shared/TimeZoneNotice/*`, `Shared/BookingLink/*`, `Shared/Registration/PaywallSheet.swift`; `Managers/Inbox/BookingSyncService.swift` (per-action failures instead of one `lastFailure`; `unmarkSeen` for I18), `Managers/Mailbox/MailboxService.swift` | `WaitlistViewModelTests` (I13, I14 false successes), `AlertsViewModelTests` (mark all seen → Undo), `BookingSyncServiceTests` (a failed removal or acknowledgement reaches its caller), `BookingRequestViewModelTests` (announcement posted, no seal), `TimeZoneNoticeViewModelTests`; UI `AlertsMarkAllSeenUITests` (`-uiInbox fixtures`), `WaitlistOfferToastUITests` | about 30 keys | M |
| **T5 Settings and account** | S01 to S69 | `Availability/*`, `BookingSettings/*`, `Credentials/*`, `ExportAll/*`, `Help/*`, `Integrations/*`, `LanguageRegion/*`, `NotificationSettings/*`, `Personalization/*`, `Plan/*`, `QuickReplies/*`, `RecordTemplate/*`, `RecoveryKey/*`, `Services/*`, `Tags/*`, `Locked/*`, `OtherWorkspace/*`; `Screens/Shared/Toast/PublishFailureToaster.swift` (S69) with a "started by her change" flag on `PublishingService`; the autosave failure pattern (the view model keeps the attempted value; Try again re-applies it) | `AvailabilityViewModelTests` (day off and break delete → Undo re-saves; autosave failure → problem + Try again), `BookingSettingsViewModelTests` (pause → Undo resumes), `PublishFailureToasterTests` (only her change's failure, never a background republish), `ServicesViewModelTests`, `PersonalizationTests` (archive → Undo), `LanguageRegionViewModelTests` (S37); UI `AvailabilityDayOffUndoUITests`, `ServicesDeleteToastUITests` | about 45 keys | L |
| **T6 Entry, onboarding, root, seal cleanup** | E01 to E17; the 11 result steps announce their title (`ScreenChanged`); delete `ConfirmationSealModifier` and its `ConfirmationCue` triggers (after T3, T4); New client's InlineCheck removed (with T3's agreement, one line); section 4.3 rows into `docs/flows/backlog.md`; section 4.4 doc fixes | `Onboarding/*`, `SignIn/*`, `Main/*` (sign-out dialog with the unsent count, E16), `DesignSystem/Motion/ConfirmationSealModifier.swift` (deleted), `ConfirmationCue.swift`, the 11 result-step views, DESIGN.md, `docs/09-MOTION.md` §8.3, `docs/08-DESIGN-SYSTEM.md`, `docs/flows/*` | `OnboardingViewModelTests` (remove a custom service → Undo; a profession off → Undo), `SignInViewModelTests` (send again), `RootViewModelTests` (the unsent count before sign-out), `ConfirmationCueTests` trimmed; UI `OnboardingServiceUndoUITests` | about 15 keys | M |
| **T7 Copy, languages and wave end** | every `toast.*` key together | String Catalog, `LocalizationScreenshotUITests` (the catalog's toast screen in fourteen localizations, AX5, dark) | `scripts/check-strings` `--final`; fast + smoke + every new UI test; install on "Mansuelli iPhone 15 Pro" | `bellohub-copywriter` reads all toasts as one voice (at most 40 characters in English, verb first, no names, the "· the client gets an e-mail" family the same everywhere), then `bellohub-translator` the thirteen others; es-419 and en-GB by `scripts/derive-locales.py` | S |

Estimate: T1 about one agent-day; T2 and T5 about two; T3, T4, T6 about one each; T7 half a day. With T1 first and five
in parallel, about three to four days of wall time. Test plans: `ToastCatalogUITests` joins UISmoke (one UI test for
the component); the per-flow toast UI tests run in Full and with `only`.

DESIGN.md sections to update (each slice writes its own; T1 the shared ones): Principles (the custom-component note),
Tokens (`ToastPalette`, `Radius.toast`), Motion ("Confirmations": the toast, its icons and timings, the seal's new
place), Components (`ToastPill`, `ToastHost`), every screen section the slice touches, "Empty, loading and error
states" (action failures from rows and autosave are toasts), Accessibility (announcements, the 12 s rule, the
identifiers). `docs/09-MOTION.md` §8.3 and `docs/08-DESIGN-SYSTEM.md` (custom components list) follow.

---

## 6. Decisions and open questions

Decided (D76, on the owner's delegation, D66 rule; each is reversible):
1. **Opaque, one at a time (the place was changed by D147: near the bottom, as drawn).** A graphite pill at the top of the safe area, over the navigation bar, never at the
   bottom (tab bar, action bars, keyboard). Opaque because its contrast must be measurable over glass, photos and the
   hero (section 1.2).
2. **Five kinds:** done, sent, waiting, problem, working; `sent` and `waiting` are Bello Hub's own, because "was the
   client told?" and "is it still waiting for the network?" are the questions after a tap.
3. **No client name, ever,** nothing from a record, counts only (section 1.10).
4. **Undo only where it is true** and never the only way back (sections 1.6, 3). Six seconds, twelve with VoiceOver.
5. **`ToastService` in `Managers/`,** created in `RootView` and injected with `.environment`, so sheets and covers see it;
   only view models and views raise toasts, never services (one exception: the publish-failure toaster).
6. **`.confirmationSeal` goes; `SuccessSeal` result steps stay** and announce themselves; `InlineCheck` and the label
   swaps stay and gain announcements; the banners stay.
7. **Failures:** inline where the form stays open, a `problem` toast where the error would be out of view or nowhere.
8. **No send-delay undo** for the outbound queue in this phase (section 3.4).
9. **No Magic Tap** for Undo (not discoverable).
10. **Wave 5, before the launch-readiness row,** in `docs/flows/plan.md`.

Open questions for the owner (money, legal, accounts): **none.** Nothing here costs money, needs an account or changes
a legal text. The one privacy choice (no names in toasts) follows the rule the owner already set for lock-screen
text (D67) and can be loosened later if he wants names inside the app.
