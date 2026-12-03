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
