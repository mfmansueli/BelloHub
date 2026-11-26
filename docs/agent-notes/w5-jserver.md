# w5-jserver (wave 5, R1, J-server): SV-01..05

Branch `flow/w5-jserver` from `flow-completeness` (f2884868). Owns `firebase/functions/src` (not `messaging/`),
`web/src/routes/booking` (the plan says `routes/book`), `web/src/api`, new e2e files. Never pushed, never deployed.

## SV-03 signal shape (for J-app2, FT-08) — written first, before the code

Decided (D66 rule, recommended yes in the plan): when a client at her no-show limit books, or a client she paused
(the limit with "Pause online booking", or "Stop online booking" on the client) tries to book, the server leaves a
signal the app can read. Two shapes, both read by the app's existing Firestore listeners (owner-read rules, server
writes only):

1. **A booking made at the limit**: `bookings/{id}.noShowLimitReached: true`, written once when the booking is created
   (createBooking, rebook, a waitlist offer) and the booking's no-show policy is on and the client's count has reached
   the limit (any action: "Just tell me" makes it confirmed, "I approve each booking" makes it a request with
   `pendingReason: "noShowLimit"` as before). Absent otherwise (never `false`). The push stays the normal booking push
   (`push.booking.new` / `push.booking.request`), so no new lock-screen text. FT-08 reads the flag on the synced
   booking for its Alerts item.
2. **A paused try**: a document `bookingAttempts/{id}`, one per client and professional (id = SHA-256 of
   `attempt:<ownerUid>:<phoneHash>`, stable, so a second try updates the same document):
   ```ts
   {
     ownerUid: string;
     client: { name: string; phone: string /* E.164, as typed on the page */ };
     cause: 'noShows' | 'stopped';      // her limit with "Pause online booking" | "Stop online booking" on the client
     serviceName: string;               // what the client chose
     startsAt: Timestamp;               // the time she wanted
     attempts: number;                  // tries so far (1, 2, ...)
     firstAt: Timestamp; lastAt: Timestamp;
     phoneHash: string;                 // server-side key, ignore in the app
     notifiedAt?: Timestamp;            // the last push for it (at most one a day)
     expiresAt: Timestamp;              // lastAt + 30 days; the cleanup job (and a TTL policy) delete it then
   }
   ```
   Written only for a try with a proof (e-mail code, trusted device, her personal link); a "Confirm on WhatsApp" try
   with no proof writes nothing (a stranger could fill her list). A page paused for everyone writes nothing.
   Push: new kind `bookingAttempt` (id = the document id), loc-key `push.booking.attempt` (generic, D67: no name),
   only for the first try and then at most once a day per client. The app string is added by this slice
   (Config/Locale/strings/w5-jserver.json) because the iOS test checks the catalog against `contracts/push-keys.json`.
   Cleared by the server when she starts the count again (`markNoShow` `reset` for that phone), turns online booking
   back on for the client (`setOnlineBookingStopped` `stopped: false`), deletes the client
   (`deleteClientServerData`) or the account.
   Firestore rule: `match /bookingAttempts/{id} { allow get, list: if ownsDocument(); allow write: if false; }`.

## Done

| Item | Commit | Tests |
|---|---|---|
| SV-01 closeBookingByOwner handler (API.md 6.3); getBooking sends `completed` only after her close; Bk-9 "Past visit" / "Completed", check-in row only after her close | 49a79c98 | unit `closedStatus`; emulator `closeBooking.test.ts` (8); Playwright `visit-close.spec.ts` (3) + manage/portal/sealed on Chromium and WebKit |
| SV-03 no-show signal (shape above) | 15208bcf | unit `noShowSignal.test.ts`; emulator `noShowSignal.test.ts` (8); rules test (bookingAttempts read/write) |
| SV-04 item 4: deleting a client e-mails the visits that go | 15208bcf | unit `deletionNotice`; emulator `noShowSignal.test.ts` (2) |

## In progress

- SV-04 (FCM token on other uids, offline page with 0 services, moved address, TODOs)

## Left

- SV-02, SV-05

## Decisions (owner's delegation, small and reversible)

## Keys for the copywriter
