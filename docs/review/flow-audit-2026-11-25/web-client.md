# WEB-CLIENT audit: flow completeness of the client web app (web/src) and the links clients receive

Auditor scope: web/src (booking, manage, portal, form, checkin, data routes; app/, components, api, i18n), the e-mails in firebase/functions/src (bookingEmails, emailTemplates), WhatsApp templates (docs/strings/message-templates.json, iOS ClientLinkPlan), unmerged branch feature/flow-improvements (254d911). Read-only; nothing was built or run. Confidence: C = confirmed in code, L = likely, D = needs device.

## 1. Scope covered and flow map

Screens read in full: App/router/TokenLayout/pageData, BookingHome (Bk-1), ServiceStep (Bk-2), TimeStep (Bk-4), OfferStep, YouStep (Bk-5), VerifyStep (Bk-6) + useVerification + submit.ts, FirstVisitStep (Bk-7), ConfirmedStep (Bk-8), ReviewStep (Bk-10), FindPage (Bk-11), WaitlistSheet, ManagePage (Bk-9), ReschedulePage (Cl-9), CancelPage (Cl-6), PortalPage (Cl-2), RebookPage (Cl-3), IntakePage (Cl-4), CheckInPage (Cl-5), MyDataPage (Cl-7), errors/transport/Feedback, CalendarSheet, PersonalLink, Button/Layout, digits.

### Core flow map (short)
| Screen | Element | Effect | Purpose reached? |
|---|---|---|---|
| Bk-1 | Book / service row | -> Bk-2 (preselect) BookingHome.tsx:43,106 | yes |
| Bk-1 paused | Message on WhatsApp | wa.me; absent if no public number BookingHome.tsx:46 | partial (no number = only Find link) |
| Bk-1 | Find my appointment | -> Bk-11 :138 | yes |
| Bk-2 | Continue | -> Bk-4; disabled w/o service, `missing` notice is unreachable (Button blocks onClick) ServiceStep.tsx:49-60 | yes |
| Bk-4 | Slot + Continue | holdSlot -> Bk-5; slotTaken -> suggestions TimeStep.tsx:149-180 | yes |
| Bk-4 | Join waitlist | joinWaitlist -> done notice WaitlistSheet.tsx:38-56 | yes |
| Offer link /{slug}/time?offer= | getHold -> Bk-5 or "gone" -> service | OfferStep.tsx:24-51 | yes |
| Bk-5 | Send code | trusted device -> Bk-7, else Bk-6 YouStep.tsx:64-96 | yes (F08 fixed: digitsOnly) |
| Bk-6 | Verify / resend / change e-mail / "I didn't get the code" -> WhatsApp request | VerifyStep.tsx:74-112 | yes if pro has public WhatsApp; else dead end (WEB-CLIENT-06) |
| Bk-7 | Confirm / Skip | createBooking -> Bk-8 / Bk-10 / Bk-1 / Bk-4 submit.ts:91-137 | yes |
| Bk-8 | View appointment, Add to calendar, personal link copy, health form card, Book again | ConfirmedStep.tsx:130-175 | yes (lost on refresh, WEB-CLIENT-13) |
| Bk-10 | Back to page; WhatsApp reference message (unverified) | ReviewStep.tsx:40-171 | partial (no link/status path, WEB-CLIENT-08) |
| Bk-11 | e-mail -> code -> list -> /m/{token} | FindPage.tsx | yes (es-419 copy wrong, WEB-CLIENT-07) |
| Bk-9 | Reschedule / Cancel rows | -> Cl-9 / Cl-6 or wa.me; inert span when no WhatsApp ManagePage.tsx:212-216,268,274 | NO when no public WhatsApp (WEB-CLIENT-02) |
| Bk-9 | Confirm presence / running late / add to calendar / check-in / health form / my data / forget device | ManagePage.tsx:117-186,401-448 | yes |
| Bk-9 cancelled/declined | Book again -> rebook | :395 | yes (branch needed for manual/removed service) |
| Bk-9 completed visit | (no rebook entry) | only check-in link :407 | NO (WEB-CLIENT-09) |
| Cl-9 | pick slot -> move/request; message mode | ReschedulePage.tsx:87-147 | yes direct/request; message mode w/o WhatsApp = dead end; only 10 days shown (WEB-CLIENT-12) |
| Cl-6 | cancel free/late; message mode; reschedule instead | CancelPage.tsx:54-121 | yes; message mode w/o WhatsApp = dead end |
| Cl-2 portal | Book again; tabs | PortalPage.tsx | UNREACHABLE in production (WEB-CLIENT-01) |
| Cl-3 rebook | pick slot -> rebook | RebookPage.tsx:129-147 | partial (removed/manual service = generic error loop on main, WEB-CLIENT-04) |
| Cl-4 intake | submit sealed; already-done; closed | IntakePage.tsx | yes; key-rotation retry stuck (WEB-CLIENT-10) |
| Cl-5 check-in | feeling/note/photo -> sealed | CheckInPage.tsx | yes, but the message the pro sends never links here (WEB-CLIENT-03) |
| Cl-7 my data | copy/delete request sealed | MyDataPage.tsx | yes (no persistence of "sent") |
| Expired/unknown link | FullState, no action | TokenLayout.tsx:62-65 | honest dead end (P3) |

## 2. Findings (most severe first)

### WEB-CLIENT-01 · P1 · The client portal (Cl-2) and portal rebook (Cl-3 /p/) are unreachable in production
Evidence: no Swift code calls `publishPortal` (rg over BelloHub/ finds none; only firebase/functions/src/owner/publishPortal.ts, tests, schemas). Portal tokens are created only by publishPortal, so /p/{token} and /p/{token}/rebook (App.tsx:124-130,159; PortalPage.tsx; RebookPage.tsx:44-58) can never be opened by a real client. PROGRESS.md:721-722 marks 9.2/9.3 "done" (mock-only, portal.spec). Spec Cl-1-Reminder -> Cl-3 ("Your details are saved, just choose a time") is therefore never delivered; follow-up/win-back messages carry the booking page (ClientMessageComposer.swift:31-42) so returning clients redo details + e-mail code (unless trusted device).
Impact: Ana gets "time for your next Brazilian Glow" on WhatsApp, lands on the generic page, retypes name/phone/e-mail and waits for a code; aftercare/journey the pro "shared" never reaches her.
Fix: iOS: a PortalService that publishes the portal per client (token in Keychain/vault, clientRef = client id, content = past visits summaries she chose, aftercare, products, rebook {serviceId, addOnIds, client}) and puts /p/{token} or /p/{token}/rebook as {link} in followUp, winBack, aftercareLink and the post-visit messages; revoke on client delete. Or, if the owner defers the portal, mark 9.2/9.3 as not shipped and remove the routes. Size L (iOS + small web). Deps: iOS, backend exists; owner decision.

### WEB-CLIENT-02 · P1 · Reschedule/Cancel become inert rows when the professional has no public WhatsApp
Evidence: ManagePage.tsx:212-216 renders `<span class=list-row>` with a chevron when `whatsAppUrl` returns null (whatsapp.ts:5-6); used for reschedule `message`/`unavailable` (:268) and cancel `askByMessage`/`unavailable` (:274). ReschedulePage message mode (:134-146) and CancelPage message mode (:91-99) render no bar when `message === null`: title + text only. Texts say "Message {name} to cancel" (en bk9.cancel.message) with nothing to tap.
Impact: after the free window a client who cannot come has no way to cancel or tell the pro; slot stays booked, no-show recorded.
Fix: (a) when no WhatsApp, fall back to the other channels the page has: a `tel:`/mailto? (server has no pro e-mail field) or, better, allow the server action with warning (`allowedWithWarning`) / send a "cancellation request" (new token action like requestReschedule, push to pro); (b) at minimum never render an inert chevron row: show explanatory text. Also make the iOS booking settings require a public WhatsApp when policy is "ask by message". Files: ManagePage.tsx, CancelPage.tsx, ReschedulePage.tsx, backend token/ (new requestCancel) or policy validation in iOS CancelPolicy. Size M. Deps: backend + owner decision.

### WEB-CLIENT-03 · P1 · The check-in message the professional sends never opens the check-in page (cross-boundary)
Evidence: built-in reply `checkIn` "Tell me in one tap: {link}" (BuiltInQuickReply.swift:91-94), chosen for past visits (MessageSuggestion.swift:15) and the follow-up "Check in" action (FollowUpAction.swift:17-18). The link comes from ClientLinkPlan.request: `appointment.endsAt > now` else `.bookingPage(.notActive)` (ClientLinkPlan.swift:22-24); server mintManageLink also refuses ended bookings (mintManageLink.ts:38-40) and always returns /m/{token}, never /m/{token}/checkin. So the client lands on /{slug} (Bk-1) instead of Cl-5 (CheckInPage.tsx).
Impact: "one tap" check-in becomes the booking page; the sealed check-in (and reaction safety notice) is effectively only reachable if the client kept her original link and finds the card on Bk-9.
Fix: backend: allow mintManageLink (or a new mintCheckInLink) for confirmed bookings ended < 7 days (token lives until purgeAt) and accept a `step` ("checkin"); iOS: for checkIn/aftercare replies request that link and append /checkin; ClientLinkPlan gets a "post-visit" case. Size M. Deps: backend + iOS.

### WEB-CLIENT-04 · P1 (fixed on branch) · Rebooking a manual visit or a removed service ends in a generic error/expired page
Evidence (main): RebookPage manage path sends `booking.service.id` (may be the 'manual' sentinel, registerManualBooking.ts:106) to getSlots without rescheduleToken and to api.rebook whose contract requires Uuid (contracts/public.ts:296) -> load error + Retry loop (RebookPage.tsx:216-220); portal path throws notFound -> "This link has expired" (RebookPage.tsx:49). Cancelled-visit "Book again" (ManagePage.tsx:395, CancelPage.tsx:79) leads here.
Fix: merge the branch (rebookOffer.ts + honest notice with "Book" + "Message") after the items in section 2b. Size S.

### WEB-CLIENT-05 · P2 · Guest + add-on duration shown on main disagrees with the server
Evidence: web totals = (service + add-ons) × people (summary.ts:35-40) but server = service × people + add-ons once (functions/src/lib/rules.ts:187-189; API.md registerManualBooking). Bk-2 bar, Bk-4 lead, Bk-5 guest notice show the larger time; confirmation uses server times. Mock uses web totals so e2e is consistent with itself (booking.spec.ts:25 expects 150; real server gives 135).
Fix: branch summary.ts change + update booking.spec.ts:25 to 135 and the comment. Size S.

### WEB-CLIENT-06 · P2 · No path forward when the e-mail code never arrives and the pro has no public WhatsApp (D58)
Evidence: VerifyStep.tsx:58,202 hides the WhatsApp request when `whatsappE164` is undefined; the sheet offers only spam/resend/change e-mail. When e-mail is not configured server-side, sendEmailCode throws NOT_CONFIGURED -> 'unavailable' "The service is busy right now" (errors.ts:43, Feedback.tsx:105) forever; same in FindPage.
Impact: a client with a mistyped-but-valid address or blocked mail cannot book or find her appointment at all.
Fix: when no WhatsApp, offer an unverified request flagged like D58 but with the reference shown for the pro to confirm by phone, or require the public WhatsApp when e-mail is the only verification. Map NOT_CONFIGURED to an honest "online booking cannot send codes right now, message {name}". Size S-M. Owner decision.

### WEB-CLIENT-07 · P2 · es-419 (Latin America) "Find my appointment" asks for the phone number while the field is e-mail
Evidence: i18n/overrides/es-419.json bk11.sub "Escribe el número con el que reservaste", bk11.none "...con este número", bk11.notExpected "...mismo número"; FindPage.tsx:57 is an e-mail field (D46). es-MX says "correo".
Fix: drop these three overrides (inherit es-MX) or reword with "correo"; run derive-locales.py. Size S.

### WEB-CLIENT-08 · P2 · Bk-10 "request sent" promises the personal link "on WhatsApp" and offers no way to follow or withdraw the request
Evidence: ReviewStep.tsx:143-173 (no link, no status). en bk10.sentText / cl3.sentText: "When {name} confirms, your personal link arrives on WhatsApp" — in v1 (D31/D57) the link arrives by e-mail: bookingPending already contains it and bookingApproved again (bookingCreate.ts:309-317, respondBookingRequest.ts:101-112, emailTemplates.ts:172-177). The createBooking result carries manageToken for pendingApproval too.
Impact: client waits for a WhatsApp that only comes if the pro types it; cannot cancel a request she no longer wants.
Fix: show PersonalLink + "We emailed it to you" on Bk-10 and RebookPage pending state; reword bk10.sentText/cl3.sentText in 14 locales by channel (like bk8.sub). Size S-M.

### WEB-CLIENT-09 · P2 · A completed visit has no "Book again" on its manage page
Evidence: ManagePage.tsx:391-399 shows Book again only for cancelled/declined (`gone`); completed (:407) only shows check-in. RebookPage supports /m/{token}/rebook for past visits (branch e2e portal.spec seeds status completed) but no UI entry. noShow status shows nothing actionable.
Fix: add the book-again card for `isCompleted` and noShow (server decides approval). Size S.

### WEB-CLIENT-10 · P2 · Sealed pages: key-rotation retry reuses the stale key, and "message {name}" has no button
Evidence: on keyMismatch IntakePage/CheckIn/MyData call `api.forgetPublicPage` (IntakePage.tsx:131-136, CheckInPage.tsx:122-127, MyDataPage.tsx:166-170) but the key comes from getFormContext loaded by TokenLayout, never reloaded (TokenLayout passes `reload`, unused). Retry seals to the same old key -> loop. cl4.err.key says "Please message {name}" with no wa.me link on these pages; check-in "reaction" reply promises contact but offers no WhatsApp button (CheckInPage.tsx:67-79).
Fix: use the `reload` arg of TokenLayout on keyMismatch (keep typed answers in component state by lifting or re-seal after reload); add a "Message {name}" ExternalLink on error and on care replies. Size S.

### WEB-CLIENT-11 · P2 · Declined reschedule requests are invisible to the client
Evidence: getBooking returns pendingReschedule status 'declined' (token/getBooking.ts:82-84) but ManagePage only reads 'pending' (ManagePage.tsx:42-44); respondRescheduleRequest e-mails only on accept (:80-87). The message template rescheduleDeclined exists but iOS never uses it (rg finds no Swift use).
Fix: Notice "{name} could not move it to … Your appointment stays …" + reschedule/message actions; e-mail bookingRescheduleDeclined. Size S (web) + S (backend).

### WEB-CLIENT-12 · P2 · Reschedule and rebook pickers show only the first 10/12 days with free time inside 28/35 days
Evidence: ReschedulePage.tsx:26-27,81; RebookPage.tsx:37-38,124; no month navigation, ignores profile maxDaysAhead.
Impact: "move it to next month" impossible online; message path only.
Fix: reuse Calendar month view from TimeStep (maxDaysAhead) in both. Size M.

### WEB-CLIENT-13 · P3 · Refresh/return loses Bk-8 and Bk-10 (result is memory-only)
ConfirmedStep/ReviewStep redirect to Bk-1 when `state.result` is null (ConfirmedStep.tsx:64-70, ReviewStep.tsx:34-38); in-app browsers often reload after wa.me. Mitigated by e-mail + Find. Fix: on confirmed, replace history with /m/{token} after showing Bk-8, or keep bookingId+status (not token) in sessionStorage to show "check your e-mail". Size S.

### WEB-CLIENT-14 · P3 · Disabled "Continue" never explains (dead notices)
ServiceStep.tsx:50-56 and TimeStep.tsx:150-153,191 set `missing` only inside onClick, which Button blocks when disabled (Button.tsx:38-42). Make the button not disabled and let the notice show, as Button's own comment promises. Size S.

### WEB-CLIENT-15 · P3 · Errors after a stale view do not refresh the booking
'notAllowed' "This is not available any more. Send a message" (CancelPage/ReschedulePage/ManagePage ErrorNotice) without reload or message button. Fix: on notAllowed reload TokenLayout data. Size S.

### Other P3 notes
- Expired link page has no forward path (TokenLayout.tsx:62-65): server could return the public slug (non-personal) so the page offers "Book with {name}".
- MyData "request sent" is in memory only (MyDataPage.tsx:41); reopen shows the buttons enabled again.
- Bk-1 with zero services and accepting=true: empty list, Continue disabled, no explanation.
- FindPage list has no status chip for pendingApproval items.
- Running-late chips are not disabled while busy (ManagePage.tsx:379-385).

## 2b. Unmerged branch feature/flow-improvements (254d911) — verdict: correct direction, NOT ready to merge as is
What it does: rebookOffer.ts (exact offer must still be bookable: guests <= maxGuests, service and add-ons still published, <= 12 h); RebookPage shows an honest notice with "Book" (-> /{slug}) and "Message" instead of a broken picker, and loads the public page for current durations; summary.ts totals aligned with server (add-ons once); bk5.guestTotal drops "{each}" in 14 locales; 2 new keys cl3.guestsUnavailable/offerUnavailable in 14 locales; mock rebook keeps guests like the server; 2 e2e + unit tests. Main is unchanged in web/ since its base (627ed06), so it applies cleanly.
Missing / wrong:
1. web/test/e2e/booking.spec.ts:25 still expects durationMinutes 150; with the branch the mock returns 135 -> test fails. Update value and comment.
2. German strings use "du" (Wähle, kontaktiere) while the catalog and docs/07 require "Sie" ("Wählen Sie … oder kontaktieren Sie {name}"); check-i18n's regex (scripts/check-i18n.ts:147) does not catch verbs, so the gate passes.
3. New keys inserted out of order (after cl3.best, before cl3.bestNote) — harmless unless a sort check exists; tidy.
4. Not run: npm run i18n (derive-locales --check: es-419 and en-GB were edited by hand, consistent but must be verified), typecheck, lint, unit, e2e.
5. No DESIGN.md / docs/agent-notes update for the new Cl-3 state; PROGRESS not updated.
6. The guests>maxGuests notice text says "on the booking page": fine; consider also the portal path (guests always 0 there).
Recommendation: finish (items 1-2, 4-5) and merge before other web work; size S.

## 2c. Status of functional-audit findings on main
- F06 (manual reschedule service id): FIXED for reschedule (contracts/public.ts:48-49 accepts 'manual' with rescheduleToken; getSlots.ts:33-37 uses the booking's offer). Rebook of a manual visit still broken on main -> branch (WEB-CLIENT-04).
- F07 (rebook drops guests): FIXED server-side (token/rebook.ts:40-49 keeps guests when service/add-ons unchanged); web main still displays (service+addOns)*people (WEB-CLIENT-05) and has no guard for guests > maxGuests (branch adds it).
- F08 (Arabic-Indic digit double entry): FIXED (YouStep.tsx:68-70 and ManagePage.tsx:150-151 use digitsOnly, lib/digits.ts).

## 3. Completeness improvements (ranked)
1. Ship the portal end to end (WEB-CLIENT-01): one publish call per client from iOS makes Cl-2/Cl-3, aftercare sharing and "details saved" rebooking real, and gives follow-up/win-back messages a rebook link.
2. Post-visit link (WEB-CLIENT-03): check-in and "book again" from the message the pro already sends.
3. Never trap on "message her" (WEB-CLIENT-02/06/10): every path that says "message {name}" has a button, and pages without a public WhatsApp get a server-side request fallback.
4. Bk-10 shows the personal link and live status; Bk-9 shows declined reschedule + Book again after a completed visit (WEB-CLIENT-08/09/11).
5. Month calendar in reschedule/rebook (WEB-CLIENT-12).

## 4. Open questions for the owner
- Portal in v1: build the iOS publish (recommended) or hide Cl-2/Cl-3?
- When the pro has no public WhatsApp: require one for "ask by message" policies and the D58 fallback, or add server-side cancel/verify requests?
- Should manage links stay valid for post-visit actions (check-in, book again) for the 7 days until purge, including mintManageLink?
- D60 says the booking-page questionnaire "waits for the owner": keep Cl-4 live (iOS publishes intake from the health form) or retire it?

## Not covered (second pass)
- Per-element tables for LanguageSheet, Sheet focus/escape, Legal views, PlaceCard map links, Calendar keyboard nav.
- RTL/Arabic visual layout and Arabic plural forms (code only partially read), hi/id copy review.
- ICS content (lib/ics.ts) and server icsHandler; Google Calendar URL contents (decision 9.5 in web.md).
- e2e-local real-server coverage of offer links and rebook; mock-vs-server parity beyond rebook/durations.
- Email templates for tr/id/hi/ar/de/fr wording and link targets beyond en/pt/es; bookingDeclined linkToPage path.
- Waitlist offer expiry/hold edge cases on the server; trusted-device revocation flow end to end.
