# Journeys (end to end)

Whole paths across screens and systems (app, server, web, e-mail, notifications), step by step, with the taps and
where each one stops short. Each step points to the area map that owns its screen; open items are the backlog ids of
those maps. Rulers and legend: [README.md](README.md). J1-J7 read on `flow-completeness` at `af6afb8` (after wave 2 and
D66), their statuses refreshed and J8-J11 added at `fe2a41c6` (after wave 3, w4-journeys); docs only, nothing run.
"She" is the professional; the person booking is "the client". Paths in J8-J11: app files under `BelloHub/`
(`Screens/`, `Models/`, `Managers/`), server files under `firebase/functions/src/`, web files written `web/src/...`.

Area maps: [entry-and-account.md](entry-and-account.md), [home-and-alerts.md](home-and-alerts.md),
[daily-work.md](daily-work.md), [clients.md](clients.md), [business-settings.md](business-settings.md),
[client-web.md](client-web.md).

| # | Journey | Reaches its end? | Blocking items |
|---|---|---|---|
| J1 | First day: install to the first online booking | yes | none open (HOME-01 🔧 dddcdb95, ENTRY-01 🔧 450fa13, ENTRY-02 🔧 baabac9a, D62-1 🔧 9068580c) |
| J2 | A client books on the web, the visit is closed, the check-in comes back | yes | HOME-05, JOURNEY-04, JOURNEY-13 (HOME-02 🔧 1d99874 + 515b7dc6, WORK-04 🔧 ded76e96, check-in link 🔧 99fbb29) |
| J3 | A regular client comes back | yes | WORK-16, WEB-06, WEB-10 |
| J4 | A client asks for her data | inside the app only | JOURNEY-01, CLI-12 (HOME-03 🔧 0505a6e5, D71 5c38336d) |
| J5 | She changes iPhone | yes with a backup or transfer; no without | ENTRY-05 (PRIV-01 🔧 5de8acde, ENTRY-02 🔧 baabac9a) |
| J6 | She reaches the 11th client and pays | yes; the save goes on by itself (SET-07 d939ba0, CLI-13 0b3c3a1) | SET-07 / CLI-13 |
| J7 | She deletes her account | yes; the export is not complete and old client links lead nowhere | PRIV-04, WEB-05 (ENTRY-03 🔧 831fdfa, ENTRY-04 🔧 21bd4ef + 08969775) |
| J8 | A working day: the first alert to the last visit closed | visit by visit yes; the day closes only if she opens Home | JOURNEY-02, JOURNEY-03, JOURNEY-04, JOURNEY-05, HOME-07 |
| J9 | A client who disappears: no-show, not back, win-back | yes for her; the client is told wrong things at the limit | JOURNEY-06, JOURNEY-07, JOURNEY-08, JOURNEY-09, JOURNEY-10, WEB-05, WEB-06, WORK-16, CLI-07 |
| J10 | A reaction after a procedure: check-in → alert → reaction note → follow-up → record | yes, but what the client sent is lost on the way | CLI-01 (rest), JOURNEY-11, JOURNEY-12, JOURNEY-13, JOURNEY-14, CLI-21, WEB-05 |
| J11 | The client reschedules or cancels online, inside and outside the window | yes; the phone and the client's written trace lag behind | JOURNEY-15, JOURNEY-16, JOURNEY-17, JOURNEY-18, JOURNEY-19, JOURNEY-03, HOME-06, HOME-07, WEB-10 |

## J1 First day: install to the first online booking
| Step | Where | What happens | Taps | Status | Item |
|---|---|---|---|---|---|
| 1 | App Store → Welcome | Sign in with Apple, one sheet | 2 | ✅ | |
| 2 | Setup: About, Profession, Services | name (from Apple), region, profession, one service | 3-6 | ✅ | |
| 3 | Ready | "Your Bello Hub is ready"; the card says going online is next, in More, Booking page (and WhatsApp for clients when none) | 1 (Go to Home) | 🔧 | ENTRY-01 🔧 450fa13 |
| 4 | Home | while the page is not live, the card "Put your page online" opens Booking page (`Screens/Home/Cards/HomePageOfflineCard.swift`) | 1 | 🔧 | HOME-01 🔧 dddcdb95 |
| 5 | More → Booking page (6.7) | readiness checklist: address, workplace (optional), services ✓, hours (starter week flagged) | 2 | ✅ | business-settings.md 6.7 (SET-03 🔧) |
| 6 | Share your link (6.8) → address | chooses her address | 2-3 | ✅ | |
| 7 | WhatsApp for clients | asked in the setup (optional, prefilled with a phone sign-in) and on Booking page | 1-2 | 🔧 | D62-1 🔧 1a7e0100, 9068580c |
| 8 | Go online | the page publishes | 1 | ✅ | |
| 9 | Share (Instagram bio, WhatsApp status, QR) | share sheet | 2 | ✅ | |
| 10 | Notifications | offered once the page is live (Booking page, Share your link, Home) | 1 | 🔧 | ENTRY-02 🔧 baabac9a |
| 11 | Client: Bk-1 → Bk-8 | service, time, details, e-mail code, booked (or "she will confirm") | client | ✅ | client-web.md |
| 12 | Push "New booking confirmed through your page" / "...request awaiting your approval" | rings once step 10 was accepted; tap opens the visit or 2.10 | 1 | ✅ | |
Total from install to online: about 15 taps over five screens; since wave 3 each screen shows the next one (Ready,
the Home card, the readiness rows).

## J2 A client books on the web → the visit is closed → the check-in comes back
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Web Bk-1..Bk-8 | the client books; e-mail with her personal link `/m/{token}` | ✅ | client-web.md |
| 2 | Server → push → app sync | the visit lands in Calendar and Home; a new phone becomes a client (counts one registration, D42) | ✅ | |
| 3 | (her approval, when it waits) | 2.10 Approve / Decline (asks first) / Suggest another time; after an answer Open visit and Message | 🟡 | HOME-04 🔧 4d594f43; HOME-05 open |
| 4 | Day before | the client gets the reminder e-mail (D62-4); she gets "Reminders ready" to send by WhatsApp herself | ✅ | WEB-13 🔧 c3f8385 |
| 5 | Client: "Will you be there?" / running late | push to her, card in Booking activity | ✅ | HOME-07 (no Reply) |
| 6 | "Your next visit is about to start" | tap → Appointment → Before you start | ✅ | daily-work.md 3.2 |
| 7 | Register visit → visit form → Finalize | the record is tied to the booking (RT-01 🔧) | ✅ | daily-work.md |
| 8 | Saved step | Book return (keeps service), Send aftercare (her service's aftercare text only, D66-2, and the check-in link), reaction steps | 🟡 | 🔧 ded76e96 (WORK-04's row in daily-work.md still says open); before the booked end the check-in line is dropped: JOURNEY-13 |
| 9 | Mark completed | the visit completes on the iPhone only: a close is not sent (`Models/Inbox/LinkVisitChange.swift:38-39`), the server keeps "confirmed" and the client's page reads "Completed" from the clock | 🟡 | JOURNEY-04 (corrected in w4-journeys: this row said it reaches the server) |
| 10 | Client: check-in page (Cl-5) from the aftercare message | sealed answer to the mailbox | ✅ | 🔧 6a000bc (link after the visit), 99fbb29 (`getFormContext` `checkIn.available`), 5b84650 (a hand-added visit is registered for the link) |
| 11 | Server → visible generic push "Something new from a client" → mailbox | rings while the app is closed or locked (passive in quiet hours, silent with Client check-ins off); the app does not ring twice | ✅ | HOME-02 🔧 1d99874 (D67) + 515b7dc6 |
| 12 | Alerts card "Name · Service, day" | Log a reaction / Book a check visit / Message / Open record / Mark as handled | ✅ | 🔧 b509ce8; what happens next: J10 |

## J3 A regular client comes back
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | 2.7 To reach out: Return due (from "Come back in N weeks" or the service interval) | Message (with her link) or Book | 🟡 | WORK-02 🔧 f6d1bdc; Book drops the due service (WORK-16) |
| 2 | Client books again | from the page, or from Book again on her visit page (only after a cancel or decline) | 🔧 | WEB-06; Cl-3 pickers show only 10-12 days (WEB-10) → 🔧 9d72f9f8 (Book again after completed and missed too), b35d1831 |
| 3 | Server | same phone = known client: never held by the free allowance, never counted again | ✅ | D42 (3), D61 |
| 4 | App | the visit attaches to her record by phone | ✅ | |
| 5 | Before you start | previous visit, allergies she noted, pre-visit checks | 🟡 | WORK-15 🟡 6346e625 (Send health form; consent and patch-test lines still text) |
| 6 | Saved | Book return keeps service and visit type | ✅ | 🔧 d7cbba0 |

## J4 A client asks for her data
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Client: Cl-7 "Your information" (`/m/{token}/data`) | copy or deletion, sealed; "Request sent" (forgotten on reload) | 🔧 | WEB-19 🔧 dba8b44a ("Request sent" kept on reload) |
| 2 | Server → visible generic push → mailbox | the data request rings, even with Client check-ins off (D71), and counts in the Alerts badge | ✅ | HOME-03 🔧 0505a6e5, 5c38336d; HOME-02 🔧 |
| 3 | Alerts "From your clients" | matched by phone only; else Choose the client | ✅ | 🔧 b509ce8 |
| 4 | Export their data → 4.10 Export record | PDF with forms, patch tests and preferences (D62-3) | ✅ | clients.md 4.10 |
| 5 | Share sheet, then Tell <name> on the card | the card offers a WhatsApp chat to the number the client typed, with the answer ready; she attaches the file. For a deletion, only once the server confirmed it; offline the card says the deletion finishes once she is online (D74) | ✅ | JOURNEY-01 🔧 8f20ff80, D74 |
| 6 | Deletion: Delete data (own confirmation) | records and photos deleted here and on the server; her future online visits are deleted silently | 🟡 | CLI-12, CROSS-SYSTEM-11 |
| 7 | Card marked handled | after Tell <name>; the answered request is listed on Privacy with when it came and when she answered, against the deadline line on the card ("answer by" only in Brazil, the EU/EEA and the UK; elsewhere "answer as soon as you can", D73) | ✅ | JOURNEY-01 🔧 8f20ff80, D73 |
A client without a link (never booked online) asks by message: More → Privacy → "Export or delete one client's
data" opens the client picker, then that client's Edit (PRIV-03 🔧 81bfa079).

## J5 She changes iPhone
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Quick Start transfer or iCloud / computer backup | the app's data moves with the iPhone: the sealed vault, photos, settings | ✅ | No CloudKit copy until wave 5 (D2) |
| 2 | First launch | the key comes with iCloud Keychain (D63) → Locked → Face ID → Home | ✅ | Session restore from the moved Keychain: needs a device check |
| 3 | iCloud Keychain off or another Apple ID | Locked "No key on this iPhone" → 12-word backup key | ✅ | 7.9 |
| 4 | Plan | StoreKit entitlements follow her Apple Account (Restore on Plan if needed) | ✅ | |
| 5 | Free counter | the Keychain copy stays on the old iPhone; the vault ledger moves, so the count is kept | ✅ | D59 |
| 6 | Notifications and Apple Calendar | permissions start over; notifications are offered on Home, Booking page and Share once the page is live | ✅ | ENTRY-02 🔧 baabac9a |
| 7 | Push | the new token registers; the old one is removed on its first failed send | ✅ | |
| 8 | Without a backup, or after deleting the app | setup from zero; About you says welcome back, that the records are on the old iPhone and its backup, how to restore, and keeps her address | 🟡 | ENTRY-05 🔧 451219dd (two-iPhone device check open); what she was told: PRIV-01 |

## J6 She reaches the 11th client and pays
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | New client / Import | "Your first 10 client registrations are free..." with "x of 10 used" | ✅ | Also on Plan and More since d939ba0 (SET-07) |
| 2a | New client, the 11th | Save opens the paywall | ✅ | |
| 3a | Paywall → Continue with Yearly → Apple → "You are on Bello Hub Pro" | the paywall closes by itself once the plan is active and the save goes on | 🔧 d939ba0 + 0b3c3a1 | SET-07 / CLI-13 |
| 2b | Online, a new phone after the 10th | the server holds it "waiting for approval"; the client sees no word about plans | ✅ | D61 |
| 3b | 2.10 Approve | paywall; once she subscribes, the approval goes out by itself | ✅ | 🔧 42b0ed0 |
| 2c | Import beyond the 10th | the first ones import; "Import the other N" after the plan | ✅ | |
| 4 | After the plan | the hold flag goes off with the next count read; nothing else changes; existing clients were never locked | ✅ | D42 (4), D61 |

## J7 She deletes her account
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | More → Account → Delete account | offer: what goes, "Export my data first" | ✅ | PRIV-04 🔧 e5f0d567 |
| 2 | Plan | the offer says Apple bills the plan, with Manage subscription | ✅ | ENTRY-03 🔧 831fdfa |
| 3 | Continue → "Delete everything?" → Apple button | fresh Apple code, server deletion with token revocation | ✅ | |
| 4 | Server cascade | confirmed visits to come are canceled and each client e-mailed first (the offer says how many); then her page and bookings go, and old links show the expired page | 🟡 | ENTRY-04 🔧 21bd4ef + 08969775; WEB-05 open → WEB-05 🔧 6f3b3063 |
| 5 | This iPhone | vault wiped, seed removed from the Keychain, settings cleared; the free counter stays (deleting never returns free slots, D42) | ✅ | |
| 6 | Session ends at once → Welcome with "Your account is deleted" | | ✅ | 🔧 26d24ed |

## J8 A working day: from the first alert to the last visit closed
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Day before, her reminder hour: "Reminders ready" (`Models/Notifications/NotificationPlanner.swift:132-153`) | counts tomorrow's visits with a phone and no reminder yet; tap → 2.7 Reminders (`Models/Notifications/NotificationRoute.swift:101`). The server e-mails each client the day-before reminder (`jobs/sendReminders.ts`) | ✅ | WEB-13 🔧 c3f8385; out of date while the app is closed: JOURNEY-03 |
| 2 | 08:00 "Your day" (`NotificationPlanner.swift:112-130`; off by default, `Models/Policy/NotificationPrefs.swift:33`) | the count is the one of the last plan; tap → Calendar tab with no day chosen (`Screens/Main/Support/NotificationDestination.swift:62-63`), so it can show the day she left it on | 🟡 | JOURNEY-03, JOURNEY-05 |
| 3 | Home next-visit card (`Screens/Home/Cards/HomeNextVisitCard.swift`) | Before you start / Open; "Running late? Tell {name}" for any next visit, also one days away (`:29`) | 🟡 | JOURNEY-05 |
| 4 | "Your next visit is about to start", 15 min before (`NotificationPlanner.swift:76-91`) | tap → the Appointment (`NotificationRoute.swift:98`) | ✅ | a visit canceled or moved on the web no longer rings at the old time: JOURNEY-03 🔧 35c25c72 (device check) |
| 5 | 3.3 Before you start | Register visit from 60 min before; Mark completed | ✅ | 🔧 07eb910 |
| 6 | She runs late: 2.12 (`Screens/Appointments/RunningLate/`) | one WhatsApp per client of the day; Reschedule on a row from a 30 min delay; nothing goes to the server (by rule) | ✅ | WORK-24 🔧 de45d471 |
| 7 | A client runs late on the web: Bk-9 chips → `token/reportLate.ts:24-34` → `triggers/handleBookingWritten.ts:49` → time-sensitive push | late chip on the visit; the Alerts card offers Open only; the page tells the client "{name} knows." | 🟡 | HOME-07; copy JOURNEY-20 (web copy 🔧 13d980f6: "Sent to {name}.") |
| 8 | Visit form → 5.6 Saved (`Screens/Treatment/Steps/SavedStepView.swift:37-67`, `SavedFollowUpCards.swift`) | Send aftercare, Log a reaction, Book a check visit, Remind me tomorrow, Book return; Done stays the primary | ✅ | 🔧 ded76e96 (WORK-04's row still says open) |
| 9 | Mark completed (Saved; Visits to close `Screens/Shared/Agenda/ToClose/VisitsToCloseContent.swift:75`) | on the iPhone only (`Models/Inbox/LinkVisitChange.swift:38-39`: "a close... the server does not keep") | ✅ app / 🟡 server | JOURNEY-04 |
| 10 | A client who does not come: 3.7 No-show → `Managers/Inbox/BookingSyncService+LinkVisits.swift` → `owner/markNoShow.ts:40-45` | counted on the server for a visit it knows; no e-mail to the client, her page says "Missed" with no action; Done offers Book a new time and the history | ✅ / 🟡 | WORK-23 🔧 1aa77ae5; WEB-06; the rest in J9 |
| 11 | A client cancels by WhatsApp: 3.5 Cancel, "The client is cancelling" | the server hears a plain cancel (`LinkVisitChange.swift:42`, no "who"), sets `cancelledByPro` and e-mails "{professional} canceled your {service} appointment" (`owner/cancelBookingByOwner.ts:34-50`); from Visits to close the e-mail goes after the date | ⛔ | JOURNEY-02 |
| 12 | Visits to close (Home `Screens/Home/HomeContentView.swift:168`, Alerts `Screens/Alerts/AlertsViewModel.swift:75`) | past visits still booked, last 30 days (`Models/Agenda/VisitsToClose.swift:15`): Mark completed / No-show / Cancel | ✅ | |
| 13 | Records to complete (Home card, Alerts) | completed visits with no record, and drafts → visit form | ✅ | |
| 14 | 19:00 "Records to complete" (`NotificationPlanner.swift:40,157-173`) | counts completed visits without a record and drafts only (`Models/FollowUps/RecordPending.swift:52-56`): a visit still "booked" never rings; the hour is fixed | 🟡 | JOURNEY-04 |
| 15 | End of the day | no summary and no prompt; the Alerts badge leaves out visits to close and records (`Screens/Alerts/Support/AlertsBadge.swift:13-18`); after 30 days an unclosed visit leaves Home and Alerts and stays "booked" | ⛔ | JOURNEY-04 |
What the client receives in a day: the reminder e-mail the day before, a cancel e-mail when she cancels; nothing for a
completion or a no-show (her page shows it). Lock-screen texts stay generic.

## J9 A client who disappears: no-show, not back, win-back
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Visits to close or the Appointment → 3.7 No-show (`Screens/Appointments/NoShow/NoShowMarkContentView.swift`) | No-show or Excused; the count card says the count after this one (`Screens/Appointments/Support/NoShowProjection.swift:29-42`) | ✅ | |
| 2 | Friendly note (`Screens/Appointments/NoShow/NoShowMarkViewModel.swift:130-152`) | WhatsApp text with no link, "we missed you today" also when marked days later | 🟡 | JOURNEY-20 |
| 3 | Done | Book a new time / See no-show history | ✅ | WORK-23 🔧 1aa77ae5 |
| 4 | Server (`owner/markNoShow.ts:40-45`) | a mark on the client's contact (phone hash); a hand-added visit with no `bookingID` sends nothing (`Models/Inbox/LinkVisitChange.swift:41`) | 🔧 | JOURNEY-10 🔧 82400098 (3.7 says the page does not count a visit it does not know) |
| 5 | Her page after the miss (`web/src/routes/manage/ManagePage.tsx:107-108`) | "Missed" chip; no Book again; WhatsApp row when she published a number; Your information | 🔧 | WEB-06 🔧 9d72f9f8 |
| 6 | At the limit, action "Just tell me" (the default, `Models/Policy/NoShowPolicy.swift:22`) | the server ignores the limit for `tell` (`lib/rules.ts:160,180`); since 43e415d the setting says what happens: she sees it on the client's appointments ("{name} reached your limit", `NoShowCountCard`, and the no-show mark). Online booking stays open | 🔧 43e415d | JOURNEY-07 |
| 7 | Action "Pause online booking": the client books again on the page | service, time, details and the e-mail code first; the pause is checked after the code is used (`lib/bookingCreate.ts:145-150`, then `:166-181`); Bk-10 "paused for you" with her WhatsApp, or "contact her the way you usually do" (`web/src/routes/booking/ReviewStep.tsx:49-79`) | 🟡 | JOURNEY-08; WEB-01 🔧 5f9e935 (web part decided, see JOURNEY-08) |
| 8 | Her side of that attempt | nothing is written (`bookingCreate.ts:179-180` returns first); since 43e415d the rule the client reads says booking pauses and they can book by writing to her, which is what happens | 🔧 43e415d | JOURNEY-07 |
| 9 | Action "I approve each booking": 2.10 (`Screens/Inbox/BookingRequest/`) | reason notice, See history, "Start the count from zero" | ✅ | the reset reaches the server only: JOURNEY-10 🔧 82400098 (the reset is written on the iPhone too) |
| 10 | Same case, the client's page | Bk-10 says she is a new client (`ReviewStep.tsx:147-150`, `bk10.reason.newClient`) | 🔧 | JOURNEY-06 🔧 c3d5ca3a |
| 11 | 4.11 Start the count again (`Screens/Appointments/NoShow/NoShowHistoryViewModel.swift:119-133`) | here and on the server; online booking open again | ✅ | 🔧 7a0ba0c |
| 12 | "Not back" (`Models/Client/FollowUpPlanner.swift:22-24,106-123`) | the later of 60 days and the return interval + 30 days; walk-ins count | ✅ | WORK-27 🔧 c7bd8a8d, WORK-02 🔧 f6d1bdc |
| 13 | 2.7 To reach out (`Screens/FollowUps/Rows/FollowUpRowCard.swift:70-110`) | Message / Book / I sent it / Later / Dismiss; Return due and Not back of one client are two rows with the same message (`Models/FollowUps/FollowUpQueue.swift:126-153`) | 🟡 | WORK-16 (Book drops the service), JOURNEY-09 |
| 14 | "Follow-ups due" (`Models/Notifications/NotificationPlanner.swift:194-217`) | return due only (Not back never rings, by design); planned without the record marks (`:200-203`) | 🟡 | JOURNEY-09 |
| 15 | Win-back message (`Screens/Shared/ClientMessage/ClientMessageViewModel.swift:87`) | "Come back soon" reply with her booking page, also to a client paused for no-shows or with online booking stopped | ⛔ for a paused client | JOURNEY-08 |
| 16 | I sent it (`Managers/FollowUps/FollowUpQueueService.swift:75-81`) | the row rests 14 days, then comes back as "Marked as sent by you" | ✅ | |
| 17 | Clients list "Not back in 2+ months" (`Screens/Clients/Cards/WinBackStrip.swift:8-10`) | text only | ⛔ | CLI-07 |
| 18 | She comes back through the page | same phone = known client (never counted again, D42); the visit attaches by phone; Not back clears with the booked visit | ✅ | |
| 19 | Through an old personal link | expired 7 days after the visit (`lib/bookingAccess.ts:22-35`); the Expired page has no way out (`web/src/app/TokenLayout.tsx:62-65`) | 🔧 | WEB-05 🔧 6f3b3063 |
| 20 | She canceled online and never rebooked; a first client who never came | the activity card offers Open; with no completed visit she is in no list (`FollowUpPlanner.swift:114-122`) | 🟡 | HOME-07, JOURNEY-09 |

## J10 A reaction after a procedure: check-in → alert → reaction note → follow-up → record
J2 steps 10-12 are its start. The app only organizes what the client wrote and what she notes; no verdict, no advice.
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | 5.6 Saved → "Send aftercare" (`Screens/Treatment/Steps/SavedFollowUpCards.swift:28-40`) | "Send this service's aftercare and a check-in link." → 3.6 Message with Aftercare chosen | 🟡 | JOURNEY-13 |
| 2 | The link (`Models/Messages/ClientLinkPlan.swift:61-72`, `Screens/Appointments/Support/AppointmentMessageComposer.swift:78-85`) | after the booked end the client's link gets `/checkin`; before it the invitation line is dropped, with no word | ⛔ before the end | JOURNEY-13 |
| 3 | Other ways in: 2.7 "Check in" (today and yesterday, `Models/FollowUps/FollowUpQueue.swift:36`); Bk-9 "How did it go?" (`web/src/routes/manage/ManagePage.tsx:425-433`) | | ✅ | WEB-03 🔧 6a000bc, 99fbb29, 5b84650 |
| 4 | Cl-5 `web/src/routes/checkin/CheckInPage.tsx`: open from the visit end to end + 7 days (`public/getFormContext.ts:45`, `lib/bookingAccess.ts:63-66`) | a closed page otherwise; after day 7 the link is expired and a late reaction has no way in | ✅ / 🟡 | WEB-05 🔧 6f3b3063 |
| 5 | Feelings (`CheckInPage.tsx:26-31`) | Great / All normal / A bit irritated / Irritated; "Irritated" travels as `reaction` | ✅ | JOURNEY-12 🔧 9535a6d2: the card quotes the word she tapped |
| 6 | Worried answer (`CheckInPage.tsx:161-165`, `cl5.worried`) | "{name} will get in touch with you today. If it feels severe or keeps getting worse, please contact a doctor." | 🔧 | JOURNEY-11 🔧 d1463521 |
| 7 | Send: sealed in the browser → `public/submitSealed.ts` | stored opaque (20 per booking); after a key rotation the retry seals to the same key | 🔧 | WEB-09 🔧 a5d844ca |
| 8 | Thank you (`CheckInPage.tsx:69-81`, `cl5.reply.care`) | "{name} has your message and will get in touch with you today." | 🔧 | JOURNEY-11 (WEB-20) 🔧 d1463521 |
| 9 | Server → push (`triggers/handleInboxItemCreated.ts:10-12`, `lib/notificationPrefs.ts`, `push/fcmMessage.ts:30-48`) | "Something new from a client", `alerted=1`; passive in quiet hours; silent with Client check-ins off | ✅ | HOME-02 🔧 1d99874 (D67) |
| 10 | App wakes and opens the item (`Managers/Mailbox/MailboxService.swift`) | no second local alert; the tap opens its card | ✅ | 🔧 515b7dc6 |
| 11 | Alerts card (`Screens/Alerts/Cards/MailboxCheckinCard.swift`) | name · service, day; the feeling; her note quoted; the photo; "Irritated" reads "Reports a reaction." (`:113`) | ✅ / 🟡 | 🔧 b509ce8; JOURNEY-12 |
| 12 | Log a reaction (`Screens/Alerts/AlertsContentView.swift:152-153` → `Screens/Records/Incident/IncidentViewModel.swift:93-97`) | carries the client and the visit only: an empty draft (symptom and severity required), dated at the save, not at the check-in | ⛔ | CLI-01 (rest) |
| 13 | Book a check visit (`AlertsContentView.swift:154-158`) | the same service, "Check after a reaction" | ✅ | |
| 14 | Message (`AlertsContentView.swift:159-160`) | the general message; no reply about her check-in | 🟡 | CLI-21 |
| 15 | Open record | the profile; the check-in is not in it | 🟡 | CLI-01 (rest) |
| 16 | Mark as handled (`MailboxCheckinCard.swift:70`; `owner/acknowledgeMailboxItem.ts:21-22`) | the server deletes the item and its photo; the photo lived in memory only (`MailboxCheckinCard.swift:75-76`); no warning | ⛔ | CLI-01 (rest) |
| 17 | Saved with Follow up on (`IncidentViewModel.swift:127`, `Models/Notifications/CheckInReminder.swift`) | "Time to check in" tomorrow 10:00, held by quiet hours | ✅ | WORK-03 🔧 30a3fdc, d7eba0d |
| 18 | Reminder tap (`Models/Notifications/NotificationRoute.swift:103`) | the client's profile, not the note; the note is a "To follow up" chip in History | 🟡 | JOURNEY-14 |
| 19 | Incident detail (`Screens/Records/Incident/IncidentDetailViewModel.swift:81-93`) | Follow up off closes it; Message; Book a check visit. Off does not cancel tomorrow's reminder; on plans none | 🟡 | JOURNEY-14 |
CLI-01 in clients.md is half done: b509ce8 gave the card the name, Open record, Log a reaction, Book a check visit and
Message. Left: the check-in (feeling, note, photo, time) never reaches the vault, Log a reaction is not prefilled from
it, and Mark as handled deletes it without a word (the comment in `owner/acknowledgeMailboxItem.ts:9` says the item
was imported into her vault, which is not true for a check-in).

## J11 The client reschedules or cancels online, inside and outside the window
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Bk-9 (`web/src/routes/manage/ManagePage.tsx:111-117,275-299`) | the Reschedule and Cancel rows follow the server's `actions` (`token/getBooking.ts:70-78`); message mode opens WhatsApp or says she has no number (`:218-231`) | ✅ | WEB-02 🔧 5f9e935 |
| 2 | The window (`lib/rules.ts:34-67`, `web/src/lib/policy.ts:31-59`) | server and page count the boundary the same way; the page shows what the server decides | ✅ | |
| 3 | Inside it: Cl-9 → `token/rescheduleBooking.ts:36-60` | moved at once; her confirmation, lateness and the reminder-e-mail mark reset; a taken time reloads the times | ✅ | WEB-10 (10 days shown) 🔧 b35d1831 (every free day of the window) |
| 4 | After it: Cl-9 request → `token/requestReschedule.ts:35-62` | a request and the push "New reschedule request"; "Your current time ({when}) stays booked until {name} answers..." (`cl9.doneAskedText`) | ✅ | |
| 5 | Cl-6 (`web/src/routes/manage/CancelPage.tsx`) → `token/cancelBooking.ts:36-58` | Reschedule instead first; reason chips; the server marks a late cancel only when the booking's policy counts it (`:53-56`) | ✅ | |
| 6 | Cl-6 late warning, Bk-9 cancel row, the rules | read from `policy.lateCancelCounts` / `policy.noShowLimit` (`CancelPage.tsx:40,134`, `ManagePage.tsx:203`, `web/src/lib/bookingRules.ts:29`), which the server sends beside `policy` (`token/getBooking.ts:68-69`): the warning never shows, and the done screen says "This one counts as a late cancellation." after every late cancel (`CancelPage.tsx:77`) | 🔧 | JOURNEY-15 🔧 790a6c7c |
| 7 | Done screens (`ReschedulePage.tsx:107-128`, `CancelPage.tsx:68-85`) | "Book another time" → Cl-3 | ✅ | |
| 8 | E-mail to the client | none for her own move, cancel or request; the last e-mail she has shows the old time (the day-before reminder follows the new one) | 🔧 | JOURNEY-17 🔧 56d8ef01 |
| 9 | Push to her (`triggers/handleBookingWritten.ts:45-55`, `lib/notificationPrefs.ts`) | "A client moved / canceled an appointment"; Cancellations off skips a cancel; a visit today always rings; passive in quiet hours | ✅ | SET-02 🔧 782fa3b |
| 10 | Waitlist (`handleBookingWritten.ts:51-55`) | a cancel pushes "Waitlist update"; a move frees the old time and no match runs | 🟡 | JOURNEY-19 |
| 11 | App sync (`Managers/Inbox/BookingSyncService.swift`, `Models/Inbox/BookingImporter.swift:146-200`) | times and cancels follow the server, while the app is open and unlocked, and in the background since booking new / moved / cancelled pushes wake it (`push/PushSender.ts`, `wakesApp`) | ✅ | JOURNEY-03 🔧 35c25c72 (device check of background limits) |
| 12 | Local alerts and Apple Calendar (`Managers/Notifications/NotificationService.swift`, `Screens/Main/MainView.swift:71-72`) | re-planned after the background import; the about-to-start alert of a moved or canceled booking is dropped as the push arrives even while locked (`Managers/Notifications/OutdatedVisitAlertRemover.swift`); Apple Calendar follows on the next unlocked sync | 🟡 | JOURNEY-03 🔧 35c25c72 |
| 13 | Her WhatsApp reminder, sent at the old time | the client's move keeps `reminderSentAt` (`BookingImporter.swift:146-200`; her own move clears it, `Models/Agenda/AppointmentTransitions.swift:36-37`): Reminders ready skips the visit | 🔧 | JOURNEY-18 🔧 639ac430 |
| 14 | Booking activity (`Screens/Alerts/Cards/BookingActivityCards.swift:39-57`) | "%@ canceled" / "%@ rescheduled" with the new time only; Open plus Offer the time or Message / Done | 🟡 | HOME-07 🔧 41c4c131; JOURNEY-19 |
| 15 | 2.11 Accept / Decline → `owner/respondRescheduleRequest.ts` | Accept moves it and e-mails the new time with a fresh link; Decline e-mails `rescheduleDeclined` and Bk-9 says so (`ManagePage.tsx:254-259`); taken time: Choose another time (🔧 905592a0); her Accept comes back as "rescheduled" news; Accept moves it and e-mails the new time with a fresh link; Decline e-mails `rescheduleDeclined` and Bk-9 says so (`ManagePage.tsx:254-259`); taken time: Decline only; her Accept comes back as "rescheduled" news | ✅ / 🟡 | WEB-07 🔧 daa7f55; HOME-06; JOURNEY-19 |
| 16 | A request still open when the visit is canceled or moved | the app treats it as closed: the card and the badge go, Accept / Decline say the visit changed (🔧 905592a0); Bk-9 over a canceled visit is the server part; nothing closes it; Bk-9 shows "You asked to move this... this time stays yours" over a canceled visit; the app keeps the card, the badge, and Accept / Decline fail | 🟡; 🔧 | JOURNEY-16 🔧 bedcbe20 |
| 17 | Cl-3 Book again (`web/src/routes/portal/RebookPage.tsx`, `token/rebook.ts`) | known client, the same offer re-checked | ✅ | WEB-10 🔧 b35d1831 |

## Backlog items

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| JOURNEY-01 | Data request round trip | A client's copy or deletion request ends inside the app: after Export their data the file goes to a share sheet with no hint to send it to the client, after Delete the card closes itself, and the client is never told (the web page forgets "Request sent" on reload, WEB-19). Needs: after export or deletion from the request card, "Tell <name>" (client message with a quick reply: "Here is the copy of your data" / "Your data was deleted"), then Mark as handled | P2 | 🔧 8f20ff80 (received and answer-by line; Tell <name> chat after the export or deletion; the card stays until Mark as handled; answered requests listed on Privacy with dates); D73/D74 (answer-by date only in BR, EU/EEA, UK, else "answer as soon as you can"; Tell after a deletion only once the server confirmed it, while queued "Data deleted from this iPhone · deletion finishes when you're back online") | docs/flows/journeys.md J4 |
| JOURNEY-02 | Cancel for the client | When she records that the client cancelled (3.5 "The client is cancelling", or Cancel on a past visit in Visits to close), a visit the booking page knows is sent as a plain cancel (`Models/Inbox/LinkVisitChange.swift:42`, no "who") to `cancelBookingByOwner`, which sets `cancelledByPro` and e-mails `bookingCancelled` "{professional} canceled your {service} appointment on {when}" (`owner/cancelBookingByOwner.ts:34-50`), after the date for a past visit. The client reads that the professional cancelled (her page: "Canceled by the professional"), and a late cancel counts in the app (`Models/Policy/NoShowEvaluator.swift:31`) but never on the server, so the server's no-show limit and No-show history disagree. The importer already knows the call loses it (`Models/Inbox/BookingImporter.swift`, `.cancelledByPro` case; `docs/agent-notes/fix-booking-status.md`). Needs: the owner cancel carries who asked; for the client: `cancelledByClient`, the late mark when the booking's policy counts it, and no "she canceled" e-mail (none at all for a past visit) | P1 | 🔧 c3720521 | docs/flows/journeys.md J8 |
| JOURNEY-03 | Phone alerts while the app is closed | Booking pushes are alerts that never wake the app (`push/PushSender.ts:82-84`: only a mailbox item wakes it), and the local plan is rebuilt only while the app is open and unlocked (`Screens/Main/MainView.swift:71-72`, `Screens/Main/RootView.swift:184`). A visit the client canceled or moved on the web still rings "Your next visit is about to start" at the old time, "Your day" counts it, the Bello Hub event stays in Apple Calendar, and a booking made in the evening for tomorrow gets no 15-minute alert, until she opens Bello Hub. Needs: `content-available` on booking `new` / `moved` / `cancelled` pushes so the app syncs and re-plans in the background (ids only in the payload, as now), with a device check of iOS background limits | P2 | 🔧 35c25c72 (content-available on booking new / moved / cancelled; the AppDelegate drops the pending about-to-start alert of a moved or cancelled booking even while locked; sync and re-plan when unlocked; background limits need a device check) | docs/flows/journeys.md J8, J11 |
| JOURNEY-04 | Closing the day | Nothing closes the day: the 19:00 "Records to complete" counts completed visits without a record and drafts only (`Models/FollowUps/RecordPending.swift:52-56`), so visits she never marked ring nothing; the Alerts badge leaves out Visits to close and Records to complete (`Screens/Alerts/Support/AlertsBadge.swift:13-18`); after 30 days an unclosed visit leaves Home and Alerts (`Models/Agenda/VisitsToClose.swift:15`) and stays "booked". A close never reaches the server (`Models/Inbox/LinkVisitChange.swift:38-39`), which keeps "confirmed": the client's page reads "Completed" from the clock and offers the check-in (`lib/bookingAccess.ts:63-66`) even for a visit she did not come to. The hour is fixed (`Models/Notifications/NotificationPlanner.swift:40`). Needs: an evening nudge that counts visits to close and records owed ("3 visits to close or record"), lands on Visits to close and comes after her last visit or closing hour; both in the badge | P2 | 🔧 6b93e761 (evening nudge counts the day's open visits once, after her last visit; visits to close and records owed in the Alerts badge; listed for a year); a close still does not reach the server | docs/flows/journeys.md J8 |
| JOURNEY-05 | Small hand-offs of the day | "Your day" opens the Calendar tab without choosing today (`Models/Notifications/NotificationRoute.swift:100` → `Screens/Main/Support/NotificationDestination.swift:62-63`; `selectedDay` is set only when the screen is made, `Screens/Calendar/CalendarViewModel.swift:58`), so after a night with the app alive it shows the day she left; "Running late? Tell {name}" on the Home next-visit card shows for a visit days away (`Screens/Home/Cards/HomeNextVisitCard.swift:29`). Needs: the tap selects today; Running late only for a visit today | P3 | 🔧 aabea4da | docs/flows/journeys.md J8 |
| JOURNEY-06 | No-show limit, the client's page | With "I approve each booking" (`lib/rules.ts:160`), a returning client at the limit gets the new-client text on Bk-10 for every request that is not a WhatsApp one (`web/src/routes/booking/ReviewStep.tsx:147-150`): "{name} meets every new client by confirming the first booking personally. It usually takes a few hours. After that you can book freely." (`bk10.reason.newClient`). She is not new, and "book freely" is false while she stays at the limit; the rule she was shown says "{professional} confirms your new bookings personally" (`policy.rule.noShowApprove`). Needs: the result carries a coarse reason (new client or "confirms personally", no count), so the page says "{name} confirms this booking personally" | P1 | 🔧 c3d5ca3a | docs/flows/journeys.md J9 |
| JOURNEY-07 | No-show limit, her side | The limit actions promise what no code does. "Just tell me" (the default, `Models/Policy/NoShowPolicy.swift:22`) says "You get an alert. Online booking stays open." (`noShowPolicy.action.tell.subtitle`): the server ignores the limit for `tell` (`lib/rules.ts:160,180`) and `NoShowEvaluator.actionToApply` (`Models/Policy/NoShowEvaluator.swift:22`) has no caller, so no alert exists. "Pause online booking" tells the client "online booking pauses and {professional} contacts you" (`policy.rule.noShowPause`, `Models/Policy/PolicyRuleText.swift:55-61`), but a paused attempt returns before anything is written (`lib/bookingCreate.ts:179-180`): she never learns the client tried. Needs: when a client at the limit books or tries to, an Alerts item (generic on the lock screen) with Message and Start the count again; or copy that promises nothing | P2 | 🔧 43e415d (decided: the promises now say what happens; the visit and the no-show mark tell her the limit is reached; the client is told to write to her; an Alerts item at a booking stays for later) | docs/flows/journeys.md J9 |
| JOURNEY-08 | Win-back to a paused client | The Not back and missed-visit messages always carry her booking page (`Screens/Shared/ClientMessage/ClientMessageViewModel.swift:87`; "I have a few openings this month. Want me to save a time? {link}"), also for a client paused by the no-show limit or with online booking stopped. The page lets that client choose a service, a time, write her details and use the e-mail code (`lib/bookingCreate.ts:145-150`) before it says "Online booking is paused" (`:166-181`). Needs: the message sheet says when the client cannot book online and offers Start the count again or a text without the link; the page learns the pause before the code (when the phone is known) | P2 | open | docs/flows/journeys.md J9 |
| JOURNEY-09 | Follow-up queue and its alert | "Follow-ups due" is planned without the record marks (`Models/Notifications/NotificationPlanner.swift:200-203`; the queue passes them, `Screens/Shared/Agenda/Digest/AgendaDigest.swift:99-102`, since f6d1bdc), so "Come back in N weeks" and walk-ins do not time it and it can ring on a day its Returns filter is empty. Return due and Not back of one client are two rows with the same "Come back soon" message (`Models/FollowUps/FollowUpQueue.swift:126-153`); after the win-back the return line still says "Ready to send". A client whose only visit was missed or canceled is in no list (`Models/Client/FollowUpPlanner.swift:114-122`). Needs: the marks in the planner input; Not back replaces Return due; decide whether a first visit that never happened goes to To reach out | P3 | 🔧 639ee968 (marks in the planner; Not back replaces Return due); "a first visit that never happened" left as is (decided: not in To reach out) | docs/flows/journeys.md J9 |
| JOURNEY-10 | No-show counts in two places | The count can differ between the iPhone and the server: "Start the count from zero" on 2.10 resets the server only (`Screens/Inbox/BookingRequest/BookingRequestViewModel.swift:280`; `Client.noShowCountResetAt` is written only by `Screens/Appointments/NoShow/NoShowHistoryViewModel.swift:125`), so No-show history and the next 3.7 still say the limit is reached; a no-show on a hand-added visit with no `bookingID` never reaches the server (`Models/Inbox/LinkVisitChange.swift:41`), so 3.7 can say online booking pauses while her page stays open to that client; `noShowPolicy.footer` says "Counts stay on this iPhone" while the server keeps marks per phone hash (`lib/contacts.ts`). Needs: the 2.10 reset writes the local reset too; 3.7 words the online consequence only for a visit the server knows; the footer says where counts live | P3 | 🔧 82400098 | docs/flows/journeys.md J9 |
| JOURNEY-11 | Check-in promises | Cl-5 promises contact on her behalf: the worried answer shows "{name} will get in touch with you today. If it feels severe or keeps getting worse, please contact a doctor." (`cl5.worried`, `web/src/routes/checkin/CheckInPage.tsx:161-165`) and the thank-you "{name} has your message and will get in touch with you today." (`cl5.reply.care`, in WEB-20 as P3 copy). Nothing makes it true: in quiet hours the push is passive, with Client check-ins off it is silent (`lib/notificationPrefs.ts`), and D66-3 says no answer depends on the app. `cl5.reply.ok` "See you at your next visit" assumes a booked visit. Needs: "{name} will see your message" (the doctor line stays: it points elsewhere, it is not advice), a neutral ok reply | P2 | 🔧 d1463521 | docs/flows/journeys.md J10 |
| JOURNEY-12 | Check-in words | The app shows her a stronger word than the client chose: the web option "Irritated" (`cl5.reaction`, `CheckInPage.tsx:30`) is sent as `reaction` and the card says "Reports a reaction." (`alerts.mailbox.checkin.reaction`, `Screens/Alerts/Cards/MailboxCheckinCard.swift:113`); "A bit irritated" becomes "Some irritation." The card's own rule is to show only what the client said (ruler 3: she judges, the app organizes). Needs: one wording per option on both sides, the card quoting the option the client tapped (copywriter) | P2 | 🔧 9535a6d2 (the card quotes the option the client tapped, with the web words) | docs/flows/journeys.md J10 |
| JOURNEY-13 | Aftercare before the booked end | Saved says "Send this service's aftercare and a check-in link." (`treatmentFlow.saved.aftercare.message`, `Screens/Treatment/Steps/SavedFollowUpCards.swift:28-40`), but the link opens the check-in only once the booked end has passed (`Models/Messages/ClientLinkPlan.swift:70-72`); before it the composer drops the whole invitation line (`Screens/Appointments/Support/AppointmentMessageComposer.swift:80-85`, pinned by `BelloHubTests/Models/Messages/AftercareMessageTests.swift`). She often finalizes before the booked end: the client gets the care text and no way to check in, and nothing tells her. Needs: the `/checkin` link for every visit that can carry one, the page saying "after your visit" when opened early (`cl5.closed.text`, `public/getFormContext.ts:45`); or the sheet saying the check-in link can go once the visit time is over | P2 | 🔧 2744a2d3 (the message sheet says when the check-in link can go; the page and server unchanged) | docs/flows/journeys.md J10 |
| JOURNEY-14 | Reaction follow-up | The Follow up switch and its reminder are not connected: off in Incident detail writes only the vault (`Screens/Records/Incident/IncidentDetailViewModel.swift:81-93`), so the reminder still rings; on plans nothing; the reminder is per client (`Models/Notifications/CheckInReminder.swift`) and its tap opens the profile, not the note (`Models/Notifications/NotificationRoute.swift:103`); after that one reminder an open follow-up is only a "To follow up" chip in History, not in To reach out. Needs: the reminder follows the switch and opens Incident detail; open follow-ups listed in To reach out | P3 | partly 🔧 782b9ed8 (Follow up off cancels the check-in reminder when no other note of the client asks for one; on sets it for tomorrow 10:00 with notifications allowed). Left: the reminder tap opens the profile, not the note, and open follow-ups are not listed in To reach out (Home / notification routing, outside w4-clients) | docs/flows/journeys.md J10 |
| JOURNEY-15 | Late cancel on the web | The page reads `policy.lateCancelCounts` and `policy.noShowLimit` (`web/src/routes/manage/CancelPage.tsx:40,134`, `ManagePage.tsx:203`, `web/src/lib/bookingRules.ts:29`), but `getBooking` sends them beside `policy` (`token/getBooking.ts:68-69`; `CancellationPolicySchema` has neither, `contracts/common.ts:67-75`; `WireBooking` in `web/src/api/types.ts` neither). So the warning "This counts as a missed appointment." (`cl6.warn.title`), "counts as missed" on Bk-9 (`bk9.cancel.lateCounts`) and the `br.lateCounts` rule never show, and the done screen adds "This one counts as a late cancellation." (`cl6.doneText.counts`, `CancelPage.tsx:77`) after every late cancel, whether the server recorded a mark or not (`token/cancelBooking.ts:53-56`). The comment at `CancelPage.tsx:38-39` is out of date since a7325de3. Needs: the web reads the top-level fields (type and parse); the done line only when the booking's policy counts it; an e2e of both | P1 | 🔧 790a6c7c; open | docs/flows/journeys.md J11 |
| JOURNEY-16 | Reschedule request outliving its visit | Nothing closes an open reschedule request when the visit is canceled or moved by either side (`token/cancelBooking.ts`, `token/rescheduleBooking.ts`, `owner/cancelBookingByOwner.ts`, `owner/moveBookingByOwner.ts` never touch it; only the purge, `jobs/steps/purgeBookings.ts:10`). Bk-9 then shows "You asked to move this to {when}. Until {name} says yes, this time stays yours." over a canceled visit (`web/src/routes/manage/ManagePage.tsx:247-252`, no `active` check; `token/getBooking.ts:82-84`); in the app the card and the badge stay (`Models/Inbox/InboxSnapshot.swift:24-26`), and Accept or Decline fail with BOOKING_NOT_ACTIVE (`owner/respondRescheduleRequest.ts:42-44`), shown as a sync error; after her own move an Accept moves the visit again. Needs: the request closed (withdrawn) on any cancel or move; the web and the app show only requests of an active visit | P2 | 🔧 905592a0 app part (Accept / Decline of a request whose visit was canceled or moved say so and clear it; a start that differs from currentStart closes it); server part: w4-web; 🔧 bedcbe20 | docs/flows/journeys.md J11 |
| JOURNEY-17 | The client's own changes leave no trace | The client gets no e-mail when she moves or cancels her own visit or asks for a move (no e-mail in `token/rescheduleBooking.ts`, `token/cancelBooking.ts`, `token/requestReschedule.ts`): the last e-mail she holds shows the old time, and "Request sent" lives only on the page. client-web.md lists it as 🟡 with no id. Needs: "Your appointment moved" / "Your appointment is canceled" e-mails with the booking facts and her link (manage, or rebook after a cancel), and "We sent your request" for a move request, inside the per-booking link cap | P2 | 🔧 56d8ef01; open | docs/flows/journeys.md J11 |
| JOURNEY-18 | Her reminder after the client's move | A move by the client (or her Accept of a request) keeps the visit's `reminderSentAt` and `reminderMarkedSentAt` (`Models/Inbox/BookingImporter.swift:146-200`; her own move clears both, `Models/Agenda/AppointmentTransitions.swift:36-37`), so Reminders ready skips the visit (`Models/Notifications/NotificationPlanner.swift:135`) and the visit says reminded, while the WhatsApp she sent named the old time. Needs: both cleared when the server's start changes, so the visit comes back to Reminders | P2 | 🔧 639ac430 + 164cb8fd; open | docs/flows/journeys.md J11 |
| JOURNEY-19 | Booking activity and waitlist after a move | Her own Accept of a reschedule comes back to her as "{name} rescheduled" and a badge (`Managers/Inbox/BookingSyncService.swift:366-372` marks nothing seen); a moved and then confirmed booking always reads "rescheduled" (`Screens/Alerts/Support/BookingActivity.swift:61-63`); the card gives the new time without the old one; a client's move frees her old time, but the waitlist is matched on cancels only (`triggers/handleBookingWritten.ts:51-55`, `lib/waitlistMatch.ts` reads the new start). Needs: her answers marked seen; "from → to" on the card; a waitlist match on the time a move freed | P3 | 🔧 585e491b (her Accept marked seen; waitlist match on the time a move freed); "from → to" on the card and moved-then-confirmed order left | docs/flows/journeys.md J11 |
| JOURNEY-20 | Copy | For the copywriter: `appointment.message.noShow` "we missed you today" (sent days later too); `bk10.whyText` names missed appointments also when the pause is her "Online booking stopped" (`lib/rules.ts:179`); `quickReplies.default.comeBack.text` "I have a few openings this month" with no look at her calendar; `bk9.late.knows` "{name} knows." (the server only sends a push); `cl5.closed.text` "is not asking for a check-in" when the page is opened before the visit end (JOURNEY-13) | P3 | 🟡 `quickReplies.default.comeBack.text` 🔧 442bb32 (w4-settings wording kept at the w4-work merge); `appointment.message.noShow` 🔧 0f8ca06e; web keys bk10.whyText, bk9.late.knows, cl5.closed.text with w4-web; web items 🔧 13d980f6 (bk10.whyText only for the no-show cause, bk9.late.knows, cl5.closed.text); `quickReplies.default.comeBack.text` 🔧 442bb32 (w4-settings); `appointment.message.noShow` open (copywriter pass, Daily work) | docs/flows/journeys.md J8-J11 |

## Stale rows found on the way (for the owners of those maps)
Rows that still say open or ⛔ although the code is fixed; not edited here, so the parallel wave-4 slices own their files.
- daily-work.md: WORK-04 (backlog says open) → 🔧 ded76e96, and the 5.6 rows "Send aftercare to the client ⛔" and
  "Reaction noted 🟡"; 3.2 "No-show / cancelled visit: Message only ⛔" → WORK-06 🔧 257c523; 2.12 "Long wait notice,
  text only" → WORK-24 🔧 de45d471; 3.7 "Done: Done 🟡" → WORK-23 🔧 1aa77ae5; 5.5 / 5.6 "Come back in feeds nothing
  ⛔ RT-04" and 2.7 "walk-ins never count", "a fixed 60 days" → WORK-02 🔧 f6d1bdc, WORK-27 🔧 c7bd8a8d; 4.9 "Follow
  up... read by nothing ⛔" → WORK-03 🔧 30a3fdc, d7eba0d.
- clients.md: CLI-01 is half done (b509ce8); its row and the hand-off rows (`clients.md` "Alerts, mailbox cards" and
  "Check-in ... only Handled") should keep only what J10 says is left.
- client-web.md: WEB-01 "the app must still publish `whatsappE164`" → done (1a7e0100, 9068580c, e2e fd03100); the
  "How the client reaches the professional" table and the Bk-1, Bk-10, Bk-9, Cl-9, Cl-6, Cl-3 "no button / Absent" rows
  → 🔧 5f9e935; Cl-5 "Reached from ... ⛔" and the "After the visit" e-mail row → WEB-03 🔧 6a000bc; Bk-9 "a declined
  reschedule request ... no word" and the "Reschedule request declined ⛔" e-mail row → WEB-07 🔧 daa7f55; WEB-20's
  WhatsApp promises (`bk10.sentText`, `cl3.sentText`, `cl9.doneAskedText`) now say e-mail (daa7f55).
- business-settings.md: the SET-02 screen rows ("read nowhere", "server pushes ignore them") → 🔧 782fa3b.

## Not covered
- Nothing was run (read only); background delivery of pushes and the iOS limits behind JOURNEY-03 need a device check.
- StoreKit edge states, the second-setup check of ENTRY-05 and visual checks stay outside these journeys.
