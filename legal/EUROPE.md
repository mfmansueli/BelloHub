# The European legal set: a common GDPR core plus national annexes

Owner plan (docs/16-MARKETS.md section 2, docs/03-BUILD-PLAN.md S11): Brazil and Europe open first, and Europe gets one
legal set built as **a common GDPR core plus national annexes**, so a lawyer reviews the core once and each country only
for its annex. From version `2026-10-2` the terms (`terms-dpa`) and the privacy policy (`privacy-policy`) of the six
European localizations follow this shape, and `scripts/check-legal-status.sh` checks it (header `structure:
gdpr-core + annex XX`, a Part A and a Part B heading).

| Localization | Annex | Countries | Authority named | National points in the annex |
|---|---|---|---|---|
| `pt-PT` | PT | Portugal | CNPD | Lei 58/2019; age of digital consent 13; consumer ADR and Livro de Reclamações |
| `es` | ES | Spain | AEPD | LOPDGDD; age 14; digital rights of staff; consumer arbitration |
| `it` | IT | Italy | Garante | Codice Privacy (D.Lgs. 196/2003 as amended); age 14; Codice del consumo |
| `fr` | FR | France | CNIL | Loi Informatique et Libertés; post-mortem directives; HDS question; age 15; consumer mediator |
| `de` | DE (+ AT, CH notes) | Germany, Austria, Switzerland | Land authority; DSB (AT); EDÖB (CH) | BDSG; Impressum (DDG § 5; ECG § 5 and MedienG § 25 for AT): `legal/impressum/de`, German only (D105); consumer dispute statement; DSG (AT); revDSG (CH) |
| `en-GB` | UK (+ IE, AU, NZ, ZA notes) | United Kingdom, Ireland, Australia, New Zealand, South Africa | ICO; DPC (IE); OAIC; OPC (NZ); Information Regulator (ZA) | UK GDPR and DPA 2018; IDTA; ICO fee; Consumer Rights Act; Australian Consumer Law |

## Part A, the core (same section numbers and meaning in every language, version 2026-12)

Privacy policy: A1 who we are (controller for her account, processor for her clients' data; the operator e-mail for
help and privacy); A2 what stays on her iPhone (synced to her private iCloud while she uses it, sensitive parts sealed by the app, D102; part of her own iPhone backup); A3 what our servers keep
(account, booking data, the returning-client fingerprint, sealed envelopes, security records, nothing else); A4 the
client's browser (language, trusted-device token, tab storage, no cookies); A5 e-mails and WhatsApp (the sender, the
day-before reminder, "not confirmed in time", replies to support, wa.me only, no SMS); A6 purposes and legal bases (Art.
6(1)(b), (c), (f); Art. 9 through the professional; no consent text, no signature); A7 sub-processors (Google, Google's
e-mail hosting, Resend EU, Apple); A8 transfers; A9 retention; A10 security, its honest limit and event-only
notifications; A11 AI (nothing sent to any AI service); A12 rights (one month); A13 minors; A14 changes.

Terms: A1 the service (no medical advice, no payments); A2 account, iCloud sync, iPhone backup and the optional backup key; A3 price
and the 10 free registrations (D42, no trial); A4 her duties (no consent text from us, D55; paper records, D60); A5 health
information; A6 messages to her clients (new in 2026-11); A7 the Art. 28 agreement (eleven points, A6 before 2026-11); A8
IP; A9 availability; A10 ending; A11 liability; A12 changes.

## What changed from 2026-10-2 (version 2026-11)
The facts were checked against the code (see the facts sheet in README.md): no iCloud copy, the records ride her own
iPhone backup; Sign in with Apple only and no SMS (the SMS network is gone from the sub-processors); the online health
form also on a per-client link (D62-6); paper records (D60); the day-before reminder and the "not confirmed in time"
e-mail; replies to booking e-mails reach the operator's support inbox (Google's e-mail hosting); Resend in its EU
region; the returning-client fingerprint, the browser token and tab storage, manual visits on the server and security
records are disclosed; on-device dictation is no longer described (there is no assistant); notifications name the event
only (D67); the terms gained A6 (messages to clients), so the DPA moved to A7 and every Part B reference moved with it.
The annexes kept their content; their gendered forms were corrected (LANG-01).

## What changed from 2026-10 (the facts of D44 to D55)
Sign in with Apple as the main sign-in (phone as alternative); the client's email is used to verify a booking (D46) and
is no longer optional online; check-ins and data requests travel sealed like the health form; Bello Hub writes no
consent text and asks for no signature, the app records only that a consent exists (D55); the free allowance is 10
registrations with no trial (D42); the registration counter is disclosed.

Brazil (`pt-BR`, LGPD) is written on its own, not as an annex: the LGPD is not the GDPR, and the ANPD, the
*encarregado* and the 15-day answer of art. 19 are named in the text. Every other region set got the same facts as
targeted edits in its `2026-10-2` version.
