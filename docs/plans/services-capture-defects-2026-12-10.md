# Services capture pass vs canvas (2026-12-10)

Canvas: `design/prototype/servicos-editor-2026-12/index.html` (approved 2026-12-10).
Captures: `BelloHubUITests/ServicesShotsUITests` (pt-BR, light and dark), run with
`TEST_RUNNER_SHOTS_DIR=<dir> TEST_RUNNER_SHOTS_LOCALES=pt-BR scripts/test.sh only BelloHubUITests/ServicesShotsUITests`.
Boards captured: L1, L3, L8, L10, L12, L14, V1, V2, V4, E1, E2, E3, E4, E5, E6, E7, E14, A1, B2, B3, H2, O1, O3.

## Defects (fixed in this batch)

| # | Board | What the capture showed | Fix |
|---|---|---|---|
| 1 | V1, V2 | Set prices rows sat centred in the card, with an empty band on the leading side (`ListCard` centres rows narrower than the card). | `SetPricesContentView` row fills the width, leading. |
| 2 | L8 | The long-press menu ended with Delete, then Switch off: the destructive item was not last. | `ServiceListRow.Actions` and the add-on actions put Delete last in a menu; a swipe keeps Delete first (the full swipe). |
| 3 | L12 | The "end of list" shot showed the top of the list. | The shot scrolls to the end first. |
| 4 | A1, E1 | The tour scrolled the form before its shot; A1 lost the tour (no Cancel found after the scroll). | Shots of a form use `saveScreen` (one screen, no scroll); A1 closes by swipe when Cancel is out of reach. |

## Canvas wrong, the app keeps the right way

| Board | Canvas | App | Why |
|---|---|---|---|
| V1, V2 | Price field on the same line as the name. | Field under the name and time. | A long name beside a field was squeezed letter by letter in German, Turkish and the large sizes (ROW-1); stacked, every row reads the same at every size. |
| V4 | The invitation stays after saving, without its button. | The invitation leaves once fewer than two services wait; one service left says it with its own chip. | Fewer, quieter notices (notice levels, 2026-11-30): one waiting service already has a chip in its row. |
| E3 | Live line "R$ 180 · 1 h". | "Os clientes veem: R$ 180,00". | The time is the row right under it; the line answers the one question of the card, the price. |
| E4 | Field replaced by the chip. | Chip beside the empty field (prompt "R$ 0"). | She came to type: the field stays where her finger is, with the cursor in it. |
| E4–E6, E1 | "A cliente vê …". | "Os clientes veem …". | The app's words for clients are plural and neutral everywhere (copywriter pass on w10-services-editor). |
| A1 | "+R$ 25" in the field. | The number she typed ("25"); the "Na página" line spells "+R$ 25,00". | The shared `PriceField` shows the currency only as its prompt, as every price field in the app. |
| L8 | Menu: Edit, Reorder, Move up, Move down, Switch off, Delete. | Move up, Move down, Move to top, Reorder, Switch off, Delete. | The moves are the shared `reorderActions` menu (AX-M), the same in every reorderable list; a tap already edits. |

## Not captured

- V3 (a price that is not a number): the number pad cannot type letters in the simulator; covered by `SetPricesViewModelTests`.
- B4, B5, B6, O4, C4, C5, E16, L9, L13, P0–P2, W1–W5, N1: covered by their unit and UI tests (`GoOnlineInPlaceUITests`,
  `ServicesListUITests`, `PublishUITests`, `ServicesUITests`) and the component snapshot suites, not by this tour.

## Re-run

One re-run after the fix batch (pt-BR, light and dark, 81 shots): defects 1-4 are gone. ServicesShotsUITests,
ServicesListUITests and ServicesDeleteToastUITests: 10 passed, 0 failed.
