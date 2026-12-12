# W4 finish (tracks C1 and D gaps): strings for the copy pass

No new key was drafted: the client list's "Recent" and "Everyone" headers (CV-NA2, D339) reuse `clientPicker.recent` and
`clientPicker.all`, the words `ClientPickerList` already shows; Edit appointment's Date and time header reuses
`newAppointment.section.time`; "Moved." and "Message {name}" keep `reschedule.done.title` and `messageClient.title`.

Still waiting for the copywriter (carried over from docs/plans/w5-d-new-strings.md; the canvas word tables have no row
for them):

| Key | English | Where | Note |
|---|---|---|---|
| `newAppointment.hint.pickClient` | Pick a client. | CV-NA3, under the Client row after a Book tap with no client | Sibling of `newAppointment.hint.pickTime` ("Pick a day and time.", the canvas row). Batch `Config/Locale/strings/agenda-d.json`. |
| `newAppointment.message.notNow` | Not now | CV-NA5, the second button under Send on WhatsApp | Same words as `noShowMark.notNow`. Batch `agenda-d.json`. |

Removed as unused by the Reschedule fold (D338): `reschedule.section.day`, `reschedule.confirm`, `reschedule.now`,
`reschedule.closed`, `reschedule.notFound.title`, `reschedule.notFound.message`, `appointmentEdit.changeTime`.
