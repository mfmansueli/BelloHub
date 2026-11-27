# w5-photo (wave 5): PHOTO-1, photos in the avatar circles

Branch flow/w5-photo, from layout-tweaks (8c2b1761). Owner request 2026-11-28: her photo in Home's avatar and the
quick access sheet; a client's photo in her record and everywhere an avatar shows that client. Owner is reviewing the
layout on the device first: no UI tests in this round.

## Done

| What | Where |
|---|---|
| New vault kind `avatarPhoto`: who (`ownerID`) and when in the clear JSON, the picture sealed in `blob` (1024 px) and `thumbnail` (160 px) with the vault key, exactly like a treatment photo. **No CloudKit schema change**: a new `kindRaw` value in the one `VaultItem` table, no new field, so no Production schema deploy | Models/Avatar/AvatarPhoto, Managers/Persistence/VaultKind, Mapping/VaultStorable+Models |
| `AvatarPhotoRepository` (part of `ClientRecordRepository`), both vaults: stream of who has a photo (no decryption), data / thumbnail, save (replaces, new id), delete. Newest per owner if two iPhones both set one (`AvatarPhotoRules`) | Managers/Persistence/*AvatarPhotos* |
| Client deletion deletes her photo; account deletion (`wipeEverything`) deletes all; a merge moves the merged client's photo only when the kept client has none | +Clients, +Merge, InMemory |
| Pipeline: `ImageIOPhotoProcessing.avatar` (1024 px, ≤ 200 KB, 160 px thumbnail, JPEG from bare pixels, so no EXIF/GPS/TIFF) | Managers/Treatment/ImageIOPhotoProcessing |
| `AvatarPhotoService` (AppDependencies, environment): versions by owner, thumbnails decrypted on demand, LRU of 150, large circles get the full photo downsampled with ImageIO; starts with MainView's unlocked task, stops (drops every decrypted image) on lock and when MainView goes (sign-out) | Managers/Avatars/AvatarPhotoService, Screens/Main/MainView |
| System camera (`UIImagePickerController`, square crop, front camera for her own photo), never saved anywhere | Managers/Avatars/CameraPhotoPicker |
| `PhotoAvatar` in 24 screens (lists, agenda, Home rows, next-visit card, reschedule, new appointment, block time, reach-out, follow-ups, running late, messages, picker, merge, edit, export, visit details, appointment, Home, quick access, More, Account). Plain `Avatar` stays for people not in the vault (booking request, waitlist, import preview, Welcome samples, catalog) | Screens/Shared/Avatar/PhotoAvatar |
| Client record header: 100 pt circle; with a photo a tap opens `AvatarPhotoViewer` (fullScreenCover, system zoom transition, pinch / double tap via `ZoomableContainer`, now shared with the record photo viewer) and a camera badge menu changes / removes it; without one the circle is the "Add photo" menu | Clients/Profile/ClientProfileHero, Shared/Avatar/AvatarPhotoViewer, Shared/PhotoZoom/ZoomableContainer |
| Home next-visit card 56 → 72 pt | Home/Cards/HomeNextVisitCard |
| Quick access sheet: "Add photo" / "Change photo" menu row and "Remove photo" row under her profile card | Home/QuickAccess/QuickAccessSheet |
| Export all data: avatar photos with the other photos (`photos/<client>/profile-photo.jpg`, hers `photos/profile-photo.jpg`) | Managers/Export/DataExportService, Models/Export |
| 13 strings, English first plus drafts in the 11 authored languages, merged into the catalog | Config/Locale/strings/w5-photo.json |
| DESIGN.md (Avatar row, Quick access, new "Avatar photos" section), docs/05 (AvatarPhoto, pipeline), docs/06 | |

## Decisions

- **1024 px, not 512 px**, for the full image: the record header opens it full screen and 512 px is visibly soft
  there on a 3x screen. The 160 px thumbnail keeps list memory small (about 100 KB decoded each, 150 kept at most).
- **System camera, not the treatment flow's in-app camera**: a portrait wants the familiar square crop and no screen of
  ours. It writes nothing to the camera roll (`check-privacy.sh` 4b still passes).
- **A new photo is a new item id**, the old item deleted in the same commit: screens reload on the id, and sealed bytes
  stay bound to their id (the AES-GCM associated data).
- **Her photo is owned by her profile id**; a merge keeps the kept client's own photo.
- **No confirmation for Remove photo**: it sits in a menu behind a tap (docs: confirm only the irreversible; she can
  set a photo again at once).
- Saved / removed are VoiceOver announcements only; failures are problem toasts with no picture and no name.

## Needs the owner / copywriter

- Copy review of `w5-photo.json` (bellohub-copywriter, then bellohub-translator for the languages).
- The camera permission text (`NSCameraUsageDescription`, "To take treatment photos.") does not mention client or
  profile photos; App Review expects the purpose to cover every use. A copywriter change in
  `Config/Locale/infoplist/infoplist.json` and `Config/App.xcconfig`, left for that review.
- UI tests for the photo flows after the owner's layout round (a seeded avatar photo, the header menu, the viewer, the
  quick access rows).

## Tests

- `RepositoryAvatarPhotoContractTests` (both vaults: save / replace / remove, client deletion, account wipe, merge,
  stream), `VaultEncryptionTests.avatarPhotoBytesAreSealed` (no marker on disk), `AvatarPhotoRulesTests`,
  `AvatarPhotoServiceTests` (set, unusable, no vault, remove, listening, removed elsewhere, stop forgets, bounded
  cache, large image), `ImageIOPhotoProcessingTests.avatarSizes`, `ExportBundleBuilderAvatarTests`,
  `DataExportServiceAvatarTests`.
