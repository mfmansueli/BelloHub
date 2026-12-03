# One word for each thing: registering a visit (copywriter, 2026-12-04)

Decided here, **applied on 2026-12-04** in all fourteen localizations. No key was renamed.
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

## The verb in each language (translator, 2026-12-04, LANG-42)

**Applied.** One verb for each meaning. es-419 and en-GB are derived.

| Meaning | pt-BR | pt-PT | es-MX, es | it | fr | de | tr | id | hi | ar |
|---|---|---|---|---|---|---|---|---|---|---|
| Register a visit | registrar | registar | registrar | registra | **enregistrer** | **erfassen** | kaydet | catat | दर्ज करें | تسجيل |
| Log a reaction | anotar | anotar | anotar | annota | noter | festhalten | kaydet | catat | दर्ज करें | تسجيل |
| Fill in a field | preencher | preencher | completar (es-MX), rellenar (es) | compila | remplir | ausfüllen, eintragen | doldur | isi | भरें | ملء |
| Continue a draft | continuar | continuar | continuar | continua | continuer | fortsetzen | devam et | lanjutkan | जारी रखें | متابعة |

- fr: *Noter* on a round button beside a client's name reads as "rate". It stays for a reaction and a note.
- de: *eintragen* is for a value in a field or a booking made by hand. The visit is *erfasst*.
- it, fr, tr, id, ar: the lone verb has another meaning (record a sound, save, note, sign up), so **the form's title keeps the noun**. de and
  hi keep it too. Only en, pt and es use the lone verb there, as on the approved board.

### The words, when it is applied

| Keys | pt-PT | es-MX, es | it | fr | de | tr | id | hi | ar |
|---|---|---|---|---|---|---|---|---|---|
| `clientRecord.action.register`, `home.records.register`, `clientRecord.pending.fill` | Registar | Registrar | Registra | Enregistrer | Erfassen | Kaydet | Catat | दर्ज करें | تسجيل |
| `clientRecord.register`, `home.quick.registerVisit` (stay) | Registar atendimento | Registrar visita | Registra visita | Enregistrer une visite | Besuch erfassen | Ziyareti kaydet | Catat kunjungan | विज़िट दर्ज करें | تسجيل زيارة |
| `visitForm.navTitle` | Registar | Registrar | Registra visita | Enregistrer la visite | Besuch erfassen | Ziyareti kaydet | Catat kunjungan | विज़िट दर्ज करें | تسجيل الزيارة |
| `beforeVisit.noteThatDay` | Registar esse atendimento | Registrar esa visita | Registra quella visita | Enregistrer cette visite | Diesen Besuch erfassen | O ziyareti kaydet | Catat kunjungan itu | वह विज़िट दर्ज करें | تسجيل تلك الزيارة |
| `appointment.register.now` (stays) | Registar agora | Registrar ahora | Registra ora | Enregistrer maintenant | Jetzt erfassen | Şimdi kaydet | Catat sekarang | अभी दर्ज करें | التسجيل الآن |
| `home.records.continue` (only de changes) | Continuar | Continuar | Continua | Continuer | Fortsetzen | Devam et | Lanjutkan | जारी रखें | متابعة |
| `visitDetail.draft.continue` (stays) | Continuar registo | Continuar registro | Continua la scheda trattamento | Continuer la fiche | Eintrag fortsetzen | Kayda devam et | Lanjutkan catatan | रिकॉर्ड जारी रखें | متابعة السجل |
| `home.toSort.record` (done) | Registo por terminar | Registro por terminar | Scheda trattamento da finire | Fiche à terminer | Unfertiger Eintrag | Tamamlanacak kayıt | Catatan yang perlu diselesaikan | अधूरा रिकॉर्ड | سجل جلسة غير مكتمل |
| `home.toSort.records` (done), `alerts.section.records`, `notification.recordsToWrite.title`, `notificationSettings.recordsToWrite` | Registos por terminar | Registros por terminar | Schede trattamento da finire | Fiches à terminer | Unfertige Einträge | Tamamlanacak kayıtlar | Catatan yang perlu diselesaikan | अधूरे रिकॉर्ड | سجلات جلسات غير مكتملة |
| `alerts.records.unwritten.title`, `clientRecord.pending.title` | Atendimento sem registo | Visita sin registro | Visita senza scheda trattamento | Visite sans fiche | Besuch ohne Eintrag | Kaydı olmayan ziyaret | Kunjungan tanpa catatan | बिना रिकॉर्ड की विज़िट | زيارة دون سجل |
| `alerts.records.draft.title` | Rascunho por terminar | Borrador por terminar | Bozza da finire | Brouillon à terminer | Unfertiger Entwurf | Tamamlanacak taslak | Draf yang perlu diselesaikan | अधूरा ड्राफ़्ट | مسودة غير مكتملة |
| `appointment.register.message` | Até lá, aparece como atendimento sem registo. | Mientras tanto, aparece como visita sin registro. | Fino ad allora compare come visita senza scheda trattamento. | D’ici là, elle apparaît comme visite sans fiche. | Bis dahin erscheint er als Besuch ohne Eintrag. | Kaydedene kadar kaydı olmayan ziyaret olarak görünür. | Sebelum dicatat, tampil sebagai kunjungan tanpa catatan. | दर्ज करने तक यह बिना रिकॉर्ड की विज़िट के रूप में दिखेगी। | حتى تسجيلها، تظهر كزيارة دون سجل. |

Same change, one language only:

| Key | Language | Today | New |
|---|---|---|---|
| `recordField.place.visit.line` | de | Erscheint beim Eintragen und im Verlauf. | Erscheint beim Erfassen und im Verlauf. |
| `visitService.footnote` | de | Eingetragene Besuche behalten ihren Namen. | Erfasste Besuche behalten ihren Namen. |
| `sessionPlan.stop.confirm.message` | de | beim Buchen oder Eintragen eines Besuchs | beim Buchen oder Erfassen eines Besuchs |
| `sessionPlan.ended.message` | de | nicht beim Buchen oder Eintragen eines Besuchs | nicht beim Buchen oder Erfassen eines Besuchs |
| `notification.closeDay.body` | de | abzuschließen oder einzutragen | abzuschließen oder zu erfassen |
| `clientRecord.unlinked.message` | fr | Enregistrées avant que leur visite soit saisie. | Ajoutées avant l’enregistrement de leur visite. |
| `visitDay.intro` | fr | le jour où vous l’avez notée | le jour où vous l’avez enregistrée |

## Applied on 2026-12-04, with

- `beforeVisit.noteThatDay` had a pencil in `AppointmentBeforeVisitSection`. It starts a record, so it is `Icon.register` now (D167).
- The Swift `defaultValue` of `notification.recordsToWrite.title` and `notification.closeDay.body`, and `DESIGN.md`.
- `clientRecord.visit.writtenOn` follows the verb too (LANG-44): en *Registered %@ · visit day not noted*; pt-BR already did.
- The same verb in the listed sentences: en *register* (was *record*) in four of them, fr *enregistrer* in
  `notification.closeDay.body`, it and de *registrata / erfasst* in `visitDay.intro`.
- The verbs are chosen above (LANG-42). fr *Enregistrer* (11 letters) replaces *Noter* under a 54 pt circle: run the `RoundActionRow` snapshots.
- `check-strings.py` fails on the old verbs of pt, fr and de in the visit keys (`VISIT_VERB_KEYS`).
