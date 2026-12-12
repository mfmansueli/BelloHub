# Flow map: More and business settings

Area map for More (2.5) and every business setting it opens, following the template and legend in
[README.md](README.md). Privacy, lock and recovery key (7.7, 7.9, "Lock now") are out of scope here: they are being
changed in parallel and get their own map. Code read on `flow/map-b` (based on `flow-completeness` at `ee84e72`);
paths are under `BelloHub/Screens/` unless written in full.

Wave-1 fixes checked in the code and marked 🔧 (not re-reported as open):
- `308dfd9` BS-01, BS-02, BS-16: a live page stays publishable when a requirement breaks, "Take page offline" works with
  no active service, the More row and the card say "Offline" after a stop (`PublishBlockedNotice`, `publish.status.stopped`).
- `8577195` Q1 / D-D: the workplace address is optional to go online (`bookingSettings.requirements.workplaceOptional`).
- `7a0ba0c` T6 / BS-15: per-client "Stop online booking" reaches the server (outside this area, on the client).
- `c55d1bb` honest iCloud copy (Help "Where are my clients' records kept?").
- `873103f` D-E manual visits off the site (affects Availability: booked time is busy on the web).

Status legend: ✅ works · 🔧 fixed (commit) · ⛔ dead end · 🟡 heavy · 💡 improvement · ❓ owner decision.

---

## More

### 2.5 More  (More/)
Reached from: the More tab (`MoreTab`, `MoreRoute` stack).
Purpose: one place for her profile, business setup, client lists, messages and preferences.
Next step shown: none by design (a settings index). Booking page row shows the publish state as subtitle - ✅
Taps from Home / appointment / client: 1 (tab).
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Profile card (`ProfileHeader` on the dark card, "Open account" written) | 7.1 Account | yes | ✅ | Same screen as the Account row (192): two doors, no harm |
| Services (MoreView.swift:114) | 6.1 Services | yes | ✅ | W2 (D271-D275): every editor's Save (service, package, option, add-on, Set prices) is dimmed until something changed; the option sheet's Cancel now asks first; field errors sit inside their card; a failed save or read is a notice with Try again |
| Products (117) | 6.13 What to record, visit tab (products field) | yes | ✅ | D295: Products folded into the products field; row stays until E |
| Booking page (120) | 6.7 Booking settings | yes | ✅ | Subtitle: Online / Offline / Needs attention / Not online yet (🔧 308dfd9) |
| Availability (126) | 6.5 Availability | yes | ✅ | Subtitle sums her hours |
| Credentials (132) | 6.10 Credentials | yes | ✅ | |
| Team (135) | 6.11 Team (static "later") | no, honest deferral | 🔧 3500a6b | Row hidden until teams exist (D62-13); TeamView stays |
| Ficha e atendimento (160) | 6.13 Record template | yes | 🔧 MORE-1 | Renamed, second in the clients section after Formulários; subtitle "N on the record · N at visits" (D130) |
| Forms and consents (166) | 6.14 Forms and consents (D218): New form / New consent (gallery, D221), the paper door, answers to see, sections health form, forms, consents, drafts, archive; search in the bar; a form's detail (D219: Send, Usage, Edit, See it as your client does, answers and links) | yes | 🔧 P1 D218 | Subtitle "Questions and terms for your clients"; create / use / edit / send open the Pro sheet without a plan (D121) |
| Respostas salvas (172) | 6.13 What to record | yes | ✅ | D292: the lists live in each thing's sheet; row stays until E |
| Tags (178) | 6.12 Tags | yes | ✅ | Then "Importar clientes" (4.6), last in the section (MORE-1) |
| Quick replies (147) | 6.9 Quick replies | yes | ✅ | |
| Plan (75) | 7.3 Plan | yes | 🔧 d939ba0 | Without a plan the subtitle says "x of 10 free registrations used" (SET-07) |
| Appearance | Appearance (D174): Mist or Plain, Same as iPhone / Light / Dark | yes | new | After Plan; its line says what is chosen; applies at once, everywhere |
| Notifications (81) | 7.4 | yes | 🔧 782fa3b | Every switch acts (see 7.4) |
| AI assistant (84) | 7.5 | n/a | 🔧 69271df9 | Row hidden before App Review (LP-03, D83): it only said "Not available yet"; the screen stays for wave 6 (D69). Earlier: the switches nothing read are hidden (SET-09, D62-11) |
| Integrations (92) | 7.6 | yes | ✅ | Also the only path to Import contacts from More |
| Privacy (95), Lock now (198) | out of scope | | | |
| Help (101) | 7.10 | yes | ✅ | |
| Account (192) | 7.1 | yes | ✅ | |
States: empty n/a · loading: row subtitles appear once `bookingSetup.load` returns (MoreView.swift:39), a failed read hides them silently · error: none shown · offline: subtitles may be stale · done n/a.
Friction: the clients section has no "Import clients" row although the doc comment says so (MoreView.swift:154-155); import is only under Integrations (or the Clients tab). 🔧 2ef59be: "Import contacts" row in the clients section (`more.importRow`), the same sheet; "View clients" opens the Clients tab. Business section mixes daily setup (services, page, hours) with rare items (credentials, team).
Copy issues: none found.

### 7.1 Account  (Account/)
Reached from: More profile card or Account row.
Purpose: her name and business name, the facts that identify her, language, sign out, delete account.
Next step shown: Save (toolbar, Account/AccountContentView.swift:44) - ✅
Taps from Home / appointment / client: 2.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Name, business name (AccountContentView.swift:91-99) | saved with Save | yes | ✅ | Republished to the page through PublishingService |
| Social media @ (optional, `SocialHandleField`) | saved with Save; shows on posts | yes | 🔧 D143o | vault only, not on the booking page |
| Photo (avatar) | none | no | 💡 | "Your initials stand in for a photo for now." Honest; no photo on the page either |
| Phone, labelled "WhatsApp number" (105-186) | read-only fact | no | 🔧 1a7e010, 6d35eef | Labelled "Sign-in phone" now; the number clients reach is "WhatsApp for clients" in Booking page (D62-1). Hidden for an Apple account with no phone (6d35eef) |
| Profession (`account.professionRow`) | `ProfessionEditView`, saved with Save | yes | 🔧 w8 | Changes the record suggestions; her services stay as they are, and the line on the screen says so |
| Booking link + Copy (context menu) (105-186) | clipboard | yes | ✅ | Copy hidden in a long-press menu; the Booking page card has a visible button |
| Language and region (118) | 7.2 | yes | ✅ | |
| Sign out (133) + confirmation (49-57) | signs out | yes | ✅ | 🔧 w5-ts6: the confirmation says how many changes are not sent yet, which signing out deletes (E16, `SignOutWarning`). 🔧 w5-busy: Welcome at once; the push unregister and the provider's sign-out finish after (it used to wait seconds with nothing moving) |
| Delete account (140) | Delete account sheet | yes | ✅ | Sheet blocks dismiss while deleting (Account/Sheets/DeleteAccountSheet.swift:48). With a plan it says Apple bills Bello Hub Pro and offers Manage subscription (ENTRY-03, 🔧 831fdfa) |
States: empty n/a · loading: fields filled from ProfileService · error: save error notice · offline: saved locally, published later · done: a "Saved" InlineNotice (`account.savedNotice`) under the fields.
Friction: none left for the phone: it reads "Sign-in phone" and her clients' number is "WhatsApp for clients" in Booking page (D62-1, 🔧 1a7e010).
Copy issues: none (the "WhatsApp number" label is gone, 🔧 1a7e010).

---

## Catalog

### 6.1 Services  (Services/)
Reached from: More, Services; PublishBlockedNotice "Services" (BookingSettings/Cards/PublishBlockedNotice.swift:20). Also from New appointment "No active services" (WORK-05, 🔧 dadc9ba, Open Services) and the readiness services row (SET-03, 🔧 1a7e010).
Purpose: the list of what she sells, with price and duration, on and off.
Next step shown: one "Add" menu in the corner (New service, New package, New add-on, New category, D262); empty state CTA; right after the setup an invitation with "Set prices" (L3) - ✅
Taps from Home / appointment / client: 2.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "Add" menu: New service · New package · New add-on · New category (`services.add.service`, `.package`, `.addOn`, `.category`), empty CTA | 6.2 editor, package sheet, 6.3 add-on editor, name alert then 6.2 in the new category | yes | 🔧 D262 | One word in the corner (canvas L14) |
| Invitation "Set prices" (`services.invitation.setPricesButton`, L3) | Set prices (V1) | yes | 🔧 D262 | Shown while switched-on services wait for a value; every value on one screen |
| Blocks by category (D182, `ServiceCategoryBlocks`) | the same order as the page | yes | 🔧 w14 | Up to 2 blocks: all open; more: 3 rows and "See all N" (`services.seeAll.<block>`); packages last |
| Row | 6.2 editor (on its value when it has none), or the package sheet | yes | 🔧 D256 | Lean: name, then time (or "N options" / "N sessions") and price; one amber "No price" chip when it waits for a value; "Switched off" is a grey line |
| Search (from 8 services) | filtered rows | yes | 🔧 w14 | Matches the name, the category and option names |
| Swipe: Delete (137) | confirm, delete | yes | 🔧 5a9f92b | The dialog starts with how many upcoming appointments use it and stay booked (SET-14), then how many people on the waitlist asked for it (🔧 f4e29450) |
| Swipe: Switch off / on (139) | toggles Offer | yes | ✅ | |
| Long press › Reorder | order on the page | yes | 🔧 D262 | The corner keeps one word; Reorder lives in the row's long-press menu with Move up / down |
| Block title "···" (`services.blockMenu.<block>`, L10) | new service here, rename, move up / down, delete | yes | 🔧 D262 | Replaces the Categories screen (gone); the same actions as VoiceOver actions on the title; with one category, rename and delete live in the editor's category list (C5) |
| Add-ons block (last, L12) | 6.3 add-on editor | yes | 🔧 D262 | Replaces the Add-ons link and screen; the 30 add-ons note sits under its title |
States: empty: EmptyState with CTA ✅ · loading: skeleton · error: retry notice · offline: local, published later · done n/a.
Friction: none for the cap: a page lists at most 60 services and Booking page says so (SET-15, 🔧 b5640281).
Copy issues: none found.

### 6.2 Service editor  (Services/Sheets/)
Reached from: 6.1 (add, row).
Purpose: name, price, duration, timing, category, contraindications, reminders of one service.
Next step shown: Save in the corner (D262) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Price card first (`Screens/Shared/Pricing/PriceCard`, E1-E6) | page price text | yes | 🔧 D256-D260 | Value, then how it shows on the page (Show, From, On request, Don't show), then a live "the client sees" line; with no value in Show / From the chip and "Clients won't see this service until you add the price"; shared with packages and options |
| Name, duration, category (ServiceBasicsSection) | saved | yes | ✅ | Duration hides while the service has options (D183) |
| Options (ServiceOptionsSection, ServiceOptionSheet) | page "from" price, the chooser | yes | 🔧 w14 | Name · time · price rows, Add option (max 20), "Client picks: Just one / One or more" from 2 options |
| Follow-up weeks (100) | FollowUpPlanner "Return due" | yes | ✅ | Interval plus completed bookings only (see WORK-02) |
| Offer this service (113) | page | yes | ✅ | |
| Timing: prep, clean-up, processing (ServiceTimingSection) | slots | yes | ✅ | |
| Category + New (ServiceCategorySection) | grouping | yes | ✅ | |
| Contraindications picker (ServiceContraindicationsSection, ContraindicationPickerView) | pre-visit check | partly | 🟡 | Lines show in Before you start as text only (WORK-15) |
| Remind me to take photos (ServiceRemindersSection.swift) | status line in the appointment's Before you start | yes | 🔧 b39df6d8 | Shows as a photo reminder in Before you start, where the photos are taken (BS-05, WORK-17) |
| Share aftercare + template (23, 35) | the Aftercare message (`{aftercare}`) | yes | 🔧 ded76e96 | The Aftercare reply carries the service's text, and Saved offers Send aftercare (BS-06, WORK-04) |
| Suggested: Consent menu (`ServiceSuggestedSection.swift`, F18) | "Before you start" in the visit and the appointment puts this consent first while the client has not signed it | yes | 🔧 P8 D247 | the aftercare switch and text moved here from reminders; app-only (never on the booking page) |
| Requires patch test + hours (27, 48) | pre-visit check in the app; information on the booking page | yes | 🔧 9d0f432 | Published with the service: the page tells new clients about the patch test and never blocks (BS-11, SET-10, D62-12) |
| Delete (121) | confirm, delete | yes | 🔧 f4e29450 | Same dialog as swipe delete; 🔧 5a9f92b did the count of upcoming appointments (SET-14), f4e29450 the waitlist count (wave 5 FT-09) |
| Cancel (61) | dismiss | yes | 🔧 5a9f92b | With changes, Cancel asks "Discard your changes?" and swipe-down is off (`discardChangesDialog`, SET-14) |
States: empty n/a · loading n/a · error: save error notice · offline: local · done: sheet closes.
Friction: long single sheet; reminders that do nothing look like features.
Copy issues: aftercare and photo reminder labels promise actions that never happen (BS-05, BS-06).

### 6.3 Add-ons  (Services/AddOns/)
Reached from: 6.1 Add-ons block (a row opens its editor) and the Add menu's New add-on (D262; the Add-ons screen is gone).
Purpose: extras a client can add to a booking.
Next step shown: + toolbar (Services/AddOns/AddOnsContentView.swift:34), empty CTA (63) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| + (34), empty CTA (63), new row (144) | add-on editor | yes | ✅ | |
| Editor › Shows with (AddOnShowsWithList, D190) | the choosers | yes | 🔧 w14 | Every service (default), or chosen categories and services; New appointment offers only the ones that fit |
| Row toggle Offered (128) | page | yes | ✅ | |
| Swipe delete (133) + confirm (47-51) | delete | yes | ✅ | |
| Edit reorder (30) | order | yes | ✅ | also Move up / Move down / Move to top in each row's long-press menu and as VoiceOver actions, no drag (w5-axm a2bbc1d4) |
| Preview (90) | sample | yes | ✅ | |
States: empty ✅ · loading skeleton · error retry (104) · save error (112) · offline local.
Friction: none since ad48cfc: past 30 offered add-ons the screen says the page offers the first 30 (BS-14, SET-15).
Copy: `addOns.footer` now says clients see each add-on's price (138adff, BS-13).

### 6.4 Products  (Products/Sheets, inside 6.13)
Reached from: What to record, the products field's sheet (D295). The Products screen and its list are gone; the rows below about the list are history.
Purpose: the products she uses or sells, to pick in records.
Next step shown: + toolbar (Products/ProductsContentView.swift:27), empty CTA (56) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| + (27), empty CTA (56), new row (129) | product editor | yes | ✅ | |
| Row share toggle (115) | `sharedWithClient` | no | 🔧 3500a6b | Hidden in v1 (D62-5); `sharedWithClient` kept for the portal |
| Swipe delete (120) + confirm (40-44) | delete | yes | ✅ | |
| Editor: name, brand, category, note (Products/Sheets/ProductEditorSheet.swift:37-104) | saved | yes | ✅ | |
| Editor: Share with clients (49-51) | nothing | no | 🔧 3500a6b | Hidden in v1 with the list chip and the footer (D62-5) |
| Editor Cancel (65) | dismiss | yes | 🔧 5a9f92b | Asks before dropping changes (SET-14) |
States: empty ✅ · loading · error retry (91) · save error (99) · offline local.
Friction: none beyond the dead share switch.
Copy issues: `products.editor.shareHint` "Shows in their journey after a visit" and `products.footer` promise a client view that does not exist. The brand field borrows the price prompt key `onb.service.pricePrompt` ("Optional") (ProductEditorSheet.swift:101): right today, breaks if that prompt is reworded.

---

## Booking page

### 6.7 Booking settings  (BookingSettings/)
Reached from: More, Booking page; Integrations "Instagram bio link" (Integrations/IntegrationsContentView.swift:99).
Purpose: put her page online, keep it right, and set how clients book.
Next step shown: "Go online" on the link card while not live (Shared/BookingLink/BookingLinkCard.swift, the one orange button); when live the line says "Online. Clients can book you with this link." - ✅
Taps from Home / appointment / client: 2.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Load error + Try again (BookingSettings/BookingSettingsContentView.swift:79) | reload | yes | ✅ | |
| Save error + Dismiss (83) | dismiss | yes | ✅ | |
| PublishFailureNotice + Try again (87; Cards/PublishFailureNotice.swift:18-22) | retry publish | yes | ✅ | Says whether the page already online keeps working |
| PublishBlockedNotice (91; Cards/PublishBlockedNotice.swift:18-23) + Services button | 6.1 | yes | 🔧 308dfd9 | |
| Link card: Copy (BookingLinkCard.swift) | clipboard | yes | ✅ | |
| Link card: Share (66) | share sheet with message | yes | ✅ | |
| Link card: Go online (87) | publish | yes | 🔧 D261 | Never renames or disables; with something missing it validates in place: scrolls to "Before going online", lights the missing rows, one line "N items missing to go online", VoiceOver announcement and focus. A quiet "See what's missing" link under the status does the same without the line (replaces SET-16's "Add a service") |
| Link card: Choose your address (73) | 6.8 | yes | ✅ | |
| View my page | missing | no | 🔧 1a7e010 | Link card (once live) and Share your link open her page in an in-app browser (SafariView) |
| Share your link row (112) | 6.8 | yes | ✅ | |
| Take page offline (118-126) + confirmation (64-72) | stop | yes | 🔧 308dfd9 | Works with no active service now |
| Readiness: Booking link address row (Cards/BookingReadinessSection.swift:39) | 6.8 | yes | ✅ | |
| Readiness: Store location row (69) | Workplace | yes | 🔧 8577195, w5-left | Optional now; "Optional" chip while not set |
| Readiness: Offered services row | Set prices while values are missing, else Services | yes | 🔧 D256, D261 | Says the real reason (no services, all switched off, no price) with the "No price" chip; done once one can be booked, with a neutral review line for the others |
| Readiness: hours | 6.5 Availability | yes | 🔧 1a7e010, w5-left | The "Your hours" row says "Suggested hours" for the unconfirmed starter week, with a "Check" chip; it does not block going online (BS-18, SET-03) |
| Readiness section title | none | yes | 🔧 w5-left | "Before going online" (was "Requirements to go online", which made the place and hours read as blockers; owner 2026-11-28). The link and services rows say "Required" while missing; no notice repeats it (D125); once complete a status line says "Ready to go online" |
| Accepting bookings toggle (153-164) | PauseSheet | yes | ✅ | |
| Pause details: return date, clear, choose date, Open bookings again (206-256) | publish | yes | ✅ | |
| Confirm new clients first (166) | approvals in Inbox | yes | ✅ | |
| Guests per booking stepper (258) | page | yes | ✅ | |
| Workplace row (180) | Workplace | yes | ✅ | |
| Booking rules (47; Cards/BookingRulesSection.swift) | see below | yes | ✅ | |
| What clients see preview (48; Cards/SlotPreviewSection.swift) | sample | yes | ✅ | Footnote says notice and window are not applied |
States: empty n/a · loading: skeleton then settings · error: load and save notices ✅ · offline: `publish.error.offline` / `offlineLive` ✅ · done: autosave footer ✅.
Readiness (🔧 ONB-1, D115): the same checklist as the setup's Ready (link, where you see clients by mode, services, hours).
Friction: the readiness section disappears once live (BookingReadinessSection.swift:23), so a page that later loses its services shows only the blocked notice (fine). Long screen: link, readiness, taking bookings, workplace, rules, preview.
Copy issues: the old `bookingSettings.requirements.readyMessage` ("Your store has ...") and `.workplace` ("Store location") rows are gone (w5-left pruned the eight unused requirement keys). `bookingSettings.accepting.pausedSubtitle` and `bookingSettings.pauseSheet.message` say "can write to you": on the web there is no button to write to her (BS-03).

#### Booking rules  (BookingSettings/Cards/BookingRulesSection.swift)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Availability (70) | 6.5 | yes | ✅ | |
| Buffer between clients (81) | menu | yes | ✅ | Same value as Availability's buffer picker, kept in both places on purpose (SET-21) |
| Start times (92) | menu | yes | ✅ | |
| Keep my day compact (104) | toggle | yes | ✅ | |
| More options (58) | shows notice and window | yes | ✅ | |
| Minimum notice (115), Booking window (127) | menus | yes | ✅ | |
| Cancellations and changes (138) | 6.16 Cancel policy | yes | ✅ | |
| No-show protection (155) | 6.15 No-show policy | yes | ✅ | |

#### Pause sheet  (BookingSettings/Sheets/PauseSheet.swift)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Choose a return date (35) + date picker (44) | page note | yes | ✅ | |
| Pause bookings (78) | publish | yes | ✅ | |
| Cancel (66) | dismiss | yes | ✅ | |

### 6.8 Share your link  (BookingSettings/ShareLink/)
Reached from: 6.7 (card, row, readiness).
Purpose: choose the address and spread the link (QR, Instagram bio, WhatsApp greeting, table card).
Next step shown: Save address while none saved; Go online when not live (ShareLink/ShareLinkView.swift:82) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Address field (113) + live check (139-157) | availability check | yes | ✅ | Offline check falls back honestly (`shareLink.address.offline`) |
| Suggestions (125) | fills field | yes | ✅ | |
| Save address (161-173) | saves slug | yes | 🔧 853620b | A published page (online, paused, blocked or taken offline) asks "Change your booking address?" first: old links and QR codes keep working for 365 days (MOVED_SLUG_DAYS, D62-10/D66) and take clients to the new address (SET-05, `AddressChangeRule`) |
| Go online (82) | publish | yes | ✅ | |
| Publish error / blocked notices (69, 74) | retry / Services | yes | 🔧 308dfd9 | |
| QR (188) | image | yes | ✅ | No "save QR" except through the table card 💡 |
| Share (207), Copy link (212) | share sheet, clipboard | yes | ✅ | |
| Table card (220) | share image | yes | ✅ | |
| Instagram bio copy (234), WhatsApp greeting copy (239) | clipboard | yes | ✅ | |
States: empty: no address yet ✅ · loading: Checking… ✅ · error: save error + Dismiss (39) ✅ · offline ✅ · done: Saved / Copied ✅.
Friction: none beyond the address change.
Copy issues: none found.

### Where you see clients  (BookingSettings/Workplace/WorkplaceView.swift; was "Where you work")
Reached from: 6.7 Workplace row and readiness row.
Purpose: whether she sees clients at her place, at their homes or both; the address shown in confirmations, calendar
files and messages; the area she covers (D115).
Next step shown: Save - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| My place / Home visits / Both cards | saved with Save | yes | 🔧 ONB-1 | Same cards as the setup (D115) |
| Search for your address | fills street, postal code, city, country | yes | 🔧 ONB-1 | Her place only |
| Area you cover | saved | yes | 🔧 ONB-1 | Home visits only; 80 characters |
| Street, postal code, city, directions (65-79) | saved | yes | ✅ | Too-long note (82) |
| Country picker (92) | saved | yes | ✅ | |
| Visibility section (109) | page | yes | ✅ | |
| Preview (122-144) | sample | yes | ✅ | |
| Apple Maps / Google Maps links (165, 172) | maps app | yes | ✅ | Lets her check the pin |
| Remove address (193) + confirm (50-57) | removes | yes | ✅ | |
States: empty: preview empty note ✅ · loading n/a · error: save error (32) ✅ · offline local · done: Saved ✅.
Friction: none found. Optional to go online (🔧 8577195).
Copy issues: none found.

### 6.16 Cancellations and changes  (BookingSettings/CancelPolicy/CancelPolicyView.swift)
Reached from: Booking rules; No-show policy "late" link (Policy/BookingPolicyView.swift, opened at the no-shows by "Change my rule" (D333f)).
Purpose: how and until when clients cancel or move by themselves.
Next step shown: none; autosave - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Free cancellation window (65) | page rule | yes | 🔧 b3578f37 | "12 hr" no longer breaks onto two lines in its chip (`OneLineFit`, LS-1) |
| Let them reschedule + times (77-88) | page | yes | 🔧 b3578f37 | The times chips keep their one line whole in every localization (LS-1) |
| After the window, cancelling: Let them cancel / Ask them to message me (105-112) | page; WhatsApp with her published number | yes | 🔧 1a7e010 | "Ask them to message me" opens WhatsApp with the number she publishes; with none the page says so (BS-03, SET-01) |
| After the window, moving: request / message me (121-130) | page; WhatsApp with her published number | yes | 🔧 1a7e010 | "Message me" opens WhatsApp with her published number; the request path works (SET-01) |
| Ask clients to confirm (139) | reminder text | yes | ✅ | |
| Grace period (152) | rule | yes | ✅ | |
| Read as a client (162-173) | rule text | yes | ✅ | |
| No-show protection (180) | 6.15 | yes | 🔧 ebd9554 | Opened from No-show protection, the row goes back instead of pushing (`PolicyNavigation`, SET-18) |
States: error: save error (40) ✅ · others n/a. Footer `policy.fromBooking.note` ✅.
Copy issues: `cancelPolicy.cancel.message.subtitle` and `cancelPolicy.move.message.subtitle` "The page opens WhatsApp with a ready message": not true while no number is published.

### 6.15 No-show protection  (BookingSettings/Policy/BookingPolicyView.swift at the no-shows; NoShowPolicyView gone, D333f)
Reached from: Booking rules; Cancel policy.
Purpose: a limit of missed visits and what happens when a client reaches it.
Next step shown: master switch (71) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Master switch (71) | rule | yes | ✅ | Off note (51) |
| Limit stepper (82) | rule | yes | ✅ | |
| Late cancellations count (105) | rule | yes | ✅ | |
| Free period link (114) | 6.16 | yes | 🔧 ebd9554 | Goes back when opened from 6.16 (SET-18) |
| Missed visits row (badge) (137-150) | info | yes | ✅ | |
| Period (154) | rule | yes | ✅ | |
| When a client reaches the limit: Just tell me / I approve / Pause online booking (165-170) | server rule | not verified | ❓ | Server enforcement is in the no-show round trip, not covered here |
| Ready-made messages (178) | 6.9 Quick replies | yes | ✅ | |
| Read as a client (192-198) | rule text | yes | ✅ | |
States: error: save error (38) ✅.
Copy issues: `noShowPolicy.action.pause.subtitle` "The client sees a kind message and contacts you": no contact button on the web (BS-03).

### 6.5 Availability  (Availability/)
Reached from: More, Availability; Booking rules Availability row.
Purpose: weekly hours, breaks, buffer and days off that decide free times.
Next step shown: starter notice "These hours are a suggestion" while unconfirmed (Availability/AvailabilityContentView.swift:80) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Weekday open switch (109-112) | saved | yes | 🔧 de32877 | Closing a day with booked visits lists them first (ClosingHoursReviewSheet: Reschedule, Save my new hours, Cancel) (SET-06) |
| Weekday row edit (113) | Day hours sheet | yes | ✅ | |
| Day hours sheet: stretches, add, remove, save (Availability/Sheets/DayHoursSheet.swift:38-117) | saved | yes | 🔧 de32877 | Validation errors ✅; booked visits outside the new hours are listed before saving (SET-06) |
| Break row (127) / Add break (144) | Break sheet | yes | ✅ | |
| Break sheet: name, from, to, applies, delete, save (Sheets/BreakSheet.swift:41-130) | saved | yes | ✅ | |
| Buffer picker (160) | saved | yes | ✅ | Same setting as Booking rules buffer |
| Day off row (184) / swipe delete (194) / Add day off (208) | Day off sheet | yes | 🔧 d1c4235 | Swipe delete asks "Delete these days off?" and says the page offers those days again (SET-21) |
| Day off sheet: kind, from, to, delete, save (Sheets/DayOffSheet.swift:42-128) | saved | yes | 🔧 de32877 | The visits a day off covers are listed before saving, each with Reschedule; they stay booked unless moved (SET-06) |
States: empty: breaks and days-off empty texts ✅ · loading: skeleton (103) ✅ · error: load retry (86), save dismiss (92) ✅ · offline local · done n/a.
Friction: Block time (6.6, in daily-work.md) already handles visits in the way; days off and closed days do not reuse it.
Copy issues: none found.

---

## Clients and messages setup

### 6.13 What to record / O que anotar  (RecordTemplate/, D130, W8)
Reached from: More, Ficha e atendimento (second in the clients section); Respostas salvas has no link to it any more; AI settings "Record fields".
Purpose: what the client record holds about the person (client fields, before the first visit) and what a visit record asks, per profession.
Next step shown: Add in each list's header (D167); changes save at once - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Tabs About the client / Each visit (`recordTemplate.tabs`) | the half shown, with one line of what it means | yes | 🔧 W8 | SegmentedChoiceRow (FIX-1 makes it wrap) |
| Profession row (native menu, D166) | switches template | yes | ✅ | only with two or more professions |
| Client tab: Campos da ficha rows, Add in the header (`recordTemplate.addClientFieldButton`, D167) | the one new-field sheet, place fixed; a field opens its editor (client), where it can be switched off | yes | 🔧 W8 | "Mostrar em Importante saber" under Mais opções; values belong to RECORD-1 |
| Client tab: Antes do primeiro atendimento switches | intake | yes | ✅ | |
| Visit tab: Em uso / Desligados rows (`recordTemplate.field.<key>`) | field editor (visit) | yes | 🔧 MORE-1 | leading swipe Desligar / Ligar, trailing Delete for hers, Edit reorders |
| Field editor: name (catalog name read-only), type as a list with a check, locked after creation (D167), the options as list rows written in place (W8, swipe deletes), Necessário, Mais opções (Em uso, Aparece em, unit, restore the profession's answers, delete) | saved | yes | 🔧 MORE-1 | replaces the Required section, the answers and services swipes and the forms row; Cancel with changes asks (SET-14) |
States: empty "Nothing to set up yet" with Try again · loading · errors one at a time (NoticeStack: save, then services) · offline local.
Friction: none known.
### 6.14 Forms library and a form's page  (Forms/, D163)
Reached from: More, Forms and consents.
Purpose: her forms and consents in one place; make one, send one, see who answered.
Next step shown: the faces of who answered, under "To see" - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| To see: faces (`Components/FormsToSeeSection.swift`) | that answer's review | yes | 🔧 D163 | |
| Sections: health form, forms, consents, drafts (`FormsLibraryList.swift`, `FormsLibrarySections`) | the health detail (A19-detalhe) or the form's detail (F6) | yes | 🔧 P1 D218 | Search is the bar's button |
| New form / New consent (`FormsCreateButtons`, empty state `FormsNewCard`) | the gallery (`FormGallerySheet`): Blank first, templates by profession, preview, Use | yes | 🔧 P1 D221 | No consent template yet: New consent opens its editor at once. Pro (D121) |
| From your own paper (`IntelligenceButton`) | a native menu Scan / Photos / Files (F1-ia), then the read and the review (F3b, F3c) | yes | 🔧 P2 D225 | Apple Intelligence symbol only where available; Scan only with the document camera; cancelling a picker stays here |
| The import review (`FormImportReviewView`, `FormImportHealthReviewView`) | Type (`MenuRow`, suggested by `FormImportKindRules`), items with their paper words, Not used (a tap makes a question), Add (Question, Section, Photos, Files, Signature); Save opens the item's detail | yes | 🔧 P2 D225 | Consent as the type opens the consent editor (F5c) |
| Consent editor from paper (`ConsentPaperSourceSection`, `ConsentPaperFindingsSection`) | Scan paper / From a file on a new empty consent (F5a); the words as printed, Words to check (fix or Keep as it is), Found on the paper, not copied (F5c) | yes | 🔧 P2 D226 | OCR plus cleanup only, never AI (`ConsentPaperRules`, `ConsentPaperWords`) |
| Consent editor: text or document (`ConsentEditorView`, `ConsentDocumentSection`, `ConsentSigningSection`) | "Write the text" / "Attach a document" (F5a, F5b): a PDF or photo drawn into at most 10 pages, View / Replace; full name and signature always; initials on every page (document), selfie, image use in her words | yes | 🔧 P3 D227 | The pages are kept in the vault and sent once (`putConsentPages`) before a link |
| Save a new version (`ConsentNewVersionSheet`, A24a) | "Save version N?" with how many signed an earlier one and "Ask them for the new version" | yes | 🔧 P3 D228 | Only when what is signed changed; the selfie and initials change the version in place |
| A consent's Versions (`ConsentVersionsView`, A24b) | each version, who signed it by link and when, "Signed" / "New version" | yes | 🔧 P3 D228 | F13's "New version" card before the visit (F15b) is P8's; the rule is `ConsentVersionRules` |
| Archived row | the archive; Archive is done at once, with Undo | yes | 🔧 D163 | |
| A form's detail (F6): Send, Usage, Edit, See it as your client does, one line of answers and links with Filter (`Page/FormPageLine.swift`) | "Who is it for?" then her chat (D220), builder, test, answer, link status | yes | 🔧 P1 D219, P4 D240 | "Fill in here" beside Send: "Who is it for?", then client mode on her iPhone (F9b–F9h); the health form keeps Send alone (FormPageUITests) |
States: loading, error, empty ✅ (`FormsLibraryContentView.swift`, `FormPageContentView.swift`).

### 6.14a The health form's questions  (Health/FormTemplates/)
Reached from: More, Forms, Health form; Record fields "Edit forms".
Purpose: the health form questions asked before a first visit and how often to ask again.
Next step shown: Save changes (Health/FormTemplates/FormTemplatesContentView.swift:152) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Question switches (85) | form | yes | ✅ | "Keep at least one question on" (95) |
| Ask again every N months (108) | review rule | yes | ✅ | |
| Version note (123-130) | info | yes | ✅ | |
| Save (152) | new version | yes | ✅ | |
| "Your questions": Add a question (12.2, F5) | `HealthOwnQuestionSheet` | yes | ✅ | Her own question: answer type, choices, Required, "If yes, ask for details" (yes or no only, D198), preview; also filled by importing her paper health form |
States: loading (65) ✅ · error + Try again (70-73) ✅ · save error (150) ✅ · done: Saved ✅.
Copy issues: `formTemplates.placeholder.*` ("Your health form questions will be edited here.") has no caller: unused strings to remove.

### Respostas salvas  (removed, D292)
Removed in W3 B: every list lives in its thing's sheet in 6.13. The rows below are history.
Purpose: the answers each field and list suggests, one list per field: rename, reorder, archive, restore, delete.
Next step shown: the index of lists; in a list "+ Nova opção" - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Index rows (`savedAnswers.list.<id>`): Do atendimento, Da ficha, Outras listas | one list | yes | 🔧 MORE-1 | "N opções · N arquivadas · profissão" |
| Answer row (`personalization.option.<name>`) with "Usada em N registros" | edit sheet: name, before → after with "they keep the old words" (`BeforeAfterView`), Mais opções Archive / Delete | yes | 🔧 MORE-1 | counted on the iPhone (`AnswerUsage`) |
| Swipe / menu Archive, Delete | the one removal confirmation (`removalDialog`) | yes | 🔧 MORE-1 | a choice field keeps two answers |
| Arquivadas: Restaurar | back in the list | yes | ✅ | |
| Edit | reorder | yes | ✅ | Move up / down in the menu |
| Products | 6.4 | yes | ✅ | |
States: empty "Nada salvo ainda" with Nova opção ✅ · error alert ✅ · duplicate name error ✅.
Friction: none known.
### 6.12 Tags  (Tags/)
Reached from: More, Tags.
Purpose: labels to find clients faster.
Next step shown: empty CTA "New tag" (Tags/TagsView.swift:39) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Row (107) | Tag editor (rename, color, delete) | yes | ✅ | |
| New tag (121), empty CTA (39) | Tag editor | yes | ✅ | |
| Edit (90) | reorder | yes | ✅ | also Move up / Move down / Move to top in each row's long-press menu and as VoiceOver actions, no drag (w5-axm a2bbc1d4) |
| Delete (Tags/Sheets/TagDeletionDialog.swift:19-43) | delete with count | yes | ✅ | Says how many clients lose it |
States: empty ✅ · loading · error retry (63) · save error (71) ✅.
Friction: no "show clients with this tag" from here 💡.
Copy issues: none found.

### 6.9 Quick replies  (QuickReplies/)
Reached from: More, Quick replies; No-show policy "Ready-made messages".
Purpose: her ready texts with words like {name} and {link}, read and typed in her language ({Nome}, {Seu link}).
Next step shown: New (QuickReplies/QuickRepliesContentView.swift:59) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Row (51) | editor | yes | ✅ | |
| New (59) | editor | yes | ✅ | |
| Editor: name, message, insert word, preview, reset, delete + confirm, save (QuickReplies/Sheets/QuickReplyEditorSheet.swift) | saved | yes | 🔧 5a9f92b | With changes, Close asks "Discard your changes?" (SET-14) |
States: error retry (32), save dismiss (39) ✅ · empty n/a (built-ins) · offline local.
Friction: none since 62523e1: the preview and the messages carry her link only while the page is online, never a made-up one, and say so when they go without it (BS-10, SET-08).
Copy issues: none; the `{aftercare}` word carries the service's aftercare text and its line disappears when there is none (WORK-04, 🔧 ded76e96).

### 6.10 Credentials  (Credentials/)
Reached from: More, Credentials.
Purpose: diplomas and her professional registration on her page.
Next step shown: Add (Credentials/CredentialsContentView.swift:161) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Show on my booking page (99) | page | yes | ✅ | Published (Models/Booking/Publishing/PublishPayloads.swift:243-262) |
| Row (136) / swipe delete (143) + confirm (63-68) | editor / delete | yes | ✅ | |
| Add (161) | editor | yes | 🔧 5a9f92b | With changes, the editor asks "Discard your changes?" before closing (SET-14) |
| Registration number (187-212) | page | yes | ✅ | |
| Preview (222) | Credentials preview sheet | yes | ✅ | Shows hidden and empty states |
States: empty text (129) ✅ · error retry (80) · save error (88) ✅.
Friction: none since ad48cfc: past 20 shown credentials the screen says the page shows the first 20 (BS-14, SET-15).
Copy issues: none found.

### 6.11 Team  (Team/TeamView.swift)
Reached from: More, Team.
Purpose: explain that teams come later.
Next step shown: none (static) - ✅ honest
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Plan cards (20-23, 72) | none | n/a | ✅ | Informational |
Copy issues: none found. 🔧 3500a6b: the Team row is hidden from More until teams exist (SET-25, D62-13).

---

## Preferences

### 7.2 Language and region  (LanguageRegion/)
Reached from: Account, Language and region.
Purpose: business region, message and page language, currency, week and clock, the word for clients, page languages, app language.
Next step shown: Save (toolbar, LanguageRegion/LanguageRegionContentView.swift:48) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Region presets (75, Cards/RegionSection: a row that pushes the searchable list, D108) | draft | yes | ✅ | |
| Message and page language (95) | page, messages | yes | ✅ | |
| What this sets (113-125) | info | yes | ✅ | |
| Currency (139) | prices | yes | ✅ | The settings formatters with a fixed `currencyCode: "EUR"` format dates, hours and minutes, never money (SET-24) |
| Week and clock (157, Cards/WeekClockCard) | formats | yes | ✅ | |
| Messages preview (165-188) | sample | yes | ✅ | |
| Word for clients (198) | app terms | yes | ✅ | |
| Page languages toggles (223) | page | yes | ✅ | |
| App language (Cards/AppLanguageSection.swift:22) | interface | yes | ✅ | |
| Business time zone | Time zone section | yes | 🔧 747c004 | Shown and changed with a native menu (the region's zones, the iPhone's, hers); a new region keeps a zone it uses; saving moves her stored hours to the new zone (SET-12) |
States: error (61) ✅ · saved notice (64) ✅.
Friction: Save in the toolbar on a long screen 🟡. 🔧 747c004: with changes not saved, Back becomes Cancel with "Discard your changes?" (SET-22).
Copy issues: none found.

### 7.3 Plan and paywall  (Plan/, Shared/Registration/)
Reached from three doors (D178, `PlanDoor`): More, Plan; the paywall sheet from New client (Clients/Form/NewClientView.swift), Import (Clients/Import/ImportClientsFlowView.swift) and Booking request approval (Inbox/BookingRequest/BookingRequestContentView.swift); the forms (Forms/Sheets/FormsProSheet.swift).
Purpose: choose, buy, restore or manage the one plan; at the 11th registration or a Pro form, unlock it.
Next step shown: "Get Pro" (Plan/PlanContentView.swift) - ✅ 🔧 flow/plan-pro (D178)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Status line under "Bello Hub PRO" | none | yes | 🔧 D178 | One line per door: forms, limit used up, or her real count from More |
| Annual / Monthly rows | selection | yes | 🔧 D178 | Annual first with "Save €29.89" from the store's own prices |
| Get Pro | StoreKit purchase, then the welcome | yes | 🔧 D178 | The welcome shows once; Continue closes it (and the sheet) |
| Restore | restore | yes | ✅ | Notices: restored / nothing to restore |
| Manage subscription (member) | App Store subscriptions | yes | ✅ | In the member section under the card; Update payment in grace |
| What Pro includes (member) | `PlanIncludedSheet` | yes | 🔧 D178 | |
| Legal section (PlanLegalSection) | legal sheet | yes | ✅ | Trust line, links, then the billing paragraph |
| Paywall Close (Shared/Registration/PaywallSheet.swift) | back to the form | yes | 🔧 d939ba0, 0b3c3a1 | The sheet closes itself once a plan is active (after the welcome when bought there), so the save, import or approval goes on (ENTRY-ACCOUNT-06, SET-07). No "Not now" (D178) |
| "x of 10 used" | New client, Import, Plan status line and More Plan row (Shared/Registration/RegistrationLimitNote.swift) | yes | 🔧 d939ba0 | On the Plan screen it is the status line ("9 of 10 free registrations left", D178) |
States: loading (skeleton rows) ✅ · error + retry ✅ · pending, failed notices ✅ · member card ✅ · welcome ✅.
Copy issues: none found.

### 7.4 Notifications  (NotificationSettings/)
Reached from: More, Notifications.
Purpose: choose which alerts reach her and when, and the client reminder list.
Next step shown: Allow (when not asked yet, NotificationSettings/NotificationSettingsContentView.swift:55); Open Settings when denied (67) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| New bookings (79), Cancellations (81), Client check-ins (83), Follow-ups due (85) | server pushes (bookings, cancellations: `setNotificationPrefs`); local alerts (check-ins, follow-ups) | yes | 🔧 b07b872 + 782fa3b | The app sends the choices with `setNotificationPrefs` and the server's pushes follow them (`pushDelivery` in `firebase/functions/src/lib/notificationPrefs.ts`; Client check-ins off makes a check-in push silent, D67) (SET-02, 782fa3bf) |
| Birthdays (87), Daily summary (89), Records to finish (91) | local notifications | yes | ✅ | Read by Models/Notifications/NotificationPlanner.swift:43-132 |
| Quiet hours + from / until (100-115) | local notifications; server pushes arrive passive (no sound) | yes | 🔧 b07b872 + 782fa3b | The server knows them too: a push inside quiet hours arrives passive, a visit today still rings (`inQuietHours`, SET-02, 782fa3bf) |
| Reminders sent to clients + time (123-127) | "Reminders ready" list | yes | 🟡 | The app never sends by itself (Models/Agenda/RemindersReady.swift:8-10): she opens each chat |
| Open Privacy and security (136) | 7.7 | out of scope | | |
States: permission ask / denied / granted ✅ · error (27) ✅.
Friction: switches that look the same behave differently (four inert, three local).
Copy issues: `notificationSettings.reminders` "Reminders sent to clients", `.subtitle` "By WhatsApp, before each appointment" and `.reminders.time` "Sent the day before at" read as automatic sending; it is a list she sends from. `notificationSettings.quietHours.urgent` promises server behaviour that does not exist.

### 7.5 AI assistant  (AISettings/)
Reached from: nowhere in v1 (More row hidden, LP-03, D83, 69271df9); DEBUG `-uiRoute aiSettings`.
Purpose: where the assistant runs, what it does, and her switches.
Next step shown: none - 🟡
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Device status chip (66-70) | info | yes | ✅ | |
| Cloud help (77, `.constant(false)`) | none | no | ✅ | Honest "Not available yet" |
| Voice notes (130), Organize with the assistant (134), Delete recordings (139) | UserDefaults only | no | 🔧 3500a6b | Hidden until something reads them (D62-11); values stay in `AIPreferences` |
| Review before saving (157, constant) | info | yes | ✅ | Locked on, honest |
| Voice language (175-186) | info | yes | ✅ | |
| Record fields (144) | 6.13 with her services | yes | 🔧 b0aa7d4 | Opened from here it gets her services, so "Only for these services" works (SET-17) |
States: checking ✅ · denied / language / not yet chips ✅.
Copy issues: `aiSettings.does.2` "Suggests the products and steps you mentioned" and `aiSettings.does.3` "Drafts a follow-up when you ask": check against what the visit form really does.

### 7.6 Integrations  (Integrations/)
Reached from: More, Integrations.
Purpose: Apple Calendar mirror, how messages open, the Instagram link, importing contacts.
Next step shown: Apple Calendar switch (Integrations/IntegrationsContentView.swift:78) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Google Calendar (51) | none | n/a | 🔧 69271df9 | Row removed before App Review (LP-03, D83); comes back when it is built (H9) |
| Apple Calendar switch (78) | "Bello Hub" calendar mirror | yes | ✅ | Managers/Calendar/CalendarIntegrationService.swift: writes, removes on off or sign-out |
| Apple Calendar denied (65) | iPhone Settings | yes | ✅ | |
| WhatsApp row (93) | info | n/a | ✅ | Static; says where messages open |
| Instagram bio link (99) | 6.8 Share your link | yes | 🔧 2ef59be | Opens Share your link (`MoreRoute.shareLink`, `ShareLinkScreen`), where the bio text and its Copy are (SET-19) |
| Import contacts (114) | 4.6 Import | yes | ✅ | Paywall at the limit (see 7.3) |
States: n/a.
Copy issues: none found.

### 7.10 Help  (Help/)
Reached from: More, Help.
Purpose: quick answers and a person.
Next step shown: questions, then "Write to support" - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Question rows (Help/HelpView.swift) | answer expands, with a link to the screen it names | yes | 🔧 2adf1fb | An answer that names a screen opens it (SET-20) |
| Write to support, Send feedback | Mail | yes | 🔧 6fcc3d2 | With no mail app a notice on the page gives the address to copy (SET-20; it was an alert that cut the sentence, MA-76) |
| Send problem reports (only when MetricKit left a report) | share sheet with `BelloHub-problem-reports.json` | yes | 🔧 a41bae41 | LP-04: crash and hang reports kept on the iPhone, sanitized; she picks where they go |
| Report an accessibility problem | Mail, pre-filled with the app version, iPhone, iOS, language and the accessibility settings in use | yes | 🔧 6c65353b | Wave 5 AX-S (D95); she edits the draft before sending; no mail app: the copy-address alert |
States: n/a.
Copy issues: `help.topic.whereData.answer` 🔧 c55d1bb. `help.topic.deleteClient.answer` matches the client edit screen (Export data, Delete data) ✅.

---

## Backlog items

The photo reminder switch and the aftercare template of the service editor are tracked once, in
[daily-work.md](daily-work.md) (WORK-17, WORK-04), because their effect belongs to the visit flow.

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| SET-01 | Booking page | Her client-facing WhatsApp number is never published and has no field (Account shows the sign-in phone as "WhatsApp number", read-only). Every "message me" path on the web is a dead end: late cancel and move "Ask them to message me", paused page, no-show "Pause online booking" (BS-03, T11). Needs: where the number lives and whether "message me" options require it | P1 | 🔧 1a7e010 (D62-1), 9068580 (also asked in the setup, prefilled with a phone sign-in); end to end checked in fd03100 (server test and Playwright spec of the wa.me buttons) | docs/flows/business-settings.md |
| SET-02 | Notifications | New bookings, Cancellations, Client check-ins and Follow-ups due switches change nothing; quiet hours apply only to local notifications while the text promises server behaviour (ENTRY-ACCOUNT-05, 13). Filter pushes on the server by the prefs or remove the switches | P2 | 🔧 b07b872 (check-ins and follow-ups wired, quiet-hours copy) + 782fa3b (server: `setNotificationPrefs`, `notifyOwner` skips what she switched off and sends passive alerts in quiet hours, today's visits and lateness always ring; New bookings / Cancellations switches back) | docs/flows/business-settings.md |
| SET-03 | Booking page | Readiness "Offered services" row is not tappable although it is the item that blocks going online; no hours item while the starter week goes online unconfirmed (BS-09, BS-18) | P2 | 🔧 1a7e010 | docs/flows/business-settings.md |
| SET-04 | Booking page | No "View my page": she cannot open what clients see (BS-12) | P2 | 🔧 1a7e010 | docs/flows/business-settings.md |
| SET-05 | Booking page | Changing the address while live gives no warning: shared links and QR break and the old address is freed (BS-07); Q5 whether the old address should redirect for a while | P2 | 🔧 381be29 (server redirect), 853620b (the app warning) | docs/flows/business-settings.md |
| SET-06 | Availability | Closing a weekday, shortening hours or adding days off over booked visits says nothing and offers nothing; reuse Block time's cancel-or-invite (BS-08) | P2 | 🔧 de32877 (lists the appointments the change leaves out, Reschedule each, Save my new hours or Cancel; nothing cancelled from here); 🔧 f4e29450 (wave 5 FT-09: a new break over a booked visit is raised too; `AvailabilityUITests`) | docs/flows/business-settings.md |
| SET-07 | Plan | The paywall does not continue the interrupted save, import or approval after a purchase; no "x of 10 used" on the Plan screen or the More row (ENTRY-ACCOUNT-06, T17) | P2 | 🔧 d939ba0 (paywall closes itself on a plan; import goes on; approval already did; counter on Plan and More); new-client save: CLI-13 0b3c3a1 (flow/w4-clients) | docs/flows/business-settings.md |
| SET-08 | Messages | Messages and the quick-reply preview carry her link even when the page is not online, and the preview falls back to `bellohub.app/maria` (BS-10) | P2 | 🔧 62523e1 (BookingSetupService.messageLink: only while the page is online; no made-up preview link; {link} and its lead-in dropped; note in the sheet and the editor) | docs/flows/business-settings.md |
| SET-09 | AI | Voice notes, Organize with the assistant and Delete recordings are saved but read by nothing (RT-08): wire them into the visit form or show them as information only | P2 | 🔧 3500a6b (D62-11: hidden) | docs/flows/business-settings.md |
| SET-10 | Catalog | Patch test requirement is not published to the web, so new clients book without knowing (BS-11, Q4: information only or enforce) | P2 | 🔧 9d0f432 | docs/flows/business-settings.md |
| SET-11 | Catalog | Product "Share with clients" has no effect; the client portal is never published (BS-04, Q3: portal in v1 or hide the switch) | P2 | 🔧 3500a6b (D62-5: hidden; the app never offered the portal) | docs/flows/business-settings.md |
| SET-12 | Language | Business time zone is never shown or editable (ENTRY-ACCOUNT-12) | P2 | 🔧 747c004 | docs/flows/business-settings.md |
| SET-13 | Copy | Copy issues listed per screen for the copywriter: "WhatsApp number" (7.1), "store" / "Store location" (6.7), "can write to you" and "opens WhatsApp" (6.7, 6.15, 6.16), `addOns.footer` (BS-13), `products.editor.shareHint` / `products.footer`, client reminders read as automatic, quiet hours urgent note (7.4), `aiSettings.does.*` (7.5), unused `formTemplates.placeholder.*` | P2 | 🔧 138adff (addOns.footer, aiSettings.does.3, ar of does.1/2; unused keys pruned); stale and already fixed: WhatsApp number 1a7e010, store / Store location, reminders, quiet hours (flow-settings), can write to you / opens WhatsApp (D62-1) | docs/flows/business-settings.md |
| SET-14 | Catalog | Editors close without a discard check (service, add-on, product, credential, quick reply, record field); deleting a service does not say how many future visits or waitlist entries use it (BS-17) | P3 | 🔧 5a9f92b (discard check in the six editors; delete counts upcoming appointments); left: waitlist entries are not counted (the waitlist names a service by text; wave 5 FT-09); 🔧 f4e29450 (wave 5 FT-09: the delete dialog also says how many people on the waitlist asked for the service, matched by its id) | docs/flows/business-settings.md |
| SET-15 | Catalog | Silent caps: services not capped while the server rejects more than 60 with a generic error; add-ons cut to 30 and credentials to 20 without a word (BS-14) | P3 | 🔧 b564028 (services), ad48cfc + eddd9ce (add-ons 30, credentials 20: notice on each screen) | docs/flows/business-settings.md |
| SET-16 | Booking page | "Go online" is enabled while the checklist is not ready; it fails into a notice instead of pointing at the missing item | P3 | 🔧 1a7e010 ("Add a service" replaces Go online while no service is active) | docs/flows/business-settings.md |
| SET-17 | Record fields | Opened from AI settings, Record fields has no services list, so "Only for these services" cannot be set there | P3 | 🔧 b0aa7d4 | docs/flows/business-settings.md |
| SET-18 | Booking page | Cancel policy and No-show policy push each other, so the stack can grow in a loop | P3 | 🔧 ebd9554 | docs/flows/business-settings.md |
| SET-19 | Integrations | "Instagram bio link" opens Booking page; the Instagram bio copy is one level deeper in Share your link | P3 | 🔧 2ef59be | docs/flows/business-settings.md |
| SET-20 | Help | Answers name screens without linking to them; "Write to support" does nothing visible when Mail is not set up | P3 | 🔧 6fcc3d2 (no mail app), 2adf1fb (each answer opens its screen) | docs/flows/business-settings.md |
| SET-21 | Availability | Swipe delete of a day off has no confirmation; buffer is set in two places (Availability and Booking rules) | P3 | 🔧 d1c4235 (swipe confirmation; the buffer stays in both places on purpose: one value, the same setting) | docs/flows/business-settings.md |
| SET-22 | Language | Leaving Language and region with unsaved changes drops them silently (Save in the toolbar only) | P3 | 🔧 747c004 | docs/flows/business-settings.md |
| SET-23 | Record fields | Empty state "Nothing to set up yet" has no action; catalog quick answers cannot be removed; forms take no question of her own | P3 | 🔧 073778f (Answers swipe: remove or put back the suggested answers; empty state Try again); a form question of her own stays a feature for later | docs/flows/business-settings.md |
| SET-24 | Settings | Several settings formatters use a fixed `currencyCode: "EUR"`; check none of them shows money in another currency | P3 | ✅ checked (w3-settings): none of those formatters is asked for money; they format dates, hours and minutes only | docs/flows/business-settings.md |
| SET-25 | More | Team row (a v1 non-feature) sits in the Business section; no "Import clients" row in the clients section although the comment says so | P3 | 🔧 3500a6b (D62-13: Team hidden), 2ef59be (Import contacts row) | docs/flows/business-settings.md |

## Not covered
- Privacy and security, Lock now, recovery key and Export all (7.7 to 7.9): being changed in parallel.
- Per-element tables of the add-on editor, credential editor, tag editor and field services sheet (read at list level).
- Server side of the no-show actions (approve or pause at the limit) and of the cancel and move rules on the web.
- Onboarding hand-off into these settings and Home "go online" nudges (Home is mapped later).
- What the web shows for rules text, credentials and workplace visibility per locale.
- Smart-slot preview parity with the server, and the 600-interval cap.
- Visual checks: dark mode, Dynamic Type, Arabic layout.
