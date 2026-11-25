# Audit: Calendar and appointments (flow completeness)

Scope: iOS Screens/Calendar (Day, Week, WeekGlance, NewAppointment, BlockTime, Reschedule, Shared, Support), Screens/Appointments (detail, BeforeYouStart, Cancel, Message, NoShow, RunningLate, SessionPlan), Managers Agenda/Calendar/Booking/Sync/Messaging, the manual-booking registration chain (ClientLinkService, OutboundQueue, InboxServices) and the server use cases it calls. Method: read-only code tracing, done 2026-11-25 on main (fc50aa8). Confidence: confirmed means the path was traced in code.

## 1. Flow map (condensed)

| Screen | Element | Destination or effect | Purpose reached? |
|---|---|---|---|
| Calendar 2.3 | toolbar + / hour tap / week-column tap / "Add" row | NewAppointment sheet (CalendarContentView.swift:156-236) | yes |
| Calendar | visit block / row | AppointmentView push (VisitBlock.swift:27) | yes |
| Calendar | visit context menu Reschedule/Cancel | sheets, **shown for every status** (VisitBlock.swift:47-51) | partial (see CA-01) |
| Calendar | sparkle | WeekGlance push | yes |
| Calendar | ... menu > Block time | BlockTime sheet | yes |
| Calendar | tap a blocked band | remove confirmation only (DayTimelineView.swift:97) | partial: no edit |
| Calendar | free time, waitlist, link-booking banner (spec 2.3) | not present | no |
| Calendar | empty week | no message (selectedWeekIsEmpty unused, CalendarViewModel.swift:115) | partial |
| NewAppointment 3.1 | client, type, service, add-ons, guests, time, warnings | saved, shown in calendar, published via vault change stream (VaultPublishingSource.swift:79), registered on server (NewAppointmentViewModel.swift:234) | yes, with gaps CA-04/06/10/11 |
| NewAppointment | "No active services" | text only, no link (NewAppointmentContent.swift:146) | no |
| NewAppointment | Block time instead | BlockTime sheet | yes |
| Booking confirmation | WhatsApp / SMS / Share / Done | message opened and logged; ShareLink is not logged | yes |
| Appointment 3.2 | client header | ClientRecordScreen | yes |
| Appointment | Before you start / Message / Running late / Reschedule / No-show / Cancel | sheets (AppointmentContentView.swift:317) | yes |
| Appointment | Mark completed | completed, then "Register now / Later" | yes |
| Appointment | Register / continue / open record | treatment flow with appointment context (AppointmentViewModel.swift:68) | yes, but not before the start time (CA-05) |
| Appointment | manual sync failed: Retry | queue retry (AppointmentContentView.swift:186) | partial (CA-03) |
| Appointment | session plan row / no-show history row | push; plan row only when a plan exists | partial (CA-02) |
| Appointment | reminder: "I sent it" / "Remind again" | stored / message sheet | partial: no "client confirmed" (CA-13) |
| BeforeYouStart 3.3 | Health link, plan link, last visit, Mark completed | yes; **no register/start button**; complete only once the visit has started | partial |
| Reschedule 3.4 | day, time, confirm, message toggle, done | moved; message offered as a button | yes (CA-01, CA-08) |
| Cancel 3.5 | who, notice, message, confirm | cancelled, message opened; no reason, no waitlist offer | partial (CA-09) |
| MessageClient 3.6 | reply, open, edit templates | opened in chat, logged, reminder marked | yes |
| NoShowMark 3.7 | counts/excused, change rule, note, confirm | marked, server told for link visits; done screen has no history link | yes |
| NoShowHistory 4.11 | forgive, allow online booking again | local only (CA-07) | no for the reset |
| RunningLate 2.12 | delay, tell per client, done | chats opened | yes |
| SessionPlan 4.8 | form, save, start new | saved; progress never advances; remind toggle unused | no (CA-02) |
| BlockTime 6.6 | days, scope, reason, visits choice, save, done message | blocks saved, visits cancelled; message opens the generic sheet; no waitlist | partial |
| WeekGlance 2.6 | win-back tile, open slot to NewAppointment | yes; no refresh after booking; day rows inert; no waitlist tile | partial (CA-12) |

## 2. Findings (most severe first)

### CALENDAR-APPOINTMENTS-01 · P1 · Reschedule (and the calendar menu) brings completed and no-show visits back to "booked"
- Evidence: VisitBlock.swift:47-51 and VisitListRow offer Reschedule and Cancel on every visit. No-show and completed visits stay on the calendar (CalendarDayLayout.swift:92-94). RescheduleViewModel has no status guard (canConfirm, RescheduleViewModel.swift:107; loadAsync :120). AppointmentTransitions.rescheduled sets status = .booked (AppointmentTransitions.swift:19). For a link visit, LinkVisitChange.moved goes to the server (LinkVisitChange.swift:40), which answers BOOKING_NOT_ACTIVE. Cancel is guarded (CancelAppointmentViewModel.swift:58), but the menu still offers it and leads to "can no longer be cancelled".
- Impact: she long-presses yesterday's completed visit and taps Reschedule. The visit becomes "booked" in the future, drops out of follow-ups and plan progress, and its record link is now attached to a booking that has not happened yet. A no-show "rescheduled" this way also leaves the client's no-show count.
- Fix: guard RescheduleViewModel with status.holdsTime (show a "closed" notice, as Cancel does). Build the context menu from AppointmentActionRules.layout (only the actions the visit allows). Add a holdsTime precondition in AppointmentService.reschedule and cancel. Size S.

### CALENDAR-APPOINTMENTS-02 · P1 · The session plan feature cannot be started, and its progress never advances
- Evidence: `sessionPlanID` is never set in production code; it appears only in fixtures (AppointmentFixtures.swift:44, ClientsFixtures.swift:70). Progress counts only completed visits with that id (SessionPlanProgress.swift:37). Every entry to SessionPlanView requires a plan that already exists (AppointmentContentView.swift:264, BeforeYouStartContentView.swift:88). The client profile card cannot be tapped, and its comment "until it exists" is out of date (SessionPlanCard.swift:8-9). `remindToRebook` is stored but nothing reads it (only SessionPlanDraft and SessionPlanRules use it).
- Impact: a professional who sells "6 sessions every 4 weeks" has no way to create the plan. A seeded or old plan would stay at "session 1 of 6" forever.
- Fix: add a "Treatment plan" entry on the client profile (make SessionPlanCard a link, plus "Create plan" when there is none) and on Appointment/BeforeYouStart. Link visits to the plan: AgendaSheet.newAppointment gains sessionPlanID/serviceID, NewAppointment offers "Part of plan X", AppointmentBuilder sets it. Alternatively, mark a completed visit of the plan's service as part of the open plan. Wire remindToRebook into FollowUpPlanner and the treatment "next session" step. Size M.

### CALENDAR-APPOINTMENTS-03 · P1 · A manual visit by a professional with no booking page (or a client with no phone) gets a permanent "Not on the booking site" warning whose Retry can never work
- Evidence: NewAppointmentViewModel.swift:234-257 always calls registerManualBooking when ClientLinkService exists, and it always does (environment). The server throws NOT_FOUND when there is no slug or profile (registerManualBooking.ts:51-54), and its contract requires an E164 phone (contracts/owner.ts:162-166, client sends `phoneE164 ?? ""`, ClientLinkService.swift:73). Both map to .rejected (RemoteBookingRepository.swift:89), then markManualBookingIssue(.failed). Retry re-enqueues, fails the same way and marks it failed again (InboxServices.swift:85-97). The message says "Check your account, then try again".
- Impact: a professional who uses BelloHub only as an agenda (never published) sees an alarming warning on every appointment she creates. A client imported without a phone gets the same warning, and no action ever clears it.
- Fix: skip registration (no warning) when the booking page is not published (BookingSetupService/PublishingService state) or the client has no phone. Map notFound to a distinct "not published" outcome. For a missing phone, show "Add a phone to give her a personal link" with a link to ClientEdit. Size S-M.

### CALENDAR-APPOINTMENTS-04 · P1 · Visits whose time has passed are never surfaced for closing, and follow-ups depend on closing them
- Evidence: there is no auto-close and no "visits to close" list (Home/Alerts digest: AgendaDigest.swift:66-73 takes only holdsTime visits that end after now). RecordPending lists only .completed visits (RecordPending.swift:53). FollowUpPlanner uses only .completed for the last visit (FollowUpPlanner.swift:71). Finalizing a record does not complete the booking (no complete() call outside AppointmentViewModel.swift:144 and BeforeYouStart).
- Impact: she finishes her day, writes the records and never taps "Mark completed". Those clients then show up as "haven't returned", their follow-ups never come due, plan progress never moves, and the visits stay "booked" in the calendar.
- Fix: add a "To close" card on Home and in Alerts listing past booked visits, with Completed and No-show buttons. Offer "Also mark the booking completed" when a record linked to a past or in-progress appointment is finalized. Possibly auto-close after N days when a finalized record exists. Size M. Owner decision on auto-close.

### CALENDAR-APPOINTMENTS-05 · P1 · She cannot start the visit record before the booked start time
- Evidence: before startsAt, with no record, the quick actions are only [.message, .runningLate] (AppointmentActionRules.swift:25-27). BeforeYouStart has no register or start button, and Mark completed shows only after the start (BeforeYouStartContentView.swift:112, canComplete). Spec 3.3 says "Vai para Tx-1-Register".
- Impact: the client arrives 10 minutes early. The professional opens the visit and "Before you start" but cannot begin the record or take the "before" photos from the appointment. Starting from the client profile creates a record that may not be linked to the appointment.
- Fix: add documentAction (.registerVisit) to the pre-start quick actions, for example from 30 minutes before or always, and a "Start visit" primary button on BeforeYouStart that opens visitFlowRequest. Size S.

### CALENDAR-APPOINTMENTS-06 · P1 · "Allow online booking again" on No-show history never reaches the server
- Evidence: NoShowHistoryViewModel.resetCountAsync saves only the local client (NoShowHistoryViewModel.swift:110-125). Only BookingRequestViewModel enqueues resetNoShowCount (BookingRequestViewModel.swift:161). setOnlineBookingStopped exists in the repository and on the server but is never called (RemoteBookingRepository.swift:45). The server pauses online booking or requires approval at the limit (lib/rules.ts:157,179).
- Impact: the screen says "Online booking is open again", but the client still cannot book online (or lands in approval).
- Fix: in resetCountAsync, call BookingSyncService.resetNoShowCount(phone:) (inject it), and send setOnlineBookingStopped when the client's stop flag changes (clients area). Size S.

### CALENDAR-APPOINTMENTS-07 · P1 (likely) · A move of a link visit that the server refuses is silently undone after she already told the client
- Evidence: moveBookingByOwner throws CONFLICT when the time is occupied (moveBookingByOwner.ts:49-50). The queue drops the action and BookingSyncService re-syncs without lastFailure (BookingSyncService.swift:305-310). BookingImporter.apply overwrites startsAt with the server's time (BookingImporter.swift:153). The Reschedule screen already said "Moved" and offered the message.
- Impact: a web client takes 15:00 while she is offline. She moves Ana there and messages her. On the next sync Ana's visit jumps back with no notice, and two people expect the same time.
- Fix: when a move is refused, mark the visit (reuse ManualBookingSyncIssue or add moveRefused) and show an inline notice with Reschedule on the detail and a badge in the calendar. Size M.

### CALENDAR-APPOINTMENTS-08 · P2 · Sync problems are invisible outside the visit detail
- Evidence: manualBookingSyncIssue is read only in AppointmentContentView.swift:80. The calendar blocks, Home and Alerts do not show it.
- Fix: add a warning badge in VisitBlock/VisitListRow and an Alerts card listing visits that need attention. Size S.

### CALENDAR-APPOINTMENTS-09 · P2 · Cancel and Block time never offer the freed time to the waitlist, and Cancel has no reason
- Evidence: Waitlist can be reached only from Alerts (AlertsContentView.swift:147). The Cancel done screen offers only Done (CancelAppointmentContentView.swift:205-222), and BlockTimeDoneView has only Back. Spec 3.5 and 6.6 ask for "Offer the time to the waitlist / Open waitlist" and a reason. The calendar spec's free time leading to the waitlist (2.3) is also missing.
- Fix: on the done screens, push AgendaRoute.waitlist (or call offerWaitlistSlot with the freed slot) when waitingCount > 0. Add an optional private reason field. Size M.

### CALENDAR-APPOINTMENTS-10 · P2 · An appointment cannot be edited: service, add-ons, guests, client and note are fixed after booking; the private note cannot be written at all
- Evidence: AppointmentService has no edit method (AppointmentService.swift:51-136). privateNote is shown (AppointmentExtrasCard.swift:27) but nothing sets it (no writer in Screens or Managers).
- Impact: the client asks to add an add-on, so the professional must cancel and rebook (counts a move, sends messages).
- Fix: an "Edit" action reusing NewAppointment in edit mode, with the duration re-checked against conflicts. Add the note field. For link visits, a server update (moveBookingByOwner with the offer, or a new owner update). Size L (server dependency).

### CALENDAR-APPOINTMENTS-11 · P2 · Hand-offs into New appointment drop context
- Evidence: AgendaSheet.newAppointment carries only clientID and startsAt (AgendaSheet.swift:12). Treatment "Book next" (SavedStepView.swift:53) loses the service, so it defaults to services.first (NewAppointmentViewModel.swift:191), and loses the plan. Incident "Book a check visit" (IncidentContentView.swift:195) does not set visitType .reactionCheck or the linked visit (spec 4.9).
- Fix: extend the case with serviceID, visitType, linkedAppointmentID and sessionPlanID, and pre-select them in NewAppointmentViewModel. Size S.

### CALENDAR-APPOINTMENTS-12 · P2 · Smaller dead ends and missing refreshes
- NewAppointment with no services: "Switch one on in Services" but no link (NewAppointmentContent.swift:146). Add a NavigationLink to Services.
- Scheduling warnings ("Review her health form", "Message her to arrange a patch test") are text only. Spec 3.1 sends these to ClientHealth and MessageClient. Add action buttons (SchedulingWarningsView).
- WeekGlance does not reload after a booking made from an open slot (WeekGlanceContent.swift:138, no onChange). Its day rows do not open the day, and there is no waitlist tile (spec 2.6).
- Blocks can only be removed, not edited, and only from the day view (DayTimelineView.swift:97).
- The calendar stops listening on every push and then reloads behind a skeleton when she comes back (CalendarContentView.swift:55-56, stopListening clears data).
- There is no undo for a mistaken "Mark completed" or cancel. The no-show "forgive" option exists, but there is no way to revert a no-show to booked or completed.

### CALENDAR-APPOINTMENTS-13 · P2 · The professional cannot record "the client confirmed" herself
- Evidence: status .confirmed and clientConfirmedAt come only from the server import (BookingImporter.swift:176, BookingSyncService.swift:322). The reminder row offers only "I sent it" and "Remind again" (AppointmentContentView.swift:231-249).
- Impact: Ana replies "yes" on WhatsApp, but the visit shows "No reply yet" forever.
- Fix: add a "She confirmed" action that sets clientConfirmedAt and status .confirmed locally (for manual visits; for link visits, optionally a server write). Size S.

### CALENDAR-APPOINTMENTS-14 · P3 · Consistency
- Reschedule: with occupied time, the button says "Choose another time" but is disabled (RescheduleContent.swift:190-197). NewAppointment's equivalent scrolls to the time section.
- The Reschedule and Cancel message toggles say "on WhatsApp" even when the client has no number.
- The Reschedule done screen has no "Open appointment" (spec 3.4). The NoShow done screen has no "Open history" (spec 3.7).
- noShowMark.unavailable says "only once its time has started" even for cancelled or completed visits.
- The cancel policy for link visits uses today's policy, not the booking snapshot (CancelAppointmentViewModel.swift:112; the D47 comment covers manual visits only). Likely.
- There is no drag to move in the timeline. This is an improvement, not a bug.

### Cross-boundary (other areas, seen while tracing)
- Tapping any notification, push or local (for example the "Upcoming appointment" reminder), only posts a sync event. `wasOpened` is never consumed (PushEvent.swift:24, AppDelegate.swift:58-64), so it never opens the appointment or BeforeYouStart.
- There is no way to open the Calendar tab on a given day from another screen (MainNavigation has only the tab, MainNavigation.swift:15). Spec "Open calendar" and "Back to calendar" buttons (BookingRequest, RescheduleRequest, Waitlist, RunningLate) cannot work.
- The client-edit "stop online booking" toggle is local only (setOnlineBookingStopped is never called).

### F01-F05 check (b53fa2f..627ed06)
- F01: holds. NewAppointment canBook excludes occupied time and re-checks before saving (NewAppointmentViewModel.swift:149-214). Reschedule canConfirm excludes it. The server registration and owner move check occupancy.
- F02: holds. linkManualBooking keeps the same UUID (NewAppointmentViewModel.swift:243-244; InboxServices.swift:100). The importer reconnects by UUID (BookingImporter.swift:149-151).
- F04: holds. Unreachable or busy errors go to a durable queue, and failures persist on the visit with Retry. The new gap is CA-03.
- F05: holds. Service, add-ons, guests, timing and policy snapshot are now sent (registerManualBooking.ts:84-131).
- F03: not re-verified in this pass.

## 3. Completeness improvements (ranked)
1. A "To close" queue (CA-04) plus finalize-record-also-completes-booking. This makes follow-ups, win-back and plans accurate.
2. Make session plans real (CA-02): create from the profile, link visits, rebook reminders.
3. Start visit from the appointment before the start time, and Start visit on BeforeYouStart (CA-05).
4. Calendar-level attention badges for sync issues and refused moves (CA-07, CA-08).
5. Waitlist hand-off after Cancel and Block time (CA-09).
6. Edit appointment and private note (CA-10).
7. Context-carrying New appointment entries (CA-11) and actionable warnings.

## 4. Open questions for the owner
- Auto-close past visits (after N days, when a record exists) or always ask?
- Should visits be created only on a booking page that is online? (CA-03: skip registration when it is not published.)
- Should "She confirmed" from WhatsApp be sent to the server for link visits?
- Edit appointment: is it allowed for link visits (needs a server change) or only for manual ones?

## Not covered (for a second pass)
- Per-element tables for SessionPlanContentView, NoShowHistoryContentView, BlockTimeContent, SchedulingTimeSection.
- F03 (anonymous busy plus server booking) on the current PublishPayloads.
- Calendar DST and time-zone notice, accessibility-size lists in depth.
- CalendarIntegrationService (EventKit export) and SyncStatusService UI.
- UI tests and unit coverage of the VMs.
- Home and Inbox entry points beyond the hand-off checks above.
