# Register, Saved, the visit, the reaction: reviewed words (D163, delivery 1)

The words of every localization are in `Config/Locale/strings/w9-register.json`; English is the master. Reviewed by the
copywriter on 2026-12-04. No native person has read them (`needs_review`).

## Decided in the review

- **Never "answers" for what she wrote.** An answer is only what a client sends (LANG-08), so the link says what it does.
- **The round button that books the return** never reads as Back or as a refund: en *Rebook*; es, fr, hi and ar use the verb to book; tr and
  id use their Book button's word. pt *Retorno* / *Regresso*, es-MX *Regreso* and it *Ritorno* follow "Book return visit".
- **Return booked** uses the noun of "Book return visit" in each language.
- **Aftercare and Post** use the glossary's words: it *Indicazioni*, fr *Conseils*, de *Nachsorge*; es *Publicación*, fr *Publication*, de *Beitrag*.
- **Full is never *relleno* in Spanish** (it is also a filler): *completo*.
- **it** never has *dal* before a date (*dall'8*): *Ripetuto dalla visita: %@*.
- **ar** units are in the singular, so one word reads well after any number.
- **Native pass** (translator, 2026-12-04, LANG-45, docs/07 §4.15): pt-PT *anotar* a reaction; Needed to finalize has one wording; Write more in
  fr, de, tr and id; a unit after the number 1 has its own key.

## New or changed keys

| Key | English | pt-BR | Where |
|---|---|---|---|
| `options.all` | All options (%lld) | Todas as opções (%lld) | Link under a list of options that shows only the first ones; pushes the whole list. %lld is how many there are. |
| `productUnit.drops` | drops | gotas | Unit of a product's amount, after the number ("3 drops"), lower case, short. Written into the record. |
| `productUnit.drops.one` | drop | gota | The same unit after the number 1. |
| `productUnit.units.one` | unit | unidade | The same unit after the number 1. |
| `productUnit.grams` | g | g | Unit of a product's amount, after the number. |
| `productUnit.milliliters` | ml | ml | Unit of a product's amount, after the number. |
| `productUnit.units` | units | unidades | Unit of a product's amount, after the number ("2 units"), lower case, short. |
| `rememberAlways.all` | Remember something else | Lembrar outra coisa | Link under the one answer offered to remember; opens every other answer and her own words. |
| `rememberAlways.remember` | Remember | Lembrar | Small button that keeps one answer of the visit in "About" the client. One short verb. |
| `toast.visitForm.reactionFailed` | Visit saved, but not the reaction. Log it from the visit. | Atendimento salvo, mas a reação não. Anote pelo atendimento. | Toast after a visit was saved and the note about its reaction could not be. The visit itself is saved. |
| `toast.visitForm.repeated` | {"one": "%lld field repeated", "other": "%lld fields repeated"} | {"one": "%lld campo repetido", "other": "%lld campos repetidos"} | Toast after Repeat on the visit form, with Undo: how many fields were filled from the last visit. |
| `visitDetail.action.care` | Aftercare | Cuidados | Word under a round button: opens the aftercare message. One short noun. |
| `visitDetail.action.compare` | Compare | Comparar | Word under a round button: compares the before and the after photo. One short verb. |
| `visitDetail.action.post` | Post | Post | Word under a round button: makes a social post from the before and after. One short noun. |
| `visitDetail.action.return` | Rebook | Retorno | Word under a round button: books the next appointment. One short noun. |
| `visitDetail.chip.corrected` | Corrected %@ | Corrigido %@ | Chip on a visit changed after it was finalized. %@ is a relative day inside a sentence ("today", "2 days ago"). |
| `visitDetail.correct` | Correct | Corrigir | Link beside "What was done" on a saved visit: opens the correction. One short verb. |
| `visitForm.bar.allFilled` | All filled | Tudo preenchido | Bottom bar of the visit form, beside the count, when every field has something. Very short. |
| `visitForm.bar.count` | %lld of %lld filled | %lld de %lld preenchidos | VoiceOver for the ring of the visit form: how many fields have something, of how many. |
| `visitForm.bar.missing` | {"one": "%lld missing", "other": "%lld missing"} | {"one": "Falta %lld", "other": "Faltam %lld"} | Bottom bar of the visit form after Finalize, above the name of the first field: how many needed fields are still empty. |
| `visitForm.bar.next` | Next | Próximo | Bottom bar of the visit form, above the name of the next empty field, and Next above the keyboard of the writing page. |
| `visitForm.lastTime` | Last time: %@ | Da última vez: %@ | Offer in an empty field of the visit form. %@ is what she wrote in this field on the last visit. |
| `visitForm.lastTime.use` | Use | Usar | Button beside what the last visit says: fills this field with it. Very short. |
| `visitForm.menu` | More options | Mais opções | VoiceOver name of the ... button of the visit form. |
| `visitForm.menu.chooseRepeat` | Choose what to repeat | Escolher o que repetir | Menu of the visit form: opens the sheet where she ticks which parts of the last visit to repeat. |
| `visitForm.next.aftercare.opened` | Chat opened | Conversa aberta | Chip of the "Send aftercare" step once she opened the chat with the message. The app cannot know it was sent. |
| `visitForm.next.createPost.saved` | Saved | Salvo | Chip of the "Create post" step once the post was put in Photos. |
| `visitForm.next.day` | Pick a day | Escolher um dia | Option of Come back in: pick a day in the calendar. |
| `visitForm.next.done` | Done | Feito | Chip of a step after a visit that is done (reaction noted, reminder set). |
| `visitForm.next.serviceDefault` | This service: %@ | Este serviço: %@ | Offer in Come back in: the interval saved in the service. %@ is like 4 weeks. |
| `visitForm.product.amount` | Amount | Quantidade | Under a product used, before an amount is set: opens the units. |
| `visitForm.reaction.what` | What happened | O que aconteceu | Title above the words of a reaction in the visit form. |
| `visitForm.repeat.action` | Repeat | Repetir | Button that copies the last visit's answers into the empty fields. One short verb. |
| `visitForm.repeat.count` | {"one": "%lld field", "other": "%lld fields"} | {"one": "%lld campo", "other": "%lld campos"} | After the day of the last visit: how many fields Repeat would fill. |
| `visitForm.repeat.title` | Repeat the last visit? | Repetir o último? | Card at the top of the visit form: offers to copy the last visit. |
| `visitForm.row.close` | Closes the field | Fecha o campo | VoiceOver hint of an open field on the visit form. |
| `visitForm.row.hint` | Opens the field | Abre o campo | VoiceOver hint of a closed field on the visit form. |
| `visitForm.row.needed` | Needed to finalize | Necessário para finalizar | Under an empty field her template needs, after she tried to finalize. |
| `visitForm.row.new` | new | novo | Chip and gray line of a field she just made on the visit form. One word, lower case. |
| `visitForm.row.number` | A number | Um número | Gray line of an empty number field of the visit form. |
| `visitForm.row.repeated` | Repeated from %@ | Repetido de %@ | Under an answer that Repeat copied. %@ is the day of that visit, like 1 Dec. |
| `visitForm.row.write` | Write here | Escreva aqui | Gray line of an empty written field of the visit form: a touch opens the writing page. |
| `visitForm.saved.now` | What’s next | E agora | Title over the steps she may do after a visit is saved, such as booking the return. |
| `visitForm.saved.openShort` | Open | Abrir | Button beside Done on the saved visit: opens the visit. One short verb. |
| `visitForm.saved.returnBooked` | Return booked | Retorno agendado | Step after a visit, done: the client has a next appointment. The day and time are under it. |
| `visitForm.service.askDetail` | The fields change with the service. | Os campos mudam conforme o serviço. | Under Which service was it? on the visit form. |
| `visitForm.service.skip` | Continue without a service | Continuar sem serviço | Button under her services on the visit form: goes on with no service chosen. |
| `visitForm.write.more` | Write more | Escrever mais | Box under a list of options: opens the page where she writes in her own words. |
| `visitForm.write.previous` | Previous | Anterior | Above the keyboard of the writing page: the written field before this one. |
| `visitForm.write.private` | Only you see this | Só você vê | Under her own notes, and the gray line of the empty notes field. |
| `visitForm.write.prompt` | Write… | Escreva… | Placeholder of the writing page of a visit field. |

## Existing keys used in a new place, words unchanged

- `treatmentFlow.saved.aftercare.send`
- `visitForm.saved.bookingOpen`
- `incident.*` and `incidentDetail.*`: no word changed

## Keys removed (no screen uses them)

- `treatmentFlow.choice.count`
- `treatmentFlow.products.count`
- `visitDetail.complete`
- `visitDetail.draft.title`
- `visitDetail.group.next`
- `visitDetail.group.result`
- `visitDetail.photos.add`
- `visitForm.section.guidance`
- `visitForm.section.next`
- `visitForm.section.profession`
- `visitForm.section.result`
