# flow-web: server and client web side of the flow map and D62

Slice owner of `firebase/` and `web/` in this wave (branch `flow/web`, worktree `.claude/worktrees/flow-web`).
Source items: docs/flows/client-web.md, clients.md, daily-work.md; docs/review/flow-audit-2026-11-25/web-client.md and
cross-system.md; decision D62 in docs/02-DECISIONS.md. Never deployed, never pushed.

## Done, item by item
### 1. D62-1 "message her" on every web dead end (WEB-01, WEB-02, WEB-04)
- The server already carried the number end to end: `whatsappE164` is in the publish schema
  (`firebase/functions/src/contracts/profile.ts`), the public page, `getBooking` and `getPortal`; the web reads it
  from the public page for every page (`ProfessionalLite`), including the sealed ones. Only the app never sent it.
- New `web/src/components/MessagePro.tsx`: `MessageButton` (the wa.me link, or nothing in a bar), `NoMessageNumber`
  (a calm quiet notice "{name} has not added a number for messages on this page yet. Please contact {name} the way you
  usually do.") and `MessagePro` (one or the other, never nothing).
- Wired: Bk-1 paused (bar, or the notice), Bk-6 "I didn't get the code" (WhatsApp block, or the notice), Bk-10 paused
  and unverified request, Bk-11, Bk-9 Reschedule / Cancel rows in message mode (no inert row with a chevron any more:
  a plain row that says there is no number), Cl-9 message mode and "no free times" (now with a button), Cl-6 message
  mode, Cl-3 paused, and the seal failures of Cl-4 / Cl-5 / Cl-7 (new prefilled `wa.sealFailed`, a neutral text with no
  health word in it).
- Tests: Playwright `booking.spec.ts` (paused with and without a number, the wa.me href), `manage.spec.ts` (no-number
  rows and Cl-6), `verify-fallback.spec.ts` (the calm line in the help sheet); new mock scenarios `maria-paused-nowa`,
  `maria-strict-nowa`.
### 2. WEB-03 the check-in link after a visit opens the check-in page
- Server: `canMintLink` (`firebase/functions/src/lib/bookingAccess.ts`, used by `mintManageLink`): a request until the
  visit ends; a confirmed or completed visit until its links lapse at `purgeAt` (visit end + 7 days); cancelled,
  declined and missed visits never. API.md 6.3 updated. Tests: `test/unit/clientLinks.test.ts`, emulator
  `manageLink.test.ts` (a past visit gets a link that opens with phase `past`; past `purgeAt` is refused).
- App (small, additive): `ClientLinkPlan.request` keeps the client's own link for six days after a visit that took place
  (`afterVisitInterval`, one day less than the server), and `ClientLinkPlan.messageLink` adds `/checkin` when the
  built-in check-in reply is sent after the visit; `MessageClientViewModel.text` uses it (one line). Aftercare and
  "come back" after the visit open the client's own page (Bk-9 with "How did it go?"). Tests: `ClientLinkPlanTests`.
### 3. D62-4 reminder e-mail the day before (WEB-13)
- `firebase/functions/src/jobs/sendReminders.ts`: with WhatsApp automation off (v1) the job now sends the new
  `bookingReminder` e-mail through the existing Resend messenger (`sendBookingEmail`, best effort, the per-day cap,
  where she works when the client may see it, the "Change or cancel" button) with a freshly minted personal link, at
  `reminderHourLocal` (default 18:00) the day before in the business time zone, in the client's language. The WhatsApp
  path is unchanged and still needs `WHATSAPP_AUTOMATION`.
- Idempotent: `claimReminder` sets `reminderSentAt` and the token hash in a transaction before sending (re-reads the
  status and the start, so a cancellation or a move since the query wins); a failed send is released for a later run.
  A move already cleared `reminderSentAt` (owner move, client reschedule, accepted request), so the new time is
  reminded again. Pure rule `reminderEmailDue`: confirmed, has an e-mail, not reminded, due, not started, and not booked
  after the reminder hour (its confirmation e-mail just went out).
- Tests: `test/unit/reminders.test.ts`, emulator `test/integration/reminderEmail.test.ts` (one per visit, link opens
  the visit, cancelled / no e-mail get none, a moved visit is reminded again, a failed send is retried once);
  `retention.test.ts` adjusted (automation off no longer means "skipped").
- Same commit adds the e-mail templates of items 5 and 6 (`rescheduleDeclined`, `requestExpired`), twelve written
  languages (es-419 / en-GB read es-MX / en as before).
### 4. D62-8 "She confirmed" reaches the server (WORK-08)
- New owner call `markClientConfirmed { bookingId } -> { clientConfirmedAt }`
  (`firebase/functions/src/owner/markClientConfirmed.ts`, contract, registry, export, API.md 6.x, schemas.json synced to
  the app test bundle): sets `clientConfirmedAt` and `confirmedBy: 'professional'` on a confirmed booking of hers that
  has not ended; idempotent; `lastClientAction` untouched (no push back to her). Bk-9 then shows "You will be there"
  and hides the attend card, as if the client had confirmed. Emulator test `markClientConfirmed.test.ts`.
- App (additive): `AppointmentService.markClientConfirmed(id:now:)` sets `clientConfirmedAt`;
  `LinkVisitChange.clientConfirmed` (a link visit that gains `clientConfirmedAt`) -> `BookingSyncService` enqueues
  `OutboundAction.Kind.markClientConfirmed` -> `OutboundQueue` -> `InboxRepository.markClientConfirmed` (Remote,
  Offline, UITest, Fake). Test: `LinkVisitChangeTests.clientConfirmed`.
### 5. WEB-07 / WEB-08 / CROSS-SYSTEM-09: no WhatsApp promises; a declined change is told
- Copy: `bk10.sentText`, `cl3.sentText`, `cl9.doneAskedText` now say what really happens (the answer comes by
  e-mail, and on the appointment page for a change), in all fourteen localizations (es-419 override updated too).
- Server: `respondRescheduleRequest` decline mints one more manage token (when there is an address) and sends the new
  `rescheduleDeclined` e-mail ("Your appointment stays on {when}" + her link). Emulator test in `ownerBookings.test.ts`.
- Web: Bk-9 shows "{name} could not move it to {when}. Your appointment stays at the time below." (`declined-move`)
  while the visit is active and the last request was declined (`declinedRequest` in ManagePage.tsx). Mock seed option
  `declinedMoveMinutes`; Playwright test in `manage.spec.ts`.
- Not done: Bk-10 still shows no personal link on screen (WEB-08 first half); the pending e-mail carries it.
### 6. CROSS-SYSTEM-12 verified requests that she never answers expire
- Rule (for the owner): a verified booking request is released **48 hours after it was made, or at the visit's start if
  that comes first** (`VERIFIED_REQUEST_HOURS`, `verifiedRequestExpiry` in `lib/unverifiedRequests.ts`). Unverified
  (WhatsApp) requests keep their 24 hours.
- `bookingCreate` sets `pendingExpiresAt` on every request (also rebook, which shares the core); `createBooking`
  returns `requestExpiresAt` for both kinds now (contract comment updated). The cleanup step `expireRequests` releases
  it (declined + `expiredAt`, time free, calendar lock bumped) and e-mails a verified client the new `requestExpired`
  template with her booking page. Answering the request clears `pendingExpiresAt` as before.
- Web: Bk-10 for a verified request now says when the time is released (reuses `bk10.wa.expires`).
- Tests: emulator `requestExpiry.test.ts` (48 h release + one e-mail, start-first, answered never released) plus the
  existing verify-fallback / createBooking / gate / manageBooking suites; Playwright `booking.spec.ts`.
- App: nothing needed; the released request syncs as `declined` like a decline. Worth a look by flow-mailbox: the
  Alerts card for that request should disappear quietly.
### 7. D62-6 "fill in your health form" link for one client (WEB-15)
- Design: the form travels with the client's own link (`mintManageLink`, server-minted, hashed, at most five), opened
  on `/m/<token>/form` (the existing Cl-4 page). The sealed answer goes through `submitSealed` with the booking id,
  so the mailbox matches it to her exactly as today. No new token kind: a form link with no visit behind it would
  need a new sealed path and client matching on the server; not worth it for v1 (recorded for the owner).
- App (additive, no UI): `ClientLinkPlan.formVisit(among:now:)` (her next visit from the booking site that still
  holds its time), `ClientLinkPlan.formLink`, `ClientLinkService.formLink(for:)` (appointment) and
  `formLink(forVisits:)` (client profile); `nil` when nothing can be minted (added by hand, offline), never her
  booking page. Tests: `ClientLinkPlanTests.formVisit`, `ClientLinkServiceTests.formLink`.
- Server test: `manageLink.test.ts` (a minted link opens the visit with `intakeRequired` when her form is published).
- Web: nothing new; Cl-4 already opens from `/m/<token>/form` ((eval):1: unmatched ").
### 8. D62-10 the old booking address keeps leading to the new one (SET-05)
- Wave 5 (w5-jserver 9624cc3b): every public call on the old address (slots, holds, codes, bookings, waitlist, find) is
  answered for the new one (`lib/movedSlug.ts`), and a booking made under the old address keeps its page, form, .ics, e-mails
  and her owner calls.
- `claimSlug` no longer deletes the claim she leaves: it becomes `{ movedTo, movedAt, expiresAt }` (`SlugDoc`), stays
  hers for `MOVED_SLUG_DAYS` = 365 (others get `SLUG_TAKEN` / "taken"), older left addresses are re-pointed so a
  redirect is never two hops, and taking an old address back makes it her page again. The old public page is still
  removed. The cleanup sweep (`expireTemporary.movedSlugs`) releases it after the year; account deletion already
  removes every claim of hers by `ownerUid`.
- `getPublicPage` on a left address answers with the new page (`profile.slug` is the new one). Token pages of
  bookings made under the old address read it through the same call, so they keep working.
- Web: `SlugLayout` replaces the address with the new slug (same step and query, no history entry). Mock:
  `moved-<slug>`. Tests: emulator `profile.test.ts` (redirect + reserved, no chains + take back, released after a
  year), Playwright `booking.spec.ts`.
- Not done: the other public calls on a left address (`getSlots`, `createBooking`, …) answer `NOT_FOUND`; the web
  never makes them, as it switches to the new slug first.
### 9. D62-12 a patch test is information on the web, never a block (SET-10)
- Server: `ServicePublishSchema.patchTestHoursBefore` (optional, 1..336 h), returned with the public page; API.md and
  schemas.json (synced to the app test bundle) updated.
- App (additive): `PublishProfileRequest.Service.patchTestHoursBefore`, sent by `PublishPayloads` only when the
  service `requiresPatchTest`. Test: `PublishTimingPayloadTests.patchTest`.
- Web: Bk-2 shows a quiet notice under the services when the chosen one asks for it (`patch-test`, new key
  `bk2.patchTest`, "This service asks for a patch test 48 hours before the first visit. You can book now; {name} will
  arrange the test with you."); Continue stays enabled. Mock: Protocol 360. Playwright `booking.spec.ts`.
### 10. npm audit in firebase/functions
- `npm audit fix` (no `--force`, lockfile only, every fix inside the declared ranges): 17 advisories (2 high: re2js,
  body-parser; 14 moderate: minimatch through eslint / typescript-eslint, glob, rimraf, gaxios; 1 low: fast-xml-parser)
  -> 0. typescript-eslint 8.71 -> 8.74 brought the new `no-unsafe-class-instance-assignment` (115 hits, all in the
  rules tests passing the compat Firestore of `@firebase/rules-unit-testing` to modular calls) and one
  `no-deprecated` (zod `message` -> `error` in `contracts/profile.ts`). Fixed in code, no rule disabled: one named
  conversion in `test/rules/modular.ts` (`firestoreOf`, `storageOf`).
- `scripts/test-firebase.sh all`: lint, typecheck, build, audit (0), unit 1014, rules 67 + use cases 353, transport 19.

## Decisions for the owner
- CROSS-SYSTEM-12: an unanswered verified booking request is released 48 hours after it was made, or at the visit start if sooner; the client gets an e-mail "not confirmed in time" with her booking page. Change `VERIFIED_REQUEST_HOURS` in firebase/functions/src/config/limits.ts to tune it.
- D62-6: the health-form link travels with the client's next visit from the booking site (her own link). A client with no such visit (only visits added by hand and kept off the site) cannot be sent one yet; a stand-alone form link would need a new sealed path on the server.
- D62-10: an address she leaves keeps redirecting to the new one for 365 days and stays reserved for her; after that anyone can claim it (`MOVED_SLUG_DAYS` in firebase/functions/src/config/limits.ts).

## App changes left to the other slices
- flow-settings: publish the "WhatsApp for clients" number as `profile.whatsappE164` (E.164, optional) in the existing `publishProfile` payload; nothing else is needed on the server or the web. No Swift code writes it yet.
- flow-work: the "She confirmed" button (WORK-08 / CA-13) only needs to call `AppointmentService.markClientConfirmed(id:)`; for a link visit the server call is queued automatically. No UI was added by flow-web.
- flow-mailbox (client profile) / flow-work (appointment): add a "Send health form" action that calls `ClientLinkService.formLink(forVisits:)` (profile, with her appointments) or `formLink(for:)` (appointment) and opens the usual message sheet with the link on its own line; hide it when the form is off or the call gives `nil` (no visit from the booking site: say "Her next visit from your booking page will carry the form").

## Keys for the copywriter (all fourteen localizations drafted, client address: tu/você, Sie, vous, siz, Anda)
- `common.noMessageNumber` (new), `wa.sealFailed` (new, the prefilled WhatsApp text after a seal failure)
- E-mail templates (firebase/functions/src/messaging/emailTemplates.ts): `bookingReminder`, `rescheduleDeclined`, `requestExpired` (new, all twelve written languages)
- `bk10.sentText`, `cl3.sentText`, `cl9.doneAskedText` (rewritten: no WhatsApp promise), `bk9.declinedMove` (new)
- `bk2.patchTest` (new; pt-BR uses "agendar", pt-PT "marcar")

## Left for the coordinator
- Merged `flow-completeness` (8a427d9) before the final checks; `scripts/check-strings.sh --final` passed (2700 keys). Web
  Arabic `bk10.sentText` reworded to the neutral "في أي وقت".
- Per the owner's test cadence, `scripts/check-warnings.sh` was stopped and not run; app tests: `scripts/test.sh fast`.
  No UI was touched by this slice, so there are no UI tests to run with `only`.
- Web e2e `chooseSlot` (web/test/e2e/flows.ts) depended on the time of day (the mock answers from the real clock);
  it now takes the last free time shown when fewer than asked are left. The calendar arrow-key test read the focus
  before the month turned (late in a month); it now waits for it. `scripts/test-web.sh full`: 246 passed, 15 skipped,
  that one failure, fixed afterwards and rerun green on its own.
- Not done: Bk-10 shows no on-screen personal link (WEB-08 first half); the form link buttons, the "She confirmed"
  button, the WhatsApp number in Business setup and the slug change warning are app UI left to the other slices
  (see above).

## Copy review (bellohub-copywriter, 2026-11-25)
- Merged `flow-completeness` again (LANG-01 / LANG-02 in scripts/check-strings.py) and applied the 17 web rows of
  docs/agent-notes/flow-lang-pending.json (pt-BR, pt-PT, it, fr, hi, es-MX, es); `br.confirm` and `cl4.keyId` left
  LANG_PENDING; es-419 re-derived (its `cl4.keyId` now says "formulario").
- Rewritten in all fourteen localizations: `bk10.sentText`, `cl3.sentText`, `cl9.doneAskedText` (no "soon" or "a few
  hours" promise; e-mail is said to be sent, and for rebook / reschedule only if an address is on the booking, since
  `client.email` is optional there), `common.noMessageNumber` (about the page, no "yet"), `wa.sealFailed` ("booking
  page"), `bk9.declinedMove` (names the appointment), `bk2.patchTest` ("for new clients ... at least {hours}", as the
  app's service switch says; glossary terms it patch test, fr test cutané, de Allergietest, id uji alergi, hi एलर्जी टेस्ट).
  es-419 overrides: `bk2.patchTest`, `cl9.doneAskedText` (reservar); the two that now match es-MX were removed.
- E-mail `requestExpired` (twelve written languages): passive, no blame on the professional, "book again here" (the
  link is her booking page). `rescheduleDeclined` pt-BR: "continua marcado para {when}". `bookingReminder` unchanged.
- Checks: check-strings --final, web i18n, test-web quick, Playwright booking + manage + verify-fallback (111),
  test-firebase static + unit (1014).
