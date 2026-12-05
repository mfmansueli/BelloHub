# Services by category, options and packages (plan, 2026-12-05)

**Status:** planned. The owner asked on 2026-12-05 to build this **after PR #25 is finished**: "quando você terminar a PR pode começar as melhorias e refinamentos mediante isso que conversamos; deixe o plano pronto e montado e revise para ver se não deixou passar nada no site e no app."

**Canvas (the base for every screen):** https://claude.ai/artifact/CdkmyXcCFXv9Qa9TZZ8fy9, source `design/prototype/servicos-2026-12/`. Compare each built screen with it, picture by picture ([[last-canvas-is-base]]).

## 1. The problem in one paragraph

An esthetician can offer dozens of services. Today the app and the booking page show them in one long list. In the app the category is only a grey word under the name; on the booking page it is not shown at all. There are no options either, so she creates "Waxing underarm", "Waxing upper lip" and so on as separate services, and the list grows past 30 rows. A client on a phone scrolls, gets lost and leaves.

## 2. What the owner decided (2026-12-05)

Record these as D-rows when the work starts (next free numbers after D179).

1. **Categories are blocks**, the same in the app and on the booking page.
   - **Up to 2 categories:** the list is always open, with every service in view. With 2 categories, each block has its title. With 1 category there is no title, as today.
   - **More than 2 categories:** they start closed. The booking page home shows only the categories, each with its number of services and lowest price. The choice screen shows 3 services per category and a "See more" row that opens the rest in place. Tapping a category on the home opens the choice screen at that category, fully open.
2. **Options inside a service.** One service can have options: a body area, a hair length, a massage length, a nail material, a lash technique.
   - **Each option** has a name, its own time and its own price.
   - **What the client picks:** she sets whether the client picks **one** option or **one or more**. With one or more, the times and prices add up.
   - **The price on the page:** it shows "from" the lowest option, by itself.
3. **Packages** are a kind of service: one service, a number of sessions and an interval.
   - **Package price:** she chooses how it shows, with the same choices as a service price: price, "from" or "on request". It is information only: no charge and no balance of paid sessions.
   - **Rule 1 of 00-START-HERE.md:** this amends "no price-bearing package". Record the amendment in the D-row and in 01-PRODUCT.md.
   - **Booking:** the client books the first session. Her record then gets the treatment plan (the `SessionPlan` that already exists).
   - **Where packages show:** in a "Packages" category at the end. It appears only once she creates a package.
4. **Onboarding suggestions come with their own category.** Today every suggestion of a profession lands in one category ("Facial" for estheticians). Section 7 gives the map per profession.
5. **The service rows in the app become lean:** name, time and price. Today's chips ("Follow-up in 4 wk", "Photos") move inside the service.

## 3. Data (one owner per rule)

**`Service` (Swift, `Models/Business/Service.swift`):** all new fields are optional, so services saved before this decode unchanged.

| Field | Meaning |
|---|---|
| `options: [ServiceOption]?` | `id`, `name`, `minutes`, `priceAmount?`, `position`. Nil or empty = a plain service, as today. |
| `optionChoice: OptionChoice?` | `.one` or `.oneOrMore`. Nil = `.one`. |
| `kind: ServiceKind?` | `.service` or `.package`. Nil = `.service`. |
| `package: PackageTerms?` | `serviceID`, `sessions` (2 to 50), `intervalWeeks`. Price and price display reuse the service's own fields. |

**Category order.** A category exists only as a word on its services (`ServiceCategoryRules`). Its order becomes a list on the business profile: `categoryOrder: [String]?`. A category missing from the list goes after the listed ones, in first-seen order. One pure owner, `ServiceCategoryBlocks` in `Models/` (shared by app and publishing), answers:
- the ordered blocks;
- open or closed (the 2-category rule);
- the lowest price of a block;
- where packages go.

**Visit snapshot.** `Appointment` gains `serviceOptions: [AppointmentServiceOption]?` (name, minutes, price), like `addOns`. `serviceName` keeps the composed name ("Laser hair removal: Underarm + Upper lip"). That way every screen that shows `serviceName` keeps working with no change: Home, Calendar, Alerts, record, messages, e-mails, ICS and the send queue.

**One rule for the visit's length:** service minutes, or the sum of the chosen options, plus add-ons, times the guests. Today this lives in three places:
- app: `AppointmentBuilder`;
- web: `summary.ts`;
- server: `bookingCreate.ts` and `freeSlots.ts`.

All three change together and stay identical through the shared fixture that already keeps `FreeSlotsCalculator` and `freeSlots.ts` the same (D56).

**"Keep my day compact" (D56 part 3).** Its "shortest offer she publishes" becomes the shortest option of a service that has options.

## 4. App

| Screen | Change |
|---|---|
| Services (6.1) | Blocks by category with the 2-category rule and "See all N". The system search from 8 also matches option names. One "+" menu: New service, New package, New category. |
| Service editor | Category row (existing). An "Options" section: rows of name · time · price, "Add option" and "The client picks: One / One or more". The duration and price rows hide while there are options. Follow-up, photos, aftercare, patch test and contraindications stay below and apply to every option. |
| New option sheet | Name, duration, price. |
| New package | Service, sessions (stepper), every (interval), package price, and "On the page" (Price / From / On request). |
| Categories | Drag to reorder (the order on the page), rename, delete, "New category". |
| New appointment › Service | The same blocks. A service with options asks for them right after it is chosen (check marks). The card shows the composed name and the total time. |
| Edit visit, Change service (treatment) | The same chooser. |
| Treatment plan › Service | Packages are listed too. Choosing one fills in its sessions and interval. |
| Booking sync | A booked package creates the client's `SessionPlan` once (no duplicates on re-sync) and links the first visit to it. |
| Record fields › "Shows in" services (`FieldServicesSheet`) | The list is grouped by category, with "All of Face" as one tap. |
| Add-ons | New: "Shows with": every service (default, as today), or chosen categories or services. |
| Onboarding › Your services | The suggestions are grouped by category under each profession, and land in those categories. |
| Calendar open times, Reschedule, Suggest a time (`OpenTimes`, `FreeWindows`, `RescheduleViewModel`, `SuggestTimeSheet`) | Use the visit's length with its options (one rule, section 3). |
| Booking page › Slot preview (`SlotPreviewBuilder`) | Previews with the shortest option, like the server's "shortest offer". |

## 5. Booking site (web/)

| Page | Change |
|---|---|
| Home (`BookingHome.tsx`) | More than 2 categories: one row per category (name, count, lowest price). Otherwise the open list, with titles when there are 2. |
| Choose a service (`ServiceStep.tsx`) | Blocks by category with the 2-category rule. "See more N of Face" opens in place. Arriving from a category opens it fully and scrolls to it. The search from 8 also matches option names. |
| Options | When a service is chosen, its options open under it: checkboxes for one or more, radios for one. The bottom bar shows the composed name, total time and price. Continue needs an option. |
| Packages | The "Packages" block at the end: sessions, rhythm, the price as she chose, and "You book the 1st session now". |
| Add-ons | Only the ones that show with the chosen service. |
| Time, review, confirmed, manage, reschedule, cancel, find, check-in, portal, rebook | Show the composed name (already `serviceName`). Rebook offers the same options again. |
| `api/types.ts`, `parse.ts`, `store.ts`, `machine.ts`, `submit.ts`, `slotsPrefetch.ts`, `storage.ts` | Carry `optionIds`. A saved draft with an option that no longer exists drops it and asks again. |

Accessibility:
- A category block is a group with its title as name.
- Options are a fieldset of checkboxes or radios.
- "See more" says how many and of which category.
- 44 px targets.
- Right to left in Arabic.
- Contrast measured by the existing tests.

## 6. Server (firebase/functions)

| Place | Change |
|---|---|
| `contracts/profile.ts` | Publish options (max 20 per service), `optionChoice`, `kind`, `package` and `categoryOrder`. Keep `services.max(60)`; options don't count as services. |
| `contracts/public.ts`, `holdSlot`, `bookingCreate` | Accept `optionIds`. Reject unknown ids, more than one id for a "one" service, or none when options exist. Compute the minutes and price snapshot on the server, never from the client. |
| `lib/freeSlots.ts`, `waitlistMatch`, `joinWaitlist`, `offerWaitlistSlot`, `suggestBookingTime` | Use the visit's length with options. |
| `registerManualBooking`, `updateBookingByOwner`, `token/rebook`, `requestReschedule`, `getBooking`, `findBookings` | Carry the options snapshot. |
| E-mails, ICS, reminders | Already use `serviceName`; only the composed name changes. |

Nothing clinical goes to the server: services, options and packages are public information she already publishes.

## 7. Onboarding catalog (Resources/Services, Resources/Professions)

Each suggestion gets a category key. Each profession gets its ready-made categories, with names in all 14 localizations. A category with no service is not created.

| Profession | Categories | New suggestions | Becomes options |
|---|---|---|---|
| Esthetician | Face · Body · Hair removal | Lymphatic drainage, body-shaping massage, body scrub, body radiofrequency, waxing and laser hair removal | Areas (waxing, laser, body radiofrequency); drainage 60 or 90 min |
| Hair | Cut · Color · Treatment · Blow-dry and styling | Escova progressiva (BR), reconstruction (BR) | Cut and blow-dry by length |
| Lash and brow artist (id `lash` kept) | Lashes · Brows | Brow design, brow design with henna, brow lamination, brow tint, lash and brow combo | Extension technique; fill by technique and days; lift with or without tint; brow design with or without henna |
| Nails | Hands and feet · Extensions | none | Extension material; fill material; removal type |
| Makeup | Makeup · Brides and parties · Lessons | none | none |
| Tattoo and PMU | PMU · Tattoo | none | Tattoo session 1, 2 or 4 h |
| Barber | Hair · Beard | none | none |
| Massage | Relaxing · Therapeutic · Drainage | Body-shaping massage | 30, 60 or 90 min |
| Other | Services | none | Session 30, 60 or 90 min |

- **Market lists.** Each country keeps its own list in `service-markets.json`, and `scripts/check-professions.sh` stays green.
- **Brows join lashes (owner, 2026-12-05).** There are no brow suggestions at all today. Most lash artists also do brows, and booking apps group them together. So the lash profession becomes "Lash and brow artist" with two categories, Lashes and Brows (two or fewer, so both lists always show open). A brow-only artist picks the same tile and keeps only the brow suggestions. The id stays `lash`, so the profession already saved on an account keeps working.

### 7a. Four new professions (approved by the owner on 2026-12-05, D181; brows moved into lashes, foot care took the free place)

The owner asked whether 4 more professions could join the onboarding list, built from market research. Today the list has 9 tiles: Esthetician, Hair stylist, Lash artist, Nail artist, Makeup artist, Tattoo / PMU, Barber, Massage / Wellness, Other.

| New profession (en / pt-BR) | Why | Categories | Becomes options |
|---|---|---|---|
| Waxing and hair removal / Depilação | "Depilador(a)" is its own MEI occupation; Fresha lists hair removal (waxing, laser) as its own field. | Waxing · Laser · Packages | Body areas |
| Braids and locs / Tranças | Booksy has its own category for braiders and locticians in the US (English first); "trancista" is common in Brazil. | Braids · Locs · Maintenance | Length and thickness |
| Injectables / Harmonização facial | Booksy and Fresha list aesthetic medicine and med spas; it fits "aesthetic health" and uses what the app does best (records, consents, before and after photos). | Toxin · Fillers · Skin boosters · Review | Areas (forehead, lips, …) |
| Foot care / Podologia | Very common solo work in Brazil (a technical course of its own); the UK has self-employed foot health practitioners. The English name avoids "podiatrist", a doctor's title in the US and UK. | Foot care · Nails | Number of nails; session length |

- **What a profession is in the app (`ProfessionEntry`):** name and plural; ready-made categories; suggested services per country, with options; record fields; tags; health-form items; quick answers for reactions and aftercare. Every entry needs all 14 localizations.
- **The grid becomes 13 tiles**, with "Other" last.
- **Every tile names the person (D180, owner, 2026-12-05).** In languages that give the title a gender, both forms show, feminine first as the owner's example: pt-BR Esteticista, Cabeleireira(o), Designer de cílios e sobrancelhas, Manicure e pedicure, Maquiadora(o), Tatuadora(o) e micropigmentadora(o), Barbeiro(a) (masculine first: most barbers are men, the translator's call), Massoterapeuta, Depiladora(o), Trancista, Harmonizadora(o) facial (the translator may choose a better trade word), Podóloga(o), Outra. English names the person: Esthetician, Hair stylist, Lash and brow artist, Nail artist, Makeup artist, Tattoo and PMU artist, Barber, Massage therapist, Waxing specialist, Braider, Aesthetic injector, Foot care specialist, Other. The owner's reason: seeing the person's name helps her identify with her profession. Every other language: the translator sets the form. Only `name` changes; `plural` (used in "Suggested for …") follows the same rule.
- **Injectables are regulated** (who may inject changes by country). The app only organizes her own records and never advises, as for every profession ([[positioning-organizer-not-clinical]]).
- **Copy.** Every new name goes through `bellohub-copywriter`, then `bellohub-translator` (CLAUDE.md section 5).

## 8. Related areas checked

| Area | Decision | Why |
|---|---|---|
| Add-ons | **Change** (section 4): "Shows with" categories or services. | Today every add-on shows with every service. With dozens of services, "LED light" would show beside a haircut. |
| Products | **Change only their categories, in a later small step.** | Products are what she uses and recommends, not what she offers, so they do not join service categories. But their categories are fixed to skin care (cleanser, serum, moisturizer, sun care, other) and mean nothing to a hairdresser, nail tech or lash artist. Proposal: ready-made product categories per profession, from the same map, plus her own. Ask the owner before building. |
| Record fields "Shows in" | **Change:** grouped chooser. | A field for "every Face service" is one tap. |
| Treatment plans | **Linked** to packages. | A package is a plan the client can book. |
| Follow-up, contraindications, patch test, aftercare, photos | **No change:** set on the service, valid for every option. | Same treatment, different area or length. |
| Health forms, consents | No change. | They belong to the client, not to a service. |
| Messages, send queue, push | No change. | They use `serviceName`. Lock-screen pushes stay generic. |
| Export (CSV and record) | Add the options to the visit lines. | The data export must contain everything. |
| Import | No change. | Import brings clients, not services. |
| Team (hidden) | No change. | |

## 9. Old data

- Services saved before this have no options and no kind, and work as today.
- The category order starts in first-seen order.
- A later helper, "Combine into one service with options", can merge "Waxing underarm" and "Waxing legs". It is not part of this package; it would be asked of the owner first.
- The server accepts old app versions: a booking without `optionIds` for a service with no options is the same as today.

## 10. Work packages (at most 3 agents at once, opus at high)

| Order | Package | Scope |
|---|---|---|
| 1 | **WP1 Foundation** (1 agent) | The model fields; `ServiceCategoryBlocks`, `ServiceOptionRules` (totals, "from" price, choice rule); the Swift↔TS shared fixture; the server contracts and booking rules; unit and emulator tests. |
| 2 | **WP2 App** | Services, editor, options, packages, categories, choosers, add-ons "Shows with", record-fields grouping, booking sync to `SessionPlan`. |
| 2 | **WP3 Site** | Home, choose a service, options, packages, add-ons filter, rebook; e2e, axe and RTL. |
| 2 | **WP4 Catalog** | Category keys, new suggestions, profession rename, onboarding grouping; then the copywriter and translator passes. |
| 3 | **Integration** (me) | Merge everything. One capture pass against the canvas, one defect list, one fix batch, one re-run ([[batch-fix-cycles]]). Then `test.sh full`, `test.sh audit`, `test-web.sh full`, `test-firebase.sh all` and `check-warnings.sh`. |
| 4 | **Ship** | Deploy server and web (standing rule: verified work is published). Install on the iPhones. Update DESIGN.md, docs/05, docs/10 and docs/flows. |

## 11. Tests (written with each package)

- **Unit:**
  - the 2-category rule at 0, 1, 2 and 3 categories;
  - the "from" price;
  - totals with one, several and no options, add-ons and guests;
  - the package plan created once;
  - old JSON decodes;
  - search matches option names;
  - add-on "Shows with" filtering.
- **Shared fixture:** the visit length with options, the same in Swift and TypeScript.
- **Server:**
  - wrong or missing option ids are rejected;
  - the price snapshot is computed on the server;
  - a package booking;
  - old clients still book.
- **Web e2e:**
  - the home with 1, 2 and 4 categories;
  - "See more";
  - arriving from a category;
  - several areas adding up;
  - one length;
  - a package;
  - the add-ons filter;
  - a stale draft;
  - axe;
  - Arabic right to left;
  - 14 locales.
- **UI tests:**
  - Services blocks;
  - editor with options;
  - new package;
  - categories reorder;
  - New appointment with options;
  - onboarding grouped.
  Plus the audits on the new screens and component snapshots of the new rows.

## 12. Review checklist: every place a service appears

| Side | Places |
|---|---|
| App, choose | Onboarding, Services, editor, New appointment, Edit visit, Change service, Treatment plan, Record fields "Shows in", Add-ons "Shows with", Waitlist offer, Booking request, Reschedule request |
| App, show (`serviceName`, no change) | Home card and lists, Calendar day and week, Alerts, record timeline and visit, photos, incident, messages, send queue, no-show history, running late, export |
| Site | Home, choose, time, review, confirmed, manage, reschedule, cancel, find, check-in, portal, rebook, waitlist sheet, ICS |
| Server | Publish contract, hold, create, slots, waitlist, suggest a time, manual booking, owner update, rebook, reschedule, e-mails, reminders, ICS |
