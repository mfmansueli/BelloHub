# flow-gate: the free allowance applies to online clients again (D61)

Branch `flow/gate` from `flow-completeness` (55af7f0). Follow-up of the flow audit P0 CROSS-SYSTEM-01: D-A
(75f9673) removed the server's own free-registration gate, so nothing applied D42 to clients booking online.

## Design (owner model: first 10 free, then offer Pro; the client never sees plans)

- **The iPhone decides, the server follows.** `RegistrationQuota.holdsNewClients` (used >= 10 and no plan) is the one
  rule. `ClientRegistrationService.publish` sends it with every count read to `newClientHold`
  (`BookingSyncService+NewClientHold`), which queues `setHoldNewClients { hold }` in the `OutboundQueue` once per
  value and session (aggregate `account:holdNewClients`, so the last value wins). Triggers: `RootView` when the
  session starts (after `bookingSync.startListening`) and on every `subscription.state` change;
  `BookingSyncService.clientsDidArrive` after the importer saved new clients from the page. Nothing is sent while the
  plan is not known yet (`SubscriptionStatusProviding.knowsPlan`, false only while `SubscriptionService.state` is
  `.unknown`), so a paying professional's new clients are never held for a moment at launch. A refused send
  (`.failed`) resets the dedupe so the next read sends again; it never sets `lastFailure`.
- **Server.** New callable `setHoldNewClients` (zod contract, `ensureAccountExists` so the flag exists before she goes
  online), `AccountDoc.holdNewClients?` / `holdNewClientsAt?`. `approvalReason` takes `holdNewClients`: order is
  no-show limit, then the flag (new phone only) -> `freeRegistrationsUsed`, then her "confirm new clients" switch.
  `respondBookingRequest` unchanged (never refuses for the plan). The public answer carries no reason.
- **Owner-written on purpose** (D59 threat model): documented on `AccountDoc`, `setHoldNewClients.ts`, API.md 6.3,
  docs/11 and D61.
- **Approving (app).** `BookingRequestViewModel` gets `registration: ClientRegistering` (new
  `needsPlanForNewClient()`, read fresh) and `subscription`. A phone not among her clients + gate says plan needed
  -> Approve opens the paywall (`approvesAfterPlan`); the view's `.onChange(of: viewModel.hasActivePlan)` and the
  sheet's `onDismiss` call `planChanged`/`paywallClosed`, which re-read the gate and send the approval by itself.
  Approve tapped before the gate was read reads it first. Without a gate (tests, previews) it sends at once.
  `BookingRequestReason` (pure, Support/) picks the notice: `planNeeded` wins over the server reason;
  `freeRegistrationsUsed` that she can approve now -> `heldForPlan`.
- **Removed**: `InboxRequestPhase.needsPlan`, `BookingSyncService.needsSubscription`, `serverMissesPlan`,
  `showPlans`, the `planOnDevice` / `needsPlan` notices and "See plans" button, the `-uiInbox paywall` scenario
  (replaced by `-uiInbox newClientHeld`, Lara's held request). `BookingRequestOutcome.needsSubscription` stays for
  decoding an older server (stays pending). The private `FailingRegistrar` in ClientFormViewModelTests was replaced
  by the shared `FailingClientRegistrar` (one type per file).
- **Web**: checked, no change needed. `createBooking`'s public answer never carries `pendingReason`; ReviewStep shows
  `bk10.title` / `bk10.reason.newClient` ("confirms the first booking personally") for every non-WhatsApp request, the
  manage page says "Waiting for approval", e-mail templates mention no plan. The emulator test asserts the answer has
  no reason and no plan/registration/subscription words.

## Strings for the copywriter (Config/Locale/strings/flow-gate.json, all 12 batch languages, es-419/en-GB derived)

- `bookingRequest.reason.planNeeded.title`: "Your first 10 clients were free"
- `bookingRequest.reason.planNeeded.message`: "With Bello Hub Pro you can accept %@ and every new client after. Tap
  Approve to see the plan." (%@ = client name; "Approve" must match `bookingRequest.approve` per language)
- `bookingRequest.reason.heldForPlan.title`: "Waiting for your yes"
- `bookingRequest.reason.heldForPlan.message`: "This request came in after your first 10 clients, so it waited for
  you. You can approve it now."
- Removed (merge --prune): `bookingRequest.planOnDevice.*`, `bookingRequest.needsPlan.*`, `bookingRequest.seePlans`,
  `bookingRequest.reason.freeRegistrations.*`.

## Tests

- Firebase: `scripts/test-firebase.sh unit` 1006 passed; `emulator` 67 rules + 340 use cases passed (new:
  createBooking "new clients wait while her iPhone holds them" x5, "setHoldNewClients: the flag write" x3; rules unit).
  `static`: lint, typecheck, build ok; **npm audit fails on pre-existing dev-dependency advisories** (typescript-eslint,
  eslint/minimatch, re2js high), not touched by this slice.
- iOS: `scripts/test.sh fast` 2660 passed. New: `RegistrationQuotaTests.holdsNewClients`, `BookingRequestReasonTests`,
  `ClientRegistrationHoldTests`, `BookingSyncNewClientHoldTests`, gate tests in `BookingRequestViewModelTests`,
  `RemoteInboxRepositoryTests.holdNewClients` (schema). UI: `InboxUITests` 6 passed, incl.
  `testANewClientAfterTheFreeTenIsAcceptedOnceSheHasThePlan`.

## Left for the coordinator

- **Deploy** the functions (`setHoldNewClients`, createBooking change) to dev; an app that sends the flag to a server
  without the callable gets NOT_FOUND-like refusals, dropped silently and re-sent next session.
- **D59 has no row in docs/02-DECISIONS.md** (only referenced from D33/D42 and agent notes); D61 was added after D60.
- Known limit (written in D61): bookings that arrive before her iPhone has synced the 10th registration (app closed)
  are confirmed; the server does not count by itself.
- The audit summary row T2 in docs/review/flow-audit-2026-11-25.md can be marked done.
- npm audit advisories (above).
