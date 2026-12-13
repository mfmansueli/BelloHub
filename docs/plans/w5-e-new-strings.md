# W5 track E: strings added beyond the draft

The draft `docs/plans/strings-drafts/more-e.json` moved to `Config/Locale/strings/more-e.json`; its CHANGE rows were
applied in their own batch files (`w5-photo.json`, `s10-account.json`, `send-queue.json`). These keys were added by
the build, in all 14 localizations, and wait for the copywriter's and translator's pass:

| Key | English | Why |
|---|---|---|
| `privacy.where.sealedFact` | Forms your clients send wait there sealed until your iPhone collects them. | MR-F3: docs/06 §3 keeps sealed forms on the server, so the servers line names them (D325). |
| `more.row.tags.count` | %lld tags (plural) | MR-M2 status of Tags. |
| `more.row.quickReplies.count` | %lld ready replies (plural; tr uses "hızlı yanıt") | MR-M2 status of Quick replies. |
| `iPhoneCalendar.denied` | (moved from `integrations.apple.denied`, same words) | MR-F2: the screen was renamed. |
| `profession.needOne` | Choose at least one profession. | MR-A2: the last profession cannot be unchecked. |
| `privacy.where.photosFact` | Client photos are not saved to your camera roll. | MR-F3: the old row subtitle read as a fragment among the facts; replaces `privacy.photos.subtitle`. |

Changed by the build to pass LANG-36 (no article before a time in Spanish): `sendQueue.timing.*`,
`sendQueue.settings.example`, `sendQueue.row.readyAt`, `sendQueue.row.endedAt`, `more.row.sendQueue.on`,
`more.row.notifications.quiet`, `notificationSettings.link.remindersOn`, `notificationSettings.dailySummary.at`,
`sendQueue.door.reminder` (es and es-MX now use "(%@)", "hasta %@" or "Hora: %@").

Open: the toasts `toast.integrations.calendarOn` and `toast.integrations.calendarFailed` are reused by iPhone Calendar
and still say "Apple Calendar"; the copywriter should reword them.
