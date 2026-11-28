# w5-crop (wave 5): PHOTO-2, Move and scale for avatar photos

Branch flow/w5-crop, from layout-tweaks (2445a416). Owner, 2026-11-28: "when I put a photo I couldn't frame it to see
how it would look, as so many apps do", plus the photo spilling past the circle (fixed before this branch in
`Avatar.swift`, kept; the line-length follow-up 7c12d1cc is cherry-picked so the merge is clean).

## Done

| What | Where |
|---|---|
| Move and scale step, as in Contacts: the photo under a circle (safe area's shorter side, 16 pt margins), the rest dimmed with a 1 pt white ring; pinch (around the fingers), drag, double tap (2.5x at the tapped point and back); native bar with inline title, ✕ (`role: .cancel`) and ✓ Choose (`role: .confirm`); dark in both appearances; canvas left to right in Arabic; spinner while the photo is read | `Screens/Shared/Avatar/Framing/AvatarFramingView.swift` |
| Pure geometry: zoom 1 = shorter side fills the circle; offset clamped so the circle's square is always covered; zoom stops where the saved square would fall under 512 px (max 5x); zoom around an anchor; VoiceOver steps; crop rect (fractions) and its pixel square; circle layout from the safe area | `Framing/Support/AvatarFraming.swift` |
| Image work on ImageIO, off the main actor: upright size + 2560 px preview; the framed square decoded only as large as it needs (a 48 MP photo is not decoded whole), JPEG with no metadata; then the PHOTO-1 pipeline (`AvatarPhotoService.setPhoto`: 1024 px, metadata stripped, sealed in the vault) | `Framing/Support/AvatarPhotoCropper.swift`, `AvatarFramingPhoto.swift` |
| One flow for every source: library (PhotosPicker, then the step), camera (system camera without its own square editing, then the step in the same cover), Adjust framing (the stored photo); Choose closes at once and saves; reframing without a change saves nothing; a late photo never reopens a closed step (the load is the cover's task) | `AvatarPhotoPicker.swift`, `AvatarPhotoAction.swift` (`.adjust`), `Managers/Avatars/CameraPhotoPicker.swift` |
| "Adjust framing" in the photo menu when there is a photo (after View photo): every `EditablePhotoAvatar` (Quick access, More, Account, client record, Edit client) | `AvatarPhotoMenuItems.swift`, `Icon.crop` |
| `AvatarPhotoService.photoData(for:)` (the stored bytes, in memory only, for reframing); `image(for:)` reads through it | `Managers/Avatars/AvatarPhotoService.swift` |
| `FramingPalette` (surround, label, ring, scrim 62 % / 80 % with Increase Contrast) | `DesignSystem/Tokens/FramingPalette.swift` |
| UI-test hook `-uiAvatarPhoto` (DEBUG): her profile gets a 1600 x 1000 photo after the `onboarded` seed | `Managers/Avatars/AvatarPhotoUITestSeeding.swift`, one line in `UITestSeeding` |
| 10 strings, English first, drafts in the 11 authored languages, merged into the catalog | `Config/Locale/strings/w5-crop.json` |
| DESIGN.md (Avatar photos: menu, Move and scale, pickers), D112 | |

## Decisions

- **D112**: one in-app step for every source; the system camera's square editing is off (it would repeat the step).
  Choose stores only the framed square; the uncropped original is **not kept**, so Adjust framing reframes the square
  she saved (it can zoom further in and move inside it, not zoom out past it). Keeps the vault and her iCloud small and
  stores nothing she did not choose. Reversible: store the original beside the square later.
- **Max zoom by pixels**, not a fixed 5x: a 1024 px stored square zooms to 2x, a 400 px photo not at all, so a saved
  photo never falls under 512 px (sharp in the 100 pt record header at 3x).
- **Cancel closes everything** (also after the camera), as ✕ does elsewhere; no "back to the library".
- **The canvas is laid out left to right in every language**: a photo is never mirrored; the toolbar still follows RTL.
- **Dark in both appearances**: the system's own photo editors and camera are; the scrim was measured on its worst
  point (a white photo under it).
- A custom screen is justified (CLAUDE.md section 4): PhotosPicker cannot crop; everything around the canvas is native.

## Verified

| Item | How | Result |
|---|---|---|
| Adjust framing opens Move and scale from the photo menu (her photo, More) | UI test `AvatarFramingUITests.testAdjustFramingZoomsAndSavesTheFramedSquare`; screenshot framing-en-start | Pass: circle, dimmed surround, ring, inline title, ✕ and ✓ |
| Pinch zooms | Same test: VoiceOver value leaves "Zoom 100%"; screenshot framing-en-zoomed | Pass |
| Choose saves exactly the framed square and closes | Same test: the step closes; reopened, the saved photo is the square at "Zoom 100%" (only the corners outside the circle are dimmed); More shows the zoomed framing (framing-en-reopened, framing-en-more-after) | Pass |
| Cancel closes the step | Same test | Pass |
| Library: PhotosPicker, pick a photo, the step opens (cover presented after the picker closes) | UI test `testChoosingFromTheLibraryOpensTheStep` on the simulator library; screenshot framing-library-step | Pass |
| Text in pt-BR, a long language (fr) and RTL (ar): menu item and title; Arabic mirrors the toolbar, not the photo | UI test `testTheStepReadsInOtherLanguages`; screenshots framing-{pt-BR,fr,ar}-{menu,step} | Pass ("Ajustar enquadramento" wraps on two lines in the pt-BR menu, see copy notes) |
| Step is dark in both appearances | Screenshots above, taken with the app in light mode | Pass (dark is forced; the app in dark mode was not shot) |
| Contrast: white text 4.5:1 and ring 3:1 on the scrim over a white photo; 7:1 with Increase Contrast | `FramingPaletteContrastTests` | Pass |
| Geometry: no empty corner, zoom limits, zoom around the fingers, VoiceOver steps, pixel mapping, circle layout | `AvatarFramingTests` (13) | Pass |
| Crop: the framed square is cut, EXIF orientation honoured, no GPS / camera model / orientation tag, decode size bounded | `AvatarPhotoCropperTests` (6) | Pass |
| Stored photo bytes for reframing | `AvatarPhotoServiceTests.photoData` | Pass |
| Title fits an inline bar in all 14 localizations | `NavigationTitleFitTests` | Pass |
| Zero warnings, all unit tests | `scripts/build.sh`; `scripts/test.sh fast` | Pass: 3528 / 3528 |

## Not verified

- **Camera path on a real iPhone** (the simulator has no camera): system camera with editing off, "Use Photo", then the
  step in the same cover. Check on the device (front camera for her photo, back for a client's).
- **VoiceOver by ear** (announcement of the title, swipe up / down zoom, Move actions in the rotor): the values and
  identifiers are exercised by the UI test, not spoken output.
- **Reduce Motion** (double tap and VoiceOver steps jump instead of animating): code path only.
- **Client photos** (client record, Edit client): same `EditablePhotoAvatar`; only her own photo (More) was driven.

## Notes for the merge

- flow/w5-web (WEB-1) makes `ImageIOPhotoProcessing.scaledImage` and `.jpeg` internal; after both merge,
  `AvatarPhotoCropper.jpeg` can call `ImageIOPhotoProcessing.jpeg` (kept separate here so the branches do not touch
  the same file). Its page photo cuts the centre square of the stored photo: new photos are already square now.
- `docs/02-DECISIONS.md`: D112 sits right after D107 (D108-D111 belong to other branches): a trivial table conflict.
- AvatarFramingUITests is in the Full plan (not UISmoke).

## Found, not mine

- `scripts/test.sh fast` prints "warning: unknown key account.photo.note, skipped" (import-strings): the key left the
  code in 8babd869 (layout-tweaks); a `merge-strings.py --prune` by the coordinator clears it.

## Needs the copywriter / translator

- `w5-crop.json`: "Move and scale" (Apple's own words in each language where they exist), "Adjust framing", "Choose",
  the VoiceOver label, hint, value and the four Move actions. pt-BR "Ajustar enquadramento" wraps on two lines in the
  photo menu ("Reenquadrar" would fit one).
