# Flow map: Home, Alerts, the inbox and notifications

Home (2.1), Alerts (2.4) with its request, waitlist and booking-activity parts, the inbox screens (2.9 Waitlist, 2.10
Booking request, 2.11 Reschedule request), and every notification with where its tap lands. What
[daily-work.md](daily-work.md) already maps is linked, not repeated: Appointment (3.2), Before you start, Running late,
New appointment (3.1), the visit form and Saved step, This week (2.6), the follow-up queue (2.7). The "From your
clients" mailbox cards are mapped in [clients.md](clients.md) (hand-off section) and in
`docs/agent-notes/flow-mailbox.md`. Rulers, legend and template: [README.md](README.md). Read on `flow-completeness`
at `af6afb8`; docs only. Paths are under `BelloHub/Screens/` unless written in full.

Audit findings of this area verified as fixed (not re-reported): HOME-INBOX-01 notification taps (7f99c60, see the
table below); HOME-INBOX-02 / 16 the mailbox cards name the client and lead to the next step (b509ce8); HOME-INBOX-05 a
paying professional is never held, D61 (602639f, 42b0ed0); HOME-INBOX-06 a declined reschedule is e-mailed (daa7f55);
HOME-INBOX-07 online bookings over a hand-added visit show in "Needs your attention" (a76ff39, 4abd555);
HOME-INBOX-10 (part) booking activity section (4abd555); HOME-INBOX-11 unanswered verified requests expire after 48 h or
at the start, the client is told (56ee2e2, server); HOME-INBOX-15 (part) the sync banner on Home and Calendar (4abd555);
HOME-INBOX-17 the Alerts tab badge (4abd555; mailbox items not counted, HOME-03).

## Home

### 2.1 Home  (Home/)
Reached from: the Home tab (the app opens here); the follow-up notifications (they open 2.7 on the Home stack).
Purpose: today at a glance, and the one thing to do next.
Next step shown: the orange round action (D162, `HomePrimaryAction`): Open before a visit of today, Register during it, Book with nothing left today; while her page is not online the "Put my page online" offer - 🟡 (HOME-01: 🔧 dddcdb95; left: "Share your link" on a clear day once live)
Taps from Home: 0.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Book (round action) | 3.1 | yes | 🔧 D162 | daily-work.md 3.1; was New appointment; also while the day loads or fails |
| Register (round action) | during a visit, its form; otherwise client picker → visit form | yes | 🔧 D162 | Was Register visit, always the picker |
| Offer: new clients waiting (D61): See plans / See requests / Not now | Plan sheet / the one request (2.10) or Alerts / away until a new held request | yes | 🔧 w5-waiting, D162 | First of the offers; one offer shows at a time (`HomeOffer`). A count and a sum, never a name |
| Offer: free registrations: See plans / Not now | Plan sheet / away for that count | yes | 🔧 D162 | Same place in the order as new clients waiting |
| Offer: page not online: Put my page online / Open | goes online / Booking page | yes | 🔧 dddcdb95, D162 | Before the card; the others go after the list |
| Avatar | Quick access sheet: profile (with the iCloud-full line that opens Privacy and security while iCloud is full, D123), booking-link card (Copy, Share, Go online, Choose an address), 8 settings rows, Lock now, All settings | yes | ✅ | While the page is not live, the Home card "Put my page online" leads there too (HOME-01, dddcdb95) |
| Sync line | what has not reached the server | informs; page out of date opens Booking page | 🔧 4abd555, D125 | One place for notices under the greeting (`home.notices`, `HomeNotices`): offline / waiting are status lines, a page out of date an action line; server lines only; iCloud full is the avatar's amber badge, on its outer edge so it never covers the initials (HOME-2, HOME-3, D123) |
| Time-zone notice | use the phone zone / keep / Language and region | yes | ✅ | 🔧 a13554ed: Language and region opens on the More stack, one Back path (HOME-09); D125: the card became Calendar's row with its menu, first in Home's notice place |
| Next visit card | Appointment (its first row opens the client) | yes | 🔧 D162 | The client row used to open the record; now the whole card opens the visit. "Last time" in the ten minutes before |
| Open / Late (round actions) | Appointment / Running late | yes | 🔧 D162 | Late only for a visit of today that holds its time |
| Clear day: "Your day is clear / New bookings will show up here." | the "Put my page online" card above it while the page is not live; "Share your link" under it once live (the system share sheet with her booking message, `home.empty.shareLink`) | yes | ✅ | HOME-01 (HOME-INBOX-18): 🔧 dddcdb95 "Put my page online"; ✅ W4 C2 "Share your link" (D315) |
| To sort out: booking requests | one request opens itself, several switch to Alerts | yes | 🔧 a13554ed | HOME-09 |
| To sort out: time for the waiting list | 2.9 | yes | 🔧 789d675d | HOME-08; the clock (D167) |
| To sort out: reminders / unfinished visits / people to reach out to / birthdays | 2.7 on its filter | yes | 🔧 D162 | Birthdays have their own line |
| Offer: turn on notifications | system prompt, then reminders planned | yes | 🔧 baabac9a, D162 | Last of the offers. When a visit is coming or her page is online; the same offer on Booking page and Share your link (ENTRY-02); Alerts keeps it while another offer shows |
| To sort out: visits to close | one: opens in place (Completed, No-show, Cancel); several: Alerts | yes | 🔧 D162 | daily-work.md wave-1 list |
| To sort out: records to finish | one: visit form; several: Alerts | yes | 🔧 D162 | Up to three were one tap away; several are two |
| Rest of today rows | Appointment | yes | ✅ | |
| To sort out: answers to see | one client: her record; several: Clients on To review | yes | 🔧 D162 | New |
| To sort out: See all | Alerts, or the pushed list while there are answers to see | yes | 🔧 D162 | |
| This week row | 2.6 | yes | ✅ | daily-work.md 2.6 |
| Pull to refresh | digest, message logs, the inbox and the mailbox | yes | 🔧 a13554ed | HOME-09 |
States: loading - the new shape in grey, with Book and Register; error - Try again, Book and Register; empty - the clear day, with "Share your link" once the page is live (HOME-01, D315);
offline - the sync banner says what waits; done - n/a.
Friction: on the first day Home leads with "Put my page online" (HOME-01, 🔧 dddcdb95); once the page is live a clear day offers "Share your link" (D315).
Copy issues: `home.empty.message` promises bookings while the page may be offline.

## Alerts

### 2.4 Alerts  (Alerts/)
Reached from: the Alerts tab (badge: requests, reschedules, refused moves, overlaps, booking activity); Home "See all"
rows; most notification taps.
Purpose: everything that waits for her answer, in one list, each with its action.
Next step shown: one card of rows per category (🔧 flow/areas, D166): a row with one thing to open is the button, with a
chevron; a decision keeps its buttons (Log a reaction, Export their data...). Three rows then See all for activity, tried to
book, visits to close and records - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Permission strip | system prompt / Settings | yes | ✅ | |
| Needs your attention: refused move | Choose another time / Message / Keep | yes | 🔧 a76ff39 | daily-work.md 3.2 |
| Needs your attention: overlap with a visit she added | the visit to move | yes | 🔧 4abd555 | |
| Requests: booking request row | 2.10 | yes | ✅ | 🔧 a13554ed: "Not verified" and the expiry on the row (HOME-INBOX-22, HOME-09) |
| Requests: reschedule row | 2.11 | yes | ✅ | |
| Requests: waitlist row | 2.9 | yes | ✅ | |
| Booking activity: booked, cancelled, moved, confirmed, running late | the row opens the visit, plus Reply (late), Offer the time (a cancel the waitlist fits) or Message; Done; Mark all as seen (a toast with Undo, TS-04 🔧 w5-ts4 cc1102f9) | yes | 🔧 41c4c131 | HOME-07 |
| From your clients (check-in, data request, health form, unmatched form) | their actions; "I want to talk to you" offers Message (her chat) as the one step (D312) | yes | 🔧 b509ce8 | clients.md hand-off section; ringing: HOME-02, HOME-03; closing the loop with the client: JOURNEY-01 🔧 8f20ff80, D73 (answer-by only where verified), D99 (per-market deadlines, w5-lg1), D74 (Tell after a confirmed deletion) |
| Visits to close / To finish (CV-EN1, D314) | sheets / Register where the draft ends | yes | ✅ W5 closing (D333b) | First on Alerts, above To send. Scroll target of "Records to finish" taps; a draft row says "Service · draft from 3 Dec" with the small "Continue" glass |
| Coming up: the row | 3.2 Appointment (push) | yes | 🔧 APPT-1 | D127: the appointment holds what Before you start showed |
| To send (D176): Send one by one | the one-by-one sheet, the messages due now with a phone | yes | 🔧 flow/send-queue | At the top; "To reach out" went |
| To send: a row's Send / SMS | the one-by-one sheet, starting on that message | yes | 🔧 flow/send-queue | At most 3 rows |
| To send: a row's Add (no phone) | the client's edit sheet | yes | 🔧 flow/send-queue | Skipped by one by one |
| To send: See all, the line for the rest, the calm line | See all (2.4a) | yes | 🔧 flow/send-queue | "Nothing to send now. Next: 17:30." |
| Updates header | (header only) | n/a | ✅ W4 C2 (#18, D314), W5 closing | Only when To send shows and a section below it draws a row (To finish sits above, so it does not count): never a heading with nothing under it |
| Answers to review (P6, D231) | the answer's review (F16), which reviews it; a health form's answers (D173), which marks it seen; a consent signed by link opens its signed copy, which marks it seen (D231, 2026-12-10) | yes | 🔧 flow/forms-copy | First under Updates; the row leaves once opened; no filter; health forms moved here from From your clients; MailboxAlertsUITests covers the consent row |
| To send: Reminder to answer (P6, A28) | the one-by-one sheet with the reminder text | yes | 🔧 flow/forms-copy | A link sent 2 days ago and not answered |
| Pull to refresh | inbox + mailbox + digest | yes | ✅ | |
States: loading skeletons; error with retry; empty "No alerts / Booking requests and reminders will show up here." (no
action, fine: nothing waits); offline: cached cards, the sync banner lives on Home and Calendar only.
Copy issues: `alerts.subtitle` lists reminders, visits and contacts but not requests or client messages.

### 2.10 Booking request  (Inbox/BookingRequest/)
Reached from: Alerts card; the "New booking request" push (opens it directly when the request is on the iPhone).
Purpose: say yes or no to a time a client asked for, knowing who she is and why it waits.
Next step shown: Approve (primary), Decline (secondary) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Summary: client, service, time, note, "Cancels often" | information | yes | ✅ | |
| Reason notice (no-show limit / plan needed / held for plan / new client) + See history | NoShowHistory | yes | 🔧 42b0ed0 | D61 |
| Not verified badge, release time | information | yes | ✅ | |
| Reset no-show count switch | sent with the approval | yes | ✅ | |
| Suggest another time | SuggestTimeSheet: server holds the time, then "Open in WhatsApp" (the chat of the number the person typed, link and note ready; "Another way": SMS or share sheet, D179) takes the place of the button that kept it (D170) | yes | 🔧 0fbadc6d, flow/direct-whatsapp | The held time stays in the inbox snapshot until it expires: "Send the link again" on the request, a card on Alerts (HOME-05) |
| Approve | queued → server → client e-mail; paywall for a new client past the free ten | yes | ✅ | After an answer, Open visit and Message <name> (HOME-04, 🔧 4d594f43) |
| Decline | confirmation (Decline / "Suggest another time instead" / Cancel) → queued → client e-mail | yes | 🔧 4d594f43 | Asks first, since it e-mails the client (HOME-04) |
| Next step: Send health form / Later (A30, D237) | 3.6 Message on the health form for the new visit / hides the card | yes | 🔧 P7 | Only after accepting a phone she did not have, once the visit is on the iPhone and no form came from the page (`HealthFormNotice`, D313) |
States: loading; missing ("answered elsewhere"); sending (offline says so); accepted / declined / withdrawn notices;
error inline.

### 2.11 Reschedule request  (Inbox/RescheduleRequest/)
Reached from: Alerts card; the "New reschedule request" push.
Purpose: accept or decline a move the client asked for after her window.
Next step shown: Accept / Decline - ✅; when the time is taken Choose another time (Reschedule of her visit) with a free/busy line - 🔧 905592a0 HOME-06. A decline is e-mailed (🔧 daa7f55). The face and colors are the client's, as everywhere (🔧 D167); 2.10 too when the phone is a client's.

### 2.9 Waitlist  (Inbox/Waitlist/)
Reached from: the Alerts waitlist card; the "Waitlist update" push; the Home "To sort out" waitlist row (HOME-08, 🔧 789d675d); Cancel and Block time offer the freed time (WORK-09, 🔧 0002ccc6, c6736a2e).
Purpose: offer a freed time to the people waiting.
Next step shown: Offer / Offer to everyone, then Send (WhatsApp with the hold link) - ✅; the offer is kept until it expires, also after she leaves (HOME-05, 🔧 0fbadc6d).
Friction: none for the offer itself (Send again, Offer again: HOME-05, 🔧 0fbadc6d); every open time, each person's own
service and "Offer a time" for people no open time fits (HOME-08, 🔧 789d675d).

### 2.4a Send queue: See all  (SendQueue/)
Reached from: Alerts' "See all", the line for the rest and the calm line.
Purpose: the whole day of messages, in order. Next step shown: "Send one by one" with its count.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Send one by one | the one-by-one sheet | yes | 🔧 flow/send-queue | |
| Now: Send / SMS / Add | the sheet on that message / the client's edit sheet | yes | 🔧 flow/send-queue | Late ones say "Late"; returns say "Waiting for N days" |
| Later today, the next days | (rows with their time) | n/a | 🔧 flow/send-queue | |
| Done today: I didn't send it | the message is back in Now (toast) | yes | 🔧 flow/send-queue | |
| Left behind today: N | opens its rows; Send anyway opens the sheet | yes | 🔧 flow/send-queue | Never on Alerts |

### 2.4b Send one by one (sheet)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Open in WhatsApp / Send by SMS | the chat with the text ready; the next message on return | yes | 🔧 flow/send-queue | The channel she used with that client last; share sheet when neither opens |
| Edit the text | an editor in place | yes | 🔧 flow/send-queue | Text from her quick replies, written when it opens |
| Another way: SMS, call or copy | native menu | yes | 🔧 flow/send-queue | |
| Later: in 1 hour, tonight, tomorrow | the next message (toast with Undo) | yes | 🔧 flow/send-queue | |
| Don't send / Never send this to this client | the next message (toast with Undo) | yes | 🔧 flow/send-queue | |

### Messages to send (More, Messages)
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Tell me when messages are waiting | switch | yes | 🔧 flow/send-queue | |
| One switch and one time per kind | switch, time picker or hours menu | yes | 🔧 flow/send-queue | The reminder uses her reminder switch and hour |

## Notifications and their taps

Lock-screen texts name the event only (no client name, service or time) and the payload carries kind and id only
(`Models/Notifications/NotificationRoute.swift`). A tap waits in `NotificationTapService` until the app is unlocked,
then `NotificationDestination` opens the tab and the screen (🔧 7f99c60, T1).
| Notification (en) | Source | Rings when | Tap opens | Status | Note |
|---|---|---|---|---|---|
| New booking request awaiting your approval | server push, `booking` + `request` | a request is created | 2.10 (Alerts if not synced yet) | ✅ | The permission is offered once her page is online, so day one is not silent (ENTRY-02, 🔧 baabac9a) |
| New booking confirmed through your page | server push | a confirmed online booking | the visit (Calendar stack) | ✅ | |
| A client canceled / moved an appointment | server push | client action on the web | the visit | ✅ | Booking activity card too |
| A client confirmed they're coming | server push | "Will you be there?" yes | the visit | ✅ | |
| A client is running late | server push (time-sensitive) | client chip on the web | the visit | ✅ | Reply on its card 🔧 41c4c131 (HOME-07) |
| New reschedule request | server push | request after the window | 2.11 | ✅ | |
| Waitlist update | server push | a client cancels and someone on the waitlist could take the time | 2.9 | ✅ | |
| Something new from a client (mailbox item) | server push, generic (D67), quiet hours hold it | a new check-in (unless "Client check-ins" is off), form or data request (always, D71) | the item on Alerts | 🔧 | HOME-02: 1d99874 server, 515b7dc6 app (no double ring) |
| Check-in received | local fallback, after the mailbox opens the item | "Client check-ins" on, quiet hours hold it (D66-3) | its card on Alerts | 🔧 515b7dc6 | Only when the server did not ring; the server's generic alert rings with the app closed (HOME-02, 1d99874) |
| Health form received | local fallback, after import | always, quiet hours hold it | the form's answers over the client's record (P6) | 🔧 515b7dc6 | Same: only when the server did not ring (HOME-02) |
| Form answer received (server push or local fallback) | generic text, unchanged | always, quiet hours hold it | the answer's review over the client's record (P6, F16), which reviews it | 🔧 flow/forms-copy | D231 |
| Data request received | local fallback, after the mailbox opens the item | always (D71), quiet hours hold it | its card on Alerts | 🔧 | HOME-03 0505a6e5, D71 |
| Your next visit is about to start | local, planned | before each visit | the Appointment | ✅ | |
| Your day | local, daily summary switch | once a day | Calendar today | ✅ | |
| Reminders ready | local | the day before, her hour | 2.7 Reminders | ✅ | She sends them herself (D57). Replaced by "Messages to send" once the send queue plans its notices (D176) |
| N messages to send | local, "Tell me when messages are waiting" | when messages come due, at most 2 a day, never on a day off, never while she is in the app | Alerts | 🔧 flow/send-queue | No title, no client name (D176) |
| Records to finish | local | records owed | Alerts, scrolled to "Records to finish" | ✅ | |
| Birthdays tomorrow | local | the day before | 2.7 Birthdays | ✅ | |
| Follow-ups due | local, switch | returns due | 2.7 Returns | ✅ | |
| Time to check in | local, "Remind me tomorrow" on the Saved step | the next day 10:00 | the client's record | ✅ | No switch: she asked for it |
Not covered: no UI test drives a real tap (unit tests cover each route); background delivery of silent pushes
depends on iOS budgets and needs a device check.

## Backlog items

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| HOME-01 | Home, first day | A clear day says "Your day is clear / New bookings will show up here" with no action (`Home/HomeContentView.swift:152`), and nothing on Home says her page is not online yet: after the setup the first-day goal (a first online booking) has no visible next step; the way is avatar > link card > Go online, or More > Booking page (HOME-INBOX-18). Needs: a Home card while the page is not live, "Put your page online" with what is missing (6.7 readiness, D62-1 WhatsApp for clients); once live and the day is clear, "Share your link" (6.8) | P1 | ✅ W4 C2 (D315, "Share your link" on a clear day once live) + 🔧 dddcdb95 (Home card "Put your page online" while the page is not live, opens Booking page); left: "Share your link" on a clear day once the page is live (the day shows only its empty state; wave 5 AL-02) | audit home-inbox.md HOME-INBOX-18 |
| HOME-02 | Mailbox alerts | "Check-in received" and "Health form received" are local alerts the app posts after it opens the sealed item, and the server push for a mailbox item is silent (`firebase/functions/src/push/fcmMessage.ts:21`, docs/06 §3.5); PushService listens only while the app is unlocked (`Screens/Main/RootView.swift:169,184`). With the app closed or locked, a reaction check-in waits without a sound until she opens Bello Hub, while D66-3 says every check-in rings. Needs: a visible generic push for a new mailbox item ("Something new from a client", loc-key only, no name, held by quiet hours on the server once w3-server has them), keeping the content sealed | P1 | 🔧 1d99874 (D67, server: visible generic alert `push.mailbox.new`, payload `alerted=1`, held by quiet hours) + 515b7dc6 (app: no local alert for an item the server rang, learned per user; a tap opens the item) | docs/flows/home-and-alerts.md |
| HOME-03 | Alerts badge, data requests | The Alerts badge counts booking items only (`Alerts/Support/AlertsBadge.swift:11-15`): check-ins, health forms waiting for a client and data requests add nothing. A data request (copy or deletion) never rings either (`Models/Notifications/MailboxNotification.swift` has form and check-in only). Needs: unhandled mailbox items in the badge; a generic local alert "A client asked about their data" while the check-ins switch is on | P2 | 🔧 0505a6e5 (badge counts check-ins, data requests and items to open or match; generic data-request alert while the check-ins switch is on) | docs/flows/home-and-alerts.md |
| HOME-04 | Booking request | Decline is one tap with no confirmation although it e-mails the client (`Inbox/Components/RequestAnswerBar.swift:19`, HOME-INBOX-12); after Approve the screen ends on "Approved. The visit is in your calendar." with no Open visit or Message (HOME-INBOX-09). Needs: a confirmation with "Suggest another time instead"; after an answer, Open visit and Message <name> | P2 | 🔧 4d594f43 (Decline asks, with "Suggest another time instead"; after an answer Open visit and Message <name>) | audit home-inbox.md HOME-INBOX-09, 12 |
| HOME-05 | Suggest a time, waitlist offers | The hold key of a suggested time and of a waitlist offer lives only in the screen's memory (`BookingRequestViewModel.suggestion`, `WaitlistViewModel.results`): leaving the screen loses the link, and an "Offered" person can never be offered again (HOME-INBOX-03, 04). Needs: offers in flight kept in the inbox snapshot until they expire, with Send again / Offer again | P2 | 🔧 0fbadc6d (offers and suggested times kept in the inbox snapshot until they expire; Send again, Offer again, Alerts card) | audit home-inbox.md HOME-INBOX-03, 04 |
| HOME-06 | Reschedule request | When the asked time is taken only Decline is left (`Inbox/RescheduleRequest/RescheduleRequestContentView.swift:70-76`); no Choose another time (Reschedule of the linked visit) and no free/busy line (HOME-INBOX-13) | P2 | 🔧 905592a0 (Choose another time opens Reschedule of her visit; a free/busy line for the asked time; a request the server closed reads closed) | audit home-inbox.md HOME-INBOX-13 |
| HOME-07 | Booking activity | Activity cards offer Open only (`Alerts/Sections/BookingActivitySection.swift:46-55`): "is running late" has no Reply, "cancelled" no Offer the time to the waitlist (HOME-INBOX-10 rest, WORK-09) | P2 | 🔧 41c4c131 (late → Reply; cancelled → Offer the time when the waitlist fits it, else Message) | audit home-inbox.md HOME-INBOX-10 |
| HOME-08 | Waitlist | The board shows one open time (the earliest cancellation) and offers the cancelled service, not the person's own; people without an open time have only Remove; reachable only from Alerts (HOME-INBOX-14) | P2 | 🔧 789d675d (every open time, the person's own service, Offer a time for the others, Home row; unit tests green, 48927d12) | audit home-inbox.md HOME-INBOX-14 |
| HOME-09 | Home small hand-offs | "Booking requests" row only switches to Alerts (one request could open itself); reach-out preview rows are inert; pull to refresh on Home does not sync the inbox and mailbox; Language and region opens with two different Back paths (HOME-INBOX-19, 20, 15 part, 21) | P3 | 🔧 a13554ed (one request opens itself; reach-out rows act; pull to refresh syncs inbox and mailbox; Language and region opens from More; Not verified and expiry on the card) | audit home-inbox.md HOME-INBOX-15, 19-21 |

Linked, tracked elsewhere: WORK-09 (Cancel and Block time hand off to the waitlist), CLI-10 (data request card; done
by flow-mailbox b509ce8, the row in clients.md still says open), ENTRY-02 (permission on day one).

## Not covered
- Quick access sheet rows beyond what they open (one screen per setting, the same as More).
- Interface-language change while an inbox screen is open; multi-device answer races beyond `InboxRequestPhase`.
- Visual checks (Dynamic Type, dark mode, VoiceOver order, Arabic layout): nothing was run. VoiceOver (w5-axv): Home's
  "Appointments" rotor and Alerts' "Waiting for you" rotor, clean spoken labels; the rotor itself is checked on the
  iPhone (XCUITest cannot turn it).
