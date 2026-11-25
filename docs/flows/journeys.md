# Journeys (end to end)

Whole paths across screens and systems (app, server, web, e-mail, notifications), step by step, with the taps and
where each one stops short. Each step points to the area map that owns its screen; open items are the backlog ids of
those maps. Rulers and legend: [README.md](README.md). J1-J7 read on `flow-completeness` at `af6afb8` (after wave 2 and
D66), their statuses refreshed and J8-J11 added at `fe2a41c6` (after wave 3, w4-journeys); docs only, nothing run.
"She" is the professional; the person booking is "the client".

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
| J6 | She reaches the 11th client and pays | yes; the save must be tapped again | SET-07 / CLI-13 |
| J7 | She deletes her account | yes; the export is not complete and old client links lead nowhere | PRIV-04, WEB-05 (ENTRY-03 🔧 831fdfa, ENTRY-04 🔧 21bd4ef + 08969775) |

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
| 2 | Client books again | from the page, or from Book again on her visit page (only after a cancel or decline) | 🟡 | WEB-06; Cl-3 pickers show only 10-12 days (WEB-10) |
| 3 | Server | same phone = known client: never held by the free allowance, never counted again | ✅ | D42 (3), D61 |
| 4 | App | the visit attaches to her record by phone | ✅ | |
| 5 | Before you start | previous visit, allergies she noted, pre-visit checks | 🟡 | WORK-15 🟡 6346e625 (Send health form; consent and patch-test lines still text) |
| 6 | Saved | Book return keeps service and visit type | ✅ | 🔧 d7cbba0 |

## J4 A client asks for her data
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Client: Cl-7 "Your information" (`/m/{token}/data`) | copy or deletion, sealed; "Request sent" (forgotten on reload) | 🟡 | WEB-19 |
| 2 | Server → visible generic push → mailbox | the data request rings, even with Client check-ins off (D71), and counts in the Alerts badge | ✅ | HOME-03 🔧 0505a6e5, 5c38336d; HOME-02 🔧 |
| 3 | Alerts "From your clients" | matched by phone only; else Choose the client | ✅ | 🔧 b509ce8 |
| 4 | Export their data → 4.10 Export record | PDF with forms, patch tests and preferences (D62-3) | ✅ | clients.md 4.10 |
| 5 | Share sheet | she picks WhatsApp or Mail herself; no hint that the file goes to the client | 🟡 | JOURNEY-01 |
| 6 | Deletion: Delete data (own confirmation) | records and photos deleted here and on the server; her future online visits are deleted silently | 🟡 | CLI-12, CROSS-SYSTEM-11 |
| 7 | Card marked handled | the client is never told it is done | ⛔ | JOURNEY-01 |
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
| 8 | Without a backup, or after deleting the app | setup from zero, no "welcome back", the records stay only on the old iPhone | ⛔ | ENTRY-05; what she was told: PRIV-01 |

## J6 She reaches the 11th client and pays
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | New client / Import | "Your first 10 client registrations are free..." with "x of 10 used" | ✅ | Not on Plan or More (SET-07) |
| 2a | New client, the 11th | Save opens the paywall | ✅ | |
| 3a | Paywall → Continue with Yearly → Apple → "You are on Bello Hub Pro" | the primary turns into Manage subscription; she closes and must tap Save again | 🟡 | SET-07 / CLI-13 |
| 2b | Online, a new phone after the 10th | the server holds it "waiting for approval"; the client sees no word about plans | ✅ | D61 |
| 3b | 2.10 Approve | paywall; once she subscribes, the approval goes out by itself | ✅ | 🔧 42b0ed0 |
| 2c | Import beyond the 10th | the first ones import; "Import the other N" after the plan | ✅ | |
| 4 | After the plan | the hold flag goes off with the next count read; nothing else changes; existing clients were never locked | ✅ | D42 (4), D61 |

## J7 She deletes her account
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | More → Account → Delete account | offer: what goes, "Export my data first" | 🟡 | The export is not complete (PRIV-04) |
| 2 | Plan | the offer says Apple bills the plan, with Manage subscription | ✅ | ENTRY-03 🔧 831fdfa |
| 3 | Continue → "Delete everything?" → Apple button | fresh Apple code, server deletion with token revocation | ✅ | |
| 4 | Server cascade | confirmed visits to come are canceled and each client e-mailed first (the offer says how many); then her page and bookings go, and old links show the expired page | 🟡 | ENTRY-04 🔧 21bd4ef + 08969775; WEB-05 open |
| 5 | This iPhone | vault wiped, seed removed from the Keychain, settings cleared; the free counter stays (deleting never returns free slots, D42) | ✅ | |
| 6 | Session ends at once → Welcome with "Your account is deleted" | | ✅ | 🔧 26d24ed |

## Backlog items

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| JOURNEY-01 | Data request round trip | A client's copy or deletion request ends inside the app: after Export their data the file goes to a share sheet with no hint to send it to the client, after Delete the card closes itself, and the client is never told (the web page forgets "Request sent" on reload, WEB-19). Needs: after export or deletion from the request card, "Tell <name>" (client message with a quick reply: "Here is the copy of your data" / "Your data was deleted"), then Mark as handled | P2 | open | docs/flows/journeys.md J4 |

## Not mapped yet
The README's other journeys: a working day (late client, no-show, closing the day), a client who disappears, a
reaction reported after a procedure (J2 steps 10-12 cover its start), online reschedule and cancel inside and outside
the window. Their screens are mapped in daily-work.md and client-web.md.
