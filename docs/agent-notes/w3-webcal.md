# w3-webcal: Bk-4 month no longer looks closed while it loads; the free times are asked for early

Branch `flow/w3-webcal` (worktree `.claude/worktrees/w3-webcal`), from `flow-completeness` (merged in again before the
final run). Never pushed, never deployed.

## Owner report (real iPhone, 2026-11-25)
Opening a booking link, Bk-4's month showed every day grey; after a tap the free days were bright and past days dim.
Cause: while `getSlots` loaded, `isAvailable` was `byDay.has(key)` on an empty map, so every day rendered
`aria-disabled` (opacity .5, label "…, unavailable"), exactly like a month with no free time. A cold `getSlots` took
2.6 s on bello-hub dev (warm 0.2 s); the tap only happened to coincide with the answer.

## What changed
1. **Loading state of its own** (`web/src/components/Calendar.tsx`, new prop `loading`): days from today on are
   `data-state="pending"` (class `pending`): full-strength numbers at regular weight (between a free day, bold, and a
   closed one, dim), no `aria-disabled`, plain date label, not choosable; past days stay closed and dim; the grid has
   `aria-busy="true"`; a `role="status"` line under the grid (always in the DOM, empty when idle) says
   "Looking for free times…". The fill behind pending days breathes (`pending-fill`, `--sunken`) only under
   `prefers-reduced-motion: no-preference`; the number keeps its contrast (ink on sunken is a measured pair). The
   keyboard stop goes to today while loading. When the answer arrives the free days light up; a failure keeps the
   existing error + Try again. Every day now carries `data-state` (`free` / `pending` / `closed`).
2. **Prefetch** (new `web/src/app/booking/slotsPrefetch.ts`): the service step starts `getSlots` for the month Bk-4
   will open on as soon as a service is chosen (and again when add-ons or guests change), and Bk-1 does it on open when
   the page has one service. A small in-memory cache (never storage), keyed exactly like Bk-4's request key without its
   retry counter (`service|add-ons|guests|year-month`), also checks the full query (day range, hold key) so a prefetch
   from before midnight or another hold is never used; 60 s TTL, one use per answer, 4 entries. Bk-4 takes it on its
   first request (`attempt === 0`); a retry or a time taken meanwhile always asks again. A failed prefetch is silent
   and Bk-4 asks as before. Hold logic untouched. No minInstances.
   - One owner for the month/range math: `initialView`, `slotsRange`, `slotsQuery`, `slotsKey` moved out of
     TimeStep into the module; TimeStep uses them.
3. **Reschedule (Cl-9) and rebook (Cl-3)**: not changed. They do not share the problem: they render a day strip only
   from the answer and a skeleton while loading, so no day ever shows as unavailable while loading.

## Files
- new `web/src/app/booking/slotsPrefetch.ts`
- `web/src/components/Calendar.tsx`, `web/src/routes/booking/TimeStep.tsx`, `ServiceStep.tsx`, `BookingHome.tsx`
- `web/src/styles/components.css` (`.cal-day.pending`, `.cal-status`, `pending-fill`)
- `web/src/i18n/*.json` (one key; es-419 and en-GB derived)
- tests: `web/test/unit/slotsPrefetch.test.ts` (cache, key, range, choice), `web/test/unit/calendar-loading.test.tsx`
  (jsdom: pending vs closed vs free, aria-busy, status text, no selection while loading, keyboard stop),
  `web/test/e2e/calendar-loading.spec.ts` (Chromium + WebKit: loading line and no unavailable day while getSlots is
  held by route interception, free days after; one request when the prefetch is used; add-on refetch; failed prefetch
  silent; Bk-4 failure keeps Try again)

## Strings (for the bellohub-copywriter; English master first)
Key `cal.loading` (status line under the month while the free days load):
| loc | text |
|---|---|
| en (master) | Looking for free times… |
| en-GB | derived (same) |
| pt-BR | Procurando horários livres… |
| pt-PT | A procurar horários livres… |
| es-MX | Buscando horarios libres… |
| es-419 | derived from es-MX |
| es | Buscando horas libres… |
| it | Ricerca degli orari liberi… |
| fr | Recherche des créneaux libres… |
| de | Freie Zeiten werden gesucht … |
| tr | Boş saatler aranıyor… |
| id | Mencari jam kosong… |
| hi | खाली समय खोजे जा रहे हैं… |
| ar | جارٍ البحث عن الأوقات المتاحة… (impersonal, neutral) |
Terms follow each catalog's existing "free times" word (bk4.noTimesMonth / bk4.taken.none) and loading-line pattern
(common.loading, bk6.sending).

## Measurement (Firebase emulators, e2e-local build, Chromium, Pixel 7 profile)
Time from Bk-4's grid appearing to its first free day (MutationObserver in the page). "Cold" = first getSlots call of
a fresh emulator start (the Functions emulator starts the worker then; ~1 s locally, 2.6 s measured on dev). "without"
= the prefetch is aborted by route interception, so Bk-4's own request is the cold one (the behaviour before this
change). "withN" = she stays N ms on the service step before Continue.
- cold, without prefetch: 947, 1427, 758, 1619 ms (median ~1.2 s)
- cold, with prefetch, Continue tapped at once (0 ms on the step): 1123, 1944 ms (no gain: the request has barely
  started; the loading state is what she sees)
- cold, with prefetch, 1.5 s on the step: 8, 19 ms
- cold, with prefetch, 3 s on the step: 15, 16 ms
- warm, without: 41–104 ms; warm, with: 6–42 ms (one 209 ms outlier)
A real client reads the services and add-ons for a few seconds, so on a cold dev instance (2.6 s) the month should
usually be ready at once; when she is faster, the new loading state covers the rest.

## Findings / open
- The measurement used a temporary spec and runner (not committed).
- WebKit flake seen twice in about 230 WebKit runs of booking.spec + interaction.spec on this branch (0 in 116 on the
  base): Bk-6 "verify" timed out with a guard error "CSP violation: style-src-elem inline :5". It happens on the verify
  step, which this change does not touch. Later reruns passed 174 times in a row. Worth watching, but not attributed
  to this change.
- DESIGN.md / PROGRESS.md not edited (coordinator merges notes). Design addition for DESIGN.md: Bk-4 calendar loading
  state (pending day look, status line, pulse only with motion allowed).
