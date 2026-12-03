# Records and visits: texts for the copywriter and the translator

All in `Config/Locale/strings/records-w8.json` (12 languages written; es-419 and en-GB are derived). Drafts in every
language, waiting for review.

## New

| Area | Keys |
|---|---|
| What to record | `recordField.*` (screen title, tabs and their lines, places, options, services, errors, deletion) |
| Saved options | `savedOptions.title`, `savedOptions.intro` |
| Before the visit | `beforeVisit.*` |
| About | `clientRecord.section.about`, `clientRecord.about.*`, `clientRecord.line.since*`, `clientNote.*` |
| Filling a field | `clientRecord.fillField.error.*`, `clientRecord.fillField.saving` |
| Visit form and saved | `visitForm.newField*`, `visitForm.saved.savedTitle`, `visitForm.saved.openVisit` |
| Always remember | `rememberAlways.*` |
| Visit details and History | `visitDetail.title.on`, `clientRecord.history.visitLine` |
| Toasts (never a name) | `toast.clientRecord.*`, `toast.recordField.*` |
| Saved state under the title (waiting for review) | `visitForm.autosave.byItself`, `visitForm.autosave.notSaved` |
| "Visit saved" and the chips (waiting for review) | `visitForm.next.markDone.detail`, `record.editableUntil.today` |
| History (waiting for review) | `clientRecord.timeline.kind.reaction` |

## Words to decide

- **About / Sobre**: the tab and the sheet. settled (docs/07 §4.13, LANG-34): it Info, de Infos, hi जानकारी and ar المعلومات keep
  the word they had, and fr says Infos too.
- **Saved options / Opções salvas** for her own ready words, never "answers": an answer is what a client sends.
- **Visit / Atendimento** in "Visit · Dec 2" and in History.
- `importantToKnow.field` ("label: value") is used for a remembered line: check that it reads well in every language.
- **Send health form**: settled, pt-BR says "Enviar formulário de saúde", as the board.
- pt-PT "Only you see it": settled, "Só é visível para si", the app's form.
- **Options**: settled, a record field offers options (recordTemplate.answers.* changed too).
- **Register visit**: settled, one verb in English (visitForm.navTitle said "Log visit").
- `reuseVisit.intro.fillsEmpty` is new, waiting for review. It replaces `reuseVisit.intro.emptyOnly`, which ended in a
  date and showed two periods in Portuguese ("13 de nov..").

## Removed

`clientRecord.remember.title`, `clientRecord.section.info`, `clientRecord.remember.field.editHint`,
`clientProfile.knowledge.edit`, `visitForm.saved.registered`, `appointment.rememberToday`,
`clientRecord.history.last`, `recordTemplate.detail.answers`, `reuseVisit.intro.emptyOnly`, `visitForm.next.markDone.title`,
`visitDetail.status.draft`, `visitDetail.status.open`, `visitDetail.status.locked` and the old record-field texts replaced by `recordField.*`.
