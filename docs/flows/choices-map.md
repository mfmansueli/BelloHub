# Choices map (living, PICK-1 / D108)

Every place in the app where she chooses something, measured against one rule (D108, DESIGN.md "Choice pattern"):

- **Many options, or her own data that grows** (clients, services, add-ons, products, tags, templates, countries,
  languages, time zones, visits): one row with the title and the current choice that **pushes a list** (check marks,
  system search from 8 options, "New …" first on lists of her data, comes back chosen; several: Done, and the row shows
  "A + B" or "3 tags").
- **2 to 5 short fixed options:** inline native picker (segmented, or the menu row `MenuRow`); short fixed chips are
  tolerated where all options must be visible at once.
- **Yes/no:** toggle. **Dates and times:** native date picker (generated time suggestions stay chips).
- **Filters on a list** (not a form) stay chips: they change what the list shows, one tap each, and are not saved.

Status: **done** (converted in PICK-1) · **to do** (breaks the rule, not converted yet) · **already right** (follows
the rule before PICK-1). Update the row in the same commit that changes the screen.

## Onboarding

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| 1.3 Profession | her professions | multi | fixed, ~10 | `ChoiceCard`s | same | already right | a step screen whose content is the choice, not a form |
| 1.2 About you | country | single | 24 presets | `MenuRow` (menu, no search) | pushed list with search | in progress | |
| 1.4 First service | first service | single | catalog per profession | `MenuRow` | pushed list | to do | catalog suggestions, a step screen |
| 1.4 First service | extra services | multi | catalog, ~10 | open `ChoiceCard` list | pushed multi list | to do | "Add custom" opens `CustomServiceSheet` |
| 1.4 First service / custom service | duration, follow-up weeks | single | fixed (5–7) | menu / chips | same | already right | |
| Sign in | phone country | single | 24 presets | menu, no search | pushed list with search | to do | sits beside the phone field |

## Home

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| 2.1 Home, Today card | which pending line to open | – | grows (up to 5 kinds) | every line | 3 lines + "See all (N)" → full list | done | counts in `HomeBlockIDs` |
| 2.1 Home, rest of today | which visit | – | grows | every visit | 3 visits + "See all (N)" → the day in Calendar | done | |
| 2.1 Home, records / reach-out | which record / client | – | grows | 3 / 2 + "See all" | same | already right | |
| Register visit | client | single | grows | searchable `ClientPickerSheet`, "New client" first | same | already right | |

## Calendar, New appointment, Reschedule, Block time

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| 3.1 New appointment | client | single | grows | inline search field + 6 rows | 3 recent shortcuts + Client row → searchable list, "New client" first | done | avatar on the row |
| 3.1 New appointment | service | single | grows | open chips | Service row → list, "New service" first | done | "No active services" still leads to Services |
| 3.1 New appointment | add-ons | multi | grows | one switch per add-on | Add-ons row ("A + B" / "3 add-ons") → multi list, "New add-on" first, Done | done | |
| 3.1 New appointment | visit type | single | fixed 3 | chips | menu row | done | labels too long for segmented |
| 3.1 New appointment | treatment plan | single | client's few plans | menu | same | already right | |
| 3.1 New appointment | guests | – | up to 4 | name fields | same | already right | |
| 3.1 / Reschedule | day, time | single | generated | day chips + date picker, time chips (12 + "Show all") + picker | same | already right | generated times, not her data |
| Edit appointment | service | single | grows | Form picker (menu) | row → list, "New service" first; the booked service no longer on her list stays the first choice | done | |
| Edit appointment | add-ons | multi | grows | one switch per add-on | row → multi list, "New add-on" first | done | |
| Edit appointment | plan | single | few | picker | same | already right | |
| Block time | days | multi | 14 generated days | chips + date range picker | same | already right | dates |
| Block time | reason, scope | single | fixed 6 / 2 | chips / segmented | same | already right | |
| Running late | delay | single | fixed 5 | chips | same | already right | |

## Visit / treatment flow

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| Visit form, details | service (visit with no booking) | single | grows | `MenuRow` | row → list, "Treatment" (no service) and "New service" | done | glove-size row |
| Visit form, details | date and time | – | – | date picker | same | already right | |
| Visit form | treatment plan, booking link | single | few | menu / chips | same | already right | |
| Visit form, fields | products used | multi | grows (her products) | field + suggestion chips, "+ Add" | row → multi list with search, "New product" | to do | answer stored as text lines; glove speed to keep |
| Visit form, fields | her template's choices | single/multi | grows via "+ Add" | chips | row → list when more than 5, chips up to 5 | to do | one tap with gloves matters here |
| Visit form, fields | saved quick answers | multi | grows | chips | same as above | to do | |
| Visit form | result, photo kind, who sees, next session weeks | single | fixed 3–7 | chips / segmented | same | already right | |

## Clients, record, health

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| New client / Edit client | tags | multi | grows | open chips + "New tag" chip (alert) | Tags row ("VIP + Bridal" / "3 tags") → multi list, "New tag" first | in progress | |
| Clients list | filter (all, tags, archived) | single | grows (one chip per tag) | chips | same | already right | a filter, not a form |
| Client record | section | single | fixed 4 | segmented | same | already right | |
| Merge clients | client | single | grows | searchable sheet | same | already right | |
| Treatment plan (4.8) | service | single | grows | menu | row → list, "No service" and "New service" | done | |
| Treatment plan | sessions, interval, before | – | numbers | steppers | same | already right | |
| Consent record | linked visit | single | grows | menu | row → list, "No visit" first | in progress | |
| Consent record | kind | single | fixed 5 | chips | same | already right | |
| Patch test | hours, result | single | fixed | chips | same | already right | |
| Incident | linked visit | single | grows | `MenuRow` | row → list, "No visit" first | in progress | |
| Incident | symptom, severity, area, action | single | fixed 3–5 | chips | same | already right | |
| Health (client) | which answered form | single | few, grows slowly | menu | same for now | to do (low) | |
| Record correction | field | single | slowly grows | `MenuRow` | same for now | to do (low) | |
| Photos | before/after pair | single | grows slowly | menu | same for now | to do (low) | |
| Import | column for each field | single | file's columns | `MenuRow` | same for now | to do (low) | |

## Booking page settings

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| Booking settings, rules | start times, buffer, notice… | single | fixed | `MenuPickerRow` / toggles | same | already right | |
| Booking settings, preview | service previewed | single | grows | menu | row → list | done | no "New service": it only picks the sample |
| Cancel / no-show policy | policy | single | fixed 2–3 | `ChoiceCard`s | same | already right | |
| Where you work | country | single | ~250 | `MenuRow`, no search | row → searchable list | in progress | |
| Where you work | who sees it | single | fixed 2 | `ChoiceCard`s | same | already right | |
| Services editor | category | single | grows slowly | chips + "+ New" inline field | chips while few; row → list past 5 | to do | |
| Services editor | contraindications | multi | catalog | pushed check-mark list | same | already right | the model of the pattern |
| Services editor | price shown, follow-up, duration, timing | single | fixed | chips / menus | same | already right | |
| Product editor | category | single | fixed 5 | chips | same | already right | |
| Add-on editor | minutes | single | fixed | menu | same | already right | |
| Record template | profession, field toggles | – | few / management list | chips / toggles | same | already right | the screen is the list |

## More, settings

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| Language and region | region | single | 24 presets | open list of rows | row → searchable list | in progress | |
| Language and region | business language | single | 14 | menu | row → list | in progress | |
| Language and region | page languages | multi | 14 | 14 switches | row → multi list (her business language always on) | in progress | |
| Language and region | time zone | single | the region's zones | menu | row → list when more than 5 | in progress | |
| Language and region | currency | single | one per preset | menu | same if 5 or fewer | in progress | |
| App language | app language | single | system + 14 | `MenuRow` | row → list | in progress | |
| Language and region | client term, week start, clock | single | fixed | menus | same | already right | |
| Privacy, notifications, personalization, plan | toggles and fixed menus | – | fixed | toggles / menus | same | already right | |
| Quick replies, message a client | which template | single | grows | open cards / chips | to do: row → list with the text previewed | to do | the template list is most of that screen |

## Alerts, waitlist, inbox

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now / proposed | Status | Note |
|---|---|---|---|---|---|---|---|
| Follow-ups | filter | single | fixed 6 | chips | same | already right | a filter |
| Booking request | accept options | – | – | toggle | same | already right | |
| Suggest a time / waitlist offer | day and time | – | – | date picker | same | already right | |
