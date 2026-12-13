# W8 audit: strings for the copy pass

The W8 closing audit changed four existing values; nothing new. They are drafted in every authored localization and
merged (Config/Locale/strings/s4-tags-record-template.json, `needs_review`; en-GB `Grey` in Config/Locale/overrides/en-GB.json);
es-419 and en-GB are derived. Settled in the copy pass of 2026-12-13 (docs/07-LOCALIZATION.md §4.34): every draft kept but hi Gray, now *ग्रे*.

## Tag color names (`tag.color.rose`, `.sage`, `.peach`, `.sand`)

The tag color choice (New tag, Edit tag) and VoiceOver read the color by name. Since the graphite-and-orange palette
(DESIGN.md "Palette") the tokens kept their old names but draw other colors: `rose` is the brand orange, `peach` a
slate blue-grey, `sage` a clear green, `sand` a light grey. The choice showed an orange dot named "Rose" and a blue-grey
one named "Peach", so the words now say the color she sees. Plain color words, as someone new to apps would say them.

### `tag.color.rose`

| Language | Text |
|---|---|
| en | Orange |
| pt-BR | Laranja |
| pt-PT | Laranja |
| es-MX | Naranja |
| es | Naranja |
| it | Arancione |
| fr | Orange |
| de | Orange |
| tr | Turuncu |
| id | Oranye |
| hi | नारंगी |
| ar | برتقالي |

### `tag.color.sage`

| Language | Text |
|---|---|
| en | Green |
| pt-BR | Verde |
| pt-PT | Verde |
| es-MX | Verde |
| es | Verde |
| it | Verde |
| fr | Vert |
| de | Grün |
| tr | Yeşil |
| id | Hijau |
| hi | हरा |
| ar | أخضر |

### `tag.color.peach`

| Language | Text |
|---|---|
| en | Blue |
| pt-BR | Azul |
| pt-PT | Azul |
| es-MX | Azul |
| es | Azul |
| it | Blu |
| fr | Bleu |
| de | Blau |
| tr | Mavi |
| id | Biru |
| hi | नीला |
| ar | أزرق |

### `tag.color.sand`

| Language | Text |
|---|---|
| en | Gray (en-GB Grey) |
| pt-BR | Cinza |
| pt-PT | Cinzento |
| es-MX | Gris |
| es | Gris |
| it | Grigio |
| fr | Gris |
| de | Grau |
| tr | Gri |
| id | Abu-abu |
| hi | ग्रे |
| ar | رمادي |

