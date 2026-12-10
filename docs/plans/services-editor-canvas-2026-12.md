# Services and service editor in the new design language (canvas, 2026-12-10)

Canvas: `design/prototype/servicos-editor-2026-12/index.html` (branch `design/services-editor-canvas`). It is waiting
for the owner. Nothing is built.

The owner asked (2026-12-10) whether Services and the service editor meet the refined standard, and asked for the
price to live in the editor's first card with one control. He then widened the scope to every situation around
services: the list, the editor, categories, package and add-on, onboarding, Booking page "Ver o que falta", the Home
offline card, the client's web page, and where a service is chosen inside the app.

The base is the last approved canvas (`formularios-fluxos-2026-12`), with the same CSS, icons, phone frames, review tags
and flow-map script, reused the way `aparelhos-chaves-2026-12` reused it. The rules are those of
`docs/plans/design-language.md`. "Today" is drawn from the SwiftUI at ac18d8d8a. There was no fresh simulator capture,
because the build lock is shared, and `design/screenshots/*` dates from 2026-10-08. All UI copy is a **pt-BR draft**: the
`bellohub-copywriter` and `bellohub-translator` passes come before any build.

## Screens (47)

| Group | Codes | What it shows |
|---|---|---|
| 1. Services list | L0 today, L1 refined, L2 3+ categories, L3 right after setup, L7 search, L8 long press, L9 reorder | The D181 rules stay as they are. What changes: the list moves onto the mist, the corner keeps one word ("Adicionar", a native menu), and reorder moves into the long-press menu. Rows have three lines at most, and the third is a quiet line only when needed: "Falta o valor" (amber) or "Desativado" (grey, no capsule). |
| 2. Editor: price | E0/E0b today, E1 new, E2 the menu, E3 Mostrar valor, E4 A partir de with no value, E5 Sob consulta, E6 Não mostrar | The first card holds "Preço na página" first, then the value field only when it is needed, plus one line that says what the client sees. "Falta o valor" shows inline. Save moves to the corner. |
| 3. Editor: options and the rest | E7 options, E8 new option, E10 the rest of the form, E11 "Adicionar ao serviço", E13 errors, E14 discard, E16 delete with future visits | With options, the value moves to each option and the card reads "A partir de" from the lowest one. Only what exists is drawn: options and extra time come in through an Add. Contraindications become a value on the row instead of capsules. Delete gains "Desativar em vez disso". |
| 4. Categories, package, add-on | C1, C4, P0 today, P1, P2, A1 | The package uses the same price card. The add-on keeps one optional field, and its Save moves to the corner. |
| 5. Onboarding | O1, O2 today, O3, O4 | The same price card appears in setup, the category becomes a list with a check, and Ready gives the real reason. |
| 6. Booking page and Home | B1 today, B2, B3, B4, B5, B6, B7, H1 today, H2 | "Ver o que falta" scrolls to the list and highlights what is missing (approved 2026-12-10). The services row says "Nenhum tem valor ainda". |
| 7. Client's web page | W1 to W5 | Unchanged, except that a service in Mostrar / A partir de with no value no longer reaches the page (decision 1). |
| 8. Inside the app | N1 | The one service chooser. It never warns about price; only the price words change. |

Screens that stay as they are appear as green "ok" nodes in the map and in a table, with the reason: empty, loading
and load error, offline (services are local), 30+ services, duplicates (D211), swipe actions, save error,
contraindication picker, extra time, categories' alerts, add-ons list, onboarding suggestions, preview, single or no
service page, Edit appointment, Register visit, record history, F6, and send-queue photos.

Not drawn on purpose: the Packages block inside the Services list (its rows look like L2's, last block); Sob consulta and Não mostrar on a service with options (described in E7's caption); the "Sem nome" readiness row, which is new (today Go online opens Account with no row).

## Gaps against the standard (fixed in the drawing)

1. The price sat three cards away from how it shows. The package put the value before the mode, and onboarding had no mode at all.
2. No reason was given. With active services that have no price, Booking page marked Services "4 serviços · Obrigatório" without saying why: the row counts active services, while the rule counts priced ones. Ready showed Services as done, Home said only "Faltam alguns itens", and "Entrar no ar" sent her to another screen.
3. The list and the editors were on a plain background, not the mist.
4. The list had two controls in the corner (Edit and +).
5. Capsules: the "Desativado" badge, and contraindication chips in a row.
6. Things that don't exist were drawn: empty Options, Extra time always shown, and "Oferecer" on a new service.
7. Save was in three places (a wide button, and the corner on the package only).
8. Onboarding typed the category as free text.
9. Too many notes: the package had two, and every row explained the missing price.
10. Search was a fixed field instead of the corner glass button (F1).

## To decide (with recommendation)

1. **A service in Mostrar valor / A partir de with no value: does it save, and does it show on the page?** Recommended:
   it saves. It leaves the page's bookable list until it has a value, the same as a service that is switched off, and the
   list, Ready and Booking page say "Falta o valor". Today it shows on the page with no price. If no service is left, the
   page stays online without taking bookings, which is a path that already exists (`closedReason`).
2. **Does "Não mostrar" with no value count for going online?** Recommended: yes. This changes `GoOnlineMinimums.bookable`
   (D215), in the app only.
3. **With options, does every option need a value?** Recommended: no lock. The option says "Falta o valor" in the editor
   and shows with no price on the page, so the total reads "A partir de". The service goes online if at least one option
   has a value.
4. **Does switching the mode erase the typed value?** Recommended: no. Under Sob consulta the value is kept, comes back,
   and never goes to the page.
5. **Does the package get "Não mostrar"?** Recommended: yes, so service, package and onboarding share one card with four
   modes.

## What would change

- **App:**
  - A shared price card for the service editor, `PackageEditorSheet` and `CustomServiceSheet`, and new
    `PriceDisplay` labels.
  - In `ServiceRules`, a missing value becomes a warning, not an error.
  - `ServicePriceLine` / `ServiceRow` get the quiet line.
  - `GoOnlineMinimums.bookable` changes (decision 2), and `PublishPayloads` treats Mostrar / A partir de with no value as switched off (decision 1).
  - `BookingReadiness` gives the reason (none, all off, no value).
  - `BookingLinkCard` gets "Ver o que falta" with scroll and highlight. With Reduce Motion it doesn't animate, and
    VoiceOver focus moves to the first missing row.
  - `HomePageOfflineCard` gives the reason and the same action.
  - The list gets one Add and "Reordenar" in the long-press menu.
  - The editor shows only what exists, with Save in the corner.
  - The mist goes behind the list and the editors.
  - Then DESIGN.md, the snapshot suites for the rows, and the UI tests of each flow.
- **Web:** nothing is required. The page already renders a service with no price and never receives `hide`.
- **Server:** nothing. The contract already has an optional price.
- **Copy:** the four modes and their lines, "Falta o valor", "Ver o que falta", the readiness reasons, "Adicionar ao
  serviço" and "Desativar em vez disso" go to the copywriter and translator (14 localizations) before building.
