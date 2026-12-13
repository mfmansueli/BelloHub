# Bello Hub server API (contract v1)

This file is the contract between the server (`firebase/functions`), the web booking app (`web/`, stage S9) and the iOS
`RemoteBookingRepository` (stage S8, second half). It is written first and kept in sync with the code:

- `functions/src/contracts/` holds the zod schemas that the server validates against. They are the source of truth;
  `functions/test/contracts/` checks that **every function below exists, and every exported function is documented here**.
- `functions/contracts/schemas.json` is generated from the same schemas (`npm run gen:schemas`) and committed. Generate
  your Swift or TypeScript types from it if you prefer to not read prose.
- If this file and the code disagree, the code (and its tests) win, and this file is a bug. Tell the backend owner.

Specs: `docs/05-DATA-MODEL.md` (layer B), `docs/06-PRIVACY-SECURITY.md`, `docs/10-WEB-BOOKING.md`,
`docs/11-BACKEND-FIREBASE.md`. Decisions cited as D-numbers are in `docs/02-DECISIONS.md`.

> **Privacy line.** The server never receives a health answer, a note, a photo or an allergy in readable form, and it
> carries no consent text: consents are the professional's own business; the app only records their status (D55). Everything sensitive travels as a sealed envelope (`submitSealed`). The only free text from a client is
> her name, phone, optional email, an optional short note to the professional (<= 300 chars) and a cancel reason
> (<= 200 chars). The page must tell her not to write health information in those two fields.

---

## 1. Transport

All JSON functions are Firebase **callable** functions (2nd gen), region `europe-west1` (D29).

| Environment | Base URL |
|---|---|
| Production / staging | `https://europe-west1-<projectId>.cloudfunctions.net/<name>` |
| Emulator | `http://127.0.0.1:5001/<projectId>/europe-west1/<name>` (the test script uses port 15001) |

**iOS:** `Functions.functions(region: "europe-west1").httpsCallable(name)`. The SDK adds the Auth and App Check tokens.

**Web (plain `fetch`, no Functions SDK, to keep the bundle small):** the callable wire protocol is a plain JSON POST.

```
POST <base>/<name>
Content-Type: application/json
X-Firebase-AppCheck: <App Check token>          (every function; see section 2)
Authorization: Bearer <Firebase ID token>        (owner functions only)

{ "data": <request object> }
```

Success: HTTP 200 and `{ "result": <response object> }`.
Failure: HTTP 4xx/5xx and

```
{ "error": { "status": "FAILED_PRECONDITION", "message": "SLOT_TAKEN", "details": { ... } } }
```

`error.message` is **always a stable machine code from section 3**, never prose and never user data. Do not show it;
map it to your own localized text. `error.details` is optional and never contains personal data.

A function that has several normal outcomes (booked, needs approval, time taken, paused) returns them as a
`status` field of a **successful** response, not as an error. Errors are for things the caller cannot expect.

### Same-origin option (what the web app uses)
`firebase/firebase.json` (`hosting.rewrites`) exposes every public and token function under
`/api/<name>` of the web origin: no CORS, and the page's CSP stays `connect-src 'self'`. Owner functions have no
rewrite (the iPhone calls them through the Functions SDK). The function names and payloads do not change; the same
list is mirrored in `web/hosting.json` (the mock server and the Playwright suite read it) and a unit test keeps the
two in step. `scripts/e2e-local.sh` runs the real page through the Hosting emulator with these rewrites.

### Local development (emulators, no cloud)
```
cd firebase/functions && npm ci && npm run build        # the emulator runs the compiled code in lib/
printf 'PHONE_HASH_PEPPER=local-dev-pepper\n' > .secret.local   # any value; git-ignored
cd .. && firebase emulators:start --project demo-bellohub       # auth 9099, functions 5001, firestore 8080, storage 9199, UI 4000
cd functions && npm run seed                                     # Maria, her page, her availability and a health form
```
The project id **must** start with `demo-`: such an id can never reach the cloud. Base URL
`http://127.0.0.1:5001/demo-bellohub/europe-west1/<name>`. In the emulator only:
- the **email code is always `123456`** and "sending" an email only counts it (nothing is written down);
- **SMS**: use the Auth emulator's real phone sign-in (`signInWithPhoneNumber`); each code is printed in the emulator log and
  listed at `GET http://127.0.0.1:9099/emulator/v1/projects/demo-bellohub/verificationCodes`;
- App Check is not enforced (a missing token is accepted);
- pushes are not sent; `emulatorOutbox` records `{type: "push", kind, id}` so a test can wait for one.
`ENFORCE_APP_CHECK`, `WEB_BASE_URL`, `WHATSAPP_AUTOMATION`, `PLAN_PRODUCT_IDS`, `APPLE_SIGNIN_KEY_ID` and `TRUSTED_PROXY_HOPS` (how many
proxies append to `X-Forwarded-For`; 1 by default, 2 is expected behind the Hosting rewrites once a staging log confirms
it) are deploy parameters (`functions/.env.<project>`); their defaults suit the emulator.

### CORS
Allowed origins: `https://bellohub.app`, any `https://*.bellohub.app`, and the Hosting domains of our own projects:
`https://bellohub*.web.app`, `https://bello-hub*.web.app` (preview channels included) and the same on `firebaseapp.com`.
A Hosting site whose id does not start with `bellohub` or `bello-hub` is refused. The emulator accepts any origin.

## 2. Access levels and App Check

| Level | Needs | Functions |
|---|---|---|
| `public` | App Check token | no login, no token in the input |
| `token` | App Check token + a secret token in the input | the client's manage link or portal link |
| `owner` | App Check token + Firebase Auth ID token of the professional (Sign in with Apple, or phone; **no phone number is required on the token**, D44) | everything under section 6 |
| `http` | none (see each) | `appStoreNotifications` |

App Check enforcement is a deploy-time parameter (`ENFORCE_APP_CHECK`, default `false`; a human turns it on after
staging passes, H5). With it off, a missing token is accepted and the call is still rate limited. **The browser sends no
App Check token** (D46: no Firebase SDK, no reCAPTCHA, `connect-src 'self'`), so `ENFORCE_APP_CHECK` must stay off for
the projects the web page calls, or the public/token functions must be exempted before it is turned on.

**Rate limits** (all return `RATE_LIMITED` with `details.retryAfterSeconds`): per IP (SEC-02: an IPv6 address counts as
its /64, an IPv4-mapped one as its IPv4; `lib/clientIp.ts`), per token, per phone or email and
per professional, listed on each function. The numbers are in `functions/src/config/limits.ts`.

**E-mail budget** (SEC-01, D77: Resend's free plan sends 100 a day for the whole project). Every e-mail the server
sends passes `lib/emailBudget.ts`: one project-wide daily count (`EMAIL_DAILY_BUDGET`, default 100) of which booking
e-mails may use 70%, so the rest is kept for e-mail codes; 12 a day to one address (any kind); per professional 40
codes and 30 booking e-mails a day. A code over a limit is `RATE_LIMITED`; a booking e-mail over a limit is skipped
(the booking still succeeds, D31). Logs: `email.sent {template}` for each e-mail, `email.capped` (her or the address's
cap), `email.budgetReached {kind}` (the project's day): the alert to watch is `email.budgetReached`, and the daily count
of `email.sent` against the plan. Her own words (display name, service names) are made inert in every e-mail
(`lib/emailText.ts`: no web or mail address in them can become a link), and an owner move or edit that changes nothing
sends nothing.

## 3. Error codes (`error.message`)

| Code | HTTP | When | `details` |
|---|---|---|---|
| `INVALID_ARGUMENT` | 400 | The input does not match the schema | `{ fields: ["client.phone", ...] }` (paths only, never values) |
| `UNAUTHENTICATED` | 401 | Owner function without a valid ID token | |
| `APP_CHECK_REQUIRED` | 401 | Enforcement is on and the App Check token is missing or invalid | |
| `FORBIDDEN` | 403 | Signed in but not allowed (not the owner of the resource) | |
| `NOT_FOUND` | 404 | Unknown slug, token, id | |
| `TOKEN_EXPIRED` | 404 | The token exists but its time is over (booking + 7 days; portal after 180 idle days; revoked); a key request answered after its 10 minutes (6.9) | A manage link: `slug`, the professional's public address (WEB-05), also for 180 days after the booking was purged (`lapsedLinks`); nothing about the client |
| `RATE_LIMITED` | 429 | Too many calls | `{ retryAfterSeconds }` |
| `VERIFICATION_FAILED` | 403 | The phone ID token, the email proof or the trusted-device token is missing, wrong, used, expired or for another contact or page | |
| `VERIFICATION_REQUIRED` | 400 | `createBooking` with a trusted-device token (`device`) for a booking that would not be confirmed at once (approval needed, no-show limit): verify by e-mail code instead | |
| `INVALID_CODE` | 400 | Wrong or expired email code (also after 5 wrong tries) | |
| `NOT_ALLOWED` | 400 | The professional's rules do not allow this action now | `{ action: "message" \| "request" \| "direct" }` the path that is allowed instead |
| `CONFIRMATION_REQUIRED` | 400 | A late cancellation needs `acceptLateWarning: true` | |
| `BOOKING_NOT_ACTIVE` | 400 | The booking is cancelled, declined, past or otherwise not in a state for this action | `{ status }` |
| `SLUG_TAKEN` | 409 | `claimSlug`: someone else owns it | |
| `KEY_MISMATCH` | 400 | `submitSealed` used a `keyId` the professional does not hold (refetch `getFormContext`) | |
| `PAYLOAD_TOO_LARGE` | 400 | An envelope or a profile is over its cap | `{ maxBytes }` |
| `CONFLICT` | 409 | An id is already used with different content | |
| `NOT_PUBLISHED` | 400 | `createFormLink`: she has no published page (no address, no inbox key) yet | |
| `PRO_REQUIRED` | 400 | `createFormLink` for one of her own forms without an active plan on the server (only while the server verifies plans, 6.8) | |
| `LINK_EXPIRED` | 404 | A form link past its 30 days (`getFormLinkContext`, `getConsentPage`, `submitSealed`); after 7 more days it is `NOT_FOUND` | `{ slug }` (her public address) |
| `LINK_CANCELLED` | 404 | A form link she cancelled (`getFormLinkContext`, `getConsentPage`, `submitSealed`), W8c; at its purge time it is `NOT_FOUND` | `{ slug }` (her public address) |
| `KIND_MISMATCH` | 400 | `submitSealed`: the envelope kind is not the one the link takes (`form` for her own form, `intake` for the health form; `form` never through a booking link) | |
| `ALREADY_ANSWERED` | 409 | `submitSealed` through a form link that already holds a different answer (one answer per link) | |
| `NOT_CONFIGURED` | 503 | A provider (email, App Store) is not set up in this environment | |
| `TRY_AGAIN` | 503 | A transient contention or outage; repeat after a moment | |
| `RECENT_SIGN_IN_REQUIRED` | 401 | SEC-07 (D347): a key change (`updateInboxKey`, a `publishProfile` that makes another inbox key current, `setSeedFingerprint` with `replace`) from a sign-in older than 5 minutes (`auth_time`). Sign in with Apple again, then repeat | |
| `DEVICE_REMOVED` | 403 | D345: this install's `deviceId` was removed (`removeDevice`, or "It's not me" on a key request). The app signs out, erases its copy of the records and makes a new `deviceId` at the next sign-in | |
| `SEED_MISMATCH` | 400 | D346: `setSeedFingerprint` with a fingerprint other than the account's (this device holds another vault key). Wait for the key (iCloud Keychain, approval, recovery key), or start with a new key (`replace`) | |
| `INTERNAL` | 500 | Anything else. Never carries details | |

The HTTP status is the one the Firebase callable protocol sends for the underlying status (a test checks it); clients
should branch on `error.message`, not on the number.

## 4. Conventions

```ts
type LocaleId = "pt-BR" | "pt-PT" | "es-MX" | "es-419" | "es" | "en" | "en-GB" | "it" | "fr" | "de" | "tr" | "id" | "hi" | "ar";
type Instant   = string;  // ISO-8601, e.g. "2026-10-08T17:30:00.000Z". Responses always use UTC with milliseconds.
                          // Requests accept any ISO-8601 with "Z" or a numeric offset.
type LocalDate = string;  // "YYYY-MM-DD" in the professional's timeZoneID
type E164      = string;  // "+5511987654321": "+", then 7 to 15 ASCII digits, the first not 0. The shape of a stored number
type NewPhone  = E164;    // E164 that also starts with the calling code of a country (a number given now on a public page)
type Token     = string;  // 22 characters of base64url = 128 random bits
type Uuid      = string;  // lowercase UUID v4
type Slug      = string;  // /^[a-z0-9][a-z0-9-]{1,28}[a-z0-9]$/, 3 to 30 chars, not in the reserved list
```

- Slug reserved list: `m p api admin app www help support static assets login auth bookings book status privacy terms legal about`
  (and anything with `--`).
- Phones are read by the telephone engine of the app and the browser (D154) before they reach the server. The server
  checks plain text and never "fixes" it (D155): no spaces, no letters, no other digits, no number type in JSON.
  - `NewPhone` (`createBooking`, `joinWaitlist`, the phone `confirmPresence` fills in) also needs the calling code of a
    country, from `lib/callingCodes.generated.ts` (the engine's own list; `scripts/sync-phone-engine.sh --check` and
    `contracts.test.ts` fail when it drifts). A code no country uses (+999) and the codes of no country (+800, +870, ...)
    are refused. Emergency and short numbers are refused by their length. The server holds no number plans.
  - `E164` (everything else: owner calls, `findBookings`, answers) is the shape only, so an old number with a code no
    country uses can still be read, marked, stopped, published and deleted. A stored number is never rewritten.
  - A refusal is `INVALID_ARGUMENT` with the field's path. It comes before any document is read, so it is the same
    whether or not the number belongs to a client, and it uses no allowance.
  - The floor of 7 digits is `PHONE_MIN_DIGITS` in `contracts/common.ts`. Its copies: `contracts/schemas.json` (generated)
    and `BelloHubTests/Resources/ServerContract/schemas.json` (`scripts/sync-server-contract.sh`), this section,
    `web/test/mock-server/api.ts`, `PhoneShape.digitCount` in the app and the engine. Deploy order: the server takes 7 before
    an app or a page that sends 7.
- A data request is sealed: the server never sees its phone, so comparing it with the one on file (D157) happens only in
  the app. No request carries a phone to compare.
- Email is trimmed and lower-cased by the server.
- Strings are NFC-normalized and stripped of control characters; lengths are caps (extra is rejected, not cut).
- Times are instants. Calendar days (`LocalDate`) are in the professional's `timeZoneID`. Slots are returned as instants;
  show them in the **business** time zone.
- Start times (D56): the slot grid (`slotStepMinutes` of the availability: 10, **15 by default**, 20, 30, 60, or 0 = match
  the service) from the start of each working stretch, plus starts anchored right after and right before every visit,
  break and block and at both edges of each stretch (rounded inwards to the 5-minute clock). A service's
  `prepMinutes`/`cleanupMinutes` are blocked around the visit and its `processingMinutes` (from `processingStartMinutes`)
  leave her free inside it; none of them change the visible duration or the price.
- **Total duration of a booking** = service minutes + sum of chosen add-on minutes + guests x service minutes
  (guests are the same service, back to back, D19). The server computes it; the client never sends durations.
- **Policy snapshot (D47).** `policy`, `rulesText` and the no-show setting that concerns the client (`lateCancelCounts`)
  are copied onto the booking when it is made; a later `publishProfile` / `publishAvailability` changes only bookings made
  afterwards. `getBooking` returns the booking's own copy, so the manage page shows the rules in force at booking time.

### Shared shapes

```ts
type Money = { display: "show" | "startingFrom" | "onRequest"; amount?: number };   // amount in the profile's currency, <= 2 decimals

type CancellationPolicy = {
  freeWindowHours: 2 | 12 | 24 | 48 | 72;
  clientCanReschedule: boolean;
  maxReschedules?: number;            // omitted = no limit
  afterWindowCancel: "allow" | "message";
  afterWindowReschedule: "request" | "message";
  askConfirmation: boolean;
  graceMinutes: number;               // 5...20
};

type InboxKey = { keyId: string; alg: "hpke-v1"; pub: string };   // pub = base64url of 32 bytes; keyId = base64url(SHA-256(pub)[0..8]); the server checks it

type PublicProfile = {
  schemaVersion: 1;
  slug: Slug;
  displayName: string;                // <= 80
  businessName?: string;              // <= 80
  bio?: string;                       // <= 600, plain text with line breaks
  city?: string;                      // <= 80; the public city (never the street); a blank one is absent
  visitMode?: "studio" | "clientHomes" | "both";   // D116: where she sees clients; absent = "studio" (pages before D116)
  serviceArea?: string;               // D116: <= 80, the area she covers for home visits, in her words; blank = absent;
                                      // kept only with "clientHomes" or "both" (dropped on a studio page)
  regionCode: string;                 // ISO 3166-1 alpha-2
  photo?: string;                     // "data:image/jpeg;base64,..." <= 120 KB
  timeZoneID: string;                 // IANA id
  currencyCode: string;               // ISO 4217
  locales: LocaleId[];                // booking page languages, first is the default (1...6)
  whatsappE164?: E164;                // shown as "Message <Name>"
  credentials: { title: string; institution?: string; year?: number; registrationNumber?: string }[];   // <= 20, only those she chose to show
  services: {
    id: Uuid; name: string; category?: string; durationMinutes: number; price?: Money;
    prepMinutes?: number; cleanupMinutes?: number;                 // 0...60, D56: blocked before / after, not shown
    processingStartMinutes?: number; processingMinutes?: number;   // D56: she is free inside the visit; start + length <= durationMinutes
    patchTestHoursBefore?: number;   // D62-12: 1..336; the page says a patch test is asked this long before the first visit (information, never a block)
    options?: { id: Uuid; name: string /* ≤60 */; minutes: number /* 5..720 */; price?: number }[];   // D183: 1..20, in her order; they do not count toward the 60 services
    optionChoice?: 'one' | 'oneOrMore';   // D183: absent is 'one'
    kind?: 'service' | 'package';         // D184: absent is 'service'
    package?: { serviceId: Uuid; sessions: number /* 2..50 */; intervalWeeks: number /* 1..52 */ };   // only and always on a package
  }[];                                                              // active services only, <= 60; at least one while
                                                                    // booking.acceptingBookings, none allowed on an offline page
  addOns: { id: Uuid; name: string; minutes: number; priceText?: string;
            showsWithServiceIDs?: Uuid[]; showsWithCategories?: string[] }[];                          // offered add-ons, <= 30; D190, 5.1b
  booking: { acceptingBookings: boolean; pausedUntil?: Instant; requiresApproval: boolean; maxGuests: 0 | 1 | 2; maxDaysAhead: number };
  policy: CancellationPolicy;
  rulesText: Partial<Record<LocaleId, string>>;   // generated by the app from `policy`, one text per booking language, <= 2000 each
  legalNotice?: string;               // optional "Impressum"-style text, <= 2000
  inboxKey: InboxKey;
  location?: PublicLocation;          // where she works, only when she chose "also on my booking page" (below)
  updatedAt: Instant;                 // set by the server
};

// Where she works (owner, 2026-10-11). The app formats it and builds both map links from the text (no SDK, no
// geocoding); the server checks their shape and prints them as they are.
type PublicLocation = {
  lines: string[];                    // 1...3, <= 120 each: street and number, then postal code and city in the region's order
  directions?: string;                // "how to find us" (floor, bell, landmark), <= 300
  maps: { apple: string;              // "https://maps.apple.com/?address=<percent-encoded>"
          google: string };           // "https://www.google.com/maps/search/?api=1&query=<percent-encoded>"
};
```

`intake` (the health-form template: the questions) is published inside `publishProfile` but is **not** part of
`getPublicPage`; it is returned by `getFormContext`. Bello Hub writes no consent text (D55); documents written before
D55 may still hold a `consent` map, which the server ignores. D235: the booking page never asks for a signature, so
`intake` carries the questions only (`intake.consent` is `INVALID_ARGUMENT`); a consent goes by its own link (5.x
`createFormLink`).

---

## 5. Public and token functions (the web app)

### 5.1 `getPublicPage`  (public)
```ts
req: { slug: Slug }
res: {
  profile: PublicProfile;             // without `intake`
  intakeAvailable: boolean;           // the professional published a health form
  features: { whatsAppAutomation: boolean; smsCallingCodes: string[] };   // e.g. ["55","351"]; D31, D37
  serverTime: Instant;
}
```
Errors: `NOT_FOUND`. Limits: 120/min per IP. Paused pages are returned normally (`booking.acceptingBookings` /
`booking.pausedUntil`); render the notice and hide the booking button.

### 5.1a Options and packages (D183, D184)

A service may have `options` (an area, a length). Every call that books or offers a time (`getSlots`, `holdSlot`,
`createBooking`, `rebook`, `offerWaitlistSlot`) then takes `optionIds`: at least one, and exactly one unless the
service's `optionChoice` is `oneOrMore`. An unknown id, a repeated id, a second id for a "one" service, no id when the
service has options, or any id for a service without options is `INVALID_ARGUMENT` with `fields: ["optionIds"]`. The
server works out the rest from what she published, never from the client: the name ("Laser hair removal: Underarm +
Upper lip", options in her order), one person's minutes (the options added up; then guests repeat them and add-ons are
added once, as in D19) and each option's price. The booking keeps them as `serviceOptions` and holds keep `optionIds`.
"Keep my day compact" and the waitlist count a service with options as its shortest option. A client that sends no
`optionIds` for a service without options books exactly as before. A package (`kind: "package"`) is booked like any
service (its first session); the booking keeps its `package` terms and `getBooking` returns `package`.
`registerManualBooking` and `updateBookingByOwner` take the app's `serviceOptions`, whose minutes must add up to
`serviceMinutes`.

### 5.1b Add-ons that show with some services (D190)

An add-on may carry `showsWithServiceIDs` (service ids) and `showsWithCategories` (category names), each at most 60.
Both absent or empty means it goes with every service, which is how older apps publish it. Otherwise it goes with a
listed service or with a service whose category is listed; categories compare as the app compares them (spaces
collapsed, case and accents ignored). The page offers an add-on only where it goes. `getSlots`, `holdSlot`,
`createBooking`, `rebook` and `offerWaitlistSlot` refuse an add-on with any other service: `INVALID_ARGUMENT` with
`fields: ["addOnIds"]`. The app's own visits (`registerManualBooking`, `updateBookingByOwner`) are not limited.

### 5.2 `getSlots`  (public)
```ts
req: {
  slug: Slug; serviceId: Uuid | 'manual'; optionIds?: Uuid[]; addOnIds?: Uuid[]; guests?: 0 | 1 | 2;
  from: LocalDate; to: LocalDate;     // inclusive, at most 42 days
  holdKey?: string;                   // your own hold does not block you
  rescheduleToken?: Token;            // moving an existing booking: its own time does not block it, and its service/add-ons/guests are used
}
res: {
  timeZoneID: string;
  durationMinutes: number;            // total duration used to compute the slots
  paused: boolean;                    // the page does not accept bookings now: `days` is empty
  days: {
    date: LocalDate;
    slots: Instant[];                 // shown by default: with compactDay on, the starts that leave no dead gap (D56)
    more?: Instant[];                 // the other free starts, behind "Show all times"; absent when there are none
  }[];                                // one entry per day of the range, `slots: []` when none
}
```
`serviceId: 'manual'` is accepted only for a manual booking's reschedule-token flow; without that token there is no
published offer by that id.
Semantics mirror the iOS `FreeSlotsCalculator`: weekly hours, breaks, days off, buffer (around bookings and holds,
none around blocks), minimum notice, booking window, business time zone, daylight saving (a time that does not
exist moves to the first valid time, a time that happens twice means its first occurrence), and D56: anchored starts,
the extra and processing time of the service and of every booking and hold (snapshotted when they are made), and the
compact-day ranking (a gap shorter than her shortest published offer plus the buffer is dead; per gap the starts that
leave none come first, or the least dead time when none can). `holdSlot`, `createBooking` and the reschedule calls accept
any start of `slots` or `more`. Confirmed and
pending-approval bookings and unexpired holds occupy time. Errors: `NOT_FOUND` (slug, service, token). Limits: 60/min per IP.

### 5.3 `holdSlot`  (public)
Soft hold of 5 minutes while the client types her details.
```ts
req: { slug: Slug; serviceId: Uuid; optionIds?: Uuid[]; addOnIds?: Uuid[]; guests?: 0 | 1 | 2; startsAt: Instant; holdKey: string }   // holdKey: 16...64 random chars made by the browser
res: { status: "held"; holdId: string; expiresAt: Instant }
   | { status: "slotTaken"; alternatives: Instant[] }      // up to 5 next free starts
   | { status: "paused" }
```
One hold per `holdKey`: a new hold replaces the previous one. Limits: 20/hour per IP, and at most 3 live holds per
caller's address on one professional's calendar (SEC-06; `RATE_LIMITED` with the seconds until the first one lapses).

### 5.4 `getHold`  (public)
Opens a link the professional sent from the waitlist (`<web>/<slug>/time?offer=<holdKey>`).
```ts
req: { slug: Slug; holdKey: string }
res: { serviceId: Uuid; optionIds?: Uuid[]; addOnIds: Uuid[]; guests: number; startsAt: Instant; endsAt: Instant; expiresAt: Instant }
```
Errors: `NOT_FOUND`, `TOKEN_EXPIRED`.

### 5.5 `sendEmailCode`  (public)
Sends a 6-digit code (30 minutes, 5 tries). **The only verification the web page uses (D46):** the page keeps
`connect-src 'self'` and loads no Firebase SDK. SMS (5.7) stays available for a later API-side SMS provider.
```ts
req: { slug: Slug; email: string; locale: LocaleId; purpose: "booking" | "find"; holdKey?: string }
res: { resendAfterSeconds: 30; expiresInSeconds: 1800 }
```
With `purpose: "booking"` and the browser's `holdKey`, a live soft hold under that key is extended to
10 minutes (the code itself lasts 30; never shortened, never revived once expired, offer holds untouched), so waiting for the e-mail does not
lose the time.
Errors: `RATE_LIMITED` (resend before 30 s; 5/hour per email; 20/hour per IP (SEC-27: carrier NAT); 40/day per
professional; the e-mail budget of section 2, SEC-01),
`NOT_CONFIGURED` (no email provider in this environment: show SMS only). The response is identical whether or not the
email is known. In the emulator the code is the fixed `123456`. SEC-10 (D268): one code per address, page and purpose; a
new code keeps the wrong guesses of the live one.

### 5.6 `verifyEmailCode`  (public)
```ts
req: { slug: Slug; email: string; code: string; purpose: "booking" | "find" }   // SEC-10, SEC-27: the page and purpose of the code
res: { proof: string; expiresInSeconds: 1800 }       // single use, for that page and purpose only
```
Errors: `INVALID_CODE` (also once 10 wrong codes in a day locked the address for that page and purpose, D268),
`RATE_LIMITED` (10/hour per IP and address). A `booking` proof never finds bookings and a `find` proof never books.

### 5.7 Verifying a phone  (**not used by the web page**, D46)
The server still accepts `verification: { method: "phone", idToken }` on `createBooking` / `findBookings`: a Firebase Auth
phone ID token whose provider is `phone`, whose `phone_number` equals the phone in the request, and whose sign-in is at
most 10 minutes old. The booking page does **not** use it (its CSP forbids the Firebase JS SDK and reCAPTCHA); clients
verify by e-mail code (5.5, 5.6). The path is kept for an SMS provider behind our own API later (D37 allow-list); no
client code path requires the phone provider. `features.smsCallingCodes` is still returned for that day.

### 5.8 `createBooking`  (public)
```ts
req: {
  slug: Slug; serviceId: Uuid; optionIds?: Uuid[]; addOnIds?: Uuid[]; guests?: 0 | 1 | 2;
  startsAt: Instant;
  client: { name: string /* <= 80 */; phone: NewPhone; email?: string; locale: LocaleId };   // nothing else about her: no first-visit answers (D45)
  guests?: 0 | 1 | 2;                             // a COUNT; guest names are never sent or stored (D48)
  note?: string;                                  // <= 300, shown only to the professional; the only free text
  atClientHome?: boolean;                         // D116: "At your home" on a "both" page (below)
  verification: { method: "phone"; idToken: string }
              | { method: "email"; proof: string }         // requires client.email = the verified one
              | { method: "device"; token: Token }         // trusted device: same page, same client.email (below)
              | { method: "whatsapp" };                    // no proof: an unverified request (below); needs client.email
  idempotencyKey: Uuid;                           // new for each attempt the user starts; reuse it only to retry the SAME request
  holdKey?: string;                               // converts your hold
}
res: { status: "confirmed" | "pendingApproval"; bookingId: string; manageToken: Token; startsAt: Instant; endsAt: Instant;
       timeZoneID: string; serviceName: string; emailSent: boolean;
       reference?: string;                 // "whatsapp" only: 5 characters from 23456789ABCDEFGHJKMNPQRSTUVWXYZ
       requestExpiresAt?: Instant;         // "whatsapp" only: when the request is released if she has not answered
       approval?: "newClient" | "personal"; // a request only (JOURNEY-06): her first booking, or she confirms this client's bookings personally; never a count, never the plan (D42)
       deviceToken?: Token; deviceTokenExpiresAt?: Instant;    // confirmed + "email" only: a trusted-device token
       atClientHome?: true }                                    // D116: the booking is a home visit
   | { status: "slotTaken"; alternatives: Instant[] }          // -> Bk-4 with "That time was just taken. Here are the next ones"
   | { status: "paused"; pausedUntil?: Instant; cause?: "noShows" } // -> Bk-1 notice, or Bk-10 "online booking is paused for now" when it is about her; cause: the no-show limit (JOURNEY-20)
```
- One Firestore transaction (D32) checks the pause switch, the no-show action, the slot against everything that occupies time,
  and creates the booking. **Two simultaneous requests for one slot: exactly one wins, the other gets `slotTaken`.**
- `pendingApproval` (-> Bk-10) when: the professional confirms new clients and this phone is new to her; or this phone
  is new and her iPhone set `holdNewClients` (**her 10 free registrations are used and she has no plan**, D42, D61,
  6.3 `setHoldNewClients`); or the no-show limit is reached with the action "approve new bookings" (D13). The response
  never says which, and nothing on the page mentions plans or limits. A new phone that books and is confirmed is
  registered at once (it counts toward the 10, and the app's later `reserveRegistration` for the same phone does not count twice).
- `manageToken` is returned **once**; the server keeps only its SHA-256. The page stores it nowhere: the URL is the key.
  Retrying with the same `idempotencyKey` and the same request returns the same booking with an **additional** token,
  provided the retry carries the same verification (the same email `proof`, or a fresh valid one for that address; a
  phone ID token is checked on every call). An idempotency key alone opens nothing.
- A confirmation email is sent when `client.email` is given and a provider is configured (`emailSent`). Every booking
  e-mail is a text part plus a simple HTML part built from it (web tokens: ivory page, graphite text, orange links; no
  image, no tracking). The personal link stands alone on its line and, in the HTML part, also as a "Change or cancel"
  button; the confirmation, request-received (only when the address is public), approval and change e-mails add where
  she works (6.2) after the first paragraph, with an Apple Maps and a Google Maps link. The approval and the change
  e-mails mint one more manage token (same five-link cap) so they carry the exact link too. `EMAIL_REPLY_TO`
  (parameter, empty by default) adds a `Reply-To` when set.
- The request is **closed** (D45, D48): any field not listed (`heardFrom`, `hadBefore`, guest names, anything inside
  `client` beyond the four fields) is `INVALID_ARGUMENT` with its path. The server stores the note and the guest count only.
- Limits: 10/hour per IP, 5/hour per phone, 300/day per professional.
- **Unverified request (`whatsapp`, "I didn't get the code").** Allowed only when her public page has `whatsappE164`
  (else `NOT_ALLOWED`). The booking is always `pendingApproval` (whatever else applies), stored with
  `verification: "whatsapp"`, a `reference` and `pendingExpiresAt` = the earlier of 4 hours from now (SEC-06) and the visit's
  start; the response carries both so the page can prefill the WhatsApp message. No e-mail is sent when it is made (the
  address is not proven); approving it (6.3 `respondBookingRequest`) mints a new manage token and e-mails the personal
  link. If she does not answer, `cleanupJob` sets it to `declined` with `expiredAt` and the time is free again. Extra
  limits: 5/day per IP, 3/day per e-mail, 3/day per phone, 10/day per professional (SEC-06), one waiting per caller's address (IPv6: its /64), and at most 2 waiting unverified
  requests per phone and per e-mail with one professional (`RATE_LIMITED` with `retryAfterSeconds` until the earliest
  one is released). A replay with the same `idempotencyKey` must use the same kind of verification.
- **Trusted device (`device`).** A booking confirmed with a fresh `email` proof returns `deviceToken` (90 days, never
  renewed, only its SHA-256 is stored, at most 5 per e-mail and page; a sixth replaces the oldest). The token stands in
  for the proof on a later booking on the **same page** with the **same `client.email`**; any other page, address,
  an expired or forgotten token is `VERIFICATION_FAILED`. It never skips a look by the professional: when the booking
  would wait for approval (her new-client switch, the free registrations, the no-show limit) or the client is at the
  no-show limit, the answer is `VERIFICATION_REQUIRED` and the page asks for the code. A pause still answers `paused`.
  Revocation: 5.18 `forgetDevice`, a client data delete (6.7) and an account delete remove it; it is never issued for
  `whatsapp`, `device` or `phone` bookings.
- **The no-show signal (JOURNEY-07, SV-03).** A booking made while the client is at her no-show limit (policy on, any
  action) is stored with `noShowLimitReached: true` (section 8), so her app can tell her. A `paused` answer about this
  client only (her limit with "Pause online booking", or "Stop online booking") to a call with a proof (code, device,
  personal link) leaves a note in `bookingAttempts` and pushes `bookingAttempt` (section 7); the answer to the page does
  not change.
- **A typed phone is a hint, never an identity (D82, SEC-05).** The page acts on what the server knows about the phone
  (one of her clients, her no-show limit, a stop) only when the call proves it is that client: a `phone` (SMS) token, a
  personal link of a booking whose phone was proven, or an `email` proof / `device` token for an address already proven
  for that client (`contacts.emailHashes`: the address of the booking that made her the client, of a booking with an SMS
  code, or of a request she approved; at most 3). Otherwise the visitor is answered as a new client whatever the phone
  is (no `paused`, no `personal`), so no answer reveals anything about the person behind a number. Such a booking is
  stored with `phoneUnproven: true` (section 8): the app asks her before filing it under a client with that number. It
  still carries `noShowLimitReached` when the phone is at her limit, a phone already registered is never counted again
  (it waits as `newClient`, never behind the plan), and the no-show marks keep counting per phone. A `whatsapp` request
  proves nothing, so it is always answered this way.
- **Home visits (D116, lite).** The page's `visitMode` decides: `clientHomes` makes every booking a home visit
  (`atClientHome` true whatever was sent); `both` takes the client's choice (`true` = at her home, absent or `false` =
  at the professional's place); `studio` or no mode refuses `atClientHome: true` with `INVALID_ARGUMENT`
  (`fields: ["atClientHome"]`). A home visit is stored with `atClientHome: true` (section 8) and answered with it.
  **No client address is sent, accepted or stored anywhere**: the professional messages the client for it. Her own
  address is never shown for a home visit (`getBooking.location`, the e-mails, the calendar file the page builds); the e-mails say instead,
  under "Where", that she will message the client for the address (on WhatsApp when her page has a number). Book again
  (5.13) repeats an earlier home visit while the page still offers it and drops the choice when it no longer does.
  The idempotency fingerprint includes `atClientHome: true`, so a retry that changes the place is `CONFLICT`.
Errors: `INVALID_ARGUMENT`, `NOT_FOUND`, `NOT_ALLOWED` (`whatsapp` without her number), `VERIFICATION_FAILED`,
`VERIFICATION_REQUIRED` (`device` only), `CONFLICT` (idempotency key reused with a different request), `RATE_LIMITED`.

### 5.9 `findBookings`  (public)  -> Bk-11
The web page calls it with `email` and an e-mail proof from 5.6 (D46); the phone form is kept for a later SMS provider.
```ts
req: { slug: Slug; phone?: E164; email?: string;    // email + an "email" proof (the page), or phone + a "phone" token (not used by the page)
       verification: { method: "phone"; idToken: string } | { method: "email"; proof: string } }
res: { bookings: { bookingId: string; manageToken: Token; serviceName: string; startsAt: Instant; endsAt: Instant;
                   timeZoneID: string; status: "confirmed" | "pendingApproval" }[] }   // upcoming only
```
Each found booking gets a **new additional** manage token (at most 5 per booking; the oldest is replaced), so links she
already holds keep working. An empty list is a normal answer and looks the same whether or not the phone exists.
Limits: 10/hour per IP, 5/hour per phone.

### 5.10 `joinWaitlist`  (public)
```ts
req: { slug: Slug; serviceId?: Uuid; name: string; phone: NewPhone; locale: LocaleId; dayFrom: LocalDate; dayTo: LocalDate }
res: { ok: true }
```
Same person, service and range twice is one entry. `dayTo` at most her `maxDaysAhead` from today (SEC-11, else
`INVALID_ARGUMENT`). Limits: 5/hour per IP, 3/day per phone, 20 new entries a day and 100 waiting per professional. One
waiting-list alert an hour reaches her; the entries after it only wake the app (D267).

### 5.11 `getBooking`  (token)  -> Bk-9
```ts
req: { token: Token }
res: {
  bookingId: string;
  status: "confirmed" | "pendingApproval" | "cancelledByClient" | "cancelledByPro" | "declined" | "completed" | "noShow";
                                      // JOURNEY-04: "completed" only after her close (closeBookingByOwner, 6.3); a past
                                      // visit she has not closed stays "confirmed" with phase "past"
  phase: "upcoming" | "inProgress" | "past";
  slug: Slug;
  professional: { displayName: string; businessName?: string; whatsappE164?: E164 };
  service: { id: Uuid; name: string };
  addOns: { id: Uuid; name: string; minutes: number }[];
  guestCount: number;
  startsAt: Instant; endsAt: Instant; durationMinutes: number; timeZoneID: string;
  serverTime: Instant;                // the server clock: a phone with a wrong clock still shows the right free window
  client: { name: string };
  contact: { hasEmail: boolean; hasPhone: boolean };   // WEB-12: which contacts the booking holds (never the values)
  policy: CancellationPolicy;         // D47: the policy in force when the booking was made (not the page's current one)
  rulesText: Partial<Record<LocaleId, string>>;   // D47: the rule texts published at booking time (the page's current texts only for bookings older than the snapshot)
  lateCancelCounts: boolean;          // D47: under the no-show policy of booking time, a late cancellation counts as a missed visit
  noShowLimit?: number;               // D47: her no-show limit at booking time; present only when that policy was on (say it only then)
  actions: {
    cancel: "free" | "allowedWithWarning" | "askByMessage" | "unavailable";
    reschedule: "direct" | "request" | "message" | "unavailable";
    isInsideFreeWindow: boolean; hoursUntilStart: number; cancellationWouldBeLate: boolean;
    canConfirmPresence: boolean;      // policy asks for confirmation, not confirmed yet, upcoming
    canReportLate: boolean;           // confirmed and starts within 3 hours or already started and not past
  };
  clientConfirmedAt?: Instant; lateByMinutes?: number; rescheduleCount: number;
  pendingReschedule?: { requestedStart: Instant; status: "pending" | "declined" };
  intakeRequired: boolean;            // first visit, or the last sealed form is older than 12 months; never for an unanswered WhatsApp request (SEC-09)
  location?: PublicLocation;          // where she works: a confirmed booking, or any booking when she made it public (6.2); never a home visit
  atClientHome?: true;                // D116: a home visit; she messages the client for the address (none is stored)
  tokenExpiresAt: Instant;            // visit end + 7 days
}
```
Errors: `NOT_FOUND`, `TOKEN_EXPIRED`. Limits: 60/min per token, 120/min per IP.

### 5.12 `confirmPresence`, `reportLate`, `cancelBooking`, `rescheduleBooking`, `requestReschedule`  (token)
```ts
confirmPresence:    req { token; client?: { email?; phone?: NewPhone } }   res { clientConfirmedAt: Instant; email?; phone?: E164 }
                    // D82: `client` only fills in an address or phone the booking lacks; it never replaces one
reportLate:         req { token; minutes: 10 | 15 | 20 | 30 }         res { lateByMinutes: number; reportedAt: Instant }
cancelBooking:      req { token; reason?: string /* <= 200 */; acceptLateWarning?: boolean }
                    res { status: "cancelled"; isLateCancellation: boolean }
rescheduleBooking:  req { token; startsAt: Instant }                  // "direct" mode only
                    res { status: "moved"; startsAt: Instant; endsAt: Instant; rescheduleCount: number }
                      | { status: "slotTaken"; alternatives: Instant[] }
requestReschedule:  req { token; startsAt: Instant; note?: string /* <= 300 */ }   // "request" mode only
                    res { status: "requested" }
                      | { status: "slotTaken"; alternatives: Instant[] }
```
The rules are the booking's own policy snapshot (D47), evaluated at the server's time (see `actions` in `getBooking`).
A late cancellation is recorded against the client only when `lateCancelCounts` was on at booking time.
`cancelBooking` after the free window: `allowedWithWarning` needs `acceptLateWarning: true` (else `CONFIRMATION_REQUIRED`);
`askByMessage` is `NOT_ALLOWED` with `details.action = "message"`. A cancellation frees the slot and can match the waitlist.
`requestReschedule` leaves the current time reserved until the professional answers (one open request per booking).
Errors: `NOT_FOUND`, `TOKEN_EXPIRED`, `BOOKING_NOT_ACTIVE`, `NOT_ALLOWED`, `CONFIRMATION_REQUIRED`.
Limits: 20/hour per token.

### 5.13 `rebook`  (token)  -> Cl-3
Books the same client again with a manage token (while valid) or a portal token that carries a `rebook` section.
```ts
req: { token: Token; serviceId?: Uuid; optionIds?: Uuid[]; addOnIds?: Uuid[]; startsAt: Instant; idempotencyKey: Uuid }
res: same as createBooking
```
The client is a known one (the token proves it): no new verification, no "new client" approval. A pause, the no-show
action and a stopped client still apply. D82: a link of a booking stored with `phoneUnproven` proves no more than that
booking did (it is answered as 5.8 answers an unproven phone). If the request repeats the original service and add-ons, its guest count is
preserved; changing the offer resets guests to zero.

### 5.14 `getFormContext`  (token)  -> Cl-4, Cl-5, Cl-7
```ts
req: { token: Token }
res: {
  bookingId: string;                  // goes inside the sealed payload
  professional: { displayName: string };
  formVersion: number;
  template: object;                   // opaque to the server: the questions published by the app (docs/10 section 5)
  inboxKey: InboxKey;
  intakeCompletedWithinMonths: boolean;   // a sealed intake was submitted in the last 12 months (a flag, no content)
  checkIn: { available: boolean };        // Cl-5 is open: a confirmed or completed visit (also one added by hand) has
                                          // ended and its links have not lapsed (purgeAt, the end + 7 days). Bk-9 offers
                                          // the way there only after her close as completed (JOURNEY-04); her own
                                          // check-in link opens it for a past visit she has not closed yet
}
```
Errors: `NOT_FOUND` (no health form published), `TOKEN_EXPIRED`.

### 5.15 `submitSealed`  (token)  -> Cl-4, Cl-5, Cl-7
```ts
req: { token: Token;
       envelope: { v: 1; suite: "hpke-x25519-hkdf-sha256-chacha20poly1305"; keyId: string; kind: "intake" | "checkin" | "datarequest" | "form" | "avatar" | "formPhoto" | "formFile" | "consentSignature" | "address";
                   itemId: Uuid; enc: string /* base64url, 32 bytes */; ct: string /* base64url */ };
       link?: "booking" | "form" }   // FORMS-B: which kind of link `token` is; absent = "booking" (pages before form links)
res: { ok: true }
```
Caps on the decoded ciphertext: `intake` 256 KB + 1 KB, `checkin` 3 MB + 1 KB, `datarequest` 8 KB + 1 KB, `form` 64 KB + 1 KB, `avatar` 192 KB + 1 KB, `address` 4 KB + 1 KB. Bodies over 200 KB are stored in Cloud
Storage. `keyId` must be the professional's current key or one retired less than 24 hours ago and not reported compromised
(`KEY_MISMATCH` otherwise; refetch `getFormContext`, D51). Re-sending the same `itemId` with
the same ciphertext is a success (retry); a different ciphertext is `CONFLICT`. The booking must exist and not be
purged. The server stores ciphertext and metadata (`ownerUid`, `bookingId`, `kind`, `sizeBytes`, `createdAt`, `expiresAt` = +30 days) and
**never** looks inside. Limits: 5/hour per booking, 20/hour per IP, and at most **20 items per booking** waiting in the
mailbox (`RATE_LIMITED` with `details.maxItems`; the count drops when the app acknowledges them). SEC-09 (D267): a
WhatsApp request she has not answered takes no `intake` or `checkin` (`BOOKING_NOT_ACTIVE`), and a `checkin` is taken
only while `getFormContext.checkIn.available`; one mailbox alert per 10 minutes reaches her, the items after it only
wake the app (a `datarequest` always rings). `form`, `formPhoto` and
`formFile` and `consentSignature` never travel through a booking link (`KIND_MISMATCH`): the booking page never asks for a
signature (D235).

**The address of a home visit** (`address`, D236): the client's address, sealed in her browser, sent through the
booking's own link right after she booked a home visit, and again when she moves the visit and changes it. Accepted only
for a booking with `atClientHome` (`KIND_MISMATCH` otherwise) that is `confirmed` or `pendingApproval`
(`BOOKING_NOT_ACTIVE` otherwise). The server stores it like any envelope and never learns the address: the booking keeps
only the fact `atClientHome`, and no e-mail, calendar entry or push names a place. It only wakes the app (section 7).

**The client's photo** (`avatar`, D177): sent from the booking confirmation (Bk-8, or Bk-10 for a request) after she
booked. Accepted only through a booking link whose booking is `confirmed` or `pendingApproval` (`BOOKING_NOT_ACTIVE`
otherwise) and at most **2 per booking**, ever: the booking keeps a count (`avatarItems`) that does not drop when the
app acknowledges them (`RATE_LIMITED` with `details.maxItems: 2`; a retry of the same envelope is not counted again).
The cap keeps it under 200 KB, so it always stays in Firestore. It only wakes the app (section 7): no alert.

**Through a form link** (`link: "form"`, FORMS-B, D132): `token` is a form link's (5.20, 6.8). The envelope kind must be
`form` for one of her own forms and `intake` for the health form (`KIND_MISMATCH` otherwise); an expired link is
`LINK_EXPIRED`, a cancelled one `LINK_CANCELLED`. **One answer per link**: the first envelope sets the link's `answeredAt`;
the same envelope again (same `itemId`, same ciphertext) is a success, also after the app acknowledged it; any other is
`ALREADY_ANSWERED`. The item carries `formLinkId` and **no** `bookingId`; no booking or contact is written (the server
does not know the client). Limits: 5/hour per link, 20/hour per IP.

### 5.16 `getPortal`  (token)  -> Cl-2
```ts
req: { token: Token }                  // portal token
res: {
  slug: Slug;
  professional: { displayName: string; businessName?: string; whatsappE164?: E164 };
  clientName: string;
  upcoming: { serviceName: string; startsAt: Instant; endsAt: Instant; timeZoneID: string }[];
  next?: { serviceName: string; recommendedDate?: LocalDate };
  past: { serviceName: string; date: LocalDate; summary?: string }[];
  aftercare: { title: string; lines: string[]; date?: LocalDate }[];
  products: { name: string; note?: string }[];
  rebook?: { serviceId: Uuid; optionIds?: Uuid[]; addOnIds: Uuid[] };
  expiresAt: Instant;                  // slides forward on use: 180 days of inactivity
}
```
Errors: `NOT_FOUND`, `TOKEN_EXPIRED` (a revoked or idle portal; once the cleanup job has removed a revoked one it is `NOT_FOUND`, so treat both as "this link no longer works"). Only what the professional published is returned.

### 5.17 (removed: `getIcs`)
SEC-13 (D266): the calendar file is built in the browser from `getBooking` (`web/src/lib/ics.ts`). The old
`GET getIcs?token=` carried the manage token in a query string (docs/06 section 5) and nothing called it, so the
function and its `/api/getIcs` rewrite are gone.

### 5.18 `forgetDevice`  (public)
"Forget this device" on the management page: the browser sends its trusted-device token (5.8) and the server deletes it.
```ts
req: { token: Token }
res: { ok: true }        // the same whether or not the token existed
```
Limits: 20/hour per IP.

### 5.19 `checkBookingGate`  (public, JOURNEY-08)
Before the e-mail code, a browser holding a trusted-device token for this page (5.8) asks whether online booking is
paused for the client that token was issued to: the no-show limit with "Pause online booking", or booking she stopped
for that client by hand. Only that client is answered (the token's phone hash), never a typed number, so the call
cannot test phones. D82: and only when the token's address is one proven for that client (`contacts.emailHashes`);
otherwise `{ paused: false }`. A page paused for everyone is already on `getPublicPage` and is not repeated here.
```ts
req: { slug: Slug, device: { token: Token, email?: Email } }   // SEC-21: the page sends the token alone; an e-mail, when sent, must be the token's
res: { paused: boolean, cause?: "noShows" }   // cause only when the no-show limit is the reason (as 5.8 paused)
                                              // an unknown, expired or other-page token answers { paused: false }
```
Limits: 60/hour per IP. createBooking still decides; the web shows Bk-1's paused-for-you notice and keeps "Booking for
someone else?" open (the token's client may be booking for another person).

---

### 5.20 `getFormLinkContext`  (token, FORMS-B)  -> `<web>/f/<token>`
```ts
req: { token: Token }   // a form link's token (6.8), never a booking's
res: {
  linkId: Uuid;                       // goes inside the sealed payload (forms-link-contract.md section 5)
  slug: Slug;                         // her current address: the page loads her page (photo, languages) like the portal
  professional: { displayName: string; businessName?: string; whatsappE164?: E164; locales: LocaleId[] };
  inboxKey: InboxKey;
  expiresAt: Instant;                 // the link takes answers until then (made + 30 days)
  answered: boolean;                  // an answer already arrived (one per link)
  answeredAt?: Instant;               // P9 (W8b, D254): when it arrived, a time only
  content: { kind: "custom"; form: PublicFormWire }                                  // the version published into the link
         | { kind: "health"; formVersion: number; template: object; update?: true }; // her CURRENT health form; update: asks what changed (W9)
}
```
`PublicFormWire` is the app's `PublicForm` JSON: `{ formID: Uuid; version: number; title: string /* ≤ 80 */;
details: string /* ≤ 400, may be empty */; questions: { id: Uuid; text: string /* ≤ 240 */; kind: "text" | "single" |
"multiple" | "number" | "yesNo"; isRequired: boolean; options: { id: Uuid; text: string /* ≤ 120 */ }[] }[] }`, at most 50
questions and 20 options each, UUIDs in either case (kept as sent). Text and number questions have no options; yes/no
carries exactly the fixed ids `F0F00000-0000-4000-8000-000000000001` (yes) and `…0002` (no) with empty text (the page
says Yes/No in the reader's language); a choice has two or more worded options. Strict at every level: no values,
indicators, ranges or results ever reach the page. Errors: `NOT_FOUND` (unknown or purged link; her page or health
form taken down), `LINK_CANCELLED`, `LINK_EXPIRED`. Rate limited like `getFormContext`.

### 5.21 `getConsentPage`  (token, D227, D229)
```ts
req: { token: Token; page: number /* 0 to 9 */ }   // a consent link's token and the page's place in its document
res: { contentType: "image/jpeg"; data: string /* base64 */ }
```
One page of the document of a consent link (`content.consent.document.pages[page]` of 5.20), as her app drew it: a JPEG
of at most 600 KiB and 1600 px. Only the pages the link published, by their place: a token opens nothing but its own
consent. Errors: `NOT_FOUND` (unknown or purged link, a link that is not a consent with a document, a page it does not
have, or a stored page whose bytes are not its hash), `LINK_CANCELLED`, `LINK_EXPIRED`. Rate limited like
`getFormLinkContext`.

### 5.22 `getPreviewPage`  (token, D280)  -> `<web>/v/<token>` (BB11)
```ts
req: { token: Token }                 // a preview token from createPagePreview (6.2)
res: 5.1 res & { preview: true; expiresAt: Instant }
```
Her draft page, exactly as 5.1 would return it once published: `profile` (without the health form), `intakeAvailable`,
`features`, `serverTime`. Nothing about a client or a booking. The web renders it with the booking page's own screens,
marked "Preview", with no way to book. Errors: `NOT_FOUND` (unknown token, replaced by a newer preview, past
`expiresAt`, or her account gone: one answer for all). Limits: 60/min per token, 120/min per IP (as the other token
calls).

### 5.23 `getPreviewSlots`  (token, D280)  -> BB12
```ts
req: 5.2 req without slug, holdKey, rescheduleToken, plus { token: Token }
res: 5.2 res
```
The times her draft would offer, computed by the same code as 5.2 (D56 included) from her draft hours and rules, her
draft `busy`, and her **real** link bookings and unexpired holds (times only). A draft that takes no bookings
answers `paused: true`. Nothing can be held or booked with a preview token: `holdSlot` and `createBooking` take a
slug, never this token. Errors: `NOT_FOUND` (as 5.22, and an unknown service), `INVALID_ARGUMENT` (range, options,
add-ons as 5.2). Limits: 60/min per token, 60/min per IP.

## 6. Owner functions (the iOS app)  (owner: Auth + App Check)

All owner calls use the signed-in professional's uid. The app reads her own documents directly from Firestore
(section 8); everything that writes goes through these functions.

### 6.1 Account and the free registrations (D42)

> **D59 (2026-10-12): `reserveRegistration`, `reserveRegistrations` and `syncPlan` are unused by the app since D59
> and can be removed after v1** (they stay deployed meanwhile). The app counts the free registrations on the iPhone
> (vault ledger and Keychain) and verifies the plan with StoreKit 2; it no longer reads `appAccountToken` from
> `ensureAccount` (the call itself stays: publishing uses it). Since D61 `createBooking` and `respondBookingRequest`
> no longer read `registrations.count` or `plan` to decide anything: the iPhone decides the free registrations and
> keeps `accounts/{uid}.holdNewClients` in step through `setHoldNewClients` (6.3).

```ts
ensureAccount:  req { countryCode: string; locale: LocaleId }
                res { uid: string; appAccountToken: Uuid /* pass to StoreKit as appAccountToken */; dataRegion: "eu";
                      registrations: { count: number; freeLimit: number /* 10 */ };
                      plan: { state: "none" | "active" | "grace" | "expired" | "revoked"; expiresAt?: Instant };
                      slug?: Slug }
```
Idempotent. Creates `accounts/{uid}` on first call. Call after sign-in and on launch.

```ts
reserveRegistration:  req { clientId: Uuid; phone?: E164 }
                      res { decision: "allowed" | "needsSubscription"; count: number; freeLimit: number /* 10 */; alreadyCounted: boolean }
reserveRegistrations: req { clients: { clientId: Uuid; phone?: E164 }[] /* <= 200, processed in order */ }
                      res { results: { clientId: Uuid; decision: "allowed" | "needsSubscription"; alreadyCounted: boolean }[];
                            count: number; freeLimit: number /* 10 */ }
```
The **server is the authority** for the count; the client only reads it. Rules, in one transaction:
1. `accounts/{uid}/registrations/{clientId}` exists -> `allowed`, `alreadyCounted: true`, nothing changes.
2. `phone` matches a phone already registered for this professional (a booking from the link registered it, or an earlier
   `reserveRegistration`) -> `allowed`, `alreadyCounted: true`, the client id is linked to it. **The same phone never counts twice.**
3. Otherwise a new client: with an active plan or `count < 10` -> count + 1, a ledger document with the client id and the date
   (no personal data), `allowed`. With no plan and `count >= 10` -> `needsSubscription`, **nothing is counted or stored**.
4. **Deleting a client never gives a slot back** (`deleteClientServerData` does not touch the counter or the ledger).
The count keeps rising with a plan. `reserveRegistrations` stops counting at the limit and answers `needsSubscription` for the rest.

```ts
syncPlan:  req { signedTransaction: string /* StoreKit 2 JWS (Transaction.jsonRepresentation / signedTransaction) */ }
           res { plan: { state: "none" | "active" | "grace" | "expired" | "revoked"; expiresAt?: Instant } }
```
Re-verifies the purchase on the server (JWS chain, bundle id, product ids `com.bellohub.pro.monthly|yearly`,
`appAccountToken` = this account's). Unlocking anything in the app waits for this answer or for the mirrored
`accounts/{uid}.plan` (kept up to date by App Store Server Notifications). `NOT_CONFIGURED` until a human installs the
Apple root certificates and App Store settings (H14).

### 6.2 Slug, profile, availability

```ts
isSlugAvailable: req { slug: string }    res { available: boolean; reason?: "taken" | "reserved" | "invalid" }
claimSlug:       req { slug: Slug }      res { slug: Slug }          // errors: SLUG_TAKEN, INVALID_ARGUMENT. Replaces her previous slug (the old public page is removed; the old slug stays hers for 365 days and getPublicPage on it answers with the new page, whose profile.slug the web shows instead, D62-10; taking an old slug back makes it her page again).
                                                                   // SV-04: every other public call on the old slug (getSlots, holdSlot, getHold, createBooking, sendEmailCode, findBookings, joinWaitlist) is answered for the new one (lib/movedSlug.ts), and a booking made under the old slug keeps working from its link (getBooking, the form context, the .ics, her owner calls, the e-mails read the page it leads to)
publishProfile:  req { profile: PublicProfileInput }   res { slug: Slug; updatedAt: Instant }
```
`PublicProfileInput` is `PublicProfile` without `slug`, `schemaVersion`, `updatedAt`, plus an optional
```ts
intake?: { formVersion: number; template: object /* <= 200 KB, opaque; D235: no consent */ }
```
plus an optional
```ts
location?: PublicLocation & { visibility: "confirmed" | "public" }   // "confirmed" (the app's default) or also on the page
```
The address always goes to the function-only `businessLocations/{uid}` (no client rule); with `public` a copy without
`visibility` also goes into `publicProfiles/{slug}.location`. A publish without `location` removes both. **Who sees it**
(`lib/location.ts`, one rule): with `public` everybody; with `confirmed` only a booking whose status is `confirmed`
(`getBooking.location`, the confirmation, approval and change e-mails), so a request still waiting for her
never reveals what may be her home. Account deletion removes it. A home visit (D116) never shows it.

She must have claimed a slug. The server validates and size-limits everything (whole document <= 700 KB), strips
control characters, checks that `inboxKey.keyId` matches `pub`, registers a **changed** key in the account keyring
(previous keys stay so pending envelopes still open) and writes an audit event without values. The page is replaced as a whole.

```ts
publishAvailability: req {
  timeZoneID: string;
  weekly: { weekday: 1...7 /* 1 = Sunday, as in iOS Calendar */; startMinutes: number; endMinutes: number /* up to 1440 */ }[];   // <= 56
  breaks: { weekday?: 1...7; startMinutes: number; endMinutes: number }[];                                                        // <= 28
  daysOff: { startDate: LocalDate; endDate: LocalDate }[];                                                                        // inclusive, <= 100
  bufferMinutes: number; minNoticeHours: number; maxDaysAhead: number;
  slotStepMinutes?: 0 | 10 | 15 | 20 | 30 | 60;   // D56: default 15; 0 = match the service (its footprint plus the buffer)
  compactDay?: boolean;                           // D56: "Keep my day compact", default true
  busy: { startsAt: Instant; endsAt: Instant; kind: "appointment" | "block";
          prepMinutes?: number; cleanupMinutes?: number; processingStartMinutes?: number; processingMinutes?: number /* appointments only, D56 */ }[];   // her own agenda minus link bookings; "appointment" gets the buffer, "block" does not; no names, no reasons; <= 600; the past is dropped
  noShow: { isOn: boolean; limit: 1...5; action: "tell" | "approveNewBookings" | "pauseOnline"; lateCancelCounts: boolean; countingMonths: 3 | 6 | 12 };
  reminderHourLocal?: number;          // 0...23, default 18: the hour of the client's reminder the day before
}
res { updatedAt: Instant }
```
**Do not** include appointments that came from the link (they have a `bookingID`): the server already holds them.

```ts
createPagePreview: req { profile: PublicProfileInput; availability?: publishAvailability req }
                   res { token: Token; url: string /* <web>/v/<token> */; expiresAt: Instant /* now + 30 min */ }
```
D280 (BB11, BB12), "See the whole page": her draft page and hours, **as they would be published** (send
`booking.acceptingBookings` as it will be once she goes online, or the preview shows the paused page), checked like
`publishProfile` and `publishAvailability` (same errors) and kept in her one function-only `pagePreviews/{uid}`
for 30 minutes. Nothing is published: no page, slug, keyring, health-form or address document changes. The health
form's template is not kept (only that she has one). A new call replaces her previous preview, whose token then
answers `NOT_FOUND`. She must have claimed a slug (`NOT_FOUND` otherwise, as `publishProfile`). Open `url` in a
web view inside the app; the token is the only key, so do not log or share it. Limits: 60 an hour per professional.

```ts
updateInboxKey: req { inboxKey: InboxKey; compromised?: boolean }
                res { keyring: { keyId: string; createdAt: Instant; retiredAt?: Instant; acceptsUntil?: Instant; compromisedAt?: Instant }[] }
```
Rotation (D51): the new key becomes current in the account keyring and in the public profile. The key it replaces is
retired and **still accepts new envelopes for 24 hours** (`acceptsUntil` = `retiredAt` + 24 h) so a form that was already
open can finish; afterwards `submitSealed` answers `KEY_MISMATCH` for it. With `compromised: true` the replaced key stops
at once (`acceptsUntil` = `retiredAt`, `compromisedAt` set) and can never be made current again (`INVALID_ARGUMENT`,
also through `publishProfile`). A retired key stays listed until 30 days after its `acceptsUntil` (no envelope can
reference it any more), then the cleanup job drops it; keep the matching private key at least that long. Publishing the
same key again changes nothing; an older, uncompromised key can be made current again (recovery).

### 6.3 Bookings, requests, waitlist

```ts
respondBookingRequest: req { bookingId: string; decision: "approve" | "decline" }
                       res { status: "confirmed" | "declined" | "needsSubscription" }
```
`pendingApproval` -> `confirmed` or `declined`. Approving a **new** phone registers the client in the server ledger. Since
D59/D61 the server **never refuses an approval for the plan**: the app checks the free registrations on the iPhone and
shows the paywall before it sends the approval. `needsSubscription` stays in the schema for older apps and is never
answered. The client gets an email when she gave one. Approving an **unverified** request (`verification:
"whatsapp"`, 5.8) adds a new manage token and the email carries her personal link (no email went out when it was made);
the app shows such a request with a "Not verified" badge and its `reference` so she checks the WhatsApp message first.

```ts
respondRescheduleRequest: req { requestId: string; decision: "accept" | "decline" }
                          res { status: "accepted" | "declined" | "slotTaken" }
cancelBookingByOwner:     req { bookingId: string; reason?: string /* <= 200 */; by?: "professional" | "client" }
                          res { status: "cancelled" }
moveBookingByOwner:       req { bookingId: string; startsAt: Instant }                    res { startsAt: Instant; endsAt: Instant }
markClientConfirmed:      req { bookingId: string }                                       res { clientConfirmedAt: Instant }
closeBookingByOwner:      req { bookingId: string; outcome: "completed" | "noShow" | "reopened" }
                          res { status: "completed" | "noShow" | "confirmed" }
restoreBookingByOwner:    req { bookingId: string }                                       res { status: "confirmed" }
updateBookingByOwner:     req { bookingId: string; serviceName: string /* <= 400 */; serviceId?: UUID; serviceMinutes: number;
                                serviceOptions?: { id: UUID; name: string; minutes: number; price?: number }[];   // D183
                                addOns?: { id: UUID; name: string; minutes: number }[]; guestCount?: number;
                                timing?: { prepMinutes: number; cleanupMinutes: number; processingStartMinutes: number; processingMinutes: number };
                                endsAt: Instant }                                         res { endsAt: Instant }
```
`cancelBookingByOwner` `by` (JOURNEY-02): "professional" (the default) is her own cancel, `cancelledByPro`, never late,
with the `bookingCancelled` e-mail only while the visit is still ahead (a past visit she closes as cancelled sends none).
"client" records that the client asked her: `cancelledByClient`, `isLateCancellation` by the booking's policy, the
`lc_<bookingId>` late mark when its no-show policy counts late cancels (as `cancelBooking`), `recordedByOwner: true`,
no `lastClientAction` (no push back to her) and no e-mail. `restoreBookingByOwner` also undoes such a recorded cancel,
removing its late mark and sending no e-mail.

`restoreBookingByOwner` (WORK-06): she undoes her own cancellation (`cancelledByPro`) within 60 minutes of it
(`OWNER_RESTORE_MINUTES`; the app offers the undo for 15) and before the visit ends; the cancel fields go and the booking
is `confirmed` again when its time is still free by the occupancy check (`CONFLICT` otherwise). The client, who had the
cancellation e-mail, gets `bookingRestored` with a fresh personal link. A booking already `confirmed` answers the same
success with no e-mail (a replay from the queue); anything else is `BOOKING_NOT_ACTIVE`. `updateBookingByOwner`
(WORK-07, Edit visit): she changes the service of a visit the server knows (any `ACTIVE_BOOKING_STATUSES` booking that
has not ended). The start stays (a time change is `moveBookingByOwner`); `serviceMinutes × (1 + guestCount) + add-on
minutes` must equal `endsAt - startsAt` as in `registerManualBooking`; the new shape is checked against her calendar
(`CONFLICT`), snapshotted with a new `purgeAt`, and the client gets `bookingUpdated` with a fresh personal link.
A cancellation by the professional never counts against the client. `moveBookingByOwner` does not check her own
rules (she may book outside her hours); the client is emailed if she gave an email. `markClientConfirmed` (D62-8, "She
confirmed"): the client said yes to her and she marks it in the app; the booking gets `clientConfirmedAt` (and
`confirmedBy: "professional"`) as if the client had confirmed on her page, so Bk-9 shows "You will be there". Only a
`confirmed` booking of hers that has not ended (`BOOKING_NOT_ACTIVE` otherwise); idempotent (the first instant stays);
`lastClientAction` is untouched, so no push goes back to her.

`closeBookingByOwner` (JOURNEY-04): her close of a link visit reaches the server, so the client's page says what she
decided instead of reading "completed" from the clock. `completed` (Mark completed, a close in Visits to close) and
`noShow` (she marked the client did not come) set the booking's `status` to that value; `reopened` (her undo, right after
it) puts a `completed` or `noShow` booking back to `confirmed`. **Stored: `status` and `updatedAt`, nothing else**: no
reason, note, record, product, photo or anything from her client's file (docs/06); the call carries only the booking id
and the outcome. Rules: only her own booking (`NOT_FOUND` otherwise, also after `purgeAt`); `completed` and `noShow`
take a `confirmed`, `completed` or `noShow` booking at any time (she knows whether the visit happened; she may correct
one into the other), and `reopened` a `completed`, `noShow` or already `confirmed` one; a `pendingApproval`,
cancelled or declined booking is `BOOKING_NOT_ACTIVE`. A `reopened` visit that has not ended yet is checked against her
calendar as `restoreBookingByOwner` does (`CONFLICT` when its time was taken meanwhile). Idempotent: the same outcome
again answers the same `status` (a replay from the app's queue). A `noShow` here is the visit's state only: the
client's count stays with `markNoShow` (per phone; its `mark` with `bookingId` also sets `noShow`, for older apps) and
`reopened` never removes a mark (`markNoShow` `unmark` does). No e-mail, no push to her (`lastClientAction` is
untouched); limit `ownerCalls`; logs the uid, the booking id and the outcome; no audit document. `getBooking` then sends
`completed` as it is (5.11): Bk-9 says "Completed" and offers the check-in only after this close. A visit closed before
its end stops holding its time on her page, as a no-show does. Builds deployed before SV-01 answered `TRY_AGAIN` (the
contract was committed first, wave 5 CL-02), so a close queued then waits and goes through once SV-01 is live.

```ts
offerWaitlistSlot:   req { waitlistId: string; serviceId: Uuid; optionIds?: Uuid[]; addOnIds?: Uuid[]; guests?: 0 | 1 | 2; startsAt: Instant; holdMinutes?: number /* 15...1440, default 180 */ }
                     res { status: "offered"; holdKey: string; holdId: string; expiresAt: Instant }   // link: <web>/<slug>/time?offer=<holdKey>
                       | { status: "slotTaken" }                                                       // the time is not free by her own rules
removeWaitlistEntry: req { waitlistId: string }   res { ok: true }
```
The waitlist entry becomes `offered`; the slot is held for that long for whoever opens the link; booking through it
marks the entry `booked`.

```ts
suggestBookingTime: req { bookingId: string; startsAt: Instant; holdMinutes?: number /* 15...1440, default 180 */ }
                    res { status: "suggested"; holdKey: string; holdId: string; expiresAt: Instant }   // link: <web>/<slug>/time?offer=<holdKey>
                      | { status: "slotTaken" }
```
"Suggest another time" on a request (2.10): the `pendingApproval` booking becomes `declined` and the proposed time is held
like a waitlist offer, with the request's service, add-ons and guests (`BOOKING_NOT_ACTIVE` when it is no longer pending).
The app sends the link on WhatsApp; no email is sent. Booking through the link follows her usual rules and keeps the
`bookingLink` origin (only an offer tied to a waitlist entry makes a `waitlist` booking).

```ts
mintManageLink: req { bookingId: string }
                res { url: string /* <web>/m/<token> */; expiresAt: Instant /* the token's end: visit end + 7 days */ }
```
"Message <client>" (3.6): the client's **own link to change or cancel**, for the WhatsApp message the professional sends
herself (the app cannot build it: the server keeps only token hashes). Only her own booking (`NOT_FOUND` otherwise):
a `pendingApproval` request until the visit ends, and a `confirmed` (or `completed`) visit until the link lapses at
`purgeAt` (visit end + 7 days), so the check-in, aftercare or "come back" message she sends after the visit opens the
client's own page (WEB-03; the app adds `/checkin` for the check-in). Cancelled, declined and missed visits, and anything
past `purgeAt`, are `BOOKING_NOT_ACTIVE` (the app then uses her booking page). It reuses the manage-token machinery: the new token's SHA-256 joins `manageTokenHashes` (at most five
valid, the oldest dropped), nothing else is stored but `ownerLinkMintedAt`. **Idempotent for 30 minutes without keeping
the token:** the token is `base64url(HMAC-SHA256(pepper, "ownerManageLink\0<bookingId>|<mintedAtMs>")[0..16])`, so a
second call inside the window derives the same link from `ownerLinkMintedAt` (a fresh one when five newer links pushed it
out). Limit: 60/hour per professional. Logs the uid, the booking id and whether the link was reused (`status`); never the token or
the URL; no audit document.

```ts
registerManualBooking: req { appointmentId: UUID; serviceName: string /* <= 400 */; serviceId?: UUID; serviceMinutes?: number;
                             serviceOptions?: { id: UUID; name: string; minutes: number; price?: number }[];   // D183
                             addOns?: { id: UUID; name: string; minutes: number }[]; guestCount?: number;
                             timing?: { prepMinutes: number; cleanupMinutes: number; processingStartMinutes: number; processingMinutes: number };
                             startsAt: Instant; endsAt: Instant; timeZoneID: TimeZoneId;
                             client: { name: string; phone: string; email?: Email; locale?: LocaleId } }
                       res { bookingId: string; url: string; expiresAt: Instant }
```
Registers an appointment created by the professional in the iPhone app, creating or updating an active `BookingDoc`
(SEC-17: another professional's id is `NOT_FOUND`; a booking that is no longer pending or confirmed is
`BOOKING_NOT_ACTIVE`; timing is stored as on a new booking) with origin `manual`, contact hashes and a client manage token. Returns the client's exclusive manage link (`/m/<token>`).
The optional offer fields support older app versions. When present, `serviceMinutes × (1 + guestCount) + add-on minutes`
must equal the booked interval; the service, add-ons, guests and timing are snapshotted, so later catalog edits do not
change this visit's occupancy.


```ts
markNoShow: req { phone: E164; action: "mark" | "forgive" | "unmark" | "reset"; markId?: Uuid; markedAt?: Instant; bookingId?: string }
            res { counted: number }
setOnlineBookingStopped: req { phone: E164; stopped: boolean }   res { ok: true }
```
`mark` (needs `markId`, idempotent, and `markedAt`) / `forgive` (needs `markId`) / `reset` start her count from zero.
`bookingId` also sets that booking's status to `noShow`. `unmark` (WORK-06, needs `markId`): she undid the mark right
after making it; the mark goes and, with `bookingId`, a `noShow` booking is `confirmed` again, so the client's page and
the count agree. Marks are per professional; the server counts them within
`noShow.countingMonths`. `setOnlineBookingStopped` is the "Stop online booking" switch of the client record.

```ts
setHoldNewClients: req { hold: boolean }   res { ok: true }
```
D61: her iPhone says whether new clients who book online wait for her. `hold` is on while her free registrations are
used (D42) and she has no plan (proven on the iPhone, D59), off otherwise; the app sends it when the count or the plan
changes and at every start of the session, through its offline queue. While it is on, `createBooking` makes a booking
from a **new phone** (not yet registered for her) `pendingApproval` with `pendingReason: "freeRegistrationsUsed"`, even
when her page confirms by itself; known clients are never held, and the client's page only sees "she will confirm
this one" (5.8: the reason never leaves the server). Idempotent; creates `accounts/{uid}` when it does not exist yet.
**Owner-written on purpose**: a modified app could leave it off, exactly as it could skip the in-app gate (D59 threat
model), so it is not a server-owned field like `plan`.

### 6.4 Portal

```ts
publishPortal: req { token: Token /* made by the app: 16 random bytes, base64url */; clientRef: Uuid /* opaque, e.g. the client id */;
                     revoke?: boolean;
                     content?: PortalContent }          // required unless `revoke`
               res { ok: true; expiresAt: Instant }

type PortalContent = {                                   // <= 64 KB; the shape getPortal returns, plus the identity used by `rebook`
  clientName: string;
  upcoming?: { serviceName: string; startsAt: Instant; endsAt: Instant; timeZoneID: string }[];
  next?: { serviceName: string; recommendedDate?: LocalDate };
  past: { serviceName: string; date: LocalDate; summary?: string }[];
  aftercare: { title: string; lines: string[]; date?: LocalDate }[];
  products: { name: string; note?: string }[];
  rebook?: { serviceId: Uuid; optionIds?: Uuid[]; addOnIds: Uuid[]; client: { name: string; phone: E164; email?: string; locale: LocaleId } };
};
```
The server stores only the token's hash. `revoke: true` makes it unusable at once. Not published = not visible.
Republishing with the same token updates the content and keeps the 180-day expiry sliding.

### 6.5 Mailbox (sealed envelopes)

```ts
getMailboxItem:         req { itemId: Uuid }   res { itemId: Uuid; kind; bookingId?: string; formLinkId?: Uuid; createdAt: Instant; envelope: Envelope }
acknowledgeMailboxItem: req { itemId: Uuid }   res { ok: true }      // deletes the item and its Storage object; unknown id is also ok (idempotent)
```
List with a Firestore query on `inbox/{uid}/items` (metadata and small envelopes are readable by the owner); use
`getMailboxItem` for items whose `storagePath` is set. `Envelope` is the object of `submitSealed`. An item that came
through a form link (FORMS-B) carries `formLinkId` instead of `bookingId`; `kind` is `form` for one of her own forms.

### 6.6 Devices and push

```ts
registerDevice:   req { fcmToken: string; platform: "ios"; locale?: LocaleId; deviceId?: Uuid; model?: string /* "iPhone16,1" */ }
                  res { ok: true }
unregisterDevice: req { fcmToken: string }                                        res { ok: true }
removeDevice:     req { deviceId: Uuid }                                          res { ok: true }
setNotificationPrefs: req { newBookings: boolean; cancellations: boolean; clientCheckIns?: boolean /* absent: on */;
                            quietHours?: { fromMinutes: number; untilMinutes: number } /* 0...1439, from local midnight */;
                            timeZoneID: TimeZoneId }
                      res { ok: true }
```
Her devices (D345, SEC-16; **deploys only with the W6 app**, see 6.9). One document per app install,
`devices/{uid}/tokens/{deviceId}`, written only by these functions (section 8). `registerDevice` takes the install's own
`deviceId` (a UUID the app keeps on that device; without one the id is a hash of the token, as before W6) and its Apple
model identifier (`^[A-Za-z]{2,20}\d{1,3},\d{1,3}$`, or `arm64`/`x86_64` in the Simulator; never a name), keeps
`firstSeenAt`, and refreshes `lastSeenAt`: the app calls it at launch and at most once a day on foreground, so "last
used" in her list stays true. The same token or `deviceId` held in any other document, of this account or another, is
deleted (a token moved between accounts, a token that rotated). At most **10 devices** per account: an 11th replaces the
one seen longest ago. A removed device answers `DEVICE_REMOVED`. `unregisterDevice` (sign-out) deletes every document of
hers that holds the token. `removeDevice` (K16-K19, D342) deletes the device (no more pushes) and keeps its id for 365
days under `devices/{uid}/removed`, so that install's next `registerDevice` (or key request) answers `DEVICE_REMOVED`: the
app signs out, erases its copy of the records and makes a new `deviceId` at the next sign-in. The vault key is not
changed. **Limit:** Firebase Auth has no session per device, so the sign-out is done by that app; a lost or stolen
iPhone is locked or erased through Find My, which K17 links to. An audit kind (`deviceRemoved`) without values.

`setNotificationPrefs` (SET-02): her "New bookings" and "Cancellations" switches and her quiet hours, stored as
`accounts/{uid}.notificationPrefs` (replaced as a whole; absent means every alert and no quiet hours). The pushes of
section 7 follow them: "New bookings" off skips `booking`/`new`, "Cancellations" off skips `booking`/`cancelled`; a
request, a move, a confirmation, a reschedule request and the waitlist always come; "Client check-ins" off turns the
alert of a new check-in into a plain wake-up (D67); a data request rings whatever that switch says (D71). Inside her quiet hours (in
`timeZoneID`, a window with `fromMinutes` after `untilMinutes` crosses midnight) an alert is sent **passive** (no sound,
`interruption-level: passive`). Never skipped or quieted: anything about a visit **today** (a booking, request, move or
cancellation whose visit starts today, before or after a move) and a client running late.
Owner-written on purpose: it only decides what reaches her own phone. Limit: the owner-call rate.

### 6.7 Deletion (D30)

```ts
deleteClientServerData: req { phone?: E164; bookingIds?: string[]; portalClientRef?: Uuid }   res { deleted: { bookings: number; mailboxItems: number; requests: number; waitlist: number; portals: number; contacts: number } }
deleteAccount:          req { confirm: true; appleAuthorizationCode?: string }   res { ok: true; appleRevocation: "revoked" | "failed" | "skipped"; cancelledBookings: number }
previewAccountDeletion: req {}   res { upcomingBookings: number; devices: number }
```
`previewAccountDeletion` (ENTRY-04): for the delete offer step, how many **confirmed** visits still to come deleting
would cancel, and `devices` (L3), how many of her devices are signed in, one per push token (counts only). `deleteAccount` first cancels each of them (`cancelledByPro`, so a second run never
e-mails twice) and sends its client the `bookingCancelledClosed` e-mail when there is an address (no link: the page and
the links go with the account; "contact {professional} the way you usually do"), then runs the cascade;
`cancelledBookings` says how many. Requests still waiting for her are released by the cascade without an e-mail.
`deleteClientServerData` (60 calls an hour per professional, SEC-08): removes that client's bookings, sealed items tied to those bookings, reschedule requests, waitlist
entries, portal, a note of a paused try (`bookingAttempts`, 8) and the stored contact row for the phone (her no-show
marks, last form date, "stopped" flag). Before that, the client is e-mailed about each visit that disappears with the
data while it is still ahead (J4 step 6): a confirmed visit gets `bookingCancelled`, a request still waiting for her
`bookingDeclined`, both with her booking page (the personal link stops working); an unverified WhatsApp request, a
visit that has started and a client with no e-mail get nothing. Best effort: a failed e-mail never blocks the deletion.
**It does not touch the registration counter or ledger** (deleting never returns a free slot).
`deleteAccount`: marks `deletion.requestedAt`, removes everything under her uid (bookings, holds, sealed items and Storage
objects, portals, requests, waitlist, contacts, form links, devices, availability, public page, slug, registrations, account) and the
Auth user. Safe to call again; a job finishes any account that was interrupted. The promise to users is 30 days; backups age out within a short window.
**Sign in with Apple (D44):** the app requests a fresh authorization code (`ASAuthorizationAppleIDRequest`) right before
calling and passes it as `appleAuthorizationCode`; the server exchanges it and revokes her Apple grant
(`appleRevocation: "revoked"`). `"failed"` means Apple refused or was unreachable, `"skipped"` means no code was sent or the
Apple key is not configured in this environment (`APPLE_SIGNIN_KEY_ID` + secret `APPLE_SIGNIN_PRIVATE_KEY`, H17). **The
data is deleted in every case**; the app may tell her to revoke in Settings when the answer is not `"revoked"`.

### 6.8 Form links (FORMS-B, D132)

```ts
createFormLink: req { linkId: Uuid; form?: PublicFormWire /* 5.20; absent = her health form */;
                      update?: true /* health only, W9 D253 option 3: the client gave one before */ }
                res { url: string /* <web>/f/<token> */; expiresAt: Instant /* made + 30 days */ }
cancelFormLink: req { linkId: Uuid }   res { ok: true }
getFormLinkOpens: req { linkIds: Uuid[] /* 1 to 100 */ }   res { links: { linkId: Uuid; openedAt: Instant }[] }
putConsentPages: req { pages: { sha256: Hex64; data?: string /* base64 JPEG */ }[] /* 1 to 10, at most 4 with data */ }
                 res { missing: Hex64[] /* the pages asked about (no data) that are not stored */ }
```
D227, D229: a consent (`consent`, forms-link-contract.md 7.2 and 7.6) may be her own document: `document.pages` lists
each page's SHA-256 and size, `asksInitials` asks for initials on every page, `imageUse` carries her own words for a
separate image-use tick, and `textHash` is the hash of all that is signed (`consentContentHash`). The pages go up first
through `putConsentPages`: each JPEG (≤ 600 KiB, checked against its hash) is stored once under
`consentPages/{uid}/{sha256}.jpg`; a page sent without data is a question, answered in `missing`. `createFormLink`
refuses a document whose pages are not all stored (`NOT_FOUND`). Pro like her consents (`PRO_REQUIRED`); 60 calls an
hour; logs counts only. Her pages are deleted with her account.
One individual link per client and form version (`docs/plans/forms-link-contract.md`). The app makes the `linkId` and
keeps, in its vault, which client and version it is for: **the server never learns the client**. `formLinks/{linkId}`
(function-only) holds her uid, the SHA-256 of the token, `kind` (`custom` | `health`), the published `form` (custom
only), `formVersion`, `createdAt`, `expiresAt` (+30 days), `purgeAt` (+7 more) and, once answered, `answeredAt` with
the item id and ciphertext hash of that answer. The token is derived from the pepper and the `linkId` (like
`mintManageLink`'s), so asking again for the same id returns the same `url` and `expiresAt` ("share again"); another
form, the other kind or another professional under that id is `CONFLICT`. An existing link is answered before any other
check, so a link she made keeps working when her plan ends (D121). A new one needs her published page
(`NOT_PUBLISHED`); the health form needs her published health form (`NOT_FOUND`) and is always free; one of her own
forms needs an active plan (`PRO_REQUIRED`) **while the server verifies plans**: since D59 the plan is proven on her
iPhone and the App Store verifier is unconfigured, so until H14 switches it on the app's `FormsAccess` gate decides.
`cancelFormLink` ends her link (the page then says she cancelled it; an answer already in her mailbox stays); an
absent or already cancelled link, or one that is not hers, is also `ok`. Limits: `createFormLink` 120/hour per professional,
`cancelFormLink` the owner-call rate. Logs ids only; the token and the URL never leave the response.
P6 (D230): the page's first `getFormLinkContext` on a link nobody answered records `openedAt` (a time only; a failed
write never stops the page). `getFormLinkOpens` tells her app which of the links it asks about the client opened, and
when: only her own opened links come back (another professional's, a cancelled, purged or unopened one is simply
missing, so ids are never probed); the owner-call rate; logs counts only. The app accepts links with no `openedAt`
(links made before P6). An expired link's `LINK_EXPIRED` carries `details.slug`, her public address (W8a: the page
names her and offers "Ask on WhatsApp"), like an expired booking link's `TOKEN_EXPIRED`. W8c: `cancelFormLink` keeps
only the link's owner, token hash and times (`cancelledAt`; the form, consent, visit, items and opening go), so the page
hears `LINK_CANCELLED` with the same `details.slug` until the link's purge time; a cancelled id is `CONFLICT` for
`createFormLink`.

---

### 6.9 Her vault key on a new device (multi-device step 6, D340-D348)

**Deploys only with the W6 app, never alone** (master plan rule). Nothing calls these functions before W6. What ships
alone would break today's app: Replace form key (`updateInboxKey`) answers `RECENT_SIGN_IN_REQUIRED` until the app
signs in again first (SEC-07, below); and once `scripts/sync-server-contract.sh` copies `contracts/push-keys.json`,
the iOS `PushAlertStringsTests` fails until the catalog has `push.device.keyRequest` (the key ships in the app first,
section 7). The rules change of 6.6 looks harmless to today's app (it registers through `registerDevice`; no direct
token write was found in the iOS code), and still ships only with W6. Not served yet: who approved a device and how it
got the key (K16 "Approved today by…", K17 "How it got the key"); a key request is gone within about 20 minutes, so W6
either keeps that on the device or adds a field here.

```ts
createKeyRequest:  req { deviceId: Uuid; commitment: Bytes32; model: string }
                   res { requestId: Uuid; expiresAt: Instant }
getKeyRequests:    req { deviceId: Uuid /* the device that will answer */ }
                   res { requests: { requestId; deviceId; model; signedInWith: "apple.com" | "phone" | "other";
                                     commitment; joinedBy?: Uuid; publicKey?; nonce? /* once revealed */;
                                     createdAt; expiresAt }[] }
joinKeyRequest:    req { requestId: Uuid; deviceId: Uuid /* her device */; nonce: Bytes32 }      res { ok: true }
revealKeyRequest:  req { requestId: Uuid; deviceId: Uuid /* the device that asked */; publicKey: X25519; nonce: Bytes32 }
                   res { ok: true }
getKeyRequest:     req { requestId: Uuid; deviceId: Uuid /* the device that asked */ }
                   res { status: "pending" | "approved" | "refused" | "expired"; expiresAt: Instant;
                         approverNonce?: Bytes32 /* pending, once joined */; envelope?: KeyEnvelope }
answerKeyRequest:  req { requestId: Uuid; deviceId: Uuid; answer: "approve" | "refuse"; envelope?: KeyEnvelope /* with approve only */ }
                   res { status: "approved" | "refused" }
setSeedFingerprint: req { fingerprint: string /* 64 lower-case hex */; replace?: boolean }   res { fingerprint: string }

KeyEnvelope = { v: 1; suite: "hpke-x25519-hkdf-sha256-chacha20poly1305"; enc: string /* 43 */; ct: string /* 22...256 */ }
Bytes32 = 43 base64url characters, 32 bytes; X25519 = a raw X25519 public key as Bytes32
```

How it works (docs/plans/multi-device-keys-canvas-2026-12.md, "Como funciona por dentro"):

- **The number, with a commitment (D348).** Numeric comparison as in Bluetooth pairing, so that neither a session thief
  nor our own server, even compromised, can make the two screens show the same 6 digits:
  1. **K4, the new device (N)** makes a temporary X25519 key pair `pkN` and a 32-byte random value `rN` (a secure
     generator), and sends only `commitment = SHA-256("BelloHub key request commitment v1" ‖ pkN ‖ rN)` with
     `createKeyRequest` (ASCII tag, raw 32-byte values; every part has a fixed length). The server picks `requestId`.
  2. **K7, her other device (O)** opens the request (push or foreground), reads `commitment` from `getKeyRequests`,
     keeps it, and calls `joinKeyRequest` with its own fresh 32-byte `rO`. The first device to join is the only one
     that can approve; another device gets `ALREADY_ANSWERED` (it shows `inbox.answeredElsewhere`, and can still
     refuse). The same device and value again is a retry. O never takes `rO` or the commitment back from the server.
  3. **N** polls `getKeyRequest`; once it carries `approverNonce`, N calls `revealKeyRequest` with `pkN` and `rN` and
     shows the number. Before the join: `CONFLICT` (keep waiting); values that do not match the commitment:
     `KEY_MISMATCH` (the server checks as a courtesy); revealed once (the same values again are a retry).
  4. **O** polls `getKeyRequests` until the request carries `publicKey` and `nonce`, recomputes the commitment and
     compares it with **the one it kept at step 2** (not one read again: a server could swap both). A mismatch is
     treated as "It's not me". Then it shows the number.
  5. **Both show** `number = u32be(SHA-256("BelloHub key request number v1" ‖ requestId ‖ commitment ‖ pkN ‖ rN ‖ rO)[0..4]) mod 1 000 000`,
     zero-padded to 6 digits (`requestId` as its 36 lower-case ASCII characters). N uses the `approverNonce` it
     received; O uses its own `rO`. Test vector: `pkN` = 32 × 0x01, `rN` = 32 × 0x02, `rO` = 32 × 0x03,
     `requestId` = `00000000-0000-4000-8000-000000000001` give `commitment` = `o9_AbWilHosGNoEP1C1ecOl-bfLiYgQdlV8LILJNNns`
     and `878415` (`test/unit/keyRequests.test.ts`; reference code in `test/support/keyRequestNumber.ts`).

  Why it holds: N's key and value are fixed (committed) before O picks `rO`, and `rO` is fixed before N reveals. A
  server that puts its own key in front of O must commit to it before it sees `rO`, and the value it hands N instead
  is chosen before it knows `pkN` and `rN`: the two numbers agree only by chance, once in a million, one blind try
  each time she compares and approves (a compromised server is not bound by the limits below; her comparing is the
  bound). She sees two different numbers and taps "It's not me", which removes the asking device.
  W6: her device joins only when she opens the request sheet (a list fetched on foreground never joins, or an iPad she
  happened to open would lock out her iPhone), and keeps `rO` and the commitment it saw across a relaunch (Keychain,
  until the request ends), or the request stays stuck until "Ask again" on the new device.
  `test/integration/mdServer.test.ts` replays each substitution.
- The request lives **10 minutes** (D343), checked at every read, join, reveal and answer; the cleanup job deletes it after.
  A device has one open request (a new one replaces it), an account at most 3 open (`RATE_LIMITED` above that).
  Rate limits: 5 an hour and 10 a day per account, 10 an hour per IP. A removed device gets `DEVICE_REMOVED`.
  `signedInWith` comes from the caller's ID token (`firebase.sign_in_provider`), never from the request; `model` is
  an Apple model identifier only (6.6), so no words of a session holder reach her approval sheet.
- **K6**: her other devices get one push, kind `keyRequest`, id `requestId`, `push.device.keyRequest` (section 7). It
  always rings, whatever her switches and quiet hours say (D346), and never goes to the asking device.
- **K7-K10, her device** (registered in 6.6 and not removed; else `FORBIDDEN` / `DEVICE_REMOVED`) lists the open
  requests with `getKeyRequests` (never its own), joins, shows the number once the key is revealed and checked, and
  after Face ID calls `answerKeyRequest`: `approve` (only the device that joined, `FORBIDDEN` from another; only
  after the reveal, `CONFLICT` before) with her vault seed sealed to the revealed `publicKey` (HPKE base mode, docs/06 section 3.1, `info` = ASCII
  `"BelloHub key request seed v1"` ‖ `requestId` (36 ASCII) ‖ the 32 raw bytes of the commitment she kept, no `aad`, so an
  envelope opens only for the request it was sealed for; `ct` at most 256 characters, room
  for a 32-byte seed and its tag, so **no record can travel this way**), or `refuse` ("It's not me"), which removes the
  asking device at once (`removeDevice`, 6.6). Answered once: `ALREADY_ANSWERED` after; `TOKEN_EXPIRED` after the 10
  minutes; `FORBIDDEN` from the asking device itself; `NOT_FOUND` for another account's request.
- **K5, K20, K21, the new device** polls `getKeyRequest` (every 2 seconds, so the number shows on both screens at about
  the same moment; two devices polling stay well inside the owner-call rate of 120 a minute) until
  `approved` (with the envelope; an approved request stays 10 more minutes so the device can collect it), `refused`
  (it was removed: sign out, erase) or `expired`. A device she removes (`removeDevice`, or "It's not me") takes its
  requests with it: they read `refused`, an envelope it has not collected yet is deleted, approve answers
  `ALREADY_ANSWERED` and reveal `DEVICE_REMOVED` (security review 2026-12-11). Only the device that asked can read it (`NOT_FOUND` otherwise). The
  server relays an envelope it cannot open. The device keeps the seed only if it opens her existing records and its
  fingerprint is the account's.
- **Seed fingerprint** (plan option A): `accounts/{uid}.seedFingerprint`, a SHA-256 the app computes from the seed,
  never the key. The first device sets it; the same value again is `ok`; another value is `SEED_MISMATCH` (wait for
  the key; do not seal or publish meanwhile). `replace: true` is K23, "Start with a new key", and needs a sign-in of
  the last 5 minutes (`RECENT_SIGN_IN_REQUIRED`, D347). Written in a transaction, with an audit kind on a replacement.
- **SEC-07 (D347)**: `updateInboxKey`, and a `publishProfile` that would make another inbox key current, need an ID
  token whose `auth_time` is at most 5 minutes old; the first key of an account and republishing the current key do
  not. The app answers `RECENT_SIGN_IN_REQUIRED` with a fresh Sign in with Apple and calls again.

Audit kinds without values: `keyRequestApproved`, `keyRequestRefused`, `seedFingerprintChanged`, `deviceRemoved`.

## 7. Push messages (FCM -> APNs), D31 and `docs/06` section 8

Notification payloads contain **only a kind, ids, an event word and a localization key**; the app resolves the text,
so no name, service or time is ever on a lock screen or in the payload (it travels through Google and Apple). The
server never sends arguments (`loc-args`), a title or a body.

| `data.kind` | `data.event` | `data.id` | alert (`loc-key`) | notes |
|---|---|---|---|---|
| `booking` | `new` | booking id | `push.booking.new` **and** `content-available: 1` | a new confirmed booking from the page |
| `booking` | `request` | booking id | `push.booking.request` | a new booking waiting for her approval (`pendingApproval`, also the unverified WhatsApp requests of D58) |
| `booking` | `moved` | booking id | `push.booking.moved` **and** `content-available: 1` | the client moved the booking |
| `booking` | `cancelled` | booking id | `push.booking.cancelled` **and** `content-available: 1` | the client cancelled the booking |
| `bookingLate` | none | booking id | `push.booking.late` | a client reported running late (urgent: ignores quiet hours) |
| `bookingConfirmed` | none | booking id | `push.booking.clientConfirmed` | a client confirmed she is coming |
| `rescheduleRequest` | none | request id | `push.reschedule.request` | |
| `waitlist` | none | waitlist id or empty | `push.waitlist.new` | a new entry, or a freed slot matches waiting people |
| `bookingAttempt` | none | `bookingAttempts` id | `push.booking.attempt` | JOURNEY-07 (SV-03): a client she paused (no-show limit with "Pause online booking", or "Stop online booking") tried to book with a proof; the first try, then at most once per 24 hours per client (`BOOKING_ATTEMPT_PUSH_HOURS`) |
| `keyRequest` | none | key request id | `push.device.keyRequest` | D346 (K6): a new device wants to open her records. Never to the asking device; always rings, whatever her switches and quiet hours say. The event only: no model, no number (6.9) |
| `mailbox` | none | item id | `push.mailbox.new` ("Something new from a client", D67) **and** `content-available: 1` | also an answer through a form link (FORMS-B: kind `form`, or `intake` from a health-form link), which rings like a health form; wakes the app to sync the mailbox; `data.alerted: "1"` says this item already rang, so the app raises no local alert of its own for it. With her "Client check-ins" off, a check-in is a plain background wake-up (no alert, no `alerted`). A client's photo (`avatar`, D177) and the address of a home visit (`address`, D236) are always a plain background wake-up too: no alert, whatever her choices. The item's kind never reaches the payload |

`data.event` is optional and only on `booking`: apps read `kind` and `id` to route a tap and ignore the event (an app
that predates it still opens the booking). A booking made, moved or cancelled also wakes the app (JOURNEY-03): it syncs
and plans its "about to start" alerts and Apple Calendar again while in the background, and drops the pending alert of
a moved or cancelled booking (found by the booking id the alert carries) even while it stays locked. Every `loc-key` must exist in the app's string catalog in all fourteen
localizations, or iOS shows the raw key: the list is published as `contracts/push-keys.json` (`npm run gen:push-keys`,
a unit test fails when it drifts from `PUSH_ALERT_KEYS`), copied into the iOS test bundle by
`scripts/sync-server-contract.sh`, and an iOS test checks the catalog against it. A new key ships in the app first,
then on the server.

Her notification choices (`setNotificationPrefs`, 6.6) apply first: a push she switched off is not sent, one inside her
quiet hours carries no sound and `interruption-level: passive`; `bookingLate` carries `interruption-level:
time-sensitive`. A visit she added by hand (`registerManualBooking`, origin `manual`) is never pushed back to her.

Invalid tokens are removed from `devices/{uid}/tokens` automatically. A push goes out 500 devices per FCM call at most
(`sendEach`'s cap, SEC-16).

## 8. What the app may read from Firestore directly (rules in `firebase/firestore.rules`)

Authenticated owner, own data only; **no client write anywhere except `accounts.locale`** (her devices are written by
`registerDevice` since SEC-16, D345).

| Path | Read | Contents (selected fields) |
|---|---|---|
| `accounts/{uid}` | owner | `phone?` (phone sign-in only; absent for Sign in with Apple, D44), `slug`, `countryCode`, `locale`, `dataRegion`, `registrations {count, freeLimit}`, `plan {state, expiresAt, source}`, `holdNewClients?`, `holdNewClientsAt?` (D61, set by her iPhone through `setHoldNewClients`), `notificationPrefs? {newBookings, cancellations, quietHours?, timeZoneID, updatedAt}` (SET-02, `setNotificationPrefs`), `inboxKeyring[] {keyId, pub, createdAt, retiredAt?, compromisedAt?}`, `inboxKeyringPruneAt?`, `seedFingerprint?`, `seedFingerprintAt?` (D346, `setSeedFingerprint`), `deletion {requestedAt}` |
| `accounts/{uid}/registrations/{clientId}` | owner | `registeredAt` (the ledger, ids and dates only) |
| `publicProfiles/{slug}` | anyone | the published profile (section 4) |
| `bookings/{id}` | owner (query `ownerUid == uid`) | `status`, `serviceId`, `serviceName`, `durationMinutes`, `addOns`, `guestCount`, `startsAt`, `endsAt`, `timeZoneID`, `client {name, phone, email?, locale}`, `note?`, `pendingReason? ("newClient" \| "freeRegistrationsUsed" \| "noShowLimit")`, `origin`, `policy`, `rulesText?`, `noShowPolicy? {isOn, limit, lateCancelCounts}` (D47 snapshot), `clientConfirmedAt?`, `lateByMinutes?`, `rescheduleCount`, `isLateCancellation?`, `cancelReason?`, `intakeSubmittedAt?`, `verification? ("whatsapp": the client's contact is NOT verified, 5.8)`, `reference?`, `pendingExpiresAt?`, `expiredAt?` (an unverified request released unanswered), `noShowLimitReached?: true` (JOURNEY-07, SV-03: the client had reached her no-show limit when the booking was made, her policy on, any action; written once, absent otherwise), `phoneUnproven?: true` (D82: no SMS code and no address proven for that phone; ask her before filing it under a client with that number), `atClientHome?: true` (D116: a home visit; no client address is ever stored), `createdAt`, `updatedAt`, `purgeAt` |
| `inbox/{uid}/items/{itemId}` | owner | `kind` (`intake` \| `checkin` \| `datarequest` \| `form` \| `avatar` \| `formPhoto` \| `formFile` \| `consentSignature` \| `address`), `bookingId` (absent through a form link), `formLinkId?` (FORMS-B), `createdAt`, `expiresAt`, `sizeBytes`, `keyId`, `envelope?` (inline when <= 200 KB) or `storagePath` |
| `rescheduleRequests/{id}` | owner (query `ownerUid == uid`) | `bookingId`, `clientName`, `serviceName`, `currentStart`, `currentEnd`, `requestedStart`, `requestedEnd`, `note?`, `status`, `createdAt` |
| `waitlist/{id}` | owner (query `ownerUid == uid`) | `name`, `phone`, `serviceId?`, `serviceName?`, `dayFrom`, `dayTo`, `status` (`waiting` \| `offered` \| `booked`), `createdAt`, `offeredAt?` |
| `bookingAttempts/{id}` | owner (query `ownerUid == uid`) | JOURNEY-07 (SV-03): a client she paused tried to book. One per client (id = SHA-256 of `attempt:<uid>:<phoneHash>`): `client {name, phone}` (as typed on the page), `cause` (`noShows` \| `stopped`), `serviceName`, `startsAt` (the time wanted), `attempts`, `firstAt`, `lastAt`, `notifiedAt?`, `expiresAt`; also `phoneHash` (server key). Written only for a try with a proof (code, trusted device, personal link), never for "Confirm on WhatsApp" or a page paused for everyone. Removed by `markNoShow` `reset`, `setOnlineBookingStopped` `stopped: false`, `deleteClientServerData`, `deleteAccount` and 30 days after the last try |
| `devices/{uid}/tokens/{deviceId}` | owner (read only) | her device list (K16): `deviceId`, `model?` (Apple model identifier), `firstSeenAt`, `lastSeenAt`, `fcmToken`, `platform`, `locale?` |

Timestamps in documents are Firestore `Timestamp` (UTC). Nothing else is readable: `availability`, `holds`, `portal`,
`contacts`, `rate`, `audit`, `slugs`, `calendarLocks`, `emailCodes`, `emailProofs`, `trustedDevices`, `idempotency`, `intakeForms`, `businessLocations`, `formLinks`, `pagePreviews` and every counter are function-only.

## 9. Retention (what the legal texts promise, D30)

| Data | Leaves the server |
|---|---|
| Booking | 7 days after the visit ends (`purgeAt`); the manage link stops working then |
| Sealed envelope | when the app acknowledges it, and in any case 30 days after it arrived |
| Hold | 5 minutes (offers: their own length) |
| Email code, email proof | 30 min, 30 min |
| Unverified request (`verification: "whatsapp"`) not answered | released (`declined`) 4 hours after it was made (SEC-06), or at the visit's start; then as any booking |
| Trusted-device token (hash) | 90 days, or "Forget this device", or with her data |
| Waitlist entry | 7 days after its last day |
| Reschedule request | with its booking |
| A paused client's try (`bookingAttempts`) | 30 days after the last try, or when she starts the count again, opens booking to the client again, or deletes the client |
| Portal | revoked, or 180 days without use |
| Form link (`formLinks`, FORMS-B) | when she cancels it, with her account, and in any case 7 days after it expired (made + 37 days) |
| Page preview (`pagePreviews`, D280: her draft page, a token hash) | 30 minutes after it was made, when she makes a new one, or with her account |
| Key request (`keyRequests`, D346) | 10 minutes after it was made (an approved one 10 minutes after the answer), by the cleanup job and a TTL policy |
| Removed device note (`devices/{uid}/removed`, D345) | 365 days, or with her account |
| Rate counters | when their window ends |
| Audit events (no personal data) | 400 days |
| Account and everything under it | `deleteAccount`, within 30 days at the latest |
| Logs | contain ids, kinds, sizes, durations and counts only; no names, phones, emails, tokens, codes or envelopes |

## 10. Functions that are not callable by apps

`onBookingWritten`, `onInboxItemCreated` (Firestore triggers: generic push to the owner's devices, contact bookkeeping),
`cleanupJob` (every 10 minutes: unanswered unverified requests, holds, envelopes, bookings, codes, trusted devices,
portals, waitlist, audit, form links past `purgeAt`, page previews past `expiresAt`, key requests, removed-device notes, unfinished deletions, dead retired inbox keys),
`sendReminders` (every 5 minutes: the client's reminder the day before at `reminderHourLocal` in her time zone, through WhatsApp when `WHATSAPP_AUTOMATION` is on, otherwise (v1, D62-4) the `bookingReminder` e-mail with her personal link to a confirmed visit that has an address; one per visit, claimed in a transaction before it is sent and released if the send fails; a move clears `reminderSentAt`, a cancellation stops it, a visit booked after the reminder hour gets none), `appStoreNotifications` (HTTPS POST from Apple,
App Store Server Notifications V2: verifies the signed payload and updates `accounts.plan`; **unused since D59, can be
removed after v1**: no notification URL is configured and the app verifies the plan on the iPhone).

## 11. Function index (kept in step with the code by a test)

Public / token: `getPublicPage` `getSlots` `holdSlot` `getHold` `sendEmailCode` `verifyEmailCode` `createBooking`
`findBookings` `joinWaitlist` `getBooking` `confirmPresence` `reportLate` `cancelBooking` `rescheduleBooking`
`requestReschedule` `rebook` `getFormContext` `getFormLinkContext` `getConsentPage` `submitSealed` `getPortal` `forgetDevice` `checkBookingGate`
`getPreviewPage` `getPreviewSlots`

Owner: `ensureAccount` `reserveRegistration` `reserveRegistrations` `syncPlan` `isSlugAvailable` `claimSlug`
`publishProfile` `publishAvailability` `createPagePreview` `updateInboxKey` `respondBookingRequest` `respondRescheduleRequest`
`cancelBookingByOwner` `moveBookingByOwner` `restoreBookingByOwner` `updateBookingByOwner` `closeBookingByOwner` `markClientConfirmed` `suggestBookingTime` `mintManageLink` `createFormLink` `cancelFormLink` `getFormLinkOpens` `putConsentPages` `offerWaitlistSlot` `removeWaitlistEntry` `markNoShow`
`registerManualBooking` `setOnlineBookingStopped` `setHoldNewClients` `publishPortal` `getMailboxItem` `acknowledgeMailboxItem` `registerDevice` `unregisterDevice` `removeDevice`
`createKeyRequest` `getKeyRequests` `getKeyRequest` `joinKeyRequest` `revealKeyRequest` `answerKeyRequest` `setSeedFingerprint`
`setNotificationPrefs` `deleteClientServerData` `previewAccountDeletion` `deleteAccount`

Triggers, jobs, webhooks: `onBookingWritten` `onInboxItemCreated` `cleanupJob` `sendReminders` `appStoreNotifications`
