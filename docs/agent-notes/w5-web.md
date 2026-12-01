# w5-web: her photo on her booking page, and one button and choice pattern for the app and the booking pages (WEB-1)

Branch `flow/w5-web` (worktree `.claude/worktrees/w5-web`), from `layout-tweaks` (merged again at a38133ae for
`EditablePhotoAvatar`). Never pushed, never deployed. Decision D109 (`docs/02-DECISIONS.md`); D108 (PICK-1 choices)
lives on `flow/w5-pick`.

## What changed

### Part A: her own avatar photo on her booking page (app)
- `Models/Booking/Publishing/PagePhoto.swift`: the rule (400 px square, at most 165,000 characters as a
  `data:image/jpeg;base64,` URI, only while `showsPhoto` is on). `PublishPayloads` fills `profile.photo` from it;
  the server contract already had `photo` (`firebase/functions/src/contracts/profile.ts`), so no functions change.
- `Managers/Avatars/`: `PagePhotoEncoding` (protocol), `ImageIOPagePhotoEncoding` (shorter side to 400, centre
  square, re-encoded from pixels so no EXIF or GPS, quality stepped down 0.8 to 0.3 until it fits; reuses
  `ImageIOPhotoProcessing`), `PagePhotoReader` (reads only the `AvatarPhoto` whose owner is her profile; cache by
  photo id, forgotten on sign-out).
- `VaultPublishingSource` reads it only while the switch is on; any vault commit (add, change, remove photo) already
  notifies the source, which republishes when the payload differs. The server replaces the whole public doc, so a
  removed photo or the switch turned off removes it from the page.
- `BookingPageSettings.showsPhoto` (default on; old saved settings decode as on). Booking page settings has a "Your
  photo" section with the switch (`bookingSettings.photoSwitch`, `PagePhotoSection`). Account shows one FooterNote
  under her circle, only while the switch is on (`account.photoOnPageNote`). Quick access and More say nothing.
- Docs: 06 section 4.4 (client photos never leave the vault; her own is public by her choice), 05 (AvatarPhoto,
  `showsPhoto`), DESIGN.md (Account, Avatar photos).

### Part B: the booking pages on the app's pattern (web)
- Buttons: `components/Button.tsx` owns every level (`primary`, `secondary`, `tertiary`, `link`, `destructive`,
  `destructiveConfirm`, `hero`; `buttonClass` for links); no route builds a `btn` class by hand (unit test over every
  file). One primary per screen: Verify stays the one while she edits the e-mail (Send the code to this email is
  secondary). Cancel appointment and Ask to delete are the destructive first step; the delete request's Send is the red
  confirmation. Small text actions (Show all times, I didn't get the code, Open in Maps, Forget this device, legal and
  info links, My data) are `link` buttons, 44 px or taller (the footer "by" link too).
- Choices (PICK-1 rules): Bk-2 guests is a segmented control (wraps to a second row in long languages at 320 px);
  Bk-2 gets "Search services" from 8 services (`lib/choiceSearch.ts`: case- and accent-insensitive in the page
  language, Turkish dotted I handled) with a "No service matches" status line; the Cl-6 reason is a native select
  (`SelectField`, optional, "Prefer not to say" first). Add-ons stay checks; days, times and running-late stay chips
  (quick picks).
- Fields show focus on their own border (`--focus`, 2 px look: 1.5 px border plus a 0.5 px inset), no outer ring;
  forced colours keep a Highlight outline. The search field's clear button is `ink-2` (was the browser's blue).
- `check-contrast.ts` gained the destructive pairs (`onDestructive` on `destructiveFill`, `coralText` on `bg` and
  `sunken`, `roseText` on `sunken`).
- Strings (app `Config/Locale/strings/w5-web.json`, web `bk2.search`, `bk2.noMatch`, `cl6.reason.none`) reviewed
  by bellohub-copywriter in all localizations. Also pruned the stale `account.photo.note` from the catalog (left by
  8babd869; the import-strings self-test warned).

## Verified
| item | how | result |
|---|---|---|
| Her photo goes into the publish payload while the switch is on, nothing when off, nothing when too big | `PublishPhotoPayloadTests` (Swift, test.sh fast) | pass |
| A client's photo can never reach the payload (client avatar photos in the vault, hers absent or present) | `PagePhotoPublishingTests.clientPhotosNeverTravel` through the real `VaultPublishingSource` + `PublishPayloads` | pass |
| Add, change, remove republishes; switch off reads nothing; an unusable photo publishes no photo | `PagePhotoPublishingTests` | pass |
| Photo is a 400 x 400 JPEG with no EXIF/GPS, fits the limit, never upscaled | `ImageIOPagePhotoEncodingTests` (a 1024 x 768 JPEG with GPS and EXIF) | pass |
| Old saved settings decode with the photo on | `PublishPhotoPayloadTests` (decode) | pass |
| Bk-1 shows her photo in the hero circle, light and dark | `test/e2e/photo.spec.ts` (Chromium and WebKit; image decoded, no initials) + screenshots looked at | pass |
| Bk-1 photo in Arabic (RTL) | `photo.spec.ts` right to left + screenshot | pass |
| Bk-1 without a photo shows the initials | `photo.spec.ts` | pass |
| One primary on Bk-1, Bk-2, Bk-5, Bk-6 (and while editing the e-mail), Bk-9, Cl-6, Cl-7 | `test/e2e/patterns.spec.ts` | pass |
| Cancel and delete on the destructive levels; delete's last step is the red confirmation | `patterns.spec.ts` + screenshots pt-BR dark, German light and dark at 320 px | pass |
| Cancel reason is a native select, empty by default, cancel with a reason still works | `patterns.spec.ts`, `manage.spec.ts`, `e2e-local/booking.spec.ts` | pass |
| Guests segmented fits 320 px in German (wraps) and in Arabic plural forms | `patterns.spec.ts` screenshot (no horizontal scroll), `rtl.spec.ts`, `verify-fallback` German 320 px | pass |
| Service search from 8 services, case and accent folding, no-match line; none under 8 | `patterns.spec.ts` (Chromium, WebKit) + screenshots pt-BR dark and German light; `choice-search.test.ts` | pass |
| Focused field: own border in the focus colour, no outline ring | `patterns.spec.ts` (computed style) + `focus-ring.test.ts` + German dark screenshot | pass |
| Contrast of the new pairs | `npm run contrast` (in test-web.sh quick) | pass |
| Web lint, typecheck, i18n (14 localizations, 476 keys), unit tests, size budget, readability | `scripts/test-web.sh quick` | pass |
| Lighthouse | `npm run lighthouse`: /maria and /m/<token> accessibility 1.00, performance 0.99, best practices 1.00 | pass |
| Whole Playwright suite | `npm run e2e` | 380 passed, 1 failed (the known display-settings case below), 22 skipped |
| App build, zero warnings | `scripts/build.sh` | pass |
| App unit tests | `scripts/test.sh fast`: 3517 passed, 0 failed | pass |
| Booking page settings "Your photo" switch on screen; Account footnote on screen (appears and goes with the switch); pt-BR and a long language in the app; dark mode in the app | none (no UI tests in this task; no simulator of this session) | **not verified** |
| Live round trip: photo published to bello-hub and shown on bellohub.app | none (no deploy) | **not verified** |

## Known, not caused here
- `display-settings.spec.ts` "in a contrast theme the chosen service, day and time keep a visible state" fails in
  Chromium on this branch and on the base 8babd869 alike (clock dependent: no slot chosen in time). Left as is.

## Owner items
- Hosting deploy for the web changes (`scripts/deploy-hosting-dev.sh`). No functions deploy: the server already
  accepts `photo`.
- After an app build reaches her iPhone, a look at Booking page settings (Your photo) and Account (the footnote).
