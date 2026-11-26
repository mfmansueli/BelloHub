# w5-toast1 (wave 5, R2): toast T1, the contract and the component

Branch flow/w5-toast1, from flow-completeness (8d6efa86). Scope: TS-01 (docs/plans/toasts.md section 5 T1, D76, and
accessibility-excellence.md section 5 slice T: the FeedbackKind haptic table and the assistive-technology lifetime
rule). Not wired into any feature (T2 to T6 in R3); the only live use is the Design Catalog's demo.

## Done

- The contract and the component:
  - Models/Feedback: ToastKind, FeedbackKind (saved, sent, waiting, undone, failed, needsAttention -> pill kind and
    haptic), FeedbackHaptic, ToastAction (Title: undo, tryAgain, open, settings), Toast, ToastTiming.
  - Managers/Feedback: ToastService (show, showOnReturn, showResult, showWorking / finish / endWorking, announce,
    dismiss, performAction, clear, accessibilityFocusChanged, the host stack), ToastScheduling + TaskToastScheduler
    (the timers, injected so tests move time by hand).
  - DesignSystem: ToastPill, ToastGlyph (Components/Toast), ToastPalette, Radius.toast (Tokens/Radius+Toast.swift),
    ToastMotion, CatalogToastsSection.
  - Screens/Shared/Toast: ToastHost (.toastHost(inPresentation:)), Support/ToastFeedback, ToastCatalogDemo (DEBUG
    bridge from the catalog to the service).
  - RootView: creates ToastService.live(holdsForUITests: -uiToastHold), .environment(toasts), .toastHost() on the
    stage content under the privacy cover, clear() on background and on every stage change (lock, sign-out).
  - Tests: ToastServiceTests (21), ToastTimingTests, FeedbackKindTests, ToastStringsTests, ToastFeedbackTests,
    ToastMotionTests, ToastContrastTests; UI ToastCatalogUITests (5; UISmoke takes it by default, the plan only lists
    skipped classes).

## Tests

- cb8edbf2 + bb60c529: `scripts/test.sh only BelloHubTests BelloHubUITests/ToastCatalogUITests
  BelloHubUITests/DesignCatalogUITests` (one xcodebuild for both, the Mac's queue was hours long): 3198 passed, 2
  failed, both ToastStringsTests reading the source catalog (the simulator may not read the checkout, TCC); fixed in
  the next commit by reading the compiled catalog in the app bundle. ToastCatalogUITests 5/5 and DesignCatalogUITests
  green. `check-strings --final` green after the merge of the batch.
- 050c0a74: merged flow-completeness (441c72b5: w5-axw, w5-axs) with no conflict; merge-strings and
  `check-strings --final` green (3095 keys). On the merged head: `scripts/test.sh fast` 3201 passed, 0 failed, no warnings
  (ToastStringsTests green); `scripts/build.sh Release` succeeded with no warnings.

## Done (docs)

- d3993f58: DESIGN.md (principles, ToastPalette, Radius.toast, motion, components, catalog, accessibility), TS-01 row
  in docs/plans/wave-5.md, T1 in docs/flows/plan.md, toasts.md status line.

## Left

- Copywriter and translator passes on the keys below (R2 end, coordinator).
- T2 to T7 (R3): wiring into the screens, `ScreenChanged` for result steps, the seal cleanup.

## Decisions (small, reversible; D66 rule)

1. Failure haptic. toasts.md 1.5 says problem -> .warning; the excellence plan's table says failed -> .error. Both
   kept: FeedbackKind.failed (nothing happened, the default for a problem toast) plays .error, needsAttention (only
   part happened) plays .warning. A caller picks with feedback:.
2. Assistive lifetime. With Switch Control running a toast with a button has no timer (it stays until dismissed,
   replaced or cleared); with VoiceOver it stays at least 12 s and its time stops while VoiceOver focus is on its words
   or button, then starts over when focus leaves. Without a button the usual times hold (nothing to reach). Full
   Keyboard Access has no public "is running" API, so it is not detected; the lasting path behind every button
   covers it.
3. Discs: bright family colors with a graphite glyph (#4CC27A, #F0B33C, #FF8A7E, glyph #141414) instead of the plan's
   ivory glyph on sage: an ivory check on a mid green measured 2.2:1 in dark. All disc pairs now clear 5:1.
4. Rim #7A7A7A in both appearances (#9E9E9E dark with Increase Contrast): the one grey that clears 3:1 against the
   light page, a card, a well, the hero's graphite and black. Against the hero's orange glow peak it is 1.8:1; the pill
   is identified by its words, so the boundary there is accepted (WCAG 1.4.11 asks for it only where it is needed to
   identify the part). Light Increase Contrast keeps #7A7A7A: a darker grey fails on the hero.
5. No height cap mechanism. The plan caps the pill at a third of the screen as a safety net; a flexible frame cannot cap
   without making the pill grow to the cap. The copy rule (40 characters) keeps it under a third, and
   ToastCatalogUITests checks it at AX5. The words are never cut (no line limit) rather than "up to two lines".
6. Typography: the message uses the existing Typography.metaStrong (DM Sans 15 semibold, relative to .subheadline),
   the plan's "subheadlineStrong"; the button Typography.footnoteStrong. No new type token.
7. showResult also waits behind work still under way, not only behind a button, so an older work's result never ends
   a newer one's spinner (the plan's test "an older work never ends a newer one").
8. The announcement joins the words and the button with a localized separator (toastAnnouncement.withAction, outside
   toast.* because it carries text arguments; Arabic uses "،").
9. Hosts register with isPresentation; showOnReturn waits only when the front host is a sheet or cover, and shows at
   once otherwise.
10. Undo in French and Italian is "Annuler" / "Annulla" (the platform's word), although the glossary uses annuler /
    annullare for cancelling a visit: flagged for the translator.

## Touched outside my files (one line each)

- DesignSystem/Tokens/Icon.swift (AX-D): two cases, send (paperplane.fill) and exclamation, for the glyphs.
- DesignSystem/Catalog/DesignCatalogView.swift (AX-D): the Toasts section line and an optional showToast closure.
- Screens/Main/RootView.swift: the service, its environment, the host and the two clear() calls.

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-toast1.json, English drafted, 12 localizations hand-written, needs_review):
- toast.action.undo "Undo", toast.action.tryAgain "Try again", toast.action.open "Open", toast.action.settings
  "Settings" (the four button titles)
- toastAnnouncement.withAction "%1$@, %2$@" (VoiceOver only)
- catalog.sample.toast.done "Service deleted", .sent "Approved · the client gets an email", .waiting "Saved · it goes
  out when you're online", .problem "Couldn't save that change", .working "Preparing your export…" (DEBUG catalog
  samples; they set the voice T2 to T6 follow)

Changed: none. Removed: none.
