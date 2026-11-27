# BelloHub flow-completeness audit: Business configuration and its propagation

Auditor: BUSINESS-SETUP. Read-only, by code. Date: 2026-11-25. Branch main @ fc50aa8.
Confidence: C = confirmed (traced in code), L = likely, D = needs device.

## 1. Scope covered and flow maps

Screens: 6.1 Services, 6.2 ServiceEdit, 6.3 AddOns, 6.4 Products, 6.5 Availability (+ hours/break/day-off sheets), 6.7 BookingSettings (readiness, pause, approval, guests, rules, slot preview, workplace), 6.8 ShareLink/QR, 6.9 QuickReplies, 6.10 Credentials, 6.12 Tags, 6.15 NoShowPolicy, 6.16 CancelPolicy, Shared/BookingLink, Shared/Options. Managers: PublishingService, VaultPublishingSource, PublishPayloads, BookingSetupService/Editor, QuickReplyRenderer. Web readers: web/src/routes/booking/BookingHome.tsx, manage/CancelPage.tsx, portal.

### 6.7 Booking settings (BelloHub/Screens/BookingSettings/BookingSettingsContentView.swift)
| Element | Effect | Purpose reached? |
|---|---|---|
| Link card Copy / Share (Shared/BookingLink/BookingLinkCard.swift:61-71) | clipboard / system share sheet | yes (even when not online; status line says "Preview only") |
| Link card "Go online" (BookingLinkCard.swift:87) | PublishingService.goOnline | partial: enabled while checklist incomplete; result is an error notice without a way forward |
| Choose address (BookingSettingsContentView.swift:104) | push ShareLinkView | yes |
| Share row (:107) | push ShareLinkView | yes |
| Take page offline + confirm (:67,:117) | PublishingService.stop | partial: fails if no active service (see F-02) |
| Readiness: link row / workplace row (Cards/BookingReadinessSection.swift:37,67) | push ShareLink / Workplace | yes |
| Readiness: services row (BookingReadinessSection.swift:97-120) | nothing (not a button) | **no** |
| Publish failure notice (Cards/PublishFailureNotice.swift:18) | Try again only for offline/busy/locked/rejected/keyMismatch | partial: needsX / signedOut / addressTaken have no action |
| Accepting switch -> PauseSheet (:155, Sheets/PauseSheet.swift:78) | pause saved, republished | yes, unless a publish blocker exists (F-01) |
| Return date picker / clear / choose date / resume (:203-216) | editor.apply | yes |
| Confirm new clients first (:161) | page.confirmNewClients -> requiresApproval | yes (web shows approval notice, BookingHome.tsx:79) |
| Guests stepper (:254) | page.maxGuests | yes |
| Where you work row (:178) | push WorkplaceView | yes |
| Rules: availability row (Cards/BookingRulesSection.swift:70) | NavigationLink(value: MoreRoute.availability) | yes on the More stack only |
| Buffer / notice / window / slot step / compact (BookingRulesSection.swift:80-135) | saveAvailability -> republish | yes |
| Cancel / no-show rows (:137,:154) | push policy screens | yes |
| Profession suggestion "Use these" | useSuggestedDefaults | yes |
| Slot preview service picker (Cards/SlotPreviewSection.swift:47) | local preview | yes |
| "Preview / see my page" (spec 6.7 -> Bk-1-Page) | **missing** | no |

### 6.8 Share link (ShareLink/ShareLinkView.swift, ShareLinkViewModel.swift)
Address field + suggestions + Save address (yes; changing a live address has no warning, F-07); QR (yes); Share (ShareLink item: full URL, yes); Copy link (yes); Table card image share (yes); Instagram/WhatsApp copy cards (yes); Go online / failure notice (as 6.7).

### 6.16 / 6.15 policies
Every chip/switch saves through BookingSetupEditor and republishes (PublishPayloads.policy, rulesText) - yes. CancelPolicy "message" choices (CancelPolicyView.swift:109,126) lead the client to a dead end on the web (F-03). Missing from spec: "See the message", "See it as a client" (6.16), "Friendly note after the 2nd one" (6.15). NoShow "Ready-made messages" row -> QuickRepliesView (generic list) - partial.

### 6.5 Availability (Screens/Availability)
Day switch, hours sheet, add/edit/delete break, buffer menu, add/edit/delete day off (swipe and sheet) - all save + republish (yes). Nothing tells her about visits already booked in hours she closes or days she takes off (F-08). Spec "Block days" -> BlockTime not linked; BlockTime blocks never listed here.

### 6.1/6.2/6.3/6.4 catalog
Services: add (toolbar + empty CTA + row), edit sheet, swipe switch off/on, delete with confirmation, reorder, Add-ons link, Products link - all reach the vault and republish (yes). ServiceEdit toggles: photos reminder has no consumer (F-05), aftercare only pre-fills her private record (F-06), patch test never reaches the web (F-11). Add-ons: switch, edit, delete, reorder (yes); footer claim about price visibility untrue (F-13). Products: add/edit/delete, Shared/Private chip - chip has no effect anywhere (F-04); product list is offered in the treatment form (yes, Treatment/TreatmentFlowViewModel.swift:233).

### 6.9 Quick replies, 6.10 Credentials, 6.12 Tags
Quick replies: add/edit/reset/delete (yes); used by MessageClient and ClientMessage composers (yes). Credentials: page switch, add/edit/delete, registration, preview (yes; published PublishPayloads.swift:221, shown BookingHome.tsx:85). Tags: add/edit/recolor/delete/reorder (yes); used in client filter/form/profile (Screens/Clients/Support/ClientListFilter.swift etc.).

## 2. Findings (most severe first)

### BUSINESS-SETUP-01 · P1 · Once online, removing the last active service or the workplace address freezes the page: no later change (pause, hours, deletions) is ever published
- Evidence (C): PublishingService.swift:241-245 runs `PublishPayloads.blocker` before every publish and returns without publishing; blocker = no slug / no active service / incomplete location (Models/Booking/Publishing/PublishPayloads.swift:24-31). The server keeps the last page, so the deleted/switched-off services and old hours stay bookable. `needsWorkplace` was added later (commit 33d22d4), so a professional who went online before that commit without an address is frozen on her next change. The More row hides it: `.error(_, wasOnline: true)` shows the normal summary ("Taking bookings") (Support/PublishStatusText.swift:19-20). Workplace "Remove" confirmation does not warn (strings workplace.remove.confirmMessage; WorkplaceViewModel.swift:103). Readiness checklist is hidden while live (BookingReadinessSection.swift:22).
- Impact: Maria goes on vacation, switches all services off and pauses the page; the pause is never published and clients keep booking the old services during her vacation.
- Fix: in PublishingService.publishOnce, when `isLive`, never block the pause/stop path: publish `acceptingBookings=false` (profile with the last accepted services) when a blocker appears, or block only the first go-online; treat a missing address as optional after go-live (owner decision, see Q1). Show the blocker as "Needs attention" in the More row also when wasOnline; warn in the workplace remove dialog and on switching off the last service. Tests in PublishingServiceTests for live+blocker.
- Size M. Deps: owner decision Q1.

### BUSINESS-SETUP-02 · P1 · "Take page offline" fails when no service is active, so she cannot stop her page
- Evidence (C): PublishingService.stop() (PublishingService.swift:170-196) publishes `PublishPayloads.profile` with services = active services only; the server schema requires `services.min(1)` (firebase/functions/src/contracts/profile.ts:121). Result `.rejected` -> "Your page could not be published. Check your details" (PublishStatusText.swift:82-86).
- Impact: combined with F-01 she has no way at all to stop bookings from the app after switching services off.
- Fix: stop() (and the paused publish of F-01) sends the last accepted service list (`lastProfile`) or inactive services marked not bookable; or relax the server to allow 0 services when acceptingBookings=false. Size S-M. Deps: backend if schema changes.

### BUSINESS-SETUP-03 · P1 · Client-facing "message the professional" paths are dead ends: the app never publishes her WhatsApp number
- Evidence (C): ProfessionalProfile has no phone/WhatsApp (Models/Business/ProfessionalProfile.swift:17-37); PublishProfileRequest.Profile has no `whatsappE164` (PublishProfileRequest.swift:14-35) though the contract has it (contracts/profile.ts:119). Web: `whatsAppUrl(undefined) -> null` (web/src/lib/whatsapp.ts:5-6) so: paused page says "Send a message and you will get an answer" with no button (BookingHome.tsx:43-50, i18n bk1.paused.*); CancelPolicy "ask by message" after the window shows "Please message {name}." with no button (CancelPage.tsx:91-99); "message to reschedule" option hidden (CancelPage.tsx:112-116); also ReschedulePage.tsx:130, ManagePage.tsx:112, FindPage.tsx:123, RebookPage.tsx:127, and D58 WhatsApp verification fallback.
- Impact: Maria picks "Clients message me" for late cancellations (CancelPolicyView.swift:109-114); a client 3 h before the visit opens her link, is told to message Maria, and has no number: she simply does not come (no-show).
- Fix: add a "WhatsApp for clients" field (profile or BookingSetup) with E.164 validation in Account or Booking settings; publish `whatsappE164` in PublishPayloads.profile; until set, CancelPolicy disables the "message" choices with an explanation and the readiness checklist recommends it. Also consider publishing `city`/`bio`. Size M. Deps: none on server (contract exists).

### BUSINESS-SETUP-04 · P2 · Product "Share with clients" has no effect; the client portal is never published
- Evidence (C): `sharedWithClient` is only read by ProductRules/Draft and the vault index (rg); no caller of `publishPortal` in the app (firebase/functions/src/owner/publishPortal.ts exists; contracts/owner.ts:225-264 carries products; web PortalPage.tsx:204 shows them). Copy promises "Shows in their journey after a visit" / "Shared products appear in the client's own view" (strings products.editor.shareHint, products.footer).
- Impact: she marks products as shared expecting clients to see them; nobody ever does.
- Fix: either wire the portal (publish per client after a visit, owner decision Q3) or hide the chip and change the copy. Size S (hide) / L (portal).

### BUSINESS-SETUP-05 · P2 · "Before and after photos: Remind me to take them" is a switch with no consumer
- Evidence (C): `remindBeforeAfterPhotos` read only by ServiceRow badge (Services/Rows/ServiceRow.swift:72); no reminder in BeforeYouStart, treatment flow or notifications.
- Fix: show a "Take before photos" prompt in BeforeYouStart / treatment form start and an "after photos" item at close when the service has it; or remove the switch. Size S-M.

### BUSINESS-SETUP-06 · P2 · Service aftercare template is never shared with the client
- Evidence (C): only used to pre-fill her private record (Treatment/TreatmentFlowViewModel.swift:308-315); the "Aftercare" quick reply after a completed visit (Appointments/Support/MessageSuggestion.swift:16) has no access to it (AppointmentMessageComposer.swift:59-68 offers no aftercare value). Copy: "Share a template with the client" (onb.service.aftercareHint).
- Fix: add an `{aftercare}` word filled with the service's template (business text, not clinical) and put it in the built-in Aftercare reply; or reword. Size S. Deps: privacy check (docs/06 section 8).

### BUSINESS-SETUP-07 · P2 · Changing the booking address while online silently breaks every link and QR already shared and frees the old address
- Evidence (C): ShareLinkViewModel.saveAddress (ShareLinkViewModel.swift:163-171) has no warning; PublishingService.ensureAccountAndAddress claims the new slug (PublishingService.swift:278-282); server deletes old slug and page (firebase/functions/src/owner/claimSlug.ts:13-14,36-37).
- Fix: when live and a slug exists, confirmation dialog ("Your old link, QR and table card stop working; reprint/share again"); optionally a server redirect/hold of the old slug. Size S (dialog).

### BUSINESS-SETUP-08 · P2 · Closing hours or adding days off ignores visits already booked there
- Evidence (C): DayOffSheet only states "Visits already booked on these days are not moved" (Availability/Sheets/DayOffSheet.swift:53); AvailabilityViewModel.commit saves without checking appointments (AvailabilityViewModel.swift:134-148); same for switching a weekday off (:83) and new breaks. Spec 6.5 says "Block days" opens BlockTime (docs/screens/HANDOFF.md:533-540), which has the cancel-or-invite flow (Screens/Calendar/BlockTime). "Blocked" day-off kind duplicates BlockTime.
- Impact: she closes Saturdays; three Saturday clients (some from the link) are never told.
- Fix: before saving, count affected visits (AppointmentService) and offer "Review N visits" -> BlockTime/Reschedule or message; route the "Blocked" kind / "Add days off" with visits to BlockTimeView. Size M.

### BUSINESS-SETUP-09 · P2 · Readiness checklist and failure notices do not lead to every missing item
- Evidence (C): services row is a plain HStack, no navigation (BookingReadinessSection.swift:97-120); Booking settings has no link to Services at all; PublishFailureNotice has no action for needsService/needsWorkplace/needsAddress/addressTaken/signedOut (PublishStatusText.swift:108-113); "Sign in again" offers no sign-in; Go online stays enabled while not ready (BookingLinkCard.swift:59,87-98).
- Fix: make the services row a NavigationLink(value: MoreRoute.services) (or closure); give the failure notice a destination per failure (share link, workplace, services, account sign-in); disable Go online with the checklist when not ready. Size S.

### BUSINESS-SETUP-10 · P2 · Messages carry a booking link that does not work (not online) or a literal "{link}" (no address)
- Evidence (C): MessageClientViewModel.swift:79,98-100 and ClientMessageViewModel.swift:109 use the slug regardless of PublishingService.state; QuickReplyRenderer leaves an unfilled `{link}` as written (Models/Messages/QuickReplyRenderer.swift:29-34,94-95). QuickReplies preview falls back to someone else's address "maria" (QuickRepliesViewModel.swift:160).
- Fix: when the page is not live or no slug, drop the link line (like `{address}`, QuickReplyRenderer.withoutAddress) and show a quiet note "Your booking page is not online" with Go online; preview uses a neutral placeholder. Size S.

### BUSINESS-SETUP-11 · P2 · Patch-test requirement never reaches the booking page
- Evidence (C): PublishProfileRequest.Service has no patch-test field (PublishProfileRequest.swift:59-71); no "patch" in web/src. Spec 6.2 "Ask new clients for a patch test at least 48 hours ahead".
- Impact: a new client books lash tint for tomorrow; Maria sees a warning in the app only.
- Fix: publish `patchTestHours` per service; web shows a note and (owner choice) enforces min notice for new clients or routes to approval. Size M. Deps: backend + web, owner decision Q4.

### BUSINESS-SETUP-12 · P2 · No way to open her own public page (spec 6.7 Preview, 6.16 "See it as a client")
- Evidence (C): no openURL/Link to link.url in BookingSettings/ShareLink/BookingLinkCard (rg). HANDOFF 6.7 "Vai para Bk-1-Page".
- Fix: "View my page" button (Link(destination: link.url)) on the card when live, and on CancelPolicy "What clients read". Size S.

### BUSINESS-SETUP-13 · P3 · Add-ons footer says prices follow price visibility; they never do
- Evidence (C): PublishPayloads.addOns publishes priceText whenever priceAmount exists (PublishPayloads.swift:212-219); footer string addOns.footer. Fix: apply the service's/hide rule or a per-add-on show switch, or reword. Size S.

### BUSINESS-SETUP-14 · P3 · Silent caps and server limits
- Evidence (C): services not capped while server max is 60 (PublishPayloads.swift:62 vs contracts/profile.ts:121) -> generic "rejected"; add-ons silently cut to 30, credentials to 20 (PublishPayloads.swift:213,225). Fix: say so in the lists / in the failure text. Size S.

### BUSINESS-SETUP-15 · P3 · Unreachable capability: per-client "stop online booking"
- Evidence (C): BookingRepository.setOnlineBookingStopped (Managers/Booking/BookingRepository.swift:28, RemoteBookingRepository.swift:45) has no caller. Fix: entry on the client profile / NoShowHistory ("Stop online booking for this client") or remove. Size S-M (cross-boundary with clients auditor).

### BUSINESS-SETUP-16 · P3 · After "Take page offline" the More row says "Not online yet"
- Evidence (C): stop() sets state .notOnline (PublishingService.swift:194) and rowSubtitle maps it to "Not online yet" (PublishStatusText.swift:15-16) while the page is still served as not taking bookings. Fix: a distinct "Offline (not taking bookings)" state. Size S.

### BUSINESS-SETUP-17 · P3 · Destructive/unsaved edits
- Service, add-on, product, credential, quick-reply sheets dismiss on Cancel/swipe without a discard confirmation (e.g. ServiceEditorSheet.swift:60-63). Deleting a service does not say how many future visits/waitlist entries use it; web "book again" and waitlist offers for a removed service fail (resolveOffer NOT_FOUND, firebase/functions/src/lib/calendar.ts:143-145). Fix: interactiveDismissDisabled when dirty + confirm; delete dialog with count and "switch off instead". Size S.

### BUSINESS-SETUP-18 · P3 · Readiness ignores the starter hours
- Pages go online with the unconfirmed Mon-Fri 09-18 starter week (VaultPublishingSource.swift:47; Availability starter notice). Fix: checklist item "Check your hours" until saved once. Size S.

## 3. Completeness improvements (ranked)
1. Make publishing robust after go-live (F-01/F-02): pause/stop always publishable, blockers only gate the first publish, honest More row. Highest value: protects every live professional.
2. Client contact channel (F-03): one WhatsApp number field, published; unlocks paused page, late-cancel "message", reschedule-by-message, Find, Rebook and the D58 fallback on the existing web.
3. Readiness checklist as a real guide (F-09, F-18, F-12): every row navigates, Go online disabled until ready, "View my page" once live, hours row.
4. Availability changes with consequences (F-08): reuse BlockTime's cancel-or-invite for days off and closed weekdays.
5. Make every service switch do something (F-05, F-06, F-11): photo reminder in BeforeYouStart, {aftercare} in the Aftercare reply, patch-test note on the web.
6. Link hygiene in messages (F-10) and address-change warning (F-07).

## 4. Open questions for the owner
- Q1: Is the workplace address mandatory to go online (added in 33d22d4)? Home-visit/mobile professionals and those who prefer not to publish an address are blocked; the earlier design (client-messages-location notes) made it optional.
- Q2: Where should her client-facing WhatsApp number live (profile vs booking settings), and should it be required when policies say "message me"?
- Q3: Is the client portal (/p/{token}, shared products, aftercare) in v1? If not, hide "Share with clients".
- Q4: Patch test on the web: information only, or enforce notice/approval for new clients?
- Q5: Should a changed booking address keep redirecting from the old one for some time?

## Not covered (second pass)
- Per-element tables for QuickReplyEditorSheet, CredentialEditorSheet/PreviewSheet, TagEditorSheet/TagDeletionDialog, AddOnEditorSheet, ProductEditorSheet, DayHoursSheet, BreakSheet, ServiceTiming/Category/Contraindication sections (read only at list level).
- Approval mode -> Inbox request -> notify client chain (Inbox auditor), D42 paywall on approval.
- Onboarding hand-off into these settings and Home "go online" nudges.
- Web rendering of rulesText per locale, location visibility "confirmed" on manage page, smart-slot preview parity with server.
- Personalization screen (Shared/Options consumer) and OptionCatalogService archive flows.
