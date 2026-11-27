# w5-copy5: copy pass on the legal texts 2026-12 (LG-01)

Branch `flow/w5-copy5` from `flow-completeness` (97013ddf). Scope: the twenty `2026-12` files of LG-01
(docs/agent-notes/w5-lg1.md, legal/STATUS.md, D99, D100). English first, then each localization. Words only: no
promise, number, legal reference or fact changed. Nothing pushed or deployed.

The files were edited in place, not given a new version: `2026-12` was merged today and nothing has published it
(same rule as w5-copy3 for the statement). The changes are the sentences LG-01 added or changed; the rest of each text
is the `2026-11` wording, already reviewed in wave 3, and stays.

## Commits

| Commit | Unit |
|---|---|
| 387a06e0 | Legal texts (16 files edited, 4 reviewed and kept) and the bundled copies (scripts/sync-legal-resources.sh) |
| (this) | These notes |

## English master

| File, place | Before | After | Why |
|---|---|---|---|
| privacy-policy en and en-GB, 9 / A9 | "...within 30 days, and the server backups age out within 7 days after that." | "...within 30 days, and from our server backups within 7 days after that." | "age out" is jargon; the sentence now says what happens to her data, in one line |
| privacy-policy en, 14 intro | "...responsible for the information and we are..." | "...responsible for the information, and we are..." | two clauses, two subjects |
| privacy-policy en, 14 What we collect | one 60-word sentence ("...public profile, to run the app...") | the list, then "We use them to run the app..."; "we cannot read it, we only deliver it" | split the categories from the purposes |
| privacy-policy en, 14 How long | "As section 9 says: bookings until 7 days after the visit, the professional's account until it is deleted, then everything within 30 days and the server backups within 7 days after that." | "Section 9 has every period. Bookings: until 7 days after the visit. The professional's account: until it is deleted; then everything is removed within 30 days, and from our server backups within 7 days after that." | one fact per line; same periods |
| privacy-policy en, 14 Do not sell or share | "...We do not use sensitive information beyond providing the service." | "...We use sensitive information only to provide the service." | positive and plainer; same limit |
| privacy-policy en, 14 Your rights | "Write to {{OPERATOR_EMAIL}}; for booking information we help the professional answer." | "Write to {{OPERATOR_EMAIL}}. For booking information, the professional answers and we help." | who answers, first |
| client-notice en, US residents | "We collect the details above (...) for the reasons above, and keep them as long as stated above. ... so there is nothing to opt out of, and we do not use it to profile you. Health answers, if you give any, are sensitive information..." | "We collect the details listed above (...), for the reasons and for the time given above. ... so there is nothing to opt out of. We do not use it to profile you. If you answer a health form, your answers are sensitive information..." | "above" three times became one; one idea per sentence; the client sees the health form as a form |
| privacy-policy en-GB, B1 | "a child can consent alone ... from the age of 13 (...); Bello Hub is not aimed at minors, who are booked only by a parent or guardian." | "a child can give their own consent ... from the age of 13 (...). Bello Hub is not made for minors: a parent or guardian always books for them." | "who are booked" made the minor the thing booked; two sentences |
| privacy-policy en-GB, B2 | "the age at which a child can consent alone to an online service is 16" | "a child can give their own consent to an online service from the age of 16" | the same pattern as B1 |
| privacy-policy en-GB, B3, B4 | "no fixed age of consent: it depends on whether the young person understands what is asked." | "no fixed age for consent: what counts is whether the young person understands what they are agreeing to." | plainer test |
| privacy-policy en-GB, B5 | "POPIA treats anyone under 18 as a child, whose information needs..." | "Under POPIA, anyone under 18 is a child, and their information needs..." | no relative clause hanging on "child" |

Flesch-Kincaid grade (web/scripts/lib/readability, the report's own formula, not a target for legal texts): en
privacy policy 10.7 -> 10.4, en client notice 7.1 -> 7.0, en-GB privacy policy 10.4 (most of it is the unchanged
`2026-11` text); pt-BR privacy policy ease 42 -> 43. The page and e-mail targets of `test-web.sh quick` all pass.

## Localizations (same meaning as the master, native form)

| File | Change | Why |
|---|---|---|
| privacy-policy pt-BR | backups: "...e, das cópias de segurança dos nossos servidores, em até 7 dias depois disso"; minors: "segundo o Estatuto"; "O Bello Hub não é feito para menores de 18 anos: quem agenda por eles é sempre o pai, a mãe ou o responsável legal." | "menores ... que só são agendados" made the person the thing booked; the master's two sentences |
| privacy-policy pt-PT | backups: "...e, das cópias de segurança dos nossos servidores, nos 7 dias seguintes" | "cópias expiram" was the "age out" calque |
| privacy-policy es, es-MX, es-419 | backups: "y de las copias de seguridad / los respaldos de nuestros servidores, como máximo / a más tardar 7 días después" | "caducan" calque; es-MX/es-419 say *a más tardar* |
| privacy-policy es-MX | authority: "la Secretaría Anticorrupción y Buen Gobierno, que desde 2025 es la autoridad..."; minors: two sentences, "no está pensado para menores" | an apposition plus a bracket read as a list; "no está dirigido" sounded like marketing targeting |
| privacy-policy es-419 | minors: "En la mayor parte de los países de la región, la mayoría de edad llega a los 18 años, y ...", "Algunas leyes permiten que un adolescente dé su consentimiento antes, por sí mismo.", "no está pensado para menores" | "la mayoría ... la mayoría de edad" repeated; split in three |
| privacy-policy fr | "...efface tout sous 30 jours, puis des sauvegardes de nos serveurs dans les 7 jours qui suivent." | "les sauvegardes expirent" calque |
| privacy-policy it | "...entro 30 giorni, e dai backup dei nostri server entro i 7 giorni successivi." | "i backup scadono" calque |
| privacy-policy de | backups: "..., aus den Sicherungskopien unserer Server spätestens 7 Tage danach."; DE age: "In Deutschland kann ein Kind erst ab 16 Jahren selbst in einen Online-Dienst einwilligen (Art. 8 DSGVO). Bello Hub ist nicht für Minderjährige gedacht: Für sie buchen immer die Eltern oder ein Vormund."; CH: "Entscheidend ist, ob die junge Person urteilsfähig ist." | "laufen ab" calque; the passive "kann ... eingewilligt werden" and the semicolon chain became two active sentences (AT's "diese Altersgrenze" still points to the DE sentence) |
| privacy-policy tr | backups: "bundan en geç 7 gün sonra"; minors: "velisi veya vasisi", two sentences, "yönelik değildir: onlar için..." | "after what" was missing; possessive agreement; split |
| terms-dpa tr, 7.11 | "...dayanır. İstediğinizde bu sözleşmeyi sizinle imzalarız. KVKK, imzalanan standart sözleşmenin beş iş günü içinde verileri aktaran tarafça ... bildirilmesini ister." | one promise per sentence. "verileri aktaran taraf" kept on purpose: it names the duty's holder as the law does, without settling the roles (owner question 1 of w5-lg1) |
| privacy-policy id | minors: "yaitu orang yang belum berusia 18 tahun ...", "Bello Hub tidak ditujukan untuk anak: pemesanan untuk anak selalu dilakukan oleh orang tua atau walinya." | "anak, yang hanya dipesankan" made the child the thing booked |
| data-requests id | "{{PROFESSIONAL_NAME}} menjawab langsung kepada Anda sesegera mungkin. Untuk salinan atau perbaikan data, paling lambat 3 × 24 jam sejak permintaan diterima, ..." | two sentences; same deadline and scope |
| privacy-policy hi | backups: "उसके ज़्यादा से ज़्यादा 7 दिन बाद"; minors: "(धारा 9)। Bello Hub बच्चों के लिए नहीं बना है: उनकी बुकिंग हमेशा माता-पिता या अभिभावक ही करते हैं।" | "after what" was missing; split at the danda |

Reviewed and kept as LG-01 wrote them: privacy-policy ar (the backups line, the SA/AE ages and "or the age of majority
where you live, if higher" read naturally and are neutral, COPY-01), data-requests es-MX, the glossary-only changes in
terms-dpa es and pt-PT (*páginas de reservas*, *páginas de marcações*), the tr privacy section 8 (KVKK), and every
other sentence in the twenty files.

Kept on purpose: D81 (no text names or implies a UK representative), D84 (`{{OPERATOR_ADDRESS}}` = Italia), no iCloud
copy (D2), the backup key optional (D63), every number (7 days, 30 days, 13/14/15/16/18, 3 x 24 hours, 20 business days,
five business days), every article reference.

## For the owner (a product or legal decision, not words)

1. **"used only for your visit" (client-notice en, US paragraph, unchanged).** Health answers are sealed for the
   professional, who keeps them in the client's record for later visits too; Bello Hub cannot promise how she uses them.
   "used only for your visit" may promise more than Bello Hub controls. A lawyer (or the owner) should choose between
   keeping it, "used only for your care with {{PROFESSIONAL_NAME}}", or "Bello Hub cannot read them". Not changed: it is
   a promise, not a wording.
2. **"beauty and wellness" in the terms (all 14, `2026-11`, and es, pt-PT `2026-12`).** w5-copy3 decided "beauty and
   aesthetics, never wellness" for the web and the statement (the product's scope, 01-PRODUCT). The terms' section 1 still
   says wellness in every language, the en master included. Not changed: rewriting only es and pt-PT would split them from
   their master, and a new version of the other twelve only for a word is what D100 avoids. Do it in the next terms
   version (all 14 at once).
3. **id deadline scope.** The id data-requests page offers a copy or a deletion, and the 3 x 24 hours line names a copy or
   a correction (UU PDP arts. 30, 32). Correct as law, but a client asking for deletion reads no deadline. Already in
   w5-lg1's question 4 for the lawyer (deletion under art. 43).
4. The other open points are w5-lg1's (KVKK signing and who notifies, Impressum address, production backups, a lawyer for
   D99 and the O14 ages); nothing here changes them.

## Checks

`scripts/sync-legal-resources.sh` (bundled copies refreshed), `python3 scripts/check-legal-status.py` exit 0 (112
documents), `scripts/check-legal-resources.sh` ok (101 bundled texts match), `scripts/test-web.sh quick` succeeded
(readability ok for pages en/en-GB/pt-BR and e-mails en/pt-BR). No String Catalog or web key changed; no Swift changed.
