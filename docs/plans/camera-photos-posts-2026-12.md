# Camera, before/after photos and social posts — implementation plan (2026-12-01)

Owner approved the canvas as a first version on 2026-12-01: https://claude.ai/artifact/6VWPKPKCJcHREze5cKhipr
(source: design/prototype/camera-2026-12/index.html). Implementation starts when the owner says so. Read this
whole file, CLAUDE.md, DESIGN.md and docs/06-PRIVACY-SECURITY.md first.

## Non-negotiable rules (owner)
- **One app, one look.** Every change goes through shared components and covers the whole app at once
  (memory: feedback-change-covers-whole-app). Before adding a component, search for an existing one
  (rg the DesignSystem and Screens/Shared). New generic pieces go to DesignSystem/Components, never into a screen.
  No hex, font size or radius literal in Screens/; check-ui-patterns.py must pass.
- **Award-winning quality, native first.** Native iOS 26 controls (toolbar Menu with Picker, TipKit, Large Content
  Viewer, ShareLink, segmented Picker, Toggle via ToggleRow); custom only where native cannot, with a comment why.
- **Clean code, no regressions** (feedback-clean-code-no-regressions): MVVM + Services, one type per file, rules in
  pure Support/ types with tests, no IO in Views.
- **Copy** by bellohub-copywriter (English master first) and bellohub-translator (all 14 localizations, one native
  pass per language; no paid reviewers). The canvas words are drafts.
- **Verify before claiming:** capture every new screen at default size and AX3, light and dark where the screen has
  a theme, scrolled pages included, compare with the canvas, one defect list, one fix batch (production line).
- **Privacy:** client photos never go to our servers. The post is rendered on the iPhone and leaves only through the
  system share sheet, started by her. No blocking on image consent (owner, 2026-12-01): one tick box, remembered.

## Decisions to record in docs/02-DECISIONS.md (D143a–l)
- a. Camera screen is always dark (like the Camera app): faithful skin colour, legible controls over any image.
- b. The 3:4 preview always takes the full width and never shrinks for controls, at any text size and iPhone.
- c. Before/After/Progress is a toolbar Menu (Picker inside) in the principal slot; its label is the screen title.
- d. Kind is chosen by the app: first photo of a visit = Before; once a Before exists = After; Progress suggested
  only when the client has a multi-session plan. The menu opens with that choice; Review shows "Photo of <kind>"
  large with Change; a saved photo's kind can be changed later (long press on the photo).
- e. Controls over the preview: previous-photo toggle (44 pt icon) and intensity slider (only while on) at the
  preview's bottom; close and flash in the top bar; round shutter (white ring, brand orange disc); last photo of this
  visit as a thumbnail left of the shutter; Gallery right of it.
- f. After matches Before: same exposure, white balance and zoom locked from the Before of the same visit; the After
  opens with that Before as the overlay.
- g. Level line (yellow when level), low-light notice only while it lasts, capture waits for a steady phone, volume
  button shutter (AVCaptureEventInteraction), 2x lens for faces when available.
- h. Alignment hint is a TipKit tip shown once; the privacy line sits under the preview, and moves to Review when the
  space is short (AX sizes, small iPhones).
- i. Icon-only overlay controls keep their size and show the Large Content Viewer on long press.
- j. Posts: "Create post" on every before/after pair (client record › Photos, visit detail) and in Next steps of the
  saved visit; templates Side by side, Split, Carousel (2 images), Progress (up to 4 sessions), Dark, Story;
  formats Feed 4:5, Story 9:16, Square 1:1.
- k. Post shows the procedure name, her name/@ (from her profile) and a small Bello Hub mark bottom-right, on by
  default and switchable off.
- l. Image consent: one tick box "I have the permission of the person in the photo to publish. Bello Hub is not
  responsible for the use of the image." Ticked once, remembered (DefaultsKey); never blocks. Optional
  "Hide face": None, Eyes (blurred band, skin stays visible), Face, Brush; face found on-device with Vision.

## Architecture
- **Managers/** (behind protocols, own files):
  - `CameraManager` (+ `CameraCapturing` protocol): AVCaptureSession, 3:4 photo output, flash, lens choice,
    exposure/white-balance/zoom lock and restore (`CaptureSettings` value), low-light and steadiness signals
    (CoreMotion for level and steadiness), AVCaptureEventInteraction. Session teardown in a handle class
    (CLAUDE.md concurrency).
  - `FaceRegionDetector` (+ protocol): Vision face and landmarks → eye band and face rects, on-device only.
  - `PostRenderer` (+ protocol): ImageRenderer of a SwiftUI post view to a UIImage at 1080 px width; blur applied
    with CoreImage to the detected regions or the brush mask.
- **Models/**: `PhotoKind` (exists; check), `PostTemplate`, `PostFormat`, `FaceHiding` (String raw value,
  CaseIterable, localized labels), `CaptureSettings`.
- **Pure rules (Screens/…/Support/, tested):** `PhotoKindRules.suggested(existing:plan:)`,
  `PostLayout` (frames per template/format), `LevelRules` (tolerance), `LowLightRules` (thresholds with hysteresis).
- **Screens:**
  - `Screens/Treatment/Steps/Camera/`: CameraStepView (rewrite), CameraViewModel, overlay controls, review.
    Remove CameraFrameLayout's ViewThatFits (it caused the dynamicType audit finding in German).
  - `Screens/Shared/PhotoPost/`: PostEditorView + PostEditorViewModel, template strip, `PostCanvasView`
    (the post itself, one view per template), share via ShareLink.
  - Entry points: client record › Photos tab (pairs per visit + Create post; sessions row), visit detail photos,
    saved-visit Next steps card.
- **DesignSystem/**: `GlassIconButton` (44 pt, selected state, Large Content Viewer), `ShutterButton`,
  `OverlaySlider`, `PhotoKindBadge`, `BrandMark` (Bello Hub mark), `CameraPalette` (dark-only camera tokens:
  scrim, glass, level yellow), post tokens in `PostPalette`. Check first whether a glass button style already
  exists (VISIT-2 OverlayIconToggleStyle sat only in the discarded flow/w5-camera worktree).

## Accessibility and quality bar
- VoiceOver order: kind menu, preview, previous photo, intensity, shutter, thumbnail, gallery. Every icon has a label;
  selected trait on toggles; shutter label "Take photo"; level and low light announced once when they change.
- Contrast ≥ 4.5:1 for text over the preview measured on the worst point (glass + scrim), tests with and without
  Increase Contrast. Reduce Motion: no menu/tip/shutter animations. 44×44 minimum targets.
- Text sizes: preview never shrinks; menu label and pills grow; overlay icons keep size with Large Content Viewer;
  Review buttons stack at AX sizes; the post editor scrolls with Share pinned.
- RTL (ar): controls mirror, Split template keeps Before on the reading-start side.
- Posts render identically on every device (fixed pixel canvas), fonts embedded (Fraunces/DM Sans), localized
  template labels (Before/After/Session n).

## Tests (written with the feature)
- Unit: PhotoKindRules, PostLayout, LevelRules, LowLightRules, CaptureSettings lock/restore with a fake
  CameraCapturing, PostEditorViewModel (consent tick remembered, mark toggle, hide-face modes) with fakes,
  FaceRegionDetector mapping with fixture observations.
- Snapshots (ComponentSnapshot): GlassIconButton, ShutterButton, OverlaySlider, PhotoKindBadge, BrandMark, every post
  template × format × 14 localizations × light/dark of the app chrome.
- UI: CameraUITests (kind menu preselected, review change kind, previous photo on/off, retake/save), PhotoPostUITests
  (create from record, from Next steps, template switch, hide face, share sheet appears), update MotionUITests,
  TreatmentFlowUITests, VisitShotsUITests, RecordShotsUITests, TreatmentFlowAuditUITests and ClientsAudit paths.
- Audit at wave end (scripts/test.sh audit) — run it in chunks below 2 h (the REPL/bash limit killed the long run on
  2026-11-30), one failure list, one fix batch.

## Phases (max 4 agents at a time, opus, worktrees; one xcodebuild lock on the Mac, so keep each agent to fast +
## its own UI classes)
1. **CAM-1 camera core:** CameraManager + protocol, CaptureSettings lock/restore, kind rules, new CameraStepView
   layout (full-width preview, top bar menu, overlay controls, shutter row), Review with kind change.
2. **CAM-2 capture quality:** level, low light, steadiness, volume shutter, 2x lens, TipKit hint, Large Content Viewer.
3. **POST-1 editor and templates:** PostCanvasView templates, PostRenderer, editor, consent tick, mark toggle,
   ShareLink; FaceRegionDetector + Hide face (Eyes/Face/Brush).
4. **PHOTOS-1 entry points:** client record Photos tab pairs + sessions row, visit detail, saved-visit Next steps
   card, change kind of a saved photo.
5. **Copy:** copywriter (English) then translator (14 locales) for every new key, in the same changes.
6. **Capture pass** vs the canvas (pt-BR, en; default + AX3; dark + light chrome), one defect list, one fix batch,
   DESIGN.md (camera, photos, posts sections) and docs/flows updated; then Full + check-warnings + audit chunks,
   install on both iPhones, PR to main.

## Open questions for later (do not block)
- Brush hide-face UX details (undo, size) — follow Photos' markup feel.
- Whether Progress templates need more than 4 sessions (carousel of N).
