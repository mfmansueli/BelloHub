# Flow-completeness audit — 2026-11-25

Owner's request: every button leads to a flow, and no part of the app is a dead end until the function reaches its
purpose; make the app as complete as possible from the paths, flows and features it already has.

Method: eight read-only auditors (Opus, high effort) traced every interactive element of their area through View →
ViewModel → Service → server/web on `main` at `fc50aa8`. Budget cap after ~10 minutes: each report ends with a
"Not covered" section for a second pass. Detailed reports (with file:line evidence, flow maps and per-finding fixes):
`docs/review/flow-audit-2026-11-25/<area>.md`. Coordinator spot-checked: resumed setup skips `keyManager.prepare`
(`RootViewModel.swift:38-45`), `Client.allergies` is never written by any screen, `PushService.lastEvent` is never
read, `publishPortal` has no caller in the app.

Baseline measured the same day: `scripts/check-warnings.sh` zero warnings on simulator Debug, device Debug, simulator
Release and the test targets (this closes the gate left open on 2026-11-02); `scripts/test.sh fast` passed. Tooling
bug: `simulator_destination` in `scripts/lib.sh` crashes on the runtime key `iOS-27-2-iPhone19-4`
(`int('iPhone19')`); ran with `SIM_UDID`.

Raw counts: P0 1 · P1 42 · P2 65 · P3 35 (many found by several auditors; about 110 unique). Mechanical sweep: no
TODO/FIXME, no `print`, "coming soon" only where the deferral is honest, all `DefaultsKey` cases used, nothing Release
needs behind `#if DEBUG`, ~42 of 424 non-cancel buttons without an accessibility identifier (rough).

## Themes (deduplicated; IDs point to the area reports)

| # | Theme | Findings | Sev | Needs |
|---|---|---|---|---|
| T1 | Tapping any push or local notification opens nothing specific; no screen can open Calendar on a day or an appointment | ENTRY-ACCOUNT-01, HOME-INBOX-01, CROSS-SYSTEM-02, RECORDS-TREATMENT-10 | P1 | iOS |
| T2 | Server still applies the 10 free clients to online approvals after D59; a paying professional cannot approve new online clients | CROSS-SYSTEM-01, HOME-INBOX-05 | P0 | backend + deploy + decision; ✅ done: D61, flow/gate merged 66fbd130, deployed |
| T3 | Session and vault robustness: resumed setup without keys; a second Apple ID sees the first workspace; locked with no way out; delete account session not ended; "sign in again" with no sign-in; sign-out keeps the push token | ENTRY-ACCOUNT-02, 03, 08, 09, 10, 07 | P1/P2 | iOS, decision |
| T4 | The app promises an iCloud copy while CloudKit is off (H2) | ENTRY-ACCOUNT-04, 14 | P1 | decision (H2 or copy text) |
| T5 | Publishing stops silently after go-live when a requirement breaks; "Take page offline" fails with no active service; status text wrong; online flag on one phone; 600-interval cap | BUSINESS-SETUP-01, 02, 16; CROSS-SYSTEM-14 | P1 | iOS (+backend for cap) |
| T6 | "Stop online booking" / "Allow online booking again" for a client never reach the server | CLIENTS-HEALTH-02, CALENDAR-APPOINTMENTS-06, BUSINESS-SETUP-15 | P1 | iOS (outbound queue) |
| T7 | Sync honesty: false permanent "Not on the booking site" when not online or no phone; a refused move silently reverts; sync/offline state invisible; conflicts and web activity (`unseenChanges`) never shown | CALENDAR-APPOINTMENTS-03, 07, 08; CROSS-SYSTEM-03, 04, 13; HOME-INBOX-07, 10, 15, 17 | P1/P2 | iOS |
| T8 | Visit lifecycle: closed visits can be rescheduled back to booked; past visits never closed; finalizing a record doesn't complete the booking; records not linked to the booking; cannot start before the booked time; appointment not editable; no "she confirmed"; no undo | CALENDAR-APPOINTMENTS-01, 04, 05, 10, 12, 13; RECORDS-TREATMENT-01, 10 | P1 | iOS |
| T9 | After the visit: no "send aftercare"; return booking loses service; "come back in N weeks" feeds nothing; session plans cannot be created or advance; incident follow-up does nothing; no full-size photo viewer, 4.7 reachable only from a test route | RECORDS-TREATMENT-02, 03, 04, 06, 07, 14; CALENDAR-APPOINTMENTS-02, 11; CLIENTS-HEALTH-05; BUSINESS-SETUP-06 | P1 | iOS |
| T10 | Mailbox items are not actionable: forms show only a count; check-ins (even reactions with photo) anonymous, silent, only "Handled"; data requests without a button to the client; dismissing an unmatched form deletes it | CLIENTS-HEALTH-03, 04; HOME-INBOX-02, 16; CROSS-SYSTEM-05, 06 | P1 | iOS |
| T11 | Her public WhatsApp is never published and has no field: every "message her" path on the web is a dead end (paused page, late cancel, reschedule, find, rebook, D58 fallback) | BUSINESS-SETUP-03, HOME-INBOX-08, WEB-CLIENT-02, 06 | P1 | iOS + web copy |
| T12 | Client portal unreachable (app never calls `publishPortal`); check-in message lands on the booking page after the visit; no "Book again" on the appointment page | WEB-CLIENT-01, 03, 09; CROSS-SYSTEM-08; BUSINESS-SETUP-04 | P1 | decision, iOS, backend |
| T13 | Request and offer loop: "suggest another time" link lost when the sheet closes; waitlist offer cannot be re-sent; freed time never offered to the waitlist; declined reschedule never told to the client; verified approval requests never expire; past requests stay approvable; Decline without confirmation; request-sent page promises WhatsApp | HOME-INBOX-03, 04, 06, 09, 11, 12, 13, 14; CROSS-SYSTEM-07, 09, 12, 15; CALENDAR-APPOINTMENTS-09; WEB-CLIENT-08, 11 | P1/P2 | iOS + backend |
| T14 | Clinical data completeness: allergies can never be entered (all allergy warnings dead); signed papers cannot be photographed in the app; patch tests not editable; exports omit forms, consents, patch tests, incidents | CLIENTS-HEALTH-01, 06, 08, 09; ENTRY-ACCOUNT-11; RECORDS-TREATMENT-15 | P1/P2 | iOS |
| T15 | Controls that do nothing or say something untrue: four notification switches and quiet hours vs server pushes; reminder text implies automatic sending; service photo reminder; patch test not on the web; AI switches; add-ons price footer | ENTRY-ACCOUNT-05, 13; BUSINESS-SETUP-05, 11, 13; RECORDS-TREATMENT-08 | P2 | iOS (+backend for push filter) |
| T16 | Guidance links missing although the target screens exist: readiness checklist rows, "View my page", "Switch one on in Services", profile chips (win back, session plan, no-show, next visit, health), empty-state CTAs, "New client" in the picker, business time zone setting | BUSINESS-SETUP-09, 12, 18; CALENDAR-APPOINTMENTS-12; CLIENTS-HEALTH-11, 12, 13, 14; HOME-INBOX-18; RECORDS-TREATMENT-09; ENTRY-ACCOUNT-12 | P2 | iOS |
| T17 | Paywall does not continue the interrupted save/approval; no "x of 10 used" | ENTRY-ACCOUNT-06; CLIENTS-HEALTH-15 | P2 | iOS |
| T18 | Impactful changes without warning: changing the booking address; closing days/hours over booked visits; deleting a client or the account cancels bookings silently; editors close without discard confirmation | BUSINESS-SETUP-07, 08, 17; CLIENTS-HEALTH-10; CROSS-SYSTEM-10, 11 | P2 | iOS (+backend e-mails) |
| T19 | Web correctness: guests × add-ons duration mismatch (150 vs 135 min); es-419 asks for a phone on an e-mail field; sealed forms stuck after key change; only 10-12 days in reschedule/rebook; refresh loses the confirmed page | WEB-CLIENT-04, 05, 07, 10, 12, 13-15 | P2 | web |
| T20 | Tooling and docs: `scripts/lib.sh` runtime parsing; PROGRESS marks 9.2, 9.3 and 4.7 done although unreachable; stale `ClientFormRules` comment; `aps-environment` development | — | P3 | repo |

Previous audit (2026-10-14) on current main: F01, F02, F03, F06, F08 fixed; F04 fixed but produces T7's false failure;
F05 mostly fixed; F07 fixed on the server, web duration still wrong (T19); the 600-interval cap still open.

Interrupted branch `feature/flow-improvements` (254d911): right direction, fixes WEB-CLIENT-04/05, not mergeable yet:
`web/test/e2e/booking.spec.ts:25` still expects 150 minutes, two German strings use "du" instead of "Sie", web checks
not run, docs not updated (about half a day).

## Not covered (second pass)
Listed at the end of each area report: secondary sheets' per-element tables, Personalization, PDF layout, two-device
iCloud, accessibility/dark mode/Dynamic Type visual checks, Arabic layout on the web, ICS contents, key rotation,
reminder composition, the no-show round trip.
