# w5-crop (wave 5): PHOTO-2, Move and scale for avatar photos

Branch flow/w5-crop, from layout-tweaks (2445a416). Owner, 2026-11-28: "when I put a photo I couldn't frame it to see
how it would look, as so many apps do", plus the photo spilling past the circle (fixed before this branch in
`Avatar.swift`, kept; the line-length follow-up 7c12d1cc is cherry-picked so the merge is clean).

## Done

| What | Where |
|---|---|
| Move and scale step, as in Contacts: the photo under a circle (safe area's shorter side, 16 pt margins), the rest dimmed with a 1 pt white ring; pinch (around the fingers), drag, double tap (2.5x at the tapped point and back); native bar with inline title, ✕ (`role: .cancel`) and ✓ Choose (`role: .confirm`); dark in both appearances; canvas left to right in Arabic; spinner while the photo is read | `Screens/Shared/Avatar/Framing/AvatarFramingView.swift` |
| Pure geometry: zoom 1 = shorter side fills the circle; offset clamped so the circle's square is always covered; zoom stops where the square would fall under 512 px of the original as kept (2048 px; max 4x); a saved crop restores zoom and position; zoom around an anchor; VoiceOver steps; crop rect (fractions) and its pixel square; circle layout from the safe area | `Framing/Support/AvatarFraming.swift` |
| Image work on ImageIO, off the main actor, on the shared WEB-1 encoder (`ImageIOPhotoProcessing.scaledImage` / `.jpeg`): upright size + 2560 px preview; the framed square decoded only as large as it needs (a 48 MP photo is not decoded whole), JPEG with no metadata; then the PHOTO-1 pipeline (`AvatarPhotoService.setPhoto`: 1024 px, metadata stripped, sealed in the vault) | `Framing/Support/AvatarPhotoCropper.swift` |
| **The whole photo is kept beside the square** (`AvatarPhotoOriginal`): at most 2048 px, re-encoded with no metadata (`ImageIOPhotoProcessing.avatarOriginal`), sealed as vault kind `avatarOriginal` (`AvatarOriginalItem`: owner, the square's id, the crop; no CloudKit schema change), bound to its square; a new photo replaces it, a reframe keeps it as it is (`AvatarOriginalChange.keep`), Remove photo / deleting the client / deleting the account delete it, a merge moves or drops it with the photo; exported as `profile-photo-original.jpg`; never published (`PagePhotoReader` reads the square only) | `Models/Avatar/AvatarPhotoOriginal.swift`, `AvatarOriginalChange.swift`, `Managers/Persistence/AvatarOriginalItem.swift`, both repositories, `AvatarPhotoService`, export |
| What Choose keeps beside the square, by where the photo came from (new: the whole photo; her kept original: the same original, new crop; a square saved before originals: it becomes the original); unchanged reframes save nothing | `Framing/Support/AvatarFramingPhoto.swift` (`Origin`, `originalChange`) |
| One flow for every source: library (PhotosPicker, then the step), camera (system camera without its own square editing, then the step in the same cover), Crop photo (the kept original where she left it, or the square for an older photo); Choose closes at once and saves; reframing without a change saves nothing; a late photo never reopens a closed step (the load is the cover's task) | `AvatarPhotoPicker.swift`, `AvatarPhotoAction.swift` (`.adjust`), `Managers/Avatars/CameraPhotoPicker.swift` |
| The reframe item in the photo menu when there is a photo (after View photo): en "Crop photo", pt-BR "Reenquadrar", one line in all 14 localizations (copywriter + translator, Apple's Contacts words); every `EditablePhotoAvatar` (Quick access, More, Account, client record, Edit client) | `AvatarPhotoMenuItems.swift`, `Icon.crop`, `w5-crop.json` |
| `AvatarPhotoService.original(for:)` and `photoData(for:)` (decrypted in memory only, for reframing); `image(for:)` reads through `photoData` | `Managers/Avatars/AvatarPhotoService.swift` |
| `FramingPalette` (surround, label, ring, scrim 62 % / 80 % with Increase Contrast) | `DesignSystem/Tokens/FramingPalette.swift` |
| UI-test hook `-uiAvatarPhoto` (DEBUG): her profile, and Ana Costa when `-uiSeed clientWithHealth` made her, get the centre square of a 1600 x 1000 photo with the whole photo kept | `Managers/Avatars/AvatarPhotoUITestSeeding.swift`, one line in `UITestSeeding` |
| 10 strings, English first, reviewed by bellohub-copywriter and bellohub-translator, merged into the catalog | `Config/Locale/strings/w5-crop.json` |
| DESIGN.md (Avatar photos: menu, Move and scale, pickers), D112, docs 05 (AvatarOriginalItem), 06 (privacy), 07 (one-line menu rule) | |

## Decisions

- **D112**: one in-app step for every source; the system camera's square editing is off (it would repeat the step).
  Choose stores the framed square **and the whole photo beside it** (coordinator follow-up: like Contacts, reframing
  must zoom out and move over the whole photo). The original is at most 2048 px, no metadata, sealed, bound to its
  square (an original whose square was replaced on another iPhone is not offered), never published, gone with the
  square, exported with it. A reframe keeps the original as it is (no second compression) and changes the crop only.
- **Max zoom by the kept original**, not the source: a framing chosen on a 12 MP photo can always be shown again on
  the 2048 px original (4x at most, 3x on a 4:3 photo, 1.95x on the 1600 x 1000 seed). Deeper zoom would need a larger
  original.
- **Reframing opens where she left it** (the crop is stored with the original), as Contacts does.
- **Label**: en "Crop photo" (Apple's Contacts word), pt-BR "Reenquadrar" (the owner's suggestion, the copywriter's
  pick; the translator preferred Apple's "Recortar foto": both fit, so the owner's word stays), pt-PT "Recortar",
  de "Zuschneiden", fr "Recadrer", ar "قص الصورة". The translator also changed Choose to Apple's words (es/fr
  "Seleccionar"/"Sélectionner", de "Wählen") and the de/tr titles.
- **Cancel closes everything** (also after the camera), as ✕ does elsewhere; no "back to the library".
- **The canvas is laid out left to right in every language**: a photo is never mirrored; the toolbar still follows RTL.
- **Dark in both appearances**: the system's own photo editors and camera are; the scrim was measured on its worst
  point (a white photo under it).
- A custom screen is justified (CLAUDE.md section 4): PhotosPicker cannot crop; everything around the canvas is native.

## Verified

| Item | How | Result |
|---|---|---|
| Crop photo opens Move and scale from her photo menu (More) | UI test `AvatarFramingUITests.testAdjustFramingOpensTheWholePhotoWhereSheLeftIt`; screenshot framing-en-start | Pass |
| Pinch zooms; Choose saves and closes | Same test: value leaves "Zoom 100%", the step closes | Pass |
| Reopened, the WHOLE photo opens where she left it (the kept original + crop were saved) | Same test: the value comes back as chosen ("Zoom 195%"); framing-en-reopened | Pass |
| She can zoom out past the saved square, over the whole photo | Same test: a pinch out reaches "Zoom 100%" with the whole photo height under the circle; framing-en-zoomed-out | Pass |
| **Client path**: client record circle → Crop photo → pinch → ✓ saves | UI test `testAClientsPhotoIsReframedFromHerRecord` (Ana Costa): the record's circle changes (framing-client-record-before / -after), reopening shows the new framing (framing-client-reopened) | Pass |
| Menu label on ONE line in all 14 localizations | UI test `testTheReframeItemFitsOneLineInEveryLanguage`: the item's row is no taller than View photo's in each; screenshots of the menu in pt-BR ("Reenquadrar"), de ("Zuschneiden"), ar ("قص الصورة"), and the step | Pass |
| Library: PhotosPicker, pick, the step opens | UI test `testChoosingFromTheLibraryOpensTheStep`; framing-library-step | Pass |
| Original kept, kept on reframe, dropped by a photo saved without one; **deleted with the photo, the client and the account**; merged with the photo | `RepositoryAvatarPhotoContractTests` (in-memory and SwiftData vaults) | Pass |
| Original sealed on disk (no marker in the store files), read back whole | `VaultEncryptionTests.avatarOriginalBytesAreSealed` | Pass |
| **Never published**: only the square reaches the booking page payload, also after a reframe | `PagePhotoPublishingTests.originalNeverTravels` | Pass |
| Original goes through the original pipeline; a reframe does not compress it again; Remove drops both | `AvatarPhotoServiceTests.keepsTheOriginal`, `.unusableOriginal` | Pass |
| Crop restore and the kept-size zoom limit; what Choose keeps per origin | `AvatarFramingTests`, `AvatarFramingPhotoTests` | Pass |
| Export carries the original next to the square | `DataExportServiceAvatarTests`, `ExportBundleBuilderAvatarTests` | Pass |
| Crop: framed square, EXIF orientation, no metadata (shared encoder) | `AvatarPhotoCropperTests` | Pass |
| Contrast of the step (scrim, ring, text) | `FramingPaletteContrastTests` | Pass |
| VoiceOver hint under D111 (one short sentence), native pass | bellohub-copywriter, then bellohub-translator (id *Gesek*, ar *السحب*, hi *क्रियाओं*); `check-strings.py --final` | Pass |
| Build zero warnings; unit tests | `scripts/build.sh` (zero warnings); `scripts/test.sh fast` after merging layout-tweaks with COPY-1 | Pass: 3595 / 3595 |

## Not verified

- **Camera path on a real iPhone** (the simulator has no camera): system camera with editing off, "Use Photo", then the
  step in the same cover. Check on the device (front camera for her photo, back for a client's).
- **VoiceOver by ear** (announcement of the title, swipe up / down zoom, Move actions in the rotor): the values and
  identifiers are exercised by the UI test, not spoken output.
- **Reduce Motion** (double tap and VoiceOver steps jump instead of animating): code path only.
- **Edit client** and **Account** circles: same `EditablePhotoAvatar`; only More and the client record were driven.
- **A photo saved before originals were kept** (its square becomes the original on the first reframe): unit-tested
  (`AvatarFramingPhotoTests.savedSquare`), not driven in the UI.

## Notes for the merge

- layout-tweaks is merged in twice (6b10adb8 with flow/w5-web, 55d81252 with flow/w5-copy / COPY-1); D112 sits after D111.
- Found by the translator, other batches: `recordTemplate.answers.footer` (w4-settings.json) still says id "Geser" for
  swipe (should be "Gesek").
- AvatarFramingUITests is in the Full plan (not UISmoke); the 14-language test launches the app 14 times (about 3 min).

## Found, not mine

- In German the sibling item "Aus Mediathek wählen" (`avatarPhoto.library`, w5-photo.json) wraps on two lines in the
  same menu (at a word boundary, no broken word): see framing-de-menu. Not changed here (another batch); the copywriter
  could shorten it (e.g. "Mediathek").
