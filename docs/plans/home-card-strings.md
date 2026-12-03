# Home (D162): strings for the copywriter and the translator

Drafts, in all the localizations, in `Config/Locale/strings/flow-home.json`. English is the master. es-419 and en-GB are
derived.

## New keys

| Key | | English | pt-BR | Where |
|---|---|---|---|---|
| `home.toSort.title` | new | To sort out | Para resolver | Home: title of the one list of everything that waits for her (requests, visits to close, a record, reminders, answers, people to write to) |
| `home.toSort.visitToClose` | new | Visit to close | Atendimento para encerrar | Home, To sort out: the line of the one past visit still marked as booked |
| `home.toSort.record` | new | Record to finish | Registro para terminar | Home, To sort out: the line of the one record with nothing written or left as a draft |
| `home.toSort.records` | new | Records to finish | Registros para terminar | Home, To sort out: line for several records with nothing written or left as drafts |
| `home.toSort.answers` | new | Answers to see | Respostas para ver | Home, To sort out: answers and health forms clients sent that she has not seen |
| `home.next.tomorrow` | new | Tomorrow, %@ | Amanhã, %@ | Home card: the next visit is tomorrow |
| `home.next.until` | new | until %@ | até %@ | Home card: chip while the visit is under way |
| `home.action.late` | new | Late | Atraso | Home: word under the round button that tells the client she is running late |
| `home.week.openSlots` | new | %lld open slot / %lld open slots | %lld horário livre / %lld horários livres | Home, the week row: how many open times the week still has |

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

## Keys removed (no screen uses them)

`home.today.title`, `home.today.waitlist.subtitle`, `home.records.title`, `home.records.seeAll`
