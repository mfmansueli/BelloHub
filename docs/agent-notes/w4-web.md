# w4-web: the client booking web pages and their server calls (wave 4)

Branch `flow/w4-web` (worktree `.claude/worktrees/w4-web`), from `flow-completeness` (merged in at c615a379 and again
before the final run). Never pushed, never deployed, App Store Connect untouched.
Resumed 2026-11-26 after the usage-limit stop: the WIP commit (JOURNEY-17) was finished (after her own cancel the
e-mail links Book again and has no "Change or cancel" button), built, tested and its message rewritten (56d8ef01).

## Items
| item | commit | tests | state |
|---|---|---|---|
| WEB-11 es-419 Find my appointment asks for the e-mail | d5a672f8, 3ebbf9ca | web unit find-copy | 🔧 |
| WEB-06 Book again on Bk-9 after a completed or missed visit | 9d72f9f8 | Playwright manage | 🔧 |
| WEB-09 sealed pages re-seal to the new inbox key after a rotation | a5d844ca | web unit sealAndSend, Playwright sealed | 🔧 |
| WEB-10 reschedule and rebook reach every free day of their window | b35d1831 | web unit datetime, Playwright manage, portal | 🔧 |
| WEB-17 a dimmed Continue says what is missing | 4eb12ef2 | Playwright booking | 🔧 |
| WEB-05 old personal link leads to her booking page | 6f3b3063 | firebase emulator, Playwright manage | 🔧 |
| JOURNEY-15 late-cancel rule read where the server sends it | 790a6c7c | firebase emulator, Playwright manage | 🔧 |
| JOURNEY-06 returning client at the no-show limit not told she is new | c3d5ca3a | firebase unit + emulator, Playwright booking | 🔧 |
| WEB-12 "Will you be there?" asks only for a missing contact | 1537a48d | firebase emulator, Playwright manage | 🔧 |
| WEB-16 Bk-8 / Bk-10 survive a reload and Back/Forward | ede5c96c | web unit booking-recall, Playwright booking | 🔧 |
| WEB-18 action on a changed booking reloads Bk-9 and says so | c18d934f | web unit staleBooking, Playwright manage | 🔧 |
| JOURNEY-16 a reschedule request ends with its visit (client and owner cancel/move) | bedcbe20 | firebase emulator | 🔧 |
| JOURNEY-11 check-in page stops promising "today" | d1463521 | Playwright sealed | 🔧 |
| JOURNEY-17 e-mail after her own move / cancel / move request | 56d8ef01 | firebase static, unit, emulator (manageBooking) | 🔧 |
| JOURNEY-18 reminder state resets when the server's start moves | 639ac430 + 164cb8fd | BookingImporterReminderTests (Swift) | 🔧 |
| JOURNEY-10 one no-show count on the iPhone and the page | 82400098 | BookingRequestViewModelTests (Swift) | 🔧 |
| JOURNEY-20 web items | 13d980f6 | firebase emulator (createBooking), Playwright booking | 🔧 web; app items open |
| WEB-19 small endings | dba8b44a | Playwright booking, manage, sealed | 🔧 |
| WEB-20 copy | d5c76d3b | Playwright portal, sealed, booking, languages, a11y | 🔧 (one pair left for the copywriter) |
| WEB-14 portal | none (check only) | grep: no Swift caller of publishPortal, no /p/ link built anywhere | ✅ closed by D62-5 |
| JOURNEY-08 web part | none | | decided, no change (see Decisions) |

Rows updated in docs/flows/client-web.md, backlog.md and journeys.md (ID rows and the J9-J11 step rows); DESIGN.md
"Client pages, wave 4 (w4-web)" paragraph under "Client web app".

## Strings for the bellohub-copywriter (review before the merge)
Web catalogs (web/src/i18n/*.json; en-GB and es-419 derived by web/scripts/derive-locales.py; es-419 overrides in
web/src/i18n/overrides/es-419.json):
- added: bk10.reason.personal, bk9.next.title, bk9.next.text, bk9.missedTitle, bk9.missedText, bk9.changed.title,
  bk9.changed.text, state.expired.textOver, state.expired.bookPage, bk9.bookWith, bk1.noServices
- changed: cl5.reply.care, cl5.reply.ok, cl5.worried, state.expired.textNoName, bk9.late.knows ("Sent to {name}."),
  cl5.closed.text ("The check-in for this appointment is not open right now."), cl5.back (= cl4.back),
  bk4.offer.otherTimes ("Choose another time"); es-419 overrides bk11.sub, bk11.none, bk11.notExpected, and new
  overrides bk9.bookWith, bk9.missedText, bk9.next.text, bk9.next.title, state.expired.textNoName,
  state.expired.textOver, bk1.noServices
- removed: cl3.best, cl3.bestNote, cl3.day, cl9.day
- still for the copywriter (not changed): bk9.attend.confirmPhone "Confirm phone number" vs bk5.confirmPhone
  "Confirm WhatsApp number" (WEB-20)
Server e-mail templates (firebase/functions/src/messaging/emailTemplates.ts, every written locale): added clientMoved,
clientCancelled, clientAskedMove (subject + body).
App catalog (batch Config/Locale/strings/w4-web.json): added noShowCount.notOnPage. Changed in its own batch
Config/Locale/strings/s5-booking.json: noShowPolicy.footer (the count lives on the iPhone and on the booking page).

## Contract changes (server and web; app test bundle synced)
- createBooking / rebook: `approval?: newClient | personal` on a request (JOURNEY-06); paused `cause?: "noShows"`
  (JOURNEY-20). getBooking: `contact { hasEmail, hasPhone }` (WEB-12) and the late-cancel fields (JOURNEY-15).
  schemas.json regenerated (npm run gen:schemas) and synced (scripts/sync-server-contract.sh); API.md updated.

## Decisions (small, reversible)
- JOURNEY-08 web part: the page keeps checking a per-client pause after the e-mail proof. Answering it earlier would
  let any visitor test whether a phone number is paused at that professional. Cl-3 Book again (her personal link)
  already gates up front (cl3.pausedGate). The iPhone message-sheet half of the row stays open for its slice.
- JOURNEY-17: after her own cancel the e-mail links /m/{token}/rebook and has no "Change or cancel" button; after a
  move or a move request it links the same personal link she used (no new link minted).
- JOURNEY-20: Bk-10 "Why am I seeing this?" names missed appointments only when the server says the no-show limit is
  the cause; for a client she stopped by hand only the "only applies to {name}" line shows.
- JOURNEY-10: a visit with no bookingID (added by hand, never sent) is counted on the iPhone only, and 3.7 says so
  instead of promising an online pause; the 2.10 reset also writes noShowCountResetAt on her client here.
- WEB-19: running-late chips are disabled only while a report is on its way; she can still change 10 to 20 minutes
  afterwards, and the time already sent is not sent again. Guest chips stay capped at +2 (maxGuests is 0-2 by
  contract). The "Canceled by her" (owner) e-mail keeps her booking page: the owner's cancel cannot recover the
  client's token.
- WEB-14: nothing to build: no path leads to the portal (D62-5).

## Shared files touched (small)
- BelloHub/Models/Inbox/BookingImporter.swift (JOURNEY-18; the offer part of apply moved to applyOffer for SwiftLint)
- BelloHub/Screens/Inbox/BookingRequest/BookingRequestViewModel.swift, BelloHub/Screens/Appointments/Components/
  NoShowCountCard.swift, NoShow/NoShowMarkViewModel.swift, NoShowMarkContentView.swift (JOURNEY-10)
- Config/Locale/strings/s5-booking.json (noShowPolicy.footer row)
- firebase/functions/src/lib/bookingCreate.ts, bookingEmails.ts, contracts/public.ts

## Tests
- Swift: scripts/test.sh fast (one failing new test fixed in 164cb8fd), scripts/test.sh only BookingImporterReminderTests
  BookingImporterTests BookingRequestViewModelTests: 34 passed.
- Firebase: static, unit (1047), emulator (68 + 374) green.
- Web: test-web.sh quick green; Playwright booking, manage, sealed, portal, languages, a11y on Chromium and WebKit
  green (E2E_PORT=4317). Seen twice under load: a WebKit-only "CSP violation: style-src-elem inline" on a random
  booking test (different test each time, passes on rerun and alone 4/4); not from this slice, worth a look.

- Final run after merging flow-completeness again (ebbb98db, w4-settings in; row conflicts in backlog.md and
  journeys.md resolved keeping both sides, limits.ts keeps LAPSED_LINK_DAYS and their MOVED_SLUG_DAYS note): Swift fast
  2853 passed; firebase static, unit 1048, emulator 68 + 374; web quick green. Playwright (booking, manage, sealed,
  portal, a11y, languages, verify-fallback, rtl, security; Chromium + WebKit) ran green before that merge, which
  brought no web change. The WebKit CSP flake also shows on a clean flow-completeness checkout (1 in ~120 runs).

## Left / open
- JOURNEY-08 iPhone half (message sheet), JOURNEY-20 app copy (appointment.message.noShow,
  quickReplies.default.comeBack.text): other slices / copywriter.
- No money, legal or account questions.
