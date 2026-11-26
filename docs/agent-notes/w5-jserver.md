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
| SV-02 server: `checkBookingGate` (API.md 5.19) answers a returning browser (trusted-device token) whether online booking is paused for its own client | 4b35b4ae | emulator `verifyFallback.test.ts` (4 new: good standing, limit with pause vs approve, stopped by hand, unknown/expired/other address/other page) |
| SV-02 web: Bk-1 "Online booking is paused for now" with her WhatsApp and "Booking for someone else?" before a time and the code; mock + `/__test/seed-device` phone | 969f669d | Playwright `paused-gate.spec.ts` (3, Chromium + WebKit), `booking`, `verify-fallback`, `visit-close` (90 passed); unit `storedDevice`; `test-web.sh quick` |
| SV-03 no-show signal (shape above) | 15208bcf | unit `noShowSignal.test.ts`; emulator `noShowSignal.test.ts` (8); rules test (bookingAttempts read/write) |
| SV-04 deleting a client e-mails the visits that go (J4 step 6) | 15208bcf | unit `deletionNotice`; emulator `noShowSignal.test.ts` (2) |
| SV-04 push token leaves any other account on registerDevice (ENTRY-ACCOUNT-07); an offline page may publish 0 services (a live one still needs one); every public call on the address she left answers for the new one and a booking made under it keeps its page, form, .ics, e-mails and her owner calls (`lib/movedSlug.ts`); createDeps TODOs replaced by accurate comments | 9624cc3b | emulator `serverFixes.test.ts` (6), profile / manageBooking / ownerBookings / reminderEmail (113); unit `movedSlug.test.ts` |
| SV-05 waiting-list offer leg in e2e-local against the real functions (seed writes her emulator ID token to build/, deleted on exit); the e2e-local day picker waits for free days (8367df73's pending state had broken three stories) | fae50f12 | `scripts/e2e-local.sh` 10 passed |
| SV-05 TRUSTED_PROXY_HOPS: `proxy.forwardedFor { kind, count }` once per instance and path; reading it after the next dev deploy settles 1 or 2 (backend-web-integration.md section 3) | 87ec8a73 | firebase static + unit |
| SV-05 D62-6 / flow-booking item 3: verified by reading, no change. A visit she added by hand before going online registers on demand when a message needs the client's own link (`InboxServices.registerOnDemand`, `ClientLinkPlan.registersOnDemand`, the form link of D62-6 included); the page's free times already avoid it through `publishAvailability` busy. A visit never messaged is never registered, by design | — | — |
| Merge of flow-completeness (af1b34c2); transport test follows 21bd4ef2's `cancelledBookings`; `push.booking.attempt` ar rewritten for w5-c0's neutral-Arabic rule | (merge), 2 follow-ups | firebase static, unit 1063, emulator 69 + 406, transport 19; web quick; iOS fast (below) |

## In progress

- none

## Left

- FT-01 (app sends the close), FT-08 (Alerts item from `bookingAttempts` / `noShowLimitReached`), FT-05 (JOURNEY-08 iPhone
  message sheet): other slices.
- TRUSTED_PROXY_HOPS value: needs a dev deploy and two calls (not allowed in this slice).
- A first-time browser (no trusted-device token) still learns a per-client pause after the code: answering a typed phone
  earlier would let anyone test numbers.

## Decisions (owner's delegation, small and reversible)

- SV-01: Bk-9 reads "Past visit" for a past visit she has not closed and "Completed" only after her close; the check-in
  row shows only after "Completed". The Cl-5 server rule stays open for a confirmed past visit too (her own aftercare link
  implies the visit happened). A close before the end frees the time, as a no-show does; "reopened" checks the calendar.
- SV-02: the gate answers only about the trusted device's own client (its phone hash), never a typed phone; an unknown,
  expired or foreign token answers `{ paused: false }`; a page paused for everyone is not repeated. Bk-1 reuses the Bk-10
  paused words (`bk10.blocked.*`, `wa.blocked`) and keeps "Booking for someone else?" open; createBooking still decides.
- SV-03: as in the shape above (WhatsApp tries write nothing; one note per client, 30 days, push at most once a day).
- SV-04: deleting a client e-mails a confirmed visit ahead as cancelled and a verified request ahead as declined, both
  linked to her page; past visits and unverified requests get nothing. A moved address is followed for every public call
  (`invokeUseCase`), only while the move lasts (365 days, then the cleanup releases it).
- SV-05: the proxy check logs only an entry count (never an address), once per instance and path.

## Keys for the copywriter

- App (Config/Locale/strings/w5-jserver.json): **added** `push.booking.attempt` "A client tried to book while paused"
  (12 hand-written localizations; ar changed after the merge to a verbal noun).
- Web (web/src/i18n, 14 localizations): **added** `bk9.status.past` "Past visit"; **added** `bk1.someoneElse` "Booking
  for someone else?". Reused, unchanged: `bk10.blocked.title`, `bk10.blocked.text`, `wa.blocked` on Bk-1.
- Nothing changed or removed.
