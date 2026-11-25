# Journeys (end to end)

Whole paths across screens and systems (app, server, web, e-mail, notifications), step by step, with the taps and
where each one stops short. Each step points to the area map that owns its screen; open items are the backlog ids of
those maps. Rulers and legend: [README.md](README.md). Read on `flow-completeness` at `af6afb8` (after wave 2 and
D66); docs only, nothing run. "She" is the professional; the person booking is "the client".

Area maps: [entry-and-account.md](entry-and-account.md), [home-and-alerts.md](home-and-alerts.md),
[daily-work.md](daily-work.md), [clients.md](clients.md), [business-settings.md](business-settings.md),
[client-web.md](client-web.md).

| # | Journey | Reaches its end? | Blocking items |
|---|---|---|---|
| J1 | First day: install to the first online booking | yes, with a search for the way | HOME-01, ENTRY-01, ENTRY-02, D62-1 setup field (w3-settings) |
| J2 | A client books on the web, the visit is closed, the check-in comes back | yes | HOME-02, WORK-04 rest, RECORDS-TREATMENT-03 server part (w3-server) |
| J3 | A regular client comes back | yes | WORK-16, WEB-06, WEB-10 |
| J4 | A client asks for her data | inside the app only | JOURNEY-01, HOME-03, HOME-02, CLI-12 |
| J5 | She changes iPhone | yes with a backup or transfer; no without | ENTRY-05, PRIV-01, ENTRY-02 |
| J6 | She reaches the 11th client and pays | yes; the save must be tapped again | SET-07 / CLI-13 |
| J7 | She deletes her account | yes; billing and her clients' visits are left behind | ENTRY-03, ENTRY-04, PRIV-04 |

## J1 First day: install to the first online booking
| Step | Where | What happens | Taps | Status | Item |
|---|---|---|---|---|---|
| 1 | App Store → Welcome | Sign in with Apple, one sheet | 2 | ✅ | |
| 2 | Setup: About, Profession, Services | name (from Apple), region, profession, one service | 3-6 | ✅ | |
| 3 | Ready | "Your Bello Hub is ready"; the link card says "Ready once you go online" and does nothing | 1 (Go to Home) | 🟡 | ENTRY-01 |
| 4 | Home | "Your day is clear / New bookings will show up here": no step, nothing says the page is offline | 0 | ⛔ | HOME-01 |
| 5 | More → Booking page (6.7) | readiness checklist: address, workplace (optional), services ✓, hours (starter week flagged) | 2 | ✅ | business-settings.md 6.7 (SET-03 🔧) |
| 6 | Share your link (6.8) → address | chooses her address | 2-3 | ✅ | |
| 7 | WhatsApp for clients | prefilled with her phone; with Apple sign-in there is no phone to prefill | 1-2 | 🟡 | D62-1: ask it in Business setup (w3-settings) |
| 8 | Go online | the page publishes | 1 | ✅ | |
| 9 | Share (Instagram bio, WhatsApp status, QR) | share sheet | 2 | ✅ | |
| 10 | Notifications | never asked yet (only on Home when a visit is coming) | - | 🟡 | ENTRY-02 |
| 11 | Client: Bk-1 → Bk-8 | service, time, details, e-mail code, booked (or "she will confirm") | client | ✅ | client-web.md |
| 12 | Push "New booking confirmed through your page" / "...request awaiting your approval" | silent if step 10 never happened; tap opens the visit or 2.10 | 1 | 🟡 | ENTRY-02 |
Total from install to online: about 15 taps over five screens, with step 4 the place where she must already know
where the page lives.

## J2 A client books on the web → the visit is closed → the check-in comes back
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Web Bk-1..Bk-8 | the client books; e-mail with her personal link `/m/{token}` | ✅ | client-web.md |
| 2 | Server → push → app sync | the visit lands in Calendar and Home; a new phone becomes a client (counts one registration, D42) | ✅ | |
| 3 | (her approval, when it waits) | 2.10 Approve / Decline / Suggest another time | 🟡 | HOME-04, HOME-05 |
| 4 | Day before | the client gets the reminder e-mail (D62-4); she gets "Reminders ready" to send by WhatsApp herself | ✅ | WEB-13 🔧 c3f8385 |
| 5 | Client: "Will you be there?" / running late | push to her, card in Booking activity | ✅ | HOME-07 (no Reply) |
| 6 | "Your next visit is about to start" | tap → Appointment → Before you start | ✅ | daily-work.md 3.2 |
| 7 | Register visit → visit form → Finalize | the record is tied to the booking (RT-01 🔧) | ✅ | daily-work.md |
| 8 | Saved step | Book return (keeps service), Send aftercare (her service's aftercare text only, D66-2, and the check-in link), reaction steps | ✅ | 🔧 ded76e9; WORK-04 rest |
| 9 | Mark completed | the booking completes; reaches the server | ✅ | |
| 10 | Client: check-in page (Cl-5) from the aftercare message | sealed answer to the mailbox | ✅ | 🔧 6a000bc (link after the visit), 99fbb29 (`getFormContext` `checkIn.available`), 5b84650 (a hand-added visit is registered for the link) |
| 11 | Server → **silent** push → mailbox | rings "Check-in received" only if the app was open or unlocked recently | ⛔ | HOME-02 |
| 12 | Alerts card "Name · Service, day" | Log a reaction / Book a check visit / Message / Open record / Mark as handled | ✅ | 🔧 b509ce8 |

## J3 A regular client comes back
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | 2.7 To reach out: Return due (from "Come back in N weeks" or the service interval) | Message (with her link) or Book | 🟡 | WORK-02 🔧 f6d1bdc; Book drops the due service (WORK-16) |
| 2 | Client books again | from the page, or from Book again on her visit page (only after a cancel or decline) | 🟡 | WEB-06; Cl-3 pickers show only 10-12 days (WEB-10) |
| 3 | Server | same phone = known client: never held by the free allowance, never counted again | ✅ | D42 (3), D61 |
| 4 | App | the visit attaches to her record by phone | ✅ | |
| 5 | Before you start | previous visit, allergies she noted, pre-visit checks | 🟡 | WORK-15 (checks are text only) |
| 6 | Saved | Book return keeps service and visit type | ✅ | 🔧 d7cbba0 |

## J4 A client asks for her data
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Client: Cl-7 "Your information" (`/m/{token}/data`) | copy or deletion, sealed; "Request sent" (forgotten on reload) | 🟡 | WEB-19 |
| 2 | Server → silent push → mailbox | no notification at all for a data request | ⛔ | HOME-03, HOME-02 |
| 3 | Alerts "From your clients" | matched by phone only; else Choose the client | ✅ | 🔧 b509ce8 |
| 4 | Export their data → 4.10 Export record | PDF with forms, patch tests and preferences (D62-3) | ✅ | clients.md 4.10 |
| 5 | Share sheet | she picks WhatsApp or Mail herself; no hint that the file goes to the client | 🟡 | JOURNEY-01 |
| 6 | Deletion: Delete data (own confirmation) | records and photos deleted here and on the server; her future online visits are deleted silently | 🟡 | CLI-12, CROSS-SYSTEM-11 |
| 7 | Card marked handled | the client is never told it is done | ⛔ | JOURNEY-01 |
A client without a link (never booked online) asks by message: More → Privacy only describes the path ("From the
client's profile, under Edit"), PRIV-03.

## J5 She changes iPhone
| Step | Where | What happens | Status | Item |
|---|---|---|---|---|
| 1 | Quick Start transfer or iCloud / computer backup | the app's data moves with the iPhone: the sealed vault, photos, settings | ✅ | No CloudKit copy until wave 5 (D2) |
| 2 | First launch | the key comes with iCloud Keychain (D63) → Locked → Face ID → Home | ✅ | Session restore from the moved Keychain: needs a device check |
| 3 | iCloud Keychain off or another Apple ID | Locked "No key on this iPhone" → 12-word backup key | ✅ | 7.9 |
| 4 | Plan | StoreKit entitlements follow her Apple Account (Restore on Plan if needed) | ✅ | |
| 5 | Free counter | the Keychain copy stays on the old iPhone; the vault ledger moves, so the count is kept | ✅ | D59 |
| 6 | Notifications and Apple Calendar | permissions start over; notifications are asked only when a visit is coming | 🟡 | ENTRY-02 |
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
| 2 | Plan | not mentioned; Apple keeps billing | ⛔ | ENTRY-03 |
| 3 | Continue → "Delete everything?" → Apple button | fresh Apple code, server deletion with token revocation | ✅ | |
| 4 | Server cascade | her page and bookings go; clients with upcoming visits get no e-mail; their links then show the expired page | ⛔ | ENTRY-04, WEB-05 |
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
