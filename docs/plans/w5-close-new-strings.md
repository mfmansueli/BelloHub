# W5 closing: strings beyond the drafts

For the coordinator's copy pass (W7, with the copywriter and translator batch). The rows live in
`Config/Locale/strings/w5-close.json`, drafted in all 14 localizations (es-419 and en-GB derived).

| Key | English | Screen | Note |
|---|---|---|---|
| `toast.iPhoneCalendar.on` | Your appointments are in iPhone Calendar | More › iPhone Calendar, Show appointments switched on (VoiceOver announcement) | Replaces `toast.integrations.calendarOn` ("Apple Calendar"), deleted. |
| `toast.iPhoneCalendar.failed` | Couldn't update iPhone Calendar | More › iPhone Calendar, the calendar refused (problem toast with Try again) | Replaces `toast.integrations.calendarFailed`, deleted. |
| `account.live.nameOnly` | On your page: %@, with your photo. | More › Account, live line under the names, no business name | D333d: the page shows her name alone (web `pageIdentity`). |
| `account.live.nameOnly.initials` | On your page: %@, with your initials. | More › Account, the same without a photo | D333d. |
| `quickReplies.insert.word` | + %@ | Quick reply editor, the chips of Address, Business name and Aftercare | D333g: every chip reads "+ word" like the five of MR-G4. |

Changed comments (same words): `sendQueue.row.readyAt` and `sendQueue.row.endedAt` (`more-e.json`) are now used, by
Alerts › To send and Messages to send; their %1$@ is the row's whole line ("Reminder · tomorrow, 10:00", "Aftercare ·
Facial"), not the visit time or the service alone. The es/es-MX "listo: %2$@" and "fin: %2$@" read well after that.

Reused existing keys (no new row): `home.records.continue` (the "Continue" glass on Alerts' draft rows),
`common.tryAgain` (the appointment's failed-action notice, now a `FailureNotice`), `beforeVisit.care.title` (Register's
card title, unchanged).

The iPhone Calendar toasts carry the copywriter's settled words in every localization. Reused key: `shareLink.share`
("Share") now labels the kept document's share button (Clients › profile › Documents › detail), so `toast.action.open`
("Open") stays on the toasts only.
