# Onboarding services: rows, decisions, sources

Stream of docs/plans/prototype-to-app-2026-12.md. Boards: design/prototype/app/proposals/onboarding-2026-12 (15A to 15N,
15BR1 to 15BR9, 15US1 to 15US9). One row per board and per requirement (docs/plans/w8/requirements.json).

## Rows

| code | asks | kind | where | proof | status |
|---|---|---|---|---|---|
| 15A | Where you see clients, as today | keep |  |  | open |
| 15B | Country list: the country decides the suggestions | keep |  |  | open |
| 15C | Your profession, one or more, as today | keep |  |  | open |
| 15D | Your services: six suggestions, tap chooses, pencil edits name, time and price | change |  |  | open |
| 15E | Edit service: the new-service sheet filled in; Restore suggestion only after a change | new |  |  | open |
| 15F | New service sheet, as today | keep |  |  | open |
| 15G | Ready, with the number of services chosen | keep |  |  | open |
| 15H | None chosen: Continue off and a line says why | change |  |  | open |
| 15I | Three professions: a heading each; the same name twice gets another word | change |  |  | open |
| 15J | Edited service: her time and price on the row | change |  |  | open |
| 15K | Her own service on top; the pencil edits; delete is inside the sheet | change |  |  | open |
| 15L | Country changed: list changes, own and edited stay, prices cleared, toast | change |  |  | open |
| 15M | Your services in dark mode | change |  |  | open |
| 15N | Your services at the largest text | change |  |  | open |
| 15BR1 | Suggestions of esthetician in BR (pt-BR) | new |  |  | open |
| 15BR2 | Suggestions of hair in BR (pt-BR) | new |  |  | open |
| 15BR3 | Suggestions of lash in BR (pt-BR) | new |  |  | open |
| 15BR4 | Suggestions of nail in BR (pt-BR) | new |  |  | open |
| 15BR5 | Suggestions of makeup in BR (pt-BR) | new |  |  | open |
| 15BR6 | Suggestions of tattoo in BR (pt-BR) | new |  |  | open |
| 15BR7 | Suggestions of barber in BR (pt-BR) | new |  |  | open |
| 15BR8 | Suggestions of massage in BR (pt-BR) | new |  |  | open |
| 15BR9 | Suggestions of other in BR (pt-BR) | new |  |  | open |
| 15US1 | Suggestions of esthetician in US (en) | new |  |  | open |
| 15US2 | Suggestions of hair in US (en) | new |  |  | open |
| 15US3 | Suggestions of lash in US (en) | new |  |  | open |
| 15US4 | Suggestions of nail in US (en) | new |  |  | open |
| 15US5 | Suggestions of makeup in US (en) | new |  |  | open |
| 15US6 | Suggestions of tattoo in US (en) | new |  |  | open |
| 15US7 | Suggestions of barber in US (en) | new |  |  | open |
| 15US8 | Suggestions of massage in US (en) | new |  |  | open |
| 15US9 | Suggestions of other in US (en) | new |  |  | open |
| OO1 | Six editable suggestions for nine professions in 24 countries | rule |  |  | open |
| OO2 | Only onboarding suggestions and what shares them | rule |  |  | open |
| OO3 | Research date and honest wording about it | rule |  |  | open |
| OF1 | Suggestions follow the business country, not the app language | rule |  |  | open |
| OF2 | Same market equal in every language; markets may differ | rule |  |  | open |
| OF3 | Other has six | rule |  |  | open |
| OF4 | Suggestions, never created by themselves | rule |  |  | open |
| OF5 | Full, fill, removal and add-on stay apart | rule |  |  | open |
| OF6 | Root, full colour and highlights stay apart | rule |  |  | open |
| OF7 | Nail systems stay apart | rule |  |  | open |
| OF8 | Lash techniques stay apart | rule |  |  | open |
| OF9 | Makeup wording per market | rule |  |  | open |
| OF10 | PMU first touch-up and yearly refresh apart | rule |  |  | open |
| OF11 | Massage techniques apart, no couples default | rule |  |  | open |
| OF12 | Generic names, no claims | rule |  |  | open |
| OF13 | Regional wording (pt-PT, es, de-CH, en-GB) | rule |  |  | open |
| OF14 | No brow profession added | rule |  |  | open |
| OB1 | Concept, label and market kept apart | rule |  |  | open |
| OB2 | Every concept named in fourteen localizations | rule |  |  | open |
| OB3 | Saved services never change | rule |  |  | open |
| OB4 | Stable keys, aliases, no key used again | rule |  |  | open |
| OB5 | Other presets intact; no invented follow-up or photos | rule |  |  | open |
| OP1 | Audit and checklist | rule |  |  | open |
| OP2 | Smallest data contract | rule |  |  | open |
| OP3 | Catalog generated from the curated input | rule |  |  | open |
| OP4 | Wiring to the business country | rule |  |  | open |
| OP5 | Old drafts and region changes | rule |  |  | open |
| OP6 | Tests | rule |  |  | open |
| OP7 | Repository checks | rule |  |  | open |
| OP8 | Documentation | rule |  |  | open |
| OD1 | 1,296 entries | rule |  |  | open |
| OD2 | Fourteen localizations and 24 markets independent | rule |  |  | open |
| OD3 | Own services, drafts and several professions work | rule |  |  | open |
| OD4 | Names through the copy workflow, limits said | rule |  |  | open |
| OD5 | Provenance outside the product | rule |  |  | open |
| M1 | Data written by main opens intact | rule |  |  | open |
| M2 | Backup, merge and deletion cover new data | rule |  |  | open |
| M3 | No new data leaves the iPhone | rule |  |  | open |

## Decisions (D-row drafts, the coordinator numbers them)

- **D-ONB-1, suggestions by country.** The suggested services follow the business country (membership, order, minutes,
  preselected ones); the words follow the app language. 24 countries x 9 professions x 6 services. Data:
  `BelloHub/Resources/Services`.
- **D-ONB-2, one key per technique.** 153 research ids are 93 keys of ours. Keys that meant the same thing stay
  (`hair.cut`, `nail.gel`, `lash.lift`); a key whose meaning went away is retired and never used again.
  `makeup.social` is an alias of `makeup.event`.
- **D-ONB-3, follow-up and photos.** Only the services that existed before keep their follow-up weeks and photo
  reminder. Every new one starts with none and off. Aftercare stays off on suggestions, as today.
- **D-ONB-4, what starts chosen.** United States and Brazil: the signed lists of the prototype. Other countries, by the
  same reasoning: two basic services per profession, one for Tattoo/PMU and Other.
- **D-ONB-5, first service.** The list on screen is the order of the saved services: hers on top, then the suggestions in
  profession order. A draft from before keeps its first service first.
- **D-ONB-6, names that repeat.** Hair and Barber both offer a haircut. With both chosen, the barber row takes its own
  wording (`sharedNames`), never a sentence cut in pieces.
- **D-ONB-7, country changed.** What she created or edited stays with its name and time; prices go only when the currency
  changes. Suggestions nobody touched become the new country's preselected ones; touched picks stay when still offered,
  and a line on the step names the ones that no longer are.
- **D-ONB-8, profession turned off.** Its untouched picks go (toast with Undo); a suggestion she edited stays as her own
  service.
- **D-ONB-9, own services.** Newest on top. A tap switches one off without deleting it; delete is inside the sheet, with
  Undo and no question first.
- **D-ONB-10, wording of Account, Profession.** The line said it changes the suggested services; after the setup it does
  not (services are hers). The words now say what really changes.
- **D-ONB-11, the names of tests.** UI tests seed fixed services (Glow Facial, Deep Cleansing) that no longer come from
  the catalog, so a change of the catalog never breaks a hundred tests.
- **D-ONB-12, unknown country.** A draft whose country the catalog does not know reads the closest country by language,
  then the United States.

## Sources of the catalog

- Editorial snapshot of 30 November 2026, prepared outside this repository: menus of real providers in 24 countries,
  four or more per profession. It is a shortlist, not a ranking and not sales data. Nothing in the product says otherwise.
- The English and Brazilian names of the 15US and 15BR boards were signed by the copywriter
  (design/prototype/app/proposals/onboarding-2026-12/data.json). Every other name is a draft for the language agents
  (status `needs_review` in each file); no native person reviewed them.
- Minutes come from the snapshot, per country. They are starting points she edits.
- Mapping from the snapshot to our keys (only where the plain reading was not enough): Brazil's hair updo row is
  `hair.styling` (the label is any hairstyle), the United States' barber fade row is `barber.skinFade`, Turkey's skin
  fade row is `barber.fade`, the United States' relaxation row is `massage.swedish`, and the "deep" massage row is
  `massage.muscleRelease` in Latin America, Spain, Italy and Portugal, where the trade word is about releasing muscles.
- `scripts/check-professions.sh --differences` prints what each country offers that the others do not.

## Differences from the boards that stay

(filled in after the comparison of pictures)
