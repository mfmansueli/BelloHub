# Track D (W5): strings beyond the agenda-d draft

For the coordinator's copy pass. Both rows live in `Config/Locale/strings/agenda-d.json`, drafted in all 14
localizations (es-419 and en-GB derived).

| Key | English | Where | Note |
|---|---|---|---|
| `newAppointment.message.notNow` | Not now | CV-NA5, the second button under Send on WhatsApp | Same words as `noShowMark.notNow` in every language (copied). |
| `newAppointment.hint.pickClient` | Pick a client. | CV-NA3, under the Client row after a Book tap with no client | Sibling of `newAppointment.hint.pickTime`. de "Wähle eine Person." and ar "يُرجى اختيار العميل." follow the neutral-form checks. |

Changes to draft rows: es and es-MX `newAppointment.outsideHours.before/after` lost the article before the time
("hasta %2$@", "desde %2$@", LANG-36), flagged by `check-strings.sh --final`.

Reused existing keys (no new row): `clientRecord.action.book` (corner Book), `common.add` (corner Add),
`newAppointment.bookAnyway`, `newAppointment.blockInstead` (overlap ways out), `onb.service.add` and
`newAppointment.serviceList.empty.title` (no service yet).

Removed as unused: newAppointment.confirm, newAppointment.recent.title, newAppointment.booked.sms,
newAppointment.booked.whatsApp, newAppointment.service.none, newAppointment.service.open, reschedule.confirmAnyway,
appointmentEdit.note.footer, appointmentEdit.note.prompt, scheduling.warning.overlap.title,
scheduling.warning.overlap.message, scheduling.warning.blocked.message, scheduling.warning.outside.before,
scheduling.warning.outside.after. `newAppointment.chooseAnother` stays (MoveRefusedNotice, track C2).
