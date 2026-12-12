# Choices map (living, PICK-1 / D108)

Every place in the app where she chooses something, measured against the owner's seven rules (D108, DESIGN.md
"Choice pattern"):

1. **Grows, single** → one `ChoiceLink` row → pushed list (search from 8, "New …" first, returns on pick).
2. **Grows, multi** → pushed list with ✓ and Done, a summary in the row ("A + B" / "3 tags"), "New …" first.
3. **2–4 short peer options** → segmented (`SegmentedChoiceRow`), only while every word fits whole in its segment; otherwise the same options in one row of equal cells that wrap their words (`SegmentGrid`, SEG-2 D124, D136), drawn exactly like the native control (capsule track, gray capsule thumb, D139c), and the menu row only for more than four options or when even two rows cannot hold a word whole (SEG-1, D113).
4. **4–7 fixed options** → the inline menu on the row (`MenuRow`).
5. **Yes/no** → toggle.
6. **Filters** → one `FilterMenu` in the header of the list (D167). **Chips** only for one-tap quick picks (free time
   slots, days, minutes late, insert-variable). A record's options → a list with a check (`OptionCheckList`, D163, D167).
7. **Actions are never chips** → `.belloSecondary` buttons.

**She can add new:** "New …" first on the pushed list (or "+ Add" on chips up to 6); it saves the item, so it is
offered next time everywhere that list is used, and it comes back chosen. **She can delete:** every row of her own
data in a pushed list has the trailing swipe (Delete in `SwipePalette.destructive`, Edit) and the same two in the
long-press menu; Delete asks with the same words and runs the same call as the item's management screen, and the
form's choice drops it. n.a. = a fixed system list or not her data.

Status: **done** (converted in PICK-1) · **to do** · **already right** (followed the rule before PICK-1). Update the
row in the same commit that changes the screen.

## Onboarding

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| 1.2 About you | country | single | 24 presets | `MenuRow` | pushed list with search | done | n.a. | n.a. | the step sits in a stack with a hidden bar |
| 1.3 Profession | her professions | multi | fixed, 13 (D181; names say the person, D180) | `InlineChoiceRow`s (`ProfessionChoiceList`) | same | already right | n.a. | n.a. | a step whose content is the choice |
| 1.4 Your services | her services | multi | 6 to 12 per profession, by country, under the profession's ready-made categories; some start with options ("6 options", WP4) | `InlineChoiceRow` checklist rows | same | already right | yes ("Add custom") | yes (Services, later) | a step whose content is the choice |
| Custom service | duration, follow-up weeks | single | fixed 5–7 | menu / chips | `MenuRow` | done | n.a. | n.a. | |
| Sign in | phone country | single | 24 | menu next to the field | same | kept (decision) | n.a. | n.a. | the calling code sits inside the phone field, as in Phone and Contacts; sign-in has no stack to push on, and v1 signs in by e-mail |

## Home

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| Today card | which pending line | – | up to 5 kinds | every line | 3 + "See all (N)" → full list | done | n.a. | n.a. | `HomeBlockIDs.pendingShown` |
| Rest of today | which visit | – | grows | every visit | 3 + "See all (N)" → the day in Calendar | done | n.a. | n.a. | `HomeBlockIDs.restShown` |
| Records, reach-out | which record / client | – | grows | 3 / 2 + "See all" | same | already right | n.a. | n.a. | |
| Register visit | client | single | grows | searchable sheet, "New client" first | same | already right | yes | yes (client record: archive, delete data) | |

## Calendar, New appointment, Edit, Reschedule, Block time

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| New appointment | client | single | grows | inline search + 6 rows | 3 recent shortcuts + Client row → searchable list | done | yes (New client) | n.a. here (client record) | photo on the row |
| New appointment | service | single | grows | open chips | Service row → list | done | yes (New service) | yes | "No active services" still leads to Services |
| New appointment | add-ons | multi | grows | a switch per add-on | Add-ons row → multi list, Done | done | yes (New add-on) | yes | |
| New appointment | visit type | single | fixed 3, long labels | chips | `MenuRow` | done | n.a. | n.a. | too long for segmented |
| New appointment / Edit | treatment plan | single | the client's few | menu | same | already right | n.a. | n.a. | |
| New appointment / Reschedule | day, time | single | generated | day chips + picker, time chips + "Show all" + picker | same | already right | n.a. | n.a. | quick picks (rule 6) |
| Edit appointment | service | single | grows | Form picker | row → list; the booked service not on her list stays first | done | yes | yes | |
| Edit appointment | add-ons | multi | grows | a switch per add-on | row → multi list | done | yes | yes | |
| Block time | days | multi | 14 dates | chips + date range | same | already right | n.a. | n.a. | quick picks |
| Block time | reason | single | fixed 6 | chips | `MenuRow` with None | done | n.a. | n.a. | |
| Block time | scope | single | 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | |
| Calendar | Day / Week | single | 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | |
| Running late | minutes | single | fixed 5 | chips | same | already right | n.a. | n.a. | quick pick |

## Visit / treatment flow

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| Visit details | service (no booking) | single | grows | `MenuRow` | row → list ("Treatment" = none) | done | yes | yes | 56 pt rows |
| Visit details | date and time | – | – | date picker | same | already right | n.a. | n.a. | |
| Visit form | products used | multi | grows | field + suggestion chips + "+ Add" | row → multi list with search | done | yes (New product, saved) | yes | answer still stored as lines |
| Visit form | template field options | single / multi | grows | chips | chips up to 6 with "+ Add"; above 6 row → list | done | yes (saved to her template) | yes (list swipe; up to 6 chips: Record fields → the field) | `TreatmentChoiceLayout.chipLimit`; a field with choices keeps two |
| Add option sheet | only this time / save to reuse | single | 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | two rows on a 375 pt iPhone in tr |
| Visit form | saved quick answers | multi | grows | chips | same 6 rule | done | yes | yes (list swipe; management: Record fields → Suggested answers, Personalization) | |
| Visit form | yes/no fields | single | 3 states | chips | same | already right | n.a. | n.a. | yes / no / not answered: a toggle would lose "not answered" |
| Visit form | result | single | fixed 4 | chips | `MenuRow` with "Not recorded" | done | n.a. | n.a. | review screen too |
| Visit form | next session weeks | single | fixed 7 | chips | `MenuRow` with None | done | n.a. | n.a. | |
| Visit form | plan, booking link | single | the client's few | menu / chips | same | already right | n.a. | n.a. | |
| Visit form | Dictate, Same as last visit, Take photo, Library, Compare, Add photo, Report incident | – | actions | chips | `.belloSecondary` buttons | done | n.a. | n.a. | rule 7 |
| Review | Keep / Edit / Drop, Save / Cancel | – | actions | chips | `.belloSecondary` buttons in a `FittingRow` | done | n.a. | n.a. | rule 7 |
| Camera | who sees, photo kind | single | fixed | menus | same | already right | n.a. | n.a. | |

## Clients, record, health

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| New / Edit client | tags | multi | grows | open chips + "New tag" chip | Tags row → multi list | done | yes (New tag) | yes ("on N clients" confirm) | management: Tags |
| Clients list | filter | single | grows | chips | `FilterMenu` in the list's header (D167) | done | n.a. | n.a. | a filter (rule 6) |
| Client record | section | single | 4 | segmented (two rows of two when a word does not fit, SEG-2) | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | two rows of two on a 375 pt iPhone in pt, es, de and at the larger text sizes; menu only at AX5 in long languages (owner IMG_7878, D124) |
| Export record | copy for (the client / a health professional) | single | 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | two rows on a 375 pt iPhone in de, it, fr |
| Client knowledge | allergies, sensitivities, preferences, requests | multi | grows | chips + "+ Add" | per list a row → multi list | done | yes (New …, saved to her list) | yes (list swipe; management: Personalization) | |
| Photos | kind filter | single | fixed | chips | same | already right | n.a. | n.a. | a filter |
| Photos / timeline | Compare, Register | – | actions | chips | buttons | done | n.a. | n.a. | rule 7 |
| Photos / compare | side by side / slider | single | 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | record and compare sheet |
| Treatment plan | service | single | grows | menu | row → list ("No service") | done | yes | yes | |
| Treatment plan | sessions, interval | – | numbers | steppers | same | already right | n.a. | n.a. | |
| Consent | kind | single | fixed 5 | chips | `MenuRow` | done | n.a. | n.a. | |
| Consent | signed | yes/no | 2 | toggle | same | already right | n.a. | n.a. | |
| Consent | linked visit | single | grows | menu | row → list ("No visit") | done | n.a. | n.a. | |
| Patch test | hours, result | single | fixed 3 | chips | segmented (`SegmentedChoiceRow`; two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | result: two rows (2 + 1) on a 375 pt iPhone in de, it, fr, id |
| Incident | linked visit | single | grows | `MenuRow` | row → list | done | n.a. | n.a. | |
| Incident | severity | single | fixed 3 | chips | segmented (`SegmentedChoiceRow`; two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | none chosen for her (CLI-05) |
| Incident | affected area | single, optional | fixed 5 | chips | `MenuRow` with None | done | n.a. | n.a. | |
| Incident | symptoms, what she did | multi | fixed 5 / 4 | chips | same | already right | n.a. | n.a. | fixed multi up to six: one-tap quick picks (rule 6) |
| Health | answered form | single | few | menu | `MenuRow` | done | n.a. | n.a. | |
| Merge clients | client | single | grows | searchable sheet | same | already right | n.a. | n.a. | |
| Record correction, import column | field / column | single | slowly grows | `MenuRow` | same | already right | n.a. | n.a. | |

## Booking page settings and catalog

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| Booking rules | start times, buffer, notice, window | single | fixed | `MenuPickerRow` | same | already right | n.a. | n.a. | |
| Cancel policy | free window, grace, reschedule times | single | fixed 4–5 | chips | `MenuRow` | done | n.a. | n.a. | |
| No-show policy | counting period | single | 3 | chips | segmented (`SegmentedChoiceRow`, SEG-1) | done | n.a. | n.a. | |
| Policies | which policy | single | 2–3 | `InlineChoiceRow`s | same | already right | n.a. | n.a. | |
| Booking preview | service previewed | single | grows | menu | row → list | done | n.a. (only picks the sample) | n.a. | |
| Where you work | country | single | ~250 | `MenuRow` | row → searchable list | done | n.a. | n.a. | |
| Where you work | who sees it | single | 2 | `InlineChoiceRow`s | same | already right | n.a. | n.a. | |
| Service editor | category | single | grows | chips + "+ New" field | row → list ("None") | done | yes (New category) | yes (rename, delete; in use → no category) | management: each block's "···" menu in Services (D262) |
| Service editor | price shown, follow-up | single | fixed 4 / 6 | chips | `MenuRow`s | done | n.a. | n.a. | |
| Service editor | duration, timing | single | fixed | menus | same | already right | n.a. | n.a. | |
| Service editor | contraindications | multi | catalog | pushed ✓ list | same | already right | n.a. | n.a. | |
| Product editor | kind | single | fixed 5 | chips | `MenuRow` | done | n.a. | n.a. | |
| Form templates | ask again every | single | fixed 4 | chips | `MenuRow` | done | n.a. | n.a. | one versioned template (D60): nothing else to pick |
| Record template | profession, fields | – | few / the list itself | native menu (D166) / toggles | same | already right | yes | yes | a management screen |
| Field editor, form question | kind of answer | single | fixed 5 | chips / menu | list with a check (`OptionCheckList`, D167) | done | n.a. | n.a. | all five in sight |

## More, settings, messages

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| Language and region | region | single | 24 | open list of rows | row → searchable list | done | n.a. | n.a. | market order kept |
| Language and region | business language, app language | single | 14 / 15 | menus | rows → lists | done | n.a. | n.a. | native name + translated line |
| Language and region | page languages | multi | 14 | 14 switches | row → multi list; her language always on | done | n.a. | n.a. | |
| Language and region | currency | single | 18 | menu | row → list | done | n.a. | n.a. | |
| Language and region | time zone | single | the region's zones | menu | row → list above 5, menu up to 5 | done | n.a. | n.a. | |
| Language and region | client term | single | fixed | menus | same | already right | n.a. | n.a. | |
| Language and region | week start, clock | single | 3, 2 | segmented | `SegmentedChoiceRow` (two rows when a word does not fit its segment, menu row only past that; SEG-1, SEG-2) | done | n.a. | n.a. | segments in every language on a 375 pt iPhone (pt-BR "segunda-feira" needs 297 of 303 pt) |
| Message a client (both sheets) | quick reply | single | grows | open cards / chips | "Quick reply" row → list with a text preview | done | yes (New reply, saved) | yes | management: Quick replies |
| Quick reply editor | insert variable | – | fixed | chips | same | already right | n.a. | n.a. | quick pick |
| Privacy, notifications, personalization, plan | toggles, fixed menus | – | fixed | toggles / menus | same | already right | n.a. | n.a. | |

## Alerts, waitlist, inbox

| Screen | What she chooses | Single/multi | How many | Before PICK-1 | Now | Status | She can add new | She can delete | Note |
|---|---|---|---|---|---|---|---|---|---|
| Follow-ups | filter | single | fixed 6 | chips | `FilterMenu` (D162) | done | n.a. | n.a. | a filter |
| Waitlist | Offer, Choose time, Send | – | actions | chips | `.belloSecondary` buttons | done | n.a. | n.a. | rule 7 |
| Booking request, suggest a time | accept, day and time | – | – | toggle / date picker | same | already right | n.a. | n.a. | |
