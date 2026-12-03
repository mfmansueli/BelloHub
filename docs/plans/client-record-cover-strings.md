# Client record (D161): words for the copywriter and the translator

All keys are in `Config/Locale/strings/w8-record-cover.json`, as drafts in every localization (es-419 and en-GB are derived).
No key that existed before changed its words.

## New (26)

| Key | English | pt-BR draft | Where |
|---|---|---|---|
| `clientProfile.habits.foldVisits` | Visits: %lld | Atendimentos: %lld | Habits, folded: how many visits the client has had. %lld is the count. |
| `clientRecord.about.add.note` | Only what is still empty shows here. | Aqui só aparece o que ainda está vazio. | Under the list of what can be added: only what is still empty shows. |
| `clientRecord.about.add.title` | Add to About | Adicionar em Sobre | Title of the sheet that lists what is still empty in About. |
| `clientRecord.about.empty.message` | Allergies, preferences and whatever is worth remembering. | Alergias, preferências e o que vale lembrar. | Client record, About: what goes here. |
| `clientRecord.about.empty.title` | Nothing noted yet | Nada anotado ainda | Client record, About: nothing noted about this client yet. |
| `clientRecord.about.goodToRemember` | Good to remember | Bom lembrar | Client record, About: title over what she has noted about this client. |
| `clientRecord.about.shownNote` | Only what you noted shows here. Only you see it. | Aqui só aparece o que você já anotou. Só você vê. | Client record, About: under the card. Only what is filled in shows; what is empty is in the Add button. |
| `clientRecord.action.book` | Book | Agendar | Client record cover: word under the round button that opens New appointment for this client. One word, as short as possible. |
| `clientRecord.action.register` | Register | Registrar | Client record cover: word under the round button that registers a visit (writes down what was done). One word, as short as possible. |
| `clientRecord.documents.add.consent.detail` | A signed paper | Papel assinado | Under Add consent: a paper the client signed. |
| `clientRecord.documents.add.form.detail` | Answered through the link | Resposta pelo link | Under Send form: the client answers on the web page. |
| `clientRecord.documents.add.patchTest.detail` | Date, product and result | Data, produto e resultado | Under Record patch test: what is written down. |
| `clientRecord.documents.add.title` | Add a document | Adicionar documento | Title of the sheet behind Add in Documents: what can be added. |
| `clientRecord.documents.empty.message` | Forms, consents and patch tests stay here. | Formulários, consentimentos e testes ficam aqui. | Client record, Documents: what goes here. |
| `clientRecord.documents.empty.title` | No documents yet | Nenhum documento ainda | Client record, Documents: nothing yet. |
| `clientRecord.documents.kept` | Kept | Guardados | Client record, Documents: title over the documents kept, with the Add button. |
| `clientRecord.documents.reviewDue` | Health form: review was due on %@ | Formulário de saúde: revisão venceu em %@ | Client record, Documents: amber line at the top when the health form should be asked again. %@ is a date. |
| `clientRecord.documents.waiting` | Waiting for an answer | Aguardando resposta | Client record, Documents: title over the form links with no answer yet. |
| `clientRecord.photos.consented` | Photo consent signed. | Consentimento de foto assinado. | Client record, Photos: under the privacy note, once a signed paper allows photos (information only). |
| `clientRecord.photos.didNotOpen` | Didn’t open | Não abriu | On a photo tile whose picture could not be read. |
| `clientRecord.timeline.checkin.title` | %1$@: %2$@ | %1$@: %2$@ | Timeline: title of a check-in line. %1$@ is the word Check-in, %2$@ what the client answered (all good, a little irritated). |
| `clientRecord.timeline.noDay` | No date | Sem data | Timeline: header over the lines that have no date (an old health form) |
| `clientRecord.visit.writtenThatDay` | Written that day, no visit date | Anotado nesse dia, sem data do atendimento | Timeline: second line of a visit that was written with no visit day of its own; the date shown is the day it was written |
| `common.add` | Add | Adicionar | Button: adds something to the section it sits in (record, documents). |
| `common.filter` | Filter | Filtrar | The menu that shows only one kind of thing in a list or a grid. |
| `photoCompare.chooseOthers` | Choose other photos | Escolher outras fotos | Button in the sheet that compares two photos of a client: goes back to pick another two |

`clientRecord.action.*` sit under a 54 pt circle, four in a row: one short word each.

## Removed (14)

- `clientProfile.next.empty`
- `clientRecord.documents.consents`
- `clientRecord.documents.forms`
- `clientRecord.documents.patchTests`
- `clientRecord.documents.photos`
- `clientRecord.documents.photosExport`
- `clientRecord.documents.sharing.consented`
- `clientRecord.documents.sharing.private`
- `clientRecord.hero.since`
- `clientRecord.hero.visits`
- `clientRecord.info.book`
- `clientRecord.photos.firstLast.title`
- `clientRecord.timeline.kind.form`
- `<class 'dict'> ['languages', 'strings']`
