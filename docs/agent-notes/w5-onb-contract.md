# W5 onboarding + home visits: shared contract (2026-11-28)

Owner approved (2026-11-28) the canvas "Bello Hub: boas-vindas e cadastro", page "Refinada"
(https://claude.ai/artifact/Bx7297aE73oAoYDZuTQx4i; local sources of every board:
/private/tmp/claude-502/-Users-iagoxavierdelima-Desktop-Projects-BelloHub/8bdf3d08-9357-4ab9-938a-fa6730d0eaee/scratchpad/canvas/project/V2-*.dc.html), with two changes: the Welcome headline is option C, and **no "Import clients" on the Ready
step** (owner: she would import more than 10 clients before knowing the app and hit the free limit, D42).

Three branches build it in parallel. This file is the contract between them; change it only through the lead.

| Branch | Owner of | Decision row |
|---|---|---|
| flow/w5-welcome (WELCOME-1) | Welcome screen, the capsule Sign in with Apple button everywhere | D114 |
| flow/w5-onb (ONB-1) | App: onboarding flow, shared components, WorkplaceMode model, settings screens, publish payload, import nudges | D115 (+ D117 if needed) |
| flow/w5-home (HOME-1) | Server contract and rules, booking web app, app side of a booked home visit (inbox → appointment, badge) | D116 |

## Data (app, owner ONB-1)
- `enum WorkplaceMode: String` — `studio`, `clientHomes`, `both` (wire values are the raw values).
- `BookingSetup.workplaceMode: WorkplaceMode?` — nil = never chosen; reads as `studio` everywhere (old setups).
- `BookingSetup.serviceArea: String?` — the area she covers for home visits, plain text, at most 80 characters, public.
- The public city is `BookingSetup.location?.city`; the street stays private (LocationVisibility rules unchanged).

## Server (owner HOME-1)
- `publishProfile` request gains optional `visitMode: "studio" | "clientHomes" | "both"`, `serviceArea: string ≤ 80`,
  `city: string ≤ 80` (strict zod, trimmed, empty → absent). Public profile exposes the three to the web app.
  Absent visitMode = studio. The app (ONB-1) sends them from BookingSetup.
- `createBooking` gains optional `atClientHome: boolean`: forced true when the profile's visitMode is clientHomes, the
  client's choice when both, rejected (invalid-argument) when studio. **No client address is sent or stored** (lite version).
- The owner's booking payload (inbox) carries `atClientHome`; HOME-1 maps it to the app's appointment.
- Never in push text or logs beyond the generic event (memory: generic push text).

## Web (owner HOME-1)
- Hero line: studio → city; clientHomes → "Home visits · <area>"; both → "<city> · also home visits".
- both: a two-option "Where" choice in the booking flow ("At the studio" / "At your home").
- Home visit confirmation (page, e-mail, manage page): "<Name> will message you for your address." (WhatsApp set) — the
  copywriter words it; .ics LOCATION is empty for a home visit.

## Agenda default (owner ONB-1)
- One pure rule owns "time between clients": clientHomes or both suggests 30 min (travel), otherwise the profession's
  suggestion; it must not clear the "Suggested hours" flag.

## Words
Every string through bellohub-copywriter (English master) and bellohub-translator (14 localizations). pt-BR drafts are
the canvas words. "Link" for the booking link, "endereço" only for a street address.

## Rules for all three
Worktree only; commit each unit; never push or deploy (bello-hub is production, D106: deploys need the owner's yes).
scripts/build.sh zero warnings, scripts/check-ui-patterns.sh, scripts/check-strings.sh --final, targeted tests with
scripts/test.sh only, scripts/test.sh fast at the end. Verified table in docs/agent-notes/<branch>.md with screenshots
(dark, pt-BR + en + de; iPhone SE size where layout fit matters) that you looked at yourself.
