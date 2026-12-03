# App words of the phone field (slices I3, I5, I6)

> **Reviewed by the copywriter on 2026-12-04.** The final words are in the string files, not here. Where this draft and the files differ, the files win.

Drafts in 12 languages, in Config/Locale/strings/phone.json. es-419 and en-GB are derived.
The copywriter and the translator review them later. No number is ever quoted.

## New keys

| Key | Where it shows | English draft |
|---|---|---|
| phone.country.title | Phone field: the country list's title, and the country control when no country is chosen. | Country |
| phone.country.none | Phone field, VoiceOver: the country control has no country yet. | No country chosen |
| phone.prompt.example | Phone field, when empty: an example number of the country. The argument is the number. | Example: %@ |
| phone.error.incomplete | Phone field: digits are missing. | This number isn't complete. |
| phone.error.incompleteAreaCode | Phone field, Brazilian numbers: digits are missing, often the area code (DDD). | This number isn't complete. Include the area code (DDD). |
| phone.error.tooLong | Phone field: too many digits. | This number is too long. |
| phone.error.unknownCode | Phone field: the number's country code is of no country. | We don't know this country code. |
| phone.error.noCountry | Phone field: no country is chosen beside the number. | Choose the country of this number. |
| phone.error.startWithPlus | Phone field: the start of the number can mean two things (00, carrier code, own country code). | Start with + and the country code. |
| phone.error.extraText | Phone field: there is an extension, letters or a second number in the text. | Type only the number, with no extension or other text. |
| phone.error.notUsedIn | Phone field: the country beside the number has no such number. The argument is the country. | This number isn't used in %@. |
| phone.error.notUsed | Phone field: no country uses such a number. | Check this number. It isn't in use. |
| phone.error.notAContact | Phone field: an emergency, premium or other number that is not a person's. | This kind of number can't be a contact. |
| phone.error.notChecked | Phone field: the app could not check the number (nothing is wrong with the number). | Couldn't check the number. Try again. |
| help.licenses.title | Help: row and screen with the license texts of the software the app uses. | Software licenses |

## New key of the review fixes (4 December 2026)

| Key | Where it shows | English draft |
|---|---|---|
| phone.country.ownCode | Under the phone field when she picks a country but the number has its own code. | The number starts with %@. Delete this code to choose another country. |

## New keys of the import (slice I4)

| Key | Where it shows | English draft |
|---|---|---|
| import.issue.phoneExtraText | Import, why a row or contact is skipped: its phone has an extension, a pause or other text. | The phone has an extension or other text |
| import.issue.phoneSpreadsheet | Import, why a row is skipped: the spreadsheet changed the phone (5.51E+12 or 11987654321.0). | The spreadsheet changed this phone. Set the column to text. |
| import.issue.phoneNotChecked | Import, why a row is skipped: the app could not check the phone. | Couldn't check the phone. Try again. |

Slice I2 has no new words.

## Keys taken out

| Key | Why |
|---|---|
| onb.signIn.error.phoneShort | Replaced by phone.error.incomplete |
| clientForm.phone.prompt | The empty field shows an example number of the country |

## Keys that stay but need a look

| Key | Why |
|---|---|
| clientForm.confirmPhone.prompt | Says "mobile number", but a fixed line is fine |
| clientForm.phone.mismatch | Says "WhatsApp numbers" |
| onb.signIn.countryCode | Now also the VoiceOver name of the country control of every phone field |
| onb.signIn.error.phone | Only the hidden phone sign-in says it, when the server refuses the number |

## Questions for the translator

- phone.error.notUsedIn puts the country after a colon where the article would change with the country.
- phone.error.incompleteAreaCode shows only for a Brazilian number, in every language.
