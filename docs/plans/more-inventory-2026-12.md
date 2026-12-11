# More: every screen, sheet, option and state (inventory, 2026-12-10)

The base for the More refinement canvas (branch `design/more-refine-canvas`, from `flow/forms-p8` at `b2843efa7`). Every
screen that the More tab reaches, down to the leaves, read in the code. The flow map `docs/flows/business-settings.md`
was used only as a lead. The placement plan in force is `docs/plans/more-map.md` (D166): it put More,
Plan, Forms and empty screens on the mist and kept the settings and list screens as they are, on purpose ("Left as
they are, and why"). Where this inventory proposes otherwise, section 8 says so. It was read on an older commit, so its line numbers are old and some rows are out of date
(section 12). The rules it is checked against are in `docs/plans/design-language.md`, including the newest one, "For
someone new to apps" (owner, 2026-12-10).

How it was read: `MoreView`, `MoreTab` and `MoreRoute`, then each destination's view, content view, rows, sheets and
cards. The patterns (container, background, save, add, options, confirmations, notices, states) were counted over
every file of each screen, then checked by eye. Strings are the English ones in `Localizable.xcstrings`. Paths are under
`BelloHub/Screens/` unless written in full. Where the code does not settle something, the entry says "unsure".

**Legend for states.** E empty · L loading · Er error · Off offline · 1st first time · Pro no Pro or locked · LT long
text · AX large text · RTL right to left · LD light and dark. ✓ = in code · — = does not apply · ✗ = missing ·
? = unsure. AX, RTL and LD come mostly from the shared pieces (`SettingsRow`, `ListRowContent`, `ToggleRow`, `MenuRow`,
`Palette`). "Audited" means an audit or screenshot UI test opens that screen (`MoreAuditUITests`,
`AccountAuditUITests`, `BookingSetupAuditUITests`, `ServicesAuditUITests`, `LargerTextUITests`,
`LocalizationScreenshotUITests`, `SheetSurfaceAuditUITests+Pushes`).

**Two families of screens today.** This split explains most of the inconsistencies:
- **Native list** (`List` `.insetGrouped`, `Section` with `SectionHeader(.inline)`, swipe actions, `EditButton`):
  Services, Categories, Add-ons, Products, Availability, Credentials, What to record, Saved options, Tags, Quick
  replies, and Import's choose step.
- **Scroll of cards** (`ScrollView` + `SettingsSection` + `ListCard`): More, Account, Language and region, Booking page,
  Share your link, Where you see clients, WhatsApp for clients, Cancellations, No-show, Team, Messages to send, Plan,
  Appearance, Notifications, Integrations, Privacy, Export all, Help, AI settings, and Forms and consents.
- **Mist** (`MistBackdrop` or `onClientMist`) is drawn only on More, Forms and consents, Plan (and its welcome),
  Appearance, and on Services while it is empty. **Every other screen of More is the plain `Palette.bg`.**

## Contents

0. [The More index](#0-the-more-index)
1. [Business](#1-business): Services (+ editor, option, package, categories, contraindications, add-ons), Products,
   Booking page (+ pause, Share your link, Where you see clients, address search, WhatsApp for clients, Cancellations,
   No-show, View my page), Availability (+ day hours, break, days off, already booked), Training and credentials (+ editor,
   preview)
2. [Clients](#2-clients): Forms and consents (+ gallery, paper, a form's page, health form, questions you ask, archived,
   builder and consent group), What to record (+ field editor, options, appears in, answers), Saved options (+ one
   list, edit option), Tags (+ tag editor), Import clients (sources, columns, choose, result, paywall)
3. [Messages](#3-messages): Quick replies (+ editor), Messages to send
4. [Preferences](#4-preferences): Your plan (+ What Pro includes, welcome, legal, paywall doors), Appearance,
   Notifications, Integrations, Privacy and security (+ client picker, Export all, legal notice, replace form key,
   Devices to come), Help and support (+ licenses, mail, problem reports)
5. [Account](#5-account): profile card and photo (menu, viewer, framing), Account, Profession, Language and region (+
   its lists), Sign out, Delete account (+ deleted), Lock now (+ Locked)
6. [Routes with no door in v1](#6-routes-with-no-door-in-v1): Team, AI assistant
7. [What already has a canvas](#7-what-already-has-a-canvas)
8. [Inconsistencies between screens](#8-inconsistencies-between-screens)
9. [Duplicate doors and screens that could merge](#9-duplicate-doors-and-screens-that-could-merge)
10. [Impact map](#10-impact-map)
11. [Proposed canvas outline](#11-proposed-canvas-outline)
12. [Stale docs and captures found on the way](#12-stale-docs-and-captures-found-on-the-way)

**Count (about, screens and sheets, counted from the entries).** One index; Business about 29; Clients about 21
(plus about 30 in the Forms group, which has an approved canvas); Messages 3; Preferences about 14; Account about 14;
and 2 routes with no door. About 25 confirmation
dialogs are counted apart, in each entry.

---

## 0. The More index

**Files:** `More/MoreView.swift` (282 lines), `More/MoreTab.swift` (stack and destinations), `More/Support/MoreRoute.swift`
(25 routes in 5 sections), `Shared/Settings/ProfileHeader.swift`, `ProfileHeaderLabel.swift`,
`SettingsSubtitles.swift`, `Shared/Sync/ICloudFullLine`.
**Reached from:** the More tab. Also `MainNavigation.openMore(path)`, from Home's Quick access, Calendar (booking page,
hours), the time-zone notice (Language and region), `RootView` (a push opens the Booking page) and Help's answers.
**Shows, top to bottom (MA-01, MA-02, MA-03):**
- Large inline title "More", on the mist.
- **Dark hero card** (`HeroCard` + `ProfileHeader`): her photo (64 pt, `EditablePhotoAvatar`; its menu is in 5.1),
  her name, "Esthetician · Brazil", and "Open account" written. A tap opens Account. The iCloud-full line
  (`ActionLine`, "iCloud is full…") opens Privacy.
- **Business:** Services · Products · Booking page (line: Online / Taking bookings / Paused until… / Not online
  yet / Needs attention / Offline) · Availability (line: her week) · Training and credentials.
- **Clients** (titled with her word for clients): Forms and consents ("What your clients answer and sign", badge
  "2 to see") · What to record ("About the client and at each visit") · Saved options ("Fill in with one tap") · Tags
  ("To find clients in the list") · Import clients ("iPhone contacts or a spreadsheet": a sheet, not a push).
- **Messages:** Quick replies ("Ready texts for messages") · Messages to send ("What to suggest, and when").
- **Preferences:** Your plan (line: No plan yet / x of 10 free registrations used / Bello Hub Pro / Payment failed) ·
  Appearance ("Mist · Same as iPhone") · Notifications · Integrations · Privacy and security · Help and support.
- **Account:** Account ("Profile, language, sign out") · Lock now (an action row with no chevron).
**Components:** all custom DS (`SettingsRow` in `ListCard`, `SectionHeader(.inline)`, `StaggeredStack`,
`.belloRow` press style). Rows are `NavigationLink(value:)` (native push).
**States:** E — · L: the row lines appear when `bookingSetup.load` and `refreshUsage` return (no skeleton) ✓ · Er: a
failed read hides the line, silently ✓ · Off: lines may be stale · 1st: "Not online yet", "No plan yet" ✓ · Pro: Plan
line ✓ · LT: long names wrap (`ProfileHeaderLabel`) ✓ · AX/RTL: audited (`LocalizationScreenshotUITests`,
`SheetSurfaceAuditUITests+Pushes`) ✓ · LD ✓ (hero "Anoitecer" in light, D192).
**Breaks the design language:**
- Five sections and 20 rows in one scroll; "three lines at most, then See all" is not meant for a settings index, but
  the length is the problem. Daily rows (Booking page, Availability, Services) sit beside rare ones (Training, Tags,
  Integrations).
- **Two rows share an icon:** Your plan and Training and credentials are both `.star` in the same area color.
  Availability and Messages to send are both `.clock`. Booking page and Language and region (in Account and Quick
  access) are both `.globe`. This breaks D167, "one thing, one icon".
- Some rows say what they hold, some say nothing: Services, Products, Training, Notifications, Integrations, Privacy
  and Help have no line.
- Lock now is an action among doors, at the very end.
**New to apps:**
- "Integrations" and "Saved options" are app words that do not say what is behind them.
- Language and region hides inside Account; she would look for it under Preferences, which is where Quick access
  shows it.
- Import clients looks like the rows around it but opens a sheet.
**Shared with:** `ProfileHeader` and `SettingsSubtitles` are also the top of Home's Quick access sheet. Quick access
repeats 8 of these rows (bookingPage, services, availability, products, recordFields, plan, notifications,
languageRegion) plus Lock now and "All settings". Changing a row title, icon or line here changes Quick access.
**Canvas:** the M1 row (forms canvas) and the fundo row (Appearance) are approved. "mais1-depois" in cores-2026-12 is
the approved picture of the card.

---

## 1. Business

### 1.1 Services (MA-22, MA-98)
**Files:** `Services/ServicesView`, `ServicesContentView` (281), `ServicesLinksSection`, `Rows/ServiceRow`,
`Rows/ServiceBadge`, `ServiceDeletionDialog`, `ServicesViewModel(+Categories, +Deletion, +Duplicates, +Messages)`.
**Reached from:** More › Services · Quick access · Booking page (the "Add a service" link card, the blocked notice and
the readiness row) · New appointment's "No active services" (`NewAppointmentContent` pushes `ServicesView`).
**Shows:** a native list on the plain page:
- notices: save error, load error, "Same service twice" (D211)
- blocks by category (`SectionHeader`): up to two open, more get "See all N"; packages last (D182)
- rows: name, then time (or "N options" / "N sessions") and price; only an amber "Switched off" chip
- a links section: Categories ("Order and names"), Add-ons, Products
In the toolbar: Edit (reorder) and **+** as a menu (New service · New package · New category). Search appears from 8
services. Swipe: Delete, Switch off / on; the same in the long-press menu.
**States:** E: `EmptyState` "No services yet" + "Add a service", on the mist ✓ · L: three skeleton rows ✓ · Er: load
"Try again", save "Dismiss" ✓ · Off — (vault, published later) · 1st: services from onboarding ✓ · Pro — · LT: names
wrap; `ServiceRowSnapshotTests` sweeps every localization ✓ · AX: audited (`ServicesAuditUITests`) ✓ · RTL/LD ✓.
**Breaks:**
- The mist appears only while empty; a list with services is plain.
- Two controls in the corner (Edit and +), and an Add menu instead of one Add.
- A drawer of three links at the bottom.
- Swipe Switch off is hidden.
**New to apps:** nothing says that a service with no price shows "50 min" on her page (the services-editor canvas L1/E1
fixes it). "Switch off" lives only in the swipe and the long-press menu.
**Shared with:** `ServiceEditorSheet` via `NewServiceSheet` in New appointment, Edit appointment, Session plan, the visit's
service sheet and `VisitServiceChoice`. The booking web page lists the services in the same block order (WB-07,
D182). Onboarding writes the first services (`ServicesStepView`).
**Canvas:** `servicos-2026-12` (built, D182 to D185) and **`servicos-editor-2026-12` in progress** (w47: L0 to L14).
Align, do not redraw.

### 1.2 Service editor (sheet; MA-23 new, MA-24 edit, MA-99 end, MA-100 delete)
**Files:** `Services/Sheets/ServiceEditorSheet`, `ServiceBasicsSection`, `ServiceCategorySection` (+ `ServiceCategoryList`),
`ServiceOptionsSection`, `ServiceTimingSection`, `ServiceContraindicationsSection`, `ServiceSuggestedSection`,
`ServiceRemindersSection`, `NewServiceSheet` (a loader).
**Reached from:** Services (+, row, empty state) · New appointment, Edit appointment, Session plan, the visit form.
**Shows (one long scroll, about three screens):**
- Name, Price ("Optional"), Duration (menu)
- Category (row that pushes a list, + New)
- Options (up to 20, "Add option" row, "Client picks: Just one / One or more" menu)
- "Extra time (optional)" disclosure: Prep before, Clean-up after, Processing switch, Processing lasts, Starts after
- Price on your booking page (menu, four ways), Recommended follow-up (menu)
- Contraindications (chips and "Choose what to warn about" push)
- Suggested: Consent menu, Aftercare switch and template
- Before and after photos switch, Patch test switch and "How long before" menu
- Offer this service switch, Delete service
Cancel sits in the toolbar and asks before dropping changes; **"Save service" is a big button at the bottom**
(`safeAreaInset`). Swipe-down to close is off while changed.
**States:** E/L — · Er: save error at the top ✓ · validation lines (name taken, too long, price) ✓ · Off — · Pro — ·
LT/AX: scrolls · RTL/LD ✓.
**Breaks:**
- The longest form in More: 10 blocks, with toggles, menus and pushes mixed.
- Several switches ("Remind me to take them") read as rules she has to understand.
**New to apps:** the price is not the first thing, and nothing shows the live result ("The client sees: R$ 60"). The
services-editor canvas E0 to E16 redraws it.
**Shared with:** all five doors above. A change touches the appointment, the visit and Before you start (consent
suggestion, D247; photo reminder) and the web page (price display, options, patch test note).
**Canvas:** servicos-editor (E0 to E16, in progress).

### 1.3 Service option (sheet, pushed from the editor)
**Files:** `Services/Sheets/ServiceOptionSheet`.
**Shows:** Name ("Full legs"), Duration (menu), Price, a hint, and "Remove option". The toolbar has Cancel and **"Add"
for a new option, but "Save service" when editing an option**: the key `services.editor.save` is reused, so the words
are wrong.
**States:** validation (name taken, price) ✓.
**Breaks:** Save is in the toolbar here and at the bottom in its parent: two save styles in one flow.
**Canvas:** servicos-editor E-series.

### 1.4 Package editor (sheet; MA-25)
**Files:** `Services/Sheets/PackageEditorSheet`, `Support/PackageRules`.
**Shows:** Service (row that pushes a list), Sessions stepper, How often (menu), Package price, "On your page" (menu),
two hints ("For information only…", "When a client books it…"), Delete package. The toolbar has Cancel and **"Save
package" as a text button.**
**States:** duplicate package, invalid price ✓ · discard check ✓.
**Breaks:** a third save style in the Services flow (toolbar text). Two explanation hints.
**Canvas:** servicos-editor P0 to P2.

### 1.5 Categories (push; MA-27) and its alerts
**Files:** `Services/Categories/ServiceCategoriesView`, `NewServiceCategoryAlert`, `ServiceCategoryRenameAlert`,
`ServiceCategoryDeletionDialog`.
**Shows:** intro "Drag to reorder, here and on your booking page." and a native list of categories with their
service count. Below the list is a "New category" row and the footer "Deleting a category doesn't delete its
services." The toolbar has Edit. Swipe: Delete, Rename.
- **New category and Rename are system alerts with a text field.** Every other name in More is typed in a sheet.
- Delete asks with an anchored confirmation that gives the count.
**States:** E: `EmptyState` "No categories yet" ✓ · Er: save "Dismiss" ✓.
**Breaks:** Add is a row at the end, not in the header. The intro teaches a gesture.
**Canvas:** servicos-editor C4 and C5.

### 1.6 Contraindications picker (push, from the editor; MA-26)
**Files:** `Services/Sheets/ContraindicationPickerView`, `Support/ContraindicationOptions`.
**Shows:** native list, "Choose what should warn you for this service.", grouped options with a check.
**States:** —. **Breaks:** none (a list with a check).

### 1.7 Add-ons (push from Services; MA-28) and the add-on editor (sheet; MA-29, MA-101)
**Files:** `Services/AddOns/*`: `AddOnsContentView`, `Rows/AddOnRow`, `Rows/AddOnsPreviewCard`, `Sheets/AddOnEditorSheet`,
`Sheets/AddOnShowsWithList` (push), `Sheets/NewAddOnSheet`, `AddOnDeletionDialog`.
**Shows:**
- The list: intro "Extras clients can add when they book.", the footer "Clients see the prices…", a **preview card
  "What clients see"**, notices, then the list "Your add-ons" with **+ in the section header**. Each row has a
  **switch "offered" inside it**; Edit is in the toolbar.
- The editor: Name, Price, Time (menu), "Shows with" (push: Every service, or categories and services, ticked).
  **"Save add-on" at the bottom.** Delete. Discard check.
**States:** E: `EmptyState` ✓ · L: skeleton ✓ · Er: load, save, and the page limit of 30 (`NoticeStack`) ✓ · AX: the
switch drops under the words ✓.
**Breaks:**
- The switch sits inside the row here, while Services switches off by swipe (the same idea done two ways).
- Add is in the header here, a + menu in the toolbar in Services.
**Canvas:** servicos-editor A1 (and "Adicionais a block" inside Services).

### 1.8 Products (MA-51) and the product editor (sheet; MA-52, MA-113)
**Files:** `Products/ProductsContentView`, `Rows/ProductRow`, `Sheets/ProductEditorSheet`, `Sheets/ProductDeletionDialog`.
**Reached from:** More › Products · Services › Products link · Saved options › Products · Quick access. **Four doors.**
**Shows:**
- The list: intro "Only you see this list." and "Your products", with + in the header. Swipe or menu: Delete.
- The editor: Name, Brand ("Optional": it borrows the price prompt key `onb.service.pricePrompt`), Kind (menu), Note,
  "Add product" / "Save product" at the bottom, Delete.
**States:** E: `EmptyState` "No products yet" ✓ · L ✓ · Er ✓ · Off —.
**Breaks:** a whole screen and four doors for a list that is used only when she writes a visit record.
**New to apps:** "Products" in Business makes it look like a shop; it is her list of what she uses.
**Shared with:** the visit form (products picked in a record), Saved options. The services-editor canvas takes the
Products link out of Services.

### 1.9 Booking page (MA-04, MA-05, MA-06, MA-12, MA-78, MA-79, MA-80 to MA-84, MA-87, MA-08)
**Files:** `BookingSettings/BookingSettingsView`, `BookingSettingsContentView` (322), `Cards/*` (`BookingReadinessSection`,
`BookingRulesSection`, `SlotPreviewSection`, `PagePhotoSection`, `ClientWhatsAppSection`, `WorkplaceRowSection`,
`PublishBlockedNotice`, `PublishFailureNotice`, `ProfessionSuggestionCard`, `MenuPickerRow`, `CopyTextCard`),
`Shared/BookingLink/BookingLinkCard`, `Shared/Readiness/ReadinessChecklist`, `Shared/NotificationOffer`.
**Reached from:** More · Quick access · Home (page offline line) · Calendar (link card, sync line) · a push (`RootView`)
· Help · Form send (`FormSendContentView` opens `BookingSettingsView`).
**Shows (one long scroll, 11 blocks):**
1. Notices (`NoticeStack`): publish blocked, publish failed, save error, load error.
2. **Dark link card** (`BookingLinkCard` in `HeroCard`): "Your booking link", the address or "Choose your link", "Clients
   book in their browser…", the status line, Copy link and Share (glass), View my page (Safari cover). **The one orange
   button changes**: Choose your link → Go online → or "Add a service" while no service is on.
3. "QR code and where to put it" (push to Share your link); "Take page offline" (red button and anchored
   confirmation) while live.
4. The notification offer (once live).
5. "Before going online" (`ReadinessChecklist`): Your link, Where you see clients, Services, Hours, WhatsApp, with
   Required / Check / Optional chips, "Complete your page: …" with Open, or "Ready to go online". Hidden once live.
6. "Taking bookings": Accepting bookings switch (off opens the Pause sheet); Back on (date) / No return date / Open
   bookings again; Confirm new clients first switch; Guests per booking stepper.
7. "Your photo": Show my photo on my booking page switch.
8. "How clients reach you": WhatsApp for clients row (push).
9. "Where you work": "Where you see clients" row (push).
10. "Booking rules": Availability (push), Buffer between clients, Start times (menus), Keep my day compact (switch),
    "More options" disclosure (Minimum notice, Booking window), Cancellations and changes (push), No-show protection
    (push), and "Suggested for: Esthetician" with "Use these" (`ProfessionSuggestionCard`).
11. "What clients see": a sample of the next working day, the service chooser (row that pushes a list), times "Shown
    first" and "Also bookable". Then the footer "Changes save automatically."
**States:** E: no link / no services / no hours, each with its own line ✓ · L: **no loading state**: the screen draws its defaults until `loadAsync`
returns (the old flow map says "skeleton"; the code has none, nor a `ProgressView`) · Er: load
"Try again", save "Dismiss", publish failure with Try again ✓ · Off: `publish.error.offline` / `offlineLive` ✓ · 1st: the
readiness list ✓ · Paused (MA-08), offline after a stop (MA-87), live (MA-12) ✓ · Pro — · AX: audited
(`BookingSetupAuditUITests`) ✓ · RTL/LD ✓.
**Breaks:**
- Plain page under a dark card; the mist is missing.
- **11 blocks in one scroll**, and "one clear thing on top" competes with the readiness list and the notices.
- Options: rules are menus, guests a stepper, accepting a switch that opens a sheet.
- Notices can pile up: up to 4 in the stack, plus the readiness "Complete your page".
**New to apps (the owner's rule broken most here):**
- **The important button changes its name** (Choose your link / Add a service / Go online) and jumps to another screen
  without saying why. The services-editor canvas B2 and B3 settle it: "Go online" always; tapping it shows what is
  missing in place.
- Things she fills for the page are spread over 6 pushed screens (link, place, WhatsApp, services, hours, policies).
- "Buffer", "Start times", "Keep my day compact", "Booking window" are rules to understand; the preview at the end
  shows the result, but far from the controls.
**Shared with:** `BookingLinkCard` is on Quick access too. `ReadinessChecklist` is the last onboarding step
(`ReadyStepView`). Everything here is published to the web page (WB-01 to WB-10, WB-50): photo, WhatsApp button,
policies, rules, guests, pause message. The status words also appear on Home, Calendar and the More row.
**Canvas:** **servicos-editor B1 to B7 (in progress)** draws this screen's top and the "Go online" rule; the board
`V2-App-Pagina` (2026-11-28) and MA-04 are the approved base of the link card.

### 1.10 Pause bookings (sheet; MA-07)
**Files:** `BookingSettings/Sheets/PauseSheet`.
**Shows:** "Clients can still write to you. Booked visits stay as they are.", a "Choose a return date" switch with a date
picker, Cancel in the toolbar, **"Pause bookings" at the bottom.**
**States:** save error ✓. **Breaks:** a switch that reveals a date (a hidden next step).
**Shared with:** the web page's pause message.

### 1.11 Share your link (push; MA-09, MA-10, MA-11, MA-14, MA-15, MA-85, MA-86)
**Files:** `BookingSettings/ShareLink/ShareLinkView` (276), `ShareLinkScreen` (its own door, with a load), `AddressChangeDialog`,
`ShareTexts`, `TableCardView`, `TableCardRenderer`, `Shared/BookingLink/LinkAddressField`, `LinkAddressChecker`.
**Reached from:** Booking page (card, "QR code…" row, readiness link row) · Integrations › Instagram bio link
(`MoreRoute.shareLink`).
**Shows:**
- The publish notice (failed / blocked / "Your page is online" + View my page / "Not online yet" + Go online).
- "Your link": the address field with a live check (Available / Checking… / taken / offline), suggestions, and an
  inline **"Save link"** button that turns into "Saved". On a published page it asks "Change your booking link?"
  (anchored, 365 days).
- The QR code and the link, Share, Copy link, Table card (shares an image).
- "Where to put it": Instagram bio and WhatsApp greeting, each with Copy (`CopyTextCard`).
**States:** E: no address ✓ · L: "Checking…" and a loading view on `ShareLinkScreen` ✓ · Er: save, publish, load ✓ ·
Off: the check says offline ✓ · audited ✓.
**Breaks:** a third explicit Save inside a parent that says "Changes save automatically". Copy appears three ways
(link card, here, the Account long-press).
**Shared with:** onboarding's `ReadyLinkSheet` uses `LinkAddressField`. The address is the page URL in every message,
e-mail and QR.

### 1.12 Where you see clients (push; MA-16, MA-17, MA-88, MA-89, MA-90) and Address search (sheet; MA-18)
**Files:** `BookingSettings/Workplace/WorkplaceView` (222), `WorkplaceViewModel`, `Shared/Workplace/WorkplaceModeCards`,
`WorkplaceAddressRow`, `ServiceAreaField`, `AddressSearchSheet`.
**Reached from:** Booking page ("Where you work" section, readiness row) · onboarding uses the same parts.
**Shows:**
- My place / Home visits / Both (`ChoiceCard` ×3).
- "Address": "Search for your address" (sheet), street, postal code, city, directions, Country (row that pushes about
  250 countries); "Area you cover" for home visits.
- "Who sees it", then "What clients see": the address as clients get it, with Apple Maps / Google Maps.
- **"Save address" → "Saved"** inline, "Remove address" (anchored confirmation). The footer "Bello Hub shares your
  address only with the clients you chose."
The address search is a native `searchable` sheet with Cancel, and two `EmptyState`s ("Type your street", "Can't search
right now").
**States:** E: the preview says to fill street and city ✓ · Er: save ✓ · too long ✓ · Off: the search's empty state ✓.
**Breaks:**
- The section in Booking page is titled **"Where you work"** but its row and screen say **"Where you see clients"**.
- Choice cards for three options, instead of a list with a check.
- Explicit Save again.
**Shared with:** onboarding (`WorkplaceStepView`: the same cards, address row and area field). The address goes into
confirmations, .ics files and messages; the home-visit address is asked on the web (D236).

### 1.13 WhatsApp for clients (push; MA-21, MA-135)
**Files:** `BookingSettings/ClientWhatsApp/ClientWhatsAppView`, `Cards/ClientWhatsAppSection`, `Shared/Fields/Phone/*`.
**Shows:** "Your page shows a WhatsApp button with this number.", a notice "No WhatsApp on your page" when it is
hidden, the number (`PhoneNumberField` with its country list), **"Save number" → "Saved"**, and "Don't show a number".
**States:** save error ✓, invalid phone (the shared field) ✓. UI test `ClientWhatsAppUITests`.
**Breaks:** explicit Save. A whole screen for one field.
**Shared with:** onboarding's about step (`AboutStepView`: the same field, prefilled from a phone sign-in), the readiness
list, every "message me" path on the web (D62-1).

### 1.14 Cancellations and changes (push; MA-19, MA-91, MA-92, MA-93, MA-94, MA-96)
**Files:** `BookingSettings/CancelPolicy/CancelPolicyView` (261), `Support/PolicyNavigation`.
**Reached from:** Booking rules · No-show protection (it goes back instead of pushing, SET-18).
**Shows:**
- Free changes (menu)
- Rescheduling: switch + "How many times per visit" (menu)
- "After the free period": Canceling (two `ChoiceCard`s: Let them cancel / Ask them to message me) and Moving the
  visit (two cards: They send me a request / Ask them to message me), each with a note line
- Reminder: "Ask clients to confirm" switch
- Late arrivals (menu)
- **"What clients read"**: the rule as text
- Related: No-show protection
- "Changes apply only to new bookings." and "Changes save automatically."
**States:** save error ✓ · audited ✓.
**Breaks:** choice cards for options (two places on one screen), where the language says "a list with a check". Two
footers.
**New to apps:** many rules, but "What clients read" shows the result live (good, and the model for other screens).
**Shared with:** the web manage pages (WB-22, WB-23: change / cancel) and the reminder text.

### 1.15 No-show protection (push; MA-20, MA-97)
**Files:** `BookingSettings/NoShowPolicy/NoShowPolicyView` (245).
**Reached from:** Booking rules · Cancellations › Related · the appointment's no-show mark and history ("change the
rule", `NoShowMarkContentView`, `NoShowHistoryContentView`).
**Shows:**
- "Protect my calendar" master switch (off note)
- "Allowed no-shows": Limit stepper
- "What counts": "Canceled inside 12 h" switch + "Change the free period" (push or back); "Didn't show up" with the
  chip "Always counts"
- "Counting period" (segmented)
- "When a client reaches the limit": three `ChoiceCard`s (Just tell me / I approve each booking / Pause online
  booking)
- "Quick replies" (push)
- "What clients read"
- Two footers (only new bookings; "Changes save automatically…")
**States:** save error ✓ · off state ✓ · audited ✓.
**Breaks:** cards for options; a segmented control for a period (D187 allows segmented for 2 to 4 options, so it is
consistent with Week and clock, but not with "Free changes", which is a menu).
**Shared with:** the appointment's no-show screens, the web booking (pause or approve at the limit; server side not
covered).
**Merge candidate:** with Cancellations (section 9).

### 1.16 View my page (Safari cover)
`.safariCover` from the link card and Share your link: her live page in an in-app browser. Not drawn; the web pages are
in `app/web` (WB codes).

### 1.17 Availability (MA-30, MA-31, MA-105)
**Files:** `Availability/AvailabilityContentView` (326), `Rows/WeekdayRow`, `Rows/TimeOfDayRow`, `Sheets/*`, `Support/*`.
**Reached from:** More · Booking rules row · readiness "Hours" · Quick access · Calendar (open hours, "Change hours" on a
day off) · Home.
**Shows (native list):**
- intro "Changes reach your booking page right away."
- notices: save, load, **"Starting hours: a suggestion…"**
- "Working hours": 7 rows, each with a **switch inside the row** (closing a day with visits opens "Already booked")
  and a tap that opens the day's sheet
- "Breaks" (+ in the header), or "No breaks…"
- "Time between clients": Buffer menu (**the same value as Booking rules' Buffer**)
- "Days off and vacation" (+ in the header), swipe Delete with confirmation, or "No days off coming up."
- footer "Your page sees only your free hours, never your visits."
**States:** E: text lines for breaks and days off (not `EmptyState`) ✓ · L: 7 skeleton rows ✓ · Er ✓ · 1st: the starter
notice and readiness "Suggested" ✓ · Off — · AX: the switch drops under the words ✓ · audited ✓.
**Breaks:** a switch inside each day row, beside a tap that opens the day; plain page; two Add buttons in one screen (two
lists, so each header has one; consistent with D167).
**New to apps:** "Buffer" is jargon (the Booking page says "Buffer between clients"; here the header says "Time between
clients" and the row says "Buffer").

### 1.18 Day hours (sheet; MA-32, MA-102), Break (sheet; MA-33, MA-103), Days off (sheet; MA-34, MA-104), Already booked (sheet; MA-35)
**Files:** `Availability/Sheets/DayHoursSheet`, `BreakSheet`, `DayOffSheet`, `ClosingHoursReviewSheet`,
`DayOffDeletionDialog`.
**Shows:**
- Day hours: stretches (From / To rows, "Remove this stretch"), "Add another stretch", **"Save hours" at the bottom**.
- Break: Name ("Lunch"), From, To, "Applies to" (menu: Every day or one day), Delete break, **"Save break"**.
- Days off: Type (menu), From, To (day rows), the note "Visits already booked stay…", Delete, **"Save"**.
- Already booked: "These fall outside your new hours…", each visit with Reschedule, **"Save my new hours"**.
**States:** validation lines (order, too short, overlap) ✓ · save error ✓.
**Breaks:** each sheet names its Save differently ("Save hours", "Save break", "Save", "Save my new hours").

### 1.19 Training and credentials (MA-53, MA-114), Credential editor (sheet; MA-54), Preview (sheet; MA-55)
**Files:** `Credentials/CredentialsContentView` (226), `Rows/CredentialRow`, `Sheets/CredentialEditorSheet`,
`Sheets/CredentialsPreviewSheet`, `Support/*`.
**Shows:**
- The list: intro "Help clients trust you before they book.", "Show on my booking page" switch (its line says shown or
  hidden), "See how it looks to clients" (opens a sheet), "Your credentials" (+ in the header; swipe or menu Delete),
  and "Registration": a text field typed in the list, **saved when she leaves the field, with no button**.
- The editor: Name ("Course or certificate"), Institution and Year (both prompted "Optional" with the price key),
  "Save credential" at the bottom, Delete.
- The preview sheet: "As clients see it", Done (✓ in the toolbar), states hidden and empty.
**States:** E: **a plain line "No courses or certificates yet."** (not `EmptyState`) ✓ · L ✓ · Er ✓ · page limit 20 ✓ ·
audited ✓.
**Breaks:**
- The row says "Training and credentials" while the flow docs say Credentials.
- The preview is a sheet here and an inline section elsewhere.
- One field saves on leaving, beside sheets with a Save button.
- `.star` icon shared with Your plan.
**Shared with:** the web page (WB-02 credentials). **Merge candidate:** into Booking page as one "What clients see on
your page" block (section 9).

---

## 2. Clients

### 2.1 Forms and consents (approved canvas: align only; MA none, FO codes in `app/`)
**Files:** `Forms/FormsLibraryView`, `FormsLibraryContentView`, `FormsLibraryList`, `Components/FormsCreateButtons`,
`Components/FormsToSeeSection`, `Cards/FormsNewCard`, `Rows/*`, `Sheets/FormGallerySheet`, `Sheets/FormTemplatePreviewPage`,
`Sheets/FormsProSheet`.
**Reached from:** More › Forms and consents (badge "N to see") · Home's "to sort out" answers · Alerts (answers to review)
· the client record (Documents) · the visit (Before you start). Only More opens the library itself.
**Shows:** on the client mist:
- notices: "Your Pro ended" with See plans, "Couldn't count the answers"
- **New form / New consent** side by side and "From your own form" (`IntelligenceButton`)
- "To see" (faces, See all)
- sections: "Before the first visit" (Health form), Forms, Consents, Drafts (Continue, Discard draft), "See archived (N)"
- search in the bar
- for a first-time user, the card "Your first form" and the line "To send a form, tap Send form on its page…"
**States:** E: `FormsNewCard` ✓ · L: skeleton ✓ · Er ✓ · Pro: Pro badges, "Pro ended" ✓ · no search results ✓ · AX:
`dynamicTypeSize` handled in 16 places ✓ · tests `FormsUITests`, `FormsCreateUITests` ✓.
**Breaks (approved exceptions):** two big create buttons inside the page (D218 chose them over one Add). The footer
line "To send a form, tap Send form…" explains a rule (new to apps); the canvas F1e drew it.
**Canvas:** **`formularios-fluxos-2026-12`** (w36, approved 2026-12-08, built P1 to P9): M1 (the More row), F1, F1s,
F1e, A20a, A20b, A20c-filtro, A19-detalhe, A19a, F1-ia, F3b, F3c, F3c-tipo, F3c-mais, F4, F5a, F5b, F5c, F6, F6-para,
F7, F8a, A24a, A24b, A25, A29a to A29c (empty, loading, error). **Do not redraw; show one board that points to it and
align only the shared pieces (save, notices, mist).**

The rest of the Forms group, all inside that canvas (screen level only):

| Screen (sheet or push) | Files | Canvas |
|---|---|---|
| Gallery "New form" / "New consent", the profession filter, the template preview, Use | `Sheets/FormGallerySheet`, `FormTemplatePreviewPage` | A20a, A20b, A20c-filtro |
| From your own form: Scan / Photos / Files menu, reading, review (form or health) | `Forms/Import/*` | F1-ia, F3b, F3c, F3c-tipo, F3c-mais |
| Builder, question editor, photo and file requests, points and ranges, order, saved | `Forms/Builder/*`, `Questions/*`, `Indicators/*` | F4 |
| Consent editor (text or document, paper, signing options), pages, new version, versions | `Forms/Consent/*` | F5a, F5b, F5c, A24a, A24b |
| A form's page (Send or Ask to sign, Fill in here, Usage, Edit, Versions, See it as your client does, Suggested in services, answers and links with a Filter, Restore, menu) | `Forms/Page/*` | F6, A19-detalhe |
| Archived | `Page/ArchivedForms*` | A19a |
| See it as your client does (test run) | `Forms/Test/*` | A25 |
| Send: Who is it for?, then her chat (D220) | `Shared/FormLink/*` | F6-para, F8a |
| An answer's review, compare, remember | `Forms/Review/*` | FO and FC codes |
| Client mode on her iPhone | `Screens/ClientMode/*` | F9b to F9h |
| Pro sheet (the Plan screen with the forms door) | `FormsProSheet` → `PaywallSheet` | plano-pro v4 |

### 2.2 Health form, and Questions you ask (push; FO in `app/`)
**Files:** `Forms/Health/HealthFormDetailContentView` (the health form's page), `Health/FormTemplates/FormTemplatesContentView`
(182), `HealthOwnQuestionsSection`, `HealthOwnQuestionSheet` (183).
**Reached from:** Forms and consents › Health form → its page (Send; "Questions you ask") → the questions · Form send
(`FormSendContentView` opens `FormTemplatesView` too).
**Shows:**
- "Questions you ask": intro "Turn on the topics every new client answers.", "Health form questions" (a switch per
  topic, "Keep at least one question on."), "Your questions" ("Add a question" row), "Ask again every" (menu, 6 months
  by default, D246), the version note, and **"Save changes" → "Saved" in a floating bar (`FloatingDock`)**.
- "Your question" sheet: the question, "Answer type" (segmented), choices with "Add choice", "If yes, ask for details"
  switch, Required switch, a preview "How your client sees it", Delete; Save in the toolbar.
**States:** L: skeleton ✓ · Er: an `InlineNotice` "Could not load the forms. Try again." (a different notice style from
the rest of More) ✓ · test `FormTemplatesUITests` ✓.
**Breaks:** a fourth save style (floating dock); its Add is a row inside the list, not the header. Health form → its
page → Questions is two pushes for one thing.
**Shared with:** the booking web page's health form (WB-27 and after), the client record's health answers, Before you
start (update after 6 months, D252).
**Canvas:** partly in formularios-fluxos (F15a, A19-detalhe); the questions screen itself is in no canvas (unsure: no
board found by name).

### 2.3 What to record (MA-40, MA-41, MA-109, MA-126, MA-127, MA-129, MA-132)
**Files:** `RecordTemplate/RecordTemplateView`, `RecordTemplateContentView` (+`Sections`), `Rows/TemplateFieldRow`,
`Support/*`, `Shared/RecordFields/*`.
**Reached from:** More › What to record · Quick access · AI settings (hidden) · the record and the visit form open the
same field editor (`View+NewRecordField`, `View+RecordFieldEditor`).
**Shows (native list):**
- a segmented row "About the client / Each visit" with one line of what it means
- Profession (menu; only with two or more professions)
- notices (save, services) in a `NoticeStack`
- **About the client:** "Yours" (+ in the header, footer "Allergies, sensitivities… are already there"), "Before the
  first visit" switches, "Off"
- **Each visit:** "In use" (+ in the header), "Off"
- Rows: name and a line ("Choices · 4 options · needed · added by you · only Facial · in Important to know").
  Swipe leading: Turn off / on; trailing: Delete (her own); menu; Edit reorders.
**States:** E: `EmptyState` "Nothing to set up yet" + Try again ✓ · L ✓ · Er ✓ · limit of own fields ✓ · AX
(`dynamicTypeSize` ×10) ✓ · snapshot `MoreClientRowsSnapshotTests` ✓ · audited (`MoreAuditUITests`) ✓.
**Breaks:** segmented tabs at the top (allowed by D187); a leading swipe to switch off (hidden).
**New to apps:**
- "Needed to finalize" and "Show in Important to know" are rules to learn.
- The field's answers live here (Options) **and** in Saved options: two places for the same words.
**Shared with:** the client record (About, Important to know), the visit form (fields in use, "needed"), Before you
start, the booking form ("Before the first visit" items go to the web), onboarding (defaults per profession; the
record step was removed in routine-a).
**Canvas:** the record and visit boards of formularios-r2 / ficha-2026-12 draw the use; this setup screen has no
canvas of its own.

### 2.4 Field editor and new field (sheet; MA-42, MA-43, MA-106, MA-107, MA-110, MA-128, MA-131, MA-133), Options (push), Appears in (sheet; MA-130), Answers (sheet)
**Files:** `RecordTemplate/Sheets/FieldEditorSheet` (356), `FieldKindChoice`, `FieldOptionsSection`, `FieldOptionsPage`,
`FieldServicesSheet`, `FieldAnswersSheet`, `FieldDeletionDialog`, `FieldOptionDeletionDialog`,
`Shared/RecordFields/NewRecordFieldSheet`, `FieldPlaceNotice`.
**Shows:**
- The editor: where it lives (client or visit notice), Name, type (a list with a check, locked after creation), Options
  (push: rows typed in place), In use switch, "Show in Important to know" (client) or "Needed to finalize" (visit),
  "Appears in" (push), Unit, "Restore your profession's options", Delete field. **Save/Add in the toolbar**
  (`SheetConfirmButton`, "Saving…").
- "Appears in" sheet: Every service, or switches per service by category; **Done in the toolbar**.
- "Options" (answers) sheet: swipe Remove, Restore; **✓ in the toolbar** (`ToolbarConfirmButton`), **Edit in the bottom
  bar**.
**States:** "deleted on another device", limit ✓ · validation ✓ · discard check ✓.
**Breaks:** three confirm buttons in one flow (`SheetConfirmButton` "Save", "Done", ✓), and Edit in a bottom bar (the
only one in More).
**Shared with:** the visit form (`TreatmentOptionActions`, `VisitFieldEditor`) and the record: any change here is seen
mid-visit.

### 2.5 Saved options (MA-44, MA-111), one list (MA-45, MA-46, MA-48), Edit option (sheet; MA-47)
**Files:** `Personalization/PersonalizationView`, `SavedAnswersContentView`, `SavedAnswerListView` (215),
`Rows/SavedAnswerRow`, `Sheets/SavedAnswerEditSheet`, `Sheets/SavedOptionEditing`, `Support/*`.
**Shows:**
- The index: "Ready words that show up when you write.", lists by place (from the visit, from the record), "Other lists"
  with a **Products** row.
- One list: Options (+ in the header, Edit in the toolbar), Archived (Restore), the footer "Swipe to archive or delete.
  What's already written stays as it is."
- Edit option: the name, "Used in N records. They keep the old words." (before → after), Archive / Delete under more
  options; Save.
**States:** E: `EmptyState` "Nothing saved yet" + New option ✓ · **Er: a system alert "Not saved" with Close** (the only
screen in More that reports a save failure with an alert) ✓ · duplicate ✓.
**Breaks:** the footer teaches a swipe; an alert where every other screen uses an inline notice or a toast.
**New to apps:** "Saved options" and "Fill in with one tap" do not say these are the answers of her record fields.
**Merge candidate:** with What to record (each field's options are the same thing; section 9).

### 2.6 Tags (MA-49, MA-112) and Tag editor (sheet; MA-50)
**Files:** `Tags/TagsContentView` (195), `Rows/TagRow`, `Sheets/TagEditorSheet`, `Sheets/TagDeletionDialog`, `Support/*`.
**Reached from:** More › Tags · the client form's tags (`ClientTagList` opens the same editor).
**Shows:**
- The list: "To sort and find clients in your list.", notices, "Same tag twice", "Your tags" (+ in the header), **Edit as
  primaryAction** in the toolbar, swipe "Delete tag" with the count "N people will lose this tag", the footer "Only you
  see your tags."
- The editor: Name, Color (a list with a check and the dot, D166), Delete, "Add" / "Save" at the bottom.
**States:** E: `EmptyState` ✓ · L ✓ · Er ✓ · audited ✓.
**Breaks:** Edit sits as `primaryAction` here and `topBarTrailing` in Services, Add-ons and Categories (it may land the
same; unsure without a capture).
**New to apps:** no "show the clients with this tag" from here (the old flow map lists it as an idea).
**Shared with:** Clients tab filters and rows, the new client form.

### 2.7 Import clients (sheet; CL-18, CL-20, CL-31; from More, Integrations, the Clients tab and New client)
**Files:** `Clients/Import/ImportClientsView`, `ImportClientsFlowView`, `Steps/ImportSourcesView`, `ImportMappingView`,
`ImportChooseView`, `ImportResultView`, `Cards/ImportPlanSummary`, `Rows/*`, `ImportWorkingOverlay`.
**Shows:**
1. Sources: "Names and phones will do…", iPhone contacts / Spreadsheet (CSV), the footer "Only the contacts you
   choose are read…", the registration counter (`RegistrationLimitNote`), the permission problem with Open Settings.
2. Columns (spreadsheet only): file, rows, "First row has column titles" switch, a menu per column, Preview,
   "Choose the column that has the names", **Continue (bottom bar)**.
3. Choose: "Who to import" with Select all / Clear, "Try a small group" (menu), rows with checks, skipped entries,
   "Before you import" (new / already in list / free left / registered now / waiting), **"Import N" (bottom bar)**.
4. Result: "N new clients", duplicates, skipped, "N more need a plan" with "Import the rest" / "See plans", "View
   clients".
5. The paywall sheet at the limit.
Back and Cancel in the toolbar; swipe-down off.
**States:** E: "Nothing to import" ✓ · L: working overlay ✓ · Er: problems as `InlineNotice` ✓ · Pro: plan summary,
paywall ✓ · unavailable state ✓ · audited (`ImportAuditUITests`) ✓.
**Breaks:** the More row says "Import clients"; Integrations says "Import contacts" for the same sheet.
**Shared with:** Clients tab (empty state, menu), New client, Integrations, Plan (the paywall).

---

## 3. Messages

### 3.1 Quick replies (MA-36) and the message editor (sheet; MA-37)
**Files:** `QuickReplies/QuickRepliesView` (+ content), `Rows/QuickReplyRow`, `Sheets/QuickReplyEditorSheet`,
`Support/*`.
**Reached from:** More › Quick replies · No-show protection › Quick replies · Message client › "Edit templates"
(`MessageClient`) · the quick-reply choice list (`QuickReplyChoiceList` opens the editor).
**Shows:**
- The list: one row per message (reminder, aftercare, how did it go, no-show, cancelled, return due, birthday, your own),
  + in the header.
- The editor: name, the text, **word chips that insert a word** ("Client's name", "Date", "Time", "Service", "Your
  link"), a live preview with a sample client, the "no link" note, "Back to the original text", Delete (own messages),
  **"Save message" at the bottom.**
**States:** E: only her own section can be empty ✓ · Er ✓ · LT: the preview wraps ✓ · RTL: `MessageBubble` mirrors ✓.
**Breaks:** none against the language (the chips add a word, an allowed capsule); the live preview is the "show the
result" model.
**Shared with:** the send queue (Alerts › To send), Message client, the no-show and cancel flows, reminders by WhatsApp
(the texts), and the e-mail reminder, which has its own server text (unsure if the two match by design).

### 3.2 Messages to send (push; no MA code)
**Files:** `SendQueue/SendQueueSettingsView`, `SendQueueSettingsViewModel`, `Support/*`.
**Reached from:** More › Messages to send **only**: Alerts' "To send" list, where these messages appear, has no door
to it (the route is used only by `MoreView` and `MoreTab`).
**Shows (scroll of cards, autosave):**
- "Notifications": "Tell me when messages are waiting" switch.
- "Messages": one switch per kind (Reminder, Aftercare, How did it go, No-show, Cancelled, Time to come back, Not back
  yet, Reaction follow-up, Birthday), each with its time picker or an hours menu ("The evening before, at").
- A footer.
**States:** save error ✓ · Off — · 1st: defaults on ✓ · test `SendQueueUITests` ✓.
**Breaks:**
- **The reminder switch and hour are the same settings** (`clientRemindersEnabled`, `reminderTimeMinutes`) as
  Notifications' "Reminders for your clients" and "Ready the day before at". Two screens, two names for one value
  ("The evening before, at" vs "Ready the day before at").
- `.clock` icon shared with Availability.
**New to apps:** nothing shows a sample of when and what will be suggested; the canvas fila-envio has the "each client's
own time" picture to borrow.
**Shared with:** Alerts › To send (D176), the push "messages waiting", reminders by e-mail (the hour).
**Canvas:** `fila-envio-2026-12` (approved) draws Alerts, not this settings screen (no board found under "Mais", "Mensagens
para enviar" or "O que sugerir"; unsure).

---

## 4. Preferences

### 4.1 Your plan (MA-57 to MA-61) and its sheets
**Files:** `Plan/PlanView`, `PlanContentView`, `Cards/PlanHero`, `PlanMemberCard`, `PlanBenefitList`, `PlanPeriodChoice`,
`Sections/*`, `Sheets/PlanIncludesSheet`, `PlanWelcomeView`, `Shared/Registration/PaywallSheet`, `LegalNoticeSheet`.
**Reached from:** More · Quick access · Help answer · the paywall sheet from Home, the Inbox booking request, New client,
the registration counter line, Import, and Forms (`FormsProSheet`) · App Store promoted purchase.
**Shows (on the mist):**
- Without Pro: the hero "Bello Hub PRO" with its line per door, "Your whole business, no limits", benefits, Annual
  / Monthly (a list with a check, "Save X" beside Annual, D178), "Get Pro", notices (restored, nothing to restore,
  pending, failed), "Cancel anytime · Billed by Apple", Restore purchases · Terms · Privacy.
- With Pro: the member card, Manage subscription (Apple sheet), "What Pro includes" (sheet), the same legal line.
- Payment failed: "Update payment".
- After buying: `PlanWelcomeView` (cover).
**States:** L: `Skeleton` while prices load ✓ · Er: no products, purchase failed ✓ · Off: prices unavailable ✓ · Pro all
states ✓ (`PlanStatesUITests`, `PlanFitsUITests`, `LargerTextUITests`) · LT/AX ✓ · RTL/LD ✓.
**DEBUG only, keep out of the canvas:** `PlanTestingAccessSection` and `PlanTestResetSection` (`#if DEBUG` in
`PlanContentView`).
**Breaks:** the legal notices appear here and in Privacy (`LegalNoticeSheet` from both). `.star` icon shared with
Training.
**Canvas:** **`plano-pro-2026-12` v4, approved (D178).** Align only.

### 4.2 Appearance (no MA code)
**Files:** `Appearance/AppearanceView`, `Rows/BackgroundChoiceTile`.
**Shows (on the mist):** "Background": two picture tiles, Mist / Plain; "Light or dark": Same as iPhone / Light / Dark (a
list with a check); a `FooterNote` about Reduce Motion. Applies at once. No view model.
**States:** E/L/Er — · AX: `BackgroundChoiceTileSnapshotTests` ✓ · test `AppearanceUITests` ✓.
**Breaks:** none. **Canvas:** `fundo-2026-12` (approved, D174). Align only.
**Shared with:** every screen with a mist (`allowsMist`), the client record's top.

### 4.3 Notifications (MA-38, MA-39)
**Files:** `NotificationSettings/NotificationSettingsView` (+ content, view model).
**Shows:**
- The permission line: "Turn on notifications" (ask) or "Notifications are off in Settings" with Open Settings.
- "For you": New bookings, Cancellations (with "from your page" note), Client check-ins, Follow-ups due, Client
  birthdays, Daily summary (+ time), Records to finish.
- "Quiet hours": switch, From, Until.
- "For your clients": Reminders switch, "Ready the day before at" (time).
- A privacy note, "Open Privacy and security".
**States:** permission denied / not asked ✓ · save error (server prefs, `setNotificationPrefs`) ✓ · Off ? (unsure how a
failed server write shows) · audited ✓.
**Breaks:** the client reminders block duplicates Messages to send (see 3.2). The bell icon is fine.
**Shared with:** push from the server (each switch decides a kind of push), the daily summary, quiet hours on the
server, reminders by e-mail.

### 4.4 Integrations (MA-56)
**Files:** `Integrations/IntegrationsView` (+ content).
**Shows:**
- "Calendars": "Apple Calendar" switch (or "Calendar access is off" → Settings).
- "Messages and links": WhatsApp (a static line that says how it works), "Instagram bio link" (push to Share your link).
- "Clients": "Import contacts" (sheet).
**States:** calendar denied ✓ · audited ✓.
**Breaks:** a screen of three doors, two of which go elsewhere (Share your link, Import). A static row that looks
tappable (WhatsApp).
**New to apps:** "Integrations" is a word for developers. The calendar switch is the only real setting.
**Shared with:** the agenda (Apple Calendar sync, D-calendar; Privacy's "Hide names in Apple Calendar" is the same
feature in another screen).
**Merge candidate:** yes (section 9).

### 4.5 Privacy and security (MA-62, MA-63, MA-64, MA-67 to MA-70, MA-115, MA-125)
**Files:** `Privacy/PrivacyView`, `PrivacyContentView`, `Sections/*`, `Rows/*`, `Sheets/*`,
`Shared/Clients/ClientPickerSheet`, `AnsweredRequestsList`.
**Reached from:** More · the iCloud-full line on More and on Quick access's profile card · Notifications' link · Help
answer.
**Shows:**
- "Where your data lives" (static rows): On this iPhone, In your iCloud (with the sync line), On Bello Hub servers,
  Nowhere else, "Booking form key" (jargon), iCloud note.
- "Lock": Lock switch, "Lock after" menu.
- "Photos and names": a static line and "Hide names in Apple Calendar" switch.
- "Client data": Export all my data (push), "Export or delete one client's data" (client picker sheet → the client's
  edit screen), retention line.
- "Advanced": "Replace form key" (anchored confirmation).
- "Legal": notices (`LegalNoticeSheet`), the requests answered (`AnsweredRequestsList`).
**States:** sync states (synced, waiting, iCloud full, off) ✓ · replace key progress and error ✓ · audited ✓.
**Breaks:** five static rows that look like settings; "Booking form key" and "Replace form key" are jargon a
non-technical owner cannot judge.
**New to apps:** the screen explains more than it sets. Export one client goes through a picker and ends on a different
screen (the client's edit).
**To come (approved):** `aparelhos-chaves-2026-12` K15 to K19 adds "Devices and key" right after Lock (list of devices,
recovery key, swipe Remove, detail, removed notice). The refinement canvas must leave room for it, not redraw it.
**Stale:** MA-65, MA-66 (and EN-23) are captures of the removed backup key (D203).

### 4.6 Export all (push; EN-32)
**Files:** `ExportAll/ExportAllView` (+ content, view model).
**Reached from:** Privacy · Help answer · Delete account's "Export my data first" (sheet).
**Shows:** what it includes (rows), Photos switch, Delivery, **"Prepare my export"** → progress → "Ready" status line,
"Save or share", "Start over", footer.
**States:** preparing, ready, failed ✓ · audited (`AccountAuditUITests`) ✓.
**Breaks:** pushed in one door, a sheet in another.

### 4.7 Help and support (MA-74 to MA-76), Licenses (MA-134)
**Files:** `Help/HelpView` (+ content), `Support/HelpTopics`, `SupportContact`, `HelpNoMailNotice`, `Licenses/*`.
**Shows:**
- "Common questions": five that open in place, each with a link to the screen it talks about (Privacy, Plan,
  Booking page, Export, Clients).
- "Need a person?": Write to support (Mail) or the no-mail notice with the address to copy, Send feedback.
- Software licenses (push).
- "Send problem reports" (only when there are reports).
- Report an accessibility problem.
**States:** no Mail ✓ (`HelpNoMailNoticeSnapshotTests`) · audited ✓.
**Breaks:** none big; five questions only.
**Shared with:** Locked ("Can't open it?" uses the same support contact).

---

## 5. Account

### 5.1 Profile card and her photo (on More and Quick access)
**Files:** `Shared/Settings/ProfileHeader`, `Shared/Photo/EditablePhotoAvatar` (+ its menu, viewer and framing).
**Shows:** the photo (or initials) with a menu: View photo, Crop, Choose from library, Take photo, Remove photo. The
viewer is a full-screen cover; Crop opens the framing screen.
**States:** no photo (initials) ✓ · iCloud full line ✓.
**Breaks:** a tap on the card opens Account, a tap on the photo opens a menu: two actions in one card, hard to guess for
someone new to apps.
**Shared with:** Account (88 pt, same menu), the booking page photo (D-photo, "This photo also shows on your booking
page"), Quick access.

### 5.2 Account (EN-24, EN-25, EN-26)
**Files:** `Account/AccountView`, `AccountContentView` (273), `AccountViewModel`, `Rows/*`, `Shared/Fields/SocialHandleField`.
**Reached from:** More's card and Account row · Quick access's card.
**Shows (scroll of cards, plain page):**
- Photo (88 pt) with "This photo also shows on your booking page".
- "Profile": Your name, Business name (Optional), Instagram (`SocialHandleField`).
- "Details": Sign-in phone (a fact), Profession (push), Booking link (a fact; **Copy only in a long-press menu**).
- "Preferences": Language and region (push).
- "Session": Sign out ("Your records stay on this iPhone", anchored confirmation "Sign out of Bello Hub?"), Delete
  account (red, sheet).
- **Save as ✓ in the toolbar**; leaving with changes asks.
**States:** save error ✓ · validation (name empty or long) ✓ · Off: the profile publishes to the page later ✓ ·
audited (`AccountAuditUITests`) ✓.
**Breaks:**
- Plain page; save in the toolbar (here) vs at the bottom (editors) vs autosave (settings).
- Copy hidden in a long-press (Booking page shows Copy as a button).
- **Language and region is here, under "Preferences", while More has its own Preferences section without it.**
**New to apps:** the ✓ in the corner is easy to miss after typing a name.
**Shared with:** the booking page (name, business name, Instagram, photo), the More and Quick access card, onboarding's About
step (the same fields).

### 5.3 Profession (push; EN-27)
**Files:** `Account/Profession/ProfessionEditView` (+ view model), `Shared/Professions/ProfessionChoiceGrid`.
**Shows:** "Changes what the record suggests, not your services", the profession grid (several can be chosen, D180
names), ✓ Save in the toolbar.
**States:** none chosen blocks Save ✓ · test `ProfessionEditUITests` ✓.
**Breaks:** a grid of cards, the onboarding look, inside settings where the rest are lists.
**Shared with:** onboarding's Profession step (the same grid), What to record (the defaults per profession, its
Profession menu), Forms gallery filter, Booking page's "Suggested for", the web page subtitle.

### 5.4 Language and region (MA-71 to MA-73, MA-116 to MA-124) and its lists
**Files:** `LanguageRegion/*` (15 files): `LanguageRegionView`, content, view model, `RegionChoiceRow`, `TimeZoneChoiceList`,
`CurrencyChoiceList`, `PageLanguagesSection`, `MessagesPreviewSection`, rules.
**Reached from:** Account › Language and region · Quick access (path [.account, .languageRegion]) · the time-zone notice
(Home and Calendar).
**Shows:**
- App language (a `ChoiceLink` that **applies at once**: every open screen follows it)
- Region, Time zone, Message and page language
- "What this sets" (read-only rows)
- Currency, Week and clock (two segmented rows)
- "Messages preview" (a sample bubble)
- Word for clients (menu)
- Page languages
- **✓ Save in the toolbar for everything but App language**; Back becomes Cancel with changes.
**States:** save error ✓ · time-zone mismatch ✓ · audited (`LocalizationScreenshotUITests`, `LanguageRegionRowsUITests`) ✓
· RTL ✓.
**Breaks:** two save models in one screen. Nine blocks. "What this sets" teaches rather than shows.
**New to apps:** the most important one (App language) behaves unlike its neighbours.
**Shared with:** the whole app's dates, money, week start; the client word in More, Home and Clients; message language;
the web page languages (WB); e-mails and push language (server).

### 5.5 Sign out (confirmation) and Delete account (sheet; EN-28 to EN-38)
**Files:** `Account/Sheets/DeleteAccountSheet`, `AccountDeletedSheet`, `Support/AccountDeletionFlow`.
**Shows:**
1. Offer: "Before you go", "Export my data first" (Export all, as a sheet), "Continue to delete", notices about upcoming
   visits (known and unknown) and the Apple subscription with "Manage subscription".
2. Confirm: "Delete everything?", what goes, the other devices line, the Apple confirmation, **"Delete my account"**,
   progress.
3. Done: the deleted sheet, three variants.
**States:** offline, server error, Apple subscription active ✓ · audited ✓.
**Breaks:** none against the language: confirm only the irreversible, and it is irreversible.
**Shared with:** server (account deletion, booking page taken down, clients' pending visits), App Store subscription.

### 5.6 Lock now and Locked
**Files:** the row in `MoreView`, `Locked/LockedView`.
**Shows:** an action row on More (and Quick access); the Locked screen: "Bello Hub is locked", "Client information is
protected.", Unlock with Face ID, "Can't open it?" (support or sign out), key notices.
**Breaks:** an action at the bottom of a list of doors. Locked is a safety screen kept still on purpose (D165): **out of
the canvas**, only the row.

---

## 6. Routes with no door in v1

| Route | Files | Why it stays out |
|---|---|---|
| `.team` | `Team/TeamView` (a static "Teams are coming later") | D62-13: team accounts after v1 |
| `.aiSettings` | `AISettings/*` (status chips, cloud switch "Not available yet", how it works, What to record link, Review before saving locked on, voice language) | D83: hidden until it exists |

Both are kept out of the canvas. If the cleanup review wants, they can leave `MoreRoute` until they come back (a code
question, not a design one).

---

## 7. What already has a canvas

| Canvas | Where | Status | Covers in More | What the new canvas does |
|---|---|---|---|---|
| formularios-fluxos-2026-12 | w36, `design/forms-flows-canvas` | Approved 2026-12-08, built P1 to P9 | M1 (the row), the whole Forms group | One pointer board; align save, notices, mist |
| aparelhos-chaves-2026-12 | w44, `design/multi-device-keys-canvas` | Approved 2026-12-10, not built | K15 to K19: Privacy › Devices and key | Leave the slot in Privacy; draw nothing new there |
| servicos-editor-2026-12 | w47, `design/services-editor-canvas` | 55 screens, waiting for the owner | Services list, editor, categories, package, add-on, Booking page top and "Go online", Home card | Take its decisions as given; do not draw Services again |
| servicos-2026-12 | design/prototype | Built (D182 to D185) | Services blocks by category | Base of the one above |
| plano-pro-2026-12 v4 | design/prototype | Approved (D178), built | Your plan, paywall | Align only |
| fundo-2026-12 | design/prototype | Approved (D174), built | Appearance, the More row | Align only |
| fila-envio-2026-12 | design/prototype | Approved (D176) | Alerts › To send (not the settings screen) | Draw "Messages to send" in its language |
| cores-2026-12 | design/prototype | Approved (D158) | Icon tiles of More ("mais1-depois") | Fix the shared icons under D167 |
| choices-2026-11 | design/prototype | Approved (D108) | `ChoiceLink` and lists with a check | The rule for every option |
| welcome-agenda-plan-2026-11 | design/prototype | Approved | Plan's welcome | Align only |

Nothing in More outside these has its own canvas: Booking page below the card, Share your link, Where you see clients,
WhatsApp, Cancellations, No-show, Availability, Training, Products, What to record, Saved options, Tags, Import,
Quick replies, Messages to send, Notifications, Integrations, Privacy (beyond K15), Export, Help, Account, Language and
region.

---

## 8. Inconsistencies between screens

Each item: what differs, the screens, and **one rule** to apply everywhere. Ordered by how much the owner would notice
them. The first 15 are the top list. Each of the 15 carries a tag: **follows** (the rule is already decided; the code
or a screen lags), **reopens** (a decision or `more-map.md` chose otherwise; the rule is a proposal for the owner,
drawn as "today → proposal"), or **new** (nothing decided yet).

1. **The background.** *Reopens `more-map.md` (D166), which kept these screens as they are; D174 lets her pick Plain for the whole app.* Mist on More, Forms, Plan, Appearance and an empty Services; plain on the 30-odd other screens,
   so the mist turns on and off as she taps in. Screens: all. **Rule:** a screen pushed from More has the same
   background as More (mist, or plain when she chose Plain, D174); sheets keep the system sheet surface.
2. **How a change is saved: seven ways.** *Reopens D107 in part (sheets and toolbars use the system ✓); the reason is the owner's 2026-12-10 rule, "the important button never hides".* Toolbar ✓ (Account, Profession, Language and region, Field answers), toolbar
   word ("Save package", "Save service" on an option, the own-question sheet), `SheetConfirmButton` (field editor),
   bottom button (service, add-on, product, credential, tag, quick reply, pause, hours, break, day off, import),
   floating dock (Questions you ask), an inline Save in the page (Share your link, Where you see clients, WhatsApp),
   autosave (Booking page, policies, What to record, Messages to send, Notifications, Integrations, Privacy, Appearance,
   the registration field). **Rule:** settings screens save themselves (autosave, with the "Changes save automatically"
   line once); anything typed in a sheet has one orange "Save …" at the bottom; never ✓ in a corner, never an inline
   Save in a page.
3. **The important button changes or jumps** *Follows the owner's 2026-12-10 rule and servicos-editor B2/B3.* (the owner's "new to apps" rule). Booking page's main button is "Choose
   your link", "Add a service" or "Go online" and jumps to another screen. Screens: Booking page, Share your link,
   readiness list, Home card. **Rule:** one button, always the same words ("Go online"); a tap shows in place what is
   missing (servicos-editor B2/B3).
4. **Things filled for one result live in 6 screens.** *New (from "related things filled in one place").* Her page needs link, place, WhatsApp, services, hours, policies,
   photo and credentials; each is a push from Booking page or a row in More. **Rule:** what clients see on her page is
   filled from the Booking page, in place where it is short (WhatsApp, photo, credentials switch), with a push only for
   long lists (services, hours).
5. **The same setting in two screens.** *New; reopens SET-21 for the buffer, which was put in two places on purpose.* Client reminders (Notifications "Ready the day before at" vs Messages to send
   "The evening before, at"); buffer (Booking rules vs Availability); Apple Calendar (Integrations switch vs Privacy
   "Hide names in Apple Calendar"); the legal notices (Plan and Privacy). **Rule:** one home per setting; the other
   screen shows a row that opens it, with the value as its line.
6. **On / off done three ways.** *New.* A switch inside the row (Add-ons, weekdays), a trailing swipe "Switch off" (Services),
   a leading swipe "Turn off" (What to record). **Rule:** a thing that can be off shows a switch in its row; swipes only
   delete.
7. **Add done four ways.** *Follows D167 and `more-map.md`; only Categories and Questions lag.* A "+" menu in the toolbar (Services), + in the section header (Products, Add-ons, Tags,
   Quick replies, Credentials, Saved list, What to record, Availability), a row at the end (Categories "New category",
   Questions "Add a question"), big buttons (Forms, approved). **Rule:** + in the header of the list it adds to (D167);
   Forms stays as approved.
8. **Options shown as cards.** *Reopens the `ChoiceCard` uses in DESIGN.md (D115 workplace cards, "Who sees it") outside onboarding; D108 already says 2 to 5 fixed options are an inline picker.* Cancellations (two pairs), No-show actions, Where you see clients mode, Profession grid,
   against "a list with a check" (D108). **Rule:** a list with a check; cards only in onboarding, where a picture helps.
9. **Names typed in a system alert.** *Reopens D108, which names "the tag alert" as the New … editor.* New category and Rename category use an alert with a field; every other name is a
   sheet. **Rule:** a name is typed in the same small sheet everywhere (or in place in the list).
10. **Two icons for two things share one.** *Follows D167.* star (Your plan, Training), clock (Availability, Messages to send), globe
    (Booking page, Language and region, Privacy's servers row), link (Integrations, Instagram row). **Rule:** D167, one
    thing, one icon: give Training, Messages to send and Language and region their own.
11. **Rows that say what they hold vs rows that say nothing.** *New (extends the D174 Appearance line).* 13 rows of More have a line, 7 do not. **Rule:** every
    row of the More index has one line with its state (Services "12 services", Notifications "On · quiet 22:00–8:00",
    Privacy "Locks after 5 min").
12. **Language and region under Account; Appearance under Preferences.** *New; Quick access already treats it as a preference.* Quick access shows Language and region as a
    preference. **Rule:** settings of the app go in Preferences; Account holds who she is (name, photo, profession,
    sign out, delete).
13. **Save errors three ways.** *Follows D125 (notice levels).* `ErrorNotice` cards (most), `InlineNotice` (Questions you ask), a system alert "Not
    saved" (Saved options), toasts with Try again (autosave screens). **Rule:** autosave fails with a toast and Try
    again; a sheet shows the error above its Save button; no alerts.
14. **Empty states two ways.** *Follows `more-map.md` (empty states).* `EmptyState` with a button (Services, Products, Tags, Saved options) vs a grey line
    (Credentials "No courses…", Availability breaks and days off). **Rule:** a whole empty screen uses `EmptyState` with
    its one action; an empty block inside a screen uses one line and the header +.
15. **Previews: inline, in a sheet, or none.** *Follows the owner's 2026-12-10 "show results live".* Live preview inline (Quick replies, Cancellations "What clients read",
    Add-ons card, Booking page "What clients see"), Where you see clients "What clients see"), a sheet (Credentials), none
    (Messages to send, WhatsApp, Notifications). **Rule:** a setting that clients see shows the result inline,
    right below the control (the "show the result live" rule).
16. **Wrong label: "Save service" on the option sheet** (`services.editor.save` reused in `ServiceOptionSheet`). **Rule:**
    each Save names its object.
17. **Save names in one flow.** Availability's sheets: "Save hours", "Save break", "Save", "Save my new hours". **Rule:**
    "Save" + the object, or just "Save" everywhere, decided once by the copywriter.
18. **Section title vs row title.** "Where you work" (section) / "Where you see clients" (row and screen); "Import
    clients" (More) / "Import contacts" (Integrations); "Buffer between clients" / "Time between clients" + "Buffer".
    **Rule:** one name per thing, used in the row, the screen title and every door.
19. **Edit button in different places.** `topBarTrailing` (Services, Add-ons, Categories), `primaryAction` (Tags), bottom
    bar (Field answers). **Rule:** Edit, when a list needs reordering, is in the same toolbar place; with + in headers,
    one control in the corner.
20. **Teaching footers.** "Drag to reorder…", "Swipe to archive or delete…", "To send a form, tap Send form…".
    **Rule:** no line that teaches a gesture; the action is visible (a button or a menu).
21. **Two containers.** Native `List` vs `ScrollView` + `ListCard` (section 0). The look matches today, but spacing,
    headers and swipes differ. **Rule:** lists of her things are native lists; settings are cards; the canvas draws
    both with the same section header and row heights.
22. **Pushed in one door, a sheet in another.** Export all (push from Privacy, sheet from Delete account), Import (sheet
    from More, Integrations, Clients), Share your link (push from Booking page and Integrations). **Rule:** a screen
    opened from a list is a push; a task started from another task is a sheet.
23. **Static rows that look tappable.** Privacy's "Where your data lives" rows, Integrations' WhatsApp row, Account's
    Sign-in phone and Booking link. **Rule:** a fact is a line of text, not a row with an icon tile.
24. **Two actions in one card.** The profile card (tap = Account, photo = menu). **Rule:** the card opens Account; the
    photo menu lives in Account.

---

## 9. Duplicate doors and screens that could merge

**Doors (the same screen from several places):**

| Screen | Doors | Note |
|---|---|---|
| Products | More, Services links, Saved options › Other lists, Quick access | servicos-editor drops the Services link |
| Import clients | More, Integrations, Clients tab, New client | the label differs ("Import contacts") |
| Share your link | Booking page card, its row, readiness row, Integrations › Instagram | fine inside Booking page; Integrations is a back door |
| Availability | More, Booking rules, readiness, Quick access, Calendar, Home | fine: a daily door |
| No-show protection | Booking rules, Cancellations, appointment no-show screens | fine; see the merge below |
| Quick replies | More, No-show, Message client, choice list | fine |
| Language and region | Account, Quick access, time-zone notice | Quick access skips Account; More does not |
| Export all | Privacy, Help, Delete account | push vs sheet |
| Legal notices | Plan, Privacy | one home is enough |
| Client reminders | Notifications, Messages to send | one value, two names |

**Merges to propose on the canvas (each needs the owner's yes; nothing here is decided):**
1. **Cancellations + No-show** → one "Cancellations and no-shows" screen: free period, what counts, the limit, what
   clients read. They already link to each other and share the free period.
2. **Training and credentials into Booking page**: a "Your page" block with photo, WhatsApp, credentials switch and
   list. It exists only for the page.
3. **What to record + Saved options**: each field's options already live in the field editor; Saved options' lists are
   the same words. One home: the field (Saved options keeps only the lists that are not fields, if any; unsure which).
4. **Products into Saved options or into What to record** ("Products you use", a list used in visits).
5. **Integrations dissolved**: Apple Calendar to Privacy or a "Calendar" row in Preferences; Instagram bio stays in Share
   your link; Import stays in Clients. One fewer word for someone new to apps.
6. **Client reminders**: the hour lives in Messages to send; Notifications shows one row that opens it.
7. **More index regrouped**, from 5 sections and 20 rows to 4 groups: Your page (Booking page, Services, Availability),
   Your clients (Forms, What to record, Tags, Import), Messages (Quick replies, Messages to send), Preferences and
   account (Plan, Appearance, Notifications, Language and region, Privacy, Help, Account), with Lock now on the card or
   in Privacy.

---

## 10. Impact map

What changes elsewhere if each part of More changes. "Shared code" means the same Swift view or component is used
there; "data" means the value is read there.

| More part | Onboarding | Home | Client record and visit | Agenda | Alerts | Web page | E-mail | Push |
|---|---|---|---|---|---|---|---|---|
| More index rows, icons, lines | — | **Quick access** repeats 8 rows, the card and Lock now (shared code: `ProfileHeader`, `SettingsSubtitles`, `BookingLinkCard`) | — | — | — | — | — | — |
| Profile card, photo, name | About step (same fields) | Quick access card | — | — | — | photo, name, business, Instagram | sender name ? | — |
| Services, editor, packages, add-ons, categories | Services step (`ServicesStepView`, custom service sheet) | setup card (H2) | visit's service, Before you start (consent, photos, patch test) | New / Edit appointment (`NewServiceSheet`) | — | WB-07 services, options, packages, add-ons, price display | confirmation text (service name) | — |
| Booking page: link card, readiness, go online | Ready step (`ReadinessChecklist`, `ReadyLinkSheet`, `LinkAddressField`) | page status line, Quick access card | — | link card, sync line | — | the whole page, pause message | link in every e-mail | page live / paused ? |
| Where you see clients | Workplace step (`WorkplaceModeCards`, `WorkplaceAddressRow`, `ServiceAreaField`) | — | — | address in appointment | — | address, home visits (D236) | address, .ics | — |
| WhatsApp for clients | About step (`PhoneNumberField`) | — | — | — | — | WhatsApp button | — | — |
| Cancellations, No-show | — | — | no-show mark and history | appointment actions | requests to change | WB-22/23 change and cancel, rule texts | reminder text with the rule | cancellations |
| Availability | (hours default) | — | — | Calendar hours, day off | — | free times | — | — |
| Training and credentials | — | — | — | — | — | WB-02 | — | — |
| Forms and consents | — | to sort out | Documents, Before you start | — | answers to review | health form, forms by link | form links | answered |
| What to record, Saved options, Products | (profession defaults) | — | record, Important to know, visit form, products in a visit | — | records to finish | "Before the first visit" items | — | — |
| Tags | — | — | client tags | — | — | — | — | — |
| Import | — | — | new clients | — | — | — | — | — |
| Quick replies | — | — | Message client | — | To send (texts) | — | — | — |
| Messages to send | — | — | — | — | **To send** list (D176) | — | reminder hour | messages waiting |
| Plan, paywall | — | paywall at the 11th | New client paywall | — | Inbox booking request | — | — | — |
| Appearance | — | mist on Home | mist on the record | — | — | — | — | — |
| Notifications | — | daily summary | — | — | — | — | e-mail reminder hour | every kind of push, quiet hours |
| Integrations (Apple Calendar) | — | — | — | Apple Calendar sync | — | — | — | — |
| Privacy (lock, export, form key, devices) | — | — | export one client, delete | — | — | form key encrypts web answers | — | — |
| Account, Profession, Language and region | About, Profession steps (`ProfessionChoiceGrid`) | time-zone notice | record defaults per profession, client word | dates, week start, clock | — | page languages, profession line | language | language |

**Main impacts in short:**
- **Onboarding** shares 7 components with More: the workplace cards, address row, area field, profession grid, link field,
  readiness list and phone field (+ the service sheet). Redrawing them in More redraws onboarding; the canvas needs
  one onboarding board per shared piece (5 boards).
- **Home Quick access** mirrors More's index (rows, lines, icons, card): any regroup of More must be drawn on Quick
  access too (2 boards).
- **The web page** shows everything in Business: Booking page, services, credentials, policies, WhatsApp, photo,
  workplace. Each merge must keep the page's sources (web boards only where the client view changes).
- **Alerts** reads Messages to send and quick-reply texts; the reminder merge touches the send queue and the e-mail
  reminder hour (server).
- **Push** follows Notifications (server prefs): merges there must keep every pref key.

---

## 11. Proposed canvas outline

The canvas follows the last approved one (formularios-fluxos, in the services-editor format): dark theme, iPhone 15 Pro
(393 × 852 pt), "today / changes / new / ok" tags, a map that links boards by id, pt-BR draft copy marked for the
copywriter and translator. **Ids:** `MR-<section><n>`; each board cites the MA/EN capture it replaces. Screens that are
right stay as "ok" lines in the table, not boards.

| Section | Boards | Ids | Count |
|---|---|---|---|
| R. The rules (one board each, drawn once and cited) | background; save (autosave line, sheet Save, no ✓); add (+ in the header); on/off (switch in the row); options (list with a check); notices and errors; empty states; previews inline; row lines | MR-R1 to MR-R9 | 9 |
| M. The More index | today (MA-01); regrouped (4 groups, a line on every row, own icons); profile card (photo menu in Account); Lock now placement; Quick access mirror (today and new) | MR-M1 to MR-M6 | 6 |
| B. Your page (Booking page below the servicos-editor B2 top) | Booking page full scroll (MA-04, MA-12); "Your page" block (photo, WhatsApp in place, credentials); pause (MA-07, MA-08); Share your link (MA-09, MA-85); Where you see clients (MA-16, MA-88); address search (MA-18); WhatsApp (MA-21) | MR-B1 to MR-B7 | 7 |
| P. Cancellations and no-shows | today pair (MA-19, MA-20); merged screen; what clients read; free period choice | MR-P1 to MR-P4 | 4 |
| H. Availability | list (MA-30); day hours (MA-32); break (MA-33); days off (MA-34); already booked (MA-35); empty and starter notice | MR-H1 to MR-H6 | 6 |
| T. Training and credentials | in Booking page (MA-53); editor (MA-54); empty | MR-T1 to MR-T3 | 3 |
| S. Services and Products (pointer) | one pointer board to servicos-editor; Products' new home (MA-51) and editor (MA-52) | MR-S1 to MR-S3 | 3 |
| C. Your clients | Forms pointer (M1, F1); What to record (MA-40, MA-126) with switches; field editor (MA-42) with options inside; Saved options merged or kept (MA-44, MA-45); Tags (MA-49) and editor (MA-50); Import (CL-18, CL-20) as a pointer with the label fix | MR-C1 to MR-C7 | 7 |
| G. Messages | Messages to send, today → new (the reminder hour as its only home); its preview of what and when; Notifications' row that opens it. Quick replies (MA-36) and its editor (MA-37) are "ok" lines | MR-G1 to MR-G3 | 3 |
| F. Preferences | Plan pointer (v4); Appearance pointer; Notifications (MA-38) with its states; Integrations dissolved (MA-56 → Calendar row); Privacy (MA-62) with facts as lines and the K15 slot; Export all (EN-32); Help (MA-74) | MR-F1 to MR-F7 | 7 |
| A. Account | Account (EN-24) without Language; Profession (EN-27) as a list; Language and region in Preferences (MA-71) with one save model. The delete flow (EN-28) is an "ok" line | MR-A1 to MR-A3 | 3 |
| X. States | per family: loading, error with Try again, offline (Share your link check, address search), first time (readiness, starter hours), no Pro (Import, Forms), large text (Booking page, Availability), right to left (Language and region, Quick replies preview), light (More, Booking page) | MR-X1 to MR-X8 | 8 |
| O. Impact boards | onboarding: Workplace step, Profession step, Ready step, About step (phone), Services step; web: page "About" block (credentials, WhatsApp, photo), cancel/change page | MR-O1 to MR-O7 | 7 |

**Estimated size: about 73 boards** (9 rules, 57 screens and states, 7 impact), plus a map and a table of the
"ok" screens. Without the merges (if the owner wants only alignment), about 55: sections P and T and the merged variants
drop to their "today → aligned" pairs.

**Out of the canvas:** Team, AI assistant, the DEBUG Plan sections, Locked, the Forms group (pointer only), Services
editor and Booking page top (servicos-editor), Privacy › Devices (aparelhos-chaves), Plan and Appearance (pointers).

**Before drawing:** the owner should say yes or no to the seven merges in section 9; the canvas can draw each as
"today → proposal" so he decides on the pictures.

---

## 12. Stale docs and captures found on the way

- `docs/flows/business-settings.md` and `entry-and-account.md`: line numbers from an older commit; "Booking page:
  skeleton" (there is none); Credentials named apart from "Training and credentials"; no Messages to send, Appearance
  or Questions you ask rows.
- `design/prototype/README.md`: "servicos-2026-12 waiting for the owner" is stale (built, D182 to D185).
- Captures MA-65, MA-66 and EN-23 show the removed backup key (D203).
- No MA codes yet for Appearance, Messages to send, Export all (EN-32 only), Questions you ask, and Import (CL codes).
- UI tests: no test opens Messages to send's settings beyond `SendQueueUITests`; Team has none (hidden).
