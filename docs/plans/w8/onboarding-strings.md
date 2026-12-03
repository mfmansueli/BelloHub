# Onboarding services: texts to review

The copywriter agent reviewed every text below: the English and the meaning of each language. The translator agent then
went through the fourteen languages (LANG-32, docs/07 section 4.12). No native person has reviewed them.

Where they live: `Config/Locale/strings/w8-onboarding.json` (es-419 and en-GB are derived by the script).

## New texts

| Key | English | Brazilian Portuguese |
|---|---|---|
| `onb.services.title` | Your services | Seus serviços |
| `onb.services.subtitle %@` | Suggestions for %@. Choose and edit yours. | Sugestões para %@. Escolha e mude à vontade. |
| `onb.services.chosen %lld` | {"one":"%lld chosen","other":"%lld chosen"} | {"one":"%lld escolhido","other":"%lld escolhidos"} |
| `onb.services.needOne` | Choose at least one service. | Escolha pelo menos um serviço. |
| `onb.services.editLabel %@` | Edit %@ | Editar %@ |
| `onb.services.updatedDropped %1$@ %2$@` | Suggestions updated for %1$@. No longer in the list: %2$@. | Sugestões atualizadas para %1$@. Agora fora da lista: %2$@. |
| `onb.service.save` | Save | Salvar |
| `onb.service.restore` | Restore suggestion | Voltar à sugestão |
| `onb.service.remove` | Remove service | Remover serviço |
| `toast.onboarding.suggestionsUpdated` | Suggestions updated. What you added or edited stays. | Sugestões atualizadas. O que você criou ou editou continua. |

## Country names inside a sentence

24 new keys, `regionPhrase.<country>`: the country with its article where the language uses one ("the United States", "os Estados Unidos"). They fill the line under the title. Please check the article and case in each language.

## Changed text

| Key | Where | English now |
|---|---|---|
| `profession.subtitle` | Account, Profession | Changes what the record suggests, not your services. |
| `quickReplies.word.link` (new) | Quick replies, the word in braces | Link (was "Your link") |

## Removed texts

The seven `onb.firstService.*` keys, `onb.services.removeHint` and `onb.services.addCustom`. No screen uses them.

## Service names

93 service names in each of 14 files, `BelloHub/Resources/Services/service-names-<localization>.json`.

- Already signed by the copywriter: the English names of the United States boards and the Portuguese names of the Brazil boards.
- Reviewed by the copywriter and the translator agents, still `needs_review`: all other names.
- Check first, if a native person reads them: the list in "Doubtful" below.

## Doubtful

- **India:** the clean-up is the service Indian salons really sell. It is not the express facial, so it needs its own
  service in India's list. Until then both languages say express facial.
- **Arabic:** *حلاقة الشعر* for the barber's haircut (only when hair and barber are both chosen). Clear at a barber's, but
  it can also read as a close shave.
- **French and German:** *Drainage lymphatique* and *Lymphdrainage* are the words on price lists, and also the names of
  medical care there.
- **Mexico:** the nail fill is *Relleno* in the service and *Mantenimiento* in the record's quick answers.
- **Argentina and Chile:** *Service de pestañas clásicas* and *Mantención de pestañas clásicas*.

## Points to decide

- **Pop-up message.** The prototype names the country ("Suggestions updated for the United States..."). The app's message does not, because a test allows only numbers in these messages. The line under the title names the country.
