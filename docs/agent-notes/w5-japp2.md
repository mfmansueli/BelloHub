# w5-japp2 (wave 5, R1, J-app2): FT-05..12

Branch `flow/w5-japp2` from `flow-completeness` (af1b34c2). Owns `Screens/Clients` (not `Import/`), `Screens/FollowUps`,
`Screens/Alerts`, `Screens/Home`, `Screens/Shared/ClientMessage`, `Screens/Records/Incident`, `Screens/Services`,
`Screens/Availability`, `Models/Notifications`, `Models/FollowUps`, `Managers/Export`. Never pushed, never deployed.

## Signals agreed with J-server (docs/agent-notes/w5-jserver.md)

- **JOURNEY-08 (FT-05) needs no server signal.** The app already knows a client cannot book online: `client.onlineBookingStopped`
  (Stop online booking on the client) or her no-show count at the limit with the action "Pause online booking"
  (`NoShowEvaluator.status` + `NoShowPolicy.action == .pauseOnline`), both on the iPhone. The message sheet reads them.
  "Start the count again" in the sheet does what No-show history does (`noShowCountResetAt = now`, booking on again,
  `allowOnlineBookingAgain(phone:)`), which the server already turns into `markNoShow reset` / `setOnlineBookingStopped`,
  so J-server's clearing of `bookingAttempts` applies unchanged.
- **JOURNEY-07 (FT-08) reads J-server's two shapes as written:** `bookings/{id}.noShowLimitReached: true` (absent otherwise)
  on the synced booking, and `bookingAttempts/{id}` (owner-read) for a paused try. The app decodes both optional; an
  older server that writes neither shows nothing new. Push kind `bookingAttempt` routes to Alerts.

## Plan (order)

1. FT-12 RegistrationNudge (Clients tab line, Home card).
2. FT-10 CLI-01 rest (check-in reaches the record, Log a reaction prefilled, Handled asks first).
3. FT-05 JOURNEY-08 message sheet for a paused client.
4. FT-06 JOURNEY-14 reminder tap opens the note; open follow-ups in To reach out; plans in the client list due filter
   and the returns-due notification (FT-02 parts given to this slice).
5. FT-09 SET-14 waitlist count on service delete; SET-06 UI test (breaks checked).
6. FT-07 JOURNEY-19 rest, FT-08 JOURNEY-07 app, FT-11 small hand-offs.
7. SET-23 a question of her own; export blank health answers if it is in these rows.

## Done

| Item | Commit | Tests |
|---|---|---|

## In progress

- FT-12

## Left

- everything above

## Decisions (owner's delegation, small and reversible)

## Keys for the copywriter
