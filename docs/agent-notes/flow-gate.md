# flow-gate: the free allowance applies to online clients again (D61)

Branch `flow/gate` from `flow-completeness` (55af7f0). Slice of the flow audit P0 CROSS-SYSTEM-01 follow-up: D-A
(75f9673) removed the server's own free-registration gate, so nothing applied D42 to clients booking online.

## Design (owner model: first 10 free, then offer Pro; the client never sees plans)

- **The iPhone decides, the server follows.** `RegistrationQuota.holdsNewClients` (used >= 10 and no plan) is the one
  rule. `ClientRegistrationService` sends it to the server as the account flag `accounts/{uid}.holdNewClients` through
  the new owner callable `setHoldNewClients { hold }` (zod contract in `contracts/owner.ts`), queued in the
  `OutboundQueue` so it survives offline.
- **Server.** `approvalReason` takes `holdNewClients`: a NEW phone (contact not registered) gets
  `pendingApproval` / `freeRegistrationsUsed` while the flag is on, even when the page confirms by itself. Known clients
  are never held. Order: no-show limit, then the flag, then her "confirm new clients" switch. `respondBookingRequest`
  is unchanged (never refuses for the plan).
- The flag is **owner-written on purpose** (D59 threat model: a modified app could leave it off, exactly as it could skip
  the in-app gate). Documented on `AccountDoc`, in API.md and in docs/11.

## Progress

- [x] Server: contract, use case, registry/index, AccountDoc, rules, createBooking, API.md, schemas regenerated and
  synced to the test bundle. Emulator tests (createBooking.test.ts, "new clients wait while her iPhone holds them" and
  "setHoldNewClients: the flag write"), unit rules test.
