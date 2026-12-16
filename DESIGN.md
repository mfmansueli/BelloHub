# BelloHub design

Source of truth for the UI. Update it in the same change as the UI (see CLAUDE.md, section 4). The longer
specification is `docs/08-DESIGN-SYSTEM.md` (tokens) and `docs/09-MOTION.md` (motion); this file records what
is actually built and what was decided while building it.

## Identity

Graphite and orange (chosen by the owner on 2026-10-10, replacing the sage, rose and peach palette): pure neutrals,
an off-white page in light and a near-black one in dark, black and white text, and one vivid orange that marks the
primary action, links and the "next up" moments. Green only means confirmed or success, red only means attention; a
cool slate is the quiet third family. The color is rare on purpose, so it is noticed. Depth comes from tonal surfaces, two-layer neutral shadows and one memorable "hero" card per key screen,
not from decoration. Fraunces gives the headlines and big numerals a human, editorial voice; DM Sans keeps the
interface clear. No theme, no mascot, no illustrations beyond small composed shapes with the screen's icon in empty states (D362).
Sentence case everywhere, no all-caps eyebrows. Warm, direct microcopy (docs/01-PRODUCT.md, "Voice").

## Principles

- Native first: system `TabView`, `NavigationStack`, sheets, menus, pickers and toolbars. The system tab and
  navigation bars carry Liquid Glass on iOS 26 for free. A custom component needs a comment saying why the native one can't do the job.
- Every interactive or meaningful element has an `accessibilityIdentifier` (`<screen>.<element>[.<id>]`, camelCase)
  and works with VoiceOver. **Put identifiers on elements, never on a container**: SwiftUI pushes a container's
  identifier down to its children and replaces theirs (a `Button` inside lost its own identifier in the catalog).
- One primary action per screen. Destructive actions are never the visual primary.
- Right-to-left and non-Latin scripts are first-class (Arabic, Hindi): `leading`/`trailing` only, `Directional`
  for horizontal motion, `BidiIsolate` around names, phones and times inside translated text.
- The toast (`ToastPill`) is the one custom feedback component: iOS 26 has no public toast, snackbar or transient
  banner for apps (`.alert` blocks, TipKit teaches, a notification reaches the lock screen). Everything around it stays
  native (D76, docs/plans/toasts.md).

## Tokens

All in `BelloHub/DesignSystem/Tokens/`. Screens use these names and never hex, font or spacing literals.

### Color (`Palette`)

Every token is a light/dark pair. Tokens that carry text or UI parts also declare an Increase Contrast pair.
`PaletteContrastTests` measures every text/background pair in all four combinations (light, dark, each with and
without Increase Contrast), and `HeroContrastTests` measures text on the hero where its glow and mist are strongest, in light and dark.

| Token | Light | Dark | Use |
|---|---|---|---|
The family names are kept from the earlier palette because a client tag stores `rose`, `sage`, `peach` or `sand` as
its color token, so renaming them would orphan saved tags. The name now means the role: **`rose…` is the orange
family, `sage…` the green, `peach…` the slate**, `sand` a neutral grey. A tag color is named as drawn wherever she reads or hears it: Orange, Green, Blue, Gray (D355).

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg` | `#F4F4F3` | `#0E0E0E` | App background |
| `surface` | `#FFFFFF` | `#1A1A1A` | Neutral surface: cards, list cards, sheets |
| `sunken` | `#EDEDEB` | `#262626` | Elevated neutral surface: wells, input fill, quiet round buttons |
| `hairline` | `#DCDCD9` | `#3A3A3A` | Neutral separator and card border (decorative) |
| `ink` | `#141414` | `#F5F5F4` | Primary text |
| `ink2` | `#5A5A58` | `#ABABA8` | Secondary text, placeholders |
| `ink3` | `#858582` | `#7E7E7B` | Tertiary icons only, never text |
| `fieldBorder` | `#7A7A77` | `#858582` | Input and secondary-button borders (3:1) |
| `action` / `onAction` | `#E84A10` / `#141414` | `#FF6B33` / `#141414` | The one primary action (orange, near-black label); check discs, radios, filled progress |
| `selectionFill` / `selectionInk` | `#FFDCC9` / `#141414` | `#4A2414` / `#F5F5F4` | Selected chip, day, option (always with a `selectionInk` ring or a check); `selectionInk` is the tab bar tint and the app's accent color (`AccentColor`, for what no screen tints: before sign-in, the lock window, alerts, text carets) |
| `sageFill` / `peachFill` / `roseFill` | `#C9E8D3` / `#D3D8E6` / `#FFC4A8` | `#1F4A30` / `#2A3045` / `#6A2E14` | Solid brand card and illustration fills, green / slate / orange (the week summary tiles, the empty-state shapes) |
| `onBrandCard` | `#141414` | `#F5F5F4` | Text on a brand card fill |
| `sageText` | `#1D6638` | `#8EDBA6` | Green icon/accent: confirmed, success, info |
| `peachText` | `#434A5E` | `#B5BCD8` | Slate icon/accent |
| `roseText` (= `accent`) | `#BF3E0A` | `#FF8A5C` | Orange icon/accent: links, action text, the focused field's border |
| `roseDeepText` | `#8F2E06` | `#FFC4A6` | Small text on deep orange washes, the "left" count |
| `sageWash` / `sageDeepWash` | `#E4F2E8` / `#D2EADA` | `#14291B` / `#1C3826` | Quiet tinted surfaces: chips, notices |
| `roseWash` / `roseDeepWash` | `#FFECE2` / `#FFDCC9` | `#3A1D10` / `#4A2414` | Quiet tinted surfaces |
| `peachWash` | `#ECEDF3` | `#1F2230` | Locked's seal |
| `rose`, `sage`, `ivory`, `brandMark` | `#FF5A1F`, `#2F8F5A`, `#FAFAF9`, `#E84A10` | `#FF5A1F`, `#4CC27A`, `#FAFAF9`, `#E84A10` | Brand identity: the logo orange (dots, glows), the confirmed green (switch track, success graphics), the icon tile behind the app's mark (`BrandPalette.tile`; the web mark has no tile, D119) |
| `peach` | `#8C95B3` | `#8C95B3` | Tag dot (slate) |
| `amberText` / `amberBg` | `#7A5C16` / `#F6ECD6` | `#E8CD85` / `#3B3118` | Pending, warnings (status only) |
| `coralText` / `coralBg` | `#AE2419` / `#FDE2E0` | `#FF9C92` / `#3A1816` | Needs attention, allergies, contraindications, destructive (status only); a clear red, never the brand orange |
| `neutralText` / `neutralWash` | `#4A4A48` / `#ECECEA` | `#D0D0CD` / `#2A2A2A` | Completed, quiet chips |

Every text token also has an Increase Contrast value (darker in light, lighter in dark). `onAction` turns pure black
with Increase Contrast; the `action` fill stays put, because a darker orange would lower the label's ratio.

Area namespaces: `StatusPalette` (`confirmed`, `pending`, `nextUp`, `info`, `completed`, `attention`, and `place` for where a
visit happens, D116, in the slate `peach` family with the house symbol so it never reads as a status; foreground,
background and dot), `AvatarPalette` (D159: eight two-color gradient pairs chosen by a stable FNV-1a hash of the id, a thin light rim at the
top, a soft shade at the bottom, no ring; a photo has neither; initials 6.7:1 or more on both ends, 7.5:1 or more with
Increase Contrast; values in `docs/plans/area-colors.md`), `HeroPalette` (the hero surface: blue `#1F4FA3` to purple `#4A2A8C` with
orange and pink glows in light, graphite `#262626` to `#141414` with an orange glow in dark; see "Hero colors", D192), `Elevation.tint` (`#1A1A1A`, a plain neutral shadow).

**Status tones** (D140b, VISIT-2 item 48): one table for every status chip of the app (visit, appointment, form
answer, booking request, document), so the same kind of state always has the same color.

| Tone | `StatusPalette` | Means | Examples |
|---|---|---|---|
| Neutral | `completed`, `locked` (a lock in place of the dot) | Finished or locked: nothing to do, nothing wrong | Locked, Completed, Reviewed, Answered |
| Info | `info` (slate) | Still open for a while; nothing to do yet | A form link created or copied, "Waiting" (`FormLinkStatusChip`) |
| Editable | `editable` (neutral) | Her own record she can still change | Editable until 16:42 tomorrow (`EditableUntilChip`, D147) |
| Warning | `pending` (amber) | Waits for her | Draft, Booked (to confirm), To review, To see, Not signed, Running late, Link waiting |
| Critical | `attention` (coral) | Went wrong or was lost | Cancelled, No-show, Link expired, Reaction, Counts (no-show) |
| Positive | `confirmed` (sage), `finalized` (a check in place of the dot) | A good outcome she can rely on | Confirmed, Signed, Forgiven, Finalized (W8: the visit is safe, as on the boards) |

`nextUp` stays the calendar's "next" accent and `place` (house) is where a visit happens, not a status. The booking
page's readiness list keeps the owner's "Required" in coral (2026-11-28): it keeps the page offline.

Roles are kept apart: brand identity, neutral surfaces and foregrounds, the primary action, selection, the brand
families (fill, badge, accent) and the semantic statuses. Amber and coral never become decorative, and peach or rose
never carry a safety warning.

Decisions, with the reason:

- **2026-10-10 graphite and orange**: the owner compared three directions (plum, petrol, graphite and orange) on the
  prototype canvas, in light and dark, and chose graphite and orange for both appearances. It replaces the
  sage, rose and peach refinement of the same day (`docs/tasks/color-refinement.md`, now historical). Only token
  values changed; names, roles, components and layouts did not.
- **The primary label is near-black, not white**: white on the orange is under 4.5:1, `#141414` is 4.8:1 in light and
  6.5:1 in dark. The light fill `#E84A10` is a shade deeper than the logo orange `#FF5A1F` so filled progress still
  reaches 3:1 on the page (3.5:1); in dark the fill is 6.1:1 on a card, so check discs there stand on their own.
- **The selection fill never carries the state alone**: `#FFDCC9` is 1.2:1 on the page, so a selected chip, day or
  option also gets a 1.5 pt `selectionInk` ring (16.7:1 on the page) or a check. The native glass tab bar draws its own
  selection pill; only its tint is `selectionInk` (black in light, near-white in dark).
- **Attention is red, not coral**: `coralText` moved to a clear red (`#AE2419`) so an allergy or a destructive action
  never reads as the brand orange. Amber is unchanged.
- **`fieldBorder` is darker than the separator** (3.9:1 / 5.2:1 on `bg`, 3.7:1 / 4.1:1 on the input fill): the
  separator `#DCDCD9` is decorative, a field boundary needs 3:1 (WCAG 1.4.11).
- **The hero is blue to purple in light, graphite in dark (D192, 2026-12-05)**: see "Hero colors" below.
- **The mark is the app icon, always on orange**: `BelloHub.icon` declares a dark appearance with the same orange
  fill, because without one iOS draws its own near-black tile in dark (owner, 2026-11-25). The mark in the app follows
  it (`BrandPalette.tile`, one color). Tinted and Clear home screens are the iPhone's own styles and stay the system's.
- **Secondary text on the hero is a solid color**, `#ECEAFB` light / `#D6D6D3` dark (5.4:1 / 5.3:1 where the glow
  and the mist peak): no `.opacity` is ever applied to text.

Contrast, measured (text/background), light then dark: `ink`/`bg` 16.7 / 17.7, `ink2`/`bg` 6.3 / 8.4,
`onAction`/`action` 4.8 / 6.5, `selectionInk`/`selectionFill` 14.3 / 12.4, `onBrandCard` on green/slate/orange fills
14.0 / 12.9 / 12.0 and 9.3 / 12.0 / 9.6, badge icons on badges 7.0 / 8.8 / 5.4 and 8.4 / 8.0 / 5.8,
`roseText`/`surface` 5.4 / 7.5, `roseText`/`roseWash` 4.7 / 6.6, `sageText`/`sageWash` 6.0 / 9.4,
`peachText`/`peachWash` 7.6 / 8.4, `coralText`/`coralBg` 5.6 / 7.9, `roseDeepText`/`roseWash` 7.2 / 10.0,
`neutralText`/`neutralWash` 7.5 / 9.3, `fieldBorder`/`bg` 3.9 / 5.2, `ink3`/`bg` 3.4 / 4.7. Hero (where the glow and the mist
peak): white 6.4 / 7.7, secondary 5.4 / 5.3. With Increase Contrast every pair is at least as high (a test asserts it
never gets lower) and reaches the enhanced level (WCAG 1.4.6, decided 2026-11-26): text 7:1, parts and icons 4.5:1.
To get there Increase Contrast deepens `roseText` (light 0x8A2C06), `ink3` (0x6A6A67 / 0x9E9E9B) and `sage` (light
0x23774A), and in light turns the primary fill a deep burnt orange (`action` 0xA33000) with a white label
(`onAction`), 7.05:1; dark keeps the bright fill and a black label (7.4:1). `web/scripts/check-contrast.ts` holds the
booking page to the same levels under `prefers-contrast: more`. APCA Lc is reported next to every pair (bronze levels
body 75, text 60, large and parts 45), never a gate. A color-vision test (Machado 2009, CIEDE2000 5) keeps the status
dots, tag colors and the selection ring apart for protanopia, deuteranopia and tritanopia; the one pair that merges
(pending amber and attention red, light, deuteranopia) is backed by the chip word and the Differentiate Without Color
symbol.

### Area colors (`AreaPalette`, D158)

The icon of a tile says which area of the app its subject belongs to. A screen names the area (`IconTile.Area`), never a
color, so the same subject has the same color on every screen. Orange stays for what she can tap; green, amber and red
for states. The full table of the call sites is in `docs/plans/area-colors.md`.

| Area | Holds | Light icon / wash | Dark icon / wash | Increase Contrast icon (light / dark) | Badge (light / dark) |
|---|---|---|---|---|---|
| `agenda` (blue) | bookings, requests, hours, no-shows, booking page, link, QR | `#1F4FA3` / `#E1EBFB` | `#A9C7FF` / `#1B2C4F` | `#163A7A` / `#D0E0FF` | `#FFFFFF` / `#13203A` |
| `clients` (violet) | record, health, visits, photos, tags, saved options, import, merge, export of a client | `#6A35A0` / `#EFE6FA` | `#D2BBFF` / `#33245A` | `#4F247C` / `#E6DAFF` | `#FFFFFF` / `#251A42` |
| `forms` (pink) | forms, answers, health form, documents | `#A1246B` / `#FBE4F0` | `#FFB0D6` / `#4A1A36` | `#7C1650` / `#FFD2E8` | `#FFFFFF` / `#361327` |
| `messages` (teal) | WhatsApp, reminders, check-in, quick replies | `#0B5D62` / `#D8F0F0` | `#86D9D6` / `#113C3F` | `#07454A` / `#B4EBE8` | `#FFFFFF` / `#0C2B2D` |
| `rest` (gray) | services, products, credentials, plan, account, preferences, privacy, help | `#4A4A48` / `#ECECEA` | `#D0D0CD` / `#2A2A2A` | `#2E2E2C` / `#EAEAE7` | `#FFFFFF` / `#1E1E1E` |

Measured (`AreaPaletteContrastTests`): every icon 5.8:1 or more on its wash (8.3:1 or more with Increase Contrast), and
every wash is told from the card in dark. Blue and violet read as one to a red-green deficiency, so the symbol and the
words always say the subject. A row that deletes is coral (`isDestructive`, a state). What is missing or urgent is in
the chip and the words, never in the icon's color. Not areas: buttons, chips, tags, avatars, notices, empty-state
drawings, choice cards (orange while chosen). `check-ui-patterns` rule 19 refuses a color named by a screen.

### Typography (`Typography`)

Fraunces (headings, hero times, numerals, weight 500) and DM Sans (interface, 400 and 600), bundled as variable
fonts in `DesignSystem/Fonts/` with their SIL OFL licenses (`scripts/fetch-fonts.sh` downloads them) and registered
at launch by `FontRegistry` (`UIAppFonts` is an array that `INFOPLIST_KEY_*` cannot express). Every token goes
through `Font.custom(_:size:relativeTo:)`, so Dynamic Type works to AX5. `Font.custom("Fraunces").weight(.medium)`
resolves to `wght` 500 and automatic optical size (checked against an explicit variation on a device-size render).

| Token | Font | Size / weight |
|---|---|---|
| `moment` | Fraunces | 40 / 500 |
| `screenTitle` | Fraunces | 34 / 500 |
| `title` | Fraunces | 28 / 500 |
| `subtitle`, `numeral` | Fraunces | 24 / 500 |
| `section` | DM Sans | 20 / 600 |
| `body`, `bodyStrong` | DM Sans | 17 / 400, 600 |
| `callout`, `calloutStrong` | DM Sans | 16 / 400, 600 |
| `meta`, `metaStrong` | DM Sans | 15 / 400, 600 |
| `footnote`, `footnoteStrong` | DM Sans | 13 / 400, 600 |
| `caption` | DM Sans | 12 / 600 |

**One token per level (D139a, owner 2026-11-30: "the app must be consistent as a whole").** Every text of a screen
is one of these levels, and each level has one token and one color, drawn by one shared component wherever there is
one; a screen never picks a size for a level by hand. The prototype's `.kv` rows (label and value the same size and
weight, the label in the secondary ink) decided the row pair: the record's Details had drawn the label smaller
(`meta` + `body`) and Habits the value bolder (`body` + `bodyStrong`).

| Level | Token | Color | Drawn by |
|---|---|---|---|
| Screen title | `screenTitle` (large) / system inline title | `ink` | the system navigation bar, `ScreenIntro` |
| Section header | `section` (18/600) | `ink` | `SectionHeader` (trailing action or note) |
| Card title, row title | `bodyStrong` | `ink` | `ListRowContent`, `SettingsRow`, cards |
| Emphasized line (a price, the highlighted visit, a read-only name atop a sheet) | `emphasis` (20/600) | `ink` | the card itself |
| Row label · row value | `body` · `body` | `ink2` · `ink` | `LabeledValueRow` |
| Field label (over a field or segments) | `metaStrong` | `ink2` | `FieldHeader`, `SegmentedChoiceRow` `.label` |
| Secondary line (under a title) | `meta` | `ink2` | `ListRowContent` details |
| Card meta (when, what kind, beside a chip) | `footnoteStrong` | `ink2` | `CardMetaLine` |
| Footnote, a header's note | `footnote` | `ink2` | `FooterNote`, `SectionHeader` `.note` |

A phone number (not one being typed) is always `PhoneFormatter.shown` (grouped as people write it, left to right; rule 14 fails a stored number on screen).
`check-ui-patterns.py` rule 10 fails a `LabelValueLayout` under `Screens/` outside the shared components (a pair
is `LabeledValueRow`, a title with its end `SectionHeader` / `FieldHeader`, a card's first line `CardMetaLine`), and
rule 11 a `Typography.section` there (a section title is `SectionHeader`).

**Fields and questions at the accessibility sizes (D139h–l).** A prompt wraps whole and never repeats the label;
a one-line field grows to four lines; a question is the system alert; a row's small glyph stays beside its title;
every label · value row stacks; edit mode hides chevrons; a stepper or switch goes under its
words and an add row's plus above them (`StepperRow`, `ToggleRow`, `AddRowLabel`, D139m). A row that changes its
arrangement with the text size keeps the same views (`AnyLayout` or a `Layout`), never an `if` with a copy of the words:
the Dynamic Type audit reads a copy as text that does not scale (`GrowingTextIdentityTests`).

**Value colors in a form (D139f).** A value that opens a picker or a menu is the accent (`roseText`: `MenuRow`,
`ChoiceRow`); a value that only reads is `ink` (`LabeledValueRow` `.setting`, "Duration  1 h" under the service in New
appointment). An empty value waiting for a choice is `ink2` (the placeholder). Every form follows it: new
appointment, the service editor, booking settings, the visit form's header.

**Bold Text (D34).** The system bolds only San Francisco (measured: `legibilityWeight = .bold` left DM Sans and
Fraunces unchanged), so each style is a `TypographyToken` applied with `.font(_:)` (`View+Typography.swift`), which
reads `legibilityWeight` (through `typographyLegibilityWeight`, so the test hook reaches every screen) and steps the
weight one notch: DM Sans 400 to 600, 600 to 700, Fraunces 500 to 600. Call
sites keep `.font(Typography.body)`. `-uiBoldText` (DEBUG) turns it on for tests; `TypographyBoldTextTests` renders
text and proves it gets heavier.

Arabic and Hindi have no glyphs in either font; iOS falls back per glyph to the system fonts. They are taller, so
`Typography.lineSpacing(forSize:language:)` adds the 1.15 line-height multiplier for `ar` and `hi`. Numerals that
change use `.contentTransition(.numericText())`; times and durations use monospaced digits.

### Spacing, radius, elevation

`Spacing`: `xxs` 2 · `xs` 4 · `sm` 8 · `row` 12 · `md` 16 · `gutter` 20 · `lg` 24 · `section` 30 · `xl` 32 ·
`touchTarget` 44 · `gloveTarget` 56 (every control of the treatment flow and the camera, used with gloves on). `Radius`: `hero` 30 · `card` 24 · `tileSmall` 20 · `tile` 18 · `button` 18 · `control` 14 ·
`input` 14, `toast` 24 (`Radius+Toast.swift`), plus `Radius.concentric(outer:inset:)` (inner radius = outer minus padding). Sheets use the system radius.
`Elevation` `e1`, `e2`, `sheet`: two warm shadow layers in light; in dark a 1 pt top highlight replaces the shadow.

### Hero colors (`HeroPalette`, D192)

The hero card (`HeroCard` on `HeroSurface`) is one dark card per key screen, with two colorings. Every user of the card
changes at once: Home's next visit, More's header, the waitlist, the booking link card, the Design Catalog and the
hero tone of `SuccessSeal`.

| Token | Light ("Anoitecer", D192) | Dark (graphite, unchanged) |
|---|---|---|
| `gradientStart` → `gradientEnd` (160°) | `#1F4FA3` agenda blue → `#4A2A8C` deep purple | `#262626` → `#141414` |
| `glowRose` (top trailing), peak | `#FF5A1F` at 32 % | `#FF5A1F` at 34 % |
| `glowSage` (bottom leading), peak | `#A1246B` pink at 36 % | `#FFB48A` at 10 % |
| mist (animated hero), peak | `#FF5A1F` at 12 % | `#FF5A1F` at 16 % |
| `ink` / `ink2` | `#FFFFFF` / `#ECEAFB` | `#FFFFFF` / `#D6D6D3` |
| `alert` / `clients` | `#FFE3DD` / `#E4D6FF` | `#FFD9D2` / `#D2BBFF` |
| `raised` / `raisedEdge` | `#2B4C9B` / `#B7B2E8` | `#3A3A3A` / `#A6A6A3` |

Why: the owner found the graphite card too heavy on the light Home (canvas `design/prototype/cartao-claro-2026-12`,
option B, approved 2026-12-05). B uses the app's own colors: agenda blue, clients purple, forms pink and the brand
orange. Dark stays graphite. The opacities differ per appearance, so `HeroSurface` reads the color scheme
(`HeroPalette.opacities(for:)`).

Measured where the orange glow and the mist peak together over the lighter end (`HeroContrastTests`, all four
appearances), light then dark: `ink` 6.4 / 7.7, `ink2` 5.4 / 5.3, `alert` 5.3 / 5.9, `clients` 4.7 / 4.5,
`raisedEdge` 3.2 / 3.2. On `raised`: `ink` 8.0 / 11.4.

Words on a photo never use `HeroPalette`: they use the fixed `PhotoOverlayPalette` (white, `#3A3A3A` chips with an
`#A6A6A3` edge) on the dark `CoverPalette` shade, so the light hero never reaches a photo (`CoverContrastTests`).
The toast's rim is 3:1 on the dark hero only; on the light hero it is about 1.8:1, and the toast is read by its own
words (12:1 on its fill). It sits near the bottom, where no hero is.

### Toast colors (`ToastPalette`, w5-toast1)

An area namespace like `HeroPalette`, opaque on purpose so one pair per appearance can be measured over glass, photos
and the hero (`ToastContrastTests`, four appearances): `fill` graphite `#1F1F1F` light / `#333333` dark (one step
above `surface`), `ink` ivory `#FAFAF9` (12:1 or more), `rim` `#7A7A7A` (`#9E9E9E` dark with Increase Contrast; 3:1
against the page, a card, a well, the dark hero's graphite and black; see "Hero colors" for the light hero), discs
`waitingDisc` `#F0B33C`, `problemDisc` `#FF8A7E` with a graphite `glyph` `#141414` (every disc pair 5:1 or more). The
button is `Palette.action` with `Palette.onAction`.

### Swipe action fills (`SwipePalette`, w5-axf2)

The system draws a swipe action's title and icon in white on its tint, in light and in dark, so swipe actions use one
deep fill per job instead of a text token (the light brand orange left white at 3.9:1, the dark-mode text tokens at
1.6-2.3:1): `primary` `#BF3E0A` (Book), `positive` `#1D6638` (Message, Switch on, choose services), `calm`
`#434A5E` (Call), `neutral` `#5E5E5B` (Archive, Answers), each deeper with Increase Contrast. White on every fill is
4.5:1 or more, 7:1 or more with Increase Contrast (`SwipePaletteContrastTests`). Delete is `destructive` `#B42318`.

A Delete that asks first is `SwipeDeleteButton` on every list (swipe and its long-press twin): on the swipe it has no
destructive role, because with the role the system list drops the row before her answer and a Cancel left the list
without a row the data still had (the next update stopped the app; `DeleteSwipeCancelUITests`). A delete that removes
at once (a client's preferences, a field's options) keeps the role. `check-ui-patterns.py` rule 7 fails the role on a
swipe that asks. The question it raises opens from the row (`anchor: .row` and `confirmationRow`, rule 8).

**One swipe rule (D363, FD-81).** Every row of hers answers the same way, through `swipeRowActions(_:)`
(`SwipeRowActions`, `SwipeRowActionButtons`): the **trailing** swipe holds Edit (`SwipeEditButton`, pencil,
`neutral`, when the row's tap opens an editor) and then Delete (`SwipeDeleteButton`, asks first) only on what she
created, Delete at the edge and Edit inside it; the **leading** swipe holds Switch off / Switch on
(`ItemStateSwipeButton`, `positive`) on everything that can be switched off, hers and the app's; the **long-press**
menu holds all of them, Edit first and Delete last (a row with `reorderActions` lists the moves first:
`swipeRowSwipes(_:)` plus `SwipeRowActionButtons(place: .menu)` in its `rowActions`). A row with no action has no
swipe; a list that archives instead of deleting keeps Archive where Delete would be (a field's suggestions); a row drawn
inside a card (`ListCard` in a scroll view) keeps its long-press menu. The lists and what each offers are in the FD-81
inventory (docs/plans/final-capture-defects-2026-12-13.md).

### Icons (`Icon`)

The prototype's 50 icons mapped to SF Symbols in one enum (`Image(icon:)`). Directional symbols
(`chevron.forward`, `chevron.backward`) mirror by themselves in right-to-left languages. Decorative icons are
hidden from VoiceOver; an icon-only button needs an `accessibilityLabel`.

One thing, one icon (D167): registering or continuing a visit is `register` (the clipboard with the pen) and the
`pencil` only edits (rule 21); a treatment plan is `layers`, the waiting list `clock`, an import `download`, a no-show
`noShow` (the crossed-out person), and the `shield` is health and privacy only. A screen never names a symbol by its
text: it goes through `Icon` (rule 22).

Icons grow with the text: `.iconFont(_:weight:)` instead of `.font(.system(size:))`, and `.iconFrame(_:)` for the disc
or column around one (`IconMetrics`: the text style closest to the icon's size, up to AX3; above AX3 the words keep
growing and the glyph stops, so it still fits a 44 pt button). The SwiftLint rules `loose_font_size` (Screens,
Components, Styles) and `loose_custom_font` (Screens) keep fixed sizes and loose fonts out. An icon-only control whose
glyph stops at AX3 adds `.accessibilityShowsLargeContentViewer()` (the sheet close button and the camera's controls do);
`InsightTile`, whose numeral stops at AX2, shows the whole tile in the Large Content Viewer. An icon that sits in a line
of text inside one accessibility element (the plus of `AddRowLabel`, the icon of `FooterNote`, a timeline row's icon)
takes the text's `Typography` font instead and grows with the words at every size (w5-axf2; a row of words is never
narrower than its icon, so nothing outgrows it).

### Scroll edge (D152)

Nothing at the top while a page is at its top. Once content goes under the navigation bar it blurs away in the
system's soft edge (`belloScrollEdge()`, set once in `RootView` and in `belloSheet` / `belloFullScreenCover`) and the
bar gets its veil (`BarVeil`, installed once): the page's own ground at 92 %, fading out under the title. No box and no
line (the hard edge of D139d had both), and the title stays readable over the dark hero cards
(`BarVeilContrastTests`). A sheet with its own pinned `SheetHeader` uses `pinnedHeader`: the same edge and the same veil; at accessibility text sizes the header scrolls away with the content and the edge effect is hidden, so it never covers the sheet's buttons (D195). No
screen sets a scroll edge or a bar background by hand.

## Motion

One motion layer (D20), in `DesignSystem/Motion/` and `Tokens/Motion.swift`; no screen invents its own animation.

- `Motion.ease` (ease-out quint) for nearly everything, `Motion.soft` (one overshoot) only for the success circle.
- **Arrival:** `StaggeredStack` assigns `motionArrival(index:)` to its children: opacity and 14 pt rise, 0.04 s apart for
  the first nine, 0.36 s for the rest, once per screen presentation; a block that shows up later is simply there. **Bottom bar:** `motionBar()`, last, after 0.18 s.
- **Press:** the glass button levels use the system's own interactive glass response (and respect Reduce Motion by themselves) with a light haptic on the tap; chips scale to 0.97 with the `.selection` haptic; rows and cards to 0.985 (`.belloRow`); the text levels dim. **Segments:** the thumb slides (`ease(0.3)`), and the content it swaps crossfades (`.motionSwap`).
- **`SuccessSeal`:** circle pop with one overshoot, check drawn, one ring, success haptic.
- **`HeroSurface`:** slow glow drift (28 s period), one sheen crossing, and on an animated hero (Home "next up") an orange "mist": a second fainter orange cloud (peak 12 % in light, 16 % in dark, `HeroPalette.opacities(for:)`) that roams on two periods (19 s across, 13 s up and down) and breathes (9 s). The sheen (`HeroSheen`) keeps its strength from edge to edge and crosses again each time Home is chosen. The drift runs only while on screen and active, stops after 60 s where it is, goes on from there for another 60 s each time the screen shows (`AmbientClock`), and never with Reduce Motion or Low Power Mode. Text on the hero is measured where the glow and the mist overlap (`HeroPalette.Opacities.worstGlow`). `HeroCard(showsSheen: false)` keeps the drift and the mist without the sheen where another element is the screen's one shining element (Plan, 2026-11-29); `padding:` takes a tighter inset on a page that must fit (Plan on a small iPhone).
- **Pro effects** (D178, `Motion.Effect`, all on `AmbientTimeline`, all still with Reduce Motion, Low Power Mode and in UI tests): `AuroraBackdrop` (three soft clouds turning once in 22 s, fading out at the bottom; `ProPalette.auroraOpacities`, halved with Increase Contrast; text on it measured where the clouds peak, `ProContrastTests`), `TwinklingSparkles` (3.2 s), `.gentleFloat()` (6 pt up and down in 6 s), `.glossSweep(in:)` (a light band across a shape every 6 s), `.metallicShine(base:shine:)` (a light moving through a word, 4 s), `.rotatingGradientBorder(in:colors:glow:isActive:)` (a gradient border turning once in 6 s, with a glow; 3:1 on the row in every color), `.holographicSheen(in:)` (10 s), `LightRays` (40 s a turn), `ConfettiFall` (2.6 to 4 s a piece, once), `.popIn()` (0.9 s with one overshoot). Composed in `FloatingBrandMark` (icon, gloss, glow, float) and `ProWordmark` ("Bello Hub" + PRO).
- **`.shineSweep(isActive:)`** (`ShineSweep`, `ShineBand`; ported from Cue Studio at the owner's request, 2026-11-29): a band of light 70 pt wide, tilted 15°, peak 35 % white, crosses a primary button in 0.8 s every 3.6 s, the first 1.2 s after it appears (`Motion.shineInterval`, `shineFirstDelay`, `shinePeakOpacity`, `Duration.shineSweep`), and stops after `Motion.ambientLimit` (60 s, like the hero's drift). Composited with the overlay blend, so it lights the orange and leaves the dark label dark (a plain white band greyed the label to 2.9:1); `ShineContrastTests` measures the label at the band's brightest point in the four appearances. One `Canvas`, clipped to the capsule, never hit-testable, hidden from VoiceOver. Not drawn with Reduce Motion, Prefer Cross-Fade Transitions, Low Power Mode, in UI tests, while the scene is inactive, or while the button is busy or disabled. At most one shining element per screen, except Plan (D178): its Get Pro button, PRO's metallic shine and the icon's gloss.
- **`MotionPolicy`** (pure, tested): Reduce Motion removes movement, loops, overshoot, sheen and ring and keeps a
  0.2 s fade; Low Power Mode stops loops; `-uiTesting` stops everything (the root sets `isMotionDisabled`).
- Horizontal motion goes through `Directional` so it flips in Arabic.
- **Changes in place (2026-10-12, `docs/09-MOTION.md` section 8; every decision is `MotionChange`, pure and tested):**
  - **Numbers:** `.motionNumber(value, countsDown:)` rolls a count, a time or a duration to its new value with `ease(0.3)`;
    only when the value changes, never from zero on first appearance; a crossfade with Reduce Motion. Home counters, the
    next-visit countdown and time, week-glance tiles, Clients count, queue counts, registration counter, New appointment
    duration, Plan button.
  - **Rows:** `.motionRows(ids:context:isReady:)` on a container and `.motionRow()` on its rows: a row enters from above
    with a fade and leaves with a fade and a slide, the rest close the gap, `ease(0.3)`; never on load, on a different
    context (day, filter), or when more than 12 identities change at once. Home, Alerts and inbox, the follow-up queue,
    the waitlist, the calendar (day, week) and the Clients list.
  - **Confirmations:** `SuccessSeal` on the result steps (each posts VoiceOver's screen-changed with its title,
    `.announcesScreen`), `InlineCheck` (drawn in 0.5 s) beside a label, always with the `.success` haptic; Reduce Motion
    shows the drawn check at once. The brief `.confirmationSeal` is gone (TS-06): its moments are toasts or
    announcements now (docs/plans/toasts.md 1.16).
  - **Camera:** `.captureFlash` (20 % white, 0.12 s, medium impact; none with Reduce Motion), the framing reference and
    its slider fade with their button (`ease(0.28)`), the before/after handle settles on an end or the middle.
  - **Toasts (`ToastMotion`, pure, tested; w5-toast1):** the pill drops 8 pt as it fades in (`ease(0.28)`) and leaves
    with a 0.2 s fade, so a new toast taking its place never crosses it. The mark grows from 50 % (`soft` overshoot for
    done and sent) after 0.05 s; then the check draws (0.3 s from 0.2 s), the plane slides 6 pt in the reading
    direction, the clock's hands turn once, or the "!" shakes pinned at its foot (-12°, 9°, -4°, 0° over 0.4 s); all
    over by 0.65 s. The result's haptic plays as the glyph lands (0.2 s). Reduce Motion: a 0.2 s fade and a still,
    finished icon; `-uiTesting`: no motion; Low Power Mode changes nothing (one-shot).
  - **Calendar (D118):** the days (and the weeks) are pages of the system's paging scroll view (`PagedScroller`): a
    swipe follows the finger and settles a page at a time, the neighbours are drawn already, the order mirrors in Arabic;
    anything else that changes the day (a day of the strip, Today, the month calendar, a deep link, Day or Week)
    crossfades in place (`MotionChange` `.fade`); the strip glides to the next week when the day pages into it, and
    its selection slides between days; the now line and a moved visit glide (`motionSettle`).

## Components

Generic, no business rules, in `DesignSystem/Components/` (and `Styles/`, `Backgrounds/`). Each takes
`LocalizedStringKey` for its static copy and never builds a user-visible string itself.

| Component | Notes |
|---|---|
| `BelloButtonStyle` (+ `.belloPrimary`, `.belloSecondary`, `.belloTertiary`, `.belloLink`, `.belloOnHero`, `.belloDestructive`, `.belloDestructiveConfirm`, `.belloAttention`, `.belloChip(selected:)`) | The one button style and the single owner of the button hierarchy (D107, BTN-1; see Buttons below): a `PrimitiveButtonStyle` that wraps the system's `.glassProminent` / `.glass` styles. Chips stay 44 pt capsules; under `.controlSize(.large)`, which the treatment flow sets, the target around the capsule is 56 pt (`gloveTarget`); a selected chip is `selectionFill`, `selectionInk` label and a 1.5 pt `selectionInk` ring. A chip label sits in `OneLineFit`: it keeps one line whenever the room holds it (within a point of pixel rounding, so "12 hr" never breaks) and wraps only in really narrower room |
| `Avatar` + `Initials` | Gradient pair by id hash, initials in locale casing (Turkish `İ`; invisible bidi and direction marks around a name are skipped), decorative. Shows `photo` instead of the initials when there is one; screens pass it through `PhotoAvatar` (`Screens/Shared/Avatar/`, PHOTO-1), never by hand |
| `StatusChip.valueMissing` (D256) | The one "No price" chip of a service or option that waits for its value (Services rows, the editor, the readiness services row): `StatusChip` in `StatusPalette.valueMissing`, a 26 pt `amberBg` capsule with a 1 pt `amberEdge` stroke (3:1 on `bg`, `surface` and `sunken`, with and without Increase Contrast; `PaletteContrastTests`), the attention symbol always leading. Was `ValueMissingChip` (W2) |
| `StatusChip` | 26 pt capsule and a word, as drawn (no dot); with Differentiate Without Color the status' symbol leads the word, and a style that is not a status (`leadsWithSymbol`: `StatusPalette.place`) always shows its symbol. Its tone follows the one table below ("Status tones", D140b) |
| `SectionHeader` (D139a) | The one section title: `section` 18/600 `ink` (heading trait) and a `trailing` end, `.action` (a `.belloLink`, 44 pt without making the header taller, its identifier, optionally disabled), `.add` (the plus and "Add", D161), `.control` (a Filter menu) or `.note` (`footnote` `ink2`, an optional icon: "3 records", "🔒 Only you", a date); the title and its end share the line only while both fit whole, otherwise the end goes under the title (`LabelValueLayout`, ROW-1); a `.control` stays on the title's first line and the title wraps beside it, except at the accessibility sizes (D171). `placement` `.page` (24 pt above, 12 below) or `.inline` (spaced by its stack, a card or a native list's section header). With `opening` the title itself is a button with a chevron (a visit over its photos). Every section title of every screen is this view (rule 11) |
| `PhotoKindBadge` (D143) | What a photo shows (Before, After, Progress) over its top leading corner: `caption` white on the photo scrim (`FramingPalette`), a capsule, sentence case. 4.5:1 on a white photo, 7:1 with Increase Contrast (`PhotoKindBadgeTests`); the word is never cut: tiles are at least `minimumTileSide` (104 pt) wide, growing with the text. Screens use it through `RecordPhotoTile` |
| `PhotoAddTile` (D139e) | The dashed tile that adds a photo (Take photo, Library), a photo tile's size at the default text size (104 x 84, radius `tile`); its width grows with the text so a word never splits, and at the accessibility sizes it is a full-width row (icon + words) stacked under the photos. Every photo-adding place uses it (today the visit form). |
| `LabeledValueRow` (D139a) | One fact of a card: label `body` `ink2` and value `body` `ink` (the prototype's `.kv`), at least 44 pt, 16 pt in from the card's edges (`.cardRow`) or none (`.inset`), 8 pt above and below; side by side only while both fit whole, otherwise the value under the label (`LabelValueLayout`). One element for VoiceOver; a `verbatim:` value is read without its bidi isolates (an Arabic price). Details, Habits, health answers, import figures, Language and Region and every other label · value pair (rule 10). `.setting` (read-only among setting rows): title `bodyStrong` `ink`, value `body` `ink` (D139f). |
| `FieldHeader` (D139a) | The heading over a field or a group of choices: `metaStrong` `ink2`, heading trait, with `SectionHeader.Trailing` at its end (Clear, Select all) |
| `CardMetaLine` (D139a) | A card's first line (when, what kind) in `footnoteStrong` `ink2` with a status chip at its end, the chip under the words when both don't fit; an optional leading mark and a color for the hero surface |
| `ListCard` + `belloCard()` | Surface, hairline, `e1`, radius 24; inset dividers start at the card's text edge (16 pt) |
| `InsightTile` | Its area's wash (D158), the area's badge with its icon, `onBrandCard` numeral and label, Fraunces numeral (capped before AX3), one accessibility element; put tiles in a `FittingRow` with `fillsWidth`: side by side only while every label fits its share on one line (a third of the width left 75 pt and "Appointments" broke inside the word), heights matched, one under the other otherwise (ROW-1) |
| `HeroCard` + `HeroSurface` | Blue to purple with orange and pink glows in light, graphite with an orange glow in dark (D192), radius 30, `e2`; one per key screen; `showsSheen` and `padding` for a one-page screen |
| `FloatingBrandMark` (D178) | The brand icon floating, with a gloss crossing it and an orange glow under it; static with Reduce Motion. Plan's hero, the member card, the welcome |
| `ProWordmark` (D178) | "Bello Hub" with PRO in heavy tracking and a metallic shine; read as "Bello Hub Pro" |
| `AuroraBackdrop` (D178) | Three soft clouds of orange, pink and lilac behind a hero, fading out at the bottom |
| `EmptyState` | Composed shapes in the illustration fills (`roseFill`, `sageFill`, `peachFill`) with the screen's own symbol in `roseDeepText` (`EmptyStateArt`, D362: the calendar on an empty day, the bell on Alerts), the title in the serif (`subtitle`, held at accessibility2 so a long word never breaks), next action, and its buttons as `EmptyStateAction` values (`.primary`, `.secondary`, `.tertiary`, `.share`, `.choice`): the state lays them out itself, ways to start that each need a line (`.choice`: icon tile, title, line under it, optional badge, a tap or a share) as one `ListCard` of `SettingsRow`s above the buttons, every glass button at the full content width (the host's margin, 20 pt gutter), primary first, 12 pt apart, a failed page's "Try again" (`.retry`, CV-RE4, FD-72) as the neutral glass in a small capsule sized to its words (full width only when its words would not fit one line), the tertiary text actions under them, then an optional footnote (an address to copy). Artwork: the brand's composed shapes, which float slowly (`EmptyArtDrift`, 5 to 9 s each way, at most 10 pt, resting as every ambient motion; D161 E1), full screen and inline alike (D362), or `.neutral` (one neutral `IconTile`, 64 pt growing with the text up to 88 pt) for neutral news. No host stacks its own buttons beside a state. A button says what it does with its noun ("Add client", "New tag"); a bare verb only for system and escape actions (Try again, Close, Go back, Open Settings) |
| `CenteredScreen` (`.centeredOnScreen()`) + `OpticalCenterLayout` | A screen that is one block (a full-screen empty, missing or error state): the block sits a touch above the middle between the navigation bar and the tab bar (40 % of the free height above it, 60 % below), measured inside the layout by a `containerRelativeFrame` probe as the scroll view's visible height, which is the space between the bars on a tab, a pushed screen, a sheet and the Calendar's day page (never through a `@State`: a `GeometryReader` or `onScrollGeometryChange` feeding one, on the Calendar's day pages, left its toolbar menu dead about one time in three; the safe-area and content insets name the bars again, so subtracting them put the block 80 pt high); `centers: false` is the same container as a plain top-aligned stack, so a screen whose content switches (the Calendar's day page) keeps one scroll view, a notice or intro before it stays on top, and it is a scroll view, so it scrolls at the largest text sizes and keeps pull to refresh. Every full-screen state uses it; an empty state inside a section of a longer screen (Home's clear day, a profile's history or photos, an import list, a search sheet) stays inline |
| `SheetHeader` | Title, subtitle, the round system-glass close button (optional `closeIdentifier`), for native sheets that have no navigation bar; at the accessibility sizes the title goes under the close button; its foot is `SheetPrimaryBar` (D126) |
| `belloSheet`, `belloFullScreenCover` (`BelloSheet.swift`, SHEET-1) | The only way to present a sheet or a cover: the sheet's own background is `Palette.bg`, edge to edge; `systemSheet` / `systemFullScreenCover` for the share sheet, Safari and the scanner |
| `fitsSheetToContent()` (`SheetContentFit`, D140e) | On a small sheet's scroll view (`ScrollView` or `List`): the sheet opens at its content's height (header, bars and insets included) and can be pulled to `.large`; past the screen it is `.large` and scrolls. No sheet keeps a fixed `.medium` detent (it cut "New option" at AX3); only the system share sheet does. The sheets the W8 boards draw full height stay `.large`: Appears in (8Q), Always remember and its Write (10S, 14Q), Fill in (14I) |
| `BelloTextField` | 52 pt, radius 14, `sunken`, `.fieldBorder(focused:error:)` (the field's own border: 1.5 pt `fieldBorder`, 2 pt `roseText` while focused, coral on error; no second ring), error text; `isSensitive` turns off autocorrection; `identifier` goes on the text field itself |
| `InlineNotice` | Level 3 only (D125): `.safety` (coral) and `.warning` (amber); `.info` (slate, with an icon for what it is about: the client, a document, a copy, the clock; D147) is for the client areas and the forms, `.done` (sage, a check) for what she has just kept and stays on screen (7E). One size, the small one (title `metaStrong`, message `meta`, `Spacing.row` padding, 15 pt icon; `isCompact` is gone). At the accessibility text sizes the icon sits above the title, so the words keep the card's width and never break inside a word (SNAP-1). It can hold one short underlined link under the words (`Action`: "See in About Marina"), in its own color, 44 pt tall, read as its own element |
| `FormNotice` (`Screens/Forms/Components`) | An `InlineNotice` with the one way out as a link inside the box; used by every forms notice |
| `AddLinkButton` | "+ Add …" centered under a card, 44 pt tall: what adds one more of what the card lists |
| `RowWithEnd` | A row with an action at its end (Use, Restore, Change, the Saved step's small "Completed"); the action goes under the words when both don't fit, so no word breaks |
| `ValueDisclosure` | A short row that opens its own list in place: the name in bold, the answer under it, the system chevron (native `DisclosureGroup`). The rows under a visit's Reaction (board 15) |
| Notice levels (D125) | Every notice has a level: 1, a status line with no box (icon + `ink2`, the icon carries the tone); 2, an action line (dot, words, the action word, the whole row a button; several fold into "N notices"); 3, a card (`InlineNotice`/`ErrorNotice`, smaller, coral only for safety) for what blocks or is risky. One notice per place, the most serious first; gone when resolved. Each notice's level: `docs/plans/notice-levels.md`. The booking site uses the same levels (`StatusLine`, `Notice`, `pickNotice`) |
| `IconBesideText` | A card's icon tile beside its words, above them at the accessibility text sizes (the `InlineNotice` rule for cards that are not notices): Home's offers (`HomeOfferCard`, SNAP-1) |
| `WarningBadge` (`.warningBadge(_:isShown:diameter:)`) | A 22 pt amber disc with an icon on a round picture's outer edge at its bottom corner (like an iOS badge), ringed in `bg`; only the ring overlaps the circle, so it never covers initials or a face (HOME-3, `WarningBadgeTests`); grows with the text up to xxxLarge. Home's avatar while iCloud is full (D123). Hidden from VoiceOver; the view carrying it says the same in its value |
| `ScreenSeal` | The icon of a whole screen in a round wash (72 pt; 64 pt on the device approval refusal): colored by its area like `IconTile` (D158), or coral for a refusal (K10, K17). A row's icon stays an `IconTile` |
| `MenuChoiceItem` | One choice inside a system menu, checked when chosen, with its short line under the title (the price display menu, services E2, FD-58); a `Picker` option in a menu shows only its first line |
| `Skeleton`, `SuccessSeal` | See Motion for the seal. (`OfflineBanner`, the amber pill, is gone: offline is a status line, D125) |
| `PagedScroller` (D118) | Full-width pages that follow the finger and settle one at a time (the page asked for is put at rest again when the pages are rebuilt): the system's paging scroll view (`scrollTargetBehavior(.paging)`) over a lazy stack, `position` bound to the page in the middle, `onSettle` once a swipe comes to rest; when it first appears and comes to rest on another page than `position` (one launch in eight on the iPhone SE), it is sent there again. Mirrors in Arabic by itself; a vertical scroll inside a page never fights it. The Calendar's days and weeks and its week strip |
| `ScreenIntro`, `SettingsSection`, `FooterNote` | The three homes of secondary text (COPY-1, see Secondary text): the one short line under a screen's or a sheet's title; a titled block (18/600 heading, an optional one-line subtitle, then the content) for screens that are stacks of chips and cards rather than lists; a quiet note, with an icon where the drawing has one, under a form or a list. All three in `footnote` `ink2` |
| `MenuRow` (`Screens/Shared/Fields`, w5-axf2; it reads `SpokenLabel`) | A native menu picker whose whole row is the button: title (`bodyStrong` `ink` by default), the chosen value (`body` `roseText`, or `bodyStrong` `ink` when `showsTitle` is off inside a `LabeledFieldRow`) and the up-down chevrons, at least 56 pt high; title and value share the line only while both fit whole, otherwise the value goes under the title, left-aligned (`LabelValueLayout`, ROW-1). Every label + menu pair uses it: a `.pickerStyle(.menu)` outside it fails the build (`check-ui-patterns.py` rule 4). The choices are the system menu with its check mark. Spoken and Voice Control name: the title, then the value as shown ("Lock after, 1 minute"). Every settings, record, import and treatment-flow menu uses it (`MenuPickerRow` too), never the system's 34 pt menu capsule (F2-09, F2-16, F2-18) |
| `SegmentedChoiceRow` (`Screens/Shared/Choice`, D108, SEG-1 D113, D187) | The one segmented control: two to four options always in one row of equal cells (`SegmentGrid`, D136), never the system's capsule segments (D187, owner 2026-12-05: the rounded-square look of the forms canvas, everywhere). The row's words follow Dynamic Type up to the largest size at which every option fits whole on one line (`SegmentedChoiceForm.textSizes(upTo:)`, tried largest first in a `ViewThatFits`) and hold that size past it, with the Large Content Viewer on a long press; when nothing fits, her own size (at most the largest standard size, so the words keep following Dynamic Type) on up to two lines, breaking between words, a word still too long shrinking to 75 %. At the accessibility sizes options of several words never shrink below the largest standard size to keep one line: they break onto two lines there and stay large (MR-C15, FD-45). Never two rows, a cut word, a sideways scroll or a menu. The shared `MenuRow` with the same binding only for more than four options (a form, not a switch). `SegmentedChoiceForm` owns that rule (pure, tested). `titleStyle`: `.label` (`metaStrong` `ink2` over the row, a heading), `.rowTitle` (`bodyStrong` `ink`, in a settings card), `.menuOnly` (no title over the row; the menu row shows it), `.header` (a section header above names it; the menu row shows only the value). `placement`: `.page` (the menu row in its own tile card), `.listRow` (a row of a `ListCard`), `.inset` (already padded: the bare 44 pt menu row). Both forms carry the control's identifier; the grid's container also `<identifier>.grid.<columns>x<rows>`, the menu's `<identifier>.menu`. A `.pickerStyle(.segmented)` anywhere fails the build (`check-ui-patterns.py` rule 6) |
| `ChoiceLink` + `ChoiceRow` (`Screens/Shared/Choice`, D108) | The row of a choice made on its own screen: title (`bodyStrong` `ink`), the current choice (`body` `roseText`, or "Choose" / "None" in `ink2`) at the trailing end, the forward chevron (`ink3`; `chevron.forward` already points the reading way, so the row does not flip it); `leading` takes the client's avatar. At least 56 pt (44 pt as `isListRow` inside a native `Form`, which draws its own chevron); title and value on `LabelValueLayout` (ROW-1, D110): side by side only while both fit whole on one line, otherwise the value under the title, in any language and at any text size. One element: "Client, Maria Silva, button" |
| `ChoiceListView` (`Screens/Shared/Choice`, D108) | The list a `ChoiceLink` pushes: inset grouped `List` on `bg`, rows on `surface`; "New …" first (`AddRowLabel`), an optional "None" row, each option with an optional line under it and the avatar for clients; the chosen ones in `bodyStrong` with a `roseText` check mark and the selected trait. System search from 8 options (`ChoiceSearch`), `ContentUnavailableView.search` when nothing matches; loading, error and empty (with the add action) from `ScreenStateView` |
| `AddRowLabel` | The "+ New …" row that ends a list inside a form, a sheet or a day (guests, the calendar week, `ChoiceListView`). A screen that manages a list has Add in the list's header instead (`SectionHeader`, D167): plus and title in `bodyStrong` `roseText`, 56 pt, the whole row answers |
| `BrandMark`, `BrandLockup` | The app icon itself, stacked from its own two layers (`BrandMarkRelief` and `BrandMarkFront` in the asset catalog, copies of `BelloHub.icon/Assets/Relief.png` and `Front.png`) over the icon's background (`BrandPalette`: orange `#E84A10` in light and dark, like the icon; ivory "b" `#FAF5EB`) in the rounded square of the icon mask. The 2026-10-11 icon (orange background, ivory "b" with a sage relief) replaced the earlier sage tile. Used on Locked (64 pt), the privacy cover (72 pt) and the lockup. The layers come from raster cut-outs of the approved reference, not vector files. The name is "Bello" over "Hub" in one ink and one size (`BrandNameWord`, D165: Rubik Bold outlines kept as two vector images, so no font is bundled; the OFL asks nothing of outlines), never localized, always left-to-right |
| `BrandOpening` (D165) | The animated icon at one moment of `BrandOpeningTimeline` (a pure function of time, 1.95 s): one drop is born as the tip of the b and fills the letter (ivory in dark, orange in light until the orange opens behind it), the green comes out from behind, the orange opens from inside the bowl, the icon rises, keeping the size of the still icon from the first frame to the last (owner 2026-12-04), and "Bello" then "Hub" come out from under it as round blocks that slim into letters. Drawn in a `Canvas`; the melting is `alphaThreshold` over `blur`. The last frame is the icon itself, from the same two layers as `BrandMark`. Only `LaunchOpening` plays it: once per cold launch, over the app, until the first screen is ready; a touch skips it; Reduce Motion shows the still icon and name for half a second; VoiceOver goes to the screen under it; Face ID is asked when it ends. Back from the background nothing plays |
| `ChoiceMark` | The circle (one of several, a thick `selectionInk` ring once chosen) or square (any of several, filled with its check) before a choice. Used by the form to send |
| `ScoreRing` (D163) | Points out of the most there can be, as a ring in the forms color with the number in it; the part gained since the last answer is told apart by the line, and said in words beside it. Large on an answer, small at the end of a row, around a face in To see |
| `MessageBubble` (D163) | A message as the client gets it, in the messages teal with one small corner; its links use `roseDeepText` |
| `RangeBand` (D163) | Ranges side by side with name and span; one under the other when a word would not fit. The two washes only tell neighbors apart |
| `ToolbarConfirmButton` | Save, Add or the closing check of a toolbar (an editor always says the word; the bare check only closes or chooses): `role: .confirm` in `Palette.action` with an `onAction` label (D107, D147) |
| `RowPressStyle` (`.belloRow`) | Every row or card that opens something: 0.985 and a 3 % dim while pressed; with Reduce Motion a stronger dim only |
| `WordFitTitle` | A screen's big title written by her (a form's name): the `title` font while its longest word fits whole on one line, else `subtitle`, else the emphasis font, else that font at a smaller text size, so a long word is never split at the accessibility sizes (`WordFitLayout` in a `ViewThatFits`). A header for VoiceOver. Used by a form's page and the answer review |
| `PersonRow` (D160, `Screens/Shared/Avatar`) | The one row of every list of people, on `ListRowContent(isPerson: true)`: a 52 pt picture, 14 pt to the words and above and below, at least 80 pt (`PersonRowMetrics`), the separator from the name (in a card, `ListCard(dividerInset: PersonRowMetrics.dividerInset)`; at the accessibility sizes a card's lines start at its margin, where the words then are). Chips only for what needs her (a new answer, "Cancels often") and a tag; "First visit" is gray text in the second line and not shown when a booking is. Clients, client picker, choices of a client, form answers and links, follow-ups (and Home's Reach out), merge, import, waitlist, running late, block time. Home and calendar visits with a time at the end keep their size. The name is read without the isolate marks a caller may wrap it in (`Text(spoken:locale:)`). `check-ui-patterns` rule 20 |
| `ListRowContent` (ROW-1, D110) | The one row layout: an optional leading picture (avatar, icon tile, thumbnail), the title (wraps between whole words), the lines under it, the row's words (status chips, tags, badges, a small action) on their own line under those in a wrapping `FlowLayout`, and at the end only an `Accessory`: `.figure` (a time, a price in digits), `.count` (the rose capsule), `.icon`, `.chevron`, `.check`; there is no case for a word. At the accessibility sizes the figure and the count move under the title and the leading picture moves above it with the icons and the chevron at the end of that top line, so the title keeps the row's whole width (SNAP-1). In a native list the separator starts at the words (`.rowText` guide), whatever leads them (owner, 2026-12-03; `ListRowSeparatorTests`). Client, Home visit and count rows, More rows, action rows, consent, patch test, incident, week glance days, waitlist, no-show, session plan steps and the rest use it. See Row text layout below |
| `LabelValueLayout` (ROW-1, D110) | A label and its value (a setting and its choice, a fact and its answer, a title and its link) on one line only while both fit whole on one line; otherwise the value under the label, at the same edge. `labelColumn` is the form-row variant (`LabeledFieldRow`, 96 pt): the field beside the label while the label fits the column. The shared rows are built on it (`MenuRow`, `ChoiceRow`, `LabeledFieldRow`, `LabeledValueRow`, `SectionHeader`, `FieldHeader`, `CardMetaLine`, `LineWithAction`); a screen never uses it directly (`check-ui-patterns.py` rule 10, D139a) |
| `PriceField` (ONB-1) | The price of a `LabeledFieldRow`: decimal keyboard, the amount or its "Optional" prompt on the trailing edge where the duration menu's value sits, coral while what she typed is not a price. The service editor, its options and the add-on editor use it (the setup asks no price, D259) |
| `SegmentGrid` + `SegmentGridLayout` (D136, D187) | The segmented control of the app: the options in one row of equal cells, each cell at least 44 pt high to the touch (56 pt at the glove size) with its option whole on one line (Dynamic Type up to the size where all fit, then the Large Content Viewer; D136). A 32 pt rounded-square track (`Radius.segment` 12, D187) in the system's tertiary fill, a rounded-square thumb 2 pt inside it at the concentric radius (10) in `SegmentPalette.thumb` (#636366 dark, white with a soft shadow light), the words in San Francisco 13 pt (`Typography.segmentLabel`, medium when chosen) in `ink`; a check under Differentiate Without Color. The layout's ideal width is the columns times the widest cell (its option on one line) plus the gaps, so `ViewThatFits` takes a text size only while every word fits its cell whole; every cell takes the tallest cell's height; SwiftUI mirrors it in Arabic. The thumb slides to the chosen cell. VoiceOver reads one adjustable control, its name and the chosen option (swipe up or down to change), with the selection haptic. Custom because the system segmented control keeps fixed 13 pt words and is always a capsule (D187) |
| `FittingRow` | Buttons side by side only while every label fits on one line, stacked otherwise; `fillsWidth` gives equal shares side by side (offered the row's height, so they match) and full width stacked. Decides by the labels, not the text size, so a word never breaks in the middle ("appointme / nt" on an iPhone 15 Pro at a large size). Follows the reading direction |
| `FittingGrid` | Cards in equal columns while every label fits its column on one line, one per row otherwise (profession cards, tag colors) |
| `FlowLayout` | Wraps chips into rows and follows the reading direction (rows start on the right in Arabic; SwiftUI mirrors a custom layout by itself, so it places leading to trailing only, ROW-1); `wrapsLongChildren` lets a chip with a long label wrap instead of overflowing A child longer than the row wraps inside it (`wrapsLongChildren`, on unless a host turns it off). |
| `ClientLinkMessage` + `ClientLinkShareButton` (`Models/Messages`, `Screens/Shared/ClientMessage`) | A link to a client never goes alone: its sentence and the link are shared or copied as one text (booking link, form link, suggested time). `ClientLinkShareButton` (the share sheet) is only for a link meant for anyone: her booking page (booking settings card, "Fill this day", Share link). "Copy link" of the booking page stays the bare address, because it goes into a bio. |
| `ClientSendButton` / `ClientSendControls` + `ClientSendViewModel` (`Screens/Shared/ClientMessage`, rule `ClientSendPlan` in `Models/Messages`, D179) | The one way to send something to ONE client. The primary button opens her own chat with the text and link ready, so she only taps Send: "Open in WhatsApp", or "Send by SMS" when that is the app she used with this client last (remembered in `SendQueueService`) or her region's usual one. Under it, a link-style "Another way" menu: the other chat app and the share sheet (the screen's share words, e.g. "Share link"). With no number, or when neither chat app opened, the primary button is the share sheet; a failed chat is said in place (`StatusLine` "WhatsApp and Messages are not available"), never a surprise popup. Each send reports how it left (WhatsApp, SMS, another app, copied). Ids: the caller's main id, `<screen>.otherWay`, `.otherWay.whatsApp` / `.sms` / `.share`, `<screen>.chatsFailed`. Used by the form send (choose and link status) and the suggested time; "Send one by one" uses the same words and channel rule. |
| `OneLineFit` | One-child layout around a chip label: one line while the offered width is within 1 pt of it (reports the line rounded up to whole points), wrapped below that (LS-1) |
| `StepProgressBar` | One 4 pt segment per step, filled in `action` up to the current one (`hairline` after it); spoken as "Step n of m" |
| `TaskProgressBar` (form import fidelity, C10) | How far a long task is: what it is doing (`footnote` `ink2`), the whole percent rounded down in her digits (`footnote` `ink`, monospaced digits) and a determinate system `ProgressView` in `accent`. Words and bar keep a `Spacing.md` inset from the sides, so the first letter and the percent sit inside the dock's 36 pt corners (the percent ends where the bar ends; the percent never wraps). Directly above the screen's main button in its normal dock, never in a panel of its own; while the task can be stopped the main button itself reads Stop (same `belloPrimary` shape, one primary action, D212). Slides 0.25 s; jumps under Reduce Motion. One VoiceOver element (label, then the percent, updates frequently). Reading a form and Apple Intelligence's check in the import |
| `DateFieldRow` | The native compact `DatePicker` with its name beside it while both fit on one line, above it when not; the same name in both, so it grows in place (Dynamic Type audit); the picker keeps it as its VoiceOver name; still too wide, the date holds the largest text size at which it fits (Large Content Viewer, as D136). The compact picker never wraps its date, so a long date at AX5 used to widen the whole sheet past the screen. Every compact date field of a sheet (patch test, consent, day off) |
| `ToggleRow` | Title, optional line, one native `Toggle` whose label is the words, tinted `sage`; at the accessibility sizes its toggle style puts the same switch under the same words (only the arrangement changes, so the words grow in place). One switch element for VoiceOver, named by the words and framed by the row it draws, at every size. `spokenTitle` and `spokenSubtitle` give what VoiceOver reads when it differs from what is shown (an argument's bidi isolates) |
| `EditedTextInput` | One-line UIKit text input whose every change goes through the value's own rules, with caret, undo and composition kept (the gaps of SwiftUI's `TextField` are in the file). Only inside a field's box (`PhoneTextBox`) |
| `BelloNoteField` | Multi-line field with the same look as `BelloTextField` (S4); `lines` sets how tall it opens and how far it grows |
| `InlineTitleField` | A title edited where it is read (canvas FO-06, FO-07): serif words with no box (`title` by default, `screenTitle` for the form builder), an optional dashed line under it (`fieldBorder`, rose while typing, coral with an error), the error line under it. VoiceOver reads its label; the prompt shows while it is empty; Return ends the edit |
| `.fieldBorder(focused:error:in:)` | The one input border (`DesignSystem/Styles/View+FieldBorder.swift`): every text field, note, sign-in field and field-shaped menu; focus recolors the border itself (owner, 2026-11-28) |
| `TagDot` + `TagColor` | The tag color as a pastel fill inside a ring in the family's text tone; four tokens `rose`, `sage`, `peach`, `sand` (text, dot, outline each), unknown tokens read as `sand`; the ring is 3:1 or more on `surface`, `bg` and `sunken` (`TagColorContrastTests`) |
| `ErrorNotice` | An error line with an optional "Try again", for a read or save that failed (S4) |
| `FloatingDock` (D163 R5) | The bar that floats over a page on its own rounded surface, buttons where the screen's margins put them: the visit, the forms, and since D166 welcome, sign-in and the setup. Under it `isOnMist` is false. No edge line; with Increase Contrast a 1 pt `roundEdge` (`contrastEdge`, D196), as on the round actions, the notice count and the cover chips |
| `MistBackdrop` (D164) | The page of a client record with no photo and of its empty parts, Home, the visit and the forms, and since D166 More, Plan, welcome, sign-in, the setup and every `.centeredOnScreen()` state: four soft clouds (orange, the client's two colors, teal) over `bg`, on closed paths of 40 to 56 s, resting after 60 s (`AmbientTimeline`). Under it `isOnMist` is true, and orange text uses `roseDeepText` (`MistContrastTests`). With the plain page chosen in Appearance (D174) the root sets `allowsMist` false: every `MistBackdrop` draws only `bg` and `isOnMist` reads false everywhere, so the words take the tokens measured on `bg` (`MistEnvironmentTests`). No screen changes for it. The client's photo cover stays |
| `BackgroundChoiceTile` (D174) | Appearance's two background choices as small pictures side by side, as iOS Settings shows Light and Dark (a native `Picker` cannot show a picture): the real mist, or the plain page half dark and half light, with three lines of "text"; the name and a line under it; chosen = `surface` with the `selectionInk` outline and the action check, not chosen = `sunken` with an empty ring. One over the other from xxxLarge, where half a screen cuts long German words (`BackgroundChoiceTile.layout(for:)`). Component snapshot `BackgroundChoiceTileSnapshotTests` |
| `RoundActionRow` (D161 C4) | Up to four round 54 pt actions with a word under each, one of them orange; two of them stay together in the middle; words longer than one go on two or three lines under their circle (`RoundAction.words`); from xxxLarge, and where a whole word is wider than its place, one per line, icon beside word |
| `FilterMenu` (D161 H1, P1) | One native menu with the kinds of a list; its label names the chosen one |
| `TimelineRow` + `TimelineDot` (D161 H1) | Day and month at the start, a 10 pt dot in the area's color on a line (coral for a reaction, `ink2` for nothing to do, hollow for no day), the words; one column at the accessibility sizes, with the same words (`AnyLayout`), so they grow in place |
| `SegmentedProgress` (D161 A2) | A plan's sessions as 6 pt segments, done, current and ahead; past 12 one continuous bar |
| `AddChoicesSheet` (`Screens/Shared/AddChoices`, D161 A1, D1) | What one Add offers: a small sheet with one list card; the chosen one opens after it closes (`AddChoicesPresenter`) |
| `DataImage` | Image bytes (a vault photo or a scanned paper) drawn as an image; promoted from the treatment flow by D55 because two features use it |
| `ToastPill` + `ToastGlyph` (`Components/Toast/`, w5-toast1) | One opaque `ToastPalette.fill` pill, radius 24, 1 pt rim, `e2`, at least 46 pt high, as wide as its words (at most 560 pt): the kind's mark (done and sent: a plain 18 pt check or plane in the words' color; waiting and problem: a 26 pt disc; scaled with .subheadline), the words in `metaStrong` (never cut, they wrap) and at most one button, an underlined word in the words' color in a 44 pt target, on their line while both fit (D147-8). At accessibility sizes, or when a long button would leave the words under 140 pt (scaled), a toast with a button puts the button under the words, trailing (SNAP-1). The drawn check keeps its direction right to left (`CheckShape`). A toast without a button dismisses on a tap; any toast on a swipe down or the VoiceOver escape. Identifiers `toast.message.<kind>` and `toast.action`. Generic: `ToastHost` (`Screens/Shared/Toast`) reads `ToastService` and draws it |
| `PDFDocumentView` | A PDF from memory through PDFKit (`UIViewRepresentable`); nothing is written to disk (D55, the consent paper preview) |

Strings with arguments use a semantic key plus a default value, never `Text("key \(arg)")` (which looks up the key
`key %@`): `LocalizedStringResource("home.greeting", defaultValue: "Good morning, \(name)")`, with
`.localized(in: locale)` where the environment locale must apply.

### Client kit (KIT-1, D126, prototype "Um só jeito para tudo sobre o cliente")

The same pieces on every screen about a client. A flow about one client builds from these and never draws its own
version of them.

| Piece | Where it lives | Use |
|---|---|---|
| `ClientSummaryHeader` | `Screens/Shared/Client` | The compact top of a flow about one client: avatar, name, one "Important to know" line in `coralText` with the alert mark, chevron to her record. `style: .card` alone, `.embedded` as the first row of the flow's card; without `onOpen` a plain row. The line comes from `ImportantToKnow` (`Models/Client`), the one owner of "Important to know", which `BeforeVisitSummary` reads too: allergies, sensitivities, her record fields marked "show in Important to know" (`FieldEntry`, fed by RECORD-1), then the note; about two lines (90 characters), lists cut between words, then "and N more" counting what is left out; VoiceOver reads all of it. No line when there is nothing to know. Used in the export of a record; the visit form shows the client in its bar since D172 (`ClientBarHeader`) |
| `ClientBarHeader` | `Screens/Shared/Client` | The client in a system bar (D172, D175): her 24 pt face and name (`ClientBarName`), and under them her allergies and sensitivities in `coralText` with the alert mark, one line cut at the end (`ImportantToKnow.alert`); no allergy, only the name. One button: VoiceOver reads the whole alert and a hint, the Large Content Viewer shows it, text stops growing at xxxLarge so the bar keeps its height. The register screen shows it from the start (`visitForm.navClient`), the client record once the top has folded (`clientRecord.navClient`); a touch opens About |
| `BeforeVisitCareCard`, `BeforeVisitPart`, `BeforeVisitCheckRow`, `HealthFormNotice` | `Screens/Shared/BeforeVisit` | "Before you start" (F13, D310): one card. What to read first, from one rule (`Models/Record/BeforeVisitSummary`): Important (allergies and sensitivities, always whole, the allergy in the attention tone, "See all" opens her record), Remember, the note for this visit ("Written by the client" when she wrote it), Last time ("Note that day" when nothing was written); then only what may be missing, each with its steps small and side by side (#16, CV-AN2, FD-63: under the words while they fit, else from the card's edge, stacked in a `FittingRow` only when even that is too narrow; the regular control size also in the glove-size visit form, so the card is the same everywhere, CV-NT4): the health form (Send / Fill in here, or Ask by link / Update here once due), the consents that need her (Sign here / Send), the checks that ask for her (`BeforeVisitChecks`: a contraindication match, a patch test missing, watched, not noted or with a reaction; amber words); the screen's own rows (`extra`: the reminder, the photo reminder, a consent waiting); "Up to date" when nothing asks (CV-AN3); the footer line. Rules in `BeforeVisitCardRules` (pure). Home says it short in the next visit's summary (`HomeNextVisitSummary`: the allergy, what to remember, the note, D315). `HealthFormNotice` is the health form step on the record's cover (one notice at a time, `CoverNoticeOrder`, D313) and on an accepted booking request. In the visit form the client in the bar (`ClientBarHeader`, D172) opens her record on Info over the form (`ClientRecordSheet`), so the draft stays |
| `LeftToRightText` | `DesignSystem/Components` | A phone or an address she can select and copy: left to right in Arabic too, with no hidden marks in the text. Used in the client's About |
| `NewRecordFieldSheet` (`.newRecordField`) | `Screens/Shared/RecordFields` | The one new-field sheet. The door (More, the record, the visit form, a form question) fixes the place, about the client or each visit, which `FieldPlaceNotice` says before anything is typed; it stays open, with what she typed, until the save is confirmed (busy, error, ask before leaving), then hands the field back |
| `RememberAlwaysCard`, `RememberAlwaysSheet`, `KeepOnRecordSheet` (D307: one "Keep on record" sheet from a health form, her forms and a visit) | `Screens/Shared/RememberAlways` | "Always remember about <client>?", optional, after a visit (D163): one line with the first suggestion and Remember; "Other answers" opens the others and her own words (`RememberCandidates`; never what About already says). One tap keeps a line dated on the visit day, with Undo. A failed save says that the visit is saved and the line is not. A visit that could not be read says so, with Try again (`rememberAlways.unreadable`). Same content in the visit details menu, in a sheet |
| `BeforeAfterView` | `DesignSystem/Components` | A change in two boxes (`BeforeAfterBoxes`): the old value in a gray box (`sunken`, `ink2`), a reading-direction arrow, the new value in a green box (`metaStrong` `sageText` on `sageWash`, 8L), a small title over each ("Before", "After", or a date and "This answer"). The boxes stand side by side; `BeforeAfterLayout` puts one above the other at the accessibility sizes or when a word would not fit whole. `look: .outlined` (gray, 1.5 pt `selectionInk`) is for a second box that is a field she types in (it takes the orange focus border) and for two answers side by side. "Empty" for an empty value. VoiceOver: "Before: … After: …" |
| `NumberBadge` | `DesignSystem/Components` | The number of a row in an ordered list (the questions of a form): a gray circle (`sunken`, `footnoteStrong` `ink2`), wider for two digits, as large as the text asks |
| `ChangeConfirmSheet` | `Screens/Shared/Change` | The scaffold that confirms a change to something she has: ✕, the title and one short save word in the corner (`editorToolbar`, D271; "Save", never a longer one that cuts the title, CV-DP5), one intro line (`ScreenIntro`), the flow's content, "Before and after" + `BeforeAfterView` + "Nothing changes until you confirm." (shown only once something changes; once she typed, ✕ asks before it drops the words and a swipe does not close it, `changeConfirm.discard`), the Reason field when the change needs one (a correction of a locked record, where it is required: the prompt says "Why it changed", never "optional"), and what is missing at the end while Save is off (`note`: a correction says "The text is the same as now" or "Write the reason" before any tap, FC-24); `fitsContent` sizes a short one (Rename) to its content; `ground` puts a correction on the client's mist (CV-DP5) and leaves a rename on the plain page. For updating a field from an answer, corrections after 24 h and renaming a saved answer in use; Respostas salvas' Rename uses it today |
| `SheetPrimaryBar` / `.sheetPrimaryAction(...)` | `DesignSystem/Components` | The foot of a sheet: its one primary button, full width at the bottom. While the button is off because something is missing, `note` says what in one footnote line under it (as the incident form does); `Note.isDone` says with a check what was just saved. `style` makes it the second button. With `SheetHeader` it is the head and foot every client-flow sheet shares |
| `OptionCheckList` | `Screens/Shared/Options` | Her options as a list with a check (one or several, `OptionChipsRules`), every row as tall as a finger, ending in "New option", which opens the small New option sheet (`OptionAddSheet`) and hands the word back with "keep for next time"; where it is kept is the screen choice (`SavedOptionStoring` in `Managers/Options`). A long list shows the first ones and "All options", a pushed native list with search. A long press on a saved answer offers Rename and Delete from list, also as VoiceOver actions (`Manage`, D137). It replaced the chips (D163, R3) |
| `removalDialog` + `RemovalRequest` | `Screens/Shared/Confirmation` | The one archive/delete confirmation: `anchoredConfirmation` on what asked (`.control`, or `.removalRow(key)` for a swipe or a menu), destructive "Archive" or "Delete" and Cancel, the caller's title and one message line. Identifiers `removalDialog.archive` / `.delete` / `.cancel` (or the screen's own). Respostas salvas' Delete uses it; the older per-feature `deletionDialog`s move to it as MORE-1 touches them. Archive is reversible: ask before it only when archiving hides something she relies on |
| `LockedValueRow` | `DesignSystem/Components` | A value she cannot change here, as a row of a card (MR-C4, C5, C8; FD-24, FD-51): the name in `bodyStrong` `ink`, a small lock and the value in `ink2` at the end (a `LabeledValueRow` in the setting look), the reason as its VoiceOver hint. The kind of answer once a field exists, a catalog field's name, and a built-in item's name, On the record and In Important to know. Replaced `ReadOnlyField`, whose bordered empty-looking box read as a field to fill. |
| `SettingsRow` | `DesignSystem/Components` | Promoted from `MoreRow`: icon tile, title, optional line, chevron. With `ScreenIntro` (intro line), a native `Section` or `SettingsSection` (section header), Add in the section's header (`SectionHeader` `.add`), `EmptyState` and the system `EditButton` (reorder) it is the settings-list pattern of More and every Mais › Clientes screen |

#### Notice levels (D126; NOTICE-1 applies them app-wide)

Fewer, quieter, by priority, one at a time, where it matters, gone when resolved, AA contrast.

| Level | Component | When |
|---|---|---|
| 1 | `StatusLine` (`Components/Notices`) | A state that needs nothing from her: a small icon and one line, no box, `footnote` `ink2` (`amberText` for what is still to fill in, `coralText` when something failed, `sageText` when something just worked); a spinner while it runs; an optional title (`footnoteStrong` `ink`) above the words for an explanation that used to be a titled card (D125, like the booking site's). offline (`SyncNoticeLine`), "Starting hours" |
| 2 | `ActionLine` | Something to look at that does not block her: one line, a colored dot (`NoticeTone`), a short action at the end ("View", `roseText`), the whole row the button, 44 pt, on `surface` with a hairline. "iCloud is full" in Quick access and More (`ICloudFullLine`), "2 new · answer and check-in" on the record (RECORD-1) |
| 3 | `InlineNotice`, `ErrorNotice` (both the small size, D125) | Something that blocks, is at risk or failed: the tinted cards. Coral only for a client's safety; a save error sits next to the button that failed |
| — | `NoticeStack` | Several notices in one place: the first (the caller orders by priority) and a quiet "3 notices" line that opens the rest ("Show less" closes). Tags' load and save errors use it. With `showsCountAtEnd` (Home, D162) the first notice and a round "+2" share one line, except at the accessibility sizes |
| — | `NoticePriority` / `NoticeCandidate` / `NoticeLevel` | The one ordering rule (D125): safety, then blocking or failed, then actions, then status lines; ties keep the place's order. Each place lists its candidates in a pure type in its `Support/` (`HomeNotices`, `CalendarNotice`, ...), tested |

Where they stand (D125): Home has one line under the greeting (`home.notices`, `HomeNoticeLine`, "+2" at its end for the others: the time-zone row, hours that could
not be read, the page offer while her page is not online yet (first when it failed), a page out of date, then offline
or changes waiting; IN-10: the page offer never stands as a second notice beside the time-zone row); Calendar one line under its header (the time-zone
row, else the sync line; nothing while the day's error card shows). The booking page, share link, delete account,
booking request, scheduling warnings and block-time result follow `docs/plans/notice-levels.md`. The next-step card
("Your booking page is not online yet", "Fill this day") is the screen's next step, not a notice: it does not count
for one notice per place and stays below the notice line (coordinator, 2026-11-30). The page state follows the page
the server serves (D204): a page put online from her other iPhone reads online here too, never "not online yet".

### Choice pattern (D108, PICK-1, owner 2026-11-28)

One way to choose everywhere, the one Calendar, Settings and Reminders teach, in the owner's seven rules. The living
map of every choice in the app, with its status, is `docs/flows/choices-map.md`.

1. **Grows, one choice** (clients, services, products, quick replies, service categories, visits, countries,
   languages, time zones): one `ChoiceLink` row in the form, never an open list. Tapping it pushes a `ChoiceListView`
   on the stack the form sits in (a sheet's own `NavigationStack` included); the choice returns to the form as soon
   as it is tapped (tapping the chosen one returns too).
2. **Grows, several** (add-ons, tags, products used, her saved words, page languages): the same pushed list with check
   marks and Done in the bar; the row shows a short summary, up to two names joined with " + " ("Brow lamination +
   Tint"), then a plural count ("3 tags") (`ChoiceSummary`), or "None".
3. **2–4 short peers** (Calendar Day / Week, visit result at a glance, patch-test hours and result, incident severity,
   record sections, week start and clock, no-show period, photo compare mode, export audience, Add option scope,
   Block time scope): the segmented choice (`SegmentedChoiceRow`), one row of equal cells on a rounded-square track
   (`SegmentGrid`, D136, D187), its words no larger than the size at which all fit (SEG-1, D113; Row text layout
   rule 7).
4. **4–7 fixed options** (next session, block reason, affected area, cancel window, product kind, visit type with its
   long labels): the inline menu row (`MenuRow`), "None" first when the choice is optional.
5. **Yes/no:** `ToggleRow`. **Dates and times:** the native `DatePicker`.
6. **Filters** are one `FilterMenu` in the header of what they narrow (D161, D167). **Chips** only for one-tap quick
   picks side by side (free time slots, days, minutes late, insert-variable, a tag's color). A visit's options, a kind of
   answer, a reaction's answers and a correction's reasons are lists with a
   check (`OptionCheckList`, D163).
7. **Actions are never chips:** Compare, Add photo, Report incident, Keep / Edit / Drop, Offer, Send are
   `.belloSecondary` buttons (D107).

Rules every pushed list follows:

- **"New …" first** on every list of her data ("New client", "New service", "New add-on", "New tag", "New product",
  "New reply", "New category"): it opens the existing editor in place (`NewClientView`, `NewServiceSheet`,
  `NewAddOnSheet`, the tag alert, `OptionAddSheet`, `QuickReplyEditorSheet`), saves the item so it is offered next
  time everywhere, and comes back with it chosen (a single choice also returns to the form). Fixed system lists have
  no New row.
- **Edit and Delete on her own rows** (`ChoiceOption.isEditable`): the trailing swipe (Delete always tinted
  `SwipePalette.destructive`, Edit `SwipePalette.neutral`, never the tab tint) and the same two in the long-press
  menu. Delete asks with the same words and runs the same Service call as the item's management screen, and the form's
  choice drops it; a single choice that goes back to none keeps the list open. Everything she can create also has a
  management screen with edit and delete.
- **Search:** `belloSearch`, the one search of every list (owner, 2026-12-03, D151): the system's search as a
  magnifying glass at the top trailing corner, after the screen's other buttons; a tap opens the field (in the bar on a
  tab, above the keyboard in a sheet, as iOS places it) and the system's X ends it. Choice lists have it from 8 options
  (`ChoiceSearch.threshold`); clients search by name, phone and tag (`ClientSearch`), the rest by title and the line
  under it, ignoring case and accents. Forms and the list of forms to send have it from 8 too; the form she chose stays
  in sight, and a search that finds none says so. The address search keeps its field open: it has nothing to show
  before she types. Clients and the client picker keep it open too, on the page under the title
  (`belloSearchField`, the system's `navigationBarDrawer` field; CV-CL1, CV-EN2, FD-39, FD-47): finding someone is
  what those screens are for, and the newer client-and-visit boards draw the field there.
- **States:** loading (skeleton rows), error with Try again, empty with the add action as the primary button.
- **The row never clips:** `ChoiceRow` keeps the value beside the title only while each fits on one line; in any
  language where they don't (and at the accessibility sizes) the value goes under the title and the row grows
  (`LabelValueLayout`, the rule every label + value row shares, Row text layout).

Screens:

- **New appointment** is short and fixed: up to three recent clients as chips with the photo (`RecentClients`: seen
  last, then added last; only before a client is chosen), the Client row, one card of what is booked (the plan menu
  when she has one, Service, Add-ons, Visit type, Duration, guests), date and time. On the client's mist, with the main
  button in the `FloatingDock` (D170).
- **Home caps:** the rest of today and "To sort out" show three rows at most (`HomeBlockIDs`, `HomeToSort`), then
  "See all": the rest of today opens the day in Calendar; "To sort out" opens Alerts, or the pushed list
  (`HomeToSortListView`) while it has a line Alerts does not (answers to see).

### Phone field

One field for every phone she types: `PhoneNumberField` (setup, WhatsApp for clients, new and edit client) and, for the
number typed again, `PhoneConfirmationField`. Rules: `PhoneFieldEditor` over the engine (D154, D155). Words of every
problem: `PhoneFailureText`, one owner; the number is never quoted.

- **Look:** label, then the country control and the number, both 52 pt, `sunken`, `fieldBorder`. The control shows the flag
  and the code ("🇧🇷 +55"), the code alone when several countries share it and none is sure, and "Country" with none. At
  the accessibility text sizes the control goes above the number, and a long number gets smaller before it is cut.
- **Typing:** the number groups itself in the country beside it; the caret stays with its digit. Nothing is ever dropped.
  A whole pasted "+33 …" moves its code to the control; an unfinished "+" stays in the field. No problem shows per key.
- **Empty:** the prompt is an example number of the country, never put in as data. An empty field always has its country.
- **After 00:** a whole foreign number shows its own country, the one it is saved with.
- **Country list:** a sheet (a written exception to D108, so the form stays in place): `ChoiceListView` with flag, name and
  code, the business country first, `belloSearch` by name or code. Another country keeps every digit. A number with its
  own code keeps its country: a note under the field says why, and VoiceOver reads it.
- **Confirmation:** no control of its own. It is read in the first field's country unless its text has its own code.
- **Stored number:** shown and never read again until she touches it.
- **On Save:** one phone problem at a time (a bad number, then a confirmation that is another number). The first field
  with a problem comes on screen with its keyboard (`revealsFirstIssue`, `fieldFocusRequest`).
- **WhatsApp for clients:** a kept number her page cannot show stays in the field with the reason; it is never removed by
  itself.
- **Right to left:** the form mirrors; the number and the code stay left to right, at the leading edge.
- **Identifiers:** `<id>`, `<id>.countryMenu`, `<id>.countryList.list`, `<id>.countryList.<country code>`, `<id>.error`,
  `<id>.note`.

### Setup and where she sees clients (ONB-1, D115, 2026-11-28)

- **`IconTile`** (DesignSystem): the one icon tile of rows and cards: 44 pt (`compactSide` 28 pt in tile cards, beside the 28 pt check), `Radius.control` scaled, its color is its area's (`IconTile.Area`, D158), coral for a row that deletes, orange or neutral on a choice card; SF Symbols through `Icon`, outline. `SettingsRow`, Quick access, Services, Team, Products, quick replies and the Home cards use it.
- **`ChoiceCard`** gained a leading icon tile (rose while chosen, neutral otherwise), a short trailing detail ("75 min", at the row's end; the check takes a place only while chosen), a `.checklist` layout (an empty ring that fills with the check, the words, and room for a control at the end; at accessibility sizes the words go under the ring; a word wider than the card steps its text size down, `DynamicTypeSize.stepsDown`, and never splits), and a `.tile` layout for grids (compact tile and check on top, the title in `metaStrong` wrapping between whole words, `WordFitLayout`). Selection: `surface` + `selectionInk` outline + `action` check (scales in with movement, fades otherwise), `Motion.ease(fade)`, `.sensoryFeedback(.selection)`; press shrink from `ChoicePressStyle`.
- **`ChecklistRow`** + **`ReadinessChecklist`**: the readiness list of Ready and of Booking page (link, where you see clients, services, hours, WhatsApp on Ready). Built on `ListRowContent`: tile in its area's color (the chip says what is missing), title, value, note; under the words a `StatusChip` says how much the row matters until it is done (owner, 2026-11-28): "Required" (`StatusPalette.attention`, coral) only on what keeps the page offline (the link, the place, a service; D215), "Optional" (`completed`, grey) on WhatsApp while not set, "Check" (`pending`, amber) on the suggested starter hours; the sage check and no chip when done; chevron when the row opens something. On Booking page the section is titled "Before going online", and its notice says "Add the required items to go online" until the link, the place and a service are there, then "Ready to go online" (the hours may still say Check: they never block). The services row gives the real reason (D256, D261; `ServicesReadiness`, `ReadinessServicesWords`): services that only wait for their values show the amber "No price" chip (`.missingValue`, `ValueMissingChip`) and "Set your services' prices", and the row opens Set prices; with one bookable service the row is done and "Set N more prices whenever you like" still opens Set prices; no service, all switched off or no time say so under "Required". On the setup's Ready step (O4, `pricesAreNextStep`) services waiting for values are the next step, not a failure: "Set the prices before going online" in `ink2`, no chip and no check (`.nextStep`); Start stays enabled. "Your name" is always the first row (MR-O3): her name as the value and the sage check once set; "Add your name or your business name" and Required while it is missing. `isLit` draws a 2 pt accent outline round a row Go online found missing (below).
- **`PhoneNumberField`** (`Screens/Shared/Fields/Phone/`; its own section, "Phone field"), **`RegionChoiceRow`** (the region row of Language and region), **`WorkplaceModeCards`**, **`WorkplaceAddressRow`** (a field-like search button, then the picked address with Change), **`ServiceAreaField`** (80 characters, the travel-time line), **`AddressSearchSheet`** (system `searchable` list, Cancel, empty and offline states), **`ProfessionChoiceGrid`**, **`LinkAddressField`** inside **`LinkAddressSheet`** ("Your link", MR-B7: the field, her names' suggestions, "Clients open: …", Cancel and Save in the corner, and on a published page "Change your booking address?" anchored on Save; opened from Share your link's "Your link" row and Ready's Change).
- Setup: one mist behind every step (it stays while the steps slide), Continue and its line in the `FloatingDock` (D166). Steps done are `accent`. Header: the system glass back button (`.glass`, circle, 44 pt) beside the progress over the four counted steps (About, Where, Profession, Services); Ready has a `SuccessSeal` above its title and no progress.
- Screens: 1.3a "Where do you see clients?" (new), Ready rewritten (checklist, no import, no tiles), 6.7b "Where you see clients" (cards on top; address, who sees it and the preview only for her place; the area only for home visits), 7.1b Account › Profession (cards, Save in the toolbar), Home first-day card (Put my page online in one tap with a saved link; otherwise "Choose your link…" and Open Booking page).
- Screenshots: `OnboardingReviewUITests` (dark; `TEST_RUNNER_SCREENSHOT_LOCALES`, `TEST_RUNNER_SCREENSHOT_DIR`).

### Buttons (BTN-1, D107, 2026-11-28)

One native iOS 26 hierarchy for every screen and state, owned by `BelloButtonStyle` (`DesignSystem/Styles/`); screens
only pick a level. No screen builds a button look by hand (no fonts, fills or capsules on a plain button's label).

| Level | Helper | Look | Use |
|---|---|---|---|
| 1. Primary | `.belloPrimary` | Prominent glass (`.glassProminent`) tinted `Palette.action`, `onAction` label (near-black; white with Increase Contrast in light) | The one main next step. **At most one visible per screen or sheet** (mutually exclusive states may each have theirs) |
| 2. Secondary | `.belloSecondary` | Neutral glass (`.glass`), `ink` label, no border | Every other action with words |
| 2. on the hero | `.belloOnHero`, `.belloCompactOnHero` | Neutral glass kept dark, `HeroPalette.ink` label; the compact one 44 pt with `metaStrong` words | Actions on the hero (booking link card: Copy and Share, compact and side by side; its next step, Go online or once online View my page, is `.belloPrimary`, MR-BB13) |
| 3. Tertiary | `.belloTertiary` | Text only, `roseText` `calloutStrong`, full width, 56 pt | Skip, Not now, Keep this time: the light line under a primary |
| 3. Link | `.belloLink` | Text only, `roseText` `metaStrong`, sized to its words, at least 44 x 44 pt (56 pt under `.controlSize(.large)`) | See all in a `SectionHeader`, a link in a row or card, legal links |
| 4. Destructive | `.belloDestructive` + `Button(role: .destructive)` | Neutral glass, `coralText` label | The first step: it opens the confirmation |
| Small | `.belloCompactSecondary`, `.belloCompactDestructive` | The same glass, 44 pt high, `metaStrong` words and a tighter side inset | Up to three short actions side by side in one row (a visit to close: Completed, No-show, Cancel), in a `FittingRow` that stacks them when a word does not fit |
| 4. Confirmation | `.belloDestructiveConfirm` | Prominent glass in `destructiveFill` (the system red deepened so white reads on it), white label | Only the final in-body confirmation (Delete account's last step) |
| 5. Attention | `.belloAttention` | Prominent glass tinted `amberBg`, `amberText` label | The one button that takes her to what still blocks the screen's action (the visit bar's "2 missing", board 16). It replaces the primary while that action waits, so orange and amber never show together |

- **States.** Normal, pressed, focused and disabled are the system's own glass states (disabled: the system's dimmed
  glass, and the label at 40% like every other level, since the measured label color would otherwise stay full ink). **Loading:** `.buttonLoading(isWorking)` puts a spinner in the label color inside the button, keeps its size
  and color (it is not greyed out) and ignores taps; VoiceOver still reads the words. It is the one busy state of the
  app: on a shared row's button (`ListRowContent`: `SettingsRow`, `ActionRow`) the spinner takes the chevron's place and
  the row keeps its height. Any action that can take more than about 300 ms uses it on the button that started it,
  and the screen keeps a second conflicting action from starting (its ViewModel's re-entrancy guard). A spinner a screen puts in a label
  itself takes the label color too. **Reduce Transparency:** every glass level becomes an opaque capsule (`SolidStyle`):
  `action`, `destructiveFill`, `HeroPalette.raised`, or `surface` with a `fieldBorder` edge for secondary and
  destructive (`-uiReduceTransparency` turns it on in DEBUG). **Increase Contrast:** the system adds the glass rim; the
  label tokens switch to their enhanced pairs (7:1). **Dynamic Type:** labels are full width, centered and wrap to as
  many lines as they need up to AX5 (never truncated); at the accessibility sizes a glass level is a rounded rectangle
  (`Radius.card`) instead of a capsule, whose round ends took a third of a wrapped label's width and broke German
  "Buchungsseite öffnen" and Spanish "Permitir notificaciones" inside the word on an SE (SNAP-1). **RTL:** labels and icons follow the reading direction.
  **Targets:** every level is 44 pt or taller, 56 pt or taller under `.controlSize(.large)` (`BelloButtonStyleTests`).
  **Icons at large text:** at the accessibility sizes a button's icon sits above words that would not fit beside it on one line, so they have the whole width (`IconAboveLabelStyle`; German "Als abgeschlossen markieren" broke inside a word beside the icon); words that fit keep the icon on their line ("+ Add" over a section, CV-SO6, FD-43).
- **Contrast.** `ButtonContrastTests` measures every label on what is behind it (the page and a card for the glass
  levels, the solid fills for Reduce Transparency, the hero), in light, dark and both with Increase Contrast. White on
  the brand orange is 3.9:1, so the primary label stays `onAction` (4.75:1 light, 6.5:1 dark; 7:1 or more with
  Increase Contrast).
- **Toolbars and sheets.** Close and cancel are the system ✕: `Button(role: .cancel)` (discards edits) or
  `Button(role: .close)` (just closes) with no label, in `.cancellationAction`; confirm, save, done and add are the
  system ✓, `Button(role: .confirm)` in `.confirmationAction`, as Apple's apps do in iOS 26. The system gives them
  their spoken names; identifiers and keyboard shortcuts are unchanged. Toolbar icon buttons are system glass, never a
  custom background. `SheetHeader` (sheets with no navigation bar) uses the round glass close button.
- **Sheets are one surface (SHEET-1, owner 2026-11-29).** Every sheet and full-screen cover is presented with
  `belloSheet` / `belloFullScreenCover` (`DesignSystem/Components/BelloSheet.swift`), which set the sheet's own
  background to `Palette.bg` once, as the system does with its own sheets: a view narrower than the sheet can never
  leave the system's grey in strips beside it. No screen sets `presentationBackground` by hand. A system screen in a
  sheet (the share sheet, Safari, the document scanner) keeps the system's background through `systemSheet` /
  `systemFullScreenCover`. `StaggeredStack` takes the whole width it is offered (a scroll view whose content was
  narrower shrank to a column: the import result with nothing under its title). `check-ui-patterns.sh` rule 9 and
  `SheetSurfaceAuditUITests` (every reachable sheet, cover and pushed screen, edge pixels and the scroll view's
  width) hold the rule.
- **Destructive actions always confirm** (a confirmation dialog or an alert; undoable ones may use an Undo toast), and
  every destructive item in a dialog, alert or menu has `role: .destructive`; a swipe Delete that asks first is
  `SwipeDeleteButton` (red fill, no role on the swipe, see "Swipe action fills").
- **A question opens next to what asked (owner, 2026-11-28).** On iOS 26 a confirmation dialog is a popover whose
  arrow points at the view it is attached to; on Account it sat on the `ScrollView` and "Sign out of Bello Hub?"
  pointed at the middle of the screen. Every question is `anchoredConfirmation` (`DesignSystem/Components`), or a
  `...Dialog` built on it (`deletionDialog`, `discardChangesDialog`, the per-item deletion dialogs), attached to the
  control that asks: the button or row, the toolbar button, the ellipsis `Menu` when a menu item asks, the bar's own
  button (`RequestAnswerBar`'s Decline), `SheetHeader`'s close button (`closeQuestion:`). A question raised by a
  swipe, a long-press item or the edit-mode minus (their button is gone when it shows) is handed down to the list
  with `anchor: .row` (or `.row(\Item.name)` for a list keyed by words), and each row marks itself with
  `confirmationRow(id)`, so the arrow points at the row being deleted; `ChoiceListView` marks its rows by the option's
  id. A question that follows an action (Register the visit now? after Mark completed) opens from the button she
  tapped. `check-ui-patterns.py` rule 8 fails a `.confirmationDialog` outside `AnchoredConfirmation.swift`, a question
  on a screen, list, card or stack, and a swipe-Delete list whose rows are not marked; `ConfirmationAnchorUITests`
  (`assertAnchored`) checks Sign out, a client's Delete data, Language and region's Cancel and a Services swipe.
- **What she must know goes in the question's title (D365, FD-77).** iOS draws a confirmation's message in its own
  grey (2.9 to 4.4:1 on light glass), which the app cannot recolor; the title is about 11:1. So the title says the
  question and then what she must know before choosing (what is lost, what the client sees, what cannot be undone),
  and the message keeps only the detail she can live without. A line built in code goes under the question in the
  title too (`SignOutWarning.title`, Delete data's appointments to come, the link change's days).
- **Chips are choices, not actions:** `.belloChip(selected:)` keeps its capsule look.
- **Sign in with Apple (D114):** one component, `AppleSignInButton` (`Screens/Shared/AppleSignIn/`): Apple's own
  `SignInWithAppleButton` (label, logo, localization and right to left stay the system's; white on the dark page,
  black on the light one, rebuilt when the appearance changes because Apple's button keeps the style it was created
  with; its edge is 3:1 or more against `bg` in every appearance) clipped to a capsule at `BelloButtonStyle.standardHeight` (52 pt, the primary glass height), so it sits in the
  button hierarchy as the screen's primary action. Welcome, Sign in, Session expired and Delete account use it
  (`AppleSignInSection` adds the error line under it); no screen draws its own (`AppleSignInButtonTests`). Apple's
  label cannot hold a spinner, so while the step it started works (Apple answered, the server has not yet)
  `AppleSignInProgress` stands in its place: the same capsule, size and color (`AppleButtonPalette`: white on dark,
  black on light) with a spinner in the button's ink at its center (21:1, `AppleSignInButtonTests`); nothing moves,
  nothing can be tapped twice, and the other way in on the screen ("Use phone number instead", Send, "Not now") waits.
- The Design Catalog's Buttons section shows every level enabled, disabled, loading, at the glove size and with Reduce
  Transparency, and a shared row idle and loading.
- **The booking pages use the same levels (D109):** `web/src/components/Button.tsx` (`Button`, `LinkButton`,
  `ExternalLink`, `buttonClass`) with the variants `primary`, `secondary`, `tertiary`, `link`, `destructive`,
  `destructiveConfirm` (and `hero` on the portal's hero); same tokens, same one-primary rule.

### Row text layout (ROW-1, D110, 2026-11-28)

The owner's screenshot: "Primeira visita" beside a long client name broke into one syllable per line. The same
happened wherever a word shared a row with a title (status chips, "Today", "Tell", "Register", "Move", "Offer") and
wherever a label and a value split the width ("Região do negócio" beside "Itália", "Fuso horário do negócio" beside
its zone). One rule for every row and card, in every language and at every text size:

1. **The end of a row holds only what is short in every language:** a time, a count, a price in digits, an icon,
   the chevron, a toggle, a check (`ListRowContent.Accessory` has no case for a word).
2. **Every word goes under the title:** chips, tags, badges, status words and small actions sit on their own line
   under the title and its lines, in a `FlowLayout` that wraps them whole; they start at the leading edge.
3. **A label and a value share a line only while both fit whole on one line** (`LabelValueLayout`); otherwise the
   value goes under the label, left-aligned. The rule measures the two texts, not the text size: a fixed "stack at
   the accessibility sizes" switch let words break at the larger default sizes and in German, Turkish or Hindi.
4. **Words are never squeezed, truncated or broken letter by letter;** titles wrap between whole words. A row never
   has a fixed height: it grows (`minHeight`), so no line is clipped.
5. **Groups of buttons or tiles** sit side by side only while every label fits its share on one line
   (`FittingRow`, `FittingGrid`).
6. **Right to left:** SwiftUI mirrors a custom `Layout` by itself, so every layout places from the leading edge
   only. The earlier manual flips in `FlowLayout`, `FittingRow` and `FittingGrid` mirrored twice and put
   Arabic chips at the left (ROW-1 tests in `FittingLayoutTests`, `ListRowContentTests`).
7. **One segmented control, every word whole** (SEG-1, D113; D136; D187, owner 2026-12-05): the system segmented
   control cuts a word that does not fit its equal share ("Wochen…", "Seman…"), keeps its 13 pt words at every text
   size and is always a capsule, so every switch of two to four options is `SegmentGrid`'s one row on a
   rounded-square track. Its words follow Dynamic Type and stop growing at the size where all fit whole; only more
   than four options give the menu row. Until D187 the system segments showed while every word fit (`SegmentFitLayout`,
   removed); the owner chose the squarer look of the forms canvas for the whole app.
8. **A custom layout places a text with the proposal it measured it at** (none for one line that fits): placed in
   exactly the width it measured, a text can round past it and wrap or cut its last word. `FlowLayout`, `OneLineFit`
   and `LabelValueLayout` follow it, side by side and stacked (`LabelValueLayoutTests`).

Components: `ListRowContent` (rows), `LabelValueLayout` (pairs, inside the shared rows only: `LabeledValueRow`,
`FieldHeader`, `CardMetaLine`, `LineWithAction`; rule 10), `MenuRow`, `ChoiceRow`, `LabeledFieldRow`,
`SectionHeader`, `SegmentedChoiceRow` with `SegmentGrid` (one row).
`scripts/check-ui-patterns.py` fails the build on a `.pickerStyle(.menu)` beside a label (rule 4), on a word after
a `Spacer` beside text in an `HStack` outside the shared rows (rule 5) and on any `.pickerStyle(.segmented)` (rule 6).
`SegmentedChoiceRowTests` draws every segmented choice of the app in all fourteen localizations at 335 and 303 pt
and checks that no system segmented control shows, and `SegmentedChoiceFormTests`, `SegmentGridLayoutTests` and the `SegmentedChoiceRow`
snapshots (German, Portuguese and Arabic from the default size to AX5, SE and Pro Max) hold the one-row form;
`SegmentedChoiceUITests` reads them back from screenshots in German and Portuguese. Regression tests: a long German badge beside
a long name at 375 pt (default, AX3, AX5, Arabic), "Fuso horário do negócio", "Região do negócio" beside "Itália".
Exception: the calendar timeline's visit blocks keep one line, because their height is the visit's length; the day
list at the accessibility sizes shows every word.

### Secondary text (COPY-1, D111, owner 2026-11-28)

The owner, on More > Language and region: "the descriptions are too long and the app looks cluttered; make it lighter
and still say what's needed." Every line that explains rather than acts (a screen intro, a section subtitle, a footer
or note, a dialog message, an empty state's line) follows one style and six rules; the bellohub-copywriter writes the
words to them (`.claude/agents/bellohub-copywriter.md`, "Secondary text").

**One style.** Screen and sheet intros (`ScreenIntro`), section subtitles (`SettingsSection`'s `subtitle`) and
footers (`FooterNote`) render in `Typography.footnote` (DM Sans 13 pt, scaled by Dynamic Type) in `Palette.ink2`,
only through those components: no screen sets a size or color for them. That is the footer size of iOS's own grouped
lists, a step under the 15 pt row labels and the 20 pt section titles, so the controls carry the screen and the
explanation stays quiet. ink2 on `bg`, `surface` and `sunken` is measured by the contrast tests (4.5:1 or more, with
and without Increase Contrast).

**Six rules.**
1. A screen intro only if the title can't carry it; otherwise none. At most one short line.
2. A section subtitle only when it adds what the title doesn't say; one line at the default size on an iPhone 15 Pro
   in pt-BR (about 56 characters in English; the other languages within about 30 % of that). It never repeats the
   title and never says "this" or "here you can".
3. Footers and notes keep only consequences that matter (money, privacy, clinical safety, something irreversible, a
   surprise), in one sentence. An edge case is cut.
4. Information about privacy, clinical data, money, deletion or anything irreversible is shortened, never dropped.
   Legal texts, the App Store, push and the messages she sends to clients are outside these rules.
5. Plain words; nothing the control already shows (the toggle's title, the picker's value, the button); each
   language in its own native form, not a literal translation.
6. An empty state is a title, one short line and the action.

**Measured.** One line is 353 pt (393 pt minus the two 20 pt gutters) at 13 pt: about 56 characters in English and 52
in pt-BR. `SecondaryTextFitTests` measures every section subtitle and screen intro with the real font in every
localization: one line in en and pt-BR, at most 1.3 lines in the others (Arabic and Hindi, drawn in the system
fallback fonts, are checked by the screenshots). `scripts/check-strings.sh` fails when a `ScreenIntro` or a
`SettingsSection` subtitle key in `Screens/` is missing from that test's list. `SecondaryTextAuditUITests`
photographs the screens it touched in pt-BR, en and de.

### Design Catalog (DEBUG)

`-designCatalog` shows every token and component, with a menu for language (all fourteen, including right-to-left
Arabic and Hindi), text size (small to AX5) and appearance. Launch arguments: `-uiLocale <id>`,
`-catalogSection colors|typography|buttons|components|motion|toasts`, `-catalogTextSize small|standard|large|accessibility3|accessibility5`,
`-catalogDark`. `DesignCatalogAuditUITests` runs the accessibility audit (clipped text, element description) on
the catalog in `en`, `pt-BR`, `de`, `ar` and `hi`, at the default size and at AX5.

The Toasts section (w5-toast1) shows every kind with and without a button, and, launched from the app, live chips
(`catalog.toast.show.<kind>`, `.undo`) that raise a real toast through `ToastService` (`ToastCatalogDemo`);
`ToastCatalogUITests` uses them with `-uiToastHold`.

Review screenshots of the app in light and dark (Home, Calendar, Alerts, Clients, a client, the new-appointment sheet,
the catalog): `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots ONLY_TESTING=BelloHubUITests/ColorReviewUITests
scripts/test.sh full` (skipped in every plan otherwise). `-uiDark` runs the whole app in dark, because the iOS 27
simulator's appearance switch does not reach apps.

Home (D162) is on the mist (`MistBackdrop`, `isOnMist`), with no card around the page. From the top:

1. `HomeHeader`: the greeting, the date, her avatar (Quick access; amber cloud badge while iCloud is full).
2. `HomeNoticeLine`: one notice, the one that weighs most, "+2" for the others. The page offer, while her page is not
   online yet (`HomePageOffer`, its `HomePageOfflineCard`), is one of these notices (IN-10), not a separate card.
4. `HomeNextVisitCard`, the hero: "Next up · in 31 min", "Happening now", "Tomorrow, Friday" or the day; the time on its
   own line (`moment`, 40 pt); face, name, service and length; chips only when something is not normal (not confirmed, cancelled, no-show, at the client's; `HomeVisitChips`: confirmed and completed say nothing)
   and "until 17:30" while it runs; allergies and sensitivities (`HomeNextVisitSummary`), and "Last time" with a bar in
   the clients' color until the visit starts (IN-31; it used to show only in the ten minutes before). The whole card opens the visit. At the accessibility sizes there is no
   card and no face: the words stand on the mist with a line under them. On a clear day, an `EmptyState`.
5. `HomeActionRow`, on `RoundActionRow`: Open, Book, Register, Late. The order never changes; Open needs a visit, Late a
   visit of today whose client is in her list. Orange follows the moment (`HomePrimaryAction`): Open before, Register
   during, Book with nothing left today. Register during a visit writes down that visit, otherwise it asks for whom.
   Book and Register stay while the day loads (`HomeLoadingView`, the same shape in grey) or fails.
6. `HomeTodayTimeline`: the rest of today on a `TimelineRow` line (`isTime`: the time at the start, 46 pt, AM or PM under
   it), a dot in the agenda's color (grey for a visit that does not hold its time), name, service, "First visit" as quiet
   words (D160), chips. "2 left" opens the day in Calendar.
7. `HomeToSortSection`, "To sort out": one line by category, always in this order (`HomeToSort`): requests, time for the
   waiting list, visits to close, records to finish, visits left with Finish later, reminders, answers to see, people to
   reach out to, birthdays. Icon in the area's color, the count at the end. One visit to close opens in place
   (`HomeVisitToCloseRow`, open at once when it is the only line; its three small buttons Completed, No-show, Cancel sit
   side by side, `VisitToCloseButtons`, shared with the Alerts card, and stack when a word does not fit); one record opens its form; several open Alerts there.
8. One other offer (`HomeOffer`): new clients held or free registrations, else the page (drawn in the notice line, so
   nothing here), else notifications. All are
   `HomeOfferCard`: tile, title, line, a `.belloLink` and, when there is a second choice, a `.belloQuietLink` (ink).
9. `HomeWeekRow`, with a line above it and no card.

Text on the mist is measured by `MistContrastTests`, on the hero by `HeroContrastTests`. The chevron of the week row is
`ink2`: `ink3` is under 3:1 on the mist. Identifiers: `docs/plans/home-card-map.md`.

### Shared foundation (W2, D270 to D279)

Extracted from what the services build drew (D256 to D262) and adopted in Services, the reference screen; the canvas
tracks (master build plan W3 to W6) move their screens onto them. `check-ui-patterns.py` rules 23 to 26 keep new
files on them; their allow-lists name the files each track still moves.

| Component | Notes |
|---|---|
| `View.screenMist()` / `View.onClientMist(_:)` (D270) | The brand's mist behind a screen, and a client's own mist behind her pages and the sheets opened from her record or appointment (decision 1). Plain (D174) still draws the plain page. `ClientMist` moved here from Screens/Shared/Client. |
| `editorToolbar(_:hasChanges:canSave:needsChange:isSaving:hasFailed:presentation:idPrefix:onCancel:onSave:)` (D271) | "Save" in the corner (`ToolbarConfirmButton`, `common.save` unless the editor says "Add"), dimmed until something changed (unless `needsChange` is off: an action such as Pause, a new item valid as it opens) and while it cannot save; "Saving…" (`common.saving`) while the write runs, with Cancel and the swipe held, and "Try again" (`common.tryAgain`) after a failed one (boards 14I-14J; replaces `SheetConfirmButton`); Cancel asks before dropping a change (`DiscardChangesDialog`, moved here); no swipe down with changes; on a pushed form Back becomes Cancel once there is a change; a save that asks first passes its question as `saveQuestion`, put on the corner Save so it opens from it (the Your link sheet's "Change your booking address?", SET-05, MR-B7). Ids `<prefix>.cancelButton`, `.discardButton`, `.saveButton`. Services: service, package, option, add-on and Set prices. |
| `saveOnLeave(focused:perform:)` (D271) | A typed field of a settings screen saves when it loses the focus or the screen goes away. |
| `AddMenu` / `AddMenu.single` (D272) | "+ Add" (`common.add` with the plus before it, as the boards draw it: L1, MR-C2, CV-EN2; FD-47) in the top corner of every list and picker (the client pickers and What to record too), a native menu when more than one thing can be added. Services keeps `services.addButton` and `services.add.*`. In a section title (Documents) `fillsTarget: true` draws it as the section titles' accent "+ Add" link and makes it a 44 pt target. |
| `ItemStateLine` + `ItemStateSwipeButton` + `itemStateAction` (D273) | A switched-off item says so in grey under its words ("Switched off"); the leading swipe and the long-press menu switch it ("Switch off" / "Switch on", `SwipePalette.positive`, D363); VoiceOver gets the same action. Services, add-ons and What to record rows. |
| `swipeRowActions(_:)` + `SwipeRowActions` + `SwipeRowActionButtons` + `SwipeEditButton` (D363) | The one swipe rule of a list row of hers: trailing Edit (pencil, `SwipePalette.neutral`, `choice.action.edit`) then Delete (`SwipeDeleteButton`) on what she created, leading Switch off / on (`ItemStateSwipeButton`), all of them in the long-press menu (Edit first, Delete last); `swipeRowSwipes(_:)` for a row whose menu `reorderActions` draws. Sides with nothing show no swipe. |
| `StatusChip.valueMissing` (D256, D273) | The one chip: `ValueMissingChip` folded into `StatusChip` as `StatusPalette.valueMissing` (attention symbol always, amber fill, `amberEdge` stroke through `StatusStyle.edge`). `ChecklistRow` shows it through `chip(for: .missingValue)`. |
| `InlineChoiceRow` / `InlineChoiceList` (D274) | A checked list in place: optional icon tile, words, an optional line, the check at the end while chosen (`roseText`); `reservesTrailing` keeps a control's place. Replaced `ChoiceCard`, deleted in W7 (the cancel and no-show sheets were its last callers). The setup's services step is the first caller (`ServiceChoiceRow`, rows in one card per category). |
| `fieldError(_:identifier:inset:)` (D275) | A field's error under the field, inside its card, coral footnote, read as it changes. Services' name and price errors, the price card, Set prices. |
| `FailureNotice` / `.failureNotice(_:identifier:retry:)` (D275) | A failed read, save or send: one level-3 notice (`ErrorNotice`, D125) with "Try again" (`common.tryAgain`), in the screen's notice slot or pinned under the bar. Replaces failure alerts. |
| `LiveResultLine` (D276) | One live line under a control ("Clients see: $60"), `meta` `ink2`, updates for VoiceOver. The price card's line. |
| `SettingsRow` `status` + `isLit`, `litOutline`, `LinkedSettingRow` (D273, D276) | A settings row says its state in grey under its subtitle and can be lit (the accent outline `ChecklistRow` had); a setting shown away from its home is a `LinkedSettingRow` (name, current value, where it lives, chevron). |
| `SkeletonList` (D276) | A list while it loads: three `Skeleton` rows on the row surface. Services. |
| `BelloNoteField(appearsIn:)` + `NotePlace` (D278) | The note field's live line "Shows in: …" under it; `Models/Notes/NotePlace` words the places (Important to know, the appointment's day, a visit). |

Models moved for the rules fixture: `OpenTimes` (Models/Agenda) and `SlotPreviewBuilder` + `SlotPreview`
(Models/Booking). `Appointment.noteByClient` (D278, sealed with `privateNote`) is the decision-8 flag; track D sets it
on the accept path.

**`.alert(` sites (rule 25):** naming alerts stay native (new category, rename category, new tag). Failure alerts
become `FailureNotice`: Alerts (attach, keep check-in) and the unproven-bookings card, the appointment and Edit
appointment (C2/D); clients list and profile calls, delete data, edit, merge, new client, knowledge (C1); saved
options (B); the form review save (C1). None was in Services.

## Screen inventory

| Screen | Folder | ViewModel | Identifiers |
|---|---|---|---|
| Root (state gate) | `Screens/Main/RootView` | `RootViewModel` | none |
| Main (five-tab shell) | `Screens/Main/MainView` | none | none (the system tab bar does not pass identifiers to its buttons; UI tests find tabs by position) |
| 1.1 Welcome | `Screens/Welcome/WelcomeView` (`WelcomeContent`, `WelcomeIntro`, `WelcomeActions`, `Loop/` (the loop's stage, scene, caption row and pause button), `Support/WelcomeLoop*` (beats, tracks, geometry, clock), `Support/WelcomeFit`, `Support/WelcomeColumnLayout`) | `AppleSignInViewModel`, `WelcomeLoopViewModel` | `welcome.headline`, `welcome.loop`, `welcome.loop.pause`, `signIn.appleButton`, `welcome.phoneButton` |
| 1.2 SignIn | `Screens/SignIn/SignInView` | `SignInViewModel` | `signIn.title`, `signIn.phoneField`, `signIn.countryMenu`, `signIn.sendButton`, `signIn.codeField`, `signIn.verifyButton`, `signIn.resendButton`, `signIn.differentNumberButton`, `signIn.switchModeButton`, `signIn.backButton`, `signIn.error`, `signIn.phoneError` |
| Setup (1.3 to 1.10) | `Screens/Onboarding/OnboardingView` (+ `SetupView`) | `OnboardingViewModel` | `onboarding.<step>.title`, `onboarding.<step>.continueButton`, `onboarding.backButton` |
| About you (new, S3) | `Steps/AboutStepView` | shared | `onboarding.about.nameField`, `onboarding.about.businessField` |
| 1.3 Profession | `Steps/ProfessionStepView` (under the grid, for injectors and foot care: "What you call your clients", a `ListCard` with the `MenuRow` of `ClientTerm` already on Patients and a footnote that says where it came from and that Language and region changes it later; forms plan 12.5, `ClientTermSuggestion`) | shared | `onboarding.profession.choice.<id>`, `onboarding.profession.clientTermMenu`, `onboarding.profession.clientTermNote` |
| 1.4 Your services | `Steps/ServicesStepView`, `Rows/ServiceChoiceRow` | shared (`OnboardingProgressStore` keeps it across a relaunch) | `onboarding.services.choice.<id>`, `onboarding.services.edit.<id>` (the pencil, on chosen rows), `onboarding.services.section.<profession>`, `onboarding.services.category.<profession>.<category>` (a category heading, when the profession's suggestions fall in two or more), `onboarding.services.status`, `onboarding.services.droppedLine`, `onboarding.services.addCustomButton`, `onboarding.services.laterNote` |
| 1.5 CustomService (sheet): add hers, or edit a row (canvas O3: name, duration and category only) | `Onboarding/CustomServiceSheet`, `Rows/SetupCategoryRow` (the category's `ChoiceLink` and `ChoiceListView`) | local `@State` | `customService.nameField`, `nameError`, `durationMenu`, `categoryRow`, `category.list` / `category.<index>` / `category.none` / `category.newButton` (the pushed list; the new-category alert's `category.nameField`, `category.addButton`), `laterNote`, `addButton` / `saveButton` (the toolbar's confirm button), `restoreButton` (an edited suggestion), `removeButton` (one of hers), `cancelButton` |
| 1.6 Terminology | removed from the setup (routine-a): the word for clients is in 7.2 | | `languageRegion.clientTermMenu` |
| 1.7 Tags | removed from the setup (routine-a): defaults stored, edited in More, Tags | | |
| 1.8 Record | removed from the setup (routine-a): defaults stored, edited in More, Record fields | | |
| 1.9 Permissions | removed (routine-a): each permission is asked when its feature is used; notifications from Home once a visit is coming or her page is online, and on the booking page settings and Share your link once the page is online (ENTRY-02, rule `NotificationOffer`, card `Screens/Shared/NotificationOffer/`) | | `home.today.notificationsButton`, `bookingSettings.notificationOffer[.button]`, `shareLink.notificationOffer[.button]` |
| 1.10 Ready | `Steps/ReadyStepView` | shared | `onboarding.ready.title`, `onboarding.ready.continueButton`, `onboarding.ready.error` |
| 1.11 Locked (9G: a lock in a `peachWash` seal, title and line in the middle, Unlock and "Can't open it?" at the bottom) | `Screens/Locked/LockedView` | none (reads `AppLockService`) | `locked.title`, `locked.unlockButton` (the only unlock button: the system sheet offers the passcode, ENTRY-06), `locked.error`, `locked.helpButton` ("Can't open it?" dialog: `locked.help.contactButton` mails support, `locked.help.signOutButton` signs out and keeps every record). Without a key that opens her records it is K4 instead (W6, D349) |
| K4/K5/K20 Device access (canvas aparelhos-chaves-2026-12): "Open Bello Hub on your iPhone 15 Pro" with the 6 digits (`ApprovalNumber`, Typography.moment, monospaced, struck when expired), the time left, "Use spare key" and "I don't have another device"; K5 "Approved on your …" opens the app; K20 "This request has expired" with "Ask again" (one label with or without a number) | `Screens/DeviceAccess/DeviceAccessView` | `DeviceApprovalService` (new-device side) | `deviceAccess.title`, `approval.number`, `deviceAccess.waiting`, `deviceAccess.approved`, `deviceAccess.newNumberButton`, `deviceAccess.recoveryKeyButton`, `deviceAccess.noOtherDeviceButton`, `deviceAccess.signOutButton` |
| K14 Use spare key (sheet) | `Screens/DeviceAccess/RecoveryKeyEntrySheet` | `DeviceApprovalService.useRecoveryKey` | `recoveryKey.field` (AutoFill password field, cleared on each try), `recoveryKey.openButton`, `recoveryKey.wrong` |
| K22/K23 No other device: the honest screen (what a new key means: records made with the old key stay closed) and its one confirmation (`anchoredConfirmation`) | `Screens/DeviceAccess/NoKeyView`, `NoKeyContent` | `AppLockService.startWithNewKey` | `noKey.title`, `noKey.newKeyButton`, `noKey.confirmButton`, `noKey.lookAgainButton`, `noKey.recentSignIn` (SEC-07: sign in again), `noKey.failed` |
| K7/K9/K10 A new device wants access (sheet over the app on her device) | `Screens/Shared/DeviceApproval/DeviceApprovalSheet` | `DeviceApprovalService` (approver side) | `deviceApproval.device`, `deviceApproval.showNumberButton` (a sheet opened by the app joins only on this tap, D349c), `approval.number`, `deviceApproval.approveButton` (fresh Face ID, K8), `deviceApproval.notMeButton`, `deviceApproval.approved`, `deviceApproval.refused`, `deviceApproval.seeDevicesButton`, `deviceApproval.cannotApprove`, `deviceApproval.answeredElsewhere`, `deviceApproval.failed` |
| K11/K13 Spare key offer (sheet; once after the setup, and from Privacy) | `Screens/Shared/RecoveryKey/RecoveryKeyOfferSheet` | `RecoveryKeyManager` | `recoveryKey.offer.title`, `recoveryKey.saveButton` (iOS's own "Save password?" sheet, K12), `recoveryKey.notNowButton`, `recoveryKey.offer.failed`, `recoveryKey.saved.title`, `recoveryKey.doneButton` |
| K15 Devices and key (section of Privacy and security, after the lock) | `Screens/Privacy/Devices/DevicesSection` | `DeviceApprovalService`, `RecoveryKeyManager` | `privacy.devicesRow` (names and count), `privacy.recoveryKeyRow` ("Saved to Passwords on …" or "Not saved") |
| K16/K19 Devices (push from Privacy) | `Screens/Privacy/Devices/DevicesView` (`DeviceRow`) | `DeviceApprovalService` | `devices.row.<deviceId>` (this iPhone first, "This iPhone"; others "Last used …"), `devices.removeAction` (swipe; not on this iPhone), `devices.confirmRemoveButton`, `devices.recoveryKeyRow`, `devices.failed`; K19 is the toast "… removed" |
| K17/K18 One device | `Screens/Privacy/Devices/DeviceDetailView` | `DeviceApprovalService.remove` | `deviceDetail.findMyRow` (opens Find My), `deviceDetail.removeButton`, `deviceDetail.confirmRemoveButton` (`anchoredConfirmation`: removing is a local drop on that device, nothing of hers is deleted, D342) |
| K21 / removed notice (sheet over Welcome, once) | `Screens/DeviceAccess/RemovedHereSheet` | none (`DefaultsKey.removedHereNotice`) | `removedHere.title`, `removedHere.signInButton` |
| Account deleted (over Welcome) | `Screens/Account/Sheets/AccountDeletedSheet` | none (reads `AccountService.completedDeletion`) | `deleteAccount.doneTitle`, `deleteAccount.doneButton` (the session already ended when it shows; a swipe also closes it) |
| 7.11 Session expired (sheet over the app) | `Screens/Main/Support/SessionExpiredSheet` | `AppleSignInViewModel` (reads `SessionService.showsExpiryPrompt`) | `sessionExpired.title`, `sessionExpired.appleButton`, `sessionExpired.notNowButton` (a 401 or a token that cannot be refreshed; "Not now" pauses it for 15 minutes) |
| Other workspace (D-B) | `Screens/OtherWorkspace/OtherWorkspaceView` | `OtherWorkspaceViewModel` (`AccountService.eraseWorkspaceOnThisIPhone`) | `otherWorkspace.title`, `otherWorkspace.signOutButton`, `otherWorkspace.eraseButton`, `otherWorkspace.eraseConfirmButton`, `otherWorkspace.error` |
| 2.1 Home | `Screens/Home/HomeView` -> `HomeContentView` (`Header/`, `Card/`, `Today/`, `ToSortOut/`, `Offers/`, `Week/`, `States/`) | `HomeViewModel` (reads `AgendaDigestService`, `FollowUpQueueService`, `FormResponseService`; `HomeMoment`, `HomePrimaryAction`, `HomeToSort`, `HomeOffer`) | `home.*` (`docs/plans/home-card-map.md`) |
| Choose client (sheet, from Home's round action "Register", D162; the search field open on top, "Recent" before everyone, CV-EN2) | `Screens/Shared/ClientRecord/ClientPickerSheet` | none (filters `AgendaDigestService.clients` with `ClientSearch`; `RecentClients` from its visits) | `clientPicker.list`, `clientPicker.client.<uuid>`, `clientPicker.empty`, `clientPicker.cancelButton` |
| Time-zone notice (one row with a menu, Home and Calendar; D125 retired Home's card) | `Screens/Shared/TimeZoneNotice/` (`TimeZoneNoticeView` -> `TimeZoneNoticeContent`, `TimeZoneNoticeRow`, `Support/TimeZoneNoticeText`) | `TimeZoneNoticeViewModel` (reads `TimeZoneNoticeService`, whose `mismatch(businessZoneID:now:)` also tells Home and Calendar whether it shows, `ProfileService`, `BookingSetupService`; rule `Models/Business/TimeZoneMismatch`) | `home.timeZoneNotice[.usePhone, .keep, .languageRegion, .error]`, `calendar.timeZoneNotice[.usePhone, .keep, .languageRegion, .error]` |
| 2.7 To reach out (2.8 Win back is its "Not back" filter) | `Screens/FollowUps/` (`FollowUpRow`) | `FollowUpsViewModel` (`FollowUpQueue`, `FollowUpAction`) | `followUps.*` (`followUps.filter.<filter>`, `followUps.row.<client>`, `followUps.reason.<occurrence>`, `followUps.action.<occurrence>`) |
| Client message (sheet, `AgendaSheet.clientMessage`) | `Screens/Shared/ClientMessage/` | `ClientMessageViewModel` (`ClientMessageComposer` is pure; nothing is sent by the app, D14) | `clientMessage.*` |
| 7.11 Shared states | `Screens/Shared/States/` (`ScreenPhase`, `ScreenStateView`, `ListLoadingView`) | none | caller-defined |
| 2.2 Clients (on the brand mist in every state; the search field open under the title; "Not back" is an `ActionLine`, `clients.winBack`, D166, over the whole list and on its filter, `ClientsWinBackStrip`, CV-CL1) | `Screens/Clients/ClientsTabView` (stack, `ClientsRoute`) + `ClientsView` | `ClientsViewModel` | `clients.empty`, `clients.row.<uuid>`, `clients.filters` (the menu), `clients.filter.<filter>`, `clients.addButton`, `clients.empty.addButton`, `clients.empty.importButton`, `clients.empty.shareLinkButton` |
| 4.1 Client record (the center of a client) | `Clients/Profile/ClientProfileView` (`Cover/` (`ClientCover`, `ClientCoverWords`, `ClientCoverChips`, `ClientCoverPhoto`, `ClientCoverActions`, `ClientCoverNotices`, `ClientCoverSkeleton`), `ClientNewsLine`, `ClientRecordSectionPicker`, `ClientRecordActionsMenu`, the bar's `ClientBarHeader` (`Screens/Shared/Client`); sections `History/` (`RecordTimelineSection`, `RecordTimelineLine`, `RecordTimelineRow`, `RecordEventRow`, `VisitTimelineRow`, `TimelineBookingRow`, `NextBookingRow`), `Photos/`, `Info/` (the About tab: `AboutClientCard`, `SessionPlanCard`, `HabitsCard`, `ClientNoteSheet`, `ClientFieldFillSheet`, plans), `Documents/` (one list: `ClientDocumentsSection`, `ClientDocumentRow`)); pushed from the agenda as `Screens/Shared/ClientRecord/ClientRecordScreen` | `ClientProfileViewModel` (pure: `ClientTimelineBuilder`, `RecordTimelineBuilder`, `RecordChanges`, `ClientNews`, `ClientFieldRows`, `PhotoGroup`, `ClientCoverLine`, `ClientCoverAction`, `RecordTabFold`, `RecordTimelineGroup`, `AboutClientRow`, `ClientDocumentGroups`, `ClientPhotoCounts`, `HabitsSummary`); Documents owns a `ClientHealthViewModel` | `clientProfile.*`, `clientRecord.news`, `clientRecord.photoOffer[.use, .notNow]`, `clientProfile.line`, `clientProfile.photoMenu`, `clientRecord.navClient[.name]`, `clientRecord.bar.registerButton`, `clientRecord.registerButton`, `clientRecord.sections`, `clientRecord.menu[.edit, .book, .message, .call, .newPlan, .sendForm, .sendLink, .incident, .export]`, `clientRecord.history`, `clientRecord.timeline.filters`, `clientRecord.timeline.filter.<all, visits, answers, checkins>`, `clientRecord.timeline.<kind>.<id>`, `clientRecord.timeline.change.<key>`, `clientRecord.visit.<id>`, `clientRecord.pending.fill.<id>`, `clientRecord.unlinked[.organize]`, `clientRecord.photos[.filters, .filter.<id>, .latest[.<id>], .compare, .counts, .organize, .needTwo, .photo.<id>, .visit.<id>, .openVisit.<id>, .createPost.<id>, .sessions.<id>, .session.<id>, .createPost.sessions.<id>, .createLatestPost]`, `clientRecord.info`, `clientProfile.knowledge[.header, .<list>, .note, .field.<key>]`, `clientRecord.remember.newField`, `clientNote.<sheet, line.<id>, since.<id>, remove.<id>, writeAnother, newLine, save, cancel, discard, error>`, `clientRecord.fillField.<save, cancel, discard, error>`, `clientRecord.documents[.form.<id>, .consent.<id>, .patchTest.<id>, .review, .add[.sheet, .close], .sendForm, .addConsent, .recordPatchTest, .export]`, `clientRecord.about.add[.sheet, .close, .<row>]`, `clientProfile.habits[.toggle]` |
| Visit details (pushed, `RecordRoute.visit`; sheets: Use as base, Visit day) | `Screens/Records/Visit/` (`VisitCoverPhotos`, `VisitDetailHeader`, `VisitDetailActions`, `VisitAnswersLine`, `VisitPhotosCard`, `VisitLinksCard`, `VisitConflictCard`, `ReuseVisitSheet`, `VisitDaySheet`) | `VisitDetailViewModel` (+ corrections, visit day, conflicts; `RecordConflictRules`, `RecordCurrentValues`, `VisitReuse`, `VisitCorrectionMarks`, `RecordTrailBuilder` pure) | `visitDetail.*`, `reuseVisit.*`, `visitDay.*` |
| Organize photos (sheet, `RecordSheet.organizePhotos`) | `Screens/Records/Organize/` | `OrganizePhotosViewModel` | `organizePhotos.*` |
| Compare photos (sheet) | `Screens/Records/Components/PhotoCompareSheet` | none | `photoCompare.*` |
| Post editor (`fullScreenCover`, `PhotoPostView(request:)`, POST-1, D143j-l) | `Screens/Shared/PhotoPost/` (`PhotoPostPreview`, `PostTemplateStrip`, `PhotoPostBrushBar`, `PhotoPostSignatureCard`, `PhotoPostHandleSheet`, `PhotoPostShareBar`; the picture itself in `Canvas/`) | `PhotoPostViewModel` (pure: `PostLayout`, `PostPhotoRules`, `PostPhotoPlacement`, `FaceHidingRules`) | `photoPost`, `photoPost.<loading, error, retryButton, empty, partial>`, `photoPost.preview.<n>`, `photoPost.templates`, `photoPost.template.<id>`, `photoPost.format`, `photoPost.hide[.searching, .notFound, .someNotFound]`, `photoPost.brush.<hint, undo, clear>`, `photoPost.dates`, `photoPost.name`, `photoPost.handle[.addButton, .field, .saveButton, .cancelButton, .error]`, `photoPost.mark`, `photoPost.permission`, `photoPost.shareButton`, `photoPost.saveButton`, `photoPost.closeButton` |
| Respostas salvas (More, Clients; D130) | *Gone (W3 B, D277): the saved lists live in What to record; `Screens/Personalization` was deleted.* | | |
| New option (sheet from "New option", the last line of an `OptionCheckList`, D163) | `Screens/Shared/Options/OptionAddSheet` | none (`OptionNameRules` pure) | `optionAdd.*` |
| 4.2 NewClient (sheet) | `Clients/Form/NewClientView` | `ClientFormViewModel` | `clientForm.*` (inline "already saved" notice, D42 counter) |
| 4.3 ClientEdit (pushed from the record: Back until a change, then Cancel, Save in the corner, `editorToolbar(presentation: .pushed)`; the birthday one row that opens in place; Export, Merge, Archive and Delete data the rows of one card, CV-CL4, FD-36) (+ merge sheet, "Choose what to keep" step) | `Clients/Form/ClientEditView`, `BirthdayField`, `ClientMergeSheet`, `ClientMergeConflictsView` | `ClientFormViewModel`, `ClientMergeViewModel` | `clientEdit.*`, `clientMerge.*` |
| 4.4 About list (sheet, one list at a time, D308) | `Clients/Profile/Info/AboutListSheet` | `AboutListViewModel` | `clientKnowledge.*` |
| 4.5 HealthFormAnswer: one health form's answers (pushed from a health form on Documents or History, Alerts, the send sheet; D173 replaced the "Health and consents" folder). The patch test and record sheets open from Documents, from the answer page (guardian consent) and from the visit's "Before you start" line (`HealthStartSheets`) | `Screens/Forms/Review/ClientAnswerView` (one answer page, D306) over `Screens/Health/Answer/` (`HealthAnswerPage`, `HealthMinorLine`), `Health/Components/HealthAnswersLine`, `Health/Sheets/`, shared header `Screens/Shared/Client/ClientAnswerHeader` | `ClientHealthViewModel` (one owner for the papers, the sheets, the review rule and one form's answers), `PatchTestViewModel`, `ConsentRecordViewModel` | `healthAnswer[.header, .minor, .minor.recordConsent, .answer.<key>, .minorName, .reportedBy, .loading, .error, .missing, .page]`, `patch.*`, `consent.*` (D55, D60, D173) |
| 4.6 ImportClients (sheet: sources, contacts, column mapping, result) | `Clients/Import/ImportClientsView` | `ImportClientsViewModel` | `importClients.*` (opened from Clients: `clients.empty.importButton`; from New client: `newClient.importRow`) |
| 6.1 Services (+ 6.2 ServiceEdit sheet, 6.3 add-on form; categories and add-ons are blocks of the list, D262) | `Screens/Services/ServicesView` -> `ServicesContentView` (`Sections/`, `Rows/`), `AddOns/`, `Categories/` (alerts and dialogs) | `ServicesViewModel`, `AddOnsViewModel` | `services.*` (`services.duplicates`, `.mergeButton`, `.keepButton`, D211; `services.addButton`, `services.add.*`, `services.blockMenu.*`, `services.invitation*`), `serviceEditor.*`, `packageEditor.*`, `addOnEditor.*`, `addOns.*` |
| 6.4 Products | No screen of its own (W3 B): What to record's field editor and the visit form open `Screens/Products/Sheets/ProductEditorSheet` | `ProductsViewModel` | `products.*` |
| 6.10 Credentials (+ preview sheet) | `Screens/Credentials/CredentialsView` | `CredentialsViewModel` | `credentials.*` |
| 6.11 Team (static, D5) | `Screens/Team/TeamView` | none | `team.*` |
| 6.5 Availability (+ hours, break, days-off sheets) | `Screens/Availability/AvailabilityView` | `AvailabilityViewModel` | `availability.*` |
| 6.7 BookingSettings (+ pause sheet) with 6.8 ShareLink, 6.16 CancelPolicy, 6.15 NoShowPolicy, Where you work (design addition, 2026-10-11) | `Screens/BookingSettings/` (`Workplace/`, `ClientWhatsApp/`) | `BookingSettingsViewModel`, policy and share view models, `WorkplaceViewModel` (`BusinessLocationFormat`, `WorkplaceCountries` pure) | `bookingSettings.*` (`.workplaceRow`), `shareLink.*`, `cancelPolicy.*`, `noShowPolicy.*`, `workplace.*` (`.addressSearchButton`, `.directionsField`, `.tooLong`, `.visibility.<confirmedClients|bookingPage>`, `.preview.address`, `.preview.empty`, `.map.apple`, `.map.google`, `.saveButton`, `.removeButton`, `.removeConfirmButton`, `.saveError`) |
| 6.9 QuickReplies (+ editor sheet) | `Screens/QuickReplies/QuickRepliesView` | `QuickRepliesViewModel` | `quickReplies.*` |
| 6.12 Tags (+ tag sheet) | `Screens/Tags/TagsView` | `TagsViewModel` | `tags.*` (`tags.duplicates`, D211), `tagEditor.*` |
| 6.13 RecordTemplate (+ field sheet, services sheet) | `Screens/RecordTemplate/RecordTemplateView` (`FieldServicesSheet`) | `RecordTemplateViewModel` | `recordTemplate.*` (`.required.<key>`, `.services.action.<key>`, `.services.<id>`, `.services.all`), `fieldEditor.*` |
| 6.14 Forms and consents (More › Forms and consents, F1, D218): New form and New consent side by side with the paper door under them (`FormsCreateButtons`; empty state F1e `Cards/FormsNewCard`), the answers to see, then the sections health form, forms, consents, drafts and the archive row; search is the bar's button; New form / New consent open the gallery (A20a, D221, `Sheets/FormGallerySheet` + `FormTemplatePreviewPage`); a form's detail (F6, D219): Send, Usage, Edit, See it as your client does, its answers and links | `Screens/Forms/FormsLibraryView` (`FormsLibraryList`, `Rows/`, `Page/`, `Components/`, `Sheets/FormsProSheet`), rules `FormsLibrarySections`, `FormGalleryRules`, `FormUsage`, `FormsHost` (opens the builder, the test, the send sheet and Pro over any of them) | `FormsLibraryViewModel`, `FormPageViewModel`, `FormAnswersViewModel`, `FormLinksViewModel`; `FormActions`, `FormsWording` (pure) | `forms.*`, `formsNew.*`, `formsPro.*`, `formPage.*`, `formAnswers.*`, `formLinks.*` |
| 6.14a Form builder (full-screen cover; read-only when Pro ended) + question editor, indicator editor and Reorder sheets; Form saved; the form's test | `Screens/Forms/Builder/`, `Questions/`, `Indicators/`, `Test/` | `FormBuilderViewModel` (+ draft), `FormBuilderRules`, `FormTestRun` (pure, memory only); rules in `Models/Forms/CustomFormRules`, `CustomFormDraftRules` | `formBuilder.*`, `formQuestion.*`, `formIndicator.*`, `formOrder.*`, `formSaved.*`, `formTest.*` |
| 6.14c Health form detail (A19-detalhe, pushed from the library's health row): "Free · version N", Send and "Fill in here" (`FormDetailActions`; "Who is it for?" then her chat, or client mode on the health form with that client's last answers, free on every plan, D220, D252), Usage (`FormUsageSection`, D219), "Questions you ask" › 6.14b and "See it as the client does" (`FormTestView`, nothing kept) | `Screens/Forms/Health/HealthFormDetailView` | `HealthFormDetailViewModel` | `healthFormDetail.*`, `formTemplates.askTitle`, `formTemplates.askHelp` |
| 6.14b Questions you ask (FormTemplates, A19a, title "Questions you ask" with its help line, pushed from 6.14c). D364: one native list of every question written in full, in the order the client reads them, the app's and hers mixed (`HealthFormQuestionRow`); the app's question is a `ToggleRow` (the client's sentence, how it is answered) whose wording never changes, hers opens her editor; D363's swipes (the app's: Switch off leading; hers: Edit, then Delete trailing) and the long press (Move up, Move down, Move to top, then the row's actions, `reorderActions`); the app's questions switched off wait under "Switched off" and one switched back on returns to its place (`HealthFormTemplateRules.askingAgain`); "+ Add a question" ends the list; Save in the corner makes the next version (a move too); Delete on her question asks first, from its row or her sheet (`healthOwnQuestionDeletionDialog`; once saved, the answers already given keep it in their version); free on every plan. Her questions (12.2) open `HealthOwnQuestionSheet`: the question, how it is answered, its choices, a native Required switch (`formTemplates.own.required`, the booking page waits for an answer), for a yes or no question "If yes, ask for details" (`formTemplates.own.asksDetails`: a yes opens an optional text box on the page; the record shows "Yes · details", D198) and the preview | `Screens/Health/FormTemplates/FormTemplatesView` | `FormTemplatesViewModel` | `formTemplates.*` |
| 2.3 Calendar (header with month, strip and day line, day and week pages: day timeline + list, week grid + agenda; D118), 2.6 WeekGlance, 3.1 NewAppointment, 3.4 Reschedule, 6.6 BlockTime | `Screens/Calendar/` (`Header/`, `Day/`, `Week/`; rules in `Calendar/Support/`: `CalendarPaging`, `DayBrief`, `DayOccupancy`, `FreeWindows`) | one view model per screen; `TimeBlockService` | `calendar.*`, `newAppointment.*`, `reschedule.*`, `blockTime.*` |
| 3.2 Appointment (pushed, `AgendaRoute.appointment`; the client's name opens her record, `AgendaRoute.clientRecord`; on the client's mist: the face, "Today, 16:00 · service" and what is not normal (`AppointmentHeader`), the main step pinned in the `FloatingDock` (`AppointmentPrimaryBar`, D127), the other actions round (`AppointmentRoundActions`, D169), the summary (`BeforeVisitCard`), "No photo yet · Take photo" while the client has no photo (`AppointmentPhotoLine`, D177), "Before you start" as a line of dots only with something to say, one card with the history, the client's Documents (D173) and the other actions, No-show and Cancel as red words; D127 deleted the 3.3 BeforeYouStart sheet), 3.5 Cancel, 3.6 MessageClient, 3.7 NoShowMark, 2.12 RunningLate, Edit appointment (toolbar "Edit" while the visit holds its time, D62-7; the service changes on a link visit too, with a footer that the booking page and the client hear of it, WORK-07; "Undo cancellation" also for her own cancel of a link visit, WORK-06) (sheets), 4.8 SessionPlan, 4.11 NoShowHistory (pushed) | `Screens/Appointments/` | one view model per screen; `MessageService` behind `MessageSending` | `appointment.*` and one prefix per sheet |
| 2.4 Alerts | `Screens/Alerts/` (`AlertsContentView`, `SendQueueAlertsSection`, `RecordPendingSection`, `NotificationPermissionNotice`; `Screens/Shared/Alerts`: `AlertListCard`, `AlertRow`), on the brand mist (D166) | `AlertsViewModel` (`AlertsList`, `InboxAlerts`, `RecordPending` and `SendQueuePlanner` are pure) | `alerts.*`, `alerts.sendQueue[.seeAll|.more|.calm]`, `alerts.section.notices`, `alerts.request.<bookingId>`, `alerts.reschedule.<requestId>`, `alerts.waitlist`, `alerts.records.<kind>:<id>` (the row is the button) |
| 2.4a Send queue, See all; 2.4b Send one by one (D176) | `Screens/SendQueue/` (`SendQueueView`, `SendQueueContentView`, `OneByOne/`, `Settings/`), `Screens/Shared/SendQueue/` (`SendQueueRow`, `SendQueueSource`, `Support/SendQueueWording`) | `SendQueueViewModel`, `SendOneByOneViewModel`, `SendQueueSettingsViewModel`; `SendQueueService` | `sendQueue.*`, `sendQueueSettings.*` |
| 2.10 BookingRequest, 2.11 RescheduleRequest, 2.9 Waitlist (pushed, `AgendaRoute.bookingRequest` / `.rescheduleRequest` / `.waitlist`) | `Screens/Inbox/` (`RequestSummaryCard`, `RequestAnswerBar`, `RequestOutcomeNotice`, `WaitlistPersonRow`) | one per screen over `BookingSyncService` (`InboxRequestPhase`, `RescheduleTiming`, `RefusedAnswer` pure (S5: an answer refused because the request was answered on her other device shows the outcome with "Already answered on your other device." under it, `.outcome.answeredElsewhere`); `WaitlistBoard` in `Models/Inbox`) | `bookingRequest.*`, `rescheduleRequest.*` (`.client`, `.note`, `.time` / `.current` / `.requested`, `.reason`, `.unverified`, `.resetCountToggle`, `.acceptButton`, `.declineButton`, `.declineConfirmButton`, `.declineSuggestButton`, `.outcome`, `.next.openVisit`, `.next.message`, `.reason.planNeeded`, `.historyButton`, `.timing`, `.slotTaken`, `.missing`), `waitlist.*` (`.openTime`, `.person.<id>`, `.offer.<id>`, `.offerAllButton`, `.slotTaken`, `.empty`, `.error`) |
| 5.1 to 5.9 Visit form (`fullScreenCover`, own stack: the form with drafts at the root; Listening, Organizing, Review, Saved and the record pushed on it; the Camera a full-screen cover over it, portrait only, D140a) | `Screens/Treatment/` (`Steps/VisitFormStepView`, `Components/VisitBottomBar`, `Components/VisitRepeatCard`, `Line/VisitFieldsLine`, `Line/VisitLineRow`, `Line/VisitFieldEditor`, `Sheets/VisitWritingPage`, `Sheets/VisitServiceSheet`, `Sheets/VisitPlanSheet`, `Form/VisitPhotosSection`, `Steps/ReviewStepView`, `Steps/SavedStepView`, `Components/SavedStepsLine`) | `TreatmentFlowViewModel` (+ draft, line, photos, options, review, voice, saved; `TreatmentRecordBuilder`, `TreatmentDraftLoader`, `VisitLine`, `VisitFieldText`, `SavedNextSteps`, `SavedProgress` pure); voice and AI behind `VoiceCapturing` / `RecordStructuring` (unavailable stubs in v1, D53) | `treatmentFlow.*`, `visitForm.*` |
| 4.9 Incident and 4.10 ExportRecord (sheets, `RecordSheet`); 4.7 RecordHistory is gone (D306), a visit's trail and its correction sheet live on Visit details | `Screens/Records/` | incident and export view models | `recordHistory.correction.*`, `incident.*`, `exportRecord.*` |
| 4.11 Answer review (pushed, `RecordRoute.formResponse`, FORMS-C, D133, wave 8) + Where the points come from, Compare and Keep on record sheets (D307) | `Screens/Forms/Review/` (`FormReviewHeader`, `FormReviewResults`, `Cards/`, `Sheets/FormRememberSheet`) | `FormResponseReviewViewModel`, `FormReviewContent` (pure), `FormReviewRules` (Models) | `formReview.*` |
| 7.5 AISettings | `Screens/AISettings/` | one screen | `aiSettings.*` (no More row in v1, D83; DEBUG `-uiRoute aiSettings`) |
| 7.1 Account (+ Delete account sheet) | `Screens/Account/` | `AccountViewModel` (the sheet runs on it; `AccountDeletionFlow`, `AccountRules` pure) | `account.*` (`account.signOutButton`, `account.languageRegionRow`, `account.nameField`, `account.socialHandleField`) |
| 7.2 LanguageRegion | `Screens/LanguageRegion/` (`RegionSection`, `BusinessLanguageSection`, `PageLanguagesSection`, `CurrencySection`, `TimeZoneSection`, `WeekClockCard`; choice rows push lists, D108) | `LanguageRegionViewModel` (`LanguageRegionRules`, `LanguageRegionDraft`) | `languageRegion.*` |
| 7.3 Plan, and the paywall (same screen in `PaywallSheet` and `FormsProSheet`, D42, D178) | `Screens/Plan/` (`PlanHero`, `PlanBenefitList`, `PlanPeriodChoice`, `PlanPeriodRow`, `PlanLegalSection`, `PlanMemberSection`, `PlanMemberCard`, `PlanWelcomeView`, `PlanIncludedSheet`; the Legal notice sheet is `Screens/Shared/Legal/LegalNoticeSheet`) | `PlanViewModel` (`PlanDoor`, `PlanBenefit`, `PlanStatusLine`, `PlanMembership`, `PlanPresentation`, `PlanAllowance`, `PlanLayout`) over `SubscriptionService` (plan verified on the iPhone, D59) | `plan.*` (`plan.status`, `plan.headline`, `plan.benefits`, `plan.benefit.<id>`, `plan.choice.monthly`, `plan.choice.yearly`, `plan.loading`, `plan.buyButton`, `plan.trust`, `plan.manageButton`, `plan.includedButton`, `plan.included.closeButton`, `plan.welcome.title`, `plan.welcome.continueButton`, `plan.legal.renewal` (the billing paragraph), `plan.legal.termsButton`, `plan.legal.privacyButton`, `plan.restoreButton`), `paywall.closeButton` |
| 7.4 NotificationSettings | `Screens/NotificationSettings/` | `NotificationSettingsViewModel` | `notificationSettings.*` |
| iPhone Calendar (replaces 7.6 Integrations; opened from Notifications) | `Screens/IPhoneCalendar/` (`IPhoneCalendarContentView`; `Support/IPhoneCalendarAccess`, `IPhoneCalendarLiveLine`) | `IPhoneCalendarViewModel` over `CalendarIntegrationService` | `iPhoneCalendar.*` (`iPhoneCalendar.showSwitch`, `iPhoneCalendar.hideNamesSwitch`, `iPhoneCalendar.live`, `iPhoneCalendar.settingsButton`, `iPhoneCalendar.denied`) |
| 7.7 Privacy (+ Legal notice sheet) | `Screens/Privacy/` | `PrivacyViewModel` (`LegalNoticeLibrary`) | `privacy.*`, `legalNotice.*`; `privacy.perClientRow` opens `ClientPickerSheet`, then that client's Edit on the Clients tab, over her profile (PRIV-03, `MainNavigation.openClientEdit`). Where your data lives: "On this iPhone", "In your iCloud" with the sync state (D102, `privacy.icloudRow`, `ICloudSyncLines`) and a footnote on how the iCloud copy is sealed (`privacy.where.icloud.note`); the names switch reads "Hide names in Apple Calendar", its only reader (PRIV-02) |
| 7.8 ExportAll | `Screens/ExportAll/` | `ExportAllViewModel` over `DataExportService` | `exportAll.*` |
| 7.10 Help | `Screens/Help/` | none (`HelpTopics`) | `help.*` |
| 2.5 More (on the mist, her name on the dark card on top: `ProfileHeader` in `HeroCard`, with "Open account" written) | `Screens/More/MoreTab` (stack, `MoreRoute`) + `MoreView` | none (`MoreSummary` is pure) | `more.profileCard`, `more.<row>Row` (services, products, bookingPage, availability, credentials, recordFields, forms, tags, quickReplies, plan, appearance, notifications, privacy, help, account; no aiSettings row in v1, D83), `more.lockNowButton` (sign out moved to Account in S10) |
| Appearance (D174, canvas fundo-2026-12; More, Preferences, after Plan; the row's line says what is chosen, "Mist · Same as iPhone"): "Background" with two `BackgroundChoiceTile`s (Mist, Plain) and the Reduce Motion note at the end, "Light or dark" with three `OptionCheckRow`s in a `ListCard` (Same as iPhone, Light, Dark). On the mist (plain when Plain is chosen). A choice applies at once, everywhere, no Save. A setting of this iPhone (`DefaultsKey.appearanceBackground`, `appearanceLightDark`), read at the root by `appAppearance(defaults:)`: `allowsMist` and `preferredColorScheme` (nil for Same as iPhone), also on the Locked window; the privacy cover takes the app window's light or dark. The camera and photo framing stay dark | `Screens/Appearance/` (`AppearanceView`; `Support/AppearanceRule`, `View+AppAppearance`) | none (`@AppStorage`) | `more.appearanceRow`, `appearance.background.mist`, `appearance.background.plain`, `appearance.lightDark.system`, `appearance.lightDark.light`, `appearance.lightDark.dark`; DEBUG `-uiBackground`, `-uiLightDark`, `-uiMarkMist` (`mistBackdrop.clouds`) |
| Account deleted on another device (D217: her account was deleted on another device; one screen, then Welcome) | `Screens/Main/DeletedElsewhereView` (`RootStage.deletedElsewhere`, `RootViewModel.leaveDeletedAccount`) | `RootViewModel` | `deletedElsewhere.screen`, `deletedElsewhere.doneButton`; DEBUG `-uiDeletedElsewhere` |
| Privacy cover, storage unavailable | `Screens/Main/PrivacyCover`, `StorageUnavailableView` (Try again reopens the vault, `VaultService.reopen`; Write to support with the address shown, ENTRY-08) | none | `storage.unavailable`, `storage.retryButton`, `storage.supportButton` |
| Design Catalog (DEBUG) | `DesignSystem/Catalog/` | none | `catalog.*` |

The 97 screens and their stages are in `docs/PROGRESS.md` (traceability table).

## Navigation tree

```
RootView (state gate, `RootGate`: welcome → sign-in → setup → locked → app)
├── DesignCatalogView (DEBUG, -designCatalog)
├── WelcomeView ── Continue with Apple ──▶ setup or app | Use phone number ──▶ SignInView
├── SetupView → OnboardingView: About → Where → Profession → Services (sheet: CustomService) → Ready
├── Notification taps (T1): AppDelegate -> NotificationTapService (kept while locked or on a cold start) -> MainView
│                -> NotificationDestination -> MainNavigation.open (tab + one screen on that tab's stack)
├── LockedView (without a key that opens her records: DeviceAccessView K4 → K5, K14 sheet, K20, NoKeyView K22/K23)
├── OtherWorkspaceView (an Apple ID that does not own this iPhone's workspace: sign in with another, or erase after a
│                confirmation; nothing of the other workspace is shown)
└── MainView (TabView, five tabs, each with its own NavigationStack)
    ├── Home      → HomeView → Appointment · FollowUps · WinBack · WeekGlance (same `AgendaRoute` / `AgendaSheet`)
    │                Register → Choose client (sheet) → visit form (fullScreenCover)
    │                To sort out → visit form of a draft or of a completed booking with nothing written
    ├── Clients   → ClientsTabView → ClientsView (title = the term she chose; sheets: NewClient, ImportClients)
    │                → Client record (History · Photos · About · Documents) → Visit details (sheets: Use as
    │                  base, Visit day, Incident; → the visit form to complete it) · ClientEdit (sheet: merge) ·
    │                  About list (sheet: New option) · ClientAnswerView (a form's answers; sheet:
    │                  guardian consent) · sheets: Incident, ExportRecord, Organize photos, and from Documents the
    │                  patch test and consent record (with its visit)
    │                NewClient / Import at the 11th registration → Paywall sheet (the Plan screen, D42)
    │                Start (appointment or profile) → TreatmentFlow (fullScreenCover)
    ├── Calendar  → CalendarView (day | week) → Appointment → Client record · Visit details · SessionPlan ·
    │                NoShowHistory; WeekGlance; visit form (fullScreenCover)
    │                (sheets through `AgendaSheet`: NewAppointment, Reschedule, BlockTime, Cancel,
    │                MessageClient, NoShowMark, RunningLate, ClientMessage)
    ├── Alerts    → AlertsView → BookingRequest (sheet: Paywall; → NoShowHistory) · RescheduleRequest · Waitlist;
    │                Records to finish → visit form (fullScreenCover)
    └── More      → MoreTab → MoreView: Business (Services with its category and add-on blocks, Products, Booking page → Share link · Where you work · Cancel policy · No-show policy, Availability, Credentials; S5; Team hidden until teams exist, D62-13),
                     Clients (Record fields → Services sheet, Forms → a form's page → Answers · Answer review · Links; Archived; builder and test (full-screen covers), send (sheet), Tags, Personalization), Messages (Quick replies; S5),
                     Preferences (Plan, Notifications → iPhone Calendar, Privacy → Export all · Legal notice,
                     Help; S10), Account (profile card or row → Account → Language and region,
                     Delete account sheet → Export all; Sign out; S10), Lock now
```

The scene being inactive puts `PrivacyCover` over everything (the app switcher shows the brand, never a client): a
window of its own above every window of the app, sheets, the Locked window and the keyboard included
(`Screens/Main/Support/PrivacyCoverPresenter`, SEC-2), shown inside the scene's `willDeactivate`.
Secondary flows are sheets. Celebrations and media viewers are `fullScreenCover`.

### Changes from the prototype (S3)

- **About you** is a new first step (name and optional business name): the prototype greets her by name but never asks.
- **Sign-in** has no "Use email instead": the professional signs in with a phone code only (D3). "Get started" opens the
  same screen with a "Create your workspace" heading; the bottom link switches between creating and signing in.
- **Terminology** asks what she calls the people she serves (client, patient, student, guest) above the names list,
  because `docs/07` section 4 puts that choice here; the prototype only shows the names.
- **Progress** is six segments (About to Record) instead of four.
- **Ready** shows the booking link as "Ready once you go online": the link needs the server (S8). The import shortcut is
  hidden until the import screen exists (S4).
- **Tabs** that have no data yet show an honest empty state without a button; **More** shows her name with her face and the two
  actions that work (Lock now, Sign out). Sign-out moves to Account in S10.
- The prototype's custom permission dialogs are the system's own; the page before each one is ours.

### Changes from the prototype (S5)

- **Services**: contraindications use the health-form catalog's tokens (grouped native picker); "Pre-appointment questions" waits for the booking intake (S8); duration is a menu; a switched-off service stays in her list with a grey "Switched off" line; add-ons are the last block of Services (D262).
- **Services by category (D182-D190, canvas servicos-2026-12)**: the list is a native inset list of blocks, one per category, in
  her order (`ServiceCategoryBlocks`): up to 2 blocks all open (a title only with 2), more start closed with 3 rows and
  "See all N" in `roseText`; packages are the last block. Rows are lean (`ServiceRow`): name, then "60 min · $150",
  "8 options · From $40" or "10 sessions · $1,200"; only "Off" stays as a badge. One "+" menu (New service, New package,
  New category). The system search shows from 8 services and matches option names. The service form has an
  "Options" card (name · time · price rows, the first 4 then "N more options", "Add option") and "Client picks"
  (Just one / One or more) from 2 options; price and duration rows hide while there are options. New option and New
  package are short sheets (package: service, sessions stepper, how often, package price, "On your page" Price / From /
  On request). Categories: drag (Edit) or Move up / down; a category with no service says "No services yet".
  The one service chooser (`ServiceChooserList`, New appointment and Edit visit) shows the same blocks; a service with
  options opens them under it (check marks; "Just one" chooses and closes, "One or more" closes with Done).
- **Products and credentials**: products stay in her records only (the Shared/Private chip and the form's share switch are hidden in v1, D62-5, until a client view shows products); the professional registration number is a credential of kind `registration`; no certificate photo until S7.
- **Team** is static: it lists what she will be able to decide once teams exist.
- **Availability**: a starting week (Monday to Friday, 09:00 to 18:00) shown with a notice until she saves; a day can have several stretches (hours sheet); days off from here do not touch booked visits (the cancel-or-invite choice is 6.6, S6). Order (MR-H1, H1b): working hours, the time between clients (one menu row, `availability.bufferPicker`, with the live line "Clients see: 15 min free after each visit.", `availability.buffer.live`), then Breaks and Days off and vacation, each only when it has a row (no empty section). One Add in the corner (`AddMenu`, D272, `availability.addButton`): New break (`availability.add.break`, while one more fits) and Day off or vacation (`availability.add.dayOff`); the plain Add opens the day off when no break fits.
- **Booking page**: the link says "Ready once you go online"; the pause sheet has an optional return date; the address (slug) is a local preference until the server claims it (S8); no preview, WhatsApp auto-reply or profile section yet.
- **Policies**: the client-facing rule text comes from one pure owner (`PolicyRuleText`) in all 14 localizations; saved policies apply to bookings made afterwards ("Bookings already made keep the rules they were made under"); no-show counting period is 3, 6 or 12 months.
- **Quick replies**: six built-in replies in the business language with fixed ids, editable and restorable; variables `{name} {service} {date} {time} {link} {address} {business} {aftercare}` are rendered locale-aware. She reads and types the words in her language (`{Nome}`, `QuickReplyWords`, names reused from labels the app already has): the list, the message sheets' list, the editor's chips (`QuickReplyWordChips`, the bare word) and the note; the stored message keeps the tokens, so another language or iPhone reads it the same. A sample or a message never shows a raw `{business}`: the line signs with her business name, or goes when there is none.
- **More**: Business and Messages sections with subtitles under Booking page and Availability.

### Changes from the prototype (S4)

- **Clients**: an "Archived" filter chip and a Restore row; a merge picker with search; an inline "this number is already
  saved" notice with a button to open her; a warning over a list that shows old data after a failed refresh; a "this
  profile is no longer here" state. Omitted until their stages: Message and Book actions, history, photos and products
  tabs, the "Send your booking link" switch, "Save and book", photo changes, delete client data, no-show history.
- **Client edit and knowledge** are pushed with Cancel (and a confirmation when something changed); New client is the only
  sheet. The knowledge screen also edits the private note.
- **Copy is neutral**: no "she" for the client; "New" reads "First visit" where the word would need gender agreement.
- **Health and consent (4.5)**: "Send form again" waits for the server (S8); review status chip and date; new sheets
  for the health form and patch test. Questions are never pre-answered. (S4's consent texts, signatures and signed
  text sheet were removed by D55; see below.)
- **Forms (6.14)**: "Ask again every" offers 3, 6, 12 and 24 months; "Preview as client" waits for S9. No
  "draft" wording in the app (`legal/STATUS.md`). (S4's consent text rows and preview were removed by D55.)
- **Import (4.6)**: the sources step is the bar's title, one intro line, two rows (Contatos do iPhone, Planilha (CSV),
  both in the clients color) and the usage line (D130); a column-mapping screen led by the file, a "can't be imported" list, a partial-import notice and an "n more need a
  plan" card (D42); contacts come from the system picker (no permission flow); CSV only (the row says so; Excel and
  Numbers export CSV); no booking-link invitation in the result yet.
- **O que anotar (6.13, D130, W8)** save as she goes (no "Save changes" bar). Tabs "Sobre o cliente" (her client
  fields) and "Em cada atendimento" ("Em uso", "Desligados"), each with one line that says when she fills it in and
  where it shows. A client field switches off too: the app stops asking and old values stay on the record. Deleting
  asks, and offers switching off. Rows: icon tile (pencil/peach
  for hers, list/sage for the profession's), name, one detail line "type · N respostas · necessário · criado por
  você" (or "em Importante saber"), and "só <services>" on a line of its own (her service names are often in another
  script than the app's, and a mixed line that wraps breaks badly at AX sizes); tap opens the one field editor (`FieldEditorSheet`: name, type
  as a list with a check (`OptionCheckList`, D167; id `fieldEditor.kind.<raw>`, as the question editor's `formQuestion.kind.<raw>`), a locked row "How it's answered  🔒 Pick one" (`LockedValueRow`, `FieldKindChoice`) after creation, in one card with the name typed in place (`LabeledFieldRow`, MR-C4); a new field's options as list rows written in place (`FieldOptionsSection`, W8: no boxes; swipe or the accessibility action deletes), an existing field's behind an "Options" row (`FieldOptionsPage`, id `fieldEditor.optionsRow`, 8G); Necessário; Delete as red words); every row follows D363's swipe (FD-81): trailing Edit (`recordTemplate.editAction.<key>`, on the rows that open a sheet) and Delete (her fields only), leading Switch off / on (`ItemStateSwipeButton`, her fields and the visit's own things); the client's own things (allergies, sensitivities, preferences, requests) offer Edit only, the note nothing; a row is
  put in order by dragging it, from its long-press menu (Move up, Move down, then Edit, Switch off and Delete, 8H) or its
  accessibility actions, with no Edit button; section titles are flush with the cards; Add in each list's header (D167; its place fixed by the tab). Ids `recordTemplate.tabs`, `recordTemplate.field.<key>`,
  `recordTemplate.switchAction.<key>`, `recordTemplate.addFieldButton`, `recordTemplate.addClientFieldButton`,
  `fieldEditor.kind.<raw>`, `fieldEditor.answer.<n>`.
- **Respostas salvas (D130)**: index by "Do atendimento", "Da ficha", "Outras listas"; one list per field with the
  usage under each answer, Arquivadas with Restaurar, swipe Archive/Delete with the one confirmation (`removalDialog`),
  every rename shows `BeforeAfterView` (plus "their records keep the old words" when records use it); empty state "Nada salvo ainda" with "Nova opção".
- **Tags (6.12)**: intro line, four named colors (never color alone) as a list with a check in the editor (D166), dot tile and the count in
  her client term per row, delete under "Mais opções" in the sheet and on swipe.

### Changes from the prototype (S6 to S8)

- **Home and Alerts**: the digest is rebuilt every minute; "Reminders ready" (D31) is a queue she opens one chat at a
  time, the row then says "Opened"; nothing is sent by the app (D14). Local notifications are generic (counts only, no
  client or service name, tested in all 14 localizations).
- **Calendar**: time blocks are a vault record; the Apple Calendar write-through is one way (built in S12, see "Release hardening").
- **Treatment flow (5.x)**: voice and AI structuring are stubs that say they are unavailable (D53); the manual form is
  fully real. No AI sensitivity card, no photo slider or timeline, no reminder parts in 5.9.
- **Record (4.9, 4.10)**: a locked visit is corrected from its details (correction sheet, D306); the export is a PDF shared through the
  system sheet. It holds everything about her (D62-3): with "Health history" on, every health form (who filled it in,
  every answer) and the patch-test log; always her preferences and recurring requests ("Preferences").
- **Booking page (6.7, 6.8), S8 publish**: hero status line per publish state; `Go online` (`.belloOnHero`) on the hero
  before online, `.belloPrimary` on Share link; `Stop` (`.belloSecondary`) under the share row with a destructive
  confirmation; failure notice (`ErrorNotice`, "Try again" only for offline, busy, locked or rejected). More's Booking
  page row says "Not online yet" or "Needs attention" before the page exists. Identifiers:
  `bookingSettings.{notOnline,onlineStatus,goOnlineButton,stopButton,stopConfirmButton,publishError}`,
  `shareLink.{online,notOnline,goOnlineButton,publishError}`.
- **Booking page after go-live (flow audit 2026-11-25)**: the readiness checklist gates only the first publish and asks
  for the link and one active service; "Store location" is marked optional (D-D). A live page with every service off is
  published as not taking bookings and shows a blocked notice (`ErrorNotice` + `Services` `.belloSecondary`,
  `bookingSettings.publishBlocked`, `bookingSettings.blocked.servicesButton`, `shareLink.publishBlocked`); the hero line
  reads "Online, but clients cannot book". After "Take page offline" the hero line, Share link and the More row say
  "Offline" (kept across relaunches) instead of "Not online yet"; More says "Needs attention" also for a live page
  whose change was refused or that is blocked.
- **Refused move of a link visit (CALENDAR-APPOINTMENTS-07)**: the visit detail shows `MoveRefusedNotice` (warning
  `InlineNotice` saying which time was refused, why, and where the visit stays; "Choose another time" and "Message the
  client" `.belloSecondary`, "Keep this time" as a rose text button; `appointment.moveRefused`,
  `appointment.moveRefused.{chooseTime,message,keep}`). Alerts opens with a "Needs your attention" section
  (`BookingAttentionSection`, one `AlertRow` per visit, which pushes it; `alerts.moveRefused.<id>`).
- **Online booking per client (CLIENTS-HEALTH-02)**: under "Stop online booking" (ClientEdit) and after "Allow online
  booking again" (NoShowHistory) `OnlineBookingStatusNote` (Screens/Shared/OnlineBooking) says when the change still
  waits for a connection (clock icon, footnote), when the booking page refused it (`ErrorNotice` with Try again), or that
  a client without a phone is only stopped in the app. Identifiers `clientEdit.onlineBookingStatus`,
  `noShowHistory.onlineBookingStatus`.
- **What has not reached the server (CROSS-SYSTEM-13, HOME-INBOX-15)**: Home (under the greeting) and Calendar (top
  header) show one `SyncNoticeLine` in their place for notices (D125): a status line for offline
  (wifi.slash, `syncNotice.offline`) and for changes waiting in the queue (clock, `syncNotice.waiting`), an action
  line that opens Booking page for a live booking page that did not take her changes (`syncNotice.pageOutOfDate`);
  nothing when all is sent, and on Calendar only when the time-zone row is not there. Rule: `SyncNotice` and its
  `level` (Screens/Shared/Sync/Support).
- **The vault's iCloud sync (D102, wave 5 LP-08, docs/13 flow 19)**: `SyncStatusService` (environment, from launch,
  follows the iPhone's iCloud account). Privacy, Where your data lives, row "In your iCloud" (cloud icon,
  `privacy.icloudRow`) whose subtitle is the state: *Up to date* (synced), *Syncing* (loading), *Offline. Changes
  stay on this iPhone...* (offline), *Not syncing. In Settings, sign in to iCloud and turn it on for Bello Hub*
  (signed out, iCloud off for the app, restricted or a password to enter again), *Your iCloud storage is full...*
  (full), *Couldn't sync just now. Bello Hub tries again...* (error, retried by the system), *Not syncing. Your
  records are on this iPhone and in its backup* (the store could not open with CloudKit). Under the card a footnote:
  records and photos sync encrypted, the keys in her iCloud Keychain.
  iCloud full (HOME-2, D123) is no banner: Home's avatar carries an amber cloud `WarningBadge` on its outer edge, bottom
  corner (HOME-3; accessibility value
  `syncNotice.iCloudFull`), and her name in Quick access and on More (`ProfileHeader`) shows `ICloudFullLine` (Screens/Shared/
  Sync: cloud, `syncNotice.iCloudFull`, chevron, amberText on amberBg, `home.quickAccess.iCloudFull` /
  `more.profileCard.iCloudFull`), which opens Privacy and security. Signed out is said in Privacy only (no daily
  warning on Home, D63). Rule: `ICloudSyncLines` (Screens/Shared/Sync/Support). `-uiSync full|syncing|offline|
  signedOut|error|off` fixes the state in a UI-test launch.
- **Alerts, booking site (HOME-INBOX-07, 10, 17, CALENDAR-APPOINTMENTS-08)**: "Needs your attention" also lists online
  bookings that overlap a visit she added (`alerts.overlap.<id>`, the row pushes her visit). A "Booking activity" section
  (`BookingActivitySection`) lists what clients did through the link in the last week (booked, cancelled, moved,
  confirmed, running late; up to 8 and "And N more", three before "See all"), opening each (or Got it) marks it seen, "Mark all as seen" clears it
  (`alerts.activity.allSeen`); her own changes never show. The Alerts tab shows a system `.badge` with requests,
  reschedule requests, refused moves, overlaps and new activity, and the client messages still to handle (check-ins,
  data requests, items to open or match, HOME-03) (`AlertsBadge`).
- New tokens: none in S6, S7 or S8.

### Changes from the prototype (S10, account and settings)

- **7.1 Account**: her photo is the circle at the top (`EditablePhotoAvatar`, PHOTO-1); while the booking page shows it (D109) one `FooterNote` line under the circle says "This photo also shows on your booking page." (`account.photoOnPageNote`). The email is not editable (the session has
  no email); no city field (the region row covers it). Sign out moved here from More; Delete account is a sheet that
  offers the export first, then asks "Delete everything?", then shows a done screen (the server answers first, D44).
- **7.3 Plan** (D178, canvas design/prototype/plano-pro-2026-12 v4, approved 2026-12-04: "one screen, three doors"):
  one screen (`PlanView` / `PlanContentView` / `PlanViewModel`) opened from three doors (`PlanDoor`): More → Your
  plan (pushed), the paywall sheet at the registration limit, an import or a booking approval (`PaywallSheet`), and the
  forms (`FormsProSheet` = `PaywallSheet(door: .forms)`). The sheets keep the system close button
  (`paywall.closeButton`); there is no "Not now". On the mist (`MistBackdrop`).
  - **Offer, top to bottom:** the hero (`PlanHero`): the floating brand icon with its gloss (`FloatingBrandMark`), an
    aurora behind it that fades out at the bottom (`AuroraBackdrop`) and a few sparkles (`TwinklingSparkles`);
    "Bello Hub PRO" with a metallic shine on PRO (`ProWordmark`); no ring or halo. Under it one status line, the
    door's own (`PlanStatusLine`, ink, id `plan.status`): forms "Your forms are part of Pro", limit "Your 10 free
    registrations are used up", More the real count ("9 of 10 free registrations left", or the new clients waiting,
    D61); checking, payment failed and refunded have their own line. One headline "Your whole business, no limits"
    (`plan.headline`, no subtitle). Three benefits, one line each, with their area's `IconTile` (clients, forms,
    agenda; `PlanBenefitList`); the door's own benefit comes first (`PlanBenefit.ordered(for:)`, tested). The plan
    rows (`PlanPeriodChoice`, `PlanPeriodRow`): Annual first, with a "Save €29.89" pill right after the word, the
    per-month price under it and the billed price on the right, the biggest price on the screen, with "a year"; then
    Monthly with "No commitment". The chosen row has a turning gradient border and a soft glow
    (`rotatingGradientBorder`). The saving is 12 x monthly - yearly from the store's `Decimal` prices, written in
    the product's own format (`PlanSavings`; no pill when the year is not cheaper by at least 1 %; never the word
    "free"). Footer: "Get Pro" (a purchase verb, never a trial verb: there is no trial) with `.shineSweep`, one trust line "Cancel anytime · Billed by Apple"
    (`plan.trust`), Restore purchases · Terms · Privacy, and the small billing paragraph last
    (`plan.legal.renewal`, App Review 3.1.2).
  - **After a purchase** (bought on this screen only, not restored): a one-time welcome (`PlanWelcomeView`,
    `belloFullScreenCover`): light rays turn behind the icon, the icon pops in, confetti falls; "You're Pro now", one
    line, the three benefits with a line each, Continue (`plan.welcome.continueButton`). No toast beside it; a sheet
    closes after Continue, so the interrupted save, import or approval goes on (SET-07). A restore still closes a sheet
    with the "plan active" toast.
  - **Member** (an active plan or grace): a holographic member card (`PlanMemberCard`, id `plan.status`): icon, BELLO
    HUB PRO, the plan pill (Annual or Monthly), her business name, "Member since December 2026 · Renews on Dec 4, 2027"
    (or "Ends on", or the payment problem line in grace; `PlanMembership`); then the three benefits, then one card
    with Manage subscription (`plan.manageButton`; Update payment in grace) and What Pro includes
    (`plan.includedButton`, opens `PlanIncludedSheet`).
  - **Fitting:** `PlanLayout.Density` tightens the page from its measured height (compact: Plan under 700 pt, the
    sheet under 760; tight: under 620 / 640): smaller hero and icon, closer sections; the footer always stays above the
    tab bar (`PlanFitsUITests`). From the largest standard text size (xxxLarge) up, a row's price goes under its words,
    so the saving pill keeps its whole amount; at the largest sizes the member card's header stacks. The pill never
    shrinks its words: it sits beside "Annual" while both fit on the line and wraps under it otherwise (`FlowLayout`,
    not a `ViewThatFits`, whose text the Dynamic Type audit reads as text that does not scale).
  - **Motion:** every effect is a cheap `Canvas` or transform on `AmbientTimeline` (stops after 60 s); Reduce
    Motion, Low Power Mode and UI tests make it all still (confetti and rays are not drawn).
- **iPhone Calendar** (replaces 7.6 Integrations; a door in Notifications): Show appointments is a switch, one way, or a
  row to Settings when access was refused; Hide names; a live line shows what an event reads. Google Calendar has no
  row until it is built (H9, D83).
- **7.10 Help, Send problem reports** (LP-04): under Write to support and Send feedback, a `SettingsRow` (`.share`,
  neutral tint) that is a `ShareLink` for the JSON file of the problem reports MetricKit left on this iPhone
  (`DiagnosticsArchive`, `BelloHub-problem-reports.json`). Shown only when there is at least one report, so it is
  never a row that does nothing; no empty, loading or error state of its own. Identifier `help.diagnosticsButton`;
  UI tests seed a report with `-uiDiagnostics`.
- **7.10 Help, Software licenses**: the last card has one row (`help.licensesButton`, `.document`) that pushes
  `SoftwareLicensesView`: the license texts of the phone rules, in English, left to right, paragraph by paragraph.
- **7.10 Help, Report an accessibility problem** (wave 5 AX-S, D95; words by the copywriter, w5-copy3): between Send
  feedback and Send problem reports, a `SettingsRow` (`.accessibility`, "Report an accessibility problem",
  subtitle "Tell us what got in your way. We reply within 5 business days.", the accessibility statement's promise)
  that opens a `mailto:` to the support address with a body she sees and edits in Mail: a question to answer, then
  the app version, the iPhone model, the iOS version, the interface language and the accessibility settings the app can
  read (iOS's own names, joined by the locale's list format; `AccessibilitySettingsSnapshot`,
  `AccessibilityFeedbackMail`). No mail app: the same copy-address alert as Write to support. Identifier
  `help.accessibilityButton`.
- **Bello Hub's own web pages** (wave 5 AX-S, D96): `/help` (title, who it is for, a "Write to support" row as a
  `mailto:` with the operator address, the answer promise, a section for clients who booked and five questions for
  professionals), `/privacy`, `/terms`, `/accessibility` and `/impressum` (legal texts in the page language through
  `LegalDocumentView`; the Impressum is German only, D105, and a page in another language marks its text `lang="de"`).
  Each ends with a navigation of the other pages (`info-links`, link buttons of 44 px; the Impressum link only on
  German pages) and the brand line, which links the accessibility statement and, on German pages, the Impressum
  (`footer-impressum`); the landing page shows the same navigation. Existing web tokens and classes only.
- **7.7 Privacy**: sections Where your data lives, Lock (default 5 minutes), Photos and names, Client data, Advanced
  (only while the vault is open and her page is published: "Replace form key"; no backup key row since D203;
  `PrivacyAdvancedSection`: one confirmation dialog with a destructive "Replace key", a spinner on the row with a
  VoiceOver label, then a footnote with the new key code, or an `ErrorNotice` (offline, or any other failure);
  identifiers `privacy.replaceInboxKeyRow`, `privacy.replaceInboxKeyConfirmButton`, `privacy.replaceInboxKeyDone`,
  `privacy.replaceInboxKeyError`) and Legal. The More row has no subtitle.
  The terms with the DPA and the privacy policy (and, in the German localization only, the Impressum, row
  `privacy.legal.impressum`, D105; `LegalNotice.offered(in:)`) open in a Legal notice sheet read from the bundle, laid out as title,
  section and paragraph blocks (`LegalTextRenderer.blocks`: titles in `Typography.subtitle`, numbered sections in
  `bodyStrong`, both VoiceOver headers);
  pending operator fields are visibly pending in DEBUG and absent in Release; the word "draft" never appears.
- **7.8 Export**: D18 copy (Save to Files or share, no e-mail link, no format choice).
- **7.9 Backup key**: removed (D203, 2026-12-07). Her key travels with iCloud Keychain; Privacy has no backup row.
- **7.10 Help**: five questions as rows, "Write to support" and "Send feedback" as `mailto:` links; no chat. With no
  mail app, `HelpNoMailNotice` above the rows gives the address and "Copy address" (`help.noMail.notice`,
  `help.noMail.copyButton`); it comes on screen, takes VoiceOver's focus and goes once copied (a toast says it).
- Feature-local components (not Design System): `RegionSection` (a choice row that pushes the searchable list of region presets, D108), `WeekClockCard`, the preview
  bubbles. No new tokens, colors or fonts.

### Visit form: specialized by niche, with its own options

- Each profession's fields come with its own options (the profession catalog's `tags`; never called quick
  replies, which are the ready-made messages, LANG-08): a list with a check (`OptionCheckList`, D163) that ends in
  "New option"; she can still type anything, and "Save to reuse" keeps her answer for next time. Reaction and aftercare show her professions'
  answers ("Watery eyes" for lashes, "Razor bumps" for barbers). Products and actives offer her product list and then
  the profession's names. Fields with options never fold under "More fields". A field she made with no answers
  stays one line. Research and sources: `docs/agent-notes/record-fields-by-niche.md`.

### Quick access (Home avatar)

- Her avatar on Home is a button (44 pt at accessibility sizes, never hidden) that opens the **Quick access** sheet:
  her name with her face (`ProfileHeader`, the parts of More's dark card, here with no card: avatar, name in serif, profession · region,
  arrow; VoiceOver says "Open account"; while iCloud is full the `ICloudFullLine` under them, which opens Privacy and
  security, D123), the booking link shared with the booking page settings (`BookingLinkCard`, dark: link,
  status, the next step as the one orange button, Copy and Share side by side in the small glass of the hero; once online "View my page" is that orange button, MR-BB13), "Business" (booking page,
  services, availability, products, record fields), "Preferences" (plan, notifications, language and region), then
  Lock now and All settings. A row closes the sheet and opens the same screen on the More tab (`QuickAccessItem.path`),
  so each setting has one screen. The row subtitles come from `SettingsSubtitles`, shared with More.
- Her photo is changed by a tap on the circle (`EditablePhotoAvatar`). It then shows in Home's avatar, Quick access,
  More and Account.

### Avatar photos (PHOTO-1, 2026-11-28, `docs/agent-notes/w5-photo.md`)

- **On her booking page (WEB-1, D109):** the booking page settings have a "Your photo" section with one switch, "Show my photo on my booking page" (`bookingSettings.photoSwitch`, on by default): her own avatar photo shows in the page's circles (96 pt hero, 44 pt headers, 32 pt confirmation) instead of her initials. A client's photo never goes there.
- **The client's own photo, from the booking page (D177, 2026-12-04, canvas `design/prototype/foto-cliente-2026-12`):**
  Bk-8 (and Bk-10 for a verified request) shows one optional `card` under the booking, centred: a 64 px `sunken`
  circle with the person icon, the question (`strong`), one `meta` line, "Take or choose a photo" (secondary, camera
  icon: the page's primary stays "View appointment") and "Not now" (tertiary). After a pick: "Your photo", the picture
  in a 160 px circle (3 px `surface` gap, 2 px `rose` ring), "This is how {name} will see you.", "Send this photo"
  (secondary, busy while sending) and "Choose another" (tertiary). Sent: a row with the photo in a 44 px circle at the
  start of the line and "Photo sent to {name}" with "It was sealed on this device. Only {name} can open it." (role status). Errors are
  a level 3 `Notice` inside the card. Focus moves to the card's heading at each step, and to the screen title after
  "Not now". The picture fades in only without Reduce Motion. Light and dark from the tokens; in Arabic the row reads
  right to left. Classes `photo-offer*` in `web/src/styles/components.css`.
- **Changing a photo (owner, 2026-11-28):** always a tap on the circle itself, through `EditablePhotoAvatar` (`Screens/Shared/Avatar`): Quick access, More's header, Account, the client record and Edit client. The menu: View photo and Crop photo (when there is one; one line in every language), Choose from library, Take photo, Remove photo. No badge, no separate row or note.
- **Move and scale (PHOTO-2, 2026-11-28, `docs/agent-notes/w5-crop.md`, D112):** every new photo, from the library or the
  camera, and Crop photo on the one she has, opens one full-screen step before anything is saved, as in Contacts:
  the photo under a circle as large as the safe area allows (16 pt margins), the rest of the photo dimmed
  (`FramingPalette.scrim`, black 62 %, 80 % with Increase Contrast) with a 1 pt white ring on the circle's edge; pinch
  to zoom around the fingers, drag to move, double tap to zoom in to 2.5x where tapped and back; the photo can never
  leave an empty corner in the circle's square, and zoom stops where the saved square would fall under 512 px of the
  kept original (at most 4x). System bar: inline title "Move and scale", ✕ (`role: .cancel`) and ✓ Choose
  (`role: .confirm`). Choose closes the step at once and saves exactly the framed square (the circle shows the saving
  spinner) with the whole photo kept beside it (2048 px at most, no metadata, sealed; never on the booking page).
  Crop photo opens that whole photo where she left it, so she can zoom out and move past the old square; reframing
  without a change saves nothing. Dark in both appearances, like the system's photo editors; the canvas stays left to
  right in Arabic (a photo is never mirrored). VoiceOver: the step announces its title; the photo is one adjustable
  element ("Photo in the circle", value "Zoom 100%"): swipe up or down zooms, actions Move up / down / left / right
  (offered only while the photo can move that way); zoom steps and double taps animate only without Reduce Motion.
  Loading (a photo still coming from iCloud, the vault) is a spinner with ✕ live and ✓ disabled; an unreadable photo
  closes the step with "Couldn't use this photo". The one custom screen of the photo flow: the native `PhotosPicker`
  cannot crop.
- **Where:** every circle that shows her or a client in the vault is `PhotoAvatar(name:ownerID:size:)`: the photo when
  there is one, else the gradient initials, same size. People who are not in the vault (a booking request,
  the waitlist, an import preview, the welcome loop's stage) keep the plain `Avatar`.
- **Sizes:** lists, agenda, Home rows and pickers keep their 36-52 pt; Home's next-visit card is 60 pt;
  the client record shows the photo as its cover, as wide as the screen. Up to 56 pt the circle uses the shared 160 px thumbnail; larger ones
  read the full photo scaled to their pixels.
- **Client record header:** with a photo, a tap on the circle opens it full screen (`AvatarPhotoViewer`, the system
  zoom transition from the circle, pinch / double tap zoom through `ZoomableContainer`, Close or swipe down); a
  30 pt camera badge on the circle's trailing bottom edge (44 pt touch area) opens the menu Choose from library / Take
  photo / Remove photo. Without a photo the circle and its badge are one menu, "Add photo". A spinner sits on the
  circle while a photo is prepared.
- **Pickers:** the native `PhotosPicker` (out of process, no library permission) and the system camera
  (`UIImagePickerController` without its own square editing, which would repeat Move and scale; hidden where there is
  no camera). The camera and Move and scale share one full-screen cover. Nothing is written to the camera roll.
- **Feedback:** saved / removed are VoiceOver announcements (the circle changes in place); "Couldn't use this photo",
  "Couldn't save the photo" and "Couldn't remove the photo" are problem toasts. No toast or push ever shows a photo or
  a name for it.
- **States:** no photo = initials; loading = initials until the small image arrives; the full-screen view shows a
  spinner, then the photo, or the "photo is no longer here" empty state if it was removed on her other iPhone.

### The client's photo from the booking page (D177, canvas design/prototype/foto-cliente-2026-12)

- **Where it comes from:** after a client books on the web page, she may send a photo of herself. It is sealed in her
  browser and reaches the app as a mailbox item of kind `avatar`. It never rings, never makes an Alerts card, and no
  toast names anyone (D67).
- **A client with no photo:** the photo becomes her photo at once, through the same pipeline as a photo the
  professional takes (`AvatarPhotoService`: at most 1024 px, re-encoded, no metadata, sealed). Every circle shows it.
- **A client who has a photo:** her photo stays. Her record shows one quiet line under the notices,
  `ClientPhotoOfferLine`: the new photo small in a 40 pt circle, "Use the new photo?", and two native link buttons,
  Use (`belloLink`) and Keep current (`belloQuietLink`), side by side while both fit, one under the other otherwise and at
  the accessibility sizes. Use replaces the photo (VoiceOver hears "Photo saved"; a failure is the usual problem
  toast); Keep current deletes the new one. Ids `clientRecord.photoOffer`, `.use`, `.notNow`.
- **A client with no photo, at her visit:** the appointment shows one line in a card, `AppointmentPhotoLine`: a camera
  icon in the clients' area color, "No photo yet", and the link button Take photo. It opens the app's camera and the
  Move and scale step, like the record's photo menu (the photo library where there is no camera). It shows on a visit
  ahead or done, never on a cancelled or missed one, and leaves once she has a photo. Ids `appointment.photo`,
  `appointment.photo.take`.
- **Ask only once:** links the app sends to a client who has a photo carry `f=1` (`ClientPhotoLink`), so the page
  does not ask her again.
- **States:** nothing to show = no line; saving = the line leaves while the photo is saved; a photo that cannot be used
  leaves quietly.

### Her own forms (FORMS-A, D131)

**Forms and consents (forms plan P1, 2026-12-09, D218 to D222).** More's row and the screen are "Forms and consents"
(inline title). Top: "New form" and "New consent" side by side (`FormsCreateButtons`, secondary style, a lock without
Pro) and the paper door under them (`IntelligenceButton` with a line of what it does, `formsStart.ownForm.detail`,
and the `apple.intelligence` symbol and name in the
IntelligencePalette gradient, only where available). Sections: health form, forms, consents, drafts, then the archive
row; a consent row has the signature tile. No Send on the rows: every form, consent and the health form open one
detail (F6) with Send as the one primary button, Usage (answered or signed, waiting, expired), then Edit and "See it as
your client does" rows. Creating opens the gallery with Blank first and the profession `FilterMenu`. Sending asks
"Who is it for?" from Forms, nothing from the record, and closes once her chat opened (D220).

- **Library** (6.14; D163, F2): on the mist. "To see" is a row of faces with the points of each new answer and See all,
  which opens Clients on To see. Then "Your forms": the health form first, her forms with the count of answers to see,
  her drafts with Continue, and Archived last. The templates of her profession are cards side by side, each with its
  first two questions and "Preview". A count that could not be read is never a zero: a notice with Try again says so.
  Without Pro the rows say Read only.
- **New form card** (D188, A; canvas formularios-refino-2026-12): first on the page, no + in the bar. Three doors:
  Blank and From a template side by side (`forms.new.blank`, `forms.new.template`), then
  "From your own form" full width under them with the sparkle (`forms.new.ownForm`, "Apple Intelligence" in text
  only where the iPhone has it, D189). It is a native menu (F1-ia, D225; `formImport.menu.<scan, photos, files>`, Scan
  only where the iPhone has the document camera); the picked paper opens "Your own form" (`FormImportView`) reading it,
  "Read on your iPhone. The photo or file never leaves it.", and then the review at once, which is the editor (F3c):
  "Type" at the top, a `MenuRow` already on what the paper looks like (`formImport.kindMenu`: Form, Health form,
  Consent; without Pro "Pro" under the kinds that need it, D197) with "Suggested from what we read." under it while it
  is, then the questions, each with the paper's words it came from ("Page 2 · “…”", `FormImportWording.paperSource`),
  "Not used (N)" (`formImport.leftOut.<line>`: a tap makes the line a question where it stood), and "Add", the
  builder's native Add menu (`formImport.add`, `formImport.add.<question, section, photos, files, signature>`); for
  the health form "Already in your health form" (turned on) and "Your new questions". Choosing Consent opens the
  consent editor on the words (D226). Saving opens the item's page (the health form's detail for the health form).
  Reading a long document and Apple Intelligence's
  check show `TaskProgressBar` (form import fidelity, C10) above the screen's button, never a spinner instead of it:
  "Reading page 4 of 13" and the whole percent (`formImport.reading`, `formImport.buildProgress`): one percent for the
  whole import (reading 0 to 60%, putting in order to 70%, Apple Intelligence's check to 100%) that never goes back
  (`FormImportProgress`), while the orange
  button under it reads Stop (`formImport.reading.stop`, `formImport.buildProgress.stop`; D212). The review
  says how many questions the document asks, then "9 sections · 2 photo requests · signature at the end ·
  5 to check" (`formImport.review.summary`); a row the import kept but was unsure of carries the orange "Check this"
  badge and why under its kind, a block only she fills "Only you", an added photo request "Added"; the form's opening
  words are an editable field ("What the form says first"). With no form yet the card says what a form is for. Each question form's row has its own Send
  (`forms.send.<id>`): it asks who, then opens the send sheet with that form chosen. Consent forms show a Consent
  badge and no Send on the row.
- **Template preview** (`FormTemplatePreviewSheet`, D188, A3): a sheet with the templates (`formTemplate.row.<key>`)
  or one template already open: its questions as the client sees them, how long it takes, and "You edit a copy. The
  template doesn't change." Looking is free; "Use this template" (`formTemplate.use`, dock) closes the sheet and then
  opens the builder on the copy, or the Pro sheet without Pro. A draft is discarded from its long press or a VoiceOver action, and that asks.
- **A form's page** (D163, F3): serif name, "5 questions · adds points · version 2", then Send (orange), Test and Edit as
  round actions; under them one line by month (`FormPageLine`, `FormPageItem`): answers with a filled dot, the person
  and a small score ring; links with a hollow dot and their state, dim when over. The filter at the first header shows
  all, To see or Links (every link, also the answered ones). Opening the page marks nothing as seen. Nothing yet: "No
  answers yet", "Send the link to a client." Archived: Restore and Test. Without Pro, Send has a lock and opens
  `FormsProSheet`. The ⋯ menu has Duplicate and Archive (or Restore) and, for a form never sent, Delete.
- **Links**: links that could not be read are an `ErrorNotice` with Try again (`formLinks.error`), never "no links yet".
  Each state has its own word: Created, Copied, Shared, Answered, Expired, Turning off, Turned off. Turning a link off
  asks first, says "Turning off" until the server answers, and stays in the list as ended. When the server refuses, a
  notice says the link still opens, with Try again (`formLink.ending.refused.*`). An answer that came first is kept.
- **Archive** (D163, F2): at once, with Undo in the toast, which also says when links are still open. It deletes nothing
  (answers, versions and links stay); Restore, at the end of its row, brings it back.
- **Delete** (owner, 2026-12-03): only a form never sent: no version used, no link, no answer. The page's ⋯ menu, holding
  its row in the library or in the archive, and a VoiceOver action; `removalDialog` asks beside the control, then the
  page leaves with a toast that names no one. Links or answers that could not be read hide Delete. The vault checks again
  in the same write (`CustomFormRules.canDelete`). Only the versions and the draft go.
- **Without Pro** (D121, 12A to 12E): create, edit and send open `FormsProSheet`: the plan screen from its forms door
  ("Your forms are part of Pro", the forms benefit first, D178); its close button comes back to the same place;
  reading, reviewing, notes and testing stay. Looking at templates is free; using one asks. "Your Pro ended" is one
  notice with See plans.
- **Builder start and items** (D188, B; canvas formularios-fotos-2026-12): a new blank form opens on its title, with the
  keyboard up, and no warning. The empty form shows three tiles (`FormBuilderAddTiles`): Question (pink, forms area),
  Photos (purple, clients area), Files (blue, agenda area). With items, the list header counts them and "Add" is a
  native menu with those three, Section and Signature (`formBuilder.add`, D225; two signatures at most, `FormItemRules`). Each item's row starts with its kind's `IconTile`; a request's
  detail line reads "Photos · Before · 3 photos · required". "At least one question" (`formBuilder.noQuestions`) shows
  only after she saves or tests an empty form. Form-level limits are warning notices (`formBuilder.formIssue`): more
  than 10 photos and files, a consent without its text or too long. Duplicate hides when the copy would pass the limit.
- **Question editor** adds "How the client sees it" (`formQuestion.preview`) and, while the form has room, "Next
  question" (`formQuestion.next`): it keeps this question and opens a blank one.
- **Photo and file request sheet** (`FormRequestEditorSheet`, `formRequest.*`): the words (with her profession's photo
  presets or file suggestions as chips, which fill the words and the count), for photos "How to take them"
  (`formRequest.photos.details`, optional, filled by a photo preset's details and hers to change; the page and the test
  show it under the title, D199), for photos the purpose (Before, Progress,
  After, `SegmentedChoiceRow`), the count (1 to 4 photos, 1 to 3 files, never past 10 in the form), Required, and for
  photos "Show tips". The footer says where they land: the visit's photos by purpose, or Documents. Delete asks.
- **Test** (D188, E): a lilac strip on top ("Test · nothing is sent or saved", `formTest.strip`); the start is the client's page:
  her message as a bubble with her name and avatar and the sealed line. Photo and file steps show the client's request
  card (`FormTestRequestCard`: purpose, count, tips, empty photo tiles, a disabled Add file; nothing is taken or sent).
  The end says where each request would land (`formTest.landing`).
- **Builder** (1H to 1L, 1U to 1W, 11B to 11D): a full-screen cover with close, "Draft saved" and Save at the top. What
  she writes is kept by itself as a draft in the vault (0.8 s after the last change, on close and in the background):
  closing never asks and loses nothing. On the mist (D163, F5; canvas FO-06): the title as the big serif heading
  edited in place (`InlineTitleField`, `screenTitle`, no box), the description right under it as plain words edited in
  place (`InlineTextField` `.plain`), with one line: the client reads her words as she writes them, nothing is
  translated; the questions as cards (`FormQuestionCard`: number, how it is
  answered, its answers with the points in pink when there is one score), a dashed "Add question"
  (`AddLinkButton(isDashed:)`), the points card with Edit and the ranges on a band (`RangeBand`; off is a toggle), and
  Test in the floating bar. "Reorder" opens a sheet with native drag; a long press has Move up, Move down, Duplicate and
  Delete, also as VoiceOver actions. Save is orange.
  A form with no question says what is missing with the button to fix it; a used form says what saving makes (the next
  version, with how many answers and open links stay as they are).
- **Question editor** (canvas FO-07): a native `List` on the mist: the question as a serif title edited in place with a
  dashed line under it (`InlineTitleField`), one card with "How it's answered" (`MenuRow`, the system menu of the five
  types) and Required (its hint is the VoiceOver hint), then the answers on the first screen, in one card (`FormOptionRow`: drag handle, the words edited in place with no
  box, the points with − and + at the end of the row; several indicators and large text put the points under the
  words), "Add answer" (link), Delete (`removalDialog`). Swipe deletes an answer; VoiceOver has Delete, Move up and
  Move down as actions.
- **Indicator editor**: name, ranges as compact cards (`FormRangeCard`: "4 to 7 points" with the native stepper on one
  line, the name and "Your text" edited in place). The stepper moves where a range starts; the first starts at 0, so
  its stepper moves where it ends. Delete is in the span's menu and in the accessibility actions. A range nobody can
  reach says so in amber on its own card (`NoticeTone.caution`), with the highest start that works. Two more amber lines
  do not stop the save: no answer adds points yet, and no combination of answers lands in a range. "Add indicator" and
  "Turn off points" are at the foot of the sheet.
- **Test** (1N to 1P): the steps of the client's page (built from `PublicForm`, the same limits and checks): the
  introduction with how many questions and about how many minutes, one question per page, "Check your answers" with
  Change on each. The options are a list with a check (D163, F5), the steps `SegmentedProgress`, the question serif. The
  end has the seal, then the result only she sees, with the points and where they came from; a range no answer reaches
  is an amber notice with "Check the points". She can go back and change any answer. Nothing is sent or kept: the
  answers live in memory and go on closing, signing out or locking (the test stays open, at its introduction).
- **Form saved** (1Q): after the first save, "Send to a client" or "Send later", which opens the page.
- **Send** (1R to 1T, 1X, 1Y, 2A to 2F, 12D): who, which form, the message, Share, then the link and its history. From the
  record the client comes filled in; from the form she is asked who (`ClientPickerList`: search and + in the bar), with the clients that already have an
  open link marked by a chip. An open link is shown again instead of making a second one, and the notice says so. Offline, the same link
  is tried again. What is missing (page not online, no health form) has the button to fix it.

### Changes from D60 (health forms are her own papers too)

- **4.5** is a folder. First section "Health forms": the same list card as the consents (label or "Health form",
  Signed / Not signed chip, date, "Photo kept"), Add in its title (D170), a footnote that the app asks no health
  question and nothing leaves the iPhone, and under it "Review every 12 months" with the review chip, counted from the
  last signed health form. The empty folder says to use her own form, sign it with the client and keep a photo or file.
  The in-app questionnaire and its "Fill in the form" button are gone. Answers recorded in the app before D60, or sent
  from the booking page, show read-only under "Answers recorded in the app". Then "Consents" (every kind but health
  form) and the patch test log. The record sheet adds the "Health form" kind first and reads "New health form" /
  "Health form" for it.

### Changes from D55 (consents are the professional's own business)

- **4.5**: title "Health and consents". Section "Consents": a list card of records (her label or the kind title; chip
  Signed / Not signed, sage / amber; "Signed · date" or "Not signed · noted date"; "Photo kept · Note"), Add in its
  title (D170) and a footnote that the paper is signed with her. Sheet "New consent" / "Consent": kind chips
  (Treatment, Photo, Guardian, Other), optional label, "Signed" switch with a date, note, an optional photo
  (`PhotosPicker`) or file (`fileImporter`) of the signed paper with a preview (photo, PDF through PDFKit, or a file
  icon with name and size), Remove, Delete consent (destructive, confirmed) when editing, Save consent (primary) in a
  bottom bar.
- **Health form sheet**: questions and the under-18 switch with the minor's name only; no agreement, signature or
  guardian name; Save is "Save answers".
- **6.14**: the consent text section and preview sheet are gone. **Export PDF**: consents print the label and
  "Signed <date>" or "Not signed", never the photo or file.
- Design System: `DataImage` (bytes to image, promoted from the treatment flow) and `PDFDocumentView` (a PDF from
  memory; nothing touches the disk).
- Identifiers: `health.addConsentButton`, `health.consent.<uuid>`, `health.consent.empty`, `health.consent.footnote`,
  `consent.{closeButton,kind.<kind>,labelField,signedToggle,datePicker,noteField,addPhotoButton,addFileButton,
  removeDocumentButton,documentPreview,preparingDocument,deleteButton,deleteConfirmButton,error,saveButton}`.

### New booking and the health pages in the new look (D170)

- **Where:** New appointment, Reschedule, Edit appointment, Block time and its list, Suggest and Offer a time, Health
  and consents with its sheets, the health form questions. Map: `docs/plans/newvisit-map.md`.
- **All of them** stand on the mist (the client's colors, the brand's with no client), every box is `belloCard` or
  `ListCard` off the mist, and the last action is in the `FloatingDock`. The choices stay as D108 drew them: rows that
  push a list, chips for times and days, segmented for two or three options.
- **Health and consents:** Add is in the title of each folder (the words of its old row are the VoiceOver hint); an empty
  folder is only its words, without a card; a row leads with its tile, as in the record's Documents. The answers are a
  line (`HealthAnswersLine`, `HealthAnswerRow` on `TimelineRow`): a hollow dot where there is no answer.

### One health answer, and the folder goes (D173)

- **Supersedes** the folder parts of D60, D55, D161 and D170 above: there is no "Health and consents" screen any more.
  The record's **Documents** is the one place for her papers (health forms, consents, patch tests, the review line, one
  Add); each health form answered in the app or from the booking page is its own row there and opens its **answer
  page**.
- **Answer page** (canvas `design/prototype/saude-resposta-2026-12`): on the client's mist, with the tab bar. At the
  top `ClientAnswerHeader` (the photo, the serif name, and "Health form · yesterday, 18:20"; the same header as the
  review of her own forms). For a form filled in for someone under 18: one `StatusLine` with the info icon ("Filled in
  for someone under 18"), not a box, and under it the link "Note the guardian's consent", which opens the consent sheet
  on the guardian kind. Then the answers on their line (`HealthAnswersLine`), the young person's name for a minor, who
  gave the answers, and the lock footnote "Private. Only you can see this." No ⋯ menu: the folder offered no action
  for one form. States: skeleton while it loads, an error with Try again, and "This health form is gone" when the form
  was deleted with the client's data.
- **Other ways in**: Alerts' "Health form from Ana" opens that form's answers; the visit's Documents row (it was
  "Health and consents") opens the client record on Documents; "No consent" / "No patch test" before a visit open
  their sheet over the appointment. Opening a form that just arrived takes it out of "To see", whichever way she came.

### Alerts in the new look (D166)

- **One card of rows per category** (`AlertListCard`, a `ListCard`; a row is `AlertRow` on `ListRowContent` with the
  `IconTile` of its area) in place of one box per alert, on the brand mist, pale and drifting, in the list and in its
  empty, loading and error states. The cards and the permission line are off the mist (`isOnMist` false).
- **An alert with one thing to open** (request, reschedule, suggestion, waitlist, overlap, refused move, coming up,
  to reach out, record to finish) is itself the button, with a chevron; the word its button had is the VoiceOver hint.
  **An alert that asks for a decision** keeps its buttons under its words. Booking activity: the row opens the visit,
  its other step stays a button; Done only where there is no visit to open.
- **Three rows, then "See all"** (`home.seeAll`, opens in place) for booking activity, tried to book, visits to close
  and records to finish (`alerts.<kind>.seeAll`, `toClose.seeAll`). With VoiceOver every list is whole, and what waits for an
  answer always is, so the "Waiting for you" rotor (these four lists too) and a tapped notification reach every row (the scroll's anchor is inside the row).

### Form link statuses and answers to review (P6, D230, D231)

- **`FormLinkStatusChip`** (`Screens/Shared/FormLink`): the one chip of a sent form, consent or health form, ids
  `formLinkStatus.<waiting|toReview|kept|expired>`. Waiting is `info`, To review `pending`, Kept `completed`, Expired
  `attention`; where it shows is `FormLinkStatusRules.showsChip` (under Documents' "Waiting" only Expired, under
  "Kept" none). Used by Documents, the link's screen header, a form's page and Alerts.
- **The line under a link** (`FormLinkLine`): "Sent yesterday · opened today, 9:12", "Not sent yet", "Expired
  yesterday". The link's steps add "Opened by the client" between Shared and the answer.
- **Answers to review** (`AnswersToReviewSection`, `alerts.answers`, count `alerts.answers.count`, rows
  `alerts.answers.<responseID>`, `alerts.answers.health.<itemID>` and `alerts.answers.consent.<consentID>`): first
  under the notices; a `PersonRow` with the form ("Health form" for one; a consent's label, or its kind's title) and
  when it came, the "To review" chip and a chevron; a tap opens the review, the health form's answers or the consent's
  signed copy (pushed, D231). The health forms filed by link live here, no longer in "From your clients". Opening an answer reviews it, so the review's bar offers the
  next answer (or saves a changed note) and never says "Finish review" on arrival. History's answer rows use the
  same chip while new and none once reviewed.
- **A consent signed by link** (D231) is "To review" until she opens its signed copy: Documents lists it under "To
  see" with the shared chip before "Signed", and it leaves for "Kept" once the copy was shown (from Documents, the
  link's screen or Alerts). A paper, and a consent signed in person, are kept at once.
- **Reminder to answer** in "To send": the row's line is "Skin check · sent Monday" or "… · opened, not answered"
  ("not signed" for a consent).

### Client mode: in person on her iPhone (P4, D240 to D243, `Screens/ClientMode/`)

- **The cover.** `View.clientMode(_:onEnd:)` presents `ClientModeView` with `belloFullScreenCover`: no tab bar, no
  record, no sheet reachable. `ClientModeHeader` on the forms wash: "For Ana · Hand back at the end"
  (`clientMode.header`, `Text(spoken:)`), one line at every size ("For Ana", `clientMode.header.short`, when the
  sentence does not fit; D265) and a `belloLink` "Hand back" (`clientMode.handBack`). The end screen has no bar. Before the end Hand
  back asks first (a confirmation dialog, "What Ana did is not kept."); at the end it asks her Face ID at once. When
  something was filed, her app comes back with the toast "Kept in Ana's record".
- **A form** (F9b to F9d, `ClientModeQuestionView`): one question per screen, a progress bar, "Part 1 of 2 · About
  you · Question 1 of 3 · Required" (`clientMode.position`), the question as a title, then the native answer
  (field, options as `ChoiceRow`, photo tiles "Photo 1 · Front" with Redo, file rows with Remove and two secondary
  buttons, or a name field plus the signature row). The floating dock holds Continue / Finish (`.belloPrimary`) and
  Back; a missing answer says why under the question (`clientMode.problem`).
- **A consent** (F9e, `ClientModeConsentView`): version eyebrow, title, her words in a card or her document's pages
  with "Initial" under each (secondary, then a green "Initialled"), one card holding `TickBoxRow` "I have read and
  agree" and her image-use tick "(optional)" at body size (`isProminent`), the full name, and `ClientModeSignatureRow` ("Signature and selfie", a row with a
  chevron; once done, the signature on paper and the selfie as thumbnails with Redo each). "Sign" in the dock stays
  dimmed with one footnote "Missing: your full name and your signature." (`clientMode.missing`).
- **The signature** (F9e-assinar, `ClientModeSignatureView` + `SignaturePad`): its own screen, landscape-only
  (`OrientationLock.lockLandscape`). The pad is always light paper (`SignaturePalette`: ivory, ink 0x141414 at 17:1,
  a guide line and edge at 4.4:1, the caption at 8.6:1), 3:1, a line with her name under it, "Sign here with your
  finger" while empty. Beside it: Cancel and "I can't draw: type my name" (links), Clear (secondary), Done (primary,
  dimmed until there is ink). VoiceOver: "Signature area", value Empty/Signed, with a hint to type the name instead.
- **The selfie** (F9e-selfie, `ClientModeSelfieView`): "Signature ready" (success), "Now a selfie", "So Marina knows
  it was you who signed.", "Take selfie" in the dock (front camera, `CameraPhotoPicker`).
- **The end** (F9f, `ClientModeDoneView`): `SuccessSeal`, "All set, Ana", "Your signature is kept." / "Your answers
  are kept.", "Hand the iPhone back to Marina.", Hand back (primary) and "Marina's Face ID opens the app again.";
  a failed check says "Not confirmed. Try again with Face ID or the passcode."
- **Locked** (F9h, `ClientModeLockedView`): over everything after 2 minutes without a touch (none while a camera or
  file picker is open): lock glyph, "Locked", "It was idle for 2 minutes…", "Continue with Face ID" (primary) and
  "Start over" (secondary).
- **Entries.** F6: `FormDetailActions`, Send and "Fill in here" side by side (stacked when the words do not fit),
  then "Who is it for?" (`ClientModeWhoSheet`, `ClientPickerList`). F7: Documents › Add › On your iPhone: "Fill in a
  form" and "Sign a consent" first (`ClientModeChooserSheet`, her forms or consents in a `ListCard`). F13: Register
  visit, under the photos, "Before you start" with Sign here on each consent that is missing (`VisitSignHereCard`,
  P8's card below). Without Pro each opens the plan (D242).
- **Kept.** A consent signed here reads "Signed here · date" on its row, "Signed here" in the history, "Signed here:
  Ana Costa" on its detail and "Signed in person" on the signed copy, which opens like one by link.


### Forms P9: the canvas items left for later (D250 to D255)

- **Send several from the record (F8a, D250).** From a client's record the send sheet is "Send to Ana" with one
  section, "What" (`formSend.batch`): a native list, each row led by its kind's tile (shield, signature, document) and
  ending in a check when ticked (rows `formSend.choice.<health|id>`, the same ids as the one-form list; D264).
  "Ask for a signature" opens the same sheet with her consents only. The health form and the chosen service's
  suggested consent start ticked when `BeforeVisitCare` says they need action ("Suggested · …" in the row's detail)
  and show alone; a row she unticks stays. "Other" (`formSend.batch.other`) opens the whole list of the one-form
  sheet, with ticks: "Recently sent", "All", search on a long list and "Or create one now" (a form made there comes
  back ticked). With nothing to tick at the start the whole list shows at once. The visit row, one line "The message
  opens in the client's chat, ready to send or change." (`formSend.batch.messageNote`, no bubble) and one button that makes every link and opens her chat once (SMS as the fallback, the share sheet without a number).
  Nothing is sent when one link fails (the notice says why). One ticked is the one-link Send, with its status (an
  open link shown instead of a second one). With several, a link already open goes into the message again. `Screens/Shared/FormLink/FormSendFormList` (`ticks`),
  `FormSendViewModel+Batch`, rules `Support/FormSendBatchRules`, text `FormLinkMessage+Several`.
- **Suggested in services (F6, D251).** A consent's page lists, under "Suggested in services" (`formPage.suggestedIn`),
  the services whose suggested consent it is, sorted by name, "Turned off" under a service that is off; each row opens
  that service (`formPage.suggestedIn.<id>`). Rule `Screens/Forms/Page/Support/ConsentServiceRules`.
- **Update here (D252).** When "Before you start" says the client's health form is due for an update, its row offers
  "Update here" (`<prefix>.care.health.updateHere`): client mode asks her current health form one question per screen
  with the last answers in place, and files a new health form on the iPhone. Nothing leaves it.
  `ClientMode/Support/ClientModeHealth`, `Managers/Forms/HealthUpdateSource`.
- **The prefill by link (W9, D253) is not built**: a proposal for the owner (forms-link-contract.md 9.1). By link the
  health form opens empty.
- **Booking web, a link already answered (W8b, D254):** under "Already answered", "Maria received it on December 8 at
  9:30" (`form-link-answered-when`), in the reader's time zone; nothing without the time.
- **Booking web, the client's copy (W7f, W7g, D255):** the signed consent page offers "Save my copy (PDF)"
  (`consent-copy-save`, secondary) with "On the next screen, choose Save as PDF." The copy (the consent's words or
  pages, the ticks, the signature, "Signed by … on … at …", "Made on this device. Bello Hub keeps no copy.") is a
  hidden child of `<body>` that only print shows; the browser makes the PDF, so every script and right to left draw.

### Care moments (forms P8, D246 to D249; canvas F13, F14, F15a, F15b, F17, F18)

- **Before you start (F13, F15a, F15b).** One card, `Screens/Shared/BeforeVisit/BeforeVisitCareCard`, from one rule
  (`BeforeVisitCare`, Models/Forms): in Register visit under the photos, titled "Before you start" (container
  `visitForm.signHere`, rows `visitForm.care.*`), and in the appointment under its timeline (`appointment.care.*`,
  without the health row, which the appointment already has). Rows are `ListRowContent` with an `IconTile` (shield
  for health, signature for consents) and, under it, `.belloCompactSecondary` buttons in a `FittingRow`: the service's
  consent first ("Suggested for this service. Not signed yet."), then her consents never signed, then those signed in an
  older version when the newer one asks again ("Signed version 1 on {date}. The text changed."); each with "Sign here"
  (client mode, `visitForm.signHere.<formID>`) and "Send" (her WhatsApp with the link). The health form row says "Not
  answered yet." or "Answered on {date}. Time to ask for an update." (after "Ask again every", 6 months by default,
  D246) with "Ask by link". A `FooterNote`: "Only a suggestion: you can start the visit anyway." No chips; what is done
  leaves the card, and the card goes when nothing is missing. Without Pro, Sign here and Send open the plan (D242).
- **Service editor, "Suggested" (F18).** Between options and reminders: a `MenuRow` "Consent" (None or one of her
  current consents, `serviceEditor.suggestedConsentMenu`), the aftercare switch and text (moved from reminders, ids
  kept) and the footnote "Shown before each visit of this service while it is missing. Nothing is blocked."
- **After the visit (F14).** "What now" adds "Ask for follow-up photos" after Send aftercare when she has a form that
  asks for photos (`treatmentFlow.saved.followUpPhotos`). A tap asks the day in a `confirmationDialog` whose buttons
  are dates (3, 7, 14, 30 days; `treatmentFlow.saved.followUpPhotos.<days>`); done, it reads "Planned" and "{form} · in
  To send on {day}", with the toast "Follow-up photos planned". On that day To send shows "Follow-up photos · {service}"
  (alone, never in Send one by one); its row opens the form's send sheet (`SendQueueFormLinkSheet`).
- **Signed copy (F17).** Print beside Share in the toolbar (`consentCopy.print`, `DocumentPrinting.printPDF`). The PDF
  lists her image-use answer and the pages she initialled under "Ticked “I have read and agree”", prints her image-use
  words after the text, and a consent signed in person ends with "Signed in person on {name}'s iPhone, handed back with
  Face ID or the passcode".

### Send queue on Alerts (D176, canvas design/prototype/fila-envio-2026-12)

- **Alerts in two parts.** On top, "To send" (`SendQueueAlertsSection`): a `SectionHeader` with "See all"
  (`alerts.sendQueue`, `alerts.sendQueue.seeAll`), the screen's one primary button "Send one by one" with the count
  (`sendQueue.sendOneByOne`, `.belloPrimary`), at most 3 rows in a `ListCard`, then one quiet line for the rest
  ("2 more now · 2 later today · next: 17:30", `alerts.sendQueue.more`). With nothing due now it is one calm line
  ("Nothing to send now. Next: 17:30.", `alerts.sendQueue.calm`). Both lines open the full list, and only the header
  says "See all" (FD-83: the calm line repeated it). Below, an "Updates" header
  (`alerts.section.notices`) over the alert sections as they were. The "To reach out" row is gone.
- **`SendQueueRow`** (`Screens/Shared/SendQueue/Rows`): a `PersonRow` with the client's picture and name, one line of
  why ("Reminder · tomorrow, 14:00"; "No phone on file"), a small status ("Late" in amber, "Waiting for 5 days",
  "Chat opened 10:32") and its one action under the words (D110): Send / SMS / Add while it waits, "I didn't send it"
  when done, "Send anyway" when left behind. A later message shows its time at the end instead. Ids
  `sendQueue.row.<id>`, `sendQueue.send.<id>`, `sendQueue.addPhone.<id>`, `sendQueue.notSent.<id>`,
  `sendQueue.sendAnyway.<id>`, `sendQueue.status.<id>`. Its words come from `SendQueueWording`, the one owner.
- **See all** (`SendQueueView`, pushed with `AgendaRoute.sendQueue`, on the mist, `sendQueue.screen`): Send one by one,
  then Now, Later today, one section per coming day, Done today (`sendQueue.section.<now|laterToday|day|doneToday>`) and
  a closed `DisclosureGroup` "Left behind today: N" (`sendQueue.leftBehind`). Empty, loading and error states are
  `ScreenStateView`'s ("Nothing to send").
- **Send one by one** (`SendOneByOneView`, a large sheet): "1 of 5" as the title, the client (`sendQueue.oneByOne.client`),
  the text in a `MessageBubble` (`sendQueue.oneByOne.message`) with "Edit the text" (a `TextEditor` in place), the
  native menu "Another way: SMS, call or copy" (`sendQueue.oneByOne.otherWay`), then at the bottom the primary "Open in
  WhatsApp" or "Send by SMS" (`sendQueue.oneByOne.open`), "Later" (a native menu: in 1 hour, tonight, tomorrow;
  `sendQueue.later`, `sendQueue.later.<option>`) and "Don't send" (a menu whose tap is Don't send and whose long press
  has "Never send this to this client", `sendQueue.dontSend`, `sendQueue.neverAgain`). Done: an `EmptyState`
  (`sendQueue.oneByOne.done`). Toasts with Undo for Later and Don't send.
- **Appointment**: when the reminder was never sent and its time passed (2 hours before), "Before you start" shows
  "Reminder not sent" with a Call link (`appointment.reminderMissed`, `appointment.reminderMissedCall`).
- **More, Messages, "Messages to send"** (`more.sendQueueRow`, `SendQueueSettingsView`): the notice switch
  (`sendQueueSettings.notifySwitch`), one `ToggleRow` per kind (`sendQueueSettings.switch.<kind>`) with its time while
  on (a `DatePicker` `sendQueueSettings.time.<kind>`, or a `MenuRow` of hours `sendQueueSettings.hours.<kind>`), and the
  fixed rule in the footer.

### W9 track A: booking page, account, services and devices (FD-19 to FD-60, 2026-12-14)

The final canvas pass left these differences open (docs/plans/final-capture-defects-2026-12-13.md); each now follows
its newest approved board.
- Booking page (MR-BB1 to BB7, B2): the link card says the status and a quiet accent "See what's missing" above the
  address (`HeroPalette.accent`, measured on the hero's orange glow at its peak; the hero link style uses it). The
  thumbnail is drawn on the page's own paper, in the light tokens whatever her appearance, under its address bar
  (lock and address), with a `hairline` edge in the light appearance only, where the paper meets the light mist (MR-BB18,
  FD-79); each block of the page is a white card with a pencil in its corner; WhatsApp is the page's
  outlined button. "On your page": the name row reads "Maria Silva · Studio Bella" with "In Account" under it; the photo
  row has its clients tile and her avatar before the switch (`ToggleRow.accessory`). Guests per booking is a menu
  ("Up to 1") like the notice rows. The sample times of What clients see are neutral chips (ink on sunken).
- Account (MR-A1): name, business name and @ are label · value rows of one card, edited in place (`LabeledValueRow`
  with a trailing text field); a field's error is one line under the card. The booking link row has Copy with its icon.
- Language and region (MR-A3): the pushed list of page languages has its own short title.
- Alerts (MR-G3): "To send" ends with the "When to suggest" door, the same `SendQueueDoor` as the full queue.
- Services (E2, V4): each price display choice has its short line under it in the system menu; after saving prices from
  the invitation, the card stays on that visit without its button.
- New appointment, booked (CV-NA5): "Not now" is a plain link; "Edit text" has its pencil.
- Privacy and security (K15, D358): Devices in the agenda blue, Recovery key in the forms pink.
- Devices (K4, K8, K10, K11, K17, K20, K22): the number to compare sits in its card (`ApprovalNumberCard`) on both
  iPhones; the new iPhone shows the two-iPhones picture (`TwoPhonesPicture`) over a centered title and a spinner on the
  waiting line. Refused: the shield in a coral circle, centered words, the note in a sunken card. The key offer: the key
  tile in the forms pink beside the round glass X, its three points as sage checks in one card (`KeyPointsCard`), the
  key on Save. Device detail: the iPhone in an agenda circle over a centered name, Find My on a messages tile. No key:
  what stays as sage checks and what stays sealed as amber marks, each in one card; "Look again" has its arrow.

### Changes from the prototype (S8 inbox: 2.9, 2.10, 2.11)

- **Entry**: the three screens are pushed from rows at the top of Alerts ("Waiting for your answer"): one row per
  booking request, one per reschedule request, and one Waitlist row ("A time
  opened up" when a cancelled time can be offered, with the number of people waiting).
- **2.10 BookingRequest**: the reason it waits is a notice per `PendingReason` (no-show limit: coral, with "See history"
  when the phone matches one of her clients; free registrations used: amber; new client: sage). "Start the count from
  zero" only for the no-show limit, sent before the approval. D61 (`BookingRequestReason`): a request from a phone
  she does not have, while her 10 free registrations are used and she has no plan, shows the amber notice
  `bookingRequest.reason.planNeeded` ("Your first 10 clients were free ... Tap Approve to see the plan"); Approve opens
  the paywall sheet, and once a plan is active (bought or restored there) the approval goes out by itself and the
  screen shows it accepted. A request the server held for the free registrations that she can approve now (a plan
  since, or a client she already has) shows the sage "Waiting for your yes" notice. A paying professional is never
  sent to the paywall. "Suggest another time" is built (HOME-04, HOME-05): see "2.10 BookingRequest, Suggest another
  time" and "Suggested times and waitlist offers" below.
- **2.11 RescheduleRequest**: "Now" (struck through while the request is open) and "Asks for"; the primary button
  says "Move the visit" (not the weekday name, which needs grammar per language); the timing notice says how long
  before the visit the client asked and her free-change rule, shown only when the request came inside the window;
  a time taken in the meantime makes "Choose another time" the primary (Reschedule of her visit, HOME-06; see
  "Reschedule request" below).
- **2.9 Waitlist** (first version; HOME-08 later lists every open time, see "Suggested times and waitlist offers"
  below): the hero is the earliest future cancellation nobody re-booked ("Freed by", time, day and service,
  length and end); "Waiting for this day" lists people whose days cover it, each with Offer (chip style) or "Offered
  until"; "Also waiting" lists the rest; "Offer to everyone" (primary, bottom bar) offers in order and stops when
  the time is taken. Remove is in the row's context menu and VoiceOver actions (no swipe inside a card). The
  "Cancels often" chip is built from her own clients and visits (`CancelsOftenBadge`, see below).
- **States**: requests show a skeleton until the first sync, an empty state when the request is gone, "Sending your
  answer…" (or "Saved. It is sent as soon as you are online.") while queued, and an outcome notice after; the waitlist
  has a skeleton, an empty state, an offer error (offers are never queued) and a taken-time notice.
- No new tokens.

### Changes from the security review (S8 leftovers)

- **Alerts, "From your clients"** (`MailboxAlertsSection`, pure `MailboxAlerts`): after the requests, one `AlertRow`
  per thing her clients sent through their sealed links: a check-in (feeling and her note in quotes; rose for
  irritation or a reaction, sage otherwise), a copy or deletion request (name and phone as the client typed them, and
  what to do), a form that could not be opened (rose, "Ask the client to send it again") or that waits for its client
  (peach), and "Health forms received" with a count. Each card has one secondary action ("Mark as handled",
  "Dismiss", "Got it") that clears it and acknowledges it on the server. Identifiers `alerts.mailbox.<itemId>[.action]`,
  `alerts.mailbox.imported.<itemId>[.action|.open]`. A check-in photo shows under its text (180 pt tall, rounded,
  spoken "Photo the client sent"), from memory only.
- **Alerts, "From your clients" (flow-mailbox)**: every card says whose it is ("Ana Costa · Glow Facial, Thu 1 Oct"
  for a check-in matched to its visit; "Not linked to a client yet." otherwise) and leads to the next step. Check-in:
  for a reaction or irritation `.belloSecondary` "Log a reaction" (Incident sheet for the visit) and "Book a check
  visit" (reaction check), then a pair (`MailboxButtonPair`, side by side or stacked) "Message <first name>" and "Open
  record"; without a client, "Choose the client" (`ClientPickerSheet`). Data request: "Export their data" (4.10), for a
  deletion the edit screen's "Delete data" row on the card, and "Open record". Each health form is its own card
  ("Health form from Helena", "See the answers" opens her Health section, "Got it"); an unmatched form offers "Choose
  the client", and "Dismiss" asks first ("Delete this health form?"). Ids `alerts.mailbox.<itemId>.logReaction|bookCheck|message|openRecord|
  chooseClient|export|deleteData|dismissConfirm`. Every check-in rings once while "Client check-ins" is on ("Check-in received", no name, no answer;
  quiet hours hold it) and its tap scrolls Alerts to the card; the records-to-write notification scrolls to the visits to close.
- **2.10 BookingRequest, answering (HOME-04)**: Decline asks first in a system confirmation dialog ("Decline Ana's
  request?", "Nothing is booked. If Ana gave an e-mail, we send them a link to choose another time.") with Decline (destructive), "Suggest another time instead"
  (opens `SuggestTimeSheet`) and Cancel. Under the outcome notice `RequestNextStepsRow` (rule `RequestNextSteps`)
  offers `belloSecondary` buttons: after an approval Open visit (once the visit is on her calendar) and Message <name>
  (3.6 about the visit); after a decline Message <name> only (her client's message sheet, or a WhatsApp chat with the
  number of a person who is not her client).
- **2.10 BookingRequest, "Suggest another time"**: a tertiary button under the reason opens `SuggestTimeSheet` (graphical
  date and time picker in the business time zone, primary "Keep this time"); after the server held the time, an info
  notice and the primary send button (`SuggestionSendButton` on `ClientSendButton`, D179): "Open in WhatsApp" opens
  the chat of the number the person typed, with the ready message and the link; "Another way" has SMS and the share
  sheet. It sits where "Keep this time" was in the `FloatingDock` (D170; Offer a time has the same bar, both on the
  brand mist). "Send the link again" on the request uses the same button. Identifiers `bookingRequest.suggestButton`,
  `bookingRequest.suggest.*`.
- **"Cancels often" on 2.9 and 2.10** (`CancelsOftenBadge`): the client list's coral dot and words, under the person's
  details on the waitlist and inside the request's summary card.
- **2.10 BookingRequest, "Not verified"** (verify-fallback): a request the client made with "Confirm on WhatsApp"
  (the e-mail code never arrived) shows a coral `InlineNotice` (safety style) above the reason: title "Not verified",
  message "The client could not receive the code. Check that the WhatsApp message came from <phone> and quotes the
  reference <K7M2P>." (phone and reference isolated left-to-right), then a meta line "If you do not answer, the time
  opens up again on <date, time>." No "new client" notice is guessed when the server gave no reason; a server reason
  (no-show limit, free registrations, her switch) still shows below it. Approve and Decline are unchanged; the badge
  goes with the answer. Rule: `UnverifiedRequestBadge` (`Screens/Inbox/BookingRequest/Support/`). Identifiers
  `bookingRequest.unverified`, `bookingRequest.unverified.releases`.
- **Accessibility (S12)**: `StepProgressBar` speaks through a 44 pt overlay; `BrandLockup` reads as one image; `SettingsRow`
  title and subtitle wrap to every line.
- **4.3 ClientEdit, "Delete data"** (`ClientDeleteDataRow`): a coral `ActionRow`, the last row of the actions card (CV-CL4), a destructive
  confirmation ("Delete the data of Ana?") and an error alert; after it the Clients stack returns to the list.
  Identifiers `clientEdit.deleteDataRow`, `clientEdit.deleteDataConfirmButton`.
- **3.2 Appointment, "Edit"** (the native form on the client's mist, its titles and notes `ink2`, D170; `EditAppointmentView`, D62-7 / WORK-07): a toolbar button while the visit holds its time
  opens a native form sheet: the service (a picker of active services; a visit her booking page holds shows its service
  read-only with a footer: "The client booked this service through your link" for a link visit, "This visit is already
  on your booking page" for one she booked herself), its length, a warning when a longer service runs into another visit
  (Save stays off), Date and time in place (D338: Reschedule is this sheet, scrolled there), and her note for this
  visit. Save in the toolbar. Identifiers `appointment.editButton`, `appointmentEdit.*`, the time part `reschedule.*`.
- **4.3 Merge, "Choose what to keep"** (`ClientMergeConflictsView`, CLI-03): pushed in the merge sheet only when both
  profiles have a different name, phone, e-mail or birthday; one native inline picker per field (the kept profile's
  value chosen at first), a destructive "Merge profiles" button and a "cannot be undone" footer. Without a conflict the
  plain confirmation stays. Identifiers `clientMerge.conflicts`, `clientMerge.conflict.<field>.kept|merged`,
  `clientMerge.conflicts.mergeButton`.
- **7.7 Privacy, "Booking form key"**: a neutral `SettingsRow` at the end of "Where your data lives" with the key id the
  booking form shows in its footer (`privacy.inboxKeyRow`), hidden while the vault is locked.
- **Booking page error "key mismatch"**: `PublishFailureNotice` with Try again, when the page serves a form key that is
  not this iPhone's (`PublishFailure.keyMismatch`).
- **Recovery words while the screen is recorded or shared**: the words grid is replaced by a footnote ("Hidden while
  your screen is recorded or shared.") through the generic `hiddenWhileCaptured()` modifier (`SceneCaptureObserver`
  reads `UITraitCollection.sceneCaptureState`; SwiftUI has no environment value for it). The app-switcher snapshot was
  already covered by `PrivacyCover`.

### Client web app (S9, `web/`)

The web pages use the same tokens (generated into CSS variables by `web/scripts/gen-tokens.ts`); the screen inventory
of Bk-1 to Bk-11 and Cl-1 to Cl-9 and the per-screen gaps are in `docs/agent-notes/s9-web.md`. Changes from the
prototype that are not owner decisions (D45 to D52, D55 are listed there):
- **Waiting-list offer link** (`/{slug}/time?offer=<key>`): no screen of its own in the prototype. It opens on Bk-5
  with the kept service and time already chosen; while it loads, the page skeleton; an offer that ended (or a key
  that never existed, which looks the same) is a full-page state "This offer has ended." with "See free times".
- **Notices by level (D125, NOTICE-1)**: `StatusLine` (level 1: icon in em + `--ink-2` text, no box; tones neutral,
  success, warning) for confirmations and explanations; `Notice` (level 3: a compact amber or coral card, the title at
  the body's size) only for what blocks or is risky, and `ErrorNotice` (level 3, optional title). One notice per place
  (`pickNotice`, `src/lib/noticeLevels.ts`): Bk-1 under her name (paused, then paused for this client, then the
  approval line), Bk-9 under the title (changed, then the asked move, then the declined one), Bk-4's foot, Bk-11 and
  Cl-4 (the "your answers are still here" hint is the error card's title). No level 2 on the site. Table:
  `docs/plans/notice-levels.md`.
- **Bk-1**: when she confirms new clients herself, a status line says so up front ("New here? … confirms your first
  booking personally"); never a word about money or limits (D42).
- **Bk-8**: the "Complete your health form" card shows only when the booking's `intakeRequired` says so (first visit,
  or no form in 12 months); until the booking is read back it is not shown.
- **Cl-7**: the row is "Health form" (no "and consent", D55); the portfolio-photos row is a line to read, never a
  status (no server field for a client's choice, and the app enforces none, D143m): it says to tell the professional.
  No line of the page says that only the professional sees the photos.
- **New look (part 4 of `docs/plans/new-look-everywhere.md`, D159, D160, D163, D164)**:
  - Options are a list with a check (`OptionList`, `Option`): one card, a hairline between rows that starts at the words, the
    check at the end edge in `--rose-text` and bold words only when chosen, no empty mark. Native radios and checkboxes; inside a
    question's own card the list draws no second card. Choosing the chosen answer of a question again takes it back.
    Yes or no, guests and where stay segmented (D108); running late stays chips (an action, not an answer).
  - Initials sit on the app's eight gradient pairs, chosen by the page's address with the app's hash (`avatarPair`), with the
    rim and shade of `AvatarPalette`; a photo fills the circle as before.
  - Lists have the app's room (`PersonRowMetrics`); the separator starts after a picture or an icon.
  - The mist (`Mist`, `Screen mist`): the app's four clouds behind Bk-1, the first page of a form link and the pages that end
    something (Bk-8, Bk-10, sent form, check-in, cancelled, moved, booked again), never while she chooses or types. CSS only:
    it drifts by transform and rests after 60 s; still with Reduce Motion, halved with more contrast, none in forced colours
    or print, mirrored in Arabic. On it links, the focus ring and the brand mark's "b" turn deeper (`--rose-deep-text`,
    `--rose-text`). `check-contrast.ts` measures every mix of the clouds: lowest text 4.5:1 or more, parts 3:1 or more.
  - No area colors: a client sees one area only (D158).
- **Motion**: colour fades of chips, buttons and options run only under `prefers-reduced-motion: no-preference`.
- **Bk-6, the code does not come** (verify-fallback): under the lead line a tertiary "Change email" opens an inline
  e-mail field with "Send the code to this email" (primary, inline) and "Cancel" (tertiary); the code field hides while
  it is open. After the first 30 s wait (or after a resend) a quiet link-button "I didn't get the code" appears under
  the resend row and opens a `Sheet` "No code yet?": the spam-folder sentence with the address, the resend control,
  a secondary "Change email", and, only when the professional has a public WhatsApp number, a `well` section "Still
  nothing?" with one primary "Confirm with <Name> on WhatsApp" (busy while it sends; errors as `ErrorNotice`).
  Identifiers `change-email`, `new-email`, `save-email`, `cancel-email`, `no-code`, `no-code-sheet`, `help-spam`,
  `help-resend`, `help-timer`, `help-change-email`, `help-whatsapp`, `confirm-whatsapp`.
- **Bk-10, unverified version**: amber seal, title "Now message <Name> on WhatsApp", the line "Your request is saved,
  but nothing is booked yet…", a card "Your reference" with the code in the `moment` style (left-to-right in every
  language) and the service and time under it, a quiet notice with the release time, and the bottom bar's primary
  link "Send the message on WhatsApp" (`wa.me` with the prefilled message). WhatsApp opens on the client's tap only:
  an automatic jump after the network call is blocked by in-app browsers and would lose the page. Identifiers
  `reference-card`, `reference`, `request-expires`, `send-whatsapp`.
- **Bk-10, verified request** (WEB-08): under "Request sent." a `well` section with one line ("Your request already has
  a personal link…"), the `PersonalLink` block (shown in full, Copy link) and a secondary "View your request" that
  opens `/m/<token>`. Identifiers `request-link`, `personal-link`, `view-request`.
- **Bk-5 for a returning client**: with a trusted device for the same address the "Send verification code" button
  goes straight to Bk-7 (no visual change); when the server wants the code after all, Bk-6 opens as usual.
- **Bk-9, "Forget this device"**: only when this browser keeps a trusted-device token for the page, a centred meta
  line ("This browser remembers your email…") with a link-button under "My data"; after the tap a quiet notice
  "Done. Next time this browser will ask for a code." Identifiers `forget-device`, `device-forgotten`.
- **Client pages, wave 4 (w4-web, 2026-11-26, `docs/agent-notes/w4-web.md`)**: the Expired page of a known link offers
  "Go to the booking page" and honest text instead of a dead end (WEB-05). Bk-9 has "Book your next visit" with Book again after a
  completed or missed visit too (WEB-06), "Will you be there?" is the question and two buttons, with contact pairs only
  for a contact the booking lacks (WEB-12), a reload notice "This appointment changed while the page was open." when an
  action meets a changed booking (WEB-18), and running-late chips that wait while a report is on its way. Cl-9 and
  Cl-3 pick a day on the free-days month calendar over the whole window (WEB-10); Cl-3 "No free times" carries the
  message button. A dimmed Continue explains on tap (WEB-17). Bk-8 / Bk-10 survive a reload (WEB-16); Cl-7 keeps
  "Request sent" on reload (WEB-19). Bk-11 rows of a waiting request carry "Waiting for approval", and "Nothing found"
  has a Book button. Bk-1 with no service shows a calm well line and no Book button. Bk-10 at the no-show limit says
  "{name} confirms this booking personally" (JOURNEY-06), and its "Why" text names missed appointments only when they
  are the cause (JOURNEY-20). On the iPhone, the 3.7 count card says "This visit is not on your booking page, so the
  page does not count it." for a visit the page does not know (JOURNEY-10).
- **Accessibility beyond AA (w5-axw, 2026-11-26, `docs/agent-notes/w5-axw.md`)**: one help slot at the end of main
  (`help-slot`) holds the Questions row, a secondary "Message {name}" and the calm no-number line on every page (3.2.6);
  messaging stays in the bar only when it is the page's primary action. Bk-4 has a foot-note under the times saying the
  time is kept for a few minutes and nothing typed is lost (`hold-note`, no countdown). Forced colours: chosen chips,
  slots, days, options and segments use Highlight / HighlightText, disabled ones GrayText, every choice keeps a border;
  the brand mark is one `CanvasText` silhouette (D119). Reduce Transparency: the sheet backdrop is a solid scrim with no blur. The page
  scrolls a focused field clear of the sticky bar, and the focus ring is 3:1 on every surface (hero ink on the hero).
  E-mails: light and dark schemes from the web tokens, 14 px minimum, buttons instead of bare addresses ("Change or
  cancel", "Choose a time").
- **One pattern with the app (WEB-1, D109, 2026-11-28, `docs/agent-notes/w5-web.md`)**: buttons on the D107 levels
  (see Buttons): one primary per screen or sheet, Cancel appointment and Ask to delete are the destructive first step,
  "Send request" to delete is the red confirmation, the small text actions (Show all times, I didn't get the code, Open
  in Maps, Forget this device, legal links) are `link` buttons of 44 px or more. Choices on the PICK-1 rules (D108):
  Bk-2 guests is a segmented control (wraps to a second row in long languages at 320 px), Bk-2 gets "Search services"
  (`service-search`, accent- and case-insensitive, locale-aware) from 8 services with a "No service matches" status
  line (`service-no-match`); the Cl-6 reason is a native select (`reason`, optional, "Prefer not to say" first).
  Fields show focus on their own border (`--focus`, 2 px), no outer ring. **Bk-1 photo:** her avatar photo, when she
  publishes it (Booking page settings "Show my photo on my booking page"), fills the hero circle (`.avatar-lg img`);
  without one the circle keeps her initials. `test/e2e/photo.spec.ts` and `test/e2e/patterns.spec.ts` drive these and
  save screenshots (pt-BR, German, Arabic, light and dark, 320 px).
- **Header and brand mark (WEB-2, D119, 2026-11-29)**: Bk-1's hero is the avatar, then her business name as the
  `h1` with her name under it (`hero-subtitle`, `lead`), or her name alone when she has no business name; the tab title
  follows the same order (`app/booking/identity.ts`). A name's longest word stays whole: the title and the line under it
  step down to 72 % at most (`useFitTitle`, `--fit-scale`), past that the word breaks in the column; no automatic
  hyphenation. The footer brand line's mark is the app icon's "b" with its relief and no tile, traced inline SVG
  (`BrandMark`, 18 px): the "b" in `--action`, the relief in `--sage`, `CanvasText` in forced colours; the
  favicon is the same mark (`public/favicon.svg`, dark-tab tokens in a `prefers-color-scheme` block). Shots: `bk1-*` and
  `footer-*` (en, pt-BR, de, ar; 390 px and desktop; light and dark) from WEB-2.
- **Busy from the tap (WEB-2, D120, 2026-11-29)**: every action that waits on the server uses the shared `Button`
  `busy` from the tap until the next step or an error shows: same words, the spinner, `aria-busy`, taps ignored, and after
  1 s a hidden `role="status"` line "Loading…" (`<testId>-waiting`). Bk-5 "Send verification code" and Bk-11 "Send
  code" wait for the code to go out, then the code step opens with the answer. A running-late chip shows the same
  spinner (14 px) and keeps focus; the waitlist and data-request sheets stay open while they send; slots are fixed
  while their request is on its way. e2e `busy.spec.ts` holds each request and checks the state.
- **Home visits (HOME-1, D116, 2026-11-28)**: Bk-1 has a `meta` line under the name lines (`hero-place`): a 16 px
  `pin` and her city on a studio page, a 16 px `house` (new in `Icon.tsx`, same stroke) and "Home visits · <area>" or
  "<city> · Home visits too"; her words sit in `<bdi>` (`Words`). Bk-2 of a both page has, under the services, a
  `section` heading "Where?" over the shared `Segmented` ("At the studio" preselected / "At your home") and "At your home"
  opens the address fields under it (D236, `HomeAddressFields`, the `home` i18n part loaded on demand, a skeleton until
  then): street, apartment, neighbourhood, city, postal code (only where her country uses one) and directions, ordered
  and checked by her business country (`homeAddress.ts`), errors under each field and the first wrong one focused on
  Continue; a quiet `address-outside` note when the city is not in her area (never blocks), the sealed line, and
  "Remember on this device" (off). A home-visits-only page shows the same fields under "At your home". `Segmented` is now a `radiogroup` (fieldset of native radios: one Tab stop,
  arrows mirrored in Arabic, 44 px segments that wrap rather than cut a word, the focus ring of every choice); with
  `labelledBy` / `describedBy` a visible heading names it and the note describes it, read once. Bk-8, Bk-10 and Bk-9
  of a home visit show `HomeVisitCard` (`PlaceCard.tsx`) where the address card would be: the `house` icon,
  "Where", "At your home"; on Bk-8 and Bk-10 `HomeAddressSend` under it sends the address sealed once and shows its
  lines (sending, sent, "not sent" with Try again). Cl-9 of a home visit has "Change address". Bk-8 also says
  "If {name} needs your signature, you'll get a link or sign on the day." (`sign-later`, D235). Identifiers
  `hero-place`, `where-choice`, `where-studio`, `where-home`, `where-note`, `home-visit`, `home-visit-where`,
  `address-fields`, `address-<field>`, `address-outside`, `address-remember`, `address-sent`, `address-retry`,
  `change-address`, `sign-later`. `test/e2e/home-visits.spec.ts` saves screenshots (pt-BR, en, de, light and
  dark, 320, 390 and 1440 px; Arabic).
- **Forms by link, phase P5 (D223, D224, 2026-12-09; canvas formularios-fluxos-2026-12, W artboards)**:
  - Cl-10 first page = first question: the top bar has her header and, at the end, `LanguageSelect` (a native `select`
    with a 16 px globe, the languages by their own names, hidden with fewer than two); under it the intro block
    (`cl10-intro`: her form's title as a `section`, details, `cl10-length` "about N minutes · N parts|questions", the visit
    line, the sealed status line), then the part eyebrow (`cl10-part`, "Part 1 of 2 · Her heading"), the step line and
    the question. Back shows from the second question on. The mist stands behind the first page only.
  - The review (`cl10-review`) only with two parts or more, one `h2.section` per part (`cl10-review-part-N`); with one
    part the authorization, upload list and "Send" sit on the last question.
  - Cl-11 consent: one page (version eyebrow `cl11-version`, title, visit, her words in a card, who signs, the tick, the
    full name), then a row button "Signature" / "Signature and selfie" (`.sign-row`, `sign` icon, chevron) that opens
    `SignatureScreen` (`.sig-screen`: fixed, no scroll; title and Cancel on top; the turn hint `.sig-turn` with a phone
    that turns, only standing up; the 3:1 pad sized by container queries; Clear and Done (44 px) beside it, in a side
    column lying down). After Done: rows with a small picture of the signature (`SignatureThumb`) and of the selfie, each
    with "Redo" (`cl11-signed-rows`). "Sign" is dimmed with `.bar-note` "Missing: …" under it (`cl11-missing`).
  - Selfie step: its own screen with the camera; when the camera does not start, `CameraHelp` (`cl11-camera-help`): a
    title, the numbered steps of the detected browser (`.camera-steps`) or the generic line, "Try again" (secondary) and
    "Use the camera app" (opens `<input capture="user">`, with a meta note). A computer keeps the QR to the phone.
  - Her own form's signature step: her words in a well, the full name, then the same row and screen (`cl10-signature-row`,
    `cl10-signature-redo`); "Send" / "Continue" dimmed with `cl10-missing` until signed.
  - States: `form-offline` (warning `Notice` at the top while offline, answers kept in memory), a signed consent link says
    "already signed" (`cl11.answered.*`). Identifiers above; e2e `form-requests.spec.ts`, `form-link.spec.ts` (axe en, ar,
    dark, Increase Contrast over every state, the signature screen included), `form-leave.spec.ts`.

### Smart slots (D56)

- **6.2 ServiceEdit, "Time around the visit"** (`ServiceTimingSection`, "Extra time"; drawn only once the service has
  some or she adds it from "Add to service", D262 E11): native menu rows (`MenuRow` with its own title, title and
  value on one line whenever both fit, as Consent and Recommended follow-up; FD-76)
  "Prep before" and "Clean-up after" (None, 5 to 60 min; `serviceEditor.prepMenu`, `serviceEditor.cleanupMenu`), a
  "Processing time" switch with its hint ("You're free while it works…", `serviceEditor.processingToggle`) and, only
  while it is on, "Processing lasts" and "Starts after" (`serviceEditor.processingMenu`,
  `serviceEditor.processingStartMenu`; "Right away" for 0). The menus offer only processing that fits the visit, and
  shortening the visit moves processing earlier, then shortens it, then turns it off (`ServiceRules.fittingProcessing`),
  so the form can never hold a shape the server rejects. Footnote: clients never see this time in the length or price.
- **Business settings flow pass (flow-settings, 2026-11-25)**: every readiness row of the booking page opens the screen
  that fixes it ("Offered services" → Services, new "Your hours" → Availability, with "Suggested hours…" while the
  starter week is untouched; `bookingSettings.requirements.{servicesRow,hoursRow}`); with no active service the link
  card's main button stays Go online whatever is missing (D261, below);
  once live, "View my page" (`bookingSettings.viewPageButton`, `shareLink.viewPageButton`) opens her page in the
  system's in-app browser (`SafariView`, full-screen cover). A "How clients reach you" section holds "WhatsApp for
  clients" (edited in place on Booking page since D288; the screen is gone, `ClientWhatsAppViewModel` drives the row:
  `clientWhatsApp.{numberField,saveButton,hideButton,hiddenNotice}`), prefilled with her sign-in phone and published with the page (D62-1); Account calls its phone fact
  "Sign-in phone". Notification settings show only switches that act: New bookings and Cancellations
  (`notificationSettings.{newBookingsSwitch,cancellationsSwitch}`) are read by the server's pushes (SET-02,
  `setNotificationPrefs`), with one line under them on what always comes (`notificationSettings.fromPageNote`:
  requests, changes, anything about today's visits); inside quiet hours the server's alerts arrive silently, a client
  running late and today's visits still ring; Client check-ins and Follow-ups due raise local alerts. AI settings hide Voice notes, Organize with the assistant and Delete recordings (D62-11).
- **Settings and setup, wave 3 (w3-settings, 2026-11-25)**: Account hides "Sign-in phone" for an Apple account with
  no phone. Setup's About you asks "WhatsApp for clients" (optional, `onboarding.about.whatsAppField`, prefilled with
  a phone sign-in). Back on About you asks "Use another Apple ID?" / "Use another phone number?" (`onboarding.leaveConfirmButton`)
  before it signs her out; Ready has a Back (no place in the progress bar) and its booking-link card
  (`onboarding.ready.linkCard`) says going online in More, Booking page is next, plus WhatsApp for clients when
  none. Share your link: saving a new address for a published page asks first (365-day redirect). The two policy
  screens go back to each other instead of stacking. Swiping a day off asks first. More's clients section has
  "Import contacts" (`more.importRow`). Language and region has a
  "Time zone" section (the shared `TimeZoneChoiceRow`, `languageRegion.timeZoneMenu`; D215: only her business
  country's zones, never the iPhone's; the setup's "Where do you see clients?" step shows the same row under the
  country, `onboarding.workplace.timeZoneMenu`; each zone by its CLDR name in her language,
  first letter capitalized, with its CLDR city in her language after " · " only when another offered zone has the
  same name, and the catalog's own name for London, Dublin, Istanbul and Rio Branco, `TimeZoneLabel`, SEG-1) and,
  with unsaved changes, Cancel with a
  discard dialog in place of Back. With a plan, the delete-account sheet says Apple bills Bello Hub Pro once, in
  the action line that ends in Manage subscription (`deleteAccount.manageSubscriptionButton`), with what to do about it
  as a status line under it (`deleteAccount.subscriptionNotice`). When
  confirmed online visits are still to come, the offer step says how many will be cancelled and that each client
  gets an e-mail (ENTRY-04, a warning notice `deleteAccount.upcomingNotice`, count from `previewAccountDeletion`;
  nothing when there are none or the server cannot say). The confirmation step says, under its message, that every
  device signed in to the account is erased too (L3, `deleteAccount.otherDevices`, body text); with the server's count
  of two or more, "That includes the {n} devices signed in to this account." instead (D217, `deleteAccount.deviceCount`).
- **Account deleted on another device (D217, L3)**: when this device finds its account deleted elsewhere (the Auth user is gone),
  the gate shows `DeletedElsewhereView` before anything else: the shared `EmptyState` (trash icon, title, one line),
  centered on the plain background, and one primary "Got it" that erases this iPhone's copy and goes to Welcome.
- **Business settings, wave 4 (w4-settings, 2026-11-26)**: Availability asks before a change leaves booked
  appointments outside her hours (closing a weekday, shortening a day, a day off): `ClosingHoursReviewSheet` (inline
  title "Already booked", `availability.review.{visit.<id>,move.<id>,saveButton,cancelButton,empty}`) lists
  them with client, day, time and service, each with a tertiary Reschedule; "Save my new hours" keeps the rest
  booked, Cancel keeps her hours. The six catalog editors (service, add-on, product, credential, quick reply, record
  field) cannot be swiped away with changes and ask "Discard your changes?" on Cancel (`discardChangesDialog`,
  `<editor>.discardButton`); deleting a service starts with how many upcoming appointments use it. Record fields: the
  rows follow D363's swipe (trailing Edit opens the field's sheet, where Options live: `FieldAnswersSheet`, swipe to
  delete, Edit to reorder, "Restore your profession's options"); the empty state has Try
  again. Add-ons and Credentials show an info notice past 30 and 20 (`addOns.limitNotice`, `credentials.limitNotice`).
  Help answers end with a link to their screen (`help.link.<topic>`). Without a plan, More's plan
  row reads "x of 10 free registrations used" from the first registration ("No plan yet" while none is used) and the
  Plan hero's status line says what is left (`plan.status`, D178; a read 0 is known, not
  "nothing yet": `RegistrationUsage.isKnown`); a plan bought in the paywall closes it after the welcome. A
  message or a quick-reply preview without a page online carries no link and says so (`messageClient.linkNote.none`,
  `quickReplyEditor.noLinkNote`).
- **Booking settings, "Booking rules"** (since routine item 10 both under "More options", see below): a "Start times" menu row (`bookingSettings.slotStepPicker`:
  Every 10, 15, 20, 30, 60 min, "Match the service" last) and a "Keep my day compact" switch with its hint
  (`bookingSettings.compactToggle`, on by default). Same `MenuPickerRow` and `ToggleRow` as the rows around them.
- **New appointment and Reschedule** (`SchedulingTimeSection`): the chips are the suggested times (her slot interval,
  the extra and processing time of each visit, the compact day); a "Show all times" text button
  (`<prefix>.showAllTimesButton`, `.belloLink`, 44 pt tall, VoiceOver hint) reveals the other free times in place and
  closes again on another day. "Another time" (any minute, with warnings) is unchanged. When the day picked with the
  date picker has no free time left ("No free times this day", late in the evening or a full day), a "Next day" text
  button (`<prefix>.nextDayButton`, same link style, 44 pt tall) moves to the next day (w5-qa4).
- **New appointment confirmation** (`BookingConfirmationView`): upon saving an appointment booked by the professional,
  the sheet transitions to a confirmation screen showing `SuccessSeal`, full appointment details (client name, service,
  date, start/end time, duration, add-ons, guests, workplace address), a preview of the ready-to-send confirmation
  message in a `MessageBubble`, and quick-action buttons to open the message directly in WhatsApp or Messages (iMessage / SMS), plus a
  system share sheet option.
- **Web, the action bar on the pages with times** (Bk-4, Cl-3, Cl-9): at the end of the page until a time is chosen,
  then stuck to the screen; no row of times is left half under it.
- **Web Bk-4, Cl-3 rebook and Cl-9 reschedule** (`SlotChoices`): the same "Show all times" link
  (`data-testid="show-all-times"`, `link-button` style, 44 px tall) under the time list; a time already picked from
  the hidden ones keeps the list open.
- **Web Bk-4 calendar while free times load** (w3-webcal, 2026-11-25): loading never looks like "no free time". Days
  from today on keep full color at regular weight, are not tappable yet and carry no "unavailable" label; past days
  stay dim; the grid is `aria-busy` and a `role=status` line under it says "Looking for free times…"
  (`cal.loading`); the days pulse gently only without Reduce Motion. The service step fetches the month's free times
  when she picks a service (in-memory, 60 s, used once), so the calendar usually opens lit.
- No new tokens.

### Routine simplification, items 9 to 11 (2026-10-11, `routine-b`)

- **4.6 Import, choose step**: "Before you import" (`ImportPlanSummary`) is the first section of the list, under the
  "Choose clients" header with its controls and above the people, at every text size: label/value rows in a `ListCard` ("New registrations", "Already in your list
  (skipped)", "Free registrations left: 3 of 10", and, when part of the group waits, "Registered now" and "Waiting
  for a plan"), then one `InlineNotice` sentence: `.info` when everyone new fits or she has a plan, `.warning` when
  part or all waits ("The rest are not saved and nothing is charged…") or nobody is new. Label/value rows avoid
  plural agreement in fourteen languages; at accessibility sizes the value goes under its label; each row is one
  VoiceOver element (label + value). Rows already in her
  list say so under the name (`footnoteStrong`, `ink2`) and start unticked. Header: a native `Menu` "Try a small
  group" ("First 3 / 5 / 10 new", plus the free count when smaller) beside Select all. The amber partial-import box
  of S4 and its accessibility-size footer are gone; the bottom bar is the count and the button. Identifiers
  `importClients.plan.{new,duplicates,freeLeft,now,waiting,outcome}`, `importClients.trialMenu`,
  `importClients.trial.<n>`. (2026-12-07: the "Duplicates couldn't be checked yet" line and its `unchecked` id are
  gone: Import reads her list again before saving and, when it still cannot, stops with the reason in the bottom
  bar's `importClients.problem` notice instead. The notices name the real cause: `listUnreadable` (this iPhone's
  key does not open her list; reopening the app brings the Locked screen's key options), `storageFull` (only a real
  out-of-space error), `saveFailed` (try again), `unavailable` (the store is not open).)
- **4.6 Import, result**: under "n more need a plan" a line says they were not saved and nothing was charged; after
  the paywall closes with a plan, the "See plans" button becomes "Import the rest (n)"
  (`importClients.result.importRestButton`, `.belloSecondary`).
- **6.7 Booking page, "Booking rules"** is progressive: a "Suggested for: Hair stylist" card (`belloCard`, three
  value lines, "Use these" `.belloSecondary`, `bookingSettings.suggestion.useButton`) only while her values differ
  from her profession's; then the basics card (hours, time between clients, minimum notice, booking window,
  cancellations, no-show); then a native `DisclosureGroup` "More options" (`bookingSettings.moreOptions`, rose
  chevron) with "Start times" and "Keep my day compact", open by itself only when one is not at its default. Each
  menu row has a footnote example from the routine (`MenuPickerRow.hint`, `footnote`, `ink2`).
- **6.7 "What clients see"** (`SlotPreviewSection`, after the rules): a card with an optional native service menu
  (`bookingSettings.preview.servicePicker`, only with two or more services), a caption (day, service, "Already
  booked in this sample: Haircut at 10:00"), "Shown first" time chips (`selectionInk` on `selectionFill`, the
  selected-chip pair; not buttons; one VoiceOver element reading the list), "Also bookable, one tap away: …" in
  `ink2`, and a footnote that notice and window are not applied. Empty: "No free times…"; no hours: "Add your
  working hours…". Recomputed on the phone at each change.
- **6.2 Service editor**: "Extra time" is drawn only when the service has prep, clean-up or processing, or she added it
  from "Add to service" (`serviceEditor.addToMenu`); its Remove (`serviceEditor.timing.remove`) clears it (D262 E11).
- **5.8 Camera, framing reference**: see "5.8 Camera" below (D143). Evaluation of the framing reference:
  `docs/agent-notes/photo-framing.md`.
- No new tokens and no new text/background pairs (every pair above is an existing measured one).

### Navigation titles and long text (S11, localization)

- **Large title = main tab; small centered title = inner screen or sheet (owner, 2026-12-03, D153).** Calendar, Clients,
  Alerts and More have the large title at the leading edge, on the row of the bar's buttons (`inlineLarge`), so it costs
  no height; Home has none (its greeting is the title). It must fit in all fourteen localizations on the smallest
  supported iPhone (34 pt bold within 343 pt, less the two buttons on Clients, and Today, the menu and + on
  Calendar). `check-ui-patterns.py` keeps the rules: the search only through `belloSearch`, no bar or scroll edge set by
  hand, a `SheetHeader` only inside `pinnedHeader`, `inlineLarge` only on the tabs. Settings-like pushed screens (Booking
  page, Cancellations and changes, No-show
  protection, Credentials, Privacy and security, Recovery key, Export all, Help), the request screens (2.10, 2.11) and
  long sheet titles use **inline** titles, as iOS Settings does. The prototype shows large titles; the German, French,
  Italian and Portuguese titles of these screens did not fit ("Pedido de agendamen…"). `NavigationTitleFitTests`
  measures every title and `check-strings.sh` keeps its lists in step with the screens.
- Shorter titles where the old one was a sentence: "Contraindications" for the picker (was "Not suitable if the client
  has"), shorter no-show and pause titles in es, fr, it.
- **Counts** read "Not back in 2+ months: 3 clients", "Ready for a follow-up: 2 clients": the counted noun follows the
  language's plural rules (`ClientTerm.countText`, Arabic six forms, German "Personen"), so the sentence needs no
  agreement.
- **No word breaks in the middle**, in any language or text size: pairs of buttons use `FittingRow` and card grids
  `FittingGrid`, which stack when a label does not fit whole; wrapping between words is fine. The old rule (stack
  only at accessibility sizes) cut "New appointment" on Home at a large size.
- **Chips** keep a one-line label on one line (`FlowLayout` places them at their natural size; "12 hr" wrapped before).
- **5.8 Camera** (D143, replaces D140a): dark in both appearances, portrait, `Screens/Treatment/Steps/Camera`.
  - **Picture:** 3:4, the full width of every iPhone, right under the bar; it never shrinks, whatever the text size
    (`CameraLayoutRules`, tested per iPhone). Over it: thin thirds lines (`FramingGuides`), the level line (132 x 2 pt
    with a dark edge; `label` while it leans, `yellow` when straight, gone past 20 degrees, `LevelRules`), one notice on
    the top corner and the controls along the bottom. Nothing covers its middle.
  - **Bar:** Close, the kind as a native menu in the title's place (Before, After, Progress; the app chooses,
    `PhotoKindRules`; a capsule that grows to AX1), the flash (`GlassIconButton`: slashed bolt off, light disc
    and "selected" on).
  - **Along the bottom of the picture:** the previous photo on or off (`GlassIconButton`), its strength while it is on
    (`OverlaySlider`, 15 to 60 %, starts at 35 %), and 2x on the iPhones with a sharp 2x. A tip says once how to line up
    (TipKit, `AlignmentTip`).
  - **Notice** (`CameraNotices`, one at a time): a failed shot, too little light (only while it lasts, `LowLightRules`),
    "Light and zoom set like the before photo", or "Previous photo: Nov 2".
  - **Under it:** the privacy line when there is room (not on the SE nor at accessibility sizes, where the review shows
    it), then the last photo of this visit, the shutter (`ShutterButton`, 80 pt) and Gallery. The volume buttons take the
    photo too. The shot waits for a steady hand, 0.8 s at most (`SteadyRules`).
  - **After like its Before:** an After is taken with the exposure, white balance, zoom and flash of the visit's Before
    (`CaptureMatchRules`); they are sealed in the vault with the photo (docs/05-DATA-MODEL.md).
  - **Review:** the picture (it gives way, down to half, so the choices stay in view), "Before photo" with Change (`MenuRow`), who can see it (every choice, always, D143m), Retake and Save pinned under them.
  - **Text size:** the icon controls keep their size and show their name large on a long press; the words grow.
  - **VoiceOver:** kind, picture, previous photo, intensity, 2x, shutter, last photo, Gallery; straight or tilted, and low
    light starting or ending, are said once when they change.
  - **Colors** (`CameraPalette`, measured on a white picture in `CameraPaletteContrastTests`): `surround` black, `label`
    #F5F5F4, `note` #ABABA8 (#D2D2CF with Increase Contrast), `control` #1C1C1C 74 % (92 %), `controlOn` #F5F5F4 with
    `onControlOn` #141414, `warning` #302400 84 % (95 %) with `yellow` #FFD60A words, solid black with Reduce
    Transparency. The wash is drawn over the glass, so the worst point does not depend on what the glass makes of it.
- **Home, booking link:** its accessibility label is the card title plus the address.
- The client terms in the plural are tab titles, so they are short: generic plurals in pt, es, it, fr ("convidados",
  "alunos"), "Kundschaft", "Patienten" and "Schüler" in German. Profession names are the exception (D180): they name
  the person, with both forms where the language genders the title, feminine first ("Cabeleireira(o)", "Maquiadora(o)").

### Release hardening (S12)
- **4.3 ClientEdit, "Export data"**: the first `ActionRow` (share icon) of the actions card, opening 4.10
  ExportRecord as a sheet; the two answers to a data-subject request are the card's ends, export first (CV-CL4). Help ("A client asked
  me to delete her data") and Privacy ("From her profile, under Edit") now describe this screen.
- **7.6 Apple Calendar write-through**: switched on with full access, the app keeps a calendar named "Bello Hub" in her
  default calendar account, one event per visit (booked, confirmed, completed; cancelled and no-shows leave), from
  yesterday to 90 days ahead, no alarm, no notes. Titles are "Ana Costa · Glow Facial" only when Privacy lets names
  reach the lock screen; otherwise "Bello Hub appointment". Switching off or signing out removes the calendar.
- **1.1 Welcome**: "Continue with phone" shows only when the build can send a code (`supportsPhoneSignIn`); the v1
  Firebase provider cannot, so Release shows Sign in with Apple alone.

### Routine simplification A (2026-10-11, `docs/agent-notes/routine-a.md`)
- **App language (item 1).** 7.2 Language and region opens with "App language": a native menu with "Same as iPhone"
  and the fourteen localizations in their own names, applied at once (no Save) with a footnote that texts iOS draws
  (permission requests) follow at the next launch. The old picker is the language of her messages and page. The
  interface locale is injected at the root (every stage, sheet, alert, menu, the lock screen and the privacy cover);
  the tab view is rebuilt on a change so navigation titles and tab names follow, and `MainNavigation` keeps the selected
  tab and the More stack (also across a lock). What she wrote is never translated.
- **Lock screen logo (item 2).** `BrandMark` is the official icon (see Components).
- **Setup (item 3).** Three counted steps and Ready: About you, Profession, **Your services** (1.4:
  six to twelve suggestions per profession, grouped by ready-made category since WP4 (see "Services by category,
  onboarding"), the usual ones of her business country, as `ServiceChoiceRow`s (`InlineChoiceRow`, D274); some start chosen, a tap
  chooses, the pencil edits name, time and category; "Add your own". At least one is needed. Another country changes only
  the suggestions nobody touched, says so once, and never changes a saved service). Terminology, Tags, Record
  and Permissions (1.6 to 1.9) are no longer steps: the catalog's defaults are stored, the word for clients is a menu
  in 7.2 "Words the app uses", tags and record fields are in More; Ready says so in a quiet `FooterNote`. Progress is
  saved after every change and the setup resumes on the same step after a relaunch.
- **Home (item 4).** Replaced by D162 (see "Home (D162)" above).
- **Follow-up queue (items 5, 6, 12).** 2.7 is now "To reach out" (`FollowUpsView`, large title): a subtitle, booking
  requests kept apart in one labelled row that opens Alerts, one `FilterMenu` in the bar (D162; All, Reminders, After
  visits, Returns, Not back, Birthdays, each with its count), one `FollowUpRow` per client on the mist, under the family
  of her most urgent reason, with every reason (the plain sentence of `FollowUpReasonText`, the message state line once
  she opened the chat, one main action button and a native ⋯ menu beside it, the same in every section (canvas
  inicio-2026-12, IN-14): "I sent it" once a chat was opened, "Book" for returns and not back, "Open appointment" for
  a reminder, "Finish closing" for a visit left with Finish later, and "Later (one week)" and "Dismiss"; a reaction
  note has no menu (`FollowUpAction.hasMenu`)), a collapsible "Set aside" section with "Bring
  back", and a footer that says where the suggestions come from. 2.8 Win back is the queue on "Not back". Message
  states: "Ready to send", "Conversation opened … Opening WhatsApp does not confirm the message was sent.", "Marked
  as sent by you, …". Alerts (2.4) keeps requests, mailbox and the visit that starts soon, and replaces the reminders
  list and the follow-up, win-back and birthday cards with one "To reach out" card.
- **Visit detail reminder line (item 6).** 3.2's amber line says "Conversation opened …" or "Marked as sent by you, …"
  and "No answer from the client yet.", with "I sent it" while only the chat was opened and "Remind again".
- **Visit closing (item 7). Replaced by D163 (S1): Saved is one page with the line of what is left, with no steps to
  walk. Kept here as history.** After Save the treatment flow shows a `StepProgressBar` "Step n of 4" (`ClosingProgress`)
  on Saved (1), Photos (2), the new **Aftercare** step (3: the record's aftercare text in a `BelloNoteField` while the
  record can be edited, read-only with an info notice and the way to the history once locked, and "Send the aftercare
  message" through the visit's message sheet with a note that the message never carries the record's words) and Next
  visit (4: "Save suggestion" only while the record can be edited). Saved's bottom bar is "Continue" with a line saying
  the next steps are optional; its toolbar button is "Finish later" while a step is open ("Done" once all are settled).
  Every step has Skip or Continue; a visit left with Finish later is listed in the queue ("Continue" resumes it on the
  first open step, "Mark as done" in its menu).
- **Manual record (item 8, non-AI part). Replaced by D163: the form is the line, and "Repeat" replaces the chip. Kept
  here as history.** The form shows the observations, the record's own fields (technique,
  products, result, aftercare) and the first two of her own fields; the rest are in a native `DisclosureGroup` "More
  fields" with the count, unless already answered. A chip "Same as last visit, <date>" fills only empty fields from the
  client's last record of the same service. The voice and AI presentation (Register screen, AI settings) is unchanged:
  deferred by the owner.

### Time-zone notice (2026-10-11, `docs/agent-notes/tz-mismatch-notice.md`)
- **When.** The iPhone's zone shows another hour than the business zone *right now* (`TimeZoneMismatch`: offsets at
  `now`, not identifiers, so Rome and Paris, or São Paulo and Buenos Aires, say nothing). Never during setup (no
  profile yet), never once she kept that pair of zones, and in UI tests only with `-uiTimeZoneNotice`.
- **Home.** Under the greeting, before the day: a `belloCard()` with a decorative globe (`ink2`), the sentence "Your
  iPhone is on Rome time, but your business uses São Paulo time." (`bodyStrong`, `ink`), then in `meta` / `ink2` the
  difference ("Your iPhone is 5 hr ahead of your business."), "Your calendar and your booking page follow the business
  time zone." and, when the iPhone's zone belongs to another region preset, "Your region and currency do not change
  automatically.". The text is one VoiceOver element naming both zones. Then "Use my iPhone's time zone"
  (`belloSecondary`, full width, a spinner while saving; Home's primary action stays the toolbar button) and two
  `belloTertiary` buttons, "Keep it" and "Language and region" (side by side, stacked when they do not fit: AX sizes).
  A failed save shows `ErrorNotice` inside the card. Every pair is on `surface`, already measured; no new color.
- **Calendar.** A quiet line pinned under the header (it scrolls with the header at AX sizes): globe, "Times are in
  São Paulo time. Your iPhone is on Rome time." in `meta` / `ink2`, a `chevronUpDown`. It is the label of a native
  `Menu`: a section titled with the difference (use the iPhone's zone, keep it) and a section with "Language and
  region", titled with the region note when it applies. 44 pt minimum height.
- **Names.** Zones are named by their city in the interface language (`Formatters.zoneName`: CLDR exemplar city,
  "Roma", "روما"); a zone without a city reads as its offset ("GMT-03:00"). Differences use `Formatters.duration`.
- **Motion.** "Keep it" fades the notice out (`Motion.Duration.fade`, kept under Reduce Motion, none in UI tests).
- **Nothing changes without her tap.** "Use my iPhone's time zone" saves the profile's zone and re-saves her stored
  hours with that zone (same wall-clock hours, same day-off dates); the page republishes by itself if it is online.
  "Language and region" opens 7.2 in the More tab.

### Client messages and location (2026-10-11, `docs/agent-notes/client-messages-location.md`)
- **Links in messages.** Every link a client reads is the full `https://` address on a line of its own, nothing glued
  after it, never inside bidi isolates (`ClientLinkText`, applied by `QuickReplyRenderer`, so replies she wrote
  earlier come out clickable too). The short `bellohub.app/maria` stays only where she reads it herself: the link card,
  the QR caption, the printed table card and the Instagram bio line.
- **3.6 Message <client>.** Under the preview, a quiet line in `meta` / `ink2` with an icon (`check` for her client's
  own link, `link` otherwise) says which link the message carries: "The link lets Ana change or cancel this visit.",
  or her booking link and why (added by hand, no longer ahead, offline: Open tries again, could not be prepared).
  While the server prepares the client's own link the line is a `ProgressView` with "Preparing the link…" and Open
  waits (disabled). Shown only when the selected message has `{link}`. Identifiers `messageClient.linkNote.<manage |
  addedByHand | notActive | offline | failed | preparing>`.
- **Quick replies.** A sixth word chip, `{address}`: her address lines, the "how to find us" note and a Google Maps
  link on lines of their own; without an address the word and its line disappear. The built-in "Confirm appointment"
  and "Reschedule" carry it and end with the link on its own line.
- **Home visit (HOME-1, D116, 2026-11-28).** A visit booked as a home visit carries `HomeVisitChip` (the shared
  `StatusChip`, `StatusPalette.place` with the `home` symbol in place of the dot, "Home visit",
  `appointment.homeVisitChip`) next to its status chip: Home's
  visit rows and next-visit card (status and place chips in one `FlowLayout`), the day list rows (under the service)
  and the visit screen's status row (chips on one wrapping line, the time on its own line under them, for every
  visit and language). The calendar block shows the `home` symbol after the time
  (`calendar.visit.homeVisit`) and VoiceOver reads "…, Home visit". While a home visit is ahead, the message sheet
  preselects "Ask for the address" (`AddressRequestReply`, first on the Quick replies list, not editable, never stored
  as hers) until the client's address arrived. Never in a lock-screen push, widget or toast.
- **Home visit address (D236).** The address the client sent sealed from the page shows on the visit, after its
  notices, in `AppointmentVisitAddressCard` (`belloCard`, `Radius.tile`): "Address" with the `homeVisit` icon, the
  lines in the region's order, her directions in `ink2`, one combined element (`appointment.visitAddress`), and a
  native `Menu` "Open in Maps" (`belloSecondary`, `appointment.visitAddress.openMaps`) with Apple Maps and, when
  installed, Google Maps and Waze (`appointment.visitAddress.map.<app>`).
- **Health form next step (A30, D237, D313).** `HealthFormNotice` (`Screens/Shared/BeforeVisit`): the forms tile
  with the shield, "Health form", "Send the health form so {name} can answer before the visit.", then under them, across
  the card, "Later" (`belloSecondary`) and a filled "Send" (`belloPrimary`, the send icon) sharing the width
  (`FittingRow(fillsWidth: true)`, one under the other only when a label would not fit; CV-TP2, FD-37). Send opens the one Send sheet with the health form ticked
  (`FormSendSheet`, CV-TP2). On a just-saved client's record it is the one notice under the allergy (`CoverNoticeOrder`:
  the form, then what is new, then a new photo; `clientProfile.healthFormNext.*`), and once a new client's request is
  accepted (`bookingRequest.healthFormNext.*`).
- **2.9 Waitlist.** Once the server holds the time for a person, the row shows "Send" (`belloChip`, `waitlist.send.<id>`,
  "Send again" after the chat opened) that opens WhatsApp with the offer and its one-time link; the share-sheet card
  (`ShareFallbackCard`, `waitlist.shareFallback`) when no chat app opens.
- **Share your link** (6.8, MR-B6). "Your link" is a `SettingsRow` (link tile, the address or "Choose your link", chevron;
  `shareLink.addressRow`) that opens `LinkAddressSheet`; what she typed and did not save goes with the sheet, and so does
  a failed address save, which shows only in the sheet (its `failureNotice`, never also on the page behind; FD-67). Then the
  publish notice, the QR card (QR, caption, Share and Copy link side by side in a `FittingRow`, stacked when the words
  do not fit), the table card, and "Where to put it": Instagram bio and WhatsApp greeting as `CopyTextRow`s (tile,
  title, the start of the text in grey, Copy at the end, "Copied" for a moment). No Save inside the page.
- **Where you work** (Booking settings, design addition). A "Where you work" `SettingsSection` with one `SettingsRow`
  (`mapPin` icon) whose subtitle is the saved address on one line and who sees it, or "Not added yet".
  The pushed screen (MR-B9, on the mist, Save in the corner dimmed until a change, Back turning into Cancel; D271)
  stacks: where she sees clients as a checked list (`WorkplaceModeCards`); for her place an "Address" card with one
  `SettingsRow` (search tile, the street in bold, "postal code · city" under it, chevron;
  `workplace.addressSearchButton`) that opens `AddressSearchSheet` (the system search, D115), and "How to get there"
  typed in place (`InlineTextField` plain, the words above it at the accessibility sizes); "Who sees it" as a checked
  list (`InlineChoiceList`, D274) (only clients with a confirmed booking, the default; also on my booking page, with
  the warning that anyone sees it); "What clients see", a `surface` card with the lines (`bodyStrong` / `ink`), the
  note (`meta` / `ink2`) and two `Link`s "Apple Maps" and "Google Maps" (`metaStrong` / `roseText`, 44 pt, side by
  side or stacked by `ViewThatFits`); a lock `FooterNote`; Remove address (`belloDestructive`, anchored
  confirmation). No typed street, postal code, city or country: the search fills them. Every pair is already measured
  (`BookingSetupContrastTests`). Audited in en and pt-BR at the default size and AX5.
- **Web.** The management page says "Change or cancel" right under the booking card (heading, then Reschedule and
  Cancel and the policy note); "Add to calendar" moved to its own card below. A `PlaceCard` ("Where", the lines in
  `<bdi>`, the note, "Open in Apple Maps" / "Open in Google Maps" as 44 px links) on the confirmation and the
  management page when the booking may see it, and on the booking page when she made it public.
- **E-mails.** The HTML part uses the web tokens (ivory page, graphite text, `rose-text` links, a `surface` place box,
  an `action` button with `on-action` text, all at least 4.5:1, measured in `messaging.test.ts`) and `dir="rtl"` in
  Arabic.

### Client record (RECORD-1, 2026-11-30, D128)

Built from the approved clients prototype (`design/prototype/clientes-2026-11`, legend 1 refined, 2 extended, 3 new).

Rebuilt by D161 (2026-12-03, `design/prototype/ficha-2026-12`); where each element went is in
`docs/plans/client-record-cover-map.md`.

- **Order:** cover, the four actions, at most two notices, the section switcher (History · Photos · About · Documents),
  the section.
- **Cover** (`ClientCover`): with a photo, the photo as wide as the screen up to its top edge, shaded at the bar and
  behind the words (`CoverPalette`, `CoverContrastTests`); dark melts it into the page, light ends it in rounded
  corners. With none, her initials on `MistBackdrop`, growing with the text size like every other word on the
  page (a fixed size was read by the Dynamic Type audit as text that does not scale). A tap opens the photo menu. Under the name, one line
  (`ClientCoverLine`): today, else the next booking, else "Last time · Nov 12", which opens that visit (or the form when
  nothing is written), else "First time with you"; "Suggested return by …" on its own line; then the labels.
- **Actions** (`RoundActionRow`): Book, Register, Message, Call. Orange is the next step. With a visit booked, Message is
  about it. No phone: only the first two. The ⋯ menu always has Message, and Call when there is a number, after New
  appointment (D175): once a tab folds the top away, the menu is how she reaches them.
- **Notices:** allergies and sensitivities in one coral line that opens About, and one amber "to see" line (D125).
- **Tabs (D175, canvas `ficha-abas-2026-12`):** the record opens with the whole top. A tap on any other tab (the
  system control sends nothing for the chosen one) folds the top away and parks the tabs 16 pt under the bar, in the same place for every tab: closer, the bar's soft edge blurred the tab names (measured 2026-12-05). Every tab is at least
  one page tall under the parked tabs (`RecordTabFold`, the tabs' height measured): a short tab leaves empty space at
  the bottom, so nothing jumps. With Reduce Motion the fold is instant. She scrolls back up to see the whole top.
- **Scrolled or folded:** the system bar gets her small photo, her name and her allergy in coral on one line, cut at the
  end (`ClientBarHeader`, `clientRecord.navClient`, the same as the register screen; a touch opens About), then
  Register and ⋯.
- **History:** `TimelineRow`s under month titles, the next booking first, one Filter menu, the photos with no visit card.
  "To see" and "Before" when opened from the news line. A line with no date goes under "No date".
- **Photos:** the latest before and after with their kind and day under them, Compare (neutral; opens with the first and
  the last, "Choose other photos" inside) and Create post (orange); then each visit as a short title that opens it
  ("Dec 3 · Lash lifting", `PhotoVisitTitle`; with no visit day noted, "Registered that day, no visit date" on a quiet
  line under it), Filter on the first title's line, and the grid of all its photos. A treatment in sessions (`PhotoSessionRules`) is a title with its count, four photos and
  "Create progress post". A single photo stands tall, named under it. A photo that did not open says so. A long press is
  "Type" (D143d). "Create post" opens `PhotoPostView`. The privacy note and the counts end the part.
- **About:** only what is filled in, in two groups (CV-SO1, MR-O10): "Important to know" (allergies, the title in
  coral; sensitivities; the note's dated lines; the fields she marked for it) above "What to remember" (preferences,
  recurring requests, her other fields; `clientProfile.knowledge.remember.header`). Each row is the title in bold over
  what she noted in grey (a list joined with " · "), with a chevron; a field she switched off keeps its chip, "since …
  from an answer" under it. One Add on the first title lists what is empty and "New field"; "Adjust this record" ends it.
  Then plans (`SegmentedProgress`), past plans folded, Details with Edit, Habits folded.
- **Documents:** one list: Waiting (links not answered, patch tests seen later), To see (answers, health forms, files the
  client sent, until opened), Kept. Every row leads with its kind's icon (health form `list.clipboard`, form
  `doc.text`, consent `signature`, file `paperclip`, patch test `drop`; `ClientDocumentKind`). Kept's title carries
  the History `FilterMenu` (`clientRecord.documents.filter[.<kind>, .all]`) only above five documents of at least two
  kinds, with only the kinds she has (`KeptFilterRules`). One Add (D188 H2.1) in two parts with a `SectionHeader`
  each (`AddChoiceGroup`, `clientRecord.documents.add.part.<phone, here>`): "On the client's phone", Send a form and
  Ask for a signature (`askSignature`, the send sheet with her consents only; one sent waits under Waiting, F6); "On your iPhone", Signed paper (`addConsent`), File (`addFile`), Patch test. Health review due is
  an amber line at the top; otherwise it follows the list. Export ends it.
- **Signed paper** (`ConsentRecordSheet`, D188 H2.4): the paper first as three tiles under "The paper or file"
  (`PaperSourcePicker`: Scan, Photo, File, `<prefix>.<scanButton, addPhotoButton, addFileButton>`); after a scan the name is read from the sheet's
  title on the iPhone (Vision, `PaperTitleRules`, no AI) with "Taken from the scan. Check that it's right." under it; then kind,
  "Which consent" (`consent.whichPicker`, her consents, D263: tied, it counts in "Before you start" and the Signed
  switch goes), name, signed, visit; the note and Delete under `MoreOptionsDisclosure` (`consent.more`). Save in the
  corner and Cancel asking before it throws changes away (`editorToolbar`, `consent.<cancelButton, discardButton,
  saveButton>`, A21b), like File and Patch test.
- **File** (`ClientFileSheet`, `clientFile.*`): the same three tiles, "What it is" chips (Test results, Doctor's
  report, Prescription, her professions' `fileSuggestions`, Other; the same words show once), name, date. Kept at once; a file the client sent waits in
  To see until opened.
- **Patch test** (D188 H2.6): product chips from her catalog and place chips from her professions
  (`patch.<product, place>.N`), "Check later" first in the result control; a test checked later waits and a generic
  local reminder rings when the watch ends ("Patch test ready to check"; `patch.reminder` says "Ready to check on"
  the end of the watch, never the reminder's time, which quiet hours can move).
- **From the client** (D188 C5): a photo the client sent carries the `PhotoKindBadge` "From the client" at its bottom
  corner (`<tile>.fromClient`); History has one "Sent by the client" line a day and "Signed by link" under
  Answers. Before you start reads the consent as signed, waiting ("Waiting for signature", `preVisit.line.consentWaiting`)
  or none (`ConsentStatus`).
- **Consents by link** (D188 G, D191, F6): Forms ends "Your forms" with New consent (`forms.newConsent`; under the
  health form while she has no form yet), which opens `ConsentEditorSheet` on her own words; "From your own form"
  offers a read paper as a consent too (`FormImportView(onConsent:)`), and the editor opens with its title and words.
  A new consent with no words offers "Scan paper" and "From a file" above the text (F5a, `consentEditor.paper.<scan,
  file>`). Read from paper (F5c, D226) the words are exactly as printed, paragraphs kept, never rewritten; a notice
  says to check them and how many words to check (`consentEditor.paper.check`); "Words to check" lists each with the
  words around it, the word in `coralText`, and a native menu of the other readings and "Keep as it is"
  (`consentEditor.check.<id>`); "Found on the paper, not copied" lists the signature, initials, date and name lines
  with what the signing does instead (`consentEditor.mark.<kind>`).
  D227 (F5a, F5b): a `SegmentedChoiceRow` above chooses "Write the text" or "Attach a document" (`consentEditor.mode`).
  A document is a PDF or a photo from Files, drawn on the iPhone into at most 10 JPEG pages (`ConsentPageRules`); its
  row shows the file's name, "3 pages · 240 KB" and View / Replace (`consentEditor.document.<choose, file, view,
  replace>`); View opens `ConsentPagesSheet`, the pages as the client sees them. "How the client signs" lists Full
  name and Signature (Always), Initials on every page (document only), the selfie and Image use; Image use opens a
  field for her own words (`consentEditor.imageUseField`; empty says so in `coralText`). D228 (A24a): saving a new
  version of a consent somebody signed asks first in `ConsentNewVersionSheet` ("Save version N?", how many signed an
  earlier one, "Ask them for the new version" on, the one primary button). A24b: a consent's page (F6) has a Versions
  row (`formPage.versions`) to `ConsentVersionsView`: a native inset list, a section per version (newest first,
  "Current · date" or "date · N signatures"), each signer with "date · by link" and a `StatusChip` "Signed"
  (`completed`) or "New version" (`pending`).
  A consent signed by link is a row of Documents marked Signed that opens `ConsentCopyView` (`consentCopy.<pdf, share, print>`).
- **Empty parts** sit on the mist with the floating art, also over a photo cover.
- **Clients list:** the count and one `FilterMenu` in the list's header (D167), "To see N" its first choice after All
  while anyone has news (footnote under the list when on); the row's word
  says what arrived (coral dot, `roseDeepText`).

### Answer review (FORMS-C, 2026-11-30, D133)

D163, F1 (canvas `formularios-r2-2026-12`). Pushed, title "Answer", on the client's mist. The bar (`FormNextAnswerBar`) is
"Finish review" while new, then the next answer to see. The tab bar is hidden.

- **Header:** her photo, her name in serif, "form · day" and, when reviewed, the word. "Version N" only above version 1.
- **Your part of the form** (D214, `FormOfficeCard`, `formReview.office`): only on a form with a block for the
  professional ("For office use"), under the answers: a header, one line saying only she sees it and it is never sent,
  then a card with each line of her block as native controls (a note field, a menu with "Not filled in" for one choice
  or yes/no, a switch per option for several; `formReview.office.<n>`). Saved with the review in her record; on an
  answer already reviewed the bar's button reads "Save" while her block has changes. The client's page never has these
  questions.
- **Result** (points forms only): `ScoreRing` with the range, the change since the last answer, and her note for the
  range; other scores are a line each. One look whatever the range (no color for good or bad). A tap opens "Where the
  points come from" with the whole sum, then "Added no points".
- **No points** (owner, 2026-12-03): an answer whose form adds up none and could gets one quiet line (`StatusLine`, no
  card), "This form does not add up points. If you set them up, they count from the next sends.", and "Set up points"
  (`belloLink`), which opens the form as it is now in the builder, at "Add up points". Not shown without Pro, for a form
  archived, missing or already adding them up, or with no question that can (`FormPointsOffer`). This answer never
  changes.
- **Compare**: on the same page: the change beside the ring and "Before: ..." under an answer that changed. The filter
  shows all or only what changed, and chooses which earlier answer to compare with. "About the comparison" opens the
  sheet (versions, partial, reworded, other ranges, questions taken out, a newer answer left out). With nothing to
  compare a line says why.
- **Questions and answers** (`FormAnswersLine`): a line, "optional" where she did not require it, "No answer" in ink2,
  the points at the end when there is one score, "In the record" under an answer she kept. "Always remember" opens a sheet to keep one answer in a field about the client: pick the field (one whose type
  does not take the answer is grey, with the reason, also a field of several answers when none matches), see what it says now and what it will say, confirm. No field
  yet: "New field" opens the one new-field sheet (`.newRecordField`) with the question's name, type and answers
  (`FormFieldDraft`), and comes back with the new field chosen. What it says and will say are `BeforeAfterBoxes`; the
  second one is edited in place. Words she keeps grow with the text, and a failed save scrolls to its notice. Words she
  typed are asked about before another field, another answer, a new field or ✕ drops them (`formRemember.discard`), and
  when the field already says the answer the line under the button says it.
  The field and its trail are written together or not at all; a field changed
  meanwhile is said, never written over. The answer then shows "Kept in <field>" with "See in About", above the note. "Change" sits at the end of the answer,
  and "Where it came from" opens the answer inside the sheet (`FormRememberSourceView`).
- **Your note:** `BelloNoteField` (sensitive), sealed with the answer; once reviewed, a card with Edit.
- **States:** skeletons while loading; `ErrorNotice` with Try again when the answer or its version cannot be read; a
  failed save says so on the screen and keeps what she wrote; "Finish review" stays on the answer and shows Reviewed
  everywhere at once (`FormResponseService` is the one owner).

### Client record and agenda (2026-10-12, `docs/agent-notes/client-records.md`)

The two pillars, agenda and Client Records, now meet on every screen where a visit is touched.

- **Client record** (4.1) is the center of a client: a cover with name, one line and four
  round actions, one of them orange (D161); allergies and sensitivities in one line; then four sections in a segmented control (one row of four cells whenever a
  section's word would not fit its segment whole: German, Portuguese, a 375 pt iPhone, the larger text sizes, the
  words no larger than the size at which all four fit; D136): History
  (default), Photos, About, Documents (D161). Export, booking, incident and edit live in
  the actions menu.
- **History** is a timeline of `VisitTimelineRow`s: the real visit day (`RecordVisitDate`: the visit day she noted,
  else the linked booking's start, else "written on"), service, a short summary and photo thumbnails; a draft's line
  says "Continue" in the accent under them and opens the visit form on the draft (CV-HI1, FD-38,
  `TreatmentFlowRequest.continuing`); Finalized and Locked appear in the details. The next booking is on top (D161). Bookings that did not
  happen (cancelled, no-show) are thin rows, never treatment cards; a completed booking with nothing written is
  "Visit with no record" with a Register action. Everything is grouped by stored links, never by date; photos with no visit
  wait in an "Organize" card.
- **Visit details** (D163, V1; canvas `formularios-r2-2026-12`): with a before and an after, the two photos are the
  cover (`VisitCoverPhotos` in `PhotoCover`, the same cover as the client's) over the plain page; without them the page
  is on the client's mist (`.onClientMist`). Under it: the service in serif, "Today, 16:00", the add-ons, the plan and
  the state chips (Editable until, Locked, Draft, "Corrected today"). A visit with no day shows an amber "Set the day"
  row (`VisitSetDayRow`). Then up to four round actions (`VisitDetailActions`): Compare, Create post, Care, Return; one
  that does not apply is not shown. "What was done" has the link "Correct" beside it and is the line, read only
  (`VisitAnswersLine` on `TimelineRow`): label over value, a lock on a private one, an empty field as "Not filled", and a
  corrected one with the old value struck through and "Corrected today · reason" under it. Then the history of changes, the
  other photos with "+ Add" (Type on a long press, D143), "After the visit" (`VisitLinksCard`: "+ Add" in the
  title's corner logs a reaction, CV-DP2; its reactions or "No reaction logged.", then documents) and Use as base. The menu (`VisitDetailMenu`): Always remember, Log a reaction, Add correction,
  Set the day, Link to a booking. A draft has one main action, "Continue record", in the floating bar. Add correction is
  the kit's change sheet: the field and the three reasons as lists with a check, before and after, the required reason
  (D163, V3); another field asks first when she typed in this one (`recordHistory.correction.discardField`).
- **Changed on two devices** (D209): when her other device saved a different version of the same visit at the same time,
  Visit details opens with `VisitConflictCard` above everything else: an amber `InlineNotice` (`visitDetail.conflict.title`),
  a `ListCard` of what the other version says, field by field (an empty field reads `visitDetail.conflict.empty`), then
  "Use the other version" (secondary; only while the visit is edited directly) and "Keep this version" (tertiary, or
  secondary when it is the only choice). A locked visit's notice says to add a correction instead. Nothing is lost
  until she chooses.
- **Same service twice / Same tag twice** (D211): while a service or tag is on her list more than once under one name, Services and Client tags show one `ActionLine` (attention dot, action "Merge") above the list, under any problem notice and hidden while she searches. It asks "Merge the copies?" (shared `DuplicateMergeLine`, anchored on the line) with Merge, Keep both and Cancel; Merge shows the toast "Copies merged", Keep both hides the line for those copies on this iPhone.
- **On your list twice** (D208): while two clients have the same phone number (filed on two devices, or imported twice), Clients shows one `ClientDoubledLine` over the list (the same `DuplicateMergeLine`, after the "not back" strip). Merge opens "Merge with a duplicate" (`ClientMergeSheet`) on the client she has had longest, with the copy listed first, where she chooses what to keep; Keep both hides the line for those copies on this iPhone.
- **A client's photo in Alerts** (D206): a photo a client sent that waits for her is one `MailboxPhotoRow` in "From your clients" (`AlertRow`, photo tile in the Clients color, `MailboxButtonPair`): "Use the new photo?" with Use and Not now when she already has a photo, or "Is this {client}?" with "Yes, it's {client}" and Not now when only the phone matches. Never counted on the tab's badge.
- **Go online validates in place** (D261, canvas `servicos-editor-2026-12` B2-B7, H2, O4; replaces D215's push to the first missing screen and SET-16's "Add a service"): Go online keeps its words and style and is never disabled. With something missing it publishes nothing and opens no screen: Booking page scrolls to "Before going online", a warning `StatusLine` above the list says "N items missing to go online" (`bookingSettings.requirements.missingLine`), the missing rows get the accent outline for 2 s (with Reduce Motion no animation and the outline stays until the row is fixed), VoiceOver hears the line and lands on the first missing row (`MissingRows`: the list's order). Under the link status ("Not online yet · N items missing") a quiet "See what's missing" (`bookingSettings.seeMissingButton`, `.belloOnHeroLink`) does the same without the warning line. Quick access and Home's "See what's missing" open Booking page in that state (`MainNavigation.bookingPageReveal`). A live page that misses one shows one `ActionLine` with the real reason ("Clients can't book until your services have prices.") and "See what's missing" (`bookingSettings.liveMissing`). Home's page card (H2): only values missing reads "Set your services' prices. Then just go online." with "Set prices" (`home.pageOffline.setPricesButton`, opens Set prices); anything else names what is missing ("Still missing: your address and your hours.") with "See what's missing" (`home.pageOffline.seeMissingButton`).
- **Set prices** (D256, V1-V4; `Screens/Shared/SetPrices/`, `SetPricesView`, one line from any screen): a sheet listing every switched-on service waiting for its value, one row per option without a value for a service with options (`SetPricesRules`), each with an inline `PriceField` in her currency under its name (not beside it, ROW-1); "Next" in the keyboard bar moves to the next field ("Done" on the last); Save (`ToolbarConfirmButton`) waits for one value and for no text that is not a number, which shows the editor's inline error under its field; empty rows stay "No price". One batch write, the cache after the store confirms, then the "Prices saved" toast where she returns; a failed write keeps the sheet and what she typed with Try again. A footnote points to "Price on request". Identifiers `setPrices.{list,row.<i>,priceField.<i>,priceError.<i>,saveButton,cancelButton,nextButton,empty,error}`.
- **Reaction note** (D163, V2): the form and the saved note are on the client's mist. The form is a line
  (`IncidentLineSection`): what happened, how strong, area, what she did, visit, notes, follow-up. The dot is orange on
  the next thing she must choose (`IncidentRules.next`) and filled once answered; the answers are lists with a check and
  none is chosen for her; "Save to record" is in `FloatingDock`. The saved note is the same line, read only, then the
  lock line, the follow-up and Message / Book a check visit; Edit shows the fields for 24 hours (D70).
- **Visit form** (D163, D172; canvases `formularios-r2-2026-12` and `registrar-compacto-2026-12`): one page on the
  client's mist, any order, and the next step is always in the bar. The system bar says who it is for
  (`ClientBarHeader` in `Screens/Shared/Client`, shared with the record's bar, D175; `visitForm.navClient`): her 24 pt face and name, and under them the allergy in `coralText` with the
  alert mark, one line cut at the end (VoiceOver reads all of it); no allergy, only the name. A touch opens About, read
  only. The bar keeps it while she scrolls, so there is no big header and no thin header. With no service the page asks
  for it first (`VisitServiceChoice`, with Skip). Then Before and After as two tiles, the Gallery and Dictate links, and "Repeat"
  (`VisitRepeatCard`: one touch copies the last visit's answers into the empty fields only, with Undo).
- **The line** (`VisitFieldsLine`, `VisitLineRow` on `TimelineRow`): the service comes first, then the plan when she has
  plans, drawn like a filled field (dot, small label, value, when and which booking under it); a touch opens
  `VisitServiceSheet` / `VisitPlanSheet` (`visitForm.servicePicker`, `visitForm.planPicker`). They do not count in "3/13".
  Every field is a row with a dot: hollow when empty,
  filled when answered, orange on the open one, amber when needed. One row is open at a time (`VisitFieldEditor`):
  options as `OptionCheckList`, numbers with a stepper, products with amount and unit inside the product's words
  (`ProductDose`), words on a writing page with Previous and Next (`VisitWritingPage`; the allergy is there too). An empty
  field offers "Last time: ... Use" (`LastTimeOffer`). "How it went" (`VisitResultPanel`): after Reaction, three short
  rows (board 15, `ValueDisclosure`): What happened, Severity and, once there is a severity, Follow up (Tomorrow / Don't
  follow up). Each row shows its answer under its name and opens its own list in place; one is open at a time, and the
  first empty one opens by itself (`VisitReactionDetails`). "Come back in" has the intervals, a date and "No return".
  The bar (`VisitBottomBar` in `FloatingDock`) says how many are filled and goes to the next empty field, then Finalize,
  in one row (the arrow, or "All filled", gives way first; they stack only before a word would break, and at the
  accessibility sizes). A record already finalized has only "Save changes", full width.
  When she tries to finalize with required fields empty, the left side turns amber (`.belloAttention`) with the ring,
  "2 missing" and the field's name, and Finalize stays gray until they are filled (board 16). Side by side the colored
  one is the wider; the field's name may take more lines, and the two stack before a word would break. An option's check
  (`OptionCheckRow`) goes under its words when their longest one would break beside it (one layout,
  `OptionCheckRowLayout`, so the words stay the same view and grow in place). A save that worked shows "Draft
  saved at 11:04" for two seconds in a pill under the bar (`ToastPill`, `VisitSavedPill`; Reduce Motion: a fade only);
  a draft that was not saved shows a toast pill with Try again just above the bar (`VisitNotSavedLine` on
  `ToastPill`, board 19), so it stays in view while she scrolls. Closing with a draft asks Keep draft / Delete draft /
  Keep writing.
- **Dictate** (D163, R10): Listening, Organizing and Review on the same mist with the same floating bar; Review is a line
  and each answer is Use / Don't use as a list with a check (`ReviewRow`). "Add to visit" stays one line in the bar at
  every text size: at the accessibility sizes it takes the largest size that holds the line, with the Large Content
  Viewer (CV-DT8, FD-49).
- **Appointment** (D127, D166, the one screen about a booking), on the client's mist: the client's 60 pt face, name and
  "Today, 16:00 · service" (`AppointmentHeader`; a tap opens the client's record), then what is not normal (booked, late, at the
  client's, the plan; "First visit" is quiet words and a confirmed visit says nothing). The main step stays
  pinned with its words in the `FloatingDock` (`AppointmentPrimaryBar`, D127, D169), with its loading state and the
  question "Register the visit now?": Register or Continue from an hour before and while it runs, "Mark as completed"
  after, the record once completed, a new time after a no-show or a cancel; none more than an hour ahead. Round actions
  for the others, in a fixed order and none orange (`AppointmentRoundActions` from `AppointmentActionRules`): the record,
  Message, Late (Completed once the visit has started), Reschedule (Book). Long words go on two or three lines under their circle (`RoundAction.words`); where a
  whole word is wider than its place (German) they stand one per line. Once the top is off the screen the bar
  holds her face and name (`ClientBarName`, as C8). Then the booking's notices one at a time
  (`AppointmentNotice` + `NoticeStack`), and "Before you start" (`AppointmentBeforeYouStart` over `BeforeVisitCareCard`,
  D310): what to read, the note for this visit, then only what is missing with its steps, the checks, the reminder
  with its links and the photo reminder while the visit holds its time; "Up to date" when nothing asks. A failed Done,
  Reopen, Reminder sent, She confirmed or Keep the time shows a level-3 notice on top with Try again (`ErrorNotice`,
  `AppointmentFailedAction`, D311). Then the extras and one card (`AppointmentMoreSection`): no-show history, Health
  and consents, the safe actions that are not round; No-show and Cancel last as red words. At the accessibility sizes
  the top is one plain line and the round actions come after what to read (13J). "Mark as completed" never finalizes a
  record; with nothing written it asks "Register now" or "Later" next to what she tapped.
- **Home and Alerts**: "Visits to close" (Alerts every one; Home one line, D162) lists past
  visits of the last 30 days still booked or confirmed (`VisitsToClose`), each with Mark completed, No-show (sheet)
  and Cancel appointment (sheet). The record line of Home's "To sort out" and "Records to finish" (Alerts,
  every one) list completed bookings of the last 14 days with nothing written and drafts, one line per visit.
- **Visit form, booking link**: opened without a booking (profile, Home, Alerts), the form links itself to the one
  booking of that client that has started today or starts within the hour ("Linked to the booking at 15:00 · Glow",
  "Not this booking"); when several fit it asks "Which booking is this visit?" (chips, "None of these"). Visit detail's
  menu offers "Link to a booking" (a confirmation dialog of that day's bookings with no record) for a record without
  one, also once locked (the link changes no word of it).
- **Accessibility identifiers on containers**: a section identifier goes on a `.contain` element (or before a
  `safeAreaInset`), so the buttons inside keep their own identifiers (the appointment's Before you start, the record's Info and History
  sections, the visit's Change history).
- **New appointment with no active service** (WORK-05): under "No active services" an "Open Services" secondary button
  opens Services in a sheet with Done; back from it the sheet reloads and a service switched on or added is offered at
  once, so a new professional is never stuck.
- **Closed visits** (WORK-06): a cancelled or missed visit leads with "Book a new time" (New appointment for the same
  client and service). For 15 minutes after she closes a visit, a text link "Undo completion" / "Undo no-show" / "Undo
  cancellation" reopens it; for a cancelled link visit the undo restores the booking on the server
  (`restoreBookingByOwner`) and e-mails the client "bookingRestored".
- **Hand-offs into New appointment** carry a `NewAppointmentPrefill`: "Book return" on the Saved step opens on the
  visit's service at the suggested day, rounded to the quarter hour; the incident's "Book a check visit" opens a
  reaction check for the incident's visit service.
- **Saved step** (D163, S1; before it: VISIT-1, W8): the seal, the title, service and client, "Editable until 16:00
  tomorrow" (`SavedHeader`); the two photos (`SavedPhotos`); a booking still open as one line, "16:13 appointment ·
  Still shows as booked", with the small "Completed" button of Home and Alerts at its end (`SavedBookingCard` on `RowWithEnd` + `.belloCompactSecondary`, board 24; VoiceOver
  hears "Mark as completed") and its failure with Try again; one line to remember (`RememberAlwaysCard`); "What's next" as a line of
  steps (`SavedStepsLine`, `SavedStepRow`; order and current step from `SavedNextSteps`, done from `SavedProgress`): Book
  return, Send aftercare, Ask for follow-up photos (P8), Log a reaction, Remind me tomorrow, Create a post. The next step has the orange dot; a done one a
  check and what the app knows ("Booked", "Chat opened", "Saved"); a step that does not apply is not shown. The recap is
  folded (`SavedRecap`). The floating bar has Open and Done. An optional evening notification says only a count.
- **Client knowledge (4.4), "About <client>"** (the prototype's editor, owner 2026-11-30, IMG_7885; the note left it
  for its own sheet in W8): each list (allergies first: rose chips on the profile; they feed
  the allergy notices on the profile, the appointment, Before you start and the export; sensitivities, preferences,
  recurring requests) as a list with a check (`OptionCheckList`, D163): her saved answers, the ones on this client
  chosen, a word on this client that is not saved still shown chosen, and "New option" at the end, which asks
  for a word and keeps it in her Saved answers. One way to add; no typed rows, no pushed list. Same title as the
  record's card.
- **Options**: "+ Add" chips on techniques, products, her fields' choices and the client's allergies, preferences,
  sensitivities and recurring requests open `OptionAddSheet` (suggestions while typing, create and select, "Only this time" or "Save
  to reuse"). More → Personalization renames, reorders, archives and restores; written records keep their words.
- **Documents**: four parts, private documentation, sent by the client, sharing with the client and portfolio use; a
  consent can name the visit it belongs to.
- **Record fields**: "Needed to finalize" (never blocks a draft) and "Only for…" services per field.
  With two or more professions one row with a native menu chooses which (`recordTemplate.profession`, D166).
- **Welcome**: "Organize your agenda. Follow every client." with a sample record card; voice and the assistant are
  shown as optional, never as active. Replaced by layout B (D114, "Welcome, layout B" below).

### Daily work, wave 3 (2026-11-25, `docs/agent-notes/w3-work.md`)

- **Patch tests**: each saved row is a button (chevron, hint `health.patch.openHint`) that opens the test's read-only
  detail (`DocumentDetailSheet`, D305, A23f), a test still waiting for its result too (FD-65); Edit in its corner opens
  the patch-test sheet on that test, titled "Edit patch test", with every field as saved; Save changes stays off until
  something changes.
- **Incidents**: rows in the record history and on Visit details open **Incident detail** (`RecordRoute.incidentDetail`,
  sheet): severity chip, what / area / what she did / the visit, the **Follow up** toggle (her to-do, still editable
  after the 24-hour lock), "Message {name}" (primary) and "Book a check" (secondary). A pending follow-up shows the
  chip "To follow up" on the row. Saving with Follow up on schedules a generic reminder for tomorrow at 10:00 when
  notifications are on; without them the toggle subtitle says it only marks the note.
- **Edit appointment**: add-ons (toggles) and guests (name fields, Remove, "Add a guest" as the shared `AddRowLabel`,
  up to 4) next to the service; the length row follows, and "Change the time" is a `.belloLink` under the time. On a visit the booking page holds, the footer says the change reaches it.
- **Send health form**: in the record's menu and, on the appointment, under the pre-visit checks when there is no
  health form or one is due for review (`.belloSecondary`). The client-message sheet carries the client's own form
  link; with none it shows an info notice ("No link for the form yet") with the next step and no send button.
- **Aftercare message**: only her service's aftercare text; with none, an info line under the preview for her eyes
  ("This service has no aftercare text…"). The check-in line goes when the visit has no check-in link.
- **Running late**: from 30 minutes each row has "Reschedule" (opens 3.4 over the sheet).
- **No-show done**: "Book a new time" (primary), "See no-show history" (secondary), Done (tertiary). A closed visit
  says it is already closed.
- **Calendar (D118)**: an empty working day shows "Fill this day" (`CalendarLinkCard`: Send link, the share sheet
  with her share message; Open Booking page while her page is not online) above its free time, drawn as one dashed
  block "Free all day" that books at a tap. A day off shows the day-off view (`CalendarDayOffView`): Book anyway
  (secondary) and Change working days (link, More › Availability). Both open at their top, so the next step is in view
  under the header without scrolling; a day with visits opens an hour before now today, otherwise at its first visit
  (`CalendarDayLayout.opening`). "Add an appointment" and "Nothing booked this day" are gone: the free blocks and +
  cover them.
- **Visit form, locked**: a level 2 action line "This record is locked" with "Open visit details" (D125).
- **Clients, no matches**: "Look in Archived" (when archived clients match the search), "Clear search", or "Show all"
  on a chip that leaves no one.
- An undo tapped after its 15 minutes says "This can only be undone right after the change."

### Clients and records, wave 4 (2026-11-26, `docs/agent-notes/w4-clients.md`)

- **Record, next step (CLI-20)**: the orange round action follows the day (D161; `ClientRecordNextStep`): "Register visit" on the
  day of her visit; "Message about next visit" (opens that visit's quick replies) when one is booked; otherwise "Book
  next visit". "Register" stays beside it as a round action. A client never seen, with the booking link set
  up, also gets "Send your booking link" (tertiary). Since D142c it is an item of the ⋯ menu, not a button.
- **Shortcuts that act (CLI-07)**: the "Not back" strip on Clients opens Win back (chevron, hint); each session
  plan card opens its plan (4.8, `ClientPlansSection` from w4-plans); the no-shows chip and the Habits no-shows row
  open the no-show history; "Online booking stopped" and "Archived" chips open Edit; the first line of
  History opens the appointment (D161). Each tappable chip carries a chevron and a 44 pt target; the others stay labels.
- **Client rows (CLI-24)**: native `swipeActions` and the same buttons in a `contextMenu`: Book, Message, Call (Call only
  with a number that dials). Archived rows have none. Fills from `SwipePalette` (`primary`, `positive`, `calm`).
- **New client (CLI-18, CLI-19)**: from the Clients tab, "Save and book" (secondary, under Save) saves her and opens New
  appointment over her record. The empty list offers "Share your booking link" (tertiary). The client picker of
  Register visit starts with "New client"; saving her picks her.
- **Message (CLI-21)**: a round action when there is a phone, in the ⋯ menu when there is none (D167); the general message sheet shows her quick replies
  that need no visit as chips above "Your message".
- **Photo viewer (CLI-09, WORK-11)**: `fullScreenCover` from the record's Photos and from Visit details: page `TabView`,
  pinch and double-tap zoom (1x to 4x, a jump under Reduce Motion), "2 of 5" title, the day, "Type" (D143d) and "Who can see it" menu rows (every choice, always;
  the type is also a VoiceOver action of the photo), the permission box under them (`PhotoPermissionRow`, D143l) and
  Share in the toolbar for any photo, never waiting for the box or for a consent (D143m). At the largest text sizes the
  details scroll in their half, so the photo keeps the other. The share sheet never offers the camera roll and the
  temporary file goes when it closes.
- **Health form row (CLI-08, D173)**: a button with chevron that opens that form's own answer page; each answered form
  is its own row on Documents, so no menu picks one.
- **Consent / paper form (CLI-15)**: "Scan paper" (VisionKit document camera; one page a photo, several a PDF) beside
  the library and files; Close and the swipe down ask before dropping changes. A health form says "Save form" /
  "Delete form".
- **Knowledge (CLI-17)**: each list is an `OptionCheckList` (D163); nothing is saved until Done. Title "What you
  remember".
- **Reaction note (D70, JOURNEY-14)**: Incident detail has Edit for 24 hours after saving (the severity list and the three
  fields; Cancel / Save changes in the toolbar, swipe-down off while editing) and a lock line: "You can change this note
  until …" or "Kept as written…". Follow up off cancels the check-in reminder when no other note of hers asks for one;
  on sets it for tomorrow 10:00 when notifications are allowed.
- **Delete her data (CLI-12)**: the confirmation names her appointments still to come and the next one, and says they
  are deleted without telling her unless she cancels them first.

### Treatment plans, wave 4 (2026-11-26, `docs/agent-notes/w4-plans.md`)

- **4.8 Treatment plan** (D62-9, WORK-01), pushed from the client record: "New treatment plan" in the record's menu
  (`clientRecord.menu.newPlan`) or a plan card. A new plan is its form, then the timeline the numbers would give; a
  stored plan shows the timeline first, then "Details" and the form. Fields: Service (native menu picker with "No
  service", `sessionPlan.servicePicker`), Plan name (optional, prompt "Legs, spring"), steppers for Number of
  sessions (2 to 30), Time between sessions (1 to 26 weeks) and Sessions already done (counted as done, "Before the
  plan" in the timeline), Notes (sealed, `BelloNoteField`), Remind me to rebook (`ToggleRow`). Save in the corner
  (`editorToolbar`, D271); "Book session n" (`sessionPlan.bookButton`) is an accent action in the line, under the
  session it books, when the saved plan runs (CV-SO7). Finish, Stop (confirmation dialog) and Resume live in the toolbar's ellipsis menu
  (`sessionPlan.menu`); an all-done plan shows an info notice with "Mark as finished", an ended one an info notice
  with "Resume plan". The sessions are a line of dots (`SessionPlanTimeline` on `TimelineRow`, D163, no card;
  `sessionPlan.step.<n>`, one VoiceOver element each, "Session n" over "<day> · <state>"): done and booked filled in
  the agenda color, the next one open with its halo ("Around <day> · Next"), later ones hollow. The app
  suggests no number of its own: the weeks start at the service's follow-up interval when it has one.
- **Client record**: `ClientPlansSection`, in About (D161): a tappable card per running or all-done plan
  (`clientProfile.plan.<id>`, hint "Opens the plan"), and finished or stopped plans folded in a native
  DisclosureGroup "Past plans (n)" with one row each ("Finished · 4 of 6 done").
- **New appointment**: a "Treatment plan" menu row, the first of the card (`newAppointment.planPicker`, "Not part of
  a plan" first, each plan as "Legs · session 3 of 6"), only when the client has a plan running; choosing a plan
  takes its service. Opened from "Book session n" or a plan's queue row it starts on the plan, its service and the
  plan's day (a past day opens today).
- **Visit form**: a row of the line, after the service (D172), when the client has a plan; it opens
  `VisitPlanSheet`; read only once the record is locked. Visit details: a sage row "Legs · session 3 of 6" (`visitDetail.plan`) that
  opens the plan. Appointment and Before you start: the plan row says the visit's session, or "next is session n of
  N" for a visit in no plan.
- **To reach out**: a plan's session due with nothing booked is a return row ("Legs: session 3 of 6 is due, and
  nothing is booked for it."); its Book opens New appointment in the plan.
- **One-client export**: a "Treatment plans" section (with the treatments): name and service, "4 of 6 sessions done ·
  every 4 weeks", start, how it ended; her notes only where internal notes are allowed.
- No new tokens or components.

### Daily work, wave 4 (w4-work, 2026-11-26, `docs/agent-notes/w4-work.md`)

- **Calendar**: coming back from a visit keeps the week (no skeleton). A visit block whose move was refused or that is
  not on the booking page carries an amber mark; VoiceOver reads what it means. A tap on a blocked band (day, list or
  week) opens **Block time** on that block ("Edit blocked time", Save changes, Remove block). The menu has
  **Blocked time**, a live list of the blocks ahead (empty, loading, error).
- **Block time**: "Keep them" is the first choice and the default; "Several days in a row" sets From and Until (up to
  180 days). When visits were canceled, done lists each client with "Open WhatsApp" (row marked Opened), not one sheet
  per client. D170: on the brand mist, Save, Remove and the last button of done and removed (`BlockTimeRemovedView`) in
  the `FloatingDock`; a row of Blocked time leads with the lock on the agenda's tile.
- **Cancel**: an optional private reason (vault only, shown on the canceled visit), "Reschedule instead" (secondary)
  before confirming, and on done a link offering the freed time to the waitlist.
- **Calendar at accessibility sizes** (w4-calfix): a visit in the week list (the week at AX sizes) has the same long-press
  menu as on the grid and the day list (Reschedule, Cancel); it is the shared `VisitListRow`. D166: the day and the week lists are one line of
  time (`AgendaMoment` on `TimelineRow`, as Home's rest of today): no washes, the hours first, a chip only when not
  confirmed, at the client's or something to remember; breaks and blocks quiet; free time in the look of what adds
  (`AddRowLabel`). The day grid, the week grid and the month stay as they are. When the date and its
  buttons do not fit one row (English at AX5), Today, previous and next go under the date instead of pushing the
  tab wider than the screen.
- **Reschedule** (D338): Edit appointment opened at Date and time, the visit's own day and time chosen; a taken time
  offers "Pick another time", which scrolls back to the times; after Save "Moved." always offers "Message {name}"
  first, then Done, in the `FloatingDock`.
- **This week**: day rows and "Visits left today" open that day in Calendar (tile labels are sentence-case labels of their own, never fragments read with the number), "Open slots" scrolls to the free times, a
  waitlist tile shows when someone waits; arrows for the week before and after, and "Back to this week".
- **Visit form**: closing after a failed last save asks ("Your last change is not saved": Try again, Close without
  this change, Keep writing). A failed save for next time shows in the notice.
- **Appointment, Before you start**: the service's photo reminder as a status line; "No consent" and "No patch test"
  open the client's health on that form.
- **Follow-ups**: Book keeps the service of the last visit. "Your day" opens Calendar on today; the round action "Late" on Home
  only for a visit today. A client both due and away for months is one Not back row.
- **Closing the day** (JOURNEY-04): the evening notification "Close your day" counts the day's visits still open plus
  the records owed, after her last visit and never before 19:00, and lands on Visits to close; visits to close and
  records owed count in the Alerts badge; an unclosed visit stays listed for a year.
- **Message sheet** (JOURNEY-13): Aftercare chosen before the booked end shows an info line under the preview with the
  time the check-in link can go.

### Home and Alerts, wave 4 (2026-11-26, `docs/agent-notes/w4-home.md`)

- **Suggested times and waitlist offers** live in the inbox snapshot until they expire: 2.10 shows a held suggestion
  with "Send again"; Alerts lists held suggestions in Requests (no badge); the waitlist board lists more open times,
  offers the person's own service, "Offer a time" (sheet) for people no open time fits, and "Offer again" after a
  hold ran out. Home's "To sort out" has a waitlist row when an open time fits someone not offered yet.
- **2.11 Reschedule request**: a line under the asked time says whether it is free, overlaps another visit or a
  blocked time; when it is taken the primary is "Choose another time" (Reschedule of her visit). A request the server
  closed, or whose visit was canceled or moved, says so and has no Accept / Decline.
- **Booking activity cards**: Open plus a follow-up: Reply (running late), Offer the time (a cancel the waitlist
  fits), else Message.
- **Booking request card (Alerts)**: "Not verified" and the expiry in its message.
- **Home**: one booking request opens itself; pull to
  refresh also syncs the inbox and the mailbox.
- **Check-in card**: quotes the option the client tapped, in the web's words (Skin: “A bit irritated”); the fourth answer, “I want to talk to {name}”, reads “Wants to talk to you” (D281).
- **Data request card**: "Received … · answer by …" only where the deadline is verified (D73: 15 days in Brazil, one
  month in the EU/EEA and the UK); for any other business country "Received … · answer as soon as you can", no date.
  The steps taken (export opened, data deleted, chat opened); "Tell {name}" (`.belloSecondary`, a WhatsApp chat with
  the answer ready) after the export of a copy, and for a deletion only once the server confirmed it (D74): while the
  server deletion waits in the outbound queue, the deleted line reads "Data deleted from this iPhone · deletion
  finishes when you're back online"; if the server refused it for good, "Data deleted from this iPhone · the booking
  server could not delete it" with Try again (`.belloSecondary`, `alerts.mailbox.<id>.retryDeletion`) under it. The card
  stays after a deletion until Mark as handled. Privacy, Clients' data lists
  "Data requests you answered" (kind, received, answered).
- **Export all**: the Clients row also names what she remembers about each client and her own fields. Three more rows say
  it holds health forms, consents, patch tests and reactions; her forms (drafts, links and answers with her notes); and
  services, products, credentials and messages.
- **Setup, About you**: a "Welcome back" info notice when the server knows the account, with "How to restore a
  backup" (Apple's article). D102: while the vault syncs with an iCloud account, the notice says the records come
  back from iCloud on their own, with a spinner row "Looking for your records in iCloud"
  (`onboarding.welcomeBack.looking`); once her profile has arrived, an info notice "Your records are back"
  (`onboarding.welcomeBack.found`) and a secondary button "Open my workspace"
  (`onboarding.welcomeBack.openRecords`) that ends the setup on that workspace without writing anything; Continue
  stays the step's primary action. Signed out of iCloud, the notice names iCloud and a backup as the two ways back.
- **Plan / paywall**: "Payment failed" (billing retry) with "Update payment" as the primary and no plan cards;
  "Plan refunded" with the cards again; a pending purchase keeps its notice when Plan opens again.

### Daily work and records, wave 5 (w5-japp1, 2026-11-26, `docs/agent-notes/w5-japp1.md`)

- **Edit appointment, Treatment plan** (FT-02): a native picker section between Guests and the time, the same as New
  appointment's ("No plan" first; "Legs, spring · session 3 of 6"). Shown when the client has a running plan or the
  visit is in one (an ended plan stays offered while the visit is in it). Choosing a plan does not change the booked
  service; the link stays on the iPhone and the booking page never hears of it.
- **Calendar, day (D118)**: the line under the week strip says the day (`DayBrief`, `CalendarDayLine`): the count in
  `ink2` and what is free in `ink` ("4 clients today · free 16:00–18:00"); its free stretches are dashed blocks on the
  timeline (`FreeTimeBlock`) that book the time under the finger. The old hint line and the "+" on free hours are gone.
- **Calendar, accessibility fixes (AX-F1, `docs/agent-notes/w5-axf1.md`)**: the way to Week at a glance is the word
  "This week" (`weekGlance.title`, the screen's own title; in the ⋯ menu since D118), no longer a lone sparkle; free time
  is a dashed block since D118 (the "+" on free hours is gone); a completed visit and a no-show always show their status symbol
  (checkmark, triangle), so they differ by shape and not only by wash; the other statuses keep it for Differentiate
  Without Color. Week-grid blocks are never under 24 pt on either side (`WeekBlockGeometry`): overlapping visits that
  do not fit side by side at 24 pt fan out across the column, each later one drawn over the one before. A block says
  the client's first name on one line (shrinking to 70 % at most), or its first letter when it is under 32 pt wide
  (visits sharing a column): a name wrapped there broke mid-word ("Juli" over "a"). Running late's
  Open WhatsApp and Reschedule answer in their whole 44 pt frame; the week-glance arrows and the guest remove button
  show the Large Content Viewer (the calendar has no arrows since D118).
- **Camera denied**: the text says what she wrote stays saved as a draft even if Bello Hub restarts (iOS may restart
  the app when the camera permission changes); Open Settings saves the visit first, and the permission is read again
  when she comes back, so an allowed camera opens without a relaunch.
- **Pre-visit checks**: "{service} does not ask for a patch test." is not shown (D127: a fact of her catalog with
  nothing to do); the contraindication "nothing matches" line stays neutral (`ink2`, info icon), never a green
  clearance.
- **Record fields, "Ask this field for…"**: a switched-off service the field is set for stays listed (checked, with
  "Switched off" under its name) and named in the row's summary, so saving the sheet keeps it; the visit form does not
  ask the field at other services meanwhile. A deleted service still stops narrowing the field.
- **Visits to close, Mark completed, No-show and their Undo** look the same; for a visit from her link they now reach
  the booking page too (`closeBookingByOwner`, JOURNEY-04), through the outbound queue like her other link changes.

### Settings and account toasts, wave 5 (w5-ts5, 2026-11-26, `docs/agent-notes/w5-ts5.md`)

Toast T5 (docs/plans/toasts.md S01-S69). The pattern every settings screen follows: a sheet that closes says what
was kept (`showOnReturn`, the sheet has `.toastHost(inPresentation: true)` so the pill lands on the list); a change
the screen shows in place is only announced to VoiceOver with the success haptic; an autosave control (switch, picker,
rule) that fails goes back and shows "Couldn't save that change" with Try again, which applies the same value again
(`ToastService.showSaveFailed`, shared words in `Models/Feedback/SettingsToastText`), instead of the notice at the top
of a list she may have scrolled away from. Previews and tests without a toast service keep the old notice.

- **Availability (6.5)**: "Hours saved", "Break saved", "Day off saved" after the sheet; "Break deleted" and "Day off
  deleted" from their sheet with **Undo** (the same break back in its place, the same day off again); a swiped day off
  was confirmed, so no Undo. A failed save keeps the sheet open with its problem toast. The closing-hours review
  closes only when the hours were saved ("Hours saved · booked visits stay"; "Couldn't save your hours" otherwise).
  When her booked visits cannot be read, the change is not saved blind: "Couldn't check your booked visits", Try again.
- **Services (6.1) and add-ons (6.3, a block of Services)**: "Service saved" / "Add-on saved" after the form; a confirmed delete says
  "Service deleted" ("· booked visits stay" when visits use it) or "Add-on deleted", no Undo. List switches, drags and
  deletes that fail are problem toasts with Try again; inside the form the error stays in the form. The delete dialog
  says "We couldn't check your booked visits…" when the count could not be read, instead of reading as none.
- **Account (7.1)**: Save and Copy link are announced ("Saved", "Link copied"). The delete step warns when the online
  visits could not be counted; Manage subscriptions that cannot open is a problem toast on the sheet.
- **Booking page (6.7)**: Copy link, Go online ("Your page is online"), Take offline, "Bookings open again" are
  announced; the pause sheet gives "Bookings paused" with **Undo** (opens bookings again); rules, return date and the
  policy screens (6.15, 6.16) use the autosave pattern. Where you work, WhatsApp for clients and Share your link
  announce their saves; WhatsApp says "Couldn't save the number" when its phone rules cannot be read. Share your link
  opened from More shows its read error with Retry.
- **Credentials (6.10)**: "Credential saved" / "Credential deleted" land on the list; the registration number says
  "Saved"; the switch and the field use Try again; the editor sheet hosts its own problem toast.
- **Export all (7.8)** announces "Your export is ready"; an unreadable health-form catalog fails the export (the notice
  and Prepare are the retry) instead of exporting blank answers. **Help**: "Address copied". **iPhone Calendar**:
  showing appointments is announced only with full access; a refused write or removal is a problem toast with Try again.
  **Language and region**: "Saved" is announced; if her hours stay in the old zone, "Hours didn't move to the new time
  zone" with Try again. **Notifications**: the autosave pattern. **Personalization**: Archive gives "Archived" with
  **Undo**. **Plan**: "Plan active", "Purchases restored" announced; Manage that cannot open is a problem toast.
- **Quick replies (6.9)**: Save and Reset announced; "Quick reply deleted" after the sheet. **Record fields (6.13)**:
  the autosave pattern (Try again keeps the profession it was made for); "Options saved", "Options are back",
  "Field saved", "Field deleted"; a failed services read shows an ErrorNotice with Retry. **Tags (6.12)**: "Tag saved", "Tag deleted"; Cancel asks before
  dropping typed changes. **Locked**: "Couldn't open a mail app". **Other workspace**: "Erased · you're starting fresh"
  on the setup that replaces it.
- **Publish failures (S69, `Screens/Shared/Toast/PublishFailureToaster`)**: when a publish that carried her change
  fails, "Your booking page didn't update" with Try again shows wherever she is (`showResult`, so it waits behind an
  Undo). Never for the resume at launch or the automatic retries of the same payload
  (`PublishChangeFailures`), and not on Booking page and Share your link, which show it in place
  (`.publishFailureShownInPlace()`).

### Daily work toasts (TS-02, w5-ts2, 2026-11-26, `docs/agent-notes/w5-ts2.md`)

Rows W01 to W64 of `docs/plans/toasts.md` section 2.1, with the rule of section 1.17. Words live in one owner per
area: `AgendaToast` (Calendar, Appointment and its sheets, Visits to close), `TreatmentToast` (visit form),
`RecordToast` (record screens). No toast names a client, a service, a time or anything from a record.
- **Hosts**: every agenda sheet (`agendaSheet`), every record sheet (`recordSheet`), the treatment flow cover, the photo
  viewer cover, and Visit details' "Set visit day" and correction sheets draw their own toasts
  (`.toastHost(inPresentation: true)`); a sheet that closes on save lands its toast on the screen beneath.
- **Pill with Undo** (6 s, 12 s with VoiceOver): "Visit completed" after Mark completed in Visits to close and Before you
  start (Undo reopens; the 15-minute link on the appointment stays the lasting path); "Photo deleted" on the visit form
  (Undo saves the same photo again).
- **Pill, done**: Edit appointment "Saved" (sent, "Saved · the client gets an email", for a new service on a link
  visit), "Kept at the current time", "Draft kept", "Draft deleted", "Photo updated" (visit form), "Saved for next
  time", "Visit day changed", "Linked to the appointment", "Correction added", "Photo moved to the visit".
- **Pill, sent**: undoing her cancel of a link visit ("Reopened · the client gets an email").
- **Working, then its result** (W19, the appointment's "Try again" for a visit made by hand): "Adding it to your
  booking page…" becomes "On your booking page" (sent), "It goes out when you're online" (waiting) or "Couldn't add it
  to your booking page" (problem, Try again).
- **Problem pills** replace silent failures: a blocked band that is gone, an undo link tapped too late (replaces the
  alert), a chat that cannot open, a count that cannot restart, no phone number for online booking, a plan or a
  correction the vault cannot take, a plan link that failed (Try again), a photo that cannot be read or changed or moved.
- **VoiceOver only** (`announce`, success haptic) where the screen shows the result in place: Marked completed (with a
  record), Reopened, Marked as confirmed, Marked as sent, Chat opened, Forgiven, Count starts again, Plan saved /
  finished / stopped / resumed, Photo saved, Photo added, Reminder set for tomorrow, Photo updated (viewer, history).
- **Not toasts**: New appointment's "Booked" step gets an amber line when her booking page does not hold the
  visit yet ("Your booking page gets it when you're online." / "It isn't on your booking page yet. Open the
  appointment to try again."); New appointment's Cancel asks "Discard your changes?" when she chose something
  (`discardChangesDialog`, no swipe-away); Block time's edit says "The new time is blocked, but the old block is
  still there" only when both are really there (otherwise the new one is taken back and "Nothing was changed" is true);
  Export record stops with "We could not read the health form questions, so nothing was exported. Try again." instead
  of printing empty answers.
- **False successes fixed**: Running late and Block time's "tell" rows say "Opened" only when WhatsApp or Messages
  opened, not when the share card appeared.

### Welcome, the loop (D194, owner approved the canvas 2026-12-07, `design/prototype/boas-vindas-v2-2026-12/`)

Replaces layout B (D114): the sample record and the four rows became one continuous 15 s loop that shows the app in
use, played at 0.7x (about 21.4 s a round), with its last frame equal to its first.

- **Layout, top to bottom:** the loop's stage (`Loop/WelcomeLoopStage`), its caption row (`WelcomeLoopCaptionRow`:
  the beat's caption, words rising one by one in `Typography.emphasis` / `ink`, its area's `IconTile` or the
  `BrandMark` for the last beat, and the round pause button `welcome.loop.pause`, 44 pt, `roundFill`, its
  `roundEdge` only with Increase Contrast, D196), the `BrandLockup` and the headline "Your calendar, with each client's record." (`screenTitle`).
  Sign in with Apple and "Use phone number instead" stay in the floating bar (`WelcomeActions`), on the mist.
- **The six beats** (`Support/WelcomeLoopBeat`, captions `onb.welcome.loop.caption.*`): 0 to 2.5 s the client taps
  10:00 on her booking page and the time flies into the agenda's free box, which becomes the booking with the link's
  icon; 2.5 to 5 s the agenda row becomes the client's record and the "Latex" ticked on the health form flies in as the
  coral allergy flag; 5 to 7.5 s the client signs the consent with a finger and the signature shrinks into Documents
  ("Signed · today"); 7.5 to 10.5 s the client's phone becomes the camera, which lines the after up with the before (a
  faint before over the live picture), a tap and a soft flash, then the before and after of an illustrated cheek
  (before soft freckles and light brown sun spots, after smooth and even; no face, nothing red; "Illustration" tag;
  Before and After on opaque labels) with the divider drawing itself and sweeping; 10.5 to 13 s the follow-up row's
  send button opens the client's WhatsApp with the message ready, one tap and it is sent; 13 to 15 s the complete
  record gets the mark and a sheen, and folds back into the agenda. Captions follow LANG-01: en "Clients book on their own", "Clients come
  back" (the plural, as in the Calendar's link card), pt-BR "O cliente agenda sozinho", "O cliente retorna" (the owner's words).
- **How it is built:** pure SwiftUI drawing, no video. One clock (`WelcomeLoopViewModel` / `WelcomeLoopClock`) for
  the stage and the caption; one track per piece (`Support/WelcomeLoopTracks`, the canvas's keyframes and curves:
  `ease`, `soft` only on the flag, the check and the mark), places in `Support/WelcomeLoopGeometry` (a 350 x 452
  design stage laid out at its real size with a unit, not scaled as a picture), the cheek drawn with `Canvas`
  (`WelcomeLoopSkin`). Stage colors in `WelcomeLoopPalette`, its fixed-size type in `WelcomeLoopTypography` (a
  picture: it does not follow Dynamic Type; the caption and the headline do). Sample words are catalog keys
  `onb.welcome.loop.sample.*`, dates and times from `Formatters`.
- **Fit:** the stage takes the height left by the caption, mark and headline, up to its natural size, never below
  200 pt; past that the column scrolls (`WelcomeFit`, `WelcomeColumnLayout`, `WelcomeFitTests` in every
  localization on a 390 x 844 iPhone and an iPhone SE, Bold Text included). The stage fades into the page at its
  bottom edge.
- **Motion and battery:** moving at most 60 frames a second; six stills (each beat's main moment) that change with a
  0.2 s crossfade with Reduce Motion, Prefer Cross-Fade Transitions or Low Power Mode; the clock stops when the
  screen is not in front, the app is not active, in pictures and in UI tests (`-uiAnimate` plays it), and keeps its
  place when paused. No capture flash with Dim Flashing Lights.
- **Accessibility:** the stage is hidden; the caption row is one element (`welcome.loop`) whose label is the loop's
  summary (`onb.welcome.loop.summary`), then the pause button ("Pause the animation" / "Play the animation",
  WCAG 2.2.2), then the headline (a header) and the buttons. Right to left mirrors the stage (every place and move),
  the caption and the row; the lockup stays left to right. Contrast: the caption and headline are `ink` on the
  brand mist's worst point (`MistContrastTests`), the stage's pairs and the words on the picture over the lightest
  skin (`WelcomeLoopContrastTests`); every still with its caption in `WelcomeLoopSnapshotTests`.

### Calendar tab (CAL-1, D118, owner approved the canvas 2026-11-28, `docs/agent-notes/w5-cal.md`)

One screen, native skeleton, the brand on top. From top to bottom:

- **Title and month.** The large title "Calendar" (`inlineLarge`, sharing its row with the toolbar) with the month
  and year right under it, the first line of the header (`CalendarMonthButton`, `metaStrong` in `accent`, a 44 pt
  target that reaches up under the title). Not the navigation bar's large subtitle (`.largeSubtitle`): with one, the
  iPhone SE's bar pushed the title up into the status bar (review screenshots); `.subtitle` does not show beside an
  inline-large title. A tap opens the system's month calendar (`DatePicker` `.graphical`, business zone and
  calendar) in a popover anchored to the month; choosing a day closes it and shows the day. Why not the compact date
  picker: it would be a second date control next to the title, and the title already names the month. VoiceOver: hint
  "Opens a calendar to choose a day", and the previous/next day (or week) actions, since no arrow buttons remain.
- **Toolbar.** "Today" (a word, disabled while today's page is shown), a fixed spacer, then ⋯ (`calendar.moreMenu`,
  VoiceOver "More actions": This week, Block time, Blocked time) and + (New appointment). The date row with its pill,
  Today and the arrows is gone.
- **Day / Week.** The native segmented control (`SegmentedChoiceRow`), unchanged.
- **Always current (D202).** No control of its own: the tab reads her booking server when it comes on screen (if
  its copy is 15 s old or more) and every 30 s while it stays in front, and the system pull-to-refresh on a day or a
  week reads it now. A visit the client moved on the web, or one her other iPhone answered, shows without a
  notification and without leaving the app.
- **Week strip** (day mode, `CalendarWeekStrip` + `CalendarStripDay`). A `PagedScroller` of weeks: swipe for the
  week before or after, the same weekday is shown (as the iPhone's Calendar). Under each date up to three 5 pt dots for
  how full the day is (`DayOccupancy`: share of booked against booked plus what still fits, `WeekSummary`'s
  numbers with the whole working day counted; one dot below 40 %, two from 40 %, three from 80 %), never one per
  client. Dots are `accent`, `ink3` on a day that is over; a day she does not work has its date in `ink2` and no
  dots. The selected day keeps the sliding fill and ring; today's number is `roseText`. VoiceOver reads the date,
  then "24 clients, almost full" (`DayBriefText.occupancy`), and offers previous/next day and week as actions.
  Seven days share the width, so a day stops growing at the first accessibility size (past it the weekdays and dates
  broke a letter per line on the iPhone SE); the weekday and the date shrink to fit one line, and a long press shows
  the day large (large content viewer, as the tab bar).
- **The day's line** (`CalendarDayLine`, `meta`): the count in `ink2`, then what is free in `ink`, one sentence
  (`DayBrief` + `DayBriefText`): "4 clients today · free 16:00–18:00"; two stretches listed, three or more "3 free
  slots, first at 9:00"; "fully booked"; a past day the count only (today too, once what is left of her hours holds no visit); a day off "Day off" (with visits "1 client · day
  off"); nothing booked "Nothing booked yet · free all day". The count is her own word (`ClientTerm.countText`).
  VoiceOver reads it with the language's pause instead of the dot. A long line wraps between stretches, never at a
  stretch's dash (`DayBriefText.unbroken`, word joiners).
- **The pages** (`CalendarPager` over `PagedScroller`): each day (or week) is a page with its own vertical scroll, so
  the two axes never fight. The header above never moves; at accessibility sizes it sits at the top of each page
  instead (the strip then does not swipe: one swipe on one thing).
- **Free time** (`FreeTimeBlock`): each free stretch of `FreeWindows` (the booking page's rule: her shortest active
  service, hours, breaks, blocks, the time between clients with the 30 minutes of a home visit, extra and processing
  time; from now on today) is a dashed outline (1.5 pt, dash 6/4, `ink3`, ≥ 3:1 on `bg`), "Free · 16:00–18:00" in
  `meta` `ink2`; a wholly free day says "Free all day / Tap a time to book it." at its top, centred (in the middle
  of nine hours it sat under the tab bar). A tap opens New appointment on that day at the bookable start under the
  finger. VoiceOver: "Free, 16:00 to 18:00", hint "Add an
  appointment at 16:00"; the **Free slots** rotor stops on each block. At accessibility sizes the list shows the same
  stretches as dashed rows.
- **"Remember"** (`RememberChip`, `caption`, `roseDeepText` on `roseDeepWash`): on a visit whose client's last
  finished visit left a "Remember next time" note (`AppointmentRecords.rememberToday`, read by
  `VisitRemindersReader`, the same rule as Before you start). An organizer's mark, never clinical; the note stays on
  the iPhone and VoiceOver reads it after the visit ("…, Remember, Lighter pressure near the eyes").
- **Empty working day**: "Fill this day" card (`CalendarLinkCard`, `belloCard`, `IconTile` with the link
  symbol) above the dashed whole-day block. Send link (secondary) opens the share sheet with her link and her share
  message (`ShareTexts(profile:link:)`); while her page is not online the card says so and offers Open Booking page.
- **Day off** (`CalendarDayOffView`): never green: the neutral drawing of an empty state (moon), or an agenda `IconTile` in the small card, "Your day off" (a
  weekday she does not work) or "You're closed this day" (a date she closed), "Clients can't book this day from your
  link.", Book anyway (secondary, her first working time or 9:00; as wide as its words until they do not fit, then
  the page's width) and Change working days / Change days off (link, More › Availability). No empty grid. With visits on that day it shrinks to a card above them.
- **States**: loading is the three skeletons per page (`CalendarSkeleton`; the weeks on each side are read with the
  one shown, so a swipe rarely meets it); error is the `ErrorNotice` with Try again; the week keeps "No appointments
  this week" and "Prefer a larger view? Open the day view.".

### Services by category, onboarding (WP4, D180, D181, 2026-12-05, `docs/plans/services-categories-2026-12.md` §7)
- **1.3 Profession: 13 tiles.** Esthetician, Hair stylist, Lash and brow artist (id `lash` kept), Nail artist, Makeup
  artist, Tattoo and PMU artist, Barber, Massage therapist, Waxing specialist, Braider, Aesthetic injector, Foot care
  specialist, Other (always last). Each tile names the person (D180); where the language genders the title, both forms
  show, feminine first in pt-BR ("Cabeleireira(o)"). New icons: `drop.degreesign` (waxing), `comb` (braids),
  `syringe` (injectables), `shoe` (foot care), outline like the rest. Two columns while every word fits; the grid
  scrolls above Continue when the 13 do not fit the screen.
- **1.4 Your services: blocks by category** (canvas servicos-2026-12, "Seus serviços, no começo"). Each profession has
  ready-made categories (catalog `categories`; Esthetician: Face, Body, Hair removal). Its suggestions show under them,
  in the profession's order of categories and the country's order inside each. A category with no suggestion is not
  shown, so it is never created. One category alone has no heading (Other). With two professions or more, the
  profession's name (`SectionHeader`, inline) comes first and the category headings (`metaStrong`, `ink2`)
  under it. The rule is `OnboardingCategoryBlocks`. A chosen suggestion is saved in its category's name.
- **1.4 and 1.5 ask no value (canvas servicos-editor-2026-12 O1, O3; D259).** Picking is one tap and nothing warns:
  no chip, no amber. A row's line is the time (or "6 options"), never a price. One calm `FooterNote` (no icon) ends the
  list above Continue: "You can adjust prices and details later, in Services." (`onb.services.laterNote`). The
  service sheet (add, or the pencil) asks only name and duration (one `ListCard`) and the category, the service
  editor's `ChoiceLink` pushing the shared `ChoiceListView` ("New category" in the same system alert, "None", then
  the categories of her setup: `OnboardingServiceList.categories`). Its one action, Add or Save, is the toolbar's
  `ToolbarConfirmButton`; Back to the suggestion and Remove service stay under the footnote "You can adjust the
  price, follow-up, photos and aftercare later, in Services." (`onb.service.laterNote`). A suggestion keeps its own
  follow-up and photos and starts with aftercare off; her own service takes the defaults of a new one (follow-up 4
  weeks, photos and aftercare on). Every service is saved in "Show" with no value, so it waits off her page until she
  sets one in Services (D256).
- **New suggestions:** body (lymphatic drainage, body-shaping massage, body scrub or radiofrequency) and hair removal
  (waxing, laser) for estheticians; brows (shaping, henna, lamination, tint, lash and brow combo) for lash artists;
  smoothing and reconstruction in Brazil for hair; body-shaping massage for massage in the Latin markets and Turkey.
  New professions have their own lists by country. Injectables only organize her own records: no text advises.
- **Options inside a suggestion (phase B, D183):** some suggestions start with their options, each with its own time:
  areas (waxing, laser, body radiofrequency, anti-wrinkle, fillers), hair or braid lengths, session lengths (massage,
  lymphatic drainage, foot care) and how many nails (ingrown nail, nail reconstruction). Brow shaping with henna is an
  option of brow shaping. The row's line says "6 options" (`onb.services.options`) instead of the minutes. Option
  names live in `service-names-*.json` `options`; the saved service gets each option with its own id and order.

### Services list and editor (D256-D262, canvas `servicos-editor-2026-12`, 2026-12-10)

- **6.1 list (L1-L14)**: one native `List` (inset grouped) over the mist. The corner holds one native "Add" menu
  (`services.addButton`): New service, New package (once she has a service), New add-on (with a subtitle), New
  category (`services.add.service`, `.package`, `.addOn`, `.category`). It replaced Edit and "+". Reorder is in each
  row's long-press menu (`services.reorderAction`, after Move up/down and before the swipe's twins); while reordering the
  corner shows Done (`services.doneButton`) and nothing else.
- **Blocks**: her categories in her order, then no category, then packages, then add-ons. Titles show with more than one
  block (D181). Each of her categories has a "···" native menu (`ServiceBlockHeader`, `services.blockMenu.<block id>`):
  New service here, Rename, Move up, Move down, Delete category (the C4 dialog). The same actions are named actions of the
  heading for VoiceOver. A category with no service is its own block with "No services yet" and Add service (L12,
  `services.emptyCategory.addButton.<key>`). With one category, rename and delete live in the form's Category list (C5).
  The Categories screen is gone.
- **Rows** (`ServiceRow`, at most three lines): the name, then "30 min · $60" from `ServicePriceLine`, then either the
  amber "No price" chip (`StatusChip.valueMissing`, when `ServiceValue.isMissing`) or a grey "Switched off" line. There are no
  badges. A row with the chip opens the form with the price field in focus (E3, `ServiceEditorMode.opening`).
- **Add-ons block** (last): rows read "Henna · +15 min · +$25 · with Brows" (`AddOnLine`, `AddOnRow`). The 30-add-on note
  goes under the block title. Each row opens the add-on form (A1); D363's swipes (`swipeRowActions`): the trailing swipe edits
  (`services.editAction.<id>`, `addOns.editAction.<id>`) or deletes it, the leading one switches it off or on, the long
  press holds the moves and all of them. In a long-press menu Delete is the last item; in a swipe it keeps the edge, for services and add-ons. The Add-ons screen is gone; the Products row lives only in More.
- **Invitation (L3)**: while two or more switched-on services wait for a value, a card on top says "Your services came
  with the basics" with "Set prices" (`services.invitation.setPricesButton`), which opens the Set prices sheet over the list. With one left, its row's chip says it alone.
- **Price card (E1-E8, P1, `Screens/Shared/Pricing/PriceCard`)**: one card for services, packages and options. It holds
  Price (prompt "$0" in her currency; the chip beside it while it waits), then "How it shows on your page" (Show price,
  From, On request, Don't show; `.priceModeMenu`), then the live line "Clients see: …" (`.priceLine`,
  `PriceCardRules`). An empty value in a shown mode says the page leaves the service out until it has one. With On
  request or Don't show the label reads "Price · just for you (optional)" and the value is never sent. Errors stay inside
  the card. With options the value is the cheapest option's, read-only, and the menu has no "Show price" (E7).
- **6.2 form**: name; the price card; length and category; Options and Extra time only when the service has them or she
  adds them from "Add to service" (each with Remove); Suggested; "Follow-up and care" (follow-up, photos, patch test,
  Contraindications as a row value "A, B +2"). Save sits in the corner (`ToolbarConfirmButton`). Cancel with changes asks
  natively (E14). Deleting a service with future visits offers "Switch off instead" (E16, `<id>.switchOff`). The
  package form (P1/P2) and the add-on form (A1, with its "On your page" line) follow the same pattern.
- **Choosers (N1)**: the service chooser shows her own price words: a value kept under "Don't show" shows, a service
  with no value shows only its time, and it never warns about price.

### Send form and link status (FORMS-B, D132, `Screens/Shared/FormLink/`)

**D220 (2026-12-09):** from Forms the sheet asks only "Who is it for?" (`FormSendClientStep`, with the line saying her chat opens) and picking her sends at once; from the record there is no "To"/"Change" row (`FormSendContext`). Once her chat opened, or she shared, the sheet closes: the link's status shows only while the share sheet is up, for a link already open, or when opened from a link.

- **Entry:** the record's ⋯ menu "Send form" (`RecordSheet.sendForm`), one sheet for the health form and her own
  forms. The same `FormSendSheet(clientID:linkID:)` opens from Documents and, with `linkID`, from the line of a shared
  link in History (`FormLinkService.status(for:)`, D161).
- **Choosing** (D163, F4): on the client's mist, one card with "To" and "Form", each with Change
  (`FormSendTargetCard`). From the record the form is a list instead (`FormSendRow`, `ChoiceMark`; a "Pro" pill with a
  lock). D188 A4: "Recently sent" (`formSend.recent`, up to three, by the last link made for her clients) above "Other forms" (`formSend.all`); the form just made stays first there. Last, "Or create one now" with Blank and From a template
  (`formSend.create.blank`, `formSend.create.template`): the builder opens over the sheet and the saved form comes back
  chosen. The send binds no visit yet (the link has no visit in the contract). What stops a link is said under it. Then the message the client gets (`MessageBubble`,
  with no address until there is one), how long the link lasts, and the line that says who can read the answers. The
  send button in the floating bar ("Open in WhatsApp" / "Send by SMS", D179; "Share link" when she has no number)
  makes the link and opens the client's chat with it in one touch; a link that was already open is only
  shown, so the same message never goes twice by itself. Offline the button is "Try again" and nothing is promised for
  later. A form she cannot send opens the Pro sheet, never a dead button.
- **Link status** (D163, F4): the client's photo and serif name, the form and the state; the history as a line
  (`FormLinkStepsList` on `TimelineRow`: done in the forms color, what is waited for in orange, later hollow, ended
  quiet); the message with its address (no "https://", left-to-right in RTL, selectable) and Copy, over the line before
  she sends it and under it after. Bottom: the send button (`ClientSendControls`: her chat, "Another way" with the other
  chat app and "Share link" / "Share again"). The history says "Shared on WhatsApp", "Shared by SMS", "Shared" or
  "Copied". The ⋯ menu has Copy and "Turn off link" (asks first). Expired is an empty state with "Create another link". After an answer or when turned off, "See answer"
  and "Send another form". The footnote says Bello Hub cannot know if it was delivered or read.
- **States:** loading (`ListLoadingView`), client gone (`EmptyState`), client not read (`EmptyState` with Try again,
  `formSend.failed`, never "gone"), her forms not read (`ErrorNotice` with Try again over the list, `formSend.formsError`),
  the form she came with not offered (warning notice `formSend.notOffered`, nothing chosen and every form listed; another
  one is never chosen for her), no form to send (info notice), server error in
  place (`StatusLine` attention tone, never a client's name; also a share this iPhone could not note), link gone on another iPhone (`EmptyState`). Toasts: "Message and link
  copied",
  "Link cancelled".
- **Client page** (`web/src/routes/form/`, Cl-10 in `docs/flows/client-web.md`): intro, one question per step,
  review with Change, Send with the shared busy `Button`, done page; never a result. The browser's Back goes to the
  step before. Leaving with answers written opens a sheet ("Keep answering" primary, "Leave" neutral with the coral
  label). A link that ends meanwhile shows the words of its end, the answers in the review's list with "Copy answers",
  and the way to the professional. Her words sit in `<bdi dir="auto">`.

### Post editor (POST-1, D143j-l, 2026-12-02, `design/prototype/camera-2026-12`)

A full-screen cover with the close button and the title "Post". From top to bottom: the post, the templates, the format,
Hide face, the signature card, the permission box. Share and Save are pinned at the foot. The page scrolls at every text
size, so nothing is cut. The editor follows light and dark; the post never does.

- **The post** is one view, `PostCanvasView`, drawn at its real size (1080 px wide). The preview scales it down and the
  shared JPEG is the same view, so she publishes what she sees. Frames come from `PostLayout`; right to left mirrors
  them all, so "before" stays where reading starts, and the mark goes to the end of the reading direction.
- **Format** (D143p): Square, Feed, Story, in that order; the editor opens on Square. The template strip draws every
  template in 4:5 whatever the format (Story in 9:16): the drawings show the arrangement, and narrow ones fit a pair's
  five templates. The Story template stacks its photos only in Story; in Square and Feed they stand side by side, because
  two wide strips cut most of each photo.
- **The label of a photo**: its word in capitals (31 px) and, under it, the date it was taken ("Aug 12, 2026", 27 px,
  D143q), never in capitals. Both in the same ink on the same solid ground, with 34 px corners. In a photo narrower or
  shorter than 400 px (three or four sessions in a square) the label has smaller margins, so a long date fits and more of
  the photo shows.
- **Tokens of their own**: `PostPalette` (paper `F4F1EC` / `121212`, the same with every accessibility setting),
  `PostTypography` (Fraunces and DM Sans at fixed pixel sizes: no Dynamic Type, no Bold Text) and `PostMetrics`.
- **Names are never cut or split**: `PostTextFit` measures the procedure's name and hers and takes the largest size at
  which every word is whole and the lines fit.
- **Templates** (`PostTemplate`): Side by side, Split, Carousel (two pictures), Progress (up to four sessions, offered
  from three photos), Dark, Story. Story brings the 9:16 format with it and gives hers back when she leaves it; the first
  250 px of a 9:16 picture stay empty, where Instagram draws her picture and name. One photo offers Side by side, Dark
  and Story, and carries its own kind as its word.
- **Before and After** are the kinds she chose, never the dates. With one of them missing, the first and the last photo
  stand side by side, each with the word of its own kind; two "Progress" photos carry their session numbers instead.
- **Memory**: the editor opens only the photos a template can show (`PostPhotoRules.shown`), never a whole treatment.
- **Progress** puts four sessions two by two. Three stand side by side in a square, two over a wide one in the feed,
  and one under the other in a story. It says each photo's real session number
  (`PhotoPostRequest.sessionNumbers`: "Session 1, 3, 4, 6"). Without numbers it counts visits; photos of fewer than
  three visits keep their kind as the word: a post never claims sessions that did not happen.
- **Hide face** (`FaceHiding`): None, Eyes, Face, Brush. Vision searches on the iPhone; while it does a level-1 line says
  so, and when a photo has no face another says which brush to use. With Brush the post grows, a finger draws on it,
  Undo and Clear all sit under it, and the page does not scroll under the finger.
- **`TickBoxRow`** (`DesignSystem/Components`): the square box with its sentence; VoiceOver meets a switch.
  `isProminent` (a consent's ticks in client mode) sets the sentence at body size in ink.
  `PhotoPermissionRow` (`Screens/Shared/PhotoPermission`) is that box with the permission sentence, the one the post
  editor and the photo viewer both show. Ticked once and remembered for both (`DefaultsKey.photoPostPermission`, gone
  with the account). It never blocks Share.
- **Signature** (`PhotoPostSignatureCard`, D143o): one card with the Dates switch first (D143q) and the Bello Hub mark
  switch. With an @ in her profile, a switch for her name and one for her @ between them; the post carries either, both
  (two lines, the same size) or neither. Every switch is on when the editor opens. Without an @, "Add your @" ends the
  card and opens `PhotoPostHandleSheet` with Account's own field (`SocialHandleField`). An @ never breaks and reads left to right in every language.
- **Save and Share** (`PhotoPostShareBar`): Share is the primary button, Save the secondary beside it, stacked under it
  when both do not fit (`FittingRow`). Save puts the finished pictures in Photos (D143n): a spinner in the button, then
  a toast ("Saved to Photos"; a refusal with Settings; a failure with Try again; every one spoken to VoiceOver). Only
  the finished post goes there, never a photo of the record.
- **Share** (`PostShareSheet`, the system sheet without Save Image: Save beside it is the one way to Photos)
  draws each picture only when the place she chose asks for it, from the photos and not from the preview, so a
  stroke just drawn or a search still running is always in the picture. In memory, a JPEG with no metadata.
- **States**: skeletons; "No photos to post"; "Couldn't open the photos. Try again." with the button; a level-1 line when only
  some opened; a toast when the picture could not be made.

## Empty, loading and error states

Home, Calendar and Alerts use the shared `ScreenPhase` / `ScreenStateView` (loading skeleton, caller-defined empty
state, error with retry; precedence is one rule in `ScreenPhase`). An empty day on Home is an `EmptyState`.
Every `.centeredOnScreen()` state floats on the mist (D166), once: a screen already on the mist keeps its own; the black
camera and the storage screen stay without it. A sheet starts on its own page (`belloSheet` turns `isOnMist` off).
When the empty, missing or error state is the whole screen it sits in `CenteredScreen` (2026-11-29, owner's Proposal A for
the Clients tab): Clients (empty and error), products, tags and choice lists, Alerts and
Follow-ups with nothing to show (their notice or requests row stays on top), the waitlist with nobody waiting, block
list, Reschedule not found, booking and reschedule requests that are gone, the record, visit, client and appointment
"missing" and error states, the camera unavailable or denied, the storage screen, the photo viewers and the Calendar's day
off with nothing booked (under the day header; its `EmptyState` uses the neutral artwork, a day off being neither good nor
bad news, with "Book anyway" secondary and "Change working days" tertiary). Services keeps its
empty state inline, on the mist it always has (D262). The Clients empty list (canvas Cv-B "CL-02") offers its ways to
start as one card of rows (`EmptyStateAction.choice`, drawn as `SettingsRow`s): "Import clients" with the "Fastest"
badge, "Add client" (both with her term), then "Share your link" when she has a booking link; under the card, "We only
read the contacts you choose." While it is empty the toolbar shows only the +.
The treatment flow, record history, incident and export define their own states (failed, missing, empty, saved). The Locked screen has an error state (`InlineNotice`): the face did not match, or this
phone has no key for her records. A vault that cannot be opened shows `StorageUnavailableView` and never offers to
erase anything. Each screen that loads data defines all three before it ships: a loading
state (`Skeleton`), an empty state with the next action (`EmptyState`), and an error state with a retry. Clients, the client profile, health and consent, tags and record fields (S4) have all three; their
errors keep what is on screen and offer "Try again". Offline
is a normal state: a status line informs and never blocks (`SyncNoticeLine`, D125). S10: Plan (checking, none, active renews or ends,
grace; offers skeleton; store error with retry; purchased, restored, nothing to restore, pending, failed notices),
Export (idle, preparing, ready, error), Delete account
(offer, confirm, deleting, done per outcome, error), Notifications (ask, denied, granted), iPhone Calendar (off,
on, denied in Settings; no "coming soon" row since D83). D55: the consent list has an empty text inside its card; a document
that cannot be read or is above 10 MB shows an error in the sheet. Client records (2026-10-12): the record has empty
lines per section (no visits, no photos, no documents), Visit details have loading, missing and error states, the
visit form says when a draft is not saved and offers a retry, Organize photos and the client picker have empty
states, Personalization has an empty line per list and an error alert for a duplicate or a failed save.

## Accessibility

- Icon-only buttons have `accessibilityLabel`. Cards combine their children into one element. Touch targets are at least 44×44 pt.
  A text button answers in its frame, not in its line of text: the `frame(minWidth: Spacing.touchTarget, minHeight:
  Spacing.touchTarget)` and a `contentShape` go on the label, inside the button (w5-axf2: "Edit", "Book", "Clear",
  "Select all", the Plan's legal links). The treatment flow and the camera hold every control to 56 pt
  (`Spacing.gloveTarget`, `.controlSize(.large)` on the flow; `ReachSize.glove` in its audit). Menus are `MenuRow`s.
- Every string is localized (`SupportFiles/Localizable.xcstrings`, source language `en`, fourteen localizations, see
  `docs/07-LOCALIZATION.md`). Strings no native has read are `needs_review`.
- Check light and dark, Dynamic Type to AX5, Increase Contrast, Reduce Motion and right-to-left before a feature is done.
- `LocalizationScreenshotUITests` (Full plan) renders the key screens in all fourteen localizations at the default size
  with no clipped text, checks Arabic mirroring (first tab and back button on the right) and runs a double-length
  pseudolanguage; with `TEST_RUNNER_SCREENSHOT_DIR` it saves `<localization>-<screen>.png` for native readers.
- Contrast: text 4.5:1, UI parts 3:1, measured by tests, never `.opacity` on text; with Increase Contrast 7:1 and 4.5:1.
- Display and motion settings (w5-axd, accessibility-excellence.md section 2.2 and 2.3). Each has a DEBUG hook so UI
  tests can switch it (`AccessibilitySettingsUITests`), read through `EnvironmentValues` so the system setting and the
  hook both count (`AccessibilityOverrides`):
  - **Bold Text** (`-uiBoldText`): the bundled fonts step up a weight (Typography above).
  - **Show Borders** (iOS 26's name for Button Shapes; `-uiButtonShapes`, `showsButtonShapes`): `belloTertiary` and
    `belloLink` are underlined; the glass levels draw their own shapes. Text links are `belloLink` (BTN-1), which
    answers on 44 x 44 pt or more with a `contentShape`, so the old `.plainLinkTarget()` and `.buttonShapeOutline()`
    helpers for hand-built plain links are gone.
  - **Reduce Transparency** (`-uiReduceTransparency`, `reducesTransparency`): the glass button levels turn into
    opaque fills (Buttons above).
  - **Differentiate Without Color** (`-uiDifferentiateWithoutColor`, `differentiatesWithoutColor`): `StatusChip` swaps
    its dot for the status symbol (`StatusStyle.symbol`: confirmed `checkmark.circle`, pending `clock`, next up
    `arrow.forward.circle`, completed `checkmark`, attention `exclamationmark.triangle`), a selected chip gets a check
    before its label, and a visit block in the calendar shows its status symbol. Selected days and options already
    carry a ring or a check.
  - **Prefer Cross-Fade Transitions** (`-uiCrossFade`) and **Dim Flashing Lights** (`-uiDimFlashing`): docs/09 section 6.
  - **Smart Invert**: client photos (`DataImage`, so thumbnails, the viewer and before and after), the camera preview,
    avatars and the brand mark ignore it.
  - **Assistive Access**: `UISupportsFullScreenInAssistiveAccess` (Config/App-Info.plist); no dedicated scene.
- Composed VoiceOver labels are built with `SpokenLabel.join(_:locale:)` (Models/Locale): the locale's list separator,
  no " · " and no bidi isolate marks, durations spelled out by `Formatters.spokenDuration(minutes:)`. A visible line
  with " · " is `Text(spoken:locale:)` (or `Text(verbatim:spokenAs:locale:)` when the spoken parts differ, such as a
  wide duration; `Screens/Shared/Accessibility/Text+Spoken.swift`): it shows the dot and reads the clean label, so a
  combined card reads clean too. The audit fails on "·" and isolate marks in a label (`label.separator`,
  `label.isolateMarks`), on every screen. A navigation title takes `LocalizedStringResource.barTitle(in:)`: the bar
  ignores a spoken label. SwiftLint `dotted_verbatim_text` stops a new `Text(verbatim:)` with a dot.
- **VoiceOver rotors (w5-axv, accessibility-excellence §3 item 1)**: `View.rotors(_:in:locale:)` with
  `View.rotorStop(_:)` on each target (`Screens/Shared/Accessibility/`); the entries come from pure builders in each
  feature's `Support/`. Calendar day: **Appointments** and **Free slots** (the day's free stretches from now on, stops on
  each dashed block, D118). Week grid, day and week lists, Home: **Appointments** (Home: the next visit, then the rest of today;
  the week says each stop's day). Alerts: **Waiting for you** (refused moves, overlaps, booking and reschedule
  requests, "Is this {client}?", booking activity, tried to book, mailbox copy, deletion and unmatched items, visits to close,
  records to finish). Clients: **Allergies** and **Cancels
  often**; a client's record: **History** (the last visit, then every line newest first; lazy once it has more than 40
  lines, `RecordTimelineGroup.isLong`, built at once below that); these two are lazy lists, so they use `View.lazyRotor` (stop ids = row ids, VoiceOver scrolls to rows not drawn yet). A rotor with no stop is
  not offered.
- **Calendar reading order (§3 item 2)**: the day timeline reads hour rows, breaks and blocks, and visits in time order
  (`CalendarReadingOrder`, `accessibilitySortPriority` inside a `.contain` container; at the same minute the visit,
  then the band, then the hour row). The week grid reads a day's heading, then its column, then the next day; the
  heading says "Thursday, November 26, 3 appointments, 2 free hours" (free hours only when there are some).
- **Selectable text**: the legal notices and a client's note on a booking or reschedule request have
  `.textSelection(.enabled)`. Her private note on a visit and Before you start (the important note, "remember today",
  the last visit's record text) are not selectable: the pasteboard never holds clinical or private text (docs/06
  §4.4, SEC-32); Speak Screen still reads them.
- **Motor and voice (w5-axm, accessibility-excellence.md section 2.1):**
  - **Reorder without dragging** (WCAG 2.5.7): every reorderable list (Services, Add-ons, Tags, Record fields,
    a field's Options, Personalization, Client knowledge) gives each row `.reorderActions(index:count:move:)`
    (`DesignSystem/Accessibility/ReorderActions`, pure `ReorderStep`): Move up, Move down and, from three rows, Move to
    top in the row's long-press menu, before the row's own actions (disabled where they do nothing; identifiers
    `reorder.moveUp`, `.moveDown`, `.moveToTop`), and the same steps as named accessibility actions (VoiceOver
    actions, Switch Control, Voice Control). A row that is a text field (Client knowledge) gets only the named actions:
    a long press there places the cursor. The drag handle in Edit stays.
  - **Swipe twins**: every swipe action is also in the row's long-press menu (`.contextMenu`, or `.reorderActions`'s
    menu), with the same identifier. `scripts/check-accessibility.sh` fails a file with `.onMove` and no reorder actions,
    or `.swipeActions` with no menu or named action.
  - **Keyboard**: a sheet's toolbar Cancel / Close answers Escape (`.keyboardShortcut(.cancelAction)`, also the
    `SheetHeader` close button) and its Save / Add / Done answers Return (`.defaultAction`); a text field keeps its own
    Return.
  - **Voice Control names** (P4): a control's spoken name starts with its visible text (`MenuRow`: title then value).
    An icon button whose name is long also answers a short word through `accessibilityInputLabels`: "Add" on the +
    of Services, Add-ons, Products and the treatment flow's products, "More" on the ⋯ menus of a visit and a session
    plan and on a follow-up, "Remove" on a guest's remove.
  - **The lock keeps what is open** (WCAG 2.2.5): a lock while the app is open (the time lock or Lock now) shows Locked
    in a window of its own above everything (`Screens/Main/Support/LockCoverPresenter`); the app under it, open
    sheets and what she typed included, is not built again, and it is hidden from VoiceOver and takes no touch, focus
    or key until she unlocks. A cold launch still shows Locked as its own stage. The vault keys leave memory at the lock
    as before. Leaving the app from the Locked screen lets the app under it go: Face ID then opens it built again
    (SEC-2, docs/06 section 4.4).
  - Sign in at the accessibility sizes shows the mark alone (named "Bello Hub"), not the fixed-size wordmark (F2-04);
    the region menu on About you has no flags (F2-10); the first service's Service and Duration menus are `MenuRow`s
    (F2-09).
- **Toasts (w5-toast1, D76):** one at a time near the bottom (96 pt from the bottom of the screen, above the tab bar; 118 pt in a sheet, above its one button; 16 pt above the keyboard: `ToastPlacement`, D147), drawn by the topmost `ToastHost` (the root under
  the privacy cover, then sheets and covers with `.toastHost(inPresentation: true)`); cleared on background, lock and
  sign-out. Every toast is announced with high priority ("Archived, Undo"); focus is never moved to it. Times
  (`ToastTiming`): 3 s, a problem 4.5 s, with a button 6 s, +1.5 s past 60 characters, with VoiceOver and a button at
  least 12 s and stopped while VoiceOver focus is on it, with Switch Control and a button until dismissed, working up
  to 60 s, `-uiToastHold` 60 s. A button is never the only way to do what it offers (WCAG 2.2.1). One result
  vocabulary (`FeedbackKind`): saved, sent, waiting and undone play `.success`, needs attention `.warning`, failed
  `.error`. A toast never names a client or shows record content; `toast.*` keys take counts only
  (`ToastStringsTests`).

### Clients, Home, Alerts and settings, wave 5 (w5-japp2, 2026-11-26, `docs/agent-notes/w5-japp2.md`)

- **Free registrations (FT-12)**: a compact line at the top of Clients ("7 of 10 free registrations used" with "See
  plans", `.belloTertiary`; `clients.registrationLine`) from the first registration until there is a plan; a Home card
  (`HomeRegistrationCard`, `home.registrationCard`) when 3 or fewer are left ("2 free registrations left") and when
  all are used, with See plans and Not now (`.belloQuietLink`, D162). Not now puts it away for that count; the used-up card
  comes back after 30 days. Both open Plan as a sheet. Nothing shows with a plan or before the plan is known.
- **New clients waiting for the plan (D61, owner 2026-11-29)**: once all free registrations are used and new clients
  who booked online wait for her approval, Home's card is `HomeHeldClientsCard` (`home.heldClientsCard`) in the place
  of the used-up card: the count as its title (`home.heldClients.title`, plural), what the visits are worth in her
  currency (`home.heldClients.message.value`; `.message` with no known price), See plans (opens
  Plan), See requests (the one request, or Alerts) and Not now (`.belloLink` and `.belloQuietLink`, D162). Not now keeps it away
  until a request that was not there arrives; the used-up card does not step in. The
  count and the sum come from one pure rule (`HeldNewClients`); never a client's name. Same card as the
  registration card (`HomeOfferCard`), one offer at a time (D162). The words use her own
  term (`ClientTerm`: one key per term, `HeldClientsTexts`, like Plan's caption and the 2.10 plan notice); See
  request is singular when it opens the one request. Prices in Arabic keep a Latin symbol in its order ("R$ ٢٤٠", never "$R"):
  `Formatters.money` isolates it left to right, and the booking site's `Formatter.money` does the same.
- **Check-ins (FT-10)**: Mark as handled asks first (confirmation dialog): Keep in the record, Delete without keeping
  (destructive) or Cancel; with no client, Delete. Kept, the check-in is listed in the record's History
  (as a line of the timeline, `RecordEventRow`, D161) with its date, feeling and the client's words; the photo is
  a private photo of the visit. Log a reaction opens the reaction note with the client's words and the time they were
  sent. A failed keep is an alert; the card stays.
- **Message sheet (FT-05)**: for a client who cannot book online (stopped, or the no-show limit under Pause online
  booking) an info notice "{name} cannot book online right now" with the reason, and "Start the count again" (or
  "Allow online booking again", `.belloSecondary`) behind the No-show history confirmation; the text goes without the
  booking page until then (`clientMessage.paused`).
- **To reach out (FT-06)**: a reaction note with Follow up on is a row ("Reaction note from {day}. You asked to follow up
  with the client.") under After visits, with "Open the note" (no message line, no Later). The check-in reminder opens
  that note over the client's record.
- **Booking activity (FT-07, FT-08)**: a client's move reads "{old day, time} → {new}" when the iPhone knew the old
  start; a move then a confirmation reads Confirmed. A booking made at the no-show limit reads "{name} booked online after
  reaching your no-show limit" with Start the count again (No-show history). A new section **Tried to book**
  (`BookingAttemptSection`, `alerts.attempt.<id>`): a paused client's try with the service and time wanted, the reason
  and the tries; Message, Start the count again / Allow online booking again, Done.
- **Services (FT-09)**: the delete dialog also says how many people on the waitlist asked for the service.
  **Availability**: a new break over a booked visit opens the closing-hours review like a shorter day.
- **Follow-ups (FT-11)**: Check in after a visit opens the message with Aftercare picked; the requests line opens the
  one request itself. A missing client record offers Go back.
- **Export all (FT-02)**: the archive has `treatment_plans.csv` (client, plan, service, sessions done, sessions,
  every, started, how it ended, end date, notes), after `reactions.csv`.
- **From your clients, D82 (SEC-03, SEC-04)**: a health form, check-in or data request that matches a client only by
  the booking's phone or an older form's name says "Looks like {name}. Only the phone number or the name matches:
  check it's the right client first." with **It's {name}** (`.belloSecondary`, `alerts.mailbox.<id>.confirmClient`) and
  Choose the client (`.belloTertiary`) side by side (`MailboxLikelyClient`); nothing is filed before. A data request
  whose typed number is neither the client's nor the booking's reads "This number doesn't match the one on file, so
  nothing can be sent or deleted from here." with Mark as handled only. Tell writes to the number on file.
- **Is this {client}? (D82, SEC-05)**: a link booking whose phone was not proven and is the number of a client she
  already had is an agenda card at the top of the booking news (`UnprovenBookingsCard`, `alerts.identity.<bookingID>`):
  "{typed name} booked {service}, {day, time}, with the phone number of {client} but didn't confirm the number.
  Until you answer, nothing sent through this booking is filed in that record." **Yes, it's {client}** (`.belloSecondary`, `.yes`) and
  **No, somebody else** (`.belloTertiary`, `.no`, moves the visit to a new client from what was typed); a failed save
  is an alert. Not counted in the badge.
- No new tokens or components.

### Toasts on Inbox, Home, Alerts and Quick access (w5-ts4, TS-04, `docs/agent-notes/w5-ts4.md`)

- **2.10 and 2.11:** the wordless seal on Approve and Accept is gone. When her answer reaches the server the outcome
  notice shows it and VoiceOver hears it with the success haptic (`RequestOutcomeAnnouncement`): "Approved · the
  client gets an email", "Declined · …", "Visit moved · …", and without the e-mail when the client gave none. A time
  that passed while the Suggest sheet was open says "That time has passed. Choose a later one." in the sheet. A failed
  local count reset is a problem toast with Try again. "Message" with no WhatsApp is a problem toast.
- **2.9 Waitlist:** Offer is announced ("Time offered", the row says Offered until); a failed offer is a problem toast
  with Try again (the list's error line is gone; the chosen-time sheet keeps its own, because it stays open). Offer to
  everyone ends with one sent toast ("Offered to 2 people"). The chosen-time sheet closes only once the server held
  the time, then a sent toast lands on 2.9 (`showOnReturn`, the sheet is a toast host). Send says "Chat opened" to
  VoiceOver only when a chat opened; the share card alone leaves Send as Send. Remove is a done toast ("Removed from
  the waitlist"), a removal refused for good a problem toast, and no longer the request screens' error line.
- **Alerts:** Mark all as seen is a done toast with Undo (the seen marks go back). Mark as handled says "Marked as
  handled" (a data request "Moved to answered requests"; kept in the record "Kept in the record"), a dismissed item
  "Removed"; an acknowledgement refused for good is a problem toast and the item comes back. A form put into a record
  says "Added to the record"; a client chosen for an item that went says "Couldn't attach it". Deleting a data
  request's data and Tell are announced; "told" is noted only once WhatsApp opened.
- **Home and Quick access:** a no to notifications is a problem toast with Settings (Home's offer and the booking
  page's offer); hours that could not be read are an `ActionLine` with Try again in the place under the greeting
  (`home.hoursError`, D125). The time-zone notice's "Use my iPhone's time zone" ends with "Time zone changed". Copy link is announced with the success haptic;
  Go online is announced, a failure is a problem toast with Try again; booking settings that could not be read are an
  `ErrorNotice` over the link card (`home.quickAccess.loadError`). Quick access is a toast host.
- **Paywall:** closing by itself after a purchase or a restore shows "Plan active" on the screen beneath.

### Toasts in Clients, follow-ups, health and products, wave 5 (w5-ts3, 2026-11-26, `docs/agent-notes/w5-ts3.md`)

- **Follow-ups (2.7)**: the seal is gone. Later "Set aside", Dismiss "Removed from the list" and "I sent it" (a message
  the queue keeps) toast with **Undo** (6 s, 12 s with VoiceOver; Bring back in Set aside stays); Undo is announced
  "Back in the list". A reminder's "I sent it" toasts only after the mark is saved, and a failure is a problem toast
  with Try again. Mark as done says "Marked as done" or a problem. Chats or notes that could not be read show an
  `ErrorNotice` with Try again (`followUps.refreshError`). The menu items have ids `followUps.later|dismiss|finish.<occurrence>`.
- **Client form (4.2, 4.3)**: the words are `ClientFormFeedback`. Edit Save: "Saved"; with an online-booking change
  "Saved · your booking page follows" (sent) or, while the outbound queue waits for the network, "Saved · it goes out
  when you're online" (waiting). Archive: "Archived" with Undo (Restore in Archived stays). Restore: "Restored". A field
  with a problem (maybe scrolled away) on Save, Archive or Restore: "Check the fields marked in red". New client: no
  check on the Save button (the profile that opens is the result; the success haptic stays); the paywall closed without
  a plan: "Not added · choose a plan to add more"; a tag that cannot be added: a problem toast (no alert). Try again on
  the online-booking note with no phone: "Add a phone number first".
- **Delete data**: "Deleted from this iPhone" (or "Deleted here · the booking server finishes when you're online"),
  never Undo; the confirmation says when the booked appointments could not be checked; the failure alert has a message.
- **Merge**: "Profiles merged" once the sheet and the edit screen close (no Undo); a failure is a problem toast over
  the sheet. **What you know**: Done says "Saved"; "save it for next time" that fails is a problem toast. **Client
  picker**: a new client saved but not picked says "Added · pick from the list". **Message sheet**: the "WhatsApp is
  open" line is announced with the success haptic. **Import**: "Import the rest" is announced ("3 more imported").
- **Clients list**: badges whose services, marks or plans could not be read show the "Couldn't refresh" notice.
- **Health and consents (4.5)**: Saved and Deleted after the sheet closes; a photo or file the picker or importer could
  not give: "Couldn't add this file" over the sheet. The patch test sheet's Close asks before dropping typed text
  (`patch.discardButton`). **Client forms (6.14)**: Save is announced "Questions saved".
- **Products (6.4)**: "Product saved" / "Product deleted" when the editor closes; a swipe delete is announced; a closed
  vault is a problem toast.
- **Reaction notes**: a changed note says "Note saved" in its sheet; the Follow up switch is announced; Save with a
  closed vault shows the inline error.
- Sheets that raise a toast while open carry `.toastHost(inPresentation: true)`: New client, Merge, Client picker,
  Consent, Patch test, Product editor, Reaction note details.

### Toasts on entry, setup and the root, wave 5 (w5-ts6, TS-06, 2026-11-27, `docs/agent-notes/w5-ts6.md`)

- **Sign in (1.2)**: Send again ends with "New code sent" (done); a failure stays the inline error under the field.
  Send code, Verify, the steps and the country menu say nothing new (the step shows it).
- **Setup (1.2-1.10)**: the words are `OnboardingFeedback`. Turning a profession off that drops its service picks
  says "Its services removed too" with **Undo** (the draft as it was, or the profession and its picks when she
  changed something since). One tap on her own service removes it with "Service removed" and **Undo** (back in its
  place); Undo is announced "Restored". A service the rules refuse keeps the Add your service sheet open with "Couldn't
  add the service" over it (the sheet is a toast host). Go to Home that cannot save is a problem toast with Try again
  (the inline notice stays). A WhatsApp number or address that did not reach Booking page is a toast on Home, "Couldn't
  save your booking page details", with **Open** (More, Booking page); `RootViewModel` carries it across the
  stage change, which clears every other toast.
- **Storage unavailable (1.12)**: a Try again that still fails says "Still couldn't open your records"; Write to support
  with no mail app says "Couldn't open a mail app" (Locked says the same, one owner: `SupportContact.mailFailedText`).
- **Sign in again (7.11)**: "Signed in again" lands on the screen beneath once the sheet closes (the sheet is a toast
  host, so the pill waits for it).
- **Sign out (Account, Locked)**: no toast (Welcome is the result), but the confirmation adds "N changes haven't been
  sent yet. Signing out now deletes them." when her queued changes have not reached the server
  (`OutboundQueue.unsentChangeCount`, the device's own bookkeeping not counted; `SignOutWarning`).
- **Result steps**: visit Saved, Booking confirmation, Reschedule, Cancel, No-show, Block time done and removed,
  Incident saved, Export ready and shared, Import result, Ready and Account deleted keep `SuccessSeal` and post
  VoiceOver's screen-changed with their title on arrival (`View.announcesScreen`, DesignSystem/Accessibility).
- Welcome, Use phone number, the Account deleted sheet's Done, the setup's fields, Back and progress, and a tapped
  notification opening its item stay without a toast (the next screen is the result).


## Development-only Pro testing (2026-11-30)

Debug builds show an optional Pro testing switch under More > Plan, next to the existing registration-reset tool.
It grants session-only feature access without altering the verified StoreKit state or creating a purchase. It is
off by default, cleared on sign-out/account change or process restart, and absent in Release. A Debug launch with
`-devProTesting` enables it explicitly for the owner's device. UI-test launches hide it unless `-uiShowsTestReset`
is supplied. The section uses the existing ToggleRow, card, spacing and text tokens; copy is in
`Config/Locale/strings/owner-pro-testing.json` with fourteen localizations through the standard derivation.

Proposed record/forms navigation refinements and the real-link test walkthrough are in
`docs/plans/client-record-forms-usability-review.md`. They are proposals, not changes to the approved production UI.

## Canvas tracks (master build plan, W3 to W6)

Each track of `docs/plans/master-build-plan-2026-12.md` writes only inside its own block, so the tracks merge without
touching each other's lines. The shared foundation they build on is "Shared foundation (W2, D270 to D279)" under
Components.

### Track A: Booking page, policy and readiness (W3)

<!-- track A: begin. Only track A writes between these two lines. -->
- **Booking page, proposal B (D286, MR-BB1 to BB18).** Top to bottom: the link/status card with Go online (and Take
  page offline when live), the notification offer, **`PageThumbnailCard`**, then three `SettingsSection` groups and
  "What clients see". No "More options" disclosure and no autosave footer: every rule is a row with its example line
  and every control saves as she taps.
  - **`PageThumbnailCard`** (`Cards/`, data from the pure `Support/PageThumbnail`): her page in miniature on
    `belloCard`, drawn from her own data (works offline): the address pill, initials circle (`selectionFill`) with
    name and "business · profession", place, training ("title, details · +N"), up to three services (the amber
    "No price" chip for one waiting for its value), "Book appointment" (`Palette.action` capsule) and "Message
    {name} on WhatsApp" (`sunken` capsule). Each part is a plain button to the screen its row opens (address → Your
    link, name → Account, place → Where you see clients, training → Credentials, services → Services or Set prices,
    book → Availability, WhatsApp → scrolls to the field); a part the readiness rule finds missing or waiting carries
    `litOutline`. Paused: the amber pause notice (the page's own words) replaces the booking button. Under it, "See
    the whole page" (`.belloSecondary`). While loading: one `Skeleton`. At the accessibility text sizes: one row
    "See it as clients do" (globe tile) instead of the miniature (BB17).
  - **"On your page"**: the shared readiness checklist (always shown; when live with something missing, the
    attention `ActionLine` first), then `PagePartsCard`: photo switch, Training row (star tile, value "title,
    details · +N" or "Not added yet"), the WhatsApp field in place (`WhatsAppPartRow`, D288: `PhoneNumberField`,
    the live line "Clients see: a “Message {name} on WhatsApp” button for {number}.", Save / Hide as `.belloLink`)
    and "More ways to share" (QR tile). Where she works is the checklist's place row only.
  - **"How clients book"** (`HowClientsBookSection`): accepting switch (off opens the pause sheet; paused shows the
    return date, Clear / Choose a date and Open bookings again), confirm new clients, guests stepper, minimum and
    maximum notice menus with their examples, and **Cancellations and no-shows** (D285) with the value "Free up to 24
    h before · limit of 3 no-shows".
  - **"Your hours"** (`YourHoursSection`): the profession suggestion card ("Suggested for {profession}"), Availability
    row with the week summary, start-times menu and its `LiveResultLine` ("Clients see: “10:45 · 11:00 · 13:00 ·
    13:45…”"), the time between clients as a `LinkedSettingRow` ("In Availability", R11) and Keep my day compact.
  - **"What clients see"**: the sample day; after a start-times or compact-day change, the level-1 sage line
    "Updated: …" (D291), read by VoiceOver; with no hours, "Open Availability" under the words that ask for them.
- **Full-page preview sheet** (`PagePreview/PagePreviewSheet`, D289): `NavigationStack` sheet, inline title "Your
  page", Close in the cancellation slot; a `StatusLine` banner over the iOS 26 `WebView`; loading `ProgressView`;
  offline text with Try again (`.belloTertiary`); failure text with Try again (`.belloSecondary`). No address
  yet: the button opens Your link instead.
- **Cancellations and no-shows** (`Policy/BookingPolicyView`, D285): one screen with `.screenMist()`; menus,
  switches and `InlineChoiceRow`s; "What clients read" last with its footer. The appointment's "Change my rule"
  opens it scrolled to the no-shows.
- **Pause sheet**: the live line quotes the page's pause notice (`PolicyRuleText.pausedNotice`) with the date she
  picks; the primary button says "Pause".
- **Where you see clients / Ready / About** (MR-O1, O3, O4): the three places and "who sees the address" are
  `InlineChoiceList`s (no more choice cards); the area field is titled "Area you cover"; Ready says "All set to
  start" and "Your page goes online whenever you choose." over the checklist; About asks "How do clients reach you?"
  over the WhatsApp field.
- **Differs from the canvas**: no per-part "Edit" over the web preview (the page has no native bridge; the
  thumbnail's parts are the edit doors, D289); no offline line on the status card (BB16: the app has no connectivity
  source; the preview sheet says it, and the thumbnail works offline); the Availability row keeps the week summary
  instead of "days · hours · break"; no separate name and services rows (the checklist already has them).
<!-- track A: end -->

### Track B: Record setup and options (W3)

<!-- track B: begin. Only track B writes between these two lines. -->
- **What to record** (D292–D295): two tabs (About the client · After the visit), Add in the toolbar, one row per thing (`TemplateFieldRow`: name, status line "Pick one · 4 suggestions · added by you", chevron only when the row opens a sheet), the app's own things among her fields, switched-off fields in their own section. First visit: one info notice (`recordField.firstTime`) until her first change.
- **Thing sheet** (`FieldEditorSheet`, `BuiltInThingSheet`, `ThingSheet`): `ThingPreview` card on top (name + chips as on the record), name, How you answer, On the record, `SuggestionsSection` (header "Suggestions · N" with Add, rows with "Used in N records" or a "New" badge, swipe Edit and Archive (D363; `fieldEditor.editSuggestion.<word>`), long press Edit/Archive/Delete/order, Archived · N with Restore and its footer). editorToolbar (Cancel/Save in the corners), failureNotice on top. The products field lists her products (`ProductRow`) above its suggestions.
- **Visit**: Dictate is a toolbar item (mic) in the bar's corner; "Save to suggestions" (link style) under a new word; "Edit what to record" (link, with the pencil) at the end of the line, apart from New field (MR-O9, FD-50), and in each field's long press.
- **Client forms**: allergies as an `OptionCheckList` on the new-client form; failed saves as `failureNotice` with Try again.
- **Dictation** (W3 B2, D303): Listening, Organizing and Check what I understood are titled Dictate. Listening: the breathing ring (still under Reduce Motion), the time, the live words in a card, a level-1 `StatusLine` for "plenty of detail" (3 min) or "Nothing heard" (stays, same button). Organizing: the step line (`TimelineRow`), one secondary dock button "Keep my words as notes"; a failure is `ErrorNotice` with Try again inside. Review: one `ListCard`, one `ReviewRow` per field (name; value, or before → now; "New: … · just this time"; a checkbox on the trailing side, moved under the words at the accessibility sizes); "Not dictated, left empty: …" and the lock footer; the primary "Add to visit" never dims. Back on the form a dictated row reads "✦ from dictation" under its answer until she edits it.
- **Switches** (D336): the visit's own things (notes, reaction, aftercare, Come back in) have the same swipe/long-press "Switch off" as her fields and join the Off section.
- **New client** (D336, CV-CL2): Allergies is one `ChoiceLink` row under Tags ("Allergies · Latex") that pushes her allergies list to tick; her About-the-client lines under it, a `SectionHeader` "About the client" and one `TreatmentFieldInput` per line.
- **Client record** (D337): `EditWhatToRecordLink` ("Edit what to record", link style, a pencil before the words, centered under the list it ends; FD-70) under About's card opens `WhatToRecordSheet` at About the client; the visit's O9 at the end of Register visit's line is the same link (its `action` init opens the form's own sheet at After the visit; 56 pt with gloves).
<!-- track B: end -->

### Track C1: Client record, documents, answers (W4)

<!-- track C1: begin. Only track C1 writes between these two lines. -->
- **Built** (D304–D309; the rows live in the screen inventory above): Documents in two parts, Waiting and On file, with
  Add as the native menu ("From paper" on top) and Export as a quiet link (CV-DO1–DO3, DO8, A23a, F7); a kept
  paper, file or patch test opens read-only in `DocumentDetailSheet` with Edit in the corner, a consent signed by the
  client opens its signed copy (CV-DO5–DO7); one answer page `ClientAnswerView` for a health form and her own forms,
  allergies first, as the safety `InlineNotice` with Keep on record as its link (CV-RE1, RE2, FD-54); one "Keep on record" sheet (`KeepOnRecordSheet`,
  `KeepOnRecordPlaceRow`, CV-RE3); About's lists open one at a time in `AboutListSheet` (CV-SO3); "To update" on the
  health form's Usage (A19). `AboutClientHeader`, Clients/Knowledge and the ClientWhatsApp view
  and VM are gone.
- **Seeding** (`ClientRecordUITestSeeding`, W4 finish): the boards' data comes from `-uiDocuments`, `-uiHealthForms`,
  `-uiConsentByLink` and `-uiFormAnswers` on `-uiSeed clientWithHealth`; `-uiClientRecord papersSlow` /
  `papersFail` make the client's papers slow or fail to read (`ClientPapersReadTestHook`, the in-memory vault only:
  Documents' skeleton and "didn't open", CV-DO4; the answer page's, CV-RE4); `-uiVaultWrites failClient` is armed here
  too, so About's list sheet meets a failed save (CV-SO4). The capture walk is
  `PrototypeShotsUITests.testTrackC1Boards`.
- **Snapshots**: `DocumentDetailSheet` (paper, file, patch test with a reaction) and `KeepOnRecordPlaceRow` in
  `ClientDocumentsSnapshotTests`.
- **Capture pass** (W4 finish): Documents' part titles showed their raw keys (the counted key had no number); they now
  read "Waiting on the client · n" / "On file · n". The answer page's error said "Couldn't load this profile"; it now
  says "Couldn't open the answers". **Differs from the canvas:** a kept file whose copy cannot be drawn shows its name
  and Open under an empty preview; Documents' "didn't open" keeps the health wording the vault already had.
<!-- track C1: end -->

### Track C2: Appointment, before the visit, Home, Alerts (W4)

<!-- track C2: begin. Only track C2 writes between these two lines. -->
_Nothing yet._
<!-- track C2: end -->

### Track D: New appointment, reschedule, block time (W5)

<!-- track D: begin. Only track D writes between these two lines. -->
- **New appointment** (`Calendar/NewAppointment`, D316): one long page on the client's mist in the order she thinks
  (CV-NA1, CV-R9): the Client row (avatar; "Important to know: …", the one line of `ImportantToKnow`, under it), the
  service card, Date and time, the scheduling lines, then **Note for this visit** (`BelloNoteField` with the live line
  `NoteShowsInLine`, D318). **"Book" sits in the corner** (`ToolbarConfirmButton`, decision 2) and never dims or
  renames: a tap with something missing scrolls there and a coral `fieldError` says what ("Pick a client.", "Pick a
  day and time.", CV-NA3). The bottom dock is gone. Loading is the form's shape (`Skeleton`, CV-NA9); no service yet
  is the brand `EmptyState` with "Add service" (opens New service in place, CV-NA6); a failure to open or to save is
  one `FailureNotice` with Try again at the top. Cancel with choices asks (CV-NA7, by hand: `editorToolbar` would dim
  Book on a door that fills everything in).
- **Client list** (pushed from the Client row, CV-NA2): the checked `ChoiceListView`, her recent clients under
  "Recent" and the rest under "Everyone" (`ChoiceGroup`, D339; a search is one list), "Add" in the corner (`newAppointment.client.newButton`); with nobody yet the empty state
  offers New client. `ClientPickerList` (Home › Register, Send form) also says "Add" in the corner instead of a plus.
- **Scheduling lines** (`SchedulingWarningsView`, D317): nothing blocks (decision 9). An overlap is the amber card
  "Overlaps Beatriz Moura at 14:30." with "Pick another time" (scrolls to the times) and, in New appointment, "Book
  anyway" and "Block time instead" under it (CV-NA4). Outside her hours, a block and the rest are level-1 status lines
  ("19:30 is after your hours (until 19:00). You can still book it; …", "Overlaps your block: Lunch, 12:00–13:00.",
  CV-CX1). Reschedule's button keeps the name "Confirm new time" whatever the lines say.
- **After Book** (`BookingConfirmationView`, D320, CV-NA5): seal, "Booked", one line "Ana Costa · Thu, 10
  Dec · 14:00–15:00", the page line when the booking page does not hold it yet, "Ana gets:" over the WhatsApp bubble
  (`MessageBubble`) and "Edit text" (this time only, a `BelloNoteField` in place). Dock: **Send on WhatsApp**
  with the chat glyph (SMS fallback, `MessageDispatchPlan`; Share when there is no number) and "Not now". The bar
  shows only ✕ (no title), and the time range never breaks inside (`Formatters.unbroken`, FD-74).
- **Edit appointment** (`Appointments/Edit`, CV-NA8, D338): the pieces of New appointment in its order, the client row
  (avatar and name) on top, then service, add-ons, guests, plan, **Date and time** (`EditAppointmentTimeSection`: the
  days with room, the free times with the visit's own chosen, the scheduling lines with "Pick another time") and the
  note as **Note for this visit** with the same live line; "Only you see it." is left out while the note is still the
  client's own words (D278). `editorToolbar` (Save dimmed until a change, Cancel asks), `failureNotice` instead of the
  alert, a skeleton while it loads. **Reschedule is this sheet** opened scrolled to Date and time (every Reschedule
  door, through `AgendaSheet.reschedule`); a saved new time shows "Moved." with "Message <name>" and Done
  (`EditAppointmentMovedView`).
- **Booking request** (`Inbox/BookingRequest`, CV-NT13, D319): the client's note is labelled "Written by the client";
  before she answers, the line under it says it goes to Before you start on accept.
- **Block time**: what happens to the visits inside the block is an `InlineChoiceList` (D274), no more choice cards.
- **Important to know** under the Client row reads her marked record fields too (D339), as Home's card does.
- **Differs from the canvas**: Edit appointment stays a native form (sections on the mist) rather than New
  appointment's cards, and its client row is read-only (a booked visit keeps its client); the service there is the
  shared chooser row, as before.
<!-- track D: end -->

### Track E: More, settings, quick access (W5)

<!-- track E: begin. Only track E writes between these two lines. -->
Track E built the More canvas's settings (D322–D332):
- **More**: one `SettingsItem` list in four groups (business, clients, messages, preferences) with one icon each; every row carries its status line (`SettingsSubtitles.status(of:)`, words in `SettingsStatusText`). The profile card (photo, name, "View account") opens Account; Lock now is alone in the last card; on the mist.
- **Quick access** shows a subset of the same list with the same status lines.
- **iPhone Calendar** (new, replaces Integrations): Show appointments switch (or a row to Settings), Hide names switch, live line with what an event reads.
- **Privacy**: lock, Devices and key (K15: devices row → Devices K16 → one device K17; spare key row → offer K11), "Where your data is" as text facts (iPhone, servers, sealed mailbox, photos), names in the calendar as a door, client data, advanced, legal.
- **Notifications**: icon tiles, daily summary time, Hold overnight, doors to Messages to send and iPhone Calendar, lock-screen footer.
- **Messages to send settings**: each kind with icon and timing, live example while the reminder is on; the queue ends with a "When to suggest" door.
- **Quick replies, Tags**: Add in the corner; editors save in the corner (`editorToolbar`); a tag nobody has says "No one yet".
- **Account**: pushed form with corner Save, live page line, Copy beside the link, sign-in fact; Language and region moved to Preferences.
- **Profession**: `ProfessionChoiceList` (checked list with icons) in the setup and Account; Account saves per tap; the setup step has a live line of what her records ask for.
- **Language and region**: saves on change, Undo for region, time zone and currency; no "what this sets" list.
- **Form templates**: corner Save instead of the floating bar.
- Differences from the canvas: the More card has no photo menu (Account's is the one place); Language and region keeps its page-languages list as before (the canvas's one-line "Page languages" row is the same list); the closing renames were done at the W5 closing (D333f).
<!-- track E: end -->

### W5 closing (D333a to D333g)

<!-- w5 closing: begin. Only the W5 closing writes between these two lines. -->
- **Register's Before you start** (CV-NT4, D333a): `VisitSignHereCard` is the one `BeforeVisitCareCard` with its about
  parts (Important to know with "See all" to her record's About, the note for this visit, the last time), then the
  paperwork; the card alone decides when it has nothing to say, a locked record shows none of it. The paperwork-only
  initializer is gone; the card keeps its name (one card, one API).
- **Alerts** (CV-EN1, #18, D333b): "To finish" (visits to close, records owed) leads the screen, then "To send", then
  "Updates" with "Answers to review" right under it (kept: the canvas draws the answers right after To finish, and
  "Updates" heads what happened), then From your clients and the rest as before. A draft's "Continue" is the small
  glass (`belloCompactSecondary`) under the words, as "Send" on the To send rows; the whole row opens it too.
- **The appointment's failed action** (CV-AN4, D333c): `FailureNotice` with Try again on top (Done, Reopen, I sent it,
  She confirmed, Keep the time). `-uiVaultWrites failAppointmentOnce` makes the next change fail once.
- **Account's live line** (MR-A1, D333d): with only her name, "On your page: Maria Silva, with your photo." A business
  name that repeats her name shows once, as on the page (`AccountRules.pageLine`, the web's `pageIdentity`).
- **Messages to send rows** (MR-G3, D333e): a reminder ready earlier today ends "· ready at 18:00"; aftercare after
  today's visit ends "· ended at 11:00" (`SendQueueWording`), in Alerts and in See all.
- **iPhone Calendar toasts** say iPhone Calendar (`toast.iPhoneCalendar.on`, `.failed`); the Apple Calendar keys are
  gone. A kept document's detail says Open (`documentDetail.open`, A23e, FD-64) and shows it full screen
  (`DocumentViewer`, from memory), where Share (`shareLink.share`) sits in the corner. `-uiMore paused` pauses her booking page with a return date (MR-B5, MR-BB14).
- **Renames** (D333f): `NoShowPolicyView` is gone; "Change my rule" opens `BookingPolicyView(startsAt: .noShows)`.
- **Quick reply words** (MR-G4, D333g): every insert chip reads "+ word"; Address, Business name and Aftercare,
  which the canvas does not draw, take the same "+" (`quickReplies.insert.word`). The paused seed gives her a link
  and the capture takes the page live on the fake server, so MR-BB14 shows View my page, Copy and Share with the
  paused notice; the card's status says "Paused until Jan 5. Clients can still message you from this link."
  (W7b, `publish.status.pausedUntil`; with no return day "Paused. Clients can still message you from this link."), and
  More and the Accepting bookings row say "Paused until Jan 5" through `BookingSetupSummary.pausedUntil`.
- **Differs from the canvas**: the words in a quick reply stay plain text in the message field ("{Name}"), with the
  "+ Client name" capsules under it (MR-G4 draws them as capsules inside the text): a native text field cannot hold an
  inline capsule, and a rich editor restyled on each keystroke moves the cursor. "Continue" sits under the words, not
  at the row's end (ROW-1, D110). The send queue keeps one list with each row's kind in its line, not G3's headers
  per kind (D176 as approved).
<!-- w5 closing: end -->

### Track F: Web check-in and my data (W3)

<!-- track F: begin. Only track F writes between these two lines. -->
_Nothing yet._
<!-- track F: end -->

### Track MD: Devices and keys (multi-device step 6) (W6)

<!-- track MD: begin. Only track MD writes between these two lines. -->
_Nothing yet._
<!-- track MD: end -->
