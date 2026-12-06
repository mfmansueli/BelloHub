# Legal documents status

Every document is a **draft written by Claude Code** (owner decision D40, 2026-10-08): the owner opens markets without
waiting for a lawyer and will send these texts to a lawyer if the product generates interest. Nothing here claims
legal compliance. The professional-facing app does not show the word "draft"; this file is where the status lives.

Status values: `draft` (written, not reviewed by a lawyer) or `reviewed` (a lawyer returned final text; reviewer and
date recorded). `scripts/check-legal-status.sh` prints this table from the files.

**D55 (2026-10-09): the three consent kinds are no longer produced.** Health-form consent, photo consent and guardian
consent are the professional's own business; the app only records their status. Their rows below are history: the
drafts stay on disk, are not in the web legal bundle (`web/scripts/build-legal.ts`) nor in the app bundle (the app
bundles only `terms-dpa` and `privacy-policy`, copied flat into `BelloHub/Resources/Legal/` by
`scripts/sync-legal-resources.sh` and checked by `scripts/check-legal-resources.sh`; it shows no consent text and asks
for no signature, only her own status records), and get no new versions. The documents still in use are `terms-dpa`, `privacy-policy`, `client-notice` and `data-requests` (plus, since wave 5, `accessibility-statement` and the German `impressum`).

**Wave 5 w5-imp (2026-11-27, D105): the Impressum, version `2026-12`, German only** (`legal/impressum/de/`): the provider
notice of DDG § 5 for Germany and of ECG § 5 and MedienG § 25 for Austria, naming the operator, the full postal address
(*Via Venasca 25, 10139 Torino (TO), Italia*, now `{{OPERATOR_ADDRESS}}` in every text) and the e-mail, the consumer
dispute statement and who answers for a professional's own booking page. It states no VAT id, register entry or
supervisory authority: none is on file (owner questions in docs/agent-notes/w5-imp.md); `check-legal-status.py` refuses
one (KIND_FORBIDDEN) and checks the kind in German only (ONLY_IN). On the web at `/impressum`, linked from the brand line
of German pages; in the app, the de localization's Legal texts.

The document set per region and the languages are in `docs/07-LOCALIZATION.md` section 8 and `docs/16-MARKETS.md`.
The legal pass (plan item L in `docs/PROGRESS.md`) wrote the 98 drafts below (7 documents x 14 localizations, version
`2026-10`). How the files are organised, the fill-in fields and the facts every text may state are in
[README.md](README.md). `scripts/check-legal-status.sh` fails the build if a file is missing, a header field is absent,
a placeholder is unknown or a text makes a forbidden claim ("GDPR compliant", "unhackable" and similar).

**S11 (2026-10-10): version `2026-10-2` of the four documents in use, in all fourteen localizations.** It carries the
facts of D44 to D55 (Sign in with Apple, the client's email verified by code, sealed check-ins and requests, no consent
text and no signature). For Europe the terms and the privacy policy are a **common GDPR core (Part A) plus a national
annex (Part B)** for PT, ES, IT, FR, DE (with AT and CH notes) and the UK (with IE, AU, NZ and ZA notes); the map for the
lawyer is [EUROPE.md](EUROPE.md). Brazil (`pt-BR`) is written for the LGPD on its own. The 2026-10 files stay as
history; the app and the page pick the newest version by number.

**Wave 3 (2026-11-25): version `2026-11` of the four documents in use, in all fourteen localizations, English first.**
Every fact was checked against the code (the facts sheet in [README.md](README.md) names the files): no iCloud copy
(CloudKit is off; the encrypted vault is part of the professional's own iPhone backup, PRIV-01); Sign in with Apple only,
no SMS, the client's e-mail verified by a code; the sealed online health form, also on the per-client link (D62-6), with
30-day envelopes; paper forms and consents as photos or files (D60); the day-before reminder and the "not confirmed in
time" e-mail as new processing; replies to booking e-mails reach the operator's support inbox; WhatsApp is a wa.me link
only; the returning-client fingerprint, the browser's trusted-device token and tab storage, manual visits registered on
the server, the security records (about 13 months), Resend in its EU region and Google's e-mail hosting of the support
inbox are disclosed; notifications name the event only (D67); the contact is the operator e-mail (D64). The terms gained
a section on messages to clients, so in Europe the DPA is now **A7** (it was A6). The drafts now follow LANG-01: no gender
assumed for the professional or the client (pt-BR keeps the generic *o cliente*, D66; Arabic speaks neutrally, docs/07
section 4.1). The renderers show the numbered sections as headings: the web embeds `## ` as `h2`, and the app's Legal
notice sheet lays a text out as title, section and paragraph blocks (`LegalTextRenderer.blocks`). The `2026-10-2` files
stay as history.

## Open points for the lawyer (if the product gets traction)

These are things the drafts cannot settle without knowing the operator or without local advice. They are listed so the
reviewer starts from the right places and nobody mistakes a draft for a finished text.

1. **Operator identity and law.** `{{OPERATOR_NAME}}`, `{{OPERATOR_ADDRESS}}` and `{{OPERATOR_EMAIL}}` are filled from
   `Config/Legal/operator.json` (H17-operator, 2026-11-25): Appolium Labs (Iago Xavier de Lima), Italy. The governing-law
   clause points to "the place where we are established". The operator is in the EU, so no EU representative (GDPR
   art. 27) applies. **UK (D81, 2026-11-26):** the UK opens with the booking page and no UK representative; the owner
   accepts the risk and appoints one if UK use grows, so no text names or implies one. The address stays "Italia" (D84);
   a full postal address is the owner's to give (it is also what a German *Impressum* needs, point 8).
2. **Roles.** The drafts treat the professional as controller and Bello Hub as processor for client data, and Bello Hub as
   controller of the professional's account. Confirm this split, especially for the booking pages shown to clients.
3. **Minors.** The product says clients are 18 or older; for a minor the form records the young person's name and the
   guardian's consent is collected by the professional in person (D55). Ages of digital and health consent differ by
   country (13 to 18). **Drafted in `2026-12` (D100, O14):** each privacy policy names its markets' age (UK 13, IE 16,
   AU and NZ no fixed age, ZA 18; DE 16, AT 14, CH none, judgment; PT 13, ES 14, IT 14, FR 15 as before; BR 12 for a
   child under the LGPD; MX, TR, ID, IN, SA 18; AE the age of majority; es-419 "most countries 18, some laws earlier"),
   and the product rule stays: clients 18 or older, a parent or guardian books for anyone younger. Confirm each age.
4. **Time limits we state.** 30 days for access/deletion answers (Brazil's LGPD art. 19 says 15 days for the full
   declaration; Mexico's LFPDPPP says 20 business days; both are written into those drafts), 72 hours for breach notice
   from processor to controller, 7 days booking retention, 30 days sealed health-form retention. **The app's "answer by" date (D99):** BR 15 days, EU/EEA and UK one month,
   TR, SA, CH, IN and US 30 days, MX 20 business days, ID 3 days; none for AE, the other Latin American countries, AU, NZ,
   ZA. Confirm against local rules.
5. **Health and sensitive data.** The product design keeps clinical data off the servers, so most transfer and
   localisation rules should not bite, but check: Saudi Arabia and the UAE (health-data localisation rules), Turkey
   (since the 2024 amendment of KVKK art. 9, transfers abroad rest on the Board's standard contract, notified to the
   Authority within five business days; the tr `2026-12` texts say so and offer to sign it with the professional on
   request: confirm the operator is ready to sign it and who notifies; VERBIS registration for the professional), India (DPDP transfer
   restrictions), Indonesia (transfer conditions), and US state health-data laws (Washington, Nevada, Connecticut).
6. **United States.** The `en` terms say Bello Hub is not designed to be a HIPAA business associate. Confirm. **Decided in `2026-12`
   (D100):** the notice at collection is section 14 of the en privacy policy and a paragraph of the en client notice,
   which the booking page shows where the data is collected; "Do not sell or share" is a statement there (nothing is sold
   or shared, so there is nothing to opt out of), not a separate page.
7. **Consumer rules for the subscription.** Apple handles billing. Check consumer-law disclosures per market (price
   including taxes, renewal and cancellation wording, the limit explainer "Your first 10 client registrations are free").
8. **Website obligations.** Some countries require an imprint (Germany, Austria: Impressum) or a cookie notice. Not
   written in `2026-12`: an *Impressum* needs the operator's full postal address, which the owner has not given (D84). The
   booking pages store no cookies today; check again if that changes.
9. **Translations.** All 14 localizations were written by Claude Code, none reviewed by a native reader or a lawyer
   (owner decisions D40 and D41). Legal terms in Hindi, Arabic, Turkish and Indonesian especially need a local pass.
10. **Apple requirements.** The App Store needs a privacy policy URL (`{{WEB_BASE_URL}}/privacy`), in-app account
    deletion (planned in S3), and accurate App Privacy answers (`docs/16-MARKETS.md`).
11. **Gendered forms.** Settled in `2026-11`: the drafts follow LANG-01 and the glossary (no gender assumed; *o cliente*,
    *Kundschaft*, *die Fachkraft*; Arabic verbal nouns). The national annexes reused from `2026-10-2` were corrected the
    same way. A native reader should still check the result in each language.
12. **Turkish.** "uygulama" means both "app" and "treatment"; the drafts use "işlem" for a treatment and keep "uygulama"
    for the app. Check the other languages for the same kind of overlap.
13. **Support inbox as a processor.** Replies to booking e-mails and every privacy question reach the operator's address,
    hosted by Google's e-mail service; the texts list it as a sub-processor. Confirm the terms that cover it (a consumer
    Gmail account may not carry a data processing agreement) or move the inbox to a service that does.
14. **Resend.** A US company, configured on its EU region. Confirm its DPA and transfer safeguards for any access from
    outside the EU.
15. **Mexico's authority.** INAI was dissolved in 2025 and its data protection duties moved to the Secretaría
    Anticorrupción y Buen Gobierno; the es-MX `2026-12` texts name it (privacy policy section 12, data requests). Confirm.
16. **Backups window.** The `2026-12` privacy policies say server backups age out within 7 days after a deletion:
    Firestore point-in-time recovery keeps 7 days and is to be turned on in the production project (docs/14 H4; the dev
    project has it off, so no backup exists there), and Cloud Storage's soft delete keeps 7 days by default. If scheduled
    Firestore backups with a longer retention are ever added, the number changes with a new version.
17. **Reply-to.** Because replies reach the operator, not the professional, Bello Hub may receive client messages it
    does not need. The texts say so and point the client to WhatsApp; confirm the role for those messages (we read them
    only to forward or answer support questions).
18. **Indonesian and Indian answer times.** The id `2026-12` data-requests text says 3 x 24 hours for a copy or a
    correction (UU PDP arts. 30 and 32); the hi text keeps 30 days, inside the DPDP Rules 2025's 90 days for grievances
    (most of the Rules apply from 2027). Confirm both.
19. **German form of address.** The legal texts use *Sie* to the professional and to clients, as German contracts do,
    while the app speaks *du* to her. **Confirmed by the translator (2026-11-25, LEGAL-REG, docs/07 section 4.6):** every
    legal text uses the language's client address, which is also its contract register (de *Sie*, id *Anda*; the other
    languages match the app); `scripts/check-legal-status.sh` checks it. Notes: docs/agent-notes/w3-lang.md.

20. **The consent selfie (D191, forms wave).** Our rule, not a legal requirement: a live front-camera photo of the person
    who signs, to show who signed; required for aesthetic injectables, suggested for tattoo and PMU, off elsewhere. Check
    first: (a) whether a plain face photo with no recognition is "biometric" data (GDPR art. 4(14) and recital 51 say only
    when processed by specific technical means; LGPD art. 5 II lists *dado biométrico* without that test; POPIA, KVKK,
    UU PDP, Saudi PDPL); (b) the basis the drafts give: GDPR/UK GDPR legitimate interest (6(1)(f)) and, if special category,
    legal claims (9(2)(f)) or explicit consent; LGPD art. 11 II "d" (and "g"); LFPDPPP express written consent given by
    signing; KVKK art. 6(3) "establishment, exercise or protection of a right" or explicit consent; DPDP consent; UU PDP
    explicit consent. Where the selfie is required (injectables), consent may not be "freely given" (GDPR art. 7(4)),
    which is why the drafts lead with legal claims / legitimate interest; (c) whether the selfie needs its own tick box
    or highlighted notice (LGPD "específico e destacado"); today the page says why it is asked ("So {name} knows it was
    you who signed") and has no separate box; (d) US biometric laws (Illinois BIPA, Texas CUBI, Washington RCW 19.375):
    the en text says no scan of face geometry is made, true to the code (legal/README.md facts sheet item 18).
21. **Consents by link and e-signature law.** The drafts say the words and their validity are the professional's, and
    that Bello Hub does not check who signed. Check whether a finger signature plus typed name (or a typed name drawn as
    the signature) and a SHA-256 of the words is enough evidence in each market (eIDAS simple electronic signature; MP
    2.200-2/Lei 14.063 in Brazil; Mexico's Código de Comercio), and the guardian's signature for a minor (one parent vs
    both).
22. **PDF metadata.** Photos and pictures lose their location and camera data in the browser; a PDF goes as it is (its
    author or creation data stay). The texts say only photos and pictures are cleaned. Engineering may strip PDF metadata
    later; then a new version can say so.
23. **Mailbox kinds in the clear.** The server sees what kind of item arrived (a photo, a file, a signed consent) and its
    size and time, not its content; the new versions say "what kind of item". Confirm this is acceptable for a consent
    (it reveals that a client of a given professional signed something, not what).

**Forms wave (2026-12-06): version `2026-12-2` of the four documents in use, in all fourteen localizations (D188, D189,
D191).** The `2026-12` files were published (they are in every `deploy/prod/*` tag since 20261128-125001, served on
/privacy and /terms and bundled in the app), so they stay as they are and the new text is a new file; the client notice,
whose newest file was `2026-11` in thirteen localizations, gets `2026-12` there (`2026-12-2` in en). English first, then
each localization natively. Privacy policy: a new section 4/A4 "Photos, files and consents sent by link" (sealed one by
one in the browser; the tick box before photos and files; photos and pictures made smaller and stripped of location and
camera data, a PDF sent as it is; large items wait sealed in our file storage; the consent's words are the professional's;
name, "I have read and agree", finger or typed signature; a parent or guardian signs for a minor; the selfie: front
camera, live, its only purpose to show who signed, at most 720 px, sealed, no face analysed, compared or recognised, no
face scan or template; where it ends up and deletion with the client), so every later section moved by one; what a form
or consent link holds; the per-market basis for the signature and the selfie (point 20); retention of links (30 days +
7) and their deletion with the client; the camera allowed to our own pages; "a signed consent" among the notifications;
the AI section with the on-device form import (D189); children. Terms: "beauty and aesthetics" (D101); her
responsibilities for her own consents, the selfie choice (always on for injectables) and the photos and files she asks
for; Bello Hub collects the signature and the selfie sealed and does not check who signed; the DPA's subject, data and
people (the guardian who signs, a face photo) and deletion. Client notice: forms and consents on her links replace "any
consent is agreed with the professional directly". Data requests: files and signed consents in her records; what passes
sealed through a link and when it is deleted. The new versions also use the LANG-33 word for the health form. The facts
are in [README.md](README.md) (items 2, 4, 5, 9, 11, 12, 16 to 19), each with the code checked; two depend on branches not
yet merged on 2026-12-06 (client deletion sends the link ids: F4; the on-device import: F5) and the consent filing into the
record is F6: publish these versions only with them.

**Wave 5 LG-01 (2026-11-27): version `2026-12` where a text in use changed (D100).** Twenty files, English first:
the privacy policy in all fourteen localizations (the backups window as a number, 7 days; O14 ages; es-MX names the
Secretaría Anticorrupción y Buen Gobierno; tr the KVKK standard contract; en the US notice at collection and "do not
sell or share"; hi *प्रतीक्षा सूची*, LANG-18; pt-PT *página de marcações*, es *páginas de reservas*), the terms in pt-PT,
es (glossary words) and tr (KVKK standard contract, section 7.11), the en client notice (notice at collection) and the
data requests in es-MX (the authority) and id (3 x 24 hours). The other files stay `2026-11`: nothing in them changed.
Still true to this build: records on the iPhone and in its backup, no iCloud copy (D2), the backup key optional (D63, so
already in `2026-11`). docs/agent-notes/w5-lg1.md lists the sentences that change if iCloud sync ships.

**Wave 5 ICL (2026-11-27): iCloud sync on at launch (D102), still version `2026-12`.** The `2026-12` files are unpublished, so
they were edited in place; where a document had no `2026-12` yet, it was created from `2026-11` with only these changes.
English first, then each localization: the privacy policy (section 2/A2: while the professional uses iCloud on the iPhone,
the records also sync to her private iCloud, Apple's CloudKit, the sensitive parts still encrypted by the app, so a new
iPhone with the same Apple Account gets them back; 7/A7: her iCloud is her own Apple service; 9/A9: she decides how long
they stay on the iPhone and in iCloud), the terms in all fourteen (2/A2, 5/A5, 11/A11: iCloud sync named next to the
backup), the data requests in all fourteen ("on the professional's iPhone and iCloud"). Not claimed: that Apple cannot
read the iCloud copy (only the sealed parts are out of its reach, docs/06 section 12). For the lawyer: whether Apple, as
the professional's own iCloud provider for her clients' records, needs naming as a recipient in the client-facing texts
(today: the privacy policy section 7/A7 and the data requests). Notes: docs/agent-notes/w5-icl.md.

**Wave 5 AX-S (2026-11-26): `accessibility-statement`, version `2026-11`, in all fourteen localizations (D95).** The
public statement at `bellohub.app/accessibility`: the goal (WCAG 2.2 AA, EN 301 549 as the reference, some AAA points),
what works today, the known limits, how to report a barrier (the operator e-mail, D79; never a UK representative, D81)
and how we check. It says "we do not claim full conformance" and gets a new version whenever a known limit is fixed
(re-checked at every release, docs/14 H23). Same rules as the other texts in use (header, placeholders, forbidden claims,
language and register); the web shows it, the app does not bundle it. The terms (`terms-dpa`) are now also shown on
`bellohub.app/terms`, to read (D96).

<!-- table:start -->
| Document | Localization | Region set | Version | Status | Framework |
|---|---|---|---|---|---|
| terms-dpa | pt-BR | Brazil | 2026-12-2 | draft | LGPD (Lei 13.709/2018) |
| terms-dpa | pt-PT | Portugal | 2026-12-2 | draft | RGPD + Lei 58/2019 |
| terms-dpa | es-MX | Mexico | 2026-12-2 | draft | LFPDPPP |
| terms-dpa | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-12-2 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| terms-dpa | es | Spain | 2026-12-2 | draft | RGPD + LOPDGDD |
| terms-dpa | en | United States | 2026-12-2 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| terms-dpa | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-12-2 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| terms-dpa | it | Italy | 2026-12-2 | draft | GDPR + Codice Privacy |
| terms-dpa | fr | France | 2026-12-2 | draft | RGPD + Loi Informatique et Libertés |
| terms-dpa | de | Germany, Austria, Switzerland | 2026-12-2 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| terms-dpa | tr | Turkey | 2026-12-2 | draft | KVKK (Law 6698) |
| terms-dpa | id | Indonesia | 2026-12-2 | draft | PDP Law (Law 27/2022) |
| terms-dpa | hi | India | 2026-12-2 | draft | DPDP Act 2023 |
| terms-dpa | ar | Saudi Arabia, United Arab Emirates | 2026-12-2 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| privacy-policy | pt-BR | Brazil | 2026-12-2 | draft | LGPD (Lei 13.709/2018) |
| privacy-policy | pt-PT | Portugal | 2026-12-2 | draft | RGPD + Lei 58/2019 |
| privacy-policy | es-MX | Mexico | 2026-12-2 | draft | LFPDPPP |
| privacy-policy | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-12-2 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| privacy-policy | es | Spain | 2026-12-2 | draft | RGPD + LOPDGDD |
| privacy-policy | en | United States | 2026-12-2 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| privacy-policy | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-12-2 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| privacy-policy | it | Italy | 2026-12-2 | draft | GDPR + Codice Privacy |
| privacy-policy | fr | France | 2026-12-2 | draft | RGPD + Loi Informatique et Libertés |
| privacy-policy | de | Germany, Austria, Switzerland | 2026-12-2 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| privacy-policy | tr | Turkey | 2026-12-2 | draft | KVKK (Law 6698) |
| privacy-policy | id | Indonesia | 2026-12-2 | draft | PDP Law (Law 27/2022) |
| privacy-policy | hi | India | 2026-12-2 | draft | DPDP Act 2023 |
| privacy-policy | ar | Saudi Arabia, United Arab Emirates | 2026-12-2 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| client-notice | pt-BR | Brazil | 2026-12 | draft | LGPD (Lei 13.709/2018) |
| client-notice | pt-PT | Portugal | 2026-12 | draft | RGPD + Lei 58/2019 |
| client-notice | es-MX | Mexico | 2026-12 | draft | LFPDPPP |
| client-notice | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-12 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| client-notice | es | Spain | 2026-12 | draft | RGPD + LOPDGDD |
| client-notice | en | United States | 2026-12-2 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| client-notice | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-12 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| client-notice | it | Italy | 2026-12 | draft | GDPR + Codice Privacy |
| client-notice | fr | France | 2026-12 | draft | RGPD + Loi Informatique et Libertés |
| client-notice | de | Germany, Austria, Switzerland | 2026-12 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| client-notice | tr | Turkey | 2026-12 | draft | KVKK (Law 6698) |
| client-notice | id | Indonesia | 2026-12 | draft | PDP Law (Law 27/2022) |
| client-notice | hi | India | 2026-12 | draft | DPDP Act 2023 |
| client-notice | ar | Saudi Arabia, United Arab Emirates | 2026-12 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| consent-health | pt-BR | Brazil | 2026-10 | draft | LGPD (Lei 13.709/2018) |
| consent-health | pt-PT | Portugal | 2026-10 | draft | RGPD + Lei 58/2019 |
| consent-health | es-MX | Mexico | 2026-10 | draft | LFPDPPP |
| consent-health | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-10 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| consent-health | es | Spain | 2026-10 | draft | RGPD + LOPDGDD |
| consent-health | en | United States | 2026-10 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| consent-health | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-10 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| consent-health | it | Italy | 2026-10 | draft | GDPR + Codice Privacy |
| consent-health | fr | France | 2026-10 | draft | RGPD + Loi Informatique et Libertés |
| consent-health | de | Germany, Austria, Switzerland | 2026-10 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| consent-health | tr | Turkey | 2026-10 | draft | KVKK (Law 6698) |
| consent-health | id | Indonesia | 2026-10 | draft | PDP Law (Law 27/2022) |
| consent-health | hi | India | 2026-10 | draft | DPDP Act 2023 |
| consent-health | ar | Saudi Arabia, United Arab Emirates | 2026-10 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| consent-photo | pt-BR | Brazil | 2026-10 | draft | LGPD (Lei 13.709/2018) |
| consent-photo | pt-PT | Portugal | 2026-10 | draft | RGPD + Lei 58/2019 |
| consent-photo | es-MX | Mexico | 2026-10 | draft | LFPDPPP |
| consent-photo | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-10 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| consent-photo | es | Spain | 2026-10 | draft | RGPD + LOPDGDD |
| consent-photo | en | United States | 2026-10 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| consent-photo | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-10 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| consent-photo | it | Italy | 2026-10 | draft | GDPR + Codice Privacy |
| consent-photo | fr | France | 2026-10 | draft | RGPD + Loi Informatique et Libertés |
| consent-photo | de | Germany, Austria, Switzerland | 2026-10 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| consent-photo | tr | Turkey | 2026-10 | draft | KVKK (Law 6698) |
| consent-photo | id | Indonesia | 2026-10 | draft | PDP Law (Law 27/2022) |
| consent-photo | hi | India | 2026-10 | draft | DPDP Act 2023 |
| consent-photo | ar | Saudi Arabia, United Arab Emirates | 2026-10 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| consent-guardian | pt-BR | Brazil | 2026-10 | draft | LGPD (Lei 13.709/2018) |
| consent-guardian | pt-PT | Portugal | 2026-10 | draft | RGPD + Lei 58/2019 |
| consent-guardian | es-MX | Mexico | 2026-10 | draft | LFPDPPP |
| consent-guardian | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-10 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| consent-guardian | es | Spain | 2026-10 | draft | RGPD + LOPDGDD |
| consent-guardian | en | United States | 2026-10 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| consent-guardian | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-10 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| consent-guardian | it | Italy | 2026-10 | draft | GDPR + Codice Privacy |
| consent-guardian | fr | France | 2026-10 | draft | RGPD + Loi Informatique et Libertés |
| consent-guardian | de | Germany, Austria, Switzerland | 2026-10 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| consent-guardian | tr | Turkey | 2026-10 | draft | KVKK (Law 6698) |
| consent-guardian | id | Indonesia | 2026-10 | draft | PDP Law (Law 27/2022) |
| consent-guardian | hi | India | 2026-10 | draft | DPDP Act 2023 |
| consent-guardian | ar | Saudi Arabia, United Arab Emirates | 2026-10 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| data-requests | pt-BR | Brazil | 2026-12-2 | draft | LGPD (Lei 13.709/2018) |
| data-requests | pt-PT | Portugal | 2026-12-2 | draft | RGPD + Lei 58/2019 |
| data-requests | es-MX | Mexico | 2026-12-2 | draft | LFPDPPP |
| data-requests | es-419 | Latin America (AR, CO, CL, PE and others) | 2026-12-2 | draft | National data protection laws (Ley 25.326 AR, Ley 1581 CO, Ley 21.719 CL, Ley 29.733 PE) |
| data-requests | es | Spain | 2026-12-2 | draft | RGPD + LOPDGDD |
| data-requests | en | United States | 2026-12-2 | draft | State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others) |
| data-requests | en-GB | United Kingdom, Ireland, Australia, New Zealand, South Africa | 2026-12-2 | draft | UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA) |
| data-requests | it | Italy | 2026-12-2 | draft | GDPR + Codice Privacy |
| data-requests | fr | France | 2026-12-2 | draft | RGPD + Loi Informatique et Libertés |
| data-requests | de | Germany, Austria, Switzerland | 2026-12-2 | draft | DSGVO + BDSG (DE); DSG (AT); revDSG (CH) |
| data-requests | tr | Turkey | 2026-12-2 | draft | KVKK (Law 6698) |
| data-requests | id | Indonesia | 2026-12-2 | draft | PDP Law (Law 27/2022) |
| data-requests | hi | India | 2026-12-2 | draft | DPDP Act 2023 |
| data-requests | ar | Saudi Arabia, United Arab Emirates | 2026-12-2 | draft | PDPL (SA); Federal Decree-Law 45/2021 (AE) |
| accessibility-statement | pt-BR | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | pt-PT | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | es-MX | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | es-419 | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | es | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | en | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | en-GB | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | it | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | fr | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | de | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | tr | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | id | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | hi | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| accessibility-statement | ar | All markets | 2026-11 | draft | WCAG 2.2 level AA (EN 301 549 V4.1.1 as the reference) |
| impressum | de | DE, AT | 2026-12 | draft | DDG § 5 (DE); ECG § 5 and MedienG § 25 (AT) |
<!-- table:end -->