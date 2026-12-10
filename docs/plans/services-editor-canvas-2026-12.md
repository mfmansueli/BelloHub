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

## Screens (55)

Refined the same day after the owner's review: one amber "Sem valor" chip; no drawer of links under the list (Produtos out, Adicionais a block, Categorias in each block's menu); a fast onboarding that picks services with the basics and leaves the values for a review in Services before going online. Then (owner, 2026-12-10: she may have little tech know-how, the UI must lead her): the price card puts the value first, and a "Definir valores" sheet sets every missing price on one screen.

| Group | Codes | What it shows |
|---|---|---|
| 1. Services list | L0 today, L1 refined, L2 3+ categories, L3 right after onboarding, L7 search, L8 long press, L9 reorder, L10 category menu, L12 end of the list (empty category, packages, add-ons), L13 large text and VoiceOver, L14 the Adicionar menu | The D181 rules stay as they are. What changes: the list moves onto the mist, the corner keeps one word ("Adicionar", a native menu that gains "Novo adicional"), and reorder moves into the long-press menu. Each category title has a "···" native menu (Novo serviço aqui, Renomear, Mover para cima/baixo, Excluir), which replaces the Categories screen. Add-ons become the last block ("Henna · +15 min · +R$ 25 · com Sobrancelhas"); Produtos leaves (More already has it). What needs attention carries one amber chip, "Sem valor" (exclamationmark.circle.fill + word, never red); "Desativado" stays a grey line. L3 opens with an invitation ("Seus serviços vieram com o básico…"), and a row opens the editor at the price card. |
| 2. Editor: price | E0/E0b today, E1 new, E2 the menu, E3 Mostrar valor, E4 no value, E5 Sob consulta, E6 Não mostrar | The first card, in the order people think ("quanto custa?"): "Valor" (number field, "R$ 0"), then "Como aparece na página" (native menu, default Mostrar valor), then a live line "A cliente vê: R$ 60" / "A partir de R$ 60" / "Preço sob consulta" / "Nenhum preço" that updates as she types or picks. With Sob consulta / Não mostrar the field becomes "Valor · só para você (opcional)". Empty with Mostrar / A partir de: the field shows the amber "Sem valor" chip and the live line says "A cliente não vê este serviço até você pôr o valor." Duration and category move to the card below. Same order in E7, E11, E13, E14, P1, P2. |
| 3. Editor: options and the rest | E7 options, E8 new option, E10 the rest of the form, E11 "Adicionar ao serviço", E13 errors, E14 discard, E16 delete with future visits | With options, the value moves to each option and the card reads "A partir de" from the lowest one. Only what exists is drawn: options and extra time come in through an Add. Contraindications become a value on the row instead of capsules. Delete gains "Desativar em vez disso". |
| 4. Categories, package, add-on | C5, C4, P0 today, P1, P2, A1 | The Categories screen (C1) is gone. C5: with a single category (D181 hides the title, so no "···"), rename and delete live in the editor's Categoria list. C4: the delete confirmation, now from the block menu. The package uses the same price card. The add-on is opened from the list; its preview becomes the "Na página" line, and its Save moves to the corner. |
| 5. Onboarding | O1, O2 today, O3, O4 | Fast, with no warning tone (owner, 2026-12-10). O1: one tap picks, one calm line ("Valores e detalhes você ajusta depois, em Serviços."), the pencil stays. O3: name, duration and category (list with a check) only; the suggestion's defaults (follow-up, photos, aftercare, "Mostrar valor" with no value) apply silently. O4: Services reads as the next step ("Defina os valores antes de entrar no ar"), neutral, with no chip; Começar stays free. |
| 6. Booking page and Home | B1 today, B2, B3, B4, B5, B6, B7, H1 today, H2 | "Entrar no ar" never changes (owner, 2026-12-10): same words and style, never disabled. With something required missing, a tap validates in place like a form's submit: no publish, no jump; it scrolls to "Antes de entrar no ar", lights up what is missing (2 s outline; Reduce Motion: no animation, outline stays) and shows one warning line above the list, "Falta 1 item / Faltam 2 itens para entrar no ar", which VoiceOver announces before moving focus to the first missing row. No toast. A quiet borderless "Ver o que falta" link under the page status lets her look first (B2, B3, B4). The services row reads as a review: "Defina os valores dos seus serviços" plus the "Sem valor" chip. Home H2: "Definir valores" opens Services (L3) when that is all that is missing; the Home card can name the next step because it is a notice, not the publish control. |
| 7. Client's web page | W1 to W5 | Unchanged, except that a service in Mostrar / A partir de with no value no longer reaches the page (decision 1). |
| 9. Definir valores | V1 empty (4 services), V2 typing, V3 not a number, V4 after saving | One sheet with every service that has no value: name, time and an inline R$ field; "Próximo" above the number pad moves row to row; one "Salvar" saves all; empty rows stay "Sem valor"; footnote "Prefere combinar com a cliente? Abra o serviço e escolha Sob consulta." Opened from Home's "Definir valores" (H2, two taps from Home to typing), L3's invitation button and the Booking page's Services row (B2, B3). After saving she is back where she came from, the chips are gone, the readiness row is done, and a short "Valores salvos" toast shows. Tapping one service still opens the editor with the value focused (E3). |
| 8. Inside the app | N1 | The one service chooser. It never warns about price; only the price words change. |

Screens that stay as they are appear as green "ok" nodes in the map and in a table, with the reason: empty, loading
and load error, offline (services are local), 30+ services, duplicates (D211), swipe actions, save error,
contraindication picker, extra time, categories' alerts, add-on delete and states, onboarding suggestions, preview, single or no
service page, Edit appointment, Register visit, record history, F6, and send-queue photos.

Not drawn on purpose: the Packages block inside the Services list (its rows look like L2's, last block); Sob consulta and Não mostrar on a service with options (described in E7's caption); the "Sem nome" readiness row, which is new (today Go online opens Account with no row).

## Gaps against the standard (fixed in the drawing)

1. The price sat three cards away from how it shows. The package put the value before the mode. *Not carried to onboarding:* the shared price card. The owner wants onboarding fast (pick with the basics, no price); the card lives in the editor and the package, and the values are reviewed in Services before going online (O3, L3).
2. No reason was given. With active services that have no price, Booking page marked Services "4 serviços · Obrigatório" without saying why: the row counts active services, while the rule counts priced ones. Ready showed Services as done, Home said only "Faltam alguns itens", and "Entrar no ar" sent her to another screen (now it stays and validates in place).
3. The list and the editors were on a plain background, not the mist.
4. The list had two controls in the corner (Edit and +).
5. Capsules and colour: the "Desativado" badge becomes a grey line (her own choice); what is missing gets one chip, the amber "Sem valor", never red (red is errors and expired); contraindication chips in a row become a value on the row.
6. Things that don't exist were drawn: empty Options, Extra time always shown, and "Oferecer" on a new service.
7. Save was in three places (a wide button, and the corner on the package only).
8. Onboarding asked too much: price, follow-up and reminders, and the category was free text. Now name, duration and category (a list with a check); the rest comes from the suggestion (O3).
9. Too many notes: the package had two, and every row explained the missing price (now one top line plus one chip per row).
10. Search was a fixed field instead of the corner glass button (F1).
11. A drawer of loose screens under the list. Produtos is not a service and already has its row in More (`more.productsRow`): a duplicate door, removed. Add-ons become a block (L12) with "Novo adicional" in Adicionar (L14); the 30-add-on limit note moves under the block title. Categories are arranged from each block's "···" (L10, C4) and, with one category, from the editor's Categoria list (C5), so the Categories screen goes away. Only category drag is lost; Mover para cima/baixo covers the usual 3 to 6 categories and was already the VoiceOver path.
12. Pricing one service at a time: with 4 to 10 suggestions with no value, she had to open and close one editor per service. Definir valores does them all on one screen (V1–V4).

## The "Sem valor" chip (contrast, measured)

One per row: the existing amber warn chip (`.chip.warn`) with exclamationmark.circle.fill and the word, so colour is never the only signal. Dark theme, real surfaces: text and symbol #E8CD85 on the chip #3B3118 = 8.2:1; chip edge #8C7637 against the row #1A1A1A = 4.0:1 (without the edge the chip against the row is 1.4:1, hence the edge). Light theme and Increase Contrast go through the palette contrast tests before building.

## To decide (with recommendation)

1. **A service in Mostrar valor / A partir de with no value: does it save, and does it show on the page?** Recommended:
   it saves. It leaves the page's bookable list until it has a value, the same as a service that is switched off, and the
   list and Booking page show the "Sem valor" chip, and Ready says "Defina os valores antes de entrar no ar". Today it shows on the page with no price. If no service is left, the
   page stays online without taking bookings, which is a path that already exists (`closedReason`). *How she finds out, without reading a rule:* the editor's live line ("A cliente não vê este serviço até você pôr o valor."), the "Sem valor" chip in the list, and the Booking page's Services row, which opens Definir valores (V1).
2. **Does "Não mostrar" with no value count for going online?** Recommended: yes. This changes `GoOnlineMinimums.bookable`
   (D215), in the app only. *How she finds out:* the live line says "A cliente vê: Nenhum preço"; no chip, because nothing is missing.
3. **With options, does every option need a value?** Recommended: no lock. The option carries the "Sem valor" chip in the editor
   and shows with no price on the page, so the total reads "A partir de". The service goes online if at least one option
   has a value. *How she finds out:* the chip on the option and the card's live line, which reads "A partir de R$ 40" from the cheapest option with a value.
4. **What price do onboarding suggestions come with?** Recommended: "Mostrar valor" with no value. Picking stays one tap, and the page cannot go online until she sets the values or picks another mode: this is the review the owner wants, and it leads her to Definir valores (V1) in two taps from Home (Início › Definir valores), or via the L3 invitation. Alternative: "Sob consulta" by default lets the page go online with no prices, but skips that review. (Switching the mode in the editor never erases a typed value; under Sob consulta it is kept and never sent to the page, see E2.)
5. **Does the package get "Não mostrar"?** Recommended: yes, so the service and the package share one card with four
   modes. Onboarding has no price card (O3). *How she finds out:* the same live line in the package.

## What would change

- **App:**
  - A shared price card for the service editor and `PackageEditorSheet` (Valor first, "Como aparece na página", live "A cliente vê" line), and new `PriceDisplay` labels.
  - A new "Definir valores" sheet (all unpriced services, inline number fields, "Próximo", one Salvar, "Valores salvos" toast), opened from Home, L3 and the Booking page's Services row.
  - `CustomServiceSheet` keeps name, duration and category (the checked list); suggestions apply their defaults and `.show` with no value; Ready's services row reads "Defina os valores antes de entrar no ar".
  - In `ServiceRules`, a missing value becomes a warning, not an error.
  - `ServiceRow` gets one amber "Sem valor" status chip; "Desativado" becomes a grey line.
  - The list gains a "···" menu per category (with matching accessibility actions on the header), the Add-ons block and "Novo adicional"; `ServiceCategoriesView`, the Add-ons screen and the Produtos row leave Services. Tapping a "Sem valor" row opens the editor with the value field focused.
  - `GoOnlineMinimums.bookable` changes (decision 2), and `PublishPayloads` treats Mostrar / A partir de with no value as switched off (decision 1).
  - `BookingReadiness` gives the reason (none, all off, no value).
  - `BookingLinkCard` keeps "Entrar no ar"; with something missing it validates (scroll, highlight, one inline line, VoiceOver announcement) and gains a borderless "Ver o que falta" link. With Reduce Motion it doesn't animate, and
    VoiceOver focus moves to the first missing row.
  - `HomePageOfflineCard` gives the reason and the same action.
  - The list gets one Add and "Reordenar" in the long-press menu.
  - The editor shows only what exists, with Save in the corner.
  - The mist goes behind the list and the editors.
  - Then DESIGN.md, the snapshot suites for the rows, and the UI tests of each flow.
- **Web:** nothing is required. The page already renders a service with no price and never receives `hide`.
- **Server:** nothing. The contract already has an optional price.
- **Copy:** the four modes and their lines, "Falta o valor", "Sem valor", "Ver o que falta", "Falta 1 item / Faltam N itens para entrar no ar", "Definir valores", "Defina os valores…", L3's invitation, the category menu, the readiness reasons, "Adicionar ao
  serviço" and "Desativar em vez disso" go to the copywriter and translator (14 localizations) before building.

## Words to check (for the copywriter)

Draft words checked against how a beauty professional with little tech know-how speaks; the copywriter decides. Flagged: "Definir valores" ("definir" sounds formal; "Colocar valores" is closer to speech); "A cliente vê" (the rest of the app says "o cliente" / "os clientes": pick one gender, or "Na sua página: …", across all 14 localizations); "opcional" (form word; "se quiser"); "Como aparece na página" (long for one row; "Na página" is the short alternative). The rest (Valor, Sem valor, Mostrar valor, A partir de, Sob consulta, Não mostrar, Próximo, Valores salvos) is everyday salon or iOS language. The table is also in the canvas map.
