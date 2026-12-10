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
| Portal `/p/{token}` | hidden in v1 by D62-5: no app code, e-mail or page builds the link; the pages stay dormant (WEB-14) | ✅ |
| Lost her link | Bk-1 "Already booked? Find my appointment" → Bk-11 (upcoming only) | 4 + e-mail code |

## How the client reaches the professional (cross-cutting, read first)
Every "message her" exit on these pages is a `wa.me` link built by `whatsAppUrl(profile.whatsappE164, …)`
(`lib/whatsapp.ts`), which returns `null` when the public page has no number. The app publishes her "WhatsApp for
clients" number with the page (WEB-01, 🔧 1a7e0100), and a page with no number says so calmly ("This page has no number
to message {name}", `components/MessagePro.tsx`, 🔧 5f9e935) instead of showing nothing:

| Page | What the client is told | What she gets without the number | Status |
|---|---|---|---|
| Bk-1 paused (`routes/booking/BookingHome.tsx`) | "Send a message and you will get an answer" | the WhatsApp bar with her number, else the calm no-number line | 🔧 5f9e935 |
| Bk-6 "I didn't get the code" (`VerifyStep.tsx`) | "Still nothing? Confirm with {name} on WhatsApp" | the WhatsApp block with her number, else the calm no-number line (WEB-04) | 🔧 5f9e935 |
| Bk-10 paused for her (`ReviewStep.tsx`) | "Send a message and you will be back on the calendar quickly" | the WhatsApp bar with her number, else the calm no-number line | 🔧 5f9e935 |
| Bk-10 unverified request (`ReviewStep.tsx`) | "Now message {name} on WhatsApp" | reached from Bk-6 once her number is published; the calm no-number line if it is gone | 🔧 1a7e0100 |
| Bk-11 "Not the appointment you expected? … message {name}" (`FindPage.tsx`) | message button | the WhatsApp button with her number; no button without one | 🔧 1a7e0100 |
| Bk-9 Reschedule / Cancel rows when the policy says "message" (`routes/manage/ManagePage.tsx`) | "Message {name} to move it / to cancel" | a WhatsApp row with her number, else a row saying she has no number here, with no chevron (WEB-02) | 🔧 5f9e935 |
| Bk-9 "Questions for {name}?" (`ManagePage.tsx`) | message row | the WhatsApp row with her number; hidden without one | 🔧 1a7e0100 |
| Cl-9 message mode (`ReschedulePage.tsx`) | "Rescheduling goes through {name}. Send {name} a message" | the WhatsApp bar with her number, else the calm no-number line | 🔧 5f9e935 |
| Cl-6 message mode (`CancelPage.tsx`) | "Please message {name}" | the WhatsApp bar with her number, else the calm no-number line | 🔧 5f9e935 |
| Cl-3 paused / offer gone (`RebookPage.tsx`) | "Message {name} and you will be booked in" | the WhatsApp button with her number, else the calm no-number line; an ended offer also has "Book appointment" | 🔧 5f9e935 |
| Cl-4 / Cl-5 / Cl-7 seal failed (`cl4.err.key`) | "Please message {name}" | the page first seals again to her current key (WEB-09); only then the WhatsApp button, or the calm no-number line | 🔧 a5d844ca |
| `err.notAllowed` anywhere | "Send a message to ask for help" | on Bk-9, Cl-6 and Cl-9 the booking reloads and says it changed (WEB-18) | 🔧 c18d934f |

This was the largest gap of the area (WEB-01 below, 🔧 5f9e935 + 1a7e0100): she publishes the number from Booking
page (D62-1), and every exit handles a missing one. The server-side "message request" into her Alerts was not built.

---

### Bk-1 Her page  (`routes/booking/BookingHome.tsx`)
Reached from: her booking link; e-mails for declined and cancelled-by-her visits; "Back to {name}'s page" everywhere.
Purpose: see who she is and what she offers, and start a booking.
Next step shown: "Book appointment" bar - ✅ while accepting; when paused the bar becomes the WhatsApp button, or the calm no-number line shows (🔧 5f9e935) ✅.
Taps from her page / her link: 0 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Bar "Book appointment" (`:43`) | Bk-2 | yes | ✅ | |
| Her circle (hero) | read only | yes | 🔧 WEB-1 | Her own avatar photo when she publishes it from the app (D109, switch in Booking page settings, on by default); else her initials |
| Name lines (hero `h1` + `hero-subtitle`) | read only | yes | 🔧 WEB-2 | D119: her business name is the title and her name the line under it; without a business name her name alone; tab title in the same order (`app/booking/identity.ts`); long words stay whole down to 72 % (`useFitTitle`); e2e `identity.spec.ts` |
| Service row (`:105-121`) | Bk-2 with that service preselected | yes | ✅ | Disabled while paused, with no explanation on the row |
| Bar "Message {name} on WhatsApp" when paused | `wa.me` | yes | 🔧 5f9e935 | Shown with her published number (1a7e0100); without one, the calm no-number line (WEB-01) |
| Credentials (`:86`, sheet `:150`) | sheet | yes | ✅ | |
| Cancellations and changes (rule list) | read only | yes | ✅ | |
| "Already booked? Find my appointment" (`:138`) | Bk-11 | yes | ✅ | |
| Notice / legal (`:144`, sheet `:165`) | sheet | yes | ✅ | |
States: loading - skeleton ✅ · not found - "We could not find this page" ✅ · load failed - Retry ✅ · paused - notice with the return date and the WhatsApp bar or the calm no-number line (🔧 5f9e935) ✅ · first visit needs approval - "New here? {name} confirms your first booking personally" (a level 1 line, hidden while a pause shows, D125) ✅ · one notice under her name (paused, then paused for this client, then approval; D125) ✅ · zero services - "{name} has no services to book online yet" and no Book bar (WEB-19, 🔧 dba8b44a) ✅.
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
| Guests segmented "Just me / +1 / +2" | count | yes | 🔧 WEB-1 | Segmented since D109 (wraps in long languages at 320 px); hidden when she allows none; +2 is the most the contract allows (`maxGuests` 0-2), kept by decision in WEB-19 |
| "Search services" (from 8 services) | filters the list | yes | 🔧 WEB-1 | Accent- and case-insensitive; "No service matches" line when empty (D109) |
| Summary (`:35`) | read only | yes | ✅ | Totals aligned with the server (🔧 e034e8d) |
| Home visit address (`HomeAddressFields.tsx`, D236) | fields for her country, checked on Continue (the first wrong one gets focus) | yes | 🔧 P7 | Only when the visit is at the client's home; "May be outside {name}'s area" never blocks; "Remember on this device" off by default; "Sealed: only {name} can read it" |
| "Continue" | Bk-4 | yes | 🔧 4eb12ef2 | Dimmed until a service is chosen; a tap on it shows "Choose a service first" (WEB-17) |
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
| "Continue" | Bk-5 | yes | 🔧 4eb12ef2 | Dimmed until a time is picked; a tap on it shows "Choose a time first" (WEB-17) |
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
| Offer ended → "Choose another time" | Bk-2 (service choice) | yes | 🔧 d5c76d3b | The label now says what it opens (WEB-20) |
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
| "Send verification code" | Bk-6 once the code is out (or with its error); a trusted device skips straight to Bk-7 / the result | yes | 🔧 WEB-2 | D120: busy from the tap (spinner, `aria-busy`, "Loading…" status after 1 s) while `sendEmailCode` runs here; Bk-6 opens with the answer and sends no second e-mail; e2e `busy.spec.ts` |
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
| "Send a new code" / countdown | resend | yes | 🔧 WEB-2 | Busy while a code is on its way, one request at a time (it was live during the first send, so a tap sent a second e-mail); Enter on the code cannot verify twice (D120) |
| "I didn't get the code" → sheet | spam hint, Change email, and "Confirm with {name} on WhatsApp" with her number, else the calm no-number line | yes | 🔧 5f9e935 | Her number comes from Booking page (1a7e0100); without one the client is told to reach her as usual (WEB-04) |
States: invalid / expired / too many tries ✅ · sending ✅.

### Bk-7 First visit  (`routes/booking/FirstVisitStep.tsx`)
Optional preferences note with the "no health details here" warning, "Confirm appointment" (`:58`) and "Skip for now" (`:61`). Both send the booking (`submit.ts:68-76`) ✅; while one is busy the other waits (WEB-2, D120). Rules acceptance line ✅.

### Bk-8 You're booked  (`routes/booking/ConfirmedStep.tsx`)
Reached from: a confirmed result.
Purpose: know it is booked and keep the way back in.
Next step shown: "View appointment" (`:130`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "View appointment" (`:130`) | Bk-9 | yes | ✅ | |
| "Add to calendar" (`:133`) | CalendarSheet (.ics, Google) | yes | ✅ | |
| "Complete your health form" (`:140`) | Cl-4 | yes | ✅ | Only here and on Bk-9: no e-mail mentions the form |
| Home visit card (`HomeAddressSend.tsx`, D236) | sends the address sealed (`address`) once, shows it, "Try again" when it did not go | yes | 🔧 P7 | Also on Bk-10 |
| "If {name} needs your signature…" (`sign-later`, D235) | read only | yes | 🔧 P7 | The booking never asks for a signature |
| Personal link + "Copy link" | clipboard, manual fallback | yes | ✅ | |
| Photo card "Want to send a photo of yourself?" (`PhotoOffer.tsx`, D177) | picker → round preview → "Use this photo" sends it sealed (`avatar`); "Not now" closes it | yes | 🔧 D177 | Optional, after the booking only. Not shown with `f=1` on the app's link or once a photo went from this device (`lib/photoAsk.ts`). Errors: unreadable file, too big, offline (retry sends the same bytes) |
| "Back to {name}'s page" (`:166`) | Bk-1, draft reset | yes | ✅ | |
States: subtitle is honest about delivery (WhatsApp automation / "We emailed you the link" / "Save your link below") ✅ · refresh or Back then Forward keeps the result and its link (history.state, WEB-16, 🔧 ede5c96c) ✅.

### Bk-10 She will confirm / paused for you  (`routes/booking/ReviewStep.tsx`)
Reached from: a pendingApproval or a client-scope paused result; an unverified request.
Purpose: know what happens next.
Next step shown: pending - the request's personal link and "View your request" (🔧 6d77038) ✅; paused - the WhatsApp button or the calm no-number line (🔧 5f9e935) ✅.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Pending "Request sent" | "View your request" → Bk-9; Back to her page | yes | 🔧 6d77038 | Shows the request's personal link; `bk10.sentText` says the answer comes by e-mail (WEB-08, daa7f55) |
| Pending: photo card (`PhotoOffer.tsx`, D177) | as on Bk-8 | yes | 🔧 D177 | A verified request only (not the WhatsApp one): a new client is the one she does not know yet |
| Paused "Message {name}" | `wa.me` | yes | 🔧 5f9e935 | Bar with her published number, else the calm no-number line |
| "Why am I seeing this?" (`:63-68`) | inline text | yes | ✅ | |
| Unverified "Send the message on WhatsApp" + reference, expiry | `wa.me` | yes | 🔧 1a7e0100 | Reached from Bk-6 once her number is published; the calm no-number line if it is gone (5f9e935) |
States: refresh or Back then Forward keeps the result (WEB-16, 🔧 ede5c96c) ✅.

### Bk-11 Find my appointment  (`routes/booking/FindPage.tsx`)
Reached from: Bk-1 link.
Purpose: get back in without the link.
Next step shown: "Send code" (`:62`) → "Find my appointment" (`:112`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| E-mail → code → list (`:57-135`) | each row "Confirm, reschedule or cancel" → Bk-9 with a fresh token | yes | ✅ | Upcoming only: a finished visit (check-in, book again) cannot be found. "Send code" is busy until the code is out and the code step opens with the answer; "Send a new code" (`resend`) is busy while one is on its way (WEB-2, D120) |
| "Nothing found" | "Book appointment" → Bk-2 | yes | 🔧 dba8b44a | The Book button shows while she takes bookings and has services (WEB-19) |
| "Message {name}" | `wa.me` | yes | 🔧 1a7e0100 | Shown with her published number; without one there is no button (WEB-01) |
| "Back to {name}'s page" (`:167`) | Bk-1 | yes | ✅ | |
States: code errors ✅ · a request still waiting shows "Waiting for approval" (WEB-19, 🔧 dba8b44a) ✅.
Copy issues: none. es-419 asks for the e-mail on Find my appointment (WEB-11, 🔧 d5a672f8).

### Bk-9 Your appointment  (`routes/manage/ManagePage.tsx`, `/m/{token}`)
Reached from: every e-mail with a personal link, Bk-8, Bk-11, the link she sends from the app.
Purpose: change or cancel, confirm she is coming, say she is late; after the visit, check in or book again.
Next step shown: "Change or cancel" with Reschedule and Cancel right under the booking - ✅ while active; after the visit "How did it go?" and "Book again", after a no-show "Book again" (WEB-06, 🔧 9d72f9f8) ✅.
Taps from her link: 0
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Reschedule row | Cl-9 (direct / request) or `wa.me` (message) | yes | 🔧 5f9e935 | Message mode without a number is a row saying she has none here, with no chevron (WEB-02) |
| Cancel row | Cl-6 (free / late) or `wa.me` | yes | 🔧 5f9e935 | Same as Reschedule (WEB-02) |
| Policy note (`:277-279`) | read only | yes | ✅ | |
| "Will you be there?" | Yes → "Thank you" / "I cannot make it" → "Please reschedule or cancel above" | yes | 🔧 1537a48d | Asks only for a contact the booking lacks, each still typed twice (WEB-12) |
| "Running late on the day?" chips | `reportLate`, held / over-grace text | yes | ✅ | Chips wait while a report is on its way (WEB-19, dba8b44a) |
| Cancelled / declined card → "Book another time" (`:391-399`) | Cl-3 | yes | ✅ | 🔧 1fb17d9: the offer is re-checked against what she publishes now |
| "Add to calendar" (`:401-405`) | CalendarSheet | yes | ✅ | |
| "How did it go?" after the visit (`:407-415`) | Cl-5 | yes | ✅ | Only while the original token lives (visit end + 7 days, `firebase/functions/src/lib/bookingAccess.ts:22-33`) |
| Health form card (`:417-425`) | Cl-4 | yes | ✅ | Only while active |
| Rules (`:427`) | read only | yes | ✅ | |
| "Questions for {name}?" | `wa.me` | yes | ✅ | The app publishes "WhatsApp for clients" (WEB-01, 🔧 1a7e0100); hidden only when she gave no number |
| "Your information" (`:443-447`) | Cl-7 | yes | ✅ | |
| "Forget this device" (`:464-493`) | local + server forget | yes | ✅ | |
States: confirmed / waiting / change requested / completed / cancelled / declined / missed chips (`:51-68`) ✅ · a completed or missed visit hides Reschedule and Cancel (🔧 51dd3d9, `active` at `:102`) ✅ · completed or missed: "Book again" (WEB-06, 🔧 9d72f9f8) ✅ · a declined reschedule request: Bk-9 says so (`bk9.declinedMove`) and the client gets the `rescheduleDeclined` e-mail (WEB-07, 🔧 daa7f55) ✅ · errors after a stale view (`notAllowed`) reload the booking (WEB-18, 🔧 c18d934f) ✅ · expired / unknown token → Expired page. · one notice under the title (changed, then the asked move, then the declined one), the rest as level 1 lines (D125) ✅
Friction: the attend card is the heaviest block on the page for a one-tap answer.
Copy issues: none left. `bk9.attend.confirmPhone` reads "Confirm WhatsApp number" like Bk-5 (WEB-20, 🔧 d663bde4); `bk10.sentText` says the answer comes by e-mail (WEB-08, 🔧 daa7f55).

### Cl-9 Reschedule  (`routes/manage/ReschedulePage.tsx`, `/m/{token}/reschedule`)
Reached from: Bk-9 Reschedule row; Cl-6 "Reschedule instead".
Purpose: a new time, at once (inside the free window) or by request.
Next step shown: "Move to {when}" / "Ask for {when}" bar (`:154-156`) - ✅
Taps from her link: 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Month calendar + time chips | selection | yes | 🔧 b35d1831 | Every free day of the 28-day window, on the Bk-4 month calendar (WEB-10) |
| Note for her (request mode, `:201`) | sent with the request | yes | ✅ | |
| "Change address" (home visit, D236) | the address fields; after the move the new one goes sealed | yes | 🔧 P7 | |
| Confirm (`:154`) | done screen "Your appointment moved" / "Request sent" + "Back to my appointment" (`:106-128`) | yes | ✅ | slotTaken reloads the times (`:96-99`) ✅ |
| Message mode | `wa.me` bar | yes | 🔧 5f9e935 | Bar with her published number, else the calm no-number line |
| Not editable (cancelled, completed…) | back to Bk-9 (`:43-45`) | yes | ✅ | |
States: loading skeleton ✅ · no times - "Try again later, or message {name}" with the WhatsApp button or the calm no-number line (🔧 5f9e935) ✅ · error + Retry ✅.
Copy issues: none. `cl9.doneAskedText` says the answer shows on her appointment page and comes by e-mail (WEB-07, 🔧 daa7f55).

### Cl-6 Cancel  (`routes/manage/CancelPage.tsx`, `/m/{token}/cancel`)
Reached from: Bk-9 Cancel row.
Purpose: cancel, knowing the cost.
Next step shown: "Cancel appointment" / "Cancel anyway" (`:117-119`), with "Reschedule instead" / "Ask to reschedule instead" first (`:104-111`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Reason select (native, optional) | optional key | yes | 🔧 WEB-1 | Was chips; a native select since D109, "Prefer not to say" first; Cancel appointment is the destructive first step under "Reschedule instead" |
| Reschedule instead (`:104-111`) | Cl-9 | yes | ✅ | |
| "Message {name} to reschedule" | `wa.me` | yes | 🔧 1a7e0100 | Shown with her published number when she cannot reschedule herself |
| Confirm (`:117`) | done "Your appointment was cancelled" + "Book another time" → Cl-3 (`:67-85`) | yes | ✅ | |
| Message mode | `wa.me` bar | yes | 🔧 5f9e935 | Bar with her published number, else the calm no-number line |
States: warning only when her policy states the consequence (D47, `:37-39`) ✅ · error notice ✅.
Copy issues: none. `cl6.doneText.counts` shows only when the booking's rule counts a late cancellation (D47, JOURNEY-15, 🔧 790a6c7c).

### Cl-3 Book again  (`routes/portal/RebookPage.tsx`, `/m/{token}/rebook`, `/p/{token}/rebook`)
Reached from: Bk-9 cancelled / declined card, Cl-6 done, the portal.
Purpose: the same service again, details already saved, only a time to choose.
Next step shown: "Rebook {when}" bar (`:229-233`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Offer no longer bookable (`:140-160`) | "Book appointment" → Bk-1; "Message" | yes | ✅ | 🔧 1fb17d9 (WEB-CLIENT-04 fixed); guests kept (🔧 e034e8d, WEB-CLIENT-05 fixed) |
| Month calendar + times, recommended day named | selection | yes | 🔧 b35d1831 | Every free day of the 35-day window (WEB-10) |
| Confirmed (`:182-201`) | "View appointment" → Bk-9 of the new booking | yes | ✅ | |
| Pending | "Back" | yes | 🔧 daa7f55 | `cl3.sentText` says the answer comes by e-mail (WEB-08) |
| Paused | `wa.me` bar | yes | 🔧 5f9e935 | Bar with her published number, else the calm no-number line |
States: loading / no times / error + Retry ✅ · a portal without a rebook offer opened by URL → "This link has expired" (`:48`) 🟡 (the portal hides the button, so only a typed URL).

### Cl-2 Portal  (`routes/portal/PortalPage.tsx`, `/p/{token}`)
Reached from: nowhere: hidden in v1 by D62-5 (WEB-14 ✅). Mapped for completeness.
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
| Questions (`:152-164`), under-18 switch + name (`:166-182`) | state | yes | ✅ | First missing answer gets the focus (`:110-114`) ✅ · a yes to her question with "If yes, ask for details" opens an optional "Details" box (`cl4.details`, `answer-<key>-details`), sealed in `details` (D198) ✅ |
| Submit | sealed → "Thank you" + "Back to my appointment" (`:79-91`); never a consent after it (D235) | yes | ✅ | |
| Already sent in 12 months (`:93-107`) | "Back" / "Send it again" | yes | ✅ | |
| Closed (`:71-77`) | "Back to my appointment" | yes | ✅ | |
States: sealing ✅ · send failed - "Your answers are still here: try again" as the title of the one error card (D125) ✅ · key rotated: the page reads her current key and seals the same answers again; only a key that still fails shows "Please message {name}" with the WhatsApp button or the calm no-number line (WEB-09, 🔧 a5d844ca) ✅ · leaving with answers written asks first (the browser's Back, a link of the page; a refresh or a closed tab shows the browser's warning), nothing is stored (`app/formHistory.ts`) ✅ · the link expired or the visit was cancelled meanwhile: the words of the end, her answers kept to copy, the way to the professional (`LinkEnded.tsx`) ✅.

### Cl-5 Check-in after the visit  (`routes/checkin/CheckInPage.tsx`, `/m/{token}/checkin`)
Reached from: Bk-9 "How did it go?" while the token lives (visit end + 7 days), and the check-in or aftercare reply she sends from the app up to six days after the visit, which opens `/m/{token}/checkin` (WEB-03, 🔧 6a000bc) ✅.
Purpose: one tap on how the skin feels, optional note and photo, sealed.
Next step shown: "Send to {name}" (`:138`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Feeling options (`:145-157`) | state | yes | ✅ | "Tap how your skin feels first" when missing ✅ |
| Irritated / reaction → safety notice (`:159-163`) | read only | yes | ✅ | Signals, does not judge |
| Note, Add / Remove photo (`:165-200`) | re-encoded JPEG, EXIF dropped | yes | ✅ | |
| Send | "Thank you" + reply + "Back to my appointment" | yes | 🟡 | 🔧 d1463521 did `cl5.reply.care` "{name} has your message." (JOURNEY-11) and b509ce8f names the client on the app card; left: the check-in never reaches her record (CLI-01, wave 5 FT-10) |
States: closed ✅ · seal / key failure - sealed again to her current key, as Cl-4 (🔧 a5d844ca) ✅ · photo error ✅ · leaving with an unsent feeling, note or photo asks first, as Cl-4 ✅.

### Cl-10 Her form by link  (`routes/form/FormLinkPage.tsx`, `CustomFormPage.tsx`, `LinkStates.tsx`, `/f/{token}`)
Reached from: the individual link she shares from the app ("Send form", D132); never from the booking page.
Purpose: the client answers her form (or the health form) once, sealed to her iPhone.
Next step shown: the first page is the first question (who asks, length, sealed line, languages above it; D224) → one question per step, with its part ("Part 1 of 2 · …") → review with Change only with two parts or more, else Send on the last question → done page with no result - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| First page (W1, D224) | the first question, on the same page | yes | 🔧 P5 | No Start button any more; the length says the minutes and the parts (or questions); `LanguageSelect` in the top bar |
| Signature step (W5, D223) | the row opens the signature's own screen; back, the row shows it with Redo | yes | 🔧 P5 | Continue / Send dimmed with "Missing: …" until the name and the signature are there |
| Each answer type (text, one, several, number, yes/no) | next step | yes | 🔧 FORMS-B | Yes/no in the reader's language; numbers checked in place |
| Photo request step (`requests/PhotoStep.tsx`) | photos sealed one by one | yes | ✅ | Her "how to take them" under the title when she wrote it or took a suggestion (`req-photo-details`, D199), then the tips |
| Send | sealed `form` envelope (or `intake` with `linkId` for the health form) → done page | yes | 🔧 FORMS-B | Points, indicators and results never reach the page |
| Browser Back | the step before, answers kept; under the first step it asks before leaving (`LeaveSheet.tsx`) | yes | ✅ | At once without answers; one Back leaves after sending |
States: expired, cancelled (gone), already answered, seal / key failure, offline (a warning line at the top, answers kept on the page, W8d) ✅ · cancelled link with her name and WhatsApp (W8a) and the expired link's name (W8c) wait for the server (P6) 🟡 · expired or cancelled while she writes: the same words, her answers kept to copy, the way to the professional (`LinkEnded.tsx`) ✅ · answers the server always refuses: says so, no "try again" ✅.

### Cl-11 A consent by link  (`routes/form/consent/ConsentLinkPage.tsx`, `ConsentPage.tsx`, `SignatureScreen.tsx`, `SelfieCamera.tsx`, `CameraHelp.tsx`, `/f/{token}`)
Reached from: the link she sends from the app (Ask for a signature).
Purpose: the client reads her words and signs once, sealed to her iPhone.
Next step shown: one page (read, who signs, tick, full name) → "Signature" row → the signature's own screen → (the selfie step when asked) → back on the page with both and Redo → Sign → done - ✅ (D223)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Signature row | `SignatureScreen`, no scroll, landscape first with a turn hint standing up | yes | 🔧 P5 | Turning keeps the strokes, scaled; "type my name" for anyone who cannot draw; Cancel keeps what was there |
| Done | the selfie step when one is asked (replaces the screen: Back returns to the page), else the page | yes | 🔧 P5 | |
| Selfie step | front camera; blocked → `CameraHelp` for the detected browser, Try again, Use the camera app | yes | 🔧 P5 | iPhone Safari, iPhone apps (Chrome, Firefox, Edge, Google, Instagram, Facebook…), Android browsers, generic; a computer also gets the QR (D224) |
| Her document (D227) | the pages as pictures, one after the other (`getConsentPage`), "Initial this page" under each when asked, Try again per page | yes | 🔧 P3 | No PDF viewer needed on any phone (D224); the initials and when travel sealed |
| Image use (D227) | a separate tick in her words, "(optional)" | yes | 🔧 P3 | Sealed as yes or no; signing never needs it |
| Done: "Download my copy (PDF)" (P9, W7f, W7g, D255) | the browser's print screen with her copy (words or pages, ticks, signature, name, date); nothing sent or stored | yes | 🔧 P9 | `ConsentCopy.tsx`, print CSS in components.css |
| Already signed or answered: "received on … at …" (P9, W8b, D254) | the time the answer arrived, in her time zone | yes | 🔧 P9 | `answeredAt` in `getFormLinkContext` |
| Sign | sealed `consentSignature` → done | yes | 🔧 P5 | Dimmed with "Missing: …" (`cl11-missing`); a tap marks the fields and focuses the first; P3 adds the missing initials |
| Browser Back | the step before; leaving with something written or drawn asks first | yes | ✅ | |
States: already signed ("already signed", `cl11.answered.*`) ✅ · expired, gone ✅ · offline line ✅ · a failed send keeps the same sealed signature ✅ · the signed date (W8b) waits for the server (P6) 🟡.

### Cl-7 Your information  (`routes/data/MyDataPage.tsx`, `/m/{token}/data`)
Reached from: Bk-9 "Your information".
Purpose: know what she keeps; ask for a copy or deletion.
Next step shown: "Ask {name} for a copy of my data" / "Ask {name} to delete my data" (`:82-90`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| "What {name} keeps" rows (`:62-72`) | read only | yes | ✅ | |
| Copy / delete → sheet (name, phone booked with, note) | sealed request → button turns into "Request sent…" | yes | 🔧 dba8b44a | "Sent" survives a reload and Back then Forward (history.state, WEB-19) |
| "How requests work" (`:92-97`) | legal text | yes | ✅ | |
| "Back to my appointment" (`:105`) | Bk-9 | yes | ✅ | |
States: key failure - sealed again to her current key (WEB-09, 🔧 a5d844ca) ✅ · network error ✅.
Friction: none left: in the app the request card leads to that client's Export or Delete (CLI-10), and the export holds health forms and patch tests (CLI-06), 🔧 b509ce8f.

### Bello Hub's own pages  (`routes/info/`: `/help`, `/privacy`, `/terms`, `/accessibility`, `/impressum`; wave 5 AX-S, D95, D96, D105)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| `/help` "Write to support" | Mail to the operator address (D79) with a subject only | yes | 🔧 bfcc9d79 | The App Store support URL; a client section and five professional questions |
| `/terms` | `legal/terms-dpa` in the page language, to read | yes | 🔧 bfcc9d79 | She accepts the terms in the app, never here |
| `/accessibility` | the statement (`legal/accessibility-statement`) with the support address | yes | 🔧 bfcc9d79 | Known limits listed; re-checked each release |
| `/legal/terms`, `/legal/privacy` | the terms and the privacy policy | yes | 🔧 bfcc9d79 | The first store drafts' addresses keep working |
| `/impressum` | `legal/impressum/de` (DDG § 5, ECG § 5, MedienG § 25): operator, full postal address, e-mail | yes | 🔧 w5-imp 73c1a941 | German only; on another language's page the text is marked `lang="de"`; linked from the brand line and `info-links` on German pages; e2e `info-pages.spec.ts` (de footer, axe) |
| Links between the pages (`info-links`), also on the landing page | the other three pages | yes | 🔧 bfcc9d79 | e2e `info-pages.spec.ts` (axe en and ar, 320 px, links) |
| Booking pages' footer (brand line) | `/accessibility`, and `/impressum` on German pages | yes | 🔧 c4889617, w5-imp 73c1a941 | `footer-accessibility`, `footer-impressum` (`components/Layout.tsx`); the mark is the app icon's "b" with no tile (WEB-2, D119; it rendered on a black square before), e2e `identity.spec.ts` |

### Whole-page states  (`app/TokenLayout.tsx`, `components/Feedback.tsx`, `app/App.tsx`)
| State | What the client sees | Way out | Status |
|---|---|---|---|
| Unknown or expired link | expired: "This link was for a visit that is over" with "Book with {name}" and "Find your appointment"; unknown: "open the booking page you used, or message the person you book with" | her page and Bk-11 when the link expired; none for an unknown token | 🔧 6f3b3063: the server names only her public address, also after the booking was purged; an unknown token names nobody (WEB-05) |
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
| Cancelled by her | she cancels | `/{slug}` | ✅ | Kept by decision: her cancel cannot recover the client's token (WEB-19) |
| Moved | she moves it, or accepts a requested change | `/m/{token}` | ✅ | |
| Reschedule request declined | she declines a requested move | `/m/{token}` | 🔧 daa7f55 | `rescheduleDeclined`; Bk-9 says so too (WEB-07) |
| Reminder | the day before at her reminder hour, when WhatsApp automation is off | `/m/{token}` | 🔧 c3f8385 | `bookingReminder`, one per visit (WEB-13, D62-4) |
| After the visit (check-in, aftercare, book again) | she sends it from the app | `/m/{token}/checkin` | 🔧 6a000bc | No server e-mail by design: the link in her reply opens Cl-5 (WEB-03) |
| Client cancelled / rescheduled herself | she moves, cancels or asks to move her own visit | `/m/{token}` (after a cancel, `/m/{token}/rebook`) | 🔧 56d8ef01 | `clientMoved`, `clientCancelled`, `clientAskedMove` (JOURNEY-17) |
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
