# Daily work (flow map)

Calendar, Appointment and its sheets, New appointment, the visit record flow and the follow-up queue. Home,
Alerts, the inbox and the notifications are mapped in `home-and-alerts.md`. Measured against the rulers in `README.md` on branch
`flow/map-b` (base `flow-completeness` at `ee84e72`, after wave 1). Paths are relative to `BelloHub/Screens/`
unless they start with `BelloHub/`. Audit ids (CA = CALENDAR-APPOINTMENTS, RT = RECORDS-TREATMENT, BS =
BUSINESS-SETUP) point to `docs/review/flow-audit-2026-11-25/`.

Wave 1 fixes verified in the current code (not re-reported as open):
- 🔧 CA-01 closed visits keep out of Reschedule/Cancel, also in the calendar menus (51dd3d9).
- 🔧 CA-03 manual visits are not sent to the booking site when the page is not live or the client has no phone (873103f).
- 🔧 CA-04 / RT-10 (second half) past visits still booked are listed to close; Saved offers Mark completed (a66c7cf).
- 🔧 CA-05 the record can start up to 60 min before the booked time (07eb910); since D127 from the appointment's main action (Before you start is part of the appointment).
- 🔧 CA-06 Allow online booking again reaches the server (7a0ba0c).
- 🔧 CA-07 a move the booking page refuses is shown on the visit and in Alerts (a76ff39).
- 🔧 CA-08 (partly) a sync banner on Home and Calendar and an Alerts card (4abd555); the visit block itself still has no badge.
- 🔧 CA-11 / RT-02 Book return and Book a check visit keep the service and the visit type; the time rounds to 15 min (d7cbba0).
- 🔧 RT-01 a visit written from the profile or Home is tied to today's booking, with a repair in Visit details (f9afbbf).
- 🔧 T1 every notification tap opens its item (7f99c60).

## Calendar

### 2.3 Calendar  (Calendar/)
Reached from: the Calendar tab; the daily-summary notification (opens the tab at its root, `docs/agent-notes/flow-session.md` T1).
Purpose: see her day or week at a glance and act on a visit or a free hour.
Next step shown: the line under the strip says the day ("4 clients today · free 16:00–18:00") and each free stretch is a dashed block that books at a tap; an empty working day offers "Fill this day" (Send link / Open Booking page); a day off offers Book anyway and Change working days; toolbar "+" - ✅ w5-cal (D118)
Taps from Home / appointment / client: 1 (tab) / back / not linked from the client (no "see in calendar")
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Month under the title | the month calendar in a popover; a day chosen there is shown (`Header/CalendarMonthButton.swift`) | yes | ✅ w5-cal | D118: replaces the compact date picker; VoiceOver previous/next day or week actions |
| Toolbar Today | back to today, disabled on today's page (`CalendarContentView.swift` toolbar) | yes | ✅ w5-cal | |
| Swipe the day (or week) | the next or previous day (week), following the finger (`CalendarPager.swift`) | yes | ✅ w5-cal | D118: replaces Previous / Next |
| Day / Week segmented | mode (`Header/CalendarHeader.swift`) | yes | ✅ | |
| Week strip day / swipe | selects the day; a swipe moves a week on the same weekday (`Header/CalendarWeekStrip.swift`) | yes | ✅ w5-cal | up to three dots for how full a day is; VoiceOver "24 clients, almost full", previous/next actions |
| Line under the strip | informs: clients and free time (`Header/CalendarDayLine.swift`, `Support/DayBrief.swift`) | informs | ✅ w5-cal | |
| Toolbar ⋯ > This week / Block time / Blocked time | 2.6 This week, 6.6 Block time on the selected day, the blocks list (`CalendarContentView.swift` toolbar) | yes | ✅ w5-cal | This week moved into ⋯ (one toolbar row: Today, ⋯, +) |
| Toolbar + | 3.1 New appointment, no time (`CalendarContentView.swift` toolbar) | yes | ✅ | |
| Free block tap (day) | New appointment at the bookable start under the finger (`Day/FreeTimeBlock.swift`, `Day/DayTimelineView.swift`) | yes | ✅ w5-cal | the booking page's rule (`FreeWindows`) |
| Hour row tap (day) | New appointment at the tapped time (`Day/DayTimelineView.swift`) | yes | ✅ | past hours and busy ones; free time answers through its dashed block |
| "Fill this day" card (empty working day) | share sheet with her link; Booking page while offline (`Day/CalendarLinkCard.swift`) | yes | ✅ w5-cal | |
| Day off: Book anyway / Change working days | New appointment at 9:00 or her first working time; More › Availability (`Day/CalendarDayOffView.swift`) | yes | ✅ w5-cal | |
| Week column tap | New appointment at the tapped time (`Week/WeekGridView.swift:95-97`) | yes | ✅ | |
| Week heading | opens that day in Day mode (`Week/WeekGridView.swift:52`) | yes | ✅ | |
| Visit block / row | 3.2 Appointment push (`Day/VisitBlock.swift:27`, `Day/VisitListRow.swift`) | yes | ✅ | the lists of the accessibility sizes are a line of time, as Home's today (flow/areas, D166) |
| Visit long-press > Reschedule / Cancel | sheets, only for open visits (`Day/VisitBlock.swift:47-53`) | yes | 🔧 | 51dd3d9 (CA-01). No Message, Mark completed or No-show in the menu for a past visit |
| Blocked band tap | "Remove this block?" confirmation (`Day/DayTimelineView.swift:97`, `CalendarContentView.swift:41-51`) | partly | 🔧 9a340801 | a block cannot be edited (hours, reason, days), only removed; and only in Day mode (week bands are inert, `Week/WeekGridView.swift:103-108`) (w4-work: a tap on a band (day, list, week) opens Block time on that block: change or remove it) |
| Accessibility sizes: free rows (day), "Add an appointment" (week list) | New appointment at the free stretch's first time, or the day's first working time (`Day/DayAgendaList.swift`, `Week/WeekAgendaList.swift`) | yes | ✅ w5-cal | |
| "Prefer a larger view? Open the day view." (week) | Day mode (`CalendarWeekPage.swift`) | yes | ✅ | |
| Time-zone notice row | use phone zone / keep / Language and region (`CalendarContentView.swift:107`) | yes | ✅ | |
| Sync line | shows what has not reached the server, under the header (`CalendarContentView`, `CalendarNotice`) | informs; page out of date opens Booking page | 🔧 | 4abd555; D125: one line with the time-zone row, which comes first; not shown while the day's error card is |
States: loading - three skeletons per page (`CalendarSkeleton.swift`; the weeks on each side are read with the shown one); error - "Couldn't open your calendar..." with Try again; empty working day - "Fill this day" card and a dashed "Free all day" block; empty week - "No appointments this week"; day off - neutral view with Book anyway and Change working days (a closed date: "You're closed this day", Change days off); offline - the calendar is local, the sync banner says what waits. (✅ w5-cal, D118)
Friction: every push away (Appointment) runs `stopListening()` on disappear, which empties the week, and the return shows the skeleton again (`CalendarContentView.swift:56`, `CalendarViewModel.swift:160-168`) - CA-12 still open. A visit with a sync problem or a refused move looks like any other block: the badge part of CA-08 is open. No drag to move (improvement). The visit status is shown by colour wash only on the block; a no-show and a completed visit differ only by colour in the week grid (✅ w5-axf1: both always draw their status symbol, checkmark and triangle; the open statuses with Differentiate Without Color). VoiceOver (🔧 w5-axv, ✅ w5-cal): the day reads hour rows, breaks, free blocks and visits in time order, with "Appointments" and "Free slots" rotors; the week reads each day's heading ("Friday, October 2, 4 clients, free 16:00 to 18:00") then its column, with an "Appointments" rotor; a visit with a note reads "…, Remember, <note>".
Copy issues: closed by D118 (w5-cal): the hint lines (`calendar.day.empty`, `calendar.day.freeHourHint`, `calendar.closed.message`) and the free-hour "+" are gone; the dashed free blocks, the line under the strip and the day-off view carry the next step.

### 2.6 This week  (Calendar/WeekGlance/)
Reached from: Calendar toolbar ⋯ > This week (D118; was a sparkle, then a toolbar word); Home (`AgendaRoute.weekGlance`).
Purpose: how full the week is, where the open slots are, who has not come back.
Next step shown: an open slot row opens New appointment (`WeekGlance/WeekGlanceContent.swift:138`) - ✅
Taps from Home / appointment / client: 1-2 / - / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Tile "left today" | today in Calendar (`MainNavigation.openCalendar(on:)`) | yes | 🔧 d1db8d03 | Opens today in the Calendar tab (WORK-21) |
| Tile "open slots" | the open slots below | yes | 🔧 d1db8d03 | Scrolls down to the week's free times (WORK-21) |
| Tile "haven't returned" | 2.7 queue on Not back (`:84`) | yes | ✅ | |
| Bookings by day rows | nothing (`:103-126`) | no | 🔧 d1db8d03 | CA-12: a day row does not open that day (w4-work: a day row opens that day in Calendar; tiles act; weeks before and after) |
| Open slot row | New appointment at that time (`:138`) | yes | ✅ | no client, no service: she picks both |
| Pull to refresh | reload (`:47`) | yes | ✅ | |
States: loading - skeletons (`:61`); error - notice with Try again (`:28`); empty slots - "No open slots left this week." (`:132`); done after booking - the numbers do not reload when New appointment closes (no onChange on `agendaSheet`, `:49`) - CA-12 open.
Friction: only the current week (`WeekGlanceViewModel.swift:41`); on Saturday the screen is almost empty and there is no "next week". No waitlist tile (spec 2.6), so a free slot cannot be offered to people waiting from here.
Copy issues: tile labels are lower-case fragments ("left today", "haven't returned") read as a sentence with the number; check in all locales. Status 2026-11-26: drafted for the copywriter (docs/agent-notes/w5-c0.md CP-04).

### 6.6 Block time  (Calendar/BlockTime/)
Reached from: Calendar toolbar ⋯ > Block time (`CalendarContentView.swift` toolbar); New appointment "Block time instead" (`NewAppointment/NewAppointmentContent.swift:266`).
Purpose: close time she cannot work, and deal with the visits already booked in it.
Next step shown: "Block time" / "Block and cancel N visits" (`BlockTime/BlockTimeContent.swift:218-236`) - ✅
Taps from Home / appointment / client: 3 (Calendar, ..., Block time) / - / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Day chips (14 days from the chosen day) | toggles days (`BlockTimeContent.swift:90-96`) | partly | 🔧 9a340801 | a holiday longer than 14 days, or a day months ahead, needs a second sheet or moving the calendar first; no range picker (w4-work: "Several days in a row": From and Until, up to 180 days) |
| Whole day / Some hours | scope (`:102`) | yes | ✅ | |
| From / Until pickers | hours (`:110-116`) | yes | ✅ | end before start shows an inline error (`:120`) |
| Reason chips | private reason (`:148`) | yes | ✅ | |
| Visits already booked + "Cancel and invite to rebook" / "Keep them for now" | choice (`:160-195`) | yes | 🔧 c6736a2e | the destructive choice is the default (`BlockTimeViewModel.swift:38`); the button title says so, but a hurried tap cancels N visits with no confirmation (w4-work: "Keep them" is first and the default) |
| Cancel / Close | dismiss (`:43`) | yes | ✅ | |
| Done: per-client "Message" row | 3.6 Message client for that visit (`BlockTimeDoneView.swift:61`) | yes | 🔧 c6736a2e | one sheet per client; five cancelled clients = five round trips (w4-work: one list on the done screen, "Open WhatsApp" per client, marked Opened) |
| Done: "Back to calendar" | dismiss (`BlockTimeDoneView.swift:36`) | yes | ✅ | |
States: loading - nothing visible until loaded, Save disabled (`BlockTimeViewModel.swift:110`); error - notice with Try again (`BlockTimeContent.swift:67`); save error - "We could not block this time. Nothing was changed." (`:215`); done - seal, cancelled list, notices for failed or kept visits (`BlockTimeDoneView.swift:25-35`); offline - the block is local; link visits cancel through the queue.
Friction: the done screen never offers the freed time to the waitlist (CA-09 open). Blocks made here are not listed anywhere (not in Availability, no list of blocks), and can only be removed by tapping the band in Day mode. Availability "Days off" is a second way to close a day (`Availability/Sheets/DayOffSheet.swift`), without the booked-visits step (BS-08, see `business-settings.md`).
Copy issues: "Time blocked." with a full stop as a title; `blockTime.done.note` "You read it first and press send" is good. `blockTime.saveAndCancel` "Block and cancel N visits" uses "visits" while the section says "Appointments already booked" (glossary: appointment).

## New appointment

### 3.1 New appointment  (Calendar/NewAppointment/)
Reached from: Calendar "+" / hour / week column / agenda "Add"; Home quick action; This week open slot; client profile "Book"; Saved "Book return" and Incident "Book a check visit" (with `NewAppointmentPrefill`, `Shared/Agenda/NewAppointmentPrefill.swift:11`); follow-up queue "Book".
Purpose: put a visit in her calendar (and on the booking page when it is live) and tell the client.
Next step shown: bottom bar "Confirm appointment" / "Book anyway" / "Choose another time" (`NewAppointment/NewAppointmentContent.swift:249-260`) - ✅
Taps from Home / appointment / client: 1 + choices / - / 2 (profile menu > Book)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Up to three recent clients, then one Client row that opens the searchable list (`NewAppointmentClientSection.swift`, D108) | selects the client | yes | 🔧 D108 | "New client" is first in the list |
| New client | 4.2 New client sheet, then selected (`NewAppointmentContent.swift:285-298`) | yes | ✅ | at the 11th client the paywall is inside that sheet (D42) |
| Visit type chips | New treatment / Touch-up / Check after a reaction (`:133`) | yes | ✅ | |
| Service chips | selects (`:153`) | yes | ✅ | prefill falls back to the first active service (`NewAppointmentViewModel.swift:194`) |
| "No active services. Switch one on in Services." | 6.1 Services sheet, then back here | yes | 🔧 dadc9ba | A button opens Services; on return the sheet reloads, so a service switched on can be booked at once (WORK-05) |
| Add-on toggles | duration (`:190`) | yes | ✅ | shown only when she offers add-ons |
| Guests: Add a guest / name / remove | back-to-back guests (`NewAppointmentGuestRows.swift`) | yes | 🔧 D170 | the last rows of the card, no section of their own; with none there is only the row that adds one |
| Date chips, date picker, time chips, "Show all times", "Another time" | day and start (`Calendar/Shared/SchedulingTimeSection.swift:53-132`) | yes | ✅ | |
| "Next day" under "No free times this day" (date-picker mode) | the next day, time cleared (`SchedulingTimeSection.swift` `nextDayButton`) | yes | ✅ w5-qa4 | late in the evening today has no time left; one tap instead of the date picker |
| Warnings (overlap, buffer, hours, day off, block, past, health form, patch test, cancels often) | inline notices (`Calendar/Shared/SchedulingWarningsView.swift`) | informs | 🟡 | text only: "No health form on record" and "No patch test on record" have no "Send the form" / "Message her" button (CA-12); 🔧 6346e625, e8d5f1b7 did Send health form and the consent / patch-test step on Appointment and Before you start (WORK-15); left: these New appointment warnings stay text only |
| Confirm / Book anyway | books, registers on the booking page when live (`NewAppointmentViewModel.swift:201-255`) | yes | 🔧 | 873103f: no false "Not on the booking site" when the page is not live or no phone; TS-02 W07 (w5-ts2): the "Appointment booked" step says when the booking page does not hold it yet (waiting offline, or refused) |
| Choose another time | scrolls to the time (`:249`, `:263`) | yes | ✅ | |
| Block time instead | 6.6 Block time on that day (`:266`) | yes | ✅ | |
| Cancel | asks "Discard your changes?" when she chose something, no swipe-away (`discardChangesDialog`) | yes | 🔧 | TS-02 W10 (w5-ts2) |
| Confirmation: WhatsApp / iMessage-SMS / Share message / Done | opens the chat with the confirmation, logs it (`BookingConfirmationView.swift:173-241`) | yes | ✅ | Share is not logged as a sent message |
States: loading - nothing until loaded (no skeleton); error - "We could not read your clients and services..." with Try again (`NewAppointmentContent.swift:89`); empty clients - "No clients yet. Add the first one." plus New client (`NewAppointmentClientSection.swift`); no free time - "No free times this day..." / "No free days in the coming weeks." (`SchedulingTimeSection.swift:47, 82`); incomplete health context - info notice (`:232`); save error - inline (`:246`); done - confirmation screen; offline - saved locally, registration queued (`NewAppointmentViewModel.swift:251`).
Friction: no "Repeat" for a series ("every 4 weeks, 6 times"): decided as treatment plans (WORK-18), each session booked from its plan with the day prefilled; "Treatment plan" (menu picker) puts the visit in one of the client's running plans (🔧 15bdb651, see 4.8). No private note field here; the note is added in Edit appointment once the visit is booked (WORK-07, 🔧 8c0b498). Order of sections puts the visit type before the service; for most visits she only needs client, service, time.
Copy issues: visit type "New treatment" is the default even for a regular client's usual visit; "Check after a reaction" wording to review (organizer tone); `newAppointment.booked.title` default value says "Appointment booked!" while the catalog says "Appointment booked." (`BookingConfirmationView.swift:37`).

## Appointment and its sheets

### 3.2 Appointment  (Appointments/)
Reached from: Calendar block; Home next visit and day rows; client profile timeline; Alerts cards; the "Upcoming appointment" notification (T1, 7f99c60).
Purpose: everything about one visit and the one action that moves it forward now.
Next step shown: one primary by time and status (`Appointments/Support/AppointmentActionRules.swift`): more than an hour before - none (D127); from an hour before and during - Register visit / Continue, the orange round action (D166; in the bar once the row is off the screen); after - Mark completed; completed - the record action; no-show or cancelled - Book a new time (🔧 257c523, WORK-06) - ✅
Taps from Home / appointment / client: 1 / - / 2 (profile > timeline row)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Client header | 4.1 client record push (`AppointmentContentView.swift:129`) | yes | ✅ | |
| "Not on the booking site" + Try again | queue retry (`:191-205`) | yes | 🔧 | 873103f: only shows when registration applies; TS-02 W19 (w5-ts2): a working toast, then "On your booking page" / "It goes out when you're online" / "Couldn't add it" with Try again |
| "The new time was not saved": Choose another time / Message / Keep this time | Reschedule / Message / clears (`:83-93`, `Components/MoveRefusedNotice.swift`) | yes | 🔧 | a76ff39 (CA-07) |
| Allergy notice | informs (`:209`) | yes | 🔧 | a1f7c48 (allergies can be written now) |
| Home visit address + "Open in Maps" (D236) | Apple Maps; Google Maps or Waze when installed (`Components/AppointmentVisitAddressCard.swift`, `Managers/Maps/MapAppsManager.swift`) | yes | 🔧 P7 | Shows once the client sent it sealed from the page; until then 3.6 starts on "Ask for the address", after it that reply is gone |
| Before you start, one card (D310) | the card (`Components/AppointmentBeforeYouStart.swift`, `Shared/BeforeVisit/BeforeVisitCareCard.swift`) | informs | ✅ W4 C2 (F13) | "No health form on record yet" / "No consent on record yet" / "No patch test on record" offer no step (send the form link, record consent, record a patch test) (w4-work: No health form: Send health form; No consent / No patch test open the health step) |
| Reminder: "I sent it" / "Remind again" / "She confirmed" | marks / 3.6 Message / confirmed | yes | 🔧 a4b9005 | "She confirmed" records a yes on WhatsApp or in person and ends "No answer yet"; a link visit tells the server through the queue (CA-13, WORK-08) |
| "No photo yet · Take photo" (D177) | the app's avatar camera and Move and scale (`Components/AppointmentPhotoLine.swift`, `avatarPhotoPicker`); the photo library where there is no camera | yes | 🆕 D177 | Only while the client has no photo, on a visit ahead or done (`AppointmentDetailRules.showsPhotoLine`); gone once she has one |
| Previous visit card | Visit details (`:102-106`) | yes | ✅ | |
| Treatment plan row | 4.8 (`AppointmentContentView.swift` plan row) | yes | 🔧 | 15bdb651 (w4-plans): "Legs, session 3 of 6" for a visit in a plan; for a visit in none while the client has a plan running, "next is session n of N"; opens the plan |
| No-show history row | 4.11 (`:281-286`) | yes | ✅ | shown after a no-show or when something counts |
| Round actions / rows / red words | Mark as completed, Message, Running late, Reschedule, No-show, Cancel, Register / Continue / Open record (`AppointmentRoundRow`, `AppointmentMoreSection`) | yes | 🔧 APPT-1, VISIT-2, D166 | D169: the main step pinned (`AppointmentPrimaryBar`), the others round, the rest in one card and red words at the end; 07eb910: Register from 60 min before (CA-05); D127: no tiles, main action pinned; D140d: every action under the content in one secondary look, No-show and Cancel last in the destructive tone (were links and red text) |
| Mark completed | completes, then "Register this visit now?" Register now / Later | yes | 🔧 257c523, 137daf04 | An undo is offered right after; tapped after its 15 minutes it says why (CA-12, WORK-06) |
| Completed visit | primary record action + Message only (`AppointmentActionRules.swift:28-31`) | partly | 🟡 | no "Book next visit" from a completed visit; she must go to the client or the Saved step |
| No-show / cancelled visit | Book a new time (primary) + Message; undo right after the change | yes | 🔧 257c523 | Book a new time leads, and the no-show or cancellation can be undone right after it (CA-12, WORK-06) |
| Edit (service, add-ons, guests, note) | Edit appointment sheet (`Appointments/Edit/`) | yes | 🔧 8c0b498, c3003e87 | Toolbar Edit changes the service, add-ons, guests and private note until the visit is completed (CA-10, WORK-07) |
| Pull to refresh | reload (`:123`) | yes | ✅ | |
States: loading - skeletons (`Components/VisitStateView.swift:31`); missing - "This appointment is gone" with no button (`:17`; the nav bar back works); error - "We could not open this appointment." with Try again (`:23`); action error - alert "Not saved" (`AppointmentContentView.swift:50`), except an undo tapped too late, which is a problem toast (TS-02 W15); results the screen shows in place are said to VoiceOver (TS-02); offline - all local; manual sync and refused move shown inline.
Friction: 🔧 APPT-1 (D127): Before you start is a section of this screen, the health facts live in one checks card, Important to know is in the summary, and the main action is pinned (D127, D169).
Copy issues: `appointment.manualSync.failed.message` "Check your account, then try again before promising an online link" is engineer talk and says "booking site" (glossary: booking page); `appointment.register.message` "it stays pending on the client's record" is long for a dialog; "Register visit" (button), "Register now" (dialog), "Record" (glossary) - one verb. Status 2026-11-26 (w5-c0): manualSync message already rewritten in the catalog (fixed); register message and the one verb drafted for the copywriter (docs/agent-notes/w5-c0.md CP-04).

### 3.3 Before you start  (deleted by D127: a section of 3.2 Appointment; table kept for history)
Reached from: Appointment primary before the visit, quick tile during it (`AppointmentActionRules.swift:39, 43`).
Purpose: one glance at what she noted about the client, then start.
Next step shown: "Register visit" / "Continue" (primary before the start) and "Mark completed" once started (`BeforeYouStartContentView.swift:200-228`) - 🔧 07eb910 (CA-05)
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Important (allergies, note, sensitivities, preferences) | informs (`:122-155`) | yes | ✅ | not tappable to edit (Client knowledge is two screens away) |
| Plan row | 4.8 (`BeforeYouStartContentView.swift` plan row) | yes | 🔧 | 15bdb651 (w4-plans): the visit's own session, or the next one of the running plan |
| Last visit (with photos) / last booking | Visit details (`:89-98`) | yes | ✅ | |
| Checks card | lines only (`:99`) | informs | 🔧 e8d5f1b7 | same as 3.2 (w4-work: same as 3.2; Send health form also here) |
| Open health and consent | the client record on Documents (D173: the folder is gone); "No consent" / "No patch test" open their sheet over the visit | yes | 🔧 D173 | |
| Register visit / Continue | visit form on this booking (`:213`) | yes | 🔧 | 07eb910; hidden more than 60 min before (`AppointmentActionRules.swift:16`) |
| Mark completed | completes, then Register now / Later (`:221`, `:40-51`) | yes | ✅ | |
| Close | dismiss (`:33`) | yes | ✅ | |
States: loading / missing / error - `VisitStateView` (`:66`); save error - inline with Dismiss (`:81`); more than 60 min ahead - no bottom bar at all (`:202`), the sheet has no action.
Friction: the service's "Remind me to take before and after photos" switch never shows here (BS-05 open, `BelloHub/Models/Business/Service.swift:19` has no reader outside Services).
Copy issues: "Client knowledge · noted by you" lock label; "Open health and consent" vs the screen name "Health and consents". Status 2026-11-26: drafted for the copywriter (docs/agent-notes/w5-c0.md CP-04).

### 3.4 Reschedule  (Calendar/Reschedule/)
Reached from: Appointment link; Calendar long-press; Move refused notice.
Purpose: move the visit and tell the client.
Next step shown: "Confirm new time" / "Move anyway" (`RescheduleContent.swift:195-206`) - ✅
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Day, time, show all, another time | new start (`:94-99`) | yes | ✅ | |
| Warnings | informs (`:166-175`) | yes | ✅ | |
| "Message X on WhatsApp" toggle (on by default) | shows a Message button on the done screen (`:177-188`, `RescheduleViewModel.swift:34`) | yes | 🔧 c2afa701 | a switch that only reveals a later button; the done screen could always offer Message (w4-work: toggle removed; done always offers Message) |
| Confirm | moves, published or sent to the server for link visits (`:195`) | yes | 🔧 | 51dd3d9: closed visits show "This appointment is closed" (`:68`) |
| Occupied time | button reads "Choose another time" but is disabled (`:198, 205`) | no | 🔧 c2afa701 | CA-14 open; New appointment scrolls instead (w4-work: "Choose another time" scrolls back to the times) |
| The visit on top (`RescheduleVisitHeader.swift`) | informs: client, service, when it is now | yes | ✅ D170 | face and name as at the top of a booking |
| Done: Message the client / Back to calendar | 3.6 Message / dismiss (`:121, 127`) | yes | 🔧 c2afa701 | "Back to calendar" also when opened from the appointment; no "Open appointment" (CA-14) (w4-work: done offers Message first, then Done) |
States: loading - skeletons (`:55`); not found - empty state (`:81`); error - Try again (`:78`); closed - notice (`:68`); save error - inline (`:192`); done - "Moved." + time.
Friction: two steps to tell the client (toggle, then button, then the message sheet, then WhatsApp).
Copy issues: toggle says "on WhatsApp" even without a number (CA-14); "Moved." title.

### 3.5 Cancel appointment  (Appointments/Cancel/)
Reached from: Appointment link; Calendar long-press; To close card (Home/Alerts).
Purpose: free the time with the right label (her or the client) and tell the client.
Next step shown: "Cancel appointment" / "Keep appointment" (`CancelAppointmentContentView.swift:186-197`) - ✅
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Who is cancelling: I am / the client | label and policy notice (`:91-138`) | yes | ✅ | default "I am cancelling" (`CancelAppointmentViewModel.swift:30`) |
| Message toggle + preview (only when she cancels) | opens WhatsApp after confirming | yes | 🔧 62523e1 | The text carries her link only while the page is online; otherwise the link and its lead-in are left out (BS-10, SET-08) |
| Cancel appointment | cancels, opens the message (`:188`) | yes | ✅ | |
| Keep appointment / Close | dismiss | yes | ✅ | |
| Done: Done | dismiss (`:215`) | yes | 🔧 0002ccc6 | CA-09 open: no "Offer the time to the waitlist", no "Find her a new time" (w4-work: done offers the freed time to the waitlist; Reschedule instead and a private reason before confirming) |
States: loading / missing / error - `VisitStateView`; closed - "This appointment can no longer be cancelled." (`:80`); save error - inline; done - seal + "WhatsApp is open..." or share fallback.
Friction: a client who asks to move often lands here first; there is no "Reschedule instead" link. No private reason (CA-09).
Copy issues: `cancelAppointment.notice.late` / `.lateCounts` "This is inside the free window (24 h)" says the opposite of what it means (it is inside the late window, after the free one); `cancelAppointment.message.detail` "a note offering new times" while the default text asks her which time suits. Status 2026-11-26 (w5-c0): the catalog already says "This is less than 24 h before the visit" and the Swift drafts now match it (3df5d844); the message.detail point is open.

### 3.6 Message client  (Appointments/Message/)
Reached from: Appointment tile; Reminder "Remind again"; Reschedule and Block time done screens; Move refused notice.
Purpose: send the right ready message about this visit from her own WhatsApp.
Next step shown: "Open WhatsApp" / "Share message" without a number (`MessageClientContentView.swift:201-215`) - ✅
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Reply choice cards | preview (`:98-103`) | yes | ✅ | |
| Preview + link note (manage link, booking page, offline, failed) | informs (`:108-169`) | yes | ✅ | |
| Edit templates | 6.9 Quick replies push (`:79`) | yes | ✅ | |
| Open WhatsApp / Share | chat opened, logged; reminder marked (`:202`) | yes | ✅ | no iMessage/SMS choice here, while the booking confirmation offers it |
States: loading / missing / error - `VisitStateView`; preparing link - spinner (`:129`); opened - "WhatsApp is open..."; no WhatsApp - share fallback card.
Friction: no number: "share it another way" but no "Add her number" link to the client form.
Copy issues: section header "Message" over the list of messages reads as a verb; "What will open" header. Status 2026-11-26: drafted for the copywriter (docs/agent-notes/w5-c0.md CP-04).

### 3.7 No-show  (Appointments/NoShow/NoShowMark*)
Reached from: Appointment links during/after the visit; To close card.
Purpose: record that she missed it, counted or excused, and optionally send a friendly note.
Next step shown: "Mark no-show" / "Not now" (`NoShowMarkContentView.swift:157-165`) - ✅
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| No-show / Excused cards | counts or not (`:111-118`) | yes | ✅ | |
| Count card | informs about her rule (`:82`) | yes | ✅ | |
| Send a friendly note toggle + preview | opens WhatsApp after saving (`:125-140`) | yes | ✅ | |
| Mark no-show | marked; server told for link visits | yes | ✅ | |
| Done: Book a new time / No-show history / Done | 3.1 New appointment (same service) / 4.11 / dismiss | yes | 🔧 1aa77ae5 | Done offers a new time for the same service and the client's no-show history (CA-14, WORK-23) |
States: loading/missing/error - `VisitStateView`; unavailable - "A visit can be marked as a no-show only once its time has started." (`:87`, also for cancelled/completed visits: CA-14); save error - inline.
Friction: none; "Undo no-show" reopens the visit for 15 minutes (WORK-06, 🔧 257c5232).
Copy issues: title "Didn't show up", button "Mark no-show", history "Missed without a message": three names for one thing.

### 4.11 No-show history  (Appointments/NoShow/NoShowHistory*)
Reached from: Appointment row; Booking request "history" link.
Purpose: see what counts against the client and give her another chance.
Next step shown: "Start the count again" (`NoShowHistoryContentView.swift:172`) - 🔧 7a0ba0c (CA-06)
Taps from Home / appointment / client: 3 / 1 / not from the profile (no row on the client record)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Forgive this one | marks the entry forgiven (`NoShowHistoryViewModel.forgive`); for a visit the server knows, `forgiveNoShow` goes through the outbound queue | yes | 🔧 39ef024f | the server count follows for link clients |
| Start the count again + confirm | count 0, online booking reopened on the server (`:33-40`, `:172`) | yes | 🔧 | 7a0ba0c; status note shows sent / waiting / failed / no phone (`:82`) |
| Pull to refresh | reload (`:91`) | yes | ✅ | |
States: empty - "No missed visits" (`:118`); error / save error - inline; done - "Online booking is open again. Count: 0." (`:76`).
Friction: reached only through a visit; the client profile has no way in (CLIENTS area).
Copy issues: none beyond 3.7.

### 2.12 Running late  (Appointments/RunningLate/)
Reached from: Appointment tile/link before and during the visit.
Purpose: tell the next clients she is late.
Next step shown: per-client "Open WhatsApp", then Done (`RunningLateContentView.swift:119, 139`) - ✅
Taps from Home / appointment / client: 2 / 1 / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| How late chips | delay (`:88`) | yes | ✅ | |
| Who to tell rows: Open WhatsApp | chat per client, row shows Opened (`:119-130`) | yes | ✅ | one tap per client |
| Long wait notice "Offer to reschedule if someone cannot stay" + Reschedule on each row | 3.4 Reschedule over the sheet | yes | 🔧 de45d471 | Once the delay is long, each client row has Reschedule (WORK-24) |
| Done / Close | dismiss | yes | ✅ | |
States: error - "We could not read today's appointments." (string `runningLate.error.load`); no next clients - check the empty list; no number - share fallback (`:70`).
Friction: none (Reschedule on each row once the delay is long, WORK-24, 🔧 de45d471).
Copy issues: none.

### 4.8 Treatment plan  (Appointments/SessionPlan/)
Reached from: the client record's menu "New treatment plan" and its plan cards (`Clients/Profile/ClientPlansSection.swift`), the Appointment's plan chip (D127), the visit details plan row (`Records/Visit/VisitPlanRow.swift`); routes `ClientsRoute.sessionPlan` / `AgendaRoute.sessionPlan(clientID:planID:)` - 🔧 15bdb651 (w4-plans, WORK-01)
Purpose: keep a series of sessions of one service with a client (how many, how far apart, her notes) and book the next one; an organizer, never a protocol (D62-9).
Next step shown: a new plan - "Save plan"; a running plan with the form saved - "Book session n" (New appointment with the plan's service, the plan and the day its interval gives); every session done - "Mark as finished"; ended - "Resume plan" - 🔧 15bdb651
Taps from Home / appointment / client: - / 1 (plan row) / 1 (plan card) or 2 (menu > New treatment plan)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Service (menu picker, "No service"), name (optional), sessions, time between sessions, sessions done before, notes (sealed), Remind me to rebook | draft (`SessionPlanFormFields.swift`) | yes | 🔧 | 15bdb651: the weeks start at the service's own follow-up interval when it has one; the app proposes no number of its own |
| Remind me to rebook | a due session with nothing booked becomes the client's return in To reach out (`SessionPlanRebook`, `FollowUpPlanner`, reason `planSessionDue`), "Book" opens New appointment in the plan | yes | 🔧 | 15bdb651; Home's queue count and Alerts read the same queue; the local "returns due" notification and the client list's "due" filter do not read plans yet |
| Timeline | done (completed bookings and finalized records linked to the plan, one visit once), booked, next, later ("Around 12 May") (`SessionPlanTimelineCard.swift`) | yes | 🔧 | 15bdb651: sessions done before the plan count first, with no date |
| Book session n | New appointment with service, plan and day (a past day opens today) | yes | 🔧 | 15bdb651 |
| ... menu: Mark as finished / Stop plan (confirmation) / Resume plan | stores the ending (`SessionPlanRules.ended/resumed`) | yes | 🔧 | 15bdb651: an ended plan sends no reminder and is not offered when booking; its visits stay |
States: loading / error - `VisitStateView` with Try again; missing plan - "Plan not found"; save error - inline with Dismiss; saved - "Saved" until the next edit; all done / ended - info notice with its one action.
Friction: Edit appointment cannot move a visit into or out of a plan (New appointment and the visit form can) (🔧 w5-japp1 ac80c307, FT-02: the same plan picker in Edit appointment); Export all (PRIV-04) lists the plans in `treatment_plans.csv` (🔧 w5-japp2 8d064a75, FT-02 rest), and the "due" filter and the returns-due alert read plans (cd6e9e02).
Copy issues: 15bdb651 ("Skin barrier repair" prompt replaced by "Legs, spring"; tr and ar titles without a clinical word); copywriter review pending (docs/agent-notes/w4-plans.md).

## Visit record flow

### 5.5 Visit form  (Treatment/, the root of the `fullScreenCover`)
Reached from: Appointment Register / Continue / Open (`AppointmentContentView.swift:338`); client profile Register visit; Home Register visit (client picker); Home / Alerts records owed; queue "Continue"; Visit details Continue / Add photo.
Purpose: write down the visit in seconds, photos included, and finalize it.
Next step shown: "Finalize" / "Save changes" (`Treatment/Steps/VisitFormStepView.swift`, bottom bar) - ✅ (VISIT-1, D129: the approved prototype's layout)
Taps from Home / appointment / client: 2 (Register visit, pick client) / 1 / 1
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Client in the bar: small face, name, allergy in coral on one line (`Shared/Client/ClientBarHeader.swift`, also the record's bar since D175) | About the client | yes | 🔧 D172 | the bar stays while she scrolls, so the allergy never leaves the screen; the big header and the thin header are gone |
| Service row, first on the line; with no service the page asks for it first, with Skip | `Treatment/Sheets/VisitServiceSheet.swift`: her services, the booking link and the day | yes | 🔧 D172 | same sheet; was a pill under the name (D163); not counted in "3/13" |
| Plan row, after the service | `Treatment/Sheets/VisitPlanSheet.swift` | yes | 🔧 D172 | same sheet; was a pill (D163) |
| "Draft saved at 16:42" in a pill under the bar for two seconds after each save (`Support/VisitSavedPill.swift`); Try again above the bottom bar only when a save failed | retry (`Treatment/Form/VisitNotSavedLine.swift`, words from `Support/VisitAutosaveText.swift`) | yes | 🔧 D172 | was a fixed line under the title (W8, D140c); the time is on the iPhone's clock (D129f); a failed save shows only above the bottom bar (D125) |
| Locked: action line "This record is locked" · Open visit details | Visit details | yes | 🔧 VISIT-1 | level 2 `ActionLine` (D125), WORK-26 kept |
| Dictate link, Repeat card, ⋯ menu (Dictate, Repeat, Choose what to repeat, Delete draft) | voice path (hidden in Release, D53) / one touch copies the last visit into the empty fields only, with Undo / `ReuseVisitSheet` | yes | 🔧 D163 | |
| Before and After tiles, the others in the grid, Gallery link | 5.8 Camera / system picker; tile menu: Type / Who can see it / Delete photo | yes | 🔧 D163 | |
| "Before you start": the service's consent first, then consents never signed or signed in an older version, each with Sign here and Send; the health form when missing or older than 6 months, with Ask by link (`Treatment/Steps/VisitSignHereCard.swift` → `Shared/BeforeVisit/BeforeVisitCareCard.swift`) | client mode on that consent (F9e), filed at Sign; Send / Ask by link: the form's send sheet (her WhatsApp) | yes | 🔧 P4 D243, P8 D246 D247 | a suggestion only, never blocks Finalize; without Pro the plan (D242); the appointment shows the same card under its timeline (TreatmentFlowUITests, BeforeVisitUITests) |
| What now: "Ask for follow-up photos" (`Components/SavedStepsLine.swift`) | a day (3, 7, 14, 30) → To send on that day, "Follow-up photos · service" → the form's send sheet | yes | 🔧 P8 D248 | only with a form that asks for photos; the plan is sealed in her vault |
| The line: one row per field, one open at a time; "Last time: ... Use" on an empty field; New field and More fields as its last rows | draft; "New option" is for this visit, "Save to suggestions" once under it (D297) | yes | 🔧 D163 | options are lists with a check; words have a writing page with Previous and Next |
| Row "How it went": result, then what happened, how strong and follow-up after Reaction (`Line/VisitResultPanel.swift`) | draft; with a severity the reaction note is made when the visit is saved | yes | 🔧 D163 | "Not recorded" rule kept (WORK-26) |
| Row "Come back in": intervals, the service default, a date, No return visit | return date in To reach out, This week and Home | yes | 🔧 D163 | `VisitReturnChoices`; WORK-02 kept |
| Bar: how many are filled and the next empty field, and Finalize, in one row; a finalized record has only Save changes, full width | opens the next field / finalize, push 5.6 Saved | yes | 🔧 D172 | what is missing in amber words in the bar and on its row (D163) |
| Close | autosave; draft: Keep draft / Delete draft / Keep writing (`Treatment/TreatmentFlowHost.swift`) | yes | 🔧 VISIT-1 | "Keep writing" was not drawn: the popover drops a cancel-role button; now a plain button. Delete draft asks again with the kit's removal question (D129k); UI test `testClosingOffersKeepWriting` covers both |
| Locked: Done | close | yes | ✅ | |
States: loading - skeleton; error - "We could not open this record. Try again." + retry; missing client - message + Close (`Treatment/Components/TreatmentFlowStateView.swift`); empty finalize - "nothing to save" line; autosave failed - the draft line with Try again; offline - local only, fine.
Friction: from Home "Register visit" still needs a client pick, and the picker has no "New client" for a walk-in (RT-09, `Shared/ClientRecord/ClientPickerSheet.swift`, mapped in the Home pass).
Copy issues: brand written "Bello" in camera texts ("Bello needs the camera", "Saved only in Bello") - the product is Bello Hub; `visitForm.leave.message` "finish it later from the client's record or from Home" while the queue reason says "you chose Finish later" (`followUpQueue.reason.unfinished`).

### 5.4 Review (dictation)  (Treatment/Steps/ReviewStepView.swift)
"Check what I understood": a line of rows, each with Use (chosen to start) / Don't use as a list with a check, the footnote "Organized on this iPhone…", and "Add to record", which puts what she uses into the form as a draft (D129d). 🔧 D163 (R10).

### 5.8 Camera  (Treatment/Steps/Camera/CameraStepView.swift)
Reached from: visit form Take photo (every Add photo of a visit opens the form first), as a full-screen cover, portrait only (D140a).
Purpose: a framed before/after photo kept only in the app.
Layout: the 3:4 picture at full width, never smaller at any size; small controls in its corners, the shutter under it (D143, CAM-1). UI test `CameraUITests/testThePictureNeverShrinks`.
Next step shown: the round shutter, then "Save photo" / "Retake" - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Before / After / Progress (menu in the bar; chosen by the app) | the kind of this photo; the previous photo and the light follow it | yes | 🔧 CAM-1 | on the review it shows large with Change |
| Flash | on or off | yes | ✅ | |
| Show previous photo + Intensity | the last photo over the picture | yes | 🔧 CAM-1 | over the picture, always on screen |
| Last photo of this visit | the photo viewer | yes | 🔧 CAM-1 | |
| Gallery | the system picker, then the review | yes | 🔧 CAM-1 | |
| 2x (iPhones with a sharp 2x) | zoom | yes | 🔧 CAM-2 | hidden while the Before's zoom is held |
| ✕ Close | back to the form, as it was | yes | 🔧 VISIT-2 | the cover's own close (was the navigation back) |
| Who can see this photo (menu row) | visibility, every choice always | yes | 🔧 D143m | No consent asked; starts as Only me |
| Denied: Open Settings / Back | Settings / form (`:207-213`) | yes | 🔧 | RT-13 w5-japp1 daed268c: the permission is read again when she comes back; Open Settings saves the visit first and the text says it stays as a draft even if Bello Hub restarts |
| No camera: message | form back | yes | ✅ | |
States: as above. Copy issues: "Bello" brand (see 5.5).

### 5.6 Saved  (Treatment/Steps/SavedStepView.swift)
Reached from: Finalize.
Purpose: close the visit's loop: the record is safe; book the return; tell the client how to care; close the booking.
Next step shown: the first step of "What's next" has the orange dot (`SavedNextSteps.current`); the recap is folded; the bar has Open and Done (D163, S1) - ✅
Taps from Home / appointment / client: - / - / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Create a before and after post (a visit with both photos; the last step) | `PhotoPostView` | yes | 🔧 D163 | "Saved" when the post went to Photos |
| Send aftercare and check-in (a visit with a booking) | 3.6 on the Aftercare reply with the service's text and the check-in link | yes | 🔧 D163 | says "Chat opened": the app cannot know that it was sent (D14) |
| Book return visit ("In 4 weeks · Dec 27"; the first step) | 3.1 with the service and a rounded date | yes | 🔧 D163 | a check once the client has an appointment ahead |
| Card "16:00 appointment" with "Mark as completed" | completes the booking; failure: Try again in the card; success: the toast, the card goes | yes | 🔧 D163 | was a row |
| After a reaction: Log a reaction / Remind me tomorrow to talk to <name> | Incident sheet / a reminder tomorrow morning; both say Done after | yes | 🔧 D163 | RT-14 kept |
| Folded summary; Open in the bar | Visit details inside the flow | yes | 🔧 D163 | opening the form again from there nests a full-screen flow (RT-15) |
| Done | closes the flow | yes | ✅ | |
States: booking completion error as a card under its row.
Friction: none new; the one-screen close-out the audit ranked first is now the Next steps rows.

### Visit details (as reached from the flow)  (Records/Visit/)
Mapped fully in `clients.md`; here only what the flow needs. Menu: Set visit day, Log a reaction (was Note an incident), Link to an appointment (🔧 f9afbbf), Add correction (`Records/Visit/VisitDetailContentView.swift:193-210`); Continue record / Complete information / Use as base (`:134-158`); Change history inline (`:170-190`, the record trail; 4.7 RecordHistory stays a DEBUG route). Photo tiles open the photo viewer: full screen, zoom, share any photo with the permission box (D143m), who can see it (RT-06, WORK-11, 🔧 cf18835d). Incident rows open Incident detail (RT-07, WORK-03, 🔧 d7eba0d).

### 4.9 Log a reaction  (Records/Incident/)
Reached from: Visit details menu and its "Log a reaction" button; client profile menu (CLI-25: one label).
Purpose: a neutral, dated note of what the client reported or she saw, and the follow-up.
Next step shown: "Save to record", then "Book a check visit" / "Done" (`Records/Incident/IncidentContentView.swift:168, 195-206`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Line: what happened, how strong, area, what you did as lists with a check | draft | yes | 🔧 D163 | Nothing starts chosen; the orange dot is on what is still needed (`IncidentRules.next`) |
| Visit picker | links the visit (`:136`) | yes | ✅ | |
| Notes | draft (`:78`) | yes | ✅ | they go into the client's export copy, record notes do not (RT-15) |
| Follow up with the client "Reminds you to check in tomorrow" (on by default) | reminder tomorrow morning, or "To follow up" on the record | yes | 🔧 d7eba0d | With notifications allowed it sets a check-in reminder for tomorrow morning; without them the note is marked "To follow up" (RT-07, WORK-03) |
| Save to record | saved (`:168`) | yes | ✅ | |
| Book a check visit | 3.1 with Check after a reaction and the visit's service (`:195-203`) | yes | 🔧 | d7cbba0 |
| Done | dismiss | yes | ✅ | |
States: error / save error inline; saved - seal and message.
Friction: no way to open, finish or mark followed up an incident later.
Copy issues: three names - "Log a reaction" (title), "Note an incident" (button), "Incidents" (section); `incident.lockNote` "locks 24 hours after... After that it cannot be edited" vs `incident.saved.message` "It cannot be edited" (and no edit exists at all).

## Follow-ups

### 2.7 To reach out  (FollowUps/)
Reached from: Home "To reach out" and counts; This week "haven't returned" (`AgendaRoute.winBack`); birthday and reminders-ready notifications (T1: `followUps(.birthdays)`, `followUps(.reminders)`).
Purpose: everyone she should contact today, why, and the ready message.
Next step shown: per card the main action ("Send reminder", "Continue", "Check in", "Message", "Send wishes") (`FollowUps/Support/FollowUpAction.swift:47-55`) - ✅
Taps from Home / appointment / client: 1 / - / -
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Booking requests line | Alerts tab (`FollowUpsContentView.swift:96`) | yes | ✅ | |
| Filter menu in the bar (All, Reminders, After visits, Returns, Not back, Birthdays) | filter (`FilterMenu`) | yes | 🔧 D162 | was a row of chips; the list is in families |
| Reminder: Send reminder | 3.6 Message for the visit (`FollowUpAction.swift:17-18`) | yes | ✅ | |
| After visit: Check in | 3.6 Message, aftercare reply preselected (`Appointments/Support/MessageSuggestion.swift:16`) | yes | 🔧 cd6e9e02 | the button says "Check in", the message chosen is "Aftercare" (BS-06); 🔧 ded76e96 put the service's own aftercare text in that reply; cd6e9e02 the queue's Check in opens with the aftercare reply picked (wave 5 FT-11) |
| Unfinished visit: Continue | visit form of the draft (`FollowUpAction.swift:19-23`) | yes | ✅ | |
| Return due / Not back: Message | client message sheet, follow-up or win-back (`:24-30`) | yes | ✅ | |
| Return due / Not back: Book | 3.1 with the client only (`FollowUpsContentView.swift:128`) | partly | 🔧 c3720f4b | the service that is due is known (`item.serviceName`) but not passed; she picks it again (w4-work: the service of the last visit is chosen) |
| Birthday: Send wishes | client message sheet (`:31-32`) | yes | ✅ | |
| I sent it | marks delivery, then a toast (`FollowUps/Rows/FollowUpRow.swift:78`) | yes | 🔧 w5-ts3 | the seal is gone: "Marked as sent" only after the mark is kept, with Undo for the queue's own messages; a reminder that cannot be marked is a problem toast with Try again (C27, C28) |
| ... menu: Mark as done / Later (one week) / Dismiss | (`FollowUpRow.swift:94-99`) | yes | 🔧 w5-ts3 | "Set aside" and "Removed from the list" toasts with Undo; "Marked as done" or a problem toast (C29, C30, C32) |
| Set aside: Bring back | restores (`FollowUpRow.swift:61`) | yes | ✅ | |
| Pull to refresh | (`:54`) | yes | ✅ | |
States: loading / error - `ScreenStateView` with retry (`:36`); empty - "No follow-ups due" (`:39`); filter empty - "Nobody here right now." (`:75`); save error - a problem toast (w5-ts3); chats or notes not read - an `ErrorNotice` with Try again (C33).
Friction and gaps (what never reaches the queue): the record's "Come back in N weeks" (RT-04); visits written without a booking (walk-ins) never count as a last visit (`FollowUpPlanner.swift:71-73` reads completed bookings only); incident follow-ups (RT-07); treatment plan "Remind me to rebook" (CA-02, 🔧 15bdb651: a plan's session due is a return); "Not back" is a fixed 60 days for every service (`FollowUpPlanner.swift:12`), so a 12-week service shows as "Not back" before its return is due.
Copy issues: `followUps.empty.message` speaks only of return dates although the queue also holds reminders and birthdays; `followUpQueue.reason.unfinished` "you chose Finish later" (no such button); "To reach out" (title) vs "follow-ups" (empty state). Status 2026-11-26 (w5-c0): reason.unfinished fixed ("the record is unfinished", 3df5d844); the empty state is drafted for the copywriter (docs/agent-notes/w5-c0.md CP-04).

## Backlog items

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| WORK-01 | Treatment plan | A treatment plan cannot be created anywhere, visits never link to it, progress stays at session 1 and "Remind me to rebook" is read by nothing (CA-02); add Create plan on the client and "part of plan" on New appointment | P1 | 🔧 15bdb651 (w4-plans: create from the record, link on New appointment and the visit form, progress, Book session n, rebook reminder in the queue, finish / stop / resume, one-client export) | docs/flows/daily-work.md |
| WORK-02 | Visit form, queue | "Come back in N weeks" is stored as text and feeds nothing; walk-in records never count as a last visit (RT-04) | P1 | 🔧 f6d1bdc | docs/flows/daily-work.md |
| WORK-03 | Incident | "Follow up with the client - Reminds you to check in tomorrow" does nothing; incident rows cannot be opened; chips start prefilled with symptoms (RT-07) | P1 | 🔧 30a3fdc, d7eba0d (follow-up reminder and toggle, incident rows open Incident detail) | docs/flows/daily-work.md |
| WORK-04 | Saved step | No "Send aftercare" after finalizing (RT-03), the service aftercare text never reaches a message (BS-06), and a reaction offers neither Log a reaction nor Book a check visit (RT-14) | P1 | 🔧 ded76e96 (stale: fixed in wave 3 by flow/w3-work; Saved offers Send aftercare with the service text, Log a reaction, Book a check visit); check-in link before the booked end: JOURNEY-13 | docs/flows/daily-work.md |
| WORK-05 | New appointment | "No active services. Switch one on in Services." has no link: the sheet is a dead end for a new professional | P1 | 🔧 dadc9ba | docs/flows/daily-work.md |
| WORK-06 | Appointment | A cancelled or no-show visit offers only Message: no "Book a new time", no undo of a mistaken no-show or Mark completed (CA-12) | P1 | 🔧 257c523, 137daf04 (an undo after its 15 minutes says so); link-visit undo via w3-server restoreBookingByOwner / unmark | docs/flows/daily-work.md |
| WORK-07 | Appointment | Service, add-ons, guests and the private note cannot be edited after booking; the note card has no writer (CA-10) | P2 | 🔧 8c0b498, c3003e87 (add-ons and guests), merge of w3-server (link visits through updateBookingByOwner) | docs/flows/daily-work.md |
| WORK-08 | Appointment | No "She confirmed" for a yes on WhatsApp; the visit says "No answer yet" forever (CA-13) | P2 | 🔧 a4b9005 (server + queue) + flow-work button | docs/flows/daily-work.md |
| WORK-09 | Cancel, Block time | Done screens never offer the freed time to the waitlist; Cancel has no "Reschedule instead" and no private reason (CA-09) | P2 | 🔧 0002ccc6 (Cancel: private reason, Reschedule instead, freed time to the waitlist); Block time done: c6736a2e | docs/flows/daily-work.md |
| WORK-10 | Visit form | Closing a finalized record whose last edit failed loses it silently (RT-05) | P2 | 🔧 6f019cc8 | docs/flows/daily-work.md |
| WORK-11 | Visit details | Photo tiles cannot be opened, shared or re-classified after a consent (RT-06) | P2 | 🔧 cf18835d (the photo viewer of CLI-09 from Visit details) | docs/flows/daily-work.md |
| WORK-12 | Calendar | Coming back from a visit reloads the week behind a skeleton (stopListening on disappear) (CA-12) | P2 | 🔧 55dde35f | docs/flows/daily-work.md |
| WORK-13 | Calendar | Blocks cannot be edited or listed, only removed from the Day view; no range for a holiday longer than 14 days | P2 | 🔧 9a340801 | docs/flows/daily-work.md |
| WORK-14 | Block time | "Cancel and invite to rebook" is the default choice; messaging N cancelled clients is N sheets | P2 | 🔧 c6736a2e | docs/flows/daily-work.md |
| WORK-15 | Pre-visit checks | "No health form", "No consent", "No patch test" lines (Appointment, Before you start, New appointment warnings) are text only: add Send the form / Record consent / Message her (CA-12) | P2 | partly 🔧 6346e625, e8d5f1b7 (No consent / No patch test open the health step on Appointment and Before you start); left: the New appointment warnings (`Calendar/Shared/SchedulingWarningsView.swift`) still show them as text only (wave 5 AL-02) | docs/flows/daily-work.md |
| WORK-16 | Queue | "Book" from a return due or not back drops the service that is due | P2 | 🔧 c3720f4b | docs/flows/daily-work.md |
| WORK-17 | Before you start | The service's "Remind me to take before and after photos" never shows (BS-05) | P2 | 🔧 b39df6d8 | docs/flows/daily-work.md |
| WORK-18 | New appointment | No repeat for a series ("every 4 weeks, 6 times"); each session booked one by one | P2 | decided: only through treatment plans (D62-9, no repeat engine); 🔧 15bdb651 ("Book session n" from the plan with its day prefilled, and the rebook reminder) | docs/flows/daily-work.md |
| WORK-19 | Visit form | Saving a quick answer or product for reuse fails silently (RT-12) | P2 | 🔧 2df2165d | docs/flows/daily-work.md |
| WORK-20 | Calendar | A visit with a sync problem or a refused move has no badge on its block (CA-08 rest) | P3 | 🔧 4133ff9f | docs/flows/daily-work.md |
| WORK-21 | This week | Day rows and tiles are inert, the numbers do not reload after booking, only the current week, no waitlist tile (CA-12) | P3 | 🔧 d1db8d03 | docs/flows/daily-work.md |
| WORK-22 | Reschedule | Occupied time shows a disabled "Choose another time"; done says "Back to calendar" from the appointment; message toggle says WhatsApp without a number (CA-14) | P3 | 🔧 c2afa701 | docs/flows/daily-work.md |
| WORK-23 | No-show | Done has no "Open history" or "Book a new time"; "only once its time has started" shown for closed visits (CA-14) | P3 | 🔧 1aa77ae5 | docs/flows/daily-work.md |
| WORK-24 | Running late | "Offer to reschedule if someone cannot stay" has no Reschedule button | P3 | 🔧 de45d471 | docs/flows/daily-work.md |
| WORK-25 | Calendar | Empty day and closed day notices have no action; the empty-week strings are unused | P3 | 🔧 45baff5d (Add an appointment on an empty or closed day and an empty week; calendar.empty.* removed) | docs/flows/daily-work.md |
| WORK-26 | Visit form | Locked notice tells her to correct from Visit details with no button; unchosen result saved as Neutral (RT-15) | P3 | 🔧 30a3fdc, a1413d90 (Open visit details under the locked notice) | docs/flows/daily-work.md |
| WORK-27 | Queue | "Not back" is 60 days for every service, before a long service's return is due | P3 | 🔧 c7bd8a8d (later of 60 days and the return interval + 30 days) | docs/flows/daily-work.md |
| WORK-28 | Copy | For the copywriter: "inside the free window" in late-cancel notices (says the opposite), "Bello" brand in camera texts, "Finish later" in the queue reason, no-show named three ways, incident named three ways, "booking site" vs "booking page", one verb for writing the record | P2 | 🔧 d348c108 (copywriter pass) | docs/flows/daily-work.md |

## Not covered
- Home, Alerts, the client picker sheet and the notification centre (the later pass of this file).
- Voice path steps 5.1 to 5.4 (deferred, D53) beyond confirming they are hidden in Release.
- Visit details, Organize photos, Compare and Export in depth (`clients.md`).
- Waitlist, booking and reschedule requests (Inbox), except where Cancel and Block time should hand off to them.
- Visual checks: Dynamic Type layouts, dark mode, VoiceOver order, contrast; nothing was run (read-only pass).
- DST and time-zone edge cases of the calendar and slot engine; the server side of link-visit moves and cancels.
