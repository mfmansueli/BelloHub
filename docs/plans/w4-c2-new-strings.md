# Track C2 (W4): strings beyond the client-c2 draft

For the coordinator's copy pass. The row lives in `Config/Locale/strings/w4-c2-new.json`, drafted in all 14
localizations (es-419 and en-GB derived).

| Key | English | Where | Note |
|---|---|---|---|
| `checkin.reaction.past` | Wanted to talk to you | D312: the check-in answer "I want to talk to {name}" in the reaction note and the record | A past fact from her side, never a skin problem. The Alerts card keeps the present `alerts.mailbox.checkin.reaction` ("Wants to talk to you"). |

Changes to draft rows: `beforeVisit.markFailed` de ("Der Termin konnte nicht ...", LANG-20) and ar ("تعذّر تمييز
الموعد كمكتمل", LANG-17), flagged by `check-strings.sh --final`.

Reused existing keys (no new row): `shareLink.title` (Home's clear-day "Share your link", HOME-01),
`home.records.continue` and `home.records.*.hint` (To finish rows), `beforeVisit.send`, `clientMode.fillHere`,
`healthFormNext.text`, `healthFormNext.later`, `clientRecord.documents.healthForm` (the health form notice),
`toast.action.tryAgain` (CV-AN4), `preVisit.contra.warning` and `preVisit.patch.*` (the checks).
