# Onboarding services: texts to review

The copywriter reviewed every text below: the English and the meaning of each language. The translator's native pass
comes next. No native person has reviewed them.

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
- Reviewed by the copywriter for meaning, waiting for the translator (`needs_review`): all other names.
- Please check first: the `regional` and `sharedNames` lists, because they change by country or by the professions chosen.

## Points to decide

- **Pop-up message.** The prototype names the country ("Suggestions updated for the United States..."). The app's message does not, because a test allows only numbers in these messages. The line under the title names the country.
