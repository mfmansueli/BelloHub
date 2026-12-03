# One icon color per area (D158)

Approved by the owner on 2026-12-03. Canvas: design/prototype/cores-2026-12/index.html.

| Area | Light icon / wash | Dark icon / wash | Holds |
|---|---|---|---|
| agenda | #1F4FA3 / #E1EBFB | #A9C7FF / #1B2C4F | bookings, requests, reschedule, waitlist, hours, no-shows, booking page and its link, QR |
| clients | #6A35A0 / #EFE6FA | #D2BBFF / #33245A | record, health and consents, visits, photos, tags, saved options, record fields, import, merge, export of a client |
| forms | #A1246B / #FBE4F0 | #FFB0D6 / #4A1A36 | forms, answers, health form, documents |
| messages | #0B5D62 / #D8F0F0 | #86D9D6 / #113C3F | WhatsApp, reminders, check-in, quick replies, message rows |
| rest | #4A4A48 / #ECECEA | #D0D0CD / #2A2A2A | services, products, credentials, plan, account, preferences, privacy, help |

To do (one change in the whole app and the booking site where it has icon tiles): an `IconTile.Area` in place of the free tint, so a screen says the area and never a color; every call site (about 110) mapped in a table; the round icons of Alerts too; a row that is missing something shows it in its label, not in the icon's color; tests for contrast (with and without Increase Contrast) and for the rule (check-ui-patterns: no raw tint in Screens); DESIGN.md; the pictures of the prototype are taken after it.
Not touched: buttons, status chips, client tags, avatars, notices.
State: to build after the telephones' iPhone field (same files are touched by the forms round).

## Initials (D159) and lists of people (D160)

Gradient from top leading to bottom trailing, start / end / initials. A thin light rim at the top, a soft shade at the bottom; measured on the worst point.

| Pair | Dark | Light |
|---|---|---|
| 1 | #4B2E83 / #1F4E8C / #F1EAFF | #DCCBFF / #BFDCFF / #2E1A66 |
| 2 | #8A2F2A / #7A2460 / #FFE9EE | #FFC9C2 / #FFC3E3 / #6E1438 |
| 3 | #0E5A5C / #1E4A86 / #E3F6FF | #B8ECE9 / #BFDCFF / #0A3F55 |
| 4 | #7A4A0C / #8A2F2A / #FFF0DF | #FFDFA8 / #FFC9C2 / #6A2A0A |
| 5 | #7E2465 / #4B2E83 / #FFE9F7 | #FFC3E3 / #DCCBFF / #551552 |
| 6 | #1F5E38 / #0E5A5C / #E4FBEF | #C2EED0 / #B8ECE9 / #0C4535 |
| 7 | #39435E / #1F4E8C / #EAF0FF | #D3DAEC / #BFDCFF / #1F3160 |
| 8 | #5C2A5E / #7A4A0C / #FFEFE8 | #EFC9EE / #FFDFA8 / #56204A |
