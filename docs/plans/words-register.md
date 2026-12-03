# One word for each thing: registering a visit (copywriter, 2026-12-04)

Decided here, **not applied yet**. No key is renamed. The change that applies it writes all fourteen localizations.
The approved boards (`design/prototype/inicio-2026-12`, `formularios-r2-2026-12`) win: they say "Registrar",
"Continuar registro" and "Registro para terminar".

## The rule

| What | English | pt-BR |
|---|---|---|
| The action, nothing written yet | **Register** | **Registrar** |
| The action, a draft exists | **Continue** | **Continuar** |
| The thing | **record** | **registro** |
| What waits for her | **to finish** | **para terminar** |

- Room for one word (round button, chip, title of the form): the verb alone. A full-width button adds the noun.
- "Fill in" / "Preencher" is only for a field or a form, never for a visit.
- "Write" / "Anotar" is only for a note, never for a visit.
- "To follow up" is only for a reaction. It never names records.

## Actions

| Key | Where | English today | English | pt-BR today | pt-BR | Why |
|---|---|---|---|---|---|---|
| `clientRecord.register` | Wide button: client record, appointment | Register visit | **Register visit** (stays) | Registrar atendimento | **Registrar atendimento** (stays) | The full name of the action |
| `home.quick.registerVisit` | VoiceOver hint of Register on Home | Register visit | **Register visit** (stays) | Registrar atendimento | **Registrar atendimento** (stays) | The short button needs its full name spoken |
| `clientRecord.action.register` | Round button: Home, client record | Register | **Register** (stays) | Registrar | **Registrar** (stays) | One word fits |
| `home.records.register` | Button of an Alerts card | Register | **Register** (stays) | Registrar | **Registrar** (stays) | Same action |
| `clientRecord.pending.fill` | Chip in History | Fill in | **Register** | Preencher | **Registrar** | It opens the same form; "Fill in" is for a field |
| `beforeVisit.noteThatDay` | Booking, last visit has no record | Write that day's notes | **Register that visit** | Anotar aquele dia agora | **Registrar aquele atendimento** | It opens the same form, not a note |
| `appointment.register.now` | Answer after Completed | Register now | **Register now** (stays) | Registrar agora | **Registrar agora** (stays) | Same verb |
| `home.records.continue` | Button of an Alerts card | Continue | **Continue** (stays) | Continuar | **Continuar** (stays) | A draft exists; the title says which thing |
| `visitDetail.draft.continue` | Wide button: draft, appointment | Continue record | **Continue record** (stays) | Continuar registro | **Continuar registro** (stays) | Drawn on the approved board |
| `visitForm.navTitle` | Title of the form | Register visit | **Register** | Registrar atendimento | **Registrar** | The approved board; the line under it names the client and the service |

## Titles

| Key | Where | English today | English | pt-BR today | pt-BR | Why |
|---|---|---|---|---|---|---|
| `home.toSort.record` | Home, one line | Record to finish | **Record to finish** (stays) | Registro para terminar | **Registro para terminar** (stays) | The approved board; covers "nothing written" and "draft" |
| `home.toSort.records` | Home, several | Records to finish | **Records to finish** (stays) | Registros para terminar | **Registros para terminar** (stays) | Same |
| `alerts.section.records` | Section in Alerts | Records to complete | **Records to finish** | Registros para completar | **Registros para terminar** | Home's line opens this section: same words |
| `notification.recordsToWrite.title` | Push | Records to complete | **Records to finish** | Registros para completar | **Registros para terminar** | Same list |
| `notificationSettings.recordsToWrite` | Notifications | Records to complete | **Records to finish** | Registros para completar | **Registros para terminar** | Names that push |
| `alerts.records.unwritten.title` | Alerts card, nothing written | Visit not written down | **Visit with no record** | Atendimento sem registro | **Atendimento sem registro** (stays) | Says what is missing |
| `clientRecord.pending.title` | History, nothing written | Record pending | **Visit with no record** | Registro pendente | **Atendimento sem registro** | Same state, same words |
| `alerts.records.draft.title` | Alerts card, draft | Draft to finish | **Draft to finish** (stays) | Rascunho para concluir | **Rascunho para terminar** | "Concluir" is for marking an appointment done |
| `appointment.register.message` | Question after Completed | Until you do, it shows as pending in the client's record. | **Until you do, it shows as a visit with no record.** | Enquanto isso, ele aparece como pendente na ficha do cliente. | **Enquanto isso, ele aparece como atendimento sem registro.** | Quotes the new title |
| `incident.followUp.pending` | Chip on a reaction | To follow up | **To follow up** (stays) | Para acompanhar | **Para acompanhar** (stays) | Another thing: not a record |

## Neighbors that must stay different

| Key | English | pt-BR | Means |
|---|---|---|---|
| `toClose.title` | Visits to close | Atendimentos para encerrar | Choose Completed, No-show or Cancel |
| `home.today.unfinished` | Left for later | O que ficou para depois | Steps she left with Finish later (changed 2026-12-04) |

## When it is applied

- `beforeVisit.noteThatDay` shows a pencil in `AppointmentBeforeVisitSection`. It starts a record, so D167 asks for `Icon.register`.
- Update the Swift `defaultValue` of `notification.recordsToWrite.title` and `DESIGN.md` ("Records to complete").
- The translator must choose one verb: fr says Noter and Enregistrer, de says erfassen and eintragen.
