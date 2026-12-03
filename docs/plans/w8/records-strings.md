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
| Remember always | `rememberAlways.*` |
| Visit details and History | `visitDetail.title.on`, `clientRecord.history.visitLine` |
| Toasts (never a name) | `toast.clientRecord.*`, `toast.recordField.*` |

## Words to decide

- **About / Sobre**: the tab and the sheet. it Info, de Infos, hi जानकारी and ar المعلومات keep the word they had.
- **Saved options / Opções salvas** for her own ready words, never "answers": an answer is what a client sends.
- **Visit / Atendimento** in "Visit · Dec 2" and in History.
- `importantToKnow.field` ("label: value") is used for a remembered line: check that it reads well in every language.
- **Send health form** on a first visit keeps today's word (board: "Enviar formulário de saúde").
- `reuseVisit.intro.fillsEmpty` is new. It replaces `reuseVisit.intro.emptyOnly`, which ended in a date and showed two periods
  in Portuguese ("13 de nov..").
- pt-BR "Agendar retorno" and "Agendar um retorno" (10Q): after a reaction both rows show, and they mean different things
  (the normal return, and a check visit). Older texts: please make them less alike.
- pt-PT "Só quem atende vê" for "Only you see it": check the address form.

## Removed

`clientRecord.remember.title`, `clientRecord.section.info`, `clientRecord.remember.field.editHint`,
`clientProfile.knowledge.edit`, `visitForm.saved.registered`, `appointment.rememberToday`,
`clientRecord.history.last`, `recordTemplate.detail.answers`, `reuseVisit.intro.emptyOnly` and the old record-field texts replaced by `recordField.*`.
