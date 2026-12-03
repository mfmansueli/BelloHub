# How to call the telephone engine

For I1 (iPhone), S1 (server) and W1 (web). The rules are in plan.md; sizes and times are in engine.md section 12.
Never edit a generated file. Change web/phone-engine, then run `scripts/sync-phone-engine.sh` and commit.

## Rules for everyone

- Every call answers at once and never throws.
- Text positions are UTF-16 units: NSString positions on the iPhone, normal string positions in JavaScript.
- `country` is a two-letter code in capitals, or null. Any other value counts as null.
- `purpose` is `client` or `business`.
- The displayed text has no hidden direction marks. The screen adds them, and the engine ignores them in input.
- Never log the text, the number or the answer.

## Functions

| Function | Answer |
|---|---|
| parse(text, country, purpose) | `{ok:true, e164, country, metadataCountry, callingCode, kind, national, international}` or `{ok:false, reason, callingCode?}` |
| same(aText, aCountry, bText, bCountry, purpose) | `same`, `different`, `unreadableFirst`, `unreadableSecond`; on the web also `needsData` |
| format(e164) | `{country, callingCode, national, international, needsData}` or null |
| edit(...) | `{text, start, end, country, chosen, isInternational, callingCode, needsData}` |
| countries() | `[{country, callingCode}]`, 245, sorted by country |
| example(country, line) | national text or null; line is `mobile` or `fixed` |
| isCanonical(text) | true or false: the shape of a stored number |
| versions() | `{engine, metadata, rules}` |

- kind: fixed, mobile, fixedOrMobile, voip, personal, business.
- reason: empty, incomplete, tooShort, tooLong, inputTooLong, unsupportedText, extension, multiplePlus, multipleNumbers, unknownCallingCode, nonGeographic, noCountry, ambiguousPrefix, invalidForCountry, notAContactType, needsData, engineUnavailable.
- `needsData` never happens on the iPhone: all data is loaded.

## edit

Input: text, start, end (the selection before the key), replacement, action, country, chosen, suggested (a country or null).

- suggested is where an empty field starts. A field left with no country by a shared code ("+1") goes back to it when the plus is deleted.
- A complete foreign number after 00 or 011 becomes "+..." (paste and autofill: the code moves to the control). The control shows the country of the number that is saved.
- Parse: digits in brackets late in the text are an extension ("030 123456 (9)"), and are refused.

- action: insert, backspace, deleteForward, paste, autofill, cut, replaceAll.
- backspace and deleteForward with an empty selection: the engine finds the digit to remove. Give the caret, not the range iOS proposes.
- cut: give the selection; replacement is ignored.
- replaceAll: replacement is the whole new text, and start and end are the caret inside it.
- After a country change by hand: call it with insert, an empty replacement, the new country and chosen true.
- Put back text and caret exactly as answered. start equals end.
- A text the engine cannot read stays as it is. Nothing is deleted.
- callingCode is what the control shows; null means it shows none.

## iPhone (I1)

Files in the app bundle (flat): `phone-engine.js.txt`, `phone-data.json`, `phone-licenses.txt`.

1. Create one JSContext and keep it. Use it from one actor only.
2. `context.evaluateScript(engineText)`. It makes one global, `BelloPhone`.
3. `BelloPhone.load(dataText)` answers the versions as JSON text, or null when the files do not match.
4. Call with `invokeMethod`. Arguments are plain values in the order of the table; null is NSNull.
   edit is `BelloPhone.edit(text, start, end, replacement, action, country, chosen, suggested)`.
5. parse, format, edit, countries and versions answer JSON text. same and example answer plain text. isCanonical answers a Bool. format and example answer null when there is nothing.
6. Before load, or when a file is missing: parse answers the reason engineUnavailable; the others answer null, and isCanonical answers false. Show the text, never block.

Tried on the Mac in a Swift program with exactly these calls. Not tried on an iPhone.

`PhoneCallingCodes.geographic` and `.nonGeographic` (BelloHub/Models/Phone/PhoneCallingCodes.swift) are for links and stored numbers without the engine. A stored number is: plus, an assigned code (both lists), 7 to 15 ASCII digits, the first not 0.

Tests: BelloHubTests/Resources/Phone/phone-fixtures.json. Licenses screen (I6): phone-licenses.txt.

## Web (W1)

Lazy import, only on screens with a phone field:

```ts
const [{ createEngine }, { PHONE_INDEX, PHONE_DATA_PATH }] = await Promise.all([
  import('../../phone-engine/src/engine'),
  import('../../phone-engine/generated/phoneIndex.generated'),
]);
const engine = createEngine(PHONE_INDEX);
const answer = await fetch(`${PHONE_DATA_PATH}55.json`);
engine.addData('55', await answer.json());
```

- Data files: web/public/phone/9.0.44-2/CODE.json. Load the code of the default country together with the engine.
- **A missing file answers 200 with index.html**, because of the catch-all rewrite in web/hosting.json. Check the content type, or that `version` is a number, before addData.
- The folder name has the versions, so a file never changes. Ask the coordinator for a long cache header for `/phone/**` in web/hosting.json and firebase/firebase.json. Without it they use no-cache and still work.
- Keep each loaded code in memory. engine.hasData(code) tells what is there.
- parse: reason needsData with callingCode. Load that code and parse again. A 00 text can ask twice.
- edit: needsData is a code, and the text came back without a mask. Load it, then call edit again: replaceAll for a paste or autofill (same text and caret), insert with an empty replacement for typing.
- same: needsData. Call parse on both texts to learn the codes, load them, ask again.
- format without data groups by three and gives the code in needsData.
- Links and lists do not need the engine: `hasCanonicalShape` (phone-engine/src/canonical.ts) with the two lists in phone-engine/generated/callingCodes.generated.ts. `callingCodeOf` gives the code of a stored number.
- countries() needs no data. example() needs the data of its country.
- When the engine or a file does not load: keep the typed text with no mask. The server decides.
- Licenses page: /phone/licenses.txt.

## Server (S1)

- firebase/functions/src/lib/callingCodes.generated.ts: `GEOGRAPHIC_CALLING_CODES`, `NON_GEOGRAPHIC_CALLING_CODES`, `CALLING_CODES_METADATA`. Shape only, no metadata.
- Fixtures: firebase/functions/test/fixtures/phone-fixtures.json. Use the rows with kind `structure`.

## Fixture rows

Each row has id, kind, purpose and metadata.

| kind | Fields |
|---|---|
| identity, plan | input, region, ok, then e164 and country (sometimes numberKind, national, international), or reason. No reason: any refusal is right |
| equal | a and b as [text, country], result |
| structure | value, ok (isCanonical) |
| asYouType | region and steps: [typed, shown]. The digits are typed one by one; shown is the field when typed is complete |
| editing | before, action, replacement, country, chosen, after, countryAfter, chosenAfter, isInternational, sometimes suggested. The bar marks the caret; two bars mark a selection. For replaceAll the bar in replacement is the caret |

The exact types are in web/phone-engine/fixtures/types.ts. identity rows must never change; plan rows may change with new metadata.
