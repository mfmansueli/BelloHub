# Flow map: Client web

Area owner file for the pages the client uses (`web/src`): the booking flow on the professional's page, the personal
link (manage, reschedule, cancel, book again), the portal, the sealed pages (health form, check-in, data request),
the e-mails the server sends and the links in them, every error, expired and unavailable state, and how the client
contacts the professional. Mapped on 2026-11-25 by reading `flow-completeness` at `ee84e72` (after wave 1). Rulers,
legend and template: `README.md`. Findings of the earlier audit (`docs/review/flow-audit-2026-11-25/web-client.md`,
"WEB-CLIENT-nn" below) are re-checked against the current code: fixed ones are marked 🔧 with the commit, open ones keep
their audit id.

Paths are relative to `web/src/` unless they start with another top folder. "She" in this file is the professional;
the person using these pages is "the client".

## Entry points (taps)
| From | Path | Taps |
|---|---|---|
| Her booking link (Instagram bio, a message) | `/{slug}` → Bk-1 | 0 |
| Confirmation / approval / moved e-mail | `/m/{token}` → Bk-9 | 1 (the link) |
| Pending-request e-mail | `/m/{token}` → Bk-9 with "Waiting for approval" | 1 |
| Declined / cancelled-by-her e-mail | `/{slug}` → Bk-1 (`firebase/functions/src/lib/bookingEmails.ts:37-38`) | 1 |
| A message she sends from the app ("Message", quick replies) | `/m/{token}` while the visit holds time and has not ended, else `/{slug}` (`BelloHub/Models/Messages/ClientLinkPlan.swift:21-24`) | 1 |
| Reminder | WhatsApp automation only (`firebase/functions/src/jobs/sendReminders.ts:46-49`); off in v1, so only what she sends by hand | - |
| Waiting-list offer she sends | `/{slug}/time?offer=…` → Offer → Bk-5 | 1 |
| Portal `/p/{token}` | no app code ever publishes it (WEB-CLIENT-01) | ⛔ |
| Lost her link | Bk-1 "Already booked? Find my appointment" → Bk-11 (upcoming only) | 4 + e-mail code |

## How the client reaches the professional (cross-cutting, read first)
Every "message her" exit on these pages is a `wa.me` link built by `whatsAppUrl(profile.whatsappE164, …)`
(`lib/whatsapp.ts`), which returns `null` when the public page has no number, and each page then renders nothing.
No Swift code reads or writes `whatsappE164`: the app never publishes her WhatsApp number (T11 / BUSINESS-SETUP-03
still open), so today **every** one of these exits is missing:

| Page | What the client is told | What she gets without the number | Status |
|---|---|---|---|
| Bk-1 paused (`routes/booking/BookingHome.tsx:42-50`) | "Send a message and you will get an answer" | no bar at all, service rows disabled; only "Find my appointment" left | ⛔ |
| Bk-6 "I didn't get the code" (`VerifyStep.tsx:58,202-211`) | "Still nothing? Confirm with {name} on WhatsApp" | the WhatsApp block is gone: spam hint and "Change email" only | ⛔ (WEB-CLIENT-06) |
| Bk-10 paused for her (`ReviewStep.tsx:46-56`) | "Send a message and you will be back on the calendar quickly" | no button | ⛔ |
| Bk-10 unverified request (`ReviewStep.tsx:86-106`) | "Now message {name} on WhatsApp" | cannot be reached: Bk-6 never offers it | ⛔ |
| Bk-11 "Not the appointment you expected? … message {name}" (`FindPage.tsx:123,154`) | message button | none | 🟡 |
| Bk-9 Reschedule / Cancel rows when the policy says "message" (`routes/manage/ManagePage.tsx:213-216,268,274`) | "Message {name} to move it / to cancel" | an inert row with a chevron that does nothing | ⛔ (WEB-CLIENT-02) |
| Bk-9 "Questions for {name}?" (`ManagePage.tsx:429-441`) | message row | hidden | 🟡 |
| Cl-9 message mode (`ReschedulePage.tsx:134-147`) | "Rescheduling goes through {name}. Send {name} a message" | no bar, back arrow only | ⛔ |
| Cl-6 message mode (`CancelPage.tsx:91-100`) | "Please message {name}" | no bar, back arrow only | ⛔ |
| Cl-3 paused / offer gone (`RebookPage.tsx:152-156,207-211`) | "Message {name} and you will be booked in" | no button | ⛔ |
| Cl-4 / Cl-5 / Cl-7 seal failed (`cl4.err.key`) | "Please message {name}" | no button on any of them | ⛔ (WEB-CLIENT-10) |
| `err.notAllowed` anywhere | "Send a message to ask for help" | no button | 🟡 (WEB-CLIENT-15) |

This is the single largest gap of the area (WEB-01 below). Two ways out, both owner decisions: the app publishes her
WhatsApp number (Business setup, T11), and/or the server takes a "message request" from the page into her Alerts so
the pages never depend on a phone number.

---

### Bk-1 Her page  (`routes/booking/BookingHome.tsx`)
Reached from: her booking link; e-mails for declined and cancelled-by-her visits; "Back to {name}'s page" everywhere.
Purpose: see who she is and what she offers, and start a booking.
Next step shown: "Book appointment" bar (`:43`) - ✅ while accepting; when paused the bar becomes the WhatsApp button, which is absent (see the table above) ⛔.
Taps from her page / her link: 0 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Bar "Book appointment" (`:43`) | Bk-2 | yes | ✅ | |
| Service row (`:105-121`) | Bk-2 with that service preselected | yes | ✅ | Disabled while paused, with no explanation on the row |
| Bar "Message {name} on WhatsApp" when paused (`:47`) | `wa.me` | no | ⛔ | Never rendered today (no published number) |
| Credentials (`:86`, sheet `:150`) | sheet | yes | ✅ | |
| Cancellations and changes (rule list) | read only | yes | ✅ | |
| "Already booked? Find my appointment" (`:138`) | Bk-11 | yes | ✅ | |
| Notice / legal (`:144`, sheet `:165`) | sheet | yes | ✅ | |
States: loading - skeleton ✅ · not found - "We could not find this page" ✅ · load failed - Retry ✅ · paused - notice with the return date ✅ but no contact ⛔ · first visit needs approval - "New here? {name} confirms your first booking personally" (`:80`) ✅ · zero services while accepting - an empty list and an enabled bar that leads to an empty Bk-2 🟡 (audit P3 note, still open).
Friction: none on the main path.
Copy issues: `bk1.paused.back` / `bk1.paused.unsure` promise "Send a message" with no way to send one.

### Bk-2 Choose a service  (`routes/booking/ServiceStep.tsx`)
Reached from: Bk-1 bar or a service row.
Purpose: pick the service, add-ons and guests.
Next step shown: "Continue" bar (`:51`) - ✅ once a service is chosen.
Taps from her page: 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Service options | selection | yes | ✅ | |
| Add-ons ("Add to your visit") | selection | yes | ✅ | |
| Guests chips "Just me / +1 / +2" (`:126-137`) | count | yes | 🟡 | Hidden when she allows none; capped at +2 even when her `maxGuests` is higher (`:131`) |
| Summary (`:35`) | read only | yes | ✅ | Totals aligned with the server (🔧 e034e8d) |
| "Continue" (`:51`) | Bk-4 | yes | 🟡 | Disabled until a service is chosen; the "Choose a service first" notice (`:49-60,74`) can never show because a disabled `Button` swallows the tap (WEB-CLIENT-14) |
States: nothing to load (page data already there) ✅.
Copy issues: none.

### Bk-4 Pick a day and time  (`routes/booking/TimeStep.tsx`)
Reached from: Bk-2; "That time was just taken" (slotTaken) from any later step.
Purpose: a free time.
Next step shown: "Continue" bar (`:191`) - ✅ once a time is picked.
Taps from her page: 2
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Month calendar + day | times of that day | yes | ✅ | |
| Time chips, "Show all times" | selection | yes | ✅ | |
| "Continue" (`:191`) | Bk-5 | yes | 🟡 | Same dead "Choose a time first" notice (`:265`, WEB-CLIENT-14) |
| Slot taken banner (`:209`) | next free times | yes | ✅ | |
| Time zone note (`:187,259`) | read only | yes | ✅ | |
| "Not seeing a time that works?" → waitlist (`:271`) | Waitlist sheet | yes | ✅ | Always shown, even when the day has plenty of times |
States: loading skeleton ✅ · no times this month - "Try the next one" ✅ · bookings closed after a date - `bk4.noTimesEnd` ✅ · error - notice + Retry ✅.
Copy issues: none.

### Offer link  (`routes/booking/OfferStep.tsx`, `/{slug}/time?offer=…`)
Reached from: the waiting-list offer she sends.
Purpose: take the time she kept, without choosing again.
Next step shown: goes straight to Bk-5 with the service, add-ons, guests and time filled (`:36`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Offer ended → "See free times" (`:49-51`) | Bk-2 (service choice), not Bk-4 | yes | 🟡 | The label says "times" and lands on services |
| Error → Retry (`:55`) | reload | yes | ✅ | |
States: loading ✅ · gone ✅ · error ✅.

### Waitlist sheet  (`routes/booking/WaitlistSheet.tsx`)
Name, WhatsApp number, from / to days → "Join" (`:95`) → "You are on the waitlist. {name} will message you if a time opens up." ✅. Cancel closes ✅. No code is asked (books nothing) ✅. 💡 It asks no e-mail while v1 sends e-mail only; she reaches the client by hand from her own phone, which is fine, but the client gets no written trace that she joined.

### Bk-5 Your details  (`routes/booking/YouStep.tsx`)
Reached from: Bk-4, Offer.
Purpose: say who is coming.
Next step shown: "Send verification code" (`:102`) - ✅
Taps from her page: 3
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Name, WhatsApp number + confirm, e-mail + confirm (`:120-142`) | validation | yes | ✅ | Double entry kept on purpose |
| Guest total line (`:153`) | read only | yes | ✅ | 🔧 e034e8d |
| Notice (`:176-180`) | sheet | yes | ✅ | |
| "Send verification code" (`:102`) | Bk-6; a trusted device skips straight to Bk-7 / the result | yes | ✅ | |
States: field errors inline ✅ · rate limited / network via the error notice ✅.
Copy issues: none.

### Bk-6 Enter your code  (`routes/booking/VerifyStep.tsx`, `useVerification.ts`)
Reached from: Bk-5; a trusted device the server no longer accepts (`routes/booking/submit.ts:104-110`).
Purpose: prove the e-mail.
Next step shown: "Verify" (`:129`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Code + "Verify" (`:129`) | Bk-7 (first visit) or the result | yes | ✅ | |
| "Change email" (`:140-160`) | inline edit, "Send the code to this email" | yes | ✅ | |
| "Send a new code" / countdown | resend | yes | ✅ | |
| "I didn't get the code" (`:182`) → sheet (`:193`) | spam hint, Change email, WhatsApp fallback (`:203-211`) | partly | ⛔ | Without a published number the fallback never shows: a client whose code does not arrive cannot book at all (WEB-CLIENT-06) |
States: invalid / expired / too many tries ✅ · sending ✅.

### Bk-7 First visit  (`routes/booking/FirstVisitStep.tsx`)
Optional preferences note with the "no health details here" warning, "Confirm appointment" (`:58`) and "Skip for now" (`:61`). Both send the booking (`submit.ts:68-76`) ✅. Rules acceptance line ✅.

### Bk-8 You're booked  (`routes/booking/ConfirmedStep.tsx`)
Reached from: a confirmed result.
Purpose: know it is booked and keep the way back in.
Next step shown: "View appointment" (`:130`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "View appointment" (`:130`) | Bk-9 | yes | ✅ | |
| "Add to calendar" (`:133`) | CalendarSheet (.ics, Google) | yes | ✅ | |
| "Complete your health form" (`:140`) | Cl-4 | yes | ✅ | Only here and on Bk-9: no e-mail mentions the form |
| Personal link + "Copy link" | clipboard, manual fallback | yes | ✅ | |
| "Back to {name}'s page" (`:166`) | Bk-1, draft reset | yes | ✅ | |
States: subtitle is honest about delivery (`:74`: WhatsApp automation / "We emailed you the link" / "Save your link below") ✅ · refresh or back-and-forward → silently sent to Bk-1 (`:64-70`, WEB-CLIENT-13) 🟡: the confirmation e-mail still has the link, but a client without e-mail loses it.

### Bk-10 She will confirm / paused for you  (`routes/booking/ReviewStep.tsx`)
Reached from: a pendingApproval or a client-scope paused result; an unverified request.
Purpose: know what happens next.
Next step shown: pending - none beyond "Back to {name}'s page" (`:169`) 🟡; paused - WhatsApp button, absent ⛔.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Pending "Request sent" (`:148-169`) | Back to her page | partly | 🟡 | No personal link and no status on screen; `bk10.sentText` says the answer and the link come "on WhatsApp" while v1 sends e-mail (the pending e-mail does carry `/m/{token}`). WEB-CLIENT-08 open |
| Paused "Message {name}" (`:52`) | `wa.me` | no | ⛔ | Absent |
| "Why am I seeing this?" (`:63-68`) | inline text | yes | ✅ | |
| Unverified "Send the message on WhatsApp" (`:102`) + reference, expiry (`:116-131`) | `wa.me` | no | ⛔ | Unreachable today |
States: refresh → Bk-1 (`:34-38`, WEB-CLIENT-13) 🟡.

### Bk-11 Find my appointment  (`routes/booking/FindPage.tsx`)
Reached from: Bk-1 link.
Purpose: get back in without the link.
Next step shown: "Send code" (`:62`) → "Find my appointment" (`:112`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| E-mail → code → list (`:57-135`) | each row "Confirm, reschedule or cancel" → Bk-9 with a fresh token | yes | ✅ | Upcoming only: a finished visit (check-in, book again) cannot be found |
| "Nothing found" | text | partly | 🟡 | No "book a new one" button next to it |
| "Message {name}" (`:154-155`) | `wa.me` | no | 🟡 | Absent |
| "Back to {name}'s page" (`:167`) | Bk-1 | yes | ✅ | |
States: code errors ✅ · no status chip on a pending item (audit P3 note, open) 🟡.
Copy issues: es-419 still asks for the phone number on an e-mail field (`i18n/overrides/es-419.json`: `bk11.sub`, `bk11.none`, `bk11.notExpected`), WEB-CLIENT-07 open.

### Bk-9 Your appointment  (`routes/manage/ManagePage.tsx`, `/m/{token}`)
Reached from: every e-mail with a personal link, Bk-8, Bk-11, the link she sends from the app.
Purpose: change or cancel, confirm she is coming, say she is late; after the visit, check in or book again.
Next step shown: "Change or cancel" with Reschedule and Cancel right under the booking (`:257-281`) - ✅ while active; after the visit only "How did it go?" (`:407-415`) 🟡; after a no-show nothing ⛔.
Taps from her link: 0
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Reschedule row (`:263-271`) | Cl-9 (direct / request) or `wa.me` (message) | partly | ⛔ | Message mode without a number is an inert `<span>` with a chevron (`:213-216`). WEB-CLIENT-02 open |
| Cancel row (`:273-275`) | Cl-6 (free / late) or `wa.me` | partly | ⛔ | Same inert row |
| Policy note (`:277-279`) | read only | yes | ✅ | |
| "Will you be there?" (`:291-357`) | Yes → "Thank you" / "I cannot make it" → "Please reschedule or cancel above" | yes | 🟡 | Four optional fields (e-mail + confirm, phone + confirm) sit above "Yes, I will be there" even when the booking already has both. Show them only when the booking lacks that contact; the double entry itself stays |
| "Running late on the day?" chips (`:369-387`) | `reportLate`, held / over-grace text | yes | ✅ | Chips not disabled while sending (audit P3 note, open) |
| Cancelled / declined card → "Book another time" (`:391-399`) | Cl-3 | yes | ✅ | 🔧 1fb17d9: the offer is re-checked against what she publishes now |
| "Add to calendar" (`:401-405`) | CalendarSheet | yes | ✅ | |
| "How did it go?" after the visit (`:407-415`) | Cl-5 | yes | ✅ | Only while the original token lives (visit end + 7 days, `firebase/functions/src/lib/bookingAccess.ts:22-33`) |
| Health form card (`:417-425`) | Cl-4 | yes | ✅ | Only while active |
| Rules (`:427`) | read only | yes | ✅ | |
| "Questions for {name}?" | `wa.me` | yes | ✅ | The app publishes "WhatsApp for clients" (WEB-01, 🔧 1a7e0100); hidden only when she gave no number |
| "Your information" (`:443-447`) | Cl-7 | yes | ✅ | |
| "Forget this device" (`:464-493`) | local + server forget | yes | ✅ | |
States: confirmed / waiting / change requested / completed / cancelled / declined / missed chips (`:51-68`) ✅ · a completed or missed visit hides Reschedule and Cancel (🔧 51dd3d9, `active` at `:102`) ✅ · completed or missed: "Book again" (WEB-06, 🔧 9d72f9f8) ✅ · a declined reschedule request: Bk-9 says so (`bk9.declinedMove`) and the client gets the `rescheduleDeclined` e-mail (WEB-07, 🔧 daa7f55) ✅ · errors after a stale view (`notAllowed`) reload the booking (WEB-18, 🔧 c18d934f) ✅ · expired / unknown token → Expired page.
Friction: the attend card is the heaviest block on the page for a one-tap answer.
Copy issues: none left. `bk9.attend.confirmPhone` reads "Confirm WhatsApp number" like Bk-5 (WEB-20, 🔧 d663bde4); `bk10.sentText` says the answer comes by e-mail (WEB-08, 🔧 daa7f55).

### Cl-9 Reschedule  (`routes/manage/ReschedulePage.tsx`, `/m/{token}/reschedule`)
Reached from: Bk-9 Reschedule row; Cl-6 "Reschedule instead".
Purpose: a new time, at once (inside the free window) or by request.
Next step shown: "Move to {when}" / "Ask for {when}" bar (`:154-156`) - ✅
Taps from her link: 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Day strip + time chips (`:190-198`) | selection | yes | 🟡 | First 10 days with free time out of 28 (`:26-27,81`): a client who wants a date two weeks out may not see it. WEB-CLIENT-12 open |
| Note for her (request mode, `:201`) | sent with the request | yes | ✅ | |
| Confirm (`:154`) | done screen "Your appointment moved" / "Request sent" + "Back to my appointment" (`:106-128`) | yes | ✅ | slotTaken reloads the times (`:96-99`) ✅ |
| Message mode (`:134-147`) | `wa.me` bar | no | ⛔ | No bar without a number |
| Not editable (cancelled, completed…) | back to Bk-9 (`:43-45`) | yes | ✅ | |
States: loading skeleton ✅ · no times - "Try again later, or message {name}" (`:187`) 🟡 no button · error + Retry ✅.
Copy issues: `cl9.doneAskedText` "{name} will answer on WhatsApp" (v1 answers by e-mail only when she accepts, and a "no" is never sent).

### Cl-6 Cancel  (`routes/manage/CancelPage.tsx`, `/m/{token}/cancel`)
Reached from: Bk-9 Cancel row.
Purpose: cancel, knowing the cost.
Next step shown: "Cancel appointment" / "Cancel anyway" (`:117-119`), with "Reschedule instead" / "Ask to reschedule instead" first (`:104-111`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Reason chips (`:145-155`) | optional key | yes | ✅ | |
| Reschedule instead (`:104-111`) | Cl-9 | yes | ✅ | |
| "Message {name} to reschedule" (`:112-116`) | `wa.me` | no | 🟡 | Absent |
| Confirm (`:117`) | done "Your appointment was cancelled" + "Book another time" → Cl-3 (`:67-85`) | yes | ✅ | |
| Message mode (`:91-100`) | `wa.me` bar | no | ⛔ | Title "Please message {name}." and nothing to tap |
States: warning only when her policy states the consequence (D47, `:37-39`) ✅ · error notice ✅.
Copy issues: `cl6.doneText.counts` is appended whenever the server marks the cancellation late (`:76`), even when the policy carries no count (D47 says the page words only stated consequences); check with the copywriter.

### Cl-3 Book again  (`routes/portal/RebookPage.tsx`, `/m/{token}/rebook`, `/p/{token}/rebook`)
Reached from: Bk-9 cancelled / declined card, Cl-6 done, the portal.
Purpose: the same service again, details already saved, only a time to choose.
Next step shown: "Rebook {when}" bar (`:229-233`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Offer no longer bookable (`:140-160`) | "Book appointment" → Bk-1; "Message" | yes | ✅ | 🔧 1fb17d9 (WEB-CLIENT-04 fixed); guests kept (🔧 e034e8d, WEB-CLIENT-05 fixed) |
| Day strip with "Best" + times (`:260-270`) | selection | yes | 🟡 | First 12 days with free time out of 35 (`:39-40,135`), WEB-CLIENT-12 |
| Confirmed (`:182-201`) | "View appointment" → Bk-9 of the new booking | yes | ✅ | |
| Pending (`:202-222`) | "Back" | yes | 🟡 | Same "on WhatsApp" promise as Bk-10 |
| Paused (`:202-222`) | `wa.me` bar | no | ⛔ | No bar without a number |
States: loading / no times / error + Retry ✅ · a portal without a rebook offer opened by URL → "This link has expired" (`:48`) 🟡 (the portal hides the button, so only a typed URL).

### Cl-2 Portal  (`routes/portal/PortalPage.tsx`, `/p/{token}`)
Reached from: nowhere: `publishPortal` has no caller in the app (WEB-CLIENT-01 open). Mapped for completeness.
Purpose: next session, past visits, shared aftercare and products.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Tabs Appointments / My journey / Aftercare (`:75-99`) | panels | yes | ✅ | |
| "Book again" bar and hero (`:52-56,118-122`) | Cl-3 | yes | ✅ | Only with a rebook offer |
| Upcoming and past rows (`:126-155`) | nothing | partly | 🟡 | An upcoming row does not open its Bk-9 |
States: empty journey / aftercare lines ✅ · lapsed portal → Expired page.
Friction: no "message her", no data or form link (by design per the header comment, `:1-3`).

### Cl-4 Health form  (`routes/form/IntakePage.tsx`, `/m/{token}/form`)
Reached from: Bk-8 and Bk-9 cards only. No e-mail mentions it, and the app has no per-client "send the health form" link (owner decision below).
Purpose: answer her questions, sealed in the browser.
Next step shown: "Submit to {name}" (`:146`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Questions (`:152-164`), under-18 switch + name (`:166-182`) | state | yes | ✅ | First missing answer gets the focus (`:110-114`) ✅ |
| Submit | sealed → "Thank you" + "Back to my appointment" (`:79-91`) | yes | ✅ | |
| Already sent in 12 months (`:93-107`) | "Back" / "Send it again" | yes | ✅ | |
| Closed (`:71-77`) | "Back to my appointment" | yes | ✅ | |
States: sealing ✅ · send failed - "Your answers are still here: try again" ✅ · **key rotated**: the envelope and the cached page are dropped but the retry seals to `context.inboxKey` again, which came from the same loaded form context (`:122,131-136`), so it fails the same way until a reload, and `cl4.err.key` "Please message {name}" has no button (WEB-CLIENT-10 open) ⛔ · leaving the page loses the answers (deliberate: nothing is stored) ✅.

### Cl-5 Check-in after the visit  (`routes/checkin/CheckInPage.tsx`, `/m/{token}/checkin`)
Reached from: Bk-9 "How did it go?" only, while the original token lives. The check-in quick reply she sends after the visit carries her booking page instead, because the app (`ClientLinkPlan.swift:23`) and the server (`firebase/functions/src/owner/mintManageLink.ts:36-38`) refuse ended visits and never add `/checkin` (WEB-CLIENT-03 open) ⛔.
Purpose: one tap on how the skin feels, optional note and photo, sealed.
Next step shown: "Send to {name}" (`:138`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Feeling options (`:145-157`) | state | yes | ✅ | "Tap how your skin feels first" when missing ✅ |
| Irritated / reaction → safety notice (`:159-163`) | read only | yes | ✅ | Signals, does not judge |
| Note, Add / Remove photo (`:165-200`) | re-encoded JPEG, EXIF dropped | yes | ✅ | |
| Send | "Thank you" + reply + "Back to my appointments" (`:67-80`) | yes | 🟡 | `cl5.reply.care` promises "{name} … will get in touch with you today", but in the app the check-in lands on a card with no client name and only "Handled" (clients.md CLI-01) |
States: closed ✅ · seal / key failure - same stuck retry as Cl-4 ⛔ · photo error ✅.

### Cl-7 Your information  (`routes/data/MyDataPage.tsx`, `/m/{token}/data`)
Reached from: Bk-9 "Your information".
Purpose: know what she keeps; ask for a copy or deletion.
Next step shown: "Ask {name} for a copy of my data" / "Ask {name} to delete my data" (`:82-90`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "What {name} keeps" rows (`:62-72`) | read only | yes | ✅ | |
| Copy / delete → sheet (name, phone booked with, note) (`:129-197`) | sealed request → button turns into "Request sent…" | yes | 🟡 | "Sent" lives in memory: a reload shows both buttons again (audit P3 note, open) |
| "How requests work" (`:92-97`) | legal text | yes | ✅ | |
| "Back to my appointment" (`:105`) | Bk-9 | yes | ✅ | |
States: key failure stuck retry ⛔ (WEB-CLIENT-10) · network error ✅.
Friction: in the app the request lands on a card with no button to that client's Export or Delete (clients.md CLI-10), and the export leaves out health forms and patch tests (CLI-06).

### Whole-page states  (`app/TokenLayout.tsx`, `components/Feedback.tsx`, `app/App.tsx`)
| State | What the client sees | Way out | Status |
|---|---|---|---|
| Unknown or expired link (`TokenLayout.tsx:39-40,62-65`) | "This link has expired. Links work until the visit is over, and a few days after. Ask the person who sent it for a new one." | none: no button, not even to her page | ⛔ After the visit she cannot mint a new link (`mintManageLink.ts:36-38`) and Bk-11 finds upcoming visits only, so the advice leads nowhere. The audit's idea stands: the server can return the public slug (not personal) so the page offers "Book with {name}" |
| Load failed (`TokenLayout.tsx:42`) | "This page did not load" + "Try again" | Retry | ✅ |
| Crash (error boundary) | "Something went wrong. Reload it and try again. Nothing you typed has been sent." | reload | ✅ |
| Page not found (`/{slug}` unknown) | "We could not find this page" | none | 🟡 acceptable |
| Offline / timeout / rate limited | `err.network`, `err.timeout`, `err.rateLimited` inline | retry by hand | ✅ |

### E-mails the server sends and their links  (`firebase/functions/src/messaging/emailTemplates.ts`, `lib/bookingEmails.ts`)
| E-mail | Sent when | Link | Status | Note |
|---|---|---|---|---|
| Verification code | Bk-5 / Bk-11 | none | ✅ | |
| Booking confirmed | instant booking with a proven e-mail (`lib/bookingCreate.ts:305-312`); an approved unverified request | `/m/{token}` | ✅ | |
| Request received | pending approval | `/m/{token}` | ✅ | Bk-10 shows that link too (6d77038) |
| Approved | she approves | `/m/{token}` | ✅ | |
| Declined | she declines | `/{slug}` | ✅ | |
| Cancelled by her | she cancels (`owner/cancelBookingByOwner.ts:45-50`) | `/{slug}` | 🟡 | Could carry `/m/{token}/rebook` so the client keeps her details |
| Moved | she moves it, or accepts a requested change | `/m/{token}` | ✅ | |
| Reschedule request declined | - | - | ⛔ | Nothing is sent (`owner/respondRescheduleRequest.ts:80-87`), WEB-CLIENT-11 |
| Reminder | - | - | ❓ | WhatsApp automation only; no e-mail reminder exists while v1 is e-mail only |
| After the visit (check-in, aftercare, book again) | - | - | ⛔ | No template; tied to WEB-CLIENT-03 |
| Client cancelled / rescheduled herself | - | - | 🟡 | No confirmation e-mail to the client; the done screen is the only trace |
All e-mails are best-effort (a booking never fails on e-mail, D31) and capped per professional per day; Bk-8 words what really happened (`ConfirmedStep.tsx:74`) ✅.

---

## Backlog items
Wave 1 already fixed, not repeated below: rebook re-checks the current offer instead of failing (WEB-CLIENT-04, 🔧 1fb17d9); guest totals match the server and rebook keeps guests (WEB-CLIENT-05, 🔧 e034e8d); completed and missed visits no longer offer Reschedule and Cancel (🔧 51dd3d9); online approvals no longer count against the free client allowance (server, 🔧 75f9673).

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| WEB-01 | Client web | No path to the professional anywhere: every "message {name}" exit needs `whatsappE164`, which the app never publishes (no Swift code reads or writes it). Paused page, code that never arrives, unverified request, message-mode reschedule / cancel, seal failures, "Questions for {name}?" all end with nothing to tap (table at the top). Decide: publish her WhatsApp from Business setup (T11 / BUSINESS-SETUP-03) and/or a server-side "message request" into her Alerts so no page depends on a phone number | P0 | 🔧 5f9e935 (web: every "message {name}" exit opens her WhatsApp or says calmly she has no number) + 1a7e0100 (app: Booking page publishes "WhatsApp for clients" as `whatsappE164`, `Models/Booking/Publishing/PublishPayloads.swift`, D62-1) | client-web.md |
| WEB-02 | Client web | Bk-9 Reschedule / Cancel in message mode render an inert row with a chevron when there is no number (`routes/manage/ManagePage.tsx:213-216`); Cl-9 and Cl-6 message mode have no bar. Every row must lead somewhere (WEB-CLIENT-02) | P1 | 🔧 5f9e935 | client-web.md |
| WEB-03 | Client web | The check-in she sends after the visit opens her booking page, not Cl-5: app (`ClientLinkPlan.swift:23`) and server (`mintManageLink.ts:36-38`) refuse ended visits and never add `/checkin`, although the token is valid until visit end + 7 days. Same for aftercare / "come back" replies (WEB-CLIENT-03) | P1 | 🔧 6a000bc | client-web.md |
| WEB-04 | Client web | A code that never arrives with no public number: the client cannot book at all (`VerifyStep.tsx:202-211`, WEB-CLIENT-06; root cause WEB-01) | P1 | 🔧 5f9e935 (calm no-number line; root cause with flow-settings) | client-web.md |
| WEB-05 | Client web | Expired / unknown link page has no way out, and its text ("Ask the person who sent it for a new one") cannot be followed after the visit (`app/TokenLayout.tsx:62-65`; `mintManageLink.ts:36-38`; Bk-11 upcoming only). Offer "Book with {name}" via a non-personal slug | P2 | 🔧 6f3b3063 | client-web.md |
| WEB-06 | Client web | Completed or missed visit on Bk-9 has no "Book again" (`ManagePage.tsx:103` covers cancelled and declined only); a missed visit shows no action at all (WEB-CLIENT-09) | P2 | 🔧 9d72f9f8 | client-web.md |
| WEB-07 | Client web | Declined reschedule request is invisible: no e-mail (`owner/respondRescheduleRequest.ts:80-87`), the notice just vanishes (`ManagePage.tsx:42-44`), and `cl9.doneAskedText` promised an answer on WhatsApp (WEB-CLIENT-11) | P2 | 🔧 daa7f55 | client-web.md |
| WEB-08 | Client web | Bk-10 pending shows no personal link or status, and `bk10.sentText` / `cl3.sentText` say the answer and the link come on WhatsApp while v1 sends e-mail (WEB-CLIENT-08) | P2 | 🔧 daa7f55, 6d77038 (Bk-10 shows the request's personal link and "View your request") | client-web.md |
| WEB-09 | Client web | Sealed pages after a key rotation: the retry seals to the same `context.inboxKey` (`routes/form/IntakePage.tsx:122,131-136`, same in `CheckInPage.tsx:113,122-127` and `MyDataPage.tsx:155-170`), so it fails until a reload; "Please message {name}" has no button (WEB-CLIENT-10) | P2 | 🔧 a5d844ca | client-web.md |
| WEB-10 | Client web | Reschedule and rebook pickers show only the first 10 / 12 days with free time inside 28 / 35 days (`ReschedulePage.tsx:26-27,81`, `RebookPage.tsx:39-40,135`); reuse the Bk-4 month calendar (WEB-CLIENT-12) | P2 | 🔧 b35d1831 | client-web.md |
| WEB-11 | Client web | es-419 overrides still ask for the phone number on the e-mail "Find my appointment" (`i18n/overrides/es-419.json`: `bk11.sub`, `bk11.none`, `bk11.notExpected`) (WEB-CLIENT-07) | P2 | 🔧 d5a672f8 + 3ebbf9ca | client-web.md |
| WEB-12 | Client web | "Will you be there?" puts four optional contact fields above the one-tap answer even when the booking already has e-mail and phone (`ManagePage.tsx:291-357`); show them only when a contact is missing, keeping the double entry | P2 | 🔧 1537a48d | client-web.md |
| WEB-13 | Client web | No reminder reaches the client in v1 unless she sends it by hand: reminders are WhatsApp automation only (`jobs/sendReminders.ts:46-49`) and there is no reminder e-mail. Decide whether an e-mail reminder ships in v1 | P2 | 🔧 c3f8385 | client-web.md |
| WEB-14 | Client web | Portal is unreachable: `publishPortal` has no caller in the app (WEB-CLIENT-01). Decide portal in v1 (publish from the record) or hide it; its rows do not open Bk-9 | P2 | ✅ closed (w4-web check): hidden by D62-5; no path leads to it (the app never calls publishPortal, no e-mail, page or link builds /p/{token}); server and pages stay dormant for a later version | client-web.md |
| WEB-15 | Client web | Health form reachable only from Bk-8 / Bk-9 cards: no e-mail mentions it and the app cannot send a "fill in your form" link for one client. Decide a per-client form link | P2 | 🔧 439aea8 (server + `ClientLinkService.formLink`) + 6346e625 (app: Send health form from the client record and the appointment, D62-6; with no link from a booking-page visit the sheet says so) | client-web.md |
| WEB-16 | Client web | Refresh or back-and-forward on Bk-8 / Bk-10 silently returns to Bk-1; the result lives in memory (`ConfirmedStep.tsx:64-70`, `ReviewStep.tsx:34-38`) (WEB-CLIENT-13) | P3 | 🔧 ede5c96c | client-web.md |
| WEB-17 | Client web | Disabled "Continue" never explains: the "Choose a service / time first" notices cannot show because a disabled `Button` swallows the tap (`ServiceStep.tsx:49-60`, `TimeStep.tsx:191,265`) (WEB-CLIENT-14) | P3 | 🔧 4eb12ef2 | client-web.md |
| WEB-18 | Client web | `notAllowed` after a stale view ("This is not available any more. Send a message") neither reloads the booking nor offers a button (WEB-CLIENT-15) | P3 | 🔧 c18d934f | client-web.md |
| WEB-19 | Client web | Small endings: Cl-7 "Request sent" forgotten on reload (`MyDataPage.tsx:41`); running-late chips not disabled while sending (`ManagePage.tsx:379-385`); Bk-11 list has no "waiting" chip and "Nothing found" has no "Book" button; Bk-1 with zero services shows an empty list; Offer "See free times" lands on services (`OfferStep.tsx:49`); guest chips capped at +2 (`ServiceStep.tsx:131`); "Cancelled by her" e-mail could link to `/m/{token}/rebook` | P3 | 🔧 dba8b44a (+ copy d5c76d3b); decided: guest chips stay at +2 (maxGuests is 0-2 by contract); the "Cancelled by her" e-mail keeps her booking page (her cancel cannot recover the client's token) | client-web.md |
| WEB-20 | Client web | Copy for the copywriter: WhatsApp promises in v1 (`bk10.sentText`, `cl3.sentText`, `cl9.doneAskedText`); "send a message" with no button (`bk1.paused.*`, `bk10.blocked.text`, `cl3.pausedGate`, `cl4.err.key`, `err.notAllowed`, `cl9.noTimes`); `state.expired.textNoName` ("the person who sent it", and a new link cannot be made after the visit); `cl5.back` "appointments" vs `cl4.back` "appointment"; `bk4.offer.otherTimes` lands on services; `cl5.reply.care` promises contact "today" on her behalf; `bk9.attend.confirmPhone` vs `bk5.confirmPhone`; `cl6.doneText.counts` vs D47 | P3 | 🔧 d5c76d3b (+ 6f3b3063, d1463521, 13d980f6) + d663bde4 (`bk9.attend.confirmPhone` reads "Confirm WhatsApp number", as `bk5.confirmPhone`) | client-web.md |

## Not covered
- The 13 other web localizations beyond the es-419 overrides (only English and the es-419 override file were read); e-mail texts were read in English only.
- Right-to-left layout (ar), keyboard and screen-reader order, contrast on the real pages: not measured.
- Calendar file (.ics) contents and the Google Calendar link format.
- App Check, rate limits and abuse paths (security kept light by brief).
- The mock API used by e2e tests, and the web test suite.
- What the professional's app does with a waitlist entry and how she sends the offer link (Agenda area).
