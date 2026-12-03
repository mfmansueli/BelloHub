# Home (D162): strings for the copywriter and the translator

> **Reviewed by the copywriter on 2026-12-04.** The final words are in the string files, not here. Where this draft and the files differ, the files win.

Drafts, in all the localizations, in `Config/Locale/strings/flow-home.json`. English is the master. es-419 and en-GB are
derived.

## New keys

### `home.toSort.title`

Home: title of the one list of everything that waits for her (requests, visits to close, a record, reminders, answers, people to write to). Also the title of the screen See all opens.

- en: To sort out
- pt-BR: Para resolver
- pt-PT: Para resolver
- es-MX: Por resolver
- es: Por resolver
- it: Da sistemare
- fr: À régler
- de: Zu erledigen
- tr: Yapılacaklar
- id: Perlu diurus
- hi: निपटाने के लिए
- ar: بحاجة إلى إجراء

### `home.toSort.visitToClose`

Home, To sort out: the line of the one past visit still marked as booked. Under it, the client and the day. A tap opens Completed, No-show and Cancel in place.

- en: Visit to close
- pt-BR: Atendimento para encerrar
- pt-PT: Atendimento por fechar
- es-MX: Cita por cerrar
- es: Cita por cerrar
- it: Appuntamento da chiudere
- fr: Rendez-vous à clôturer
- de: Termin abzuschließen
- tr: Kapatılacak randevu
- id: Kunjungan yang perlu ditutup
- hi: बंद करने के लिए विज़िट
- ar: زيارة بانتظار الإغلاق

### `home.toSort.record`

Home, To sort out: the line of the one record with nothing written or left as a draft. Under it, the client and the service. Opens the form.

- en: Record to finish
- pt-BR: Registro para terminar
- pt-PT: Registo por terminar
- es-MX: Registro por terminar
- es: Registro por terminar
- it: Scheda da completare
- fr: Fiche à terminer
- de: Eintrag abzuschließen
- tr: Tamamlanacak kayıt
- id: Catatan yang perlu diselesaikan
- hi: पूरा करने के लिए रिकॉर्ड
- ar: سجل بانتظار الإكمال

### `home.toSort.records`

Home, To sort out: line for several records with nothing written or left as drafts. A count is shown beside it. Opens Alerts.

- en: Records to finish
- pt-BR: Registros para terminar
- pt-PT: Registos por terminar
- es-MX: Registros por terminar
- es: Registros por terminar
- it: Schede da completare
- fr: Fiches à terminer
- de: Einträge abzuschließen
- tr: Tamamlanacak kayıtlar
- id: Catatan yang perlu diselesaikan
- hi: पूरा करने के लिए रिकॉर्ड
- ar: سجلات بانتظار الإكمال

### `home.toSort.answers`

Home, To sort out: answers and health forms clients sent that she has not seen. A count is shown beside it. One client opens her record; several open Clients on To see.

- en: Answers to see
- pt-BR: Respostas para ver
- pt-PT: Respostas por ver
- es-MX: Respuestas por ver
- es: Respuestas por ver
- it: Risposte da vedere
- fr: Réponses à voir
- de: Antworten anzusehen
- tr: Görülecek yanıtlar
- id: Jawaban yang perlu dilihat
- hi: देखने के लिए जवाब
- ar: إجابات بانتظار الاطلاع

### `home.next.tomorrow`

Home card: the next visit is tomorrow. %@ is the weekday alone, e.g. 'Friday'.

- en: Tomorrow, %@
- pt-BR: Amanhã, %@
- pt-PT: Amanhã, %@
- es-MX: Mañana, %@
- es: Mañana, %@
- it: Domani, %@
- fr: Demain, %@
- de: Morgen, %@
- tr: Yarın, %@
- id: Besok, %@
- hi: कल, %@
- ar: غدًا، %@

### `home.next.until`

Home card: chip while the visit is under way. %@ is the time it ends, e.g. '17:30'.

- en: until %@
- pt-BR: até %@
- pt-PT: até %@
- es-MX: fin: %@
- es: fin: %@
- it: fino alle %@
- fr: jusqu'à %@
- de: bis %@
- tr: bitiş: %@
- id: sampai %@
- hi: %@ तक
- ar: حتى %@

### `home.action.late`

Home: word under the round button that tells the client she is running late. One word, as short as possible.

- en: Late
- pt-BR: Atraso
- pt-PT: Atraso
- es-MX: Retraso
- es: Retraso
- it: Ritardo
- fr: Retard
- de: Verspätet
- tr: Gecikme
- id: Telat
- hi: देरी
- ar: تأخير

### `home.week.openSlots`

Home, the week row: how many open times the week still has. %lld is the count.

- en: %lld open slot / %lld open slots
- pt-BR: %lld horário livre / %lld horários livres
- pt-PT: %lld horário livre / %lld horários livres
- es-MX: %lld horario libre / %lld horarios libres
- es: %lld hora libre / %lld horas libres
- it: %lld orario libero / %lld orari liberi
- fr: %lld créneau libre / %lld créneaux libres
- de: %lld freie Zeit / %lld freie Zeiten
- tr: %lld boş saat
- id: %lld slot kosong
- hi: %lld खाली स्लॉट / %lld खाली स्लॉट
- ar: الأوقات المتاحة: %lld

### `home.next.lastTime`

Home card, ten minutes before a visit: title over what was written on the client's last visit.

- en: Last time
- pt-BR: Última vez
- pt-PT: Última vez
- es-MX: Última vez
- es: Última vez
- it: Ultima volta
- fr: Dernière fois
- de: Letztes Mal
- tr: Son sefer
- id: Terakhir kali
- hi: पिछली बार
- ar: آخر مرة

To check with care:

- `home.action.late` and the two words it stands beside (`clientRecord.action.book`, `clientRecord.action.register`,
  `home.next.open`) are one word each under a 54 pt circle, four on a line. German "Verspätet" is the longest.
- `home.next.tomorrow` takes the weekday alone. `home.next.until` takes a time; the string check allows no article before
  a time in Spanish, so it says "fin: 17:30" there, and it is "até %@" in Portuguese.
- `home.toSort.visitToClose` and `home.toSort.record` are titles with the person under them.

## Keys with the same words in a new place

| Key | Where now |
|---|---|
| `home.today.requests`, `home.today.waitlist`, `home.today.reminders`, `home.today.unfinished` | Lines of To sort out, without their second line. Two or three lines long in some languages: a shorter form would fit better |
| `toClose.title`, `home.reachOut.title`, `followUpQueue.filter.birthdays` | Lines of To sort out |
| `home.quick.newAppointment`, `home.quick.registerVisit`, `home.next.runningLate` | VoiceOver hints of Book, Register and Late |
| `clients.badge.new` | Quiet words under the service on the line of today ("New" in English says little there: "First visit"?) |
| `home.seeAll` | In the header of To sort out; last row of the line of today |

## The canvas says it shorter

The canvas of "To contact" writes "Tomorrow, 17:14 · Facial" under a name. The app keeps its sentence
(`followUpQueue.reason.*`): shorter words are the copywriter's choice. The same for `followUpQueue.footer`, and for the page
offer while it goes online and after it failed (`home.pageOffline.*`).

## Keys removed (no screen uses them)

`home.today.title`, `home.today.waitlist.subtitle`, `home.records.title`, `home.records.seeAll`,
`beforeVisit.lastTime.words` (its words, without the colon, are now `home.next.lastTime`)
