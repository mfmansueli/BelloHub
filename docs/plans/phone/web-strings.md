# Web texts of the phone work (W1 to W3)

> **Reviewed by the copywriter on 2026-12-04.** The final words are in the string files, not here. Where this draft and the files differ, the files win.

Drafts in all 14 localizations, for the copywriter and the translator. English is the master; es-419 and en-GB were derived with `scripts/derive-locales.py`. Checked: no override of es-419 or en-GB touches these keys.

## New

| Key | English | Where |
|---|---|---|
| `phone.country.button` | Country: {country}, {code} | Country control, spoken name |
| `phone.country.code` | Country code {code}. Choose the country. | Country control, spoken name when the code is not the chosen country's |
| `phone.country.none` | Choose the country | Country control, spoken name with no country |
| `phone.err.empty` | Enter the phone number. | Error under the field |
| `phone.err.extra` | Type only the number, with no extension or other text. | Error under the field |
| `phone.err.incomplete` | The number is not complete. | Error under the field |
| `phone.err.kind` | This kind of number cannot be used here. Use a mobile or landline number. | Error under the field |
| `phone.err.noCountry` | Choose the country of this number. | Error under the field |
| `phone.err.notUsed` | This number is not used in {country}. Check it. | Error under the field |
| `phone.err.notUsedAny` | This number is not in use. Check it. | Error under the field |
| `phone.err.prefix` | Start the number with + and the country code. | Error under the field |
| `phone.err.tooLong` | The number is too long. | Error under the field |
| `phone.err.unavailable` | The number could not be checked. Check your connection and try again. | Error under the field |
| `phone.err.unknownCode` | This country code does not exist. Check the number after the +. | Error under the field |
| `phone.hint` | Example for {country}: {example} | Under the field |
| `phone.hint.area` | With the area code. Example for {country}: {example} | Under the field: Argentina, Brazil, Canada, Mexico, United States |
| `phone.search` | Country or code | Country list, search field label |
| `phone.search.none` | No country found. | Country list, nothing found |
| `info.licenses.lead` | This site uses the work of other people. Here are their licenses, in English. | License page, first line |
| `info.link.licenses` | Licenses | License page title and its link |
| `phone.country.ownCode` | The number starts with {code}. Delete this code to choose another country. | Under the field, when she picks a country but the number has its own code (4 December 2026) |

Placeholders: `{country}` is the country's name from the browser, `{code}` is "+55", `{example}` is a number formatted for that country. Errors never show the number.

## Kept, used in one more place

| Key | English | Where |
|---|---|---|
| `bk5.phoneCountry` | Country | Title of the country list (was the name of the old picker) |
| `bk5.err.phoneMismatch` | The phone numbers do not match. | Every confirmation, also "Will you be there?" |
| `cl10.leave.*` | (unchanged) | Also asked when Back would lose a data request |
| `cl10.ended.*`, `cl4.notActive.*`, `state.expired.*` | (unchanged) | Also when the check-in's link ends while she writes |

## Removed

| Key | Why |
|---|---|
| `bk5.err.phone` | Replaced by one text per problem; its es-419 override was removed too |
| `bk9.attend.err.phoneMismatch` | The same words as `bk5.err.phoneMismatch` |
