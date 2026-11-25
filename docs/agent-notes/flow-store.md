# flow/store: subscriptions, prices and App Information through the App Store Connect API (2026-11-25)

Store agent notes. App 6820558484 (com.bellohub) only. API key: XFAPGN7DQC ("Claude code", App Manager) from 2026-11-25;
the earlier key 63C526Z998 belongs to another tool and is no longer used. Signing script lives in the session scratchpad,
never in the repo; no key or token was printed or committed.

## 1. What exists (read 2026-11-25)

| Item | State |
|---|---|
| Subscription groups | **none** (0 groups, 0 subscriptions) |
| Billing Grace Period | off (optIn false, sandboxOptIn false, no duration) |
| Content rights declaration | not set |
| Age rating declaration (id d5d5e1f7-4912-4977-b3b7-e46dfbf6a14d) | every answer empty |
| Categories | primary and secondary empty |
| Product ids in the app | `com.bellohub.pro.monthly`, `com.bellohub.pro.yearly` in `BelloHub/Models/Plan/PlanProducts.swift`, `Config/App.xcconfig`, `Config/BelloHub.storekit` and `PlanSavingsTests`; they match D33 letter for letter |

## 2. What was created: nothing yet

Second attempt, 2026-11-25 17:11 UTC, with key XFAPGN7DQC: the owner said yes ("sim pode criar"), relayed by the coordinator.
The same first call was refused again by Claude Code's permission check before it reached Apple:
`POST https://api.appstoreconnect.apple.com/v1/subscriptionGroups` with body
`{"data":{"type":"subscriptionGroups","attributes":{"referenceName":"Bello Hub Pro"},"relationships":{"app":{"data":{"type":"apps","id":"6820558484"}}}}}`.
An agent message does not count as permission there, so the owner must allow it in the session himself (approve the
prompt, or a permission rule for App Store Connect writes), or enter the values in App Store Connect by hand.
A read just before it confirmed that there are still 0 subscription groups.

Owner choices relayed with the yes (they replace the questions in sections 4, 7 and 8): EUR 14.99 / 149.99 also in BIH,
MNE, SRB and XKS; grace period 16 days, all renewals, sandbox on; categories primary Business, secondary Productivity;
display names "Monthly" / "Yearly" (the alternatives and the review note still wait for the copywriter).

The first write (POST /v1/subscriptionGroups, reference name "Bello Hub Pro") was **refused by Claude Code's permission
check** ("destructive or unwanted action") before it reached Apple. Product ids can never be reused, so the agent did not
try another route. Everything below is ready to run once the owner allows App Store Connect writes for this session (or
does it by hand in App Store Connect with these exact values).

## 3. Planned writes (idempotent: read first, create only what is missing)

1. `POST /v1/subscriptionGroups` referenceName **Bello Hub Pro**, app 6820558484.
2. `POST /v1/subscriptions` x2 in that group: name "Pro monthly", productId `com.bellohub.pro.monthly`, ONE_MONTH;
   name "Pro yearly", productId `com.bellohub.pro.yearly`, ONE_YEAR; **groupLevel 1 for both** (same level);
   familySharable false (as in the StoreKit file; once on it can never be turned off). No introductory offer, no free
   trial, no promotional offer (D33/D42): nothing is created for offers.
3. `POST /v1/subscriptionPrices` per territory and product (section 4).
4. `POST /v1/subscriptionGroupLocalizations` and `/v1/subscriptionLocalizations` (section 5).
5. `PATCH /v1/subscriptionGracePeriods/6820558484`: optIn true, sandboxOptIn true, duration SIXTEEN_DAYS, renewalType
   ALL_RENEWALS. The API allows it. The duration (3, 16 or 28 days) is not in the docs; 16 days is the default
   proposal (owner may change). The app already handles it (`plan.status.grace`).
6. `PATCH /v1/apps/6820558484` contentRightsDeclaration **DOES_NOT_USE_THIRD_PARTY_CONTENT**.
7. `PATCH /v1/ageRatingDeclarations/d5d5e1f7-4912-4977-b3b7-e46dfbf6a14d` (section 6).

Not done on purpose: subscription availability (territories of the subscriptions; left to the owner with app availability,
D43), review submission, TestFlight, categories (section 7), the review screenshot and review note of each subscription
(they need a build; required before the first submission).

## 4. Prices

Price points the API offers (read on the app price-point list, which uses the same tiers; re-read on each subscription's
own `/pricePoints` before writing, since the subscription list is the one that is written):

| Storefront | Monthly | Yearly | Exists |
|---|---|---|---|
| United States (USA) | USD 14.99 | USD 149.99 | yes, both |
| Brazil (BRA) | BRL 39.90 | BRL 399.90 | yes, both |
| France (euro sample) | EUR 14.99 | EUR 149.99 | yes, both |

Euro-zone storefronts that get EUR 14.99 / 149.99 by hand (21): AUT, BEL, BGR, CYP, DEU, ESP, EST, FIN, FRA, GRC, HRV, IRL, ITA, LTU, LUX, LVA, MLT, NLD, PRT, SVK, SVN.
Four more storefronts bill in EUR but are not in the euro zone: BIH, MNE, SRB, XKS. D33 says "euro-zone", so they take the
equalized price (17.99 / 179.99; MNE 12.99 / 129.99). **Owner question:** give them EUR 14.99 / 149.99 too?

Note on equalization: the API's equalization of USD 14.99 today gives **EUR 17.99** and **BRL 99.90** in the euro zone and
Brazil, so D33's EUR and BRL prices are well below the equalized level (they are set by hand anyway). Every other
storefront takes the equalized value from the USD base, as listed (territory, currency, monthly / yearly):

```
AFG USD 14.99 / 149.99
AGO USD 14.99 / 149.99
AIA USD 14.99 / 149.99
ALB USD 17.99 / 179.99
ARE AED 59.99 / 599.99
ARG USD 14.99 / 149.99
ARM USD 17.99 / 179.99
ATG USD 14.99 / 149.99
AUS AUD 22.99 / 229.99
AUT EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
AZE USD 17.99 / 179.99
BEL EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
BEN USD 17.99 / 179.99
BFA USD 14.99 / 149.99
BGR EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
BHR USD 14.99 / 149.99
BHS USD 14.99 / 149.99
BIH EUR 17.99 / 179.99
BLR USD 17.99 / 179.99
BLZ USD 14.99 / 149.99
BMU USD 14.99 / 149.99
BOL USD 14.99 / 149.99
BRA BRL 99.9 / 999.9 -> D33 BRL 39.90 / 399.90
BRB USD 17.99 / 179.99
BRN USD 14.99 / 149.99
BTN USD 14.99 / 149.99
BWA USD 14.99 / 149.99
CAN CAD 19.99 / 199.99
CHE CHF 14.0 / 140.0
CHL CLP 17990 / 179990
CHN CNY 98.0 / 998.0
CIV USD 17.99 / 179.99
CMR USD 17.99 / 179.99
COD USD 14.99 / 149.99
COG USD 17.99 / 179.99
COL COP 69900.0 / 699900.0
CPV USD 14.99 / 149.99
CRI USD 14.99 / 149.99
CYM USD 14.99 / 149.99
CYP EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
CZE CZK 399.0 / 3990.0
DEU EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
DMA USD 14.99 / 149.99
DNK DKK 129.0 / 1299.0
DOM USD 14.99 / 149.99
DZA USD 14.99 / 149.99
ECU USD 14.99 / 149.99
EGY EGP 799.99 / 7999.99
ESP EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
EST EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
FIN EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
FJI USD 14.99 / 149.99
FRA EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
FSM USD 14.99 / 149.99
GAB USD 14.99 / 149.99
GBR GBP 14.99 / 149.99
GEO USD 17.99 / 179.99
GHA USD 17.99 / 179.99
GMB USD 14.99 / 149.99
GNB USD 14.99 / 149.99
GRC EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
GRD USD 14.99 / 149.99
GTM USD 14.99 / 149.99
GUY USD 14.99 / 149.99
HKG HKD 118.0 / 1188.0
HND USD 14.99 / 149.99
HRV EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
HUN HUF 6990 / 69990
IDN IDR 299000 / 2999000
IND INR 1499.0 / 14900.0
IRL EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
IRQ USD 14.99 / 149.99
ISL USD 17.99 / 179.99
ISR ILS 49.9 / 499.9
ITA EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
JAM USD 14.99 / 149.99
JOR USD 14.99 / 149.99
JPN JPY 2500 / 25000
KAZ KZT 8990.0 / 89990.0
KEN USD 17.99 / 179.99
KGZ USD 14.99 / 149.99
KHM USD 14.99 / 149.99
KNA USD 14.99 / 149.99
KOR KRW 25000 / 229000
KWT USD 14.99 / 149.99
LAO USD 14.99 / 149.99
LBN USD 14.99 / 149.99
LBR USD 14.99 / 149.99
LBY USD 14.99 / 149.99
LCA USD 14.99 / 149.99
LKA USD 14.99 / 149.99
LTU EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
LUX EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
LVA EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
MAC USD 14.99 / 149.99
MAR USD 17.99 / 179.99
MDA USD 17.99 / 179.99
MDG USD 14.99 / 149.99
MDV USD 14.99 / 149.99
MEX MXN 299.0 / 2999.0
MKD USD 14.99 / 149.99
MLI USD 14.99 / 149.99
MLT EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
MMR USD 14.99 / 149.99
MNE EUR 12.99 / 129.99
MNG USD 14.99 / 149.99
MOZ USD 14.99 / 149.99
MRT USD 14.99 / 149.99
MSR USD 14.99 / 149.99
MUS USD 17.99 / 179.99
MWI USD 14.99 / 149.99
MYS MYR 69.9 / 699.9
NAM USD 14.99 / 149.99
NER USD 14.99 / 149.99
NGA NGN 24900.0 / 249900.0
NIC USD 14.99 / 149.99
NLD EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
NOR NOK 199.0 / 1990.0
NPL USD 17.99 / 179.99
NRU USD 14.99 / 149.99
NZL NZD 29.99 / 299.99
OMN USD 14.99 / 149.99
PAK PKR 3900.0 / 39900.0
PAN USD 14.99 / 149.99
PER PEN 69.9 / 699.9
PHL PHP 999.0 / 9990.0
PLW USD 14.99 / 149.99
PNG USD 14.99 / 149.99
POL PLN 69.99 / 699.99
PRT EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
PRY USD 14.99 / 149.99
QAT QAR 49.99 / 499.99
ROU RON 79.99 / 799.99
RUS RUB 1290.0 / 12990.0
RWA USD 14.99 / 149.99
SAU SAR 59.99 / 599.99
SEN USD 17.99 / 179.99
SGP SGD 19.98 / 199.98
SLB USD 14.99 / 149.99
SLE USD 14.99 / 149.99
SLV USD 14.99 / 149.99
SRB EUR 17.99 / 179.99
STP USD 14.99 / 149.99
SUR USD 14.99 / 149.99
SVK EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
SVN EUR 17.99 / 179.99 -> D33 EUR 14.99 / 149.99
SWE SEK 199.0 / 1995.0
SWZ USD 14.99 / 149.99
SYC USD 14.99 / 149.99
TCA USD 14.99 / 149.99
TCD USD 14.99 / 149.99
THA THB 499.0 / 4990.0
TJK USD 14.99 / 149.99
TKM USD 14.99 / 149.99
TON USD 14.99 / 149.99
TTO USD 14.99 / 149.99
TUN USD 14.99 / 149.99
TUR TRY 799.99 / 7999.99
TWN TWD 490 / 4990
TZA TZS 39900.0 / 399900.0
UGA USD 17.99 / 179.99
UKR USD 17.99 / 179.99
URY USD 14.99 / 149.99
UZB USD 14.99 / 149.99
VCT USD 14.99 / 149.99
VEN USD 14.99 / 149.99
VGB USD 14.99 / 149.99
VNM VND 499000 / 4999000
VUT USD 14.99 / 149.99
XKS EUR 17.99 / 179.99
YEM USD 14.99 / 149.99
ZAF ZAR 299.99 / 2999.99
ZMB USD 17.99 / 179.99
ZWE USD 17.99 / 179.99
```

## 5. Localizations (words taken verbatim from the app's String Catalog, no new words)

Group name = `plan.status.active`; subscription display names = `plan.monthly` / `plan.yearly`; description =
`plan.unlimited` (both plans have the same features, D33). All fit Apple's limits (name 30, description 55). App Store
Connect has no es-419 (es-MX serves Latin America), so 13 store locales cover the fourteen localizations.

| Store locale | Group | Display names | Description |
|---|---|---|---|
| en-US | Bello Hub Pro | Monthly / Yearly | Unlimited client registrations |
| en-GB | Bello Hub Pro | Monthly / Yearly | Unlimited client registrations |
| pt-BR | Bello Hub Pro | Mensal / Anual | Cadastros de clientes ilimitados |
| pt-PT | Bello Hub Pro | Mensal / Anual | Registos de clientes ilimitados |
| es-MX | Bello Hub Pro | Mensual / Anual | Registros de clientes ilimitados |
| es-ES | Bello Hub Pro | Mensual / Anual | Registros de clientes ilimitados |
| it | Bello Hub Pro | Mensile / Annuale | Registrazione clienti illimitata |
| fr-FR | Bello Hub Pro | Mensuel / Annuel | Fiches clients illimitées |
| de-DE | Bello Hub Pro | Monatlich / Jährlich | Unbegrenzte Registrierungen |
| tr | Bello Hub Pro | Aylık / Yıllık | Sınırsız müşteri kaydı |
| id | Bello Hub Pro | Bulanan / Tahunan | Pendaftaran klien tanpa batas |
| hi | Bello Hub Pro | मासिक / वार्षिक | असीमित क्लाइंट रजिस्ट्रेशन |
| ar-SA | Bello Hub Pro | شهري / سنوي | تسجيل عدد غير محدود من العملاء |

Non-English values carry the catalog's `needs_review` state, which D41 / docs/07 say is information, not a gate.

Awaiting bellohub-copywriter and bellohub-marketing-writer review (English drafts, not published):
- Alternative display names "Bello Hub Pro Monthly" / "Bello Hub Pro Yearly" (if "Monthly" alone reads too bare in
  Settings > Subscriptions).
- Group custom app name: none proposed (the app name "Bello Hub" is used).
- Review note for App Review (EN, internal, not shown to customers): "Bello Hub Pro removes the limit of 10 free client
  registrations. Both plans unlock the same features. To reach the paywall, add an 11th client, or open More > Your plan."

## 6. Age rating answers (from the product facts)

All content descriptors NONE / false: violence (cartoon, realistic, prolonged), sexual content and nudity (both), profanity,
horror, mature or suggestive themes, alcohol/tobacco/drugs, simulated gambling, contests, guns, gambling, loot boxes,
dating, advertising (no ads, docs/store/app-privacy.md), messaging and chat (WhatsApp opens outside the app), social
media, shared location (no location read), unrestricted web access (links open in Safari via openURL, no in-app browser),
parental controls, age assurance; kidsAgeBand null (not a kids app); overrides NONE.

Judgment calls, flagged for the owner:
- **medicalOrTreatmentInformation NONE** and **healthOrWellnessTopics false**: the app gives no medical or wellness
  information; it organizes her own records and flags only what she wrote (positioning: organizer, not clinical). If
  Apple reads aesthetic-health records as treatment information, the answer becomes INFREQUENT.
- **userGeneratedContent false**: clients send booking requests to one professional (like a contact form); nothing a user
  writes is shown to other app users. Her booking page is her own business listing on the web.
Expected result: 4+.

## 7. Category proposal (not set: owner's choice)

Primary **Business** (scheduling and client management for solo professionals; where salon and booking tools for the
pro side are listed). Secondary **Productivity** (agenda and records). Not Health & Fitness or Medical: it would contradict
the organizer-not-clinical positioning and invite stricter review.

## 8. Left for the owner

1. Allow App Store Connect writes for the store agent (section 2), then the agent runs section 3.
2. Grace period length (16 days proposed), EUR price for BIH/MNE/SRB/XKS, category.
3. Subscription availability (which territories sell the plan) together with app availability (D43).
4. App Privacy answers: no API (docs/14 item 8).
