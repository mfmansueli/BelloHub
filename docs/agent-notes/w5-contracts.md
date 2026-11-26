# w5-contracts (wave 5, CL-02): shared contracts for R1 and R2

Branch `flow/w5-contracts` from `flow-completeness`. Contracts only, no handler logic and no behaviour.

## Done

| Item | Commit | Tests |
|---|---|---|
| `closeBookingByOwner` contract (JOURNEY-04): zod schema in `firebase/functions/src/contracts/owner.ts`, stub use case `src/owner/closeBookingByOwner.ts` (answers `TRY_AGAIN`), registry, `index.ts` export, API.md 6.3 + function index, `contracts/schemas.json` regenerated and synced into `BelloHubTests/Resources/ServerContract/` | e1130606 | `test-firebase.sh static` ok, `unit` 1054/1054 (contracts test: API.md, exports, schemas up to date), `sync-server-contract.sh --check` |
| Swift wire type `BelloHub/Models/Inbox/BookingClose.swift` (request, `Outcome`, `Status`, `Answer`) | 90700b7d (+ lint fix in the close-out commit) | `BookingCloseTests` (every outcome matches the server schema, only two fields, unknown outcome and extra field refused, every answer read, queue round trip) |
| Launch-hook names in `SupportFiles/LaunchOptions.swift`: `-uiToastHold`, `-uiBoldText`, `-uiButtonShapes`, `-uiCrossFade`, `-uiDimFlashing`, `-uiDifferentiateWithoutColor` (properties `uiToastHold`, `uiBoldText`, `uiButtonShapes`, `uiCrossFade`, `uiDimFlashing`, `uiDifferentiateWithoutColor`; parsed, read by nothing yet) | 90700b7d | `LaunchOptionsTests` |

## The contract, for J-server (SV-01) and J-app1 (FT-01)

```ts
closeBookingByOwner: req { bookingId: string; outcome: "completed" | "noShow" | "reopened" }
                     res { status: "completed" | "noShow" | "confirmed" }
```

- Stored: the booking's `status` and `updatedAt`, nothing else (no reason, note, record, product, photo, nothing from
  her client's file; docs/06). No `closedAt`: nothing reads it, so it is not kept.
- Rules (API.md 6.3, for SV-01 to implement): her own booking only (`NOT_FOUND`, also after `purgeAt`); `completed` /
  `noShow` take a `confirmed`, `completed` or `noShow` booking at any time (she may correct one into the other);
  `reopened` takes `completed`, `noShow` or an already `confirmed` one (replay); `pendingApproval`, cancelled, declined
  are `BOOKING_NOT_ACTIVE`; a reopened visit that has not ended is checked against her calendar like
  `restoreBookingByOwner` (`CONFLICT`). Idempotent. No e-mail, no push, `lastClientAction` untouched, limit
  `ownerCalls`, logs uid + booking id + outcome, no audit document.
- `noShow` here is the visit's state only; the count stays with `markNoShow` per phone (its `mark` with `bookingId`
  keeps setting `noShow` for older apps); `reopened` never removes a mark (`unmark` does).
- The stub answers `TRY_AGAIN` (app: `ServerError.unavailable`, retried), so an action queued before SV-01 is deployed
  waits instead of being dropped. SV-01 replaces only the `handle` body.
- For SV-01, outside this contract: `getBooking` still maps `completed` to `confirmed` on the wire
  (`src/token/getBooking.ts:53`) and `checkInAvailable` accepts a past `confirmed` visit; the page's "Completed" and the
  check-in rule are SV-01's decision.
- For FT-01: `BookingClose` is `Codable` so it can sit in an `OutboundAction.Kind` case (a new case, so an older saved
  queue still decodes); the repository call and the `LinkVisitChange` cases are FT-01's. `LinkVisitChange.swift:11-12`
  ("Closing a visit has no server call") becomes false with FT-01; fix that comment there.

## Decisions (owner's delegation, small and reversible)

- One call for the three outcomes (`completed`, `noShow`, `reopened`) instead of a completed-only call: FT-01 says a
  no-show of a link visit sends the new call, and a no-show without a known phone never reached the server
  (`BookingSyncService+LinkVisits.swift`, the phone lookup). The count stays with `markNoShow`, so no rule is duplicated
  beyond the legacy status write `markNoShow` already does.
- No time check on closing (as `markNoShow`): she knows whether the visit happened, and a phone clock ahead of the
  server would refuse a close right after the start.
- The contract ships with a registered stub rather than an unregistered schema: the contract test ties schemas.json,
  API.md and `index.ts` to the registry, and the stub keeps all three true without new tooling.
- Hook properties are named after the flag (`uiToastHold`, ...), like `uiDark` and `uiIncreaseContrast`.

## State at the end

- Merged `flow-completeness` (9f57f333) into the branch; no conflicts. `scripts/test.sh fast` on the merged head:
  3029/3029, zero warnings (the first run flagged two SwiftLint warnings in this slice's files, fixed: a doubly nested
  enum and a long comment line). No UI tests: nothing visible changed. Web untouched, so no `test-web.sh`.
- Left: nothing in CL-02. SV-01 implements the handler (only the `handle` body), FT-01 the app side; R2 (T1, AX-D)
  gives the six hooks their behaviour. Not deployed, not pushed.

## Keys for the copywriter

None: this slice adds, changes or removes no visible string.
