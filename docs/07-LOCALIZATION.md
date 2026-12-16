# 07 · Localization

**Ten languages, fourteen localizations, from the first screen** (D24). Market priority is English first (`en`, `en-GB`), then Brazil (`pt-BR`), then every other localization (D65, which replaces the "Brazil and Europe first" order of D36 for language work). Regions, laws, channels and rollout are in `16-MARKETS.md`; this file is about language, formatting and how strings are built.

Localization is not translation at the end: **every string is written in all fourteen localizations in the same change that adds it** (`CLAUDE.md` §5), the build fails otherwise (`scripts/check-strings.sh`, created in S1), and S11 is the review pass.

## 1. The localizations

| Id | Language | Where it is used | Direction | Address and tone | How it is made |
|---|---|---|---|---|---|
| `pt-BR` | Portuguese (Brazil) | Brazil | LTR | *você*, friendly, direct; the first market after English (D65). *Ficha* is the client record, *registro* one visit (§4.2) | Adapted natively from the English master |
| `pt-PT` | Portuguese (Portugal) | Portugal | LTR | warm and polite, **avoids "você"** ("a sua marcação") | Written natively (not a copy of pt-BR) |
| `es-MX` | Spanish (Mexico) | Mexico, US Spanish speakers | LTR | *tú*, friendly | Written natively |
| `es-419` | Spanish (Latin America) | Argentina, Colombia, Chile, Peru, rest of Latin America | LTR | *tú*-neutral (voseo is **not** used in v1) | **Derived** from `es-MX` (§2.3) |
| `es` | Spanish (Spain) | Spain | LTR | *tú*, friendly | Written natively |
| `en` | English (US) | United States; also the **source language** of the catalog | LTR | friendly and short; **the master of every text** (D65, §4) | Written first |
| `en-GB` | English (UK) | UK, Ireland, Australia, New Zealand, South Africa, India | LTR | friendly, British spelling (*colour, organise, programme*) | **Derived** from `en` (§2.3) |
| `it` | Italian | Italy | LTR | app: *tu*; client web pages: *tu* (beauty sector register) | Written natively |
| `fr` | French | France (also Belgium, Switzerland, Canada fall back to it) | LTR | **vous** everywhere | Written natively |
| `de` | German | Germany, Austria, Switzerland | LTR | app for the professional: *du*; **client web pages and every legal text: *Sie*** (§4.6) | Written natively |
| `tr` | Turkish | Turkey | LTR | polite *siz* | Written natively |
| `id` | Indonesian | Indonesia | LTR | app: *kamu*; client web pages and every legal text: *Anda* (§4.6) | Written natively |
| `hi` | Hindi (Devanagari) | India | LTR | polite *आप*; common English loanwords written in Devanagari where Hindi equivalents sound stiff (*अपॉइंटमेंट*, *क्लाइंट*) | Written natively |
| `ar` | Arabic (Modern Standard, Gulf-friendly vocabulary) | Saudi Arabia, UAE (and any Arabic device) | **RTL** | polite, plain; **no gendered second person** to anyone (COPY-01, §4.1): verbal nouns and impersonal forms |  Written natively |

Rules for every language: no machine-translation tone; no literal copies of English sentence structure; same warmth and brevity as `01-PRODUCT.md` voice; errors say what happened and how to fix it. Ask yourself of each string: *would a professional in that country say it this way to a client?*

> **D41 (2026-10-08): no human review is planned.** `needs_review` stays on every string because it is true; it is information, not a gate.

Mark every string that no native has read as `needs_review` in the catalog (state `needs_review`, the catalog's own mechanism). **`pt-BR` is read by Iago (native) in S3, S6, S10 and S11, and turned to `translated` by the owners only**; Claude Code never promotes a string to reviewed. Until reviewers exist (H10) the app runs in **TestFlight internal only**; public release follows D36.

## 2. iOS implementation

### 2.1 Catalogs and keys
- **String Catalogs**: `Localizable.xcstrings` (source language `en`) and `InfoPlist.xcstrings` (permission texts; display name stays "Bello Hub"). Localizations: `pt-BR`, `pt-PT`, `es-MX`, `es-419`, `es`, `en`, `en-GB`, `it`, `fr`, `de`, `tr`, `id`, `hi`, `ar`. Set `knownRegions` in the project and `CFBundleLocalizations` accordingly (through `Config/App.xcconfig` keys where possible; `check-project-settings.sh` verifies the list).
- **Keys are semantic and hierarchical**: `home.nextUp.title`, `clients.filter.dueToReturn`, `policy.cancel.free24`. Never use the English sentence as the key. `String(localized:)` / `LocalizedStringResource` everywhere, including enum labels and notification texts.
- **Plurals** through catalog plural variations. Languages differ: `pt`, `es`, `it`, `fr`, `de`, `tr`, `en` use `one`/`other` (plus `many` for `fr`, `es`, `it`, `pt` in large-number contexts: let the editor offer the categories); `id` has only `other`; `hi` has `one`/`other`; **`ar` has six categories** (`zero`, `one`, `two`, `few`, `many`, `other`) and every plural key must provide all of them. Never concatenate "1 visit" + "s".
- **Gender and inclusive wording**: no text assumes the gender of the professional or of the client (LANG-01, §4.3). Prefer neutral constructions ("Persona", the person's name; German "Kundschaft", never "Kund:in"); where the grammar needs a gender, use the language's grammatical generic as §4.3 sets it per language, never a doubled "clienta o cliente". Do not use gender stars, colons or slashes in German UI; rephrase.
- **Turkish casing**: never call `.uppercased()`/`.lowercased()` on user-facing text without a locale (`İ`/`ı`); use `localizedUppercase` / `uppercased(with:)`. The design avoids all-caps labels, so this mostly matters for search and sorting.

### 2.2 Resolution and settings
- **UI language** follows iOS (per-app language in Settings is the Apple-recommended switch). `LanguageRegion` chooses the **business region and business localization**, which drive: the language of messages she sends, the default booking-page language, ICS and email language, currency preset, week start, phone format. Add an "Open language settings" row that opens the iOS per-app settings (`UIApplication.openSettingsURLString`).
- **Locale resolution test**: launch with `-AppleLanguages (xx) -AppleLocale xx_YY` for every localization and assert one specific string each. Cases that must be checked and recorded in `PROGRESS.md`: Spain vs Latin America Spanish (`es` vs `es-419` vs `es-MX`), Australia/India/South Africa English falling to `en-GB`, Belgium/Canada/Switzerland French falling to `fr`, Austria/Switzerland German falling to `de`, Arabic regions, and Portuguese in Angola/Mozambique falling to `pt-PT`.
- **Business locale vs device locale**: money uses the business currency, formatted with the reader's locale (D25); dates and times use the reader's locale in the **business time zone**; week start defaults from the region and can be overridden.

### 2.3 Derived localizations (one source of truth)
`es-419` is `es-MX` plus a few overrides; `en-GB` is `en` plus spelling and a few overrides. Do not maintain them by hand. Create `scripts/derive-locales.py` (Python 3, standard library only) that reads `Config/Locale/overrides/es-419.json` and `en-GB.json` and rewrites those two localizations in the catalogs from their parents, marking each `needs_review`. `check-strings.sh` fails when a derived localization is out of date. Keep override files small: a missing word in the override means "same as parent".

### 2.4 Formatting
- Only Foundation format styles with an explicit `Locale` argument (`Decimal.FormatStyle.Currency`, `Date.FormatStyle`, `ListFormatStyle`, `Duration.UnitsFormatStyle`, `PersonNameComponents`). **Never** build dates, money or lists by string concatenation. One `Formatters` type in `Managers/Locale/` owns it; views call it.
- **Do not hard-code expected strings from memory in tests.** For each localization generate the expected value from Foundation with that locale, and add a short list of **hand-verified quirks** as separate tests: `es` and `pt-PT` do not group four-digit numbers (`1234,50 €`), `fr` uses a narrow no-break space as the thousands separator, `hi` uses lakh grouping (`₹1,23,456.00`), `ar` writes Western digits in every region (`ar_SA` and `ar_EG` too) while `ar_MA` keeps `1.234,50` and the 24-hour clock, `de` writes `1.234,50 €`, `tr` `₺1.234,50`, `pt-BR` `R$ 1.234,50` (with a no-break space).
- **`ar` uses Western digits (`latn`) on every surface** (D124): app, booking web, e-mails and push, for times, dates, prices, counts and codes. Why: one `ar` localization serves every Arabic market; the Emirates and the Maghreb already write Western digits; trade on WhatsApp and Instagram is written in them; codes, phone numbers and the prices she types are Western; and the catalog strings and the e-mails (`ar-u-nu-latn`) carry them, so Arabic-Indic digits from `ar_SA` made one screen mix both. Only the numbering system is set: the region keeps its separators and clock. App: `LocaleDigits.westernInArabic` (pure, the one owner) is applied to the interface locale (`InterfaceLanguage.locale`) and to `AppLocalization.locale`, so tests, previews and snapshots agree; the one exception is a numbering system her iPhone locale names itself (her Language & Region > Numbers choice, `@numbers=arab`), which is kept. Web: `intlTag` gives `ar-<REGION>-u-nu-latn` (or `ar-u-nu-latn`) for every `Intl` call and for `makeTranslate`. Every other language, `hi` included, keeps the numerals Foundation and `Intl` choose. Fields that carry data (phone, codes, prices typed by the user) **accept any digit system** and normalize to ASCII digits before storing (`DigitNormalizer`, pure, tested with Arabic-Indic `٠١٢٣٤٥٦٧٨٩`, Extended Arabic-Indic `۰۱۲۳۴۵۶۷۸۹` and Devanagari `०१२३४५६७८९`).
- **Week start and clock** default from Foundation for the region (`Calendar(identifier: .gregorian)` with the region locale, `Locale.hourCycle`) and are stored in `LocalePrefs`, so she can override. Tests assert these known defaults: US Sunday/12 h, BR Sunday/24 h, MX Sunday/12 h, ES Monday/24 h, PT Sunday/24 h, DE Monday/24 h, FR Monday/24 h, IT Monday/24 h, GB Monday/24 h. For other regions the test only asserts the value is the Foundation value (do not assert from memory).
- **Calendar system**: Gregorian everywhere in v1, also for `ar` and `hi`. Do not switch to Hijri or other calendars automatically.
- **Phone numbers** (D154 to D156): store E.164. `PhoneNormalizer` and `PhoneFormatter` ask one engine (`PhoneParsing`): libphonenumber-js with Google's pinned metadata and our strict rules, the same file in the app and on the booking site, run on the device. Nothing is repaired or guessed: text that is not one whole number is refused with a reason and stays in the field. A phone's country is chosen beside the number and is not the business country; the list is every country of the metadata, in a searchable sheet, the suggested one first. `regions.json` keeps business data only. How to call it: `docs/plans/phone/engine-api.md`.
- **Time zones**: appointments are UTC instants plus the business `timeZoneID`. The app renders in the business zone and, when the device zone differs, shows "Business time" under the time. DST tests per `16-MARKETS.md` §3.
- **Sorting and search** use `localizedStandardCompare` and diacritic- and width-insensitive matching (client "María" is found by "maria"; Turkish "İlker" by "ilker"; Arabic names with or without diacritics).

### 2.5 Right-to-left (Arabic) and scripts
- SwiftUI mirrors layouts when the language is right-to-left. You keep it correct by rules: use `leading`/`trailing`, never `left`/`right`; no `.offset(x:)` with a hard-coded sign (use a `layoutDirection`-aware helper `Directional.x(_:)` for motion); `HStack` order is semantic; SF Symbols with a direction are used as `chevron.forward`/`chevron.backward`, `arrow.forward`, etc. (the system mirrors them); symbols that must **not** mirror (clock, check, play, camera, phone) stay plain; images and illustrations that carry direction are mirrored with `flipsForRightToLeftLayoutDirection(true)`; the before/after slider mirrors; the week grid mirrors (the first weekday column is on the right in `ar`); progress bars fill from the leading edge.
- **Bidirectional text**: names, phone numbers, times, URLs and Latin brand names inside Arabic text must not scramble. Wrap interpolated values in Unicode isolates (`\u{2068}` … `\u{2069}`) in message templates and notification texts through one helper (`BidiIsolate.wrap(_:)`, tested). Phone numbers are always shown left-to-right inside RTL text.
- **Fonts**: Fraunces and DM Sans cover Latin and Latin Extended (including Turkish, Vietnamese). They contain no Arabic or Devanagari glyphs; iOS falls back per glyph to the system fonts (SF Arabic, Devanagari system font). Do **not** bundle other fonts in v1. Verify in the Design Catalog and screenshots: baseline alignment, weights that look balanced (use `.semibold` where Fraunces 500 would look thin next to the fallback), and a **line-height multiplier of 1.15** for `ar` and `hi` text (a `Typography` token that reads `Locale.current.language`, tested).
- **Text expansion**: German +35 %, French +25 %, Italian, Portuguese, Spanish and Turkish +20–30 %, Indonesian +15 %; Hindi and Arabic are shorter in width but taller. No fixed text widths; `ViewThatFits`, `lineLimit(nil)` where meaning matters, `minimumScaleFactor` only for numerals. Test with the Double-Length and Accented pseudolanguages, a right-to-left pseudolanguage (Xcode scheme option), and at AX5.

## 3. Settings model

`LocalePrefs`: `businessLocalizationID` (one of the fourteen, default from the device region and language), `regionCode` (a `RegionPreset`), `currencyCode`, `weekStart`, `use24Hour`, `bookingLocaleIDs` (languages the public page offers; the business localization is always on). The preset suggests `bookingLocaleIDs` (for Brazil: `pt-BR` and `en`). Changing the business localization re-renders previews instantly and never rewrites past messages or records. Stored in the vault (non-sensitive), published to `publicProfiles` (`locales`, `defaultLocale`, `currencyCode`, `timeZoneID`, `regionCode`).

## 4. Glossary and vocabulary

**English first (owner, 2026-11-25; D65).** Every text is written in English first; the English is the master and each localization adapts it to its market: same idea, claim and structure, in native words and idiom, never word for word. When the English idea does not land in a market, that market alone carries its own version (it may have its own idea) and the English master stays as it is; the reason is written in the slice's notes. Language form (address, gender, register, the trade's own term) is the translator's call in every localization, English included.

`docs/strings/glossary.csv` is the **single source** for product terms. It currently has columns for `pt-BR, pt-PT, es-MX, es, en` (46 terms). **In S1 extend it** with columns `es-419` (derived), `en-GB` (derived), `it`, `fr`, `de`, `tr`, `id`, `hi`, `ar`, writing each term natively in the product voice, and keep the file the one place where a product term is decided. Rules: one term, one translation, everywhere (app, web, emails, templates).

Fixed choices (do not drift): `pt-PT` *marcação, desmarcar, telemóvel*; `pt-BR` *agendamento, cancelar, celular*; Spain *cita, móvil*; Mexico *cita, celular, inasistencia* (no-show); Italian *appuntamento, annullare, spostare*; French *rendez-vous, annuler, déplacer*; German *Termin, absagen, verschieben*; Turkish *randevu, iptal et, ertele*; Indonesian *janji temu, batalkan, jadwalkan ulang*; Hindi *अपॉइंटमेंट, रद्द करें, समय बदलें*; Arabic *موعد، إلغاء، إعادة جدولة*. The profession's own term for the person she serves (client, patient, student) is chosen in onboarding (`Onb-5-Terminology`) and overrides "client" throughout the **professional** app; the public page uses neutral wording.

### 4.1 Arabic address (COPY-01, decided 2026-11-25)

Arabic speaks to nobody by gender, in the app and in client texts. The catalog had both masculine (حاول، اختر) and
feminine (حاولي، اختاري) commands to the professional. Neither fits: most professionals are women, but the Gulf markets
have many men (barbers, men's salons), and a masculine "generic" to a woman reads cold in an app this personal.
Modern Standard Arabic has a natural neutral register, already the rule of §1, so it is the one rule:

- **Buttons and row titles: the verbal noun** (حفظ، إرسال، إعادة المحاولة، اختيار صورتين، تسجيل الدخول مجددًا).
- **Instructions: يُرجى / يمكن / يلزم + verbal noun** ("يُرجى المحاولة مرة أخرى."، "يمكن اختيار وقت آخر."، "يلزم إدخال
  حرفين على الأقل.")، or a passive / impersonal sentence ("تُحفظ التغييرات تلقائيًا.").
- **Questions: the verbal noun with ؟** ("حذف سجل الموافقة هذا؟"، "الاحتفاظ بهذه المسودة؟"), never هل تريد / هل تريدين.
- Unvoweled pronoun suffixes (ـك، لك، يمكنك، بنفسك) are neutral and fine; never write the kasra or fatha that genders
  them (لكِ، أنتِ، قمتِ). No gendered adjectives about her (متأكدة، متفرغة): rephrase.
- Third person about the client keeps the glossary noun (العميل); this rule is about who the text speaks to.

`check-strings.sh --final` fails on the gendered commands and second-person verbs it can see (both genders, with or
without harakat; `COPY-01` rules in scripts/check-strings.py, the second one for the masculine commands the verb list
lacks: *استخدم*, *احتفظ بـ*, *هل تحتاج / هل تريد*), in the app, on the booking pages and, through
firebase/functions/test/unit/emailLanguage.test.ts, in the e-mails (§4.5, after LANG-05).

### 4.2 Brazilian record terms (COPY-02, decided 2026-11-25)

pt-BR used *ficha*, *registro* and *prontuário* for the same thing. Brazilian beauty professionals say "a ficha da
cliente" for everything they keep about a client; *prontuário* is the clinical word (doctors, clinics) and contradicts
"organizer, not clinician". So, as in the glossary rows "client record" and "treatment record":

- **ficha** = the client's whole record (profile, visits, photos, forms): "Abre a ficha da cliente", "A ficha é mantida".
  In the plural it is everything she keeps about her clients: "Suas fichas continuam seladas neste iPhone".
- **registro** = what she writes about one visit (the treatment record, its fields, drafts, lock and history:
  "Campos do registro", "Este registro está bloqueado"), and a log entry ("registro de consentimento").
- **formulário de saúde** is the health form (the approved wave 8 boards, 2026-12-03; it was *ficha de saúde*): a form
  is *formulário* in the app and on the web, and *ficha* is only the client record. The other languages: LANG-33,
  §4.13. The published legal texts keep *ficha de saúde* until their next version.
- Never *prontuário*; sealed is *selado*, never *lacrado*.

`check-strings.sh --final` fails on *prontuário*, *lacrado*, "registro da cliente", "ficha do atendimento" and *ficha de saúde*
(`COPY-02` rules). Keys still waiting for this pass are listed in `COPY_PENDING` in scripts/check-strings.py and in
docs/agent-notes/flow-copy2.md; that set only shrinks.

### 4.3 Grammatical gender (LANG-01, decided 2026-11-25)

Most professionals are women, but not all: barbers, male aestheticians, men's salons in the Gulf, many of the Indian
market. Their clients are men and women. So **no text in the app, on the booking pages, in e-mails, push or legal
assumes the gender of the professional or of the client**. One exception (owner, D180, 2026-12-05): a profession's own name shows both forms where the language genders it, as pt-BR *Depiladora(o)*; the translator sets the form per language (§4.18). The feminine is allowed only in marketing aimed at a
women-majority niche (an ad, a social post or a landing page for nails, lashes, brows or skin care) in pt-BR, pt-PT,
es, es-MX, es-419, it and fr, when docs/MARKETING.md and the marketing agent approve that campaign; the Appolium site
pages and the App Store listing speak to every professional and stay neutral. In hi and ar marketing stays neutral too.

How each language does it (the client keeps the professional's own term from onboarding; these are the defaults):

| Language | To the professional | About the client |
|---|---|---|
| pt-BR, pt-PT | no adjective or participle that agrees with her: "quando a conexão voltar" (not "quando estiver conectada"), "Prefiro escrever" (not "Escrever eu mesma"), "A conta é sua" (not "Você é a dona"); pt-PT never "lembra-a" / "bloqueia-a" about her | the generic *o cliente / os clientes* (do, ao, pelo, este, um); prefer *cada cliente*, the plural or the name; pronouns *ele* / "os próprios dados" |
| es, es-MX, es-419 | no *sola, lista, tú misma, la dueña*: "por tu cuenta", "La cuenta es tuya", "para una sola persona" | *el cliente / los clientes*; **never *clienta***, never "clienta o cliente" |
| it | no *sola, pronta, te stessa, la titolare*: "L'account è tuo", "per una sola persona" | *il cliente / i clienti* (del, al, dal, questo, un, nessun) |
| fr | *vous* is already neutral; no *seule, prête, la propriétaire* about her: "Le compte est à vous" | *le client / les clients* (du, au, ce, un); never *cliente*; rephrase "Quand doit-elle revenir" as "Quand revoir %@" |
| hi | आप always takes the masculine plural, Hindi's standard generic: *सकते हैं, करते हैं, देखते हैं, जाँचेंगे*; the app never speaks as a gendered "I" (*सुना जा रहा है*, not *मैं सुन रही हूँ*); questions in her voice are impersonal (*क्या मेरा डेटा ले जाया जा सकता है?*) | *क्लाइंट* with masculine plural verbs (*क्लाइंट चुनते हैं*, *दूसरे क्लाइंट*); feminine verbs stay only where the subject is a feminine noun (*फ़ोटो रहती हैं, बुकिंग दिखती हैं*) |
| ar | §4.1 (verbal nouns, يُرجى / يمكن, no gendered harakat) | *العميل / العملاء* with masculine agreement, Arabic's generic; **never العميلة / العميلات** |
| de | *du* is neutral; no feminine noun for her ("Inhaberin"): "Das Konto gehört dir" | *Kundschaft* for the clientele; **one person is *die Person* or the name**, not "die Kundschaft" ("Von der Person gesendet", "schreib der Person") |
| en, en-GB | *you* | *they / their* or "the client", never *she / her* (an example of one real dictated note may say "She responded well") |
| tr, id | no grammatical gender; never *Hanım*, *Bayan* or *Ibu* as a default address | *müşteri*, *klien* |

`check-strings.sh --final` fails on what a script can see (`LANG-01` rules in scripts/check-strings.py): the
feminine client forms above in pt, es, it, fr and ar, Hindi feminine verbs with आप or a client, the feminine nouns
and adjectives for her listed above, and *she / her* in en (examples in `LANG_EXAMPLES` are exempt). Keys whose file
another slice was editing are in `LANG_PENDING`, with the agent note its comment names; that set only shrinks.

### 4.4 The client's record and one visit's record (LANG-02, decided 2026-11-25)

Each language has one word for everything kept about a client (glossary "client record") and another for what she
writes about one visit (glossary "treatment record"); the two never swap, and neither names a form. Clinical words
(*prontuário, expediente, rekam, उपचार*) are not used: Bello Hub is an organizer, not a clinic.

| Language | Client's whole record | One visit's record | A form (booking form, its key, templates) |
|---|---|---|---|
| en | record ("the client's record") | record / treatment record | form |
| pt-BR | ficha (§4.2) | registro | formulário (*formulário de saúde* = health form) |
| pt-PT | ficha | registo | formulário (*questionário de saúde* = health form) |
| es, es-MX, es-419 | ficha (never *expediente*) | registro | formulario (*cuestionario de salud* = health form) |
| it | scheda / scheda cliente (bare *scheda* is always this one) | **scheda trattamento**, always qualified (a large title that must fit says "Campi trattamento") | modulo (*questionario salute* = health form) |
| fr | **dossier**, never *fiche* (also "10 dossiers gratuits") | fiche de soin; *fiche* alone only inside the visit flow | formulaire (*questionnaire santé* = health form) |
| de | Akte | Eintrag; *Behandlungseintrag* in titles; fields are *Eintragsfelder* | Formular / Bogen (*Anamnesebogen* = health form) |
| tr | müşteri dosyası | uygulama kaydı / kayıt | form |
| id | **berkas klien** (never *rekam*, a calque of *rekam medis*) | catatan perawatan / catatan | formulir |
| hi | क्लाइंट का रिकॉर्ड | ट्रीटमेंट रिकॉर्ड | फ़ॉर्म |
| ar | سجل العميل | سجل الجلسة | نموذج / استمارة صحية |

`LANG-02` rules in scripts/check-strings.py fail on the misuses a script can see (es *expediente*, "Campos de la
ficha" for the visit fields, it *scheda del trattamento* / "Campi della scheda", fr "fiches gratuites" / "Nouvelle
fiche", de "Felder der Akte", id *rekam*, a form called *ficha / scheda / fiche*); hi *उपचार* in any form is a `LANG-03`
rule (§4.5).

**One word for the visit (LANG-12, decided 2026-11-30).** The visit itself (the treatment done and its record: the
Incident sheet's link, a summary, "at this visit", the visit fields) uses the word of `visitDetail.title` and nothing
else: pt-BR/pt-PT *atendimento* (masculine: *Sem atendimento vinculado/associado*, *o primeiro atendimento*), es/es-MX
*visita*, it *visita*, fr *visite*, de *Besuch*, tr *ziyaret*, id *kunjungan*, hi *विज़िट*, ar *الزيارة*. Never the
booking word (pt *agendamento*/*marcação*, es *cita*, it *appuntamento*, fr *rendez-vous*, de *Termin*, tr *randevu*,
hi *अपॉइंटमेंट*, ar *موعد*) and never *sessão/séance* (a session is one visit of a series). The English master says
"visit" for both; the localization picks by meaning: what was booked or moved is the appointment, what was done and
written down is the visit. A visit to come back for is the follow-up (pt-BR *retorno*). Kept on purpose: the glossary's
badge "Primeira visita" (LANG-10) and home visit (D116).

### 4.5 Native review of every localization (2026-11-25)

| Language | Address: professional / clients | Register and trade words (what a professional there really says) |
|---|---|---|
| en / en-GB | you / you | short, warm, plain; US spelling in `en`, British in `en-GB` (derived) |
| pt-BR | você / você | "agendamento, horário, atendimento, ficha, retorno"; *selado* not *lacrado* |
| pt-PT | no *você* (verb or "o seu") / same | "marcação, desmarcar, telemóvel, registo, ficheiro, guardar"; avoid the 3rd-person object pronoun *-a* about her |
| es | tú / tú (beauty trade in Spain uses *tú* with clients) | "cita, móvil, coste, rellenar"; *vosotros* only in plural address |
| es-MX, es-419 | tú / tú (no voseo) | "cita, celular, agendar, llenar, inasistencia" |
| it | tu / tu | "appuntamento, scheda cliente, scheda trattamento, patch test, richiamo" |
| fr | vous / vous | "rendez-vous, dossier client, fiche de soin, prestation, test cutané" |
| de | du / Sie | "Termin, absagen, Akte, Eintrag, Kundschaft (collective) or die Person (one)"; no gender stars |
| tr | siz / siz | "randevu, iptal, müşteri dosyası, uygulama kaydı, uzman"; polite imperative (*deneyin*), never *sen* forms; the professional is *uzman* (LANG-03 below) |
| id | kamu / Anda | "janji temu, berkas klien, catatan perawatan, layanan" |
| hi | आप / आप | Devanagari loanwords the trade uses (अपॉइंटमेंट, क्लाइंट, बुकिंग, ट्रीटमेंट); आप + masculine plural (§4.3); treatment is always *ट्रीटमेंट* (LANG-03 below) |
| ar | neutral (§4.1) / neutral | Modern Standard with Gulf-friendly words (موعد، الجوال، سجل العميل); Arabic punctuation |

**LANG-03 (decided 2026-11-25): one word for the professional and for the treatment, app, web, e-mails and legal alike.**

- **tr: the professional is *uzman*, never *profesyonel*.** It is the trade's own word (güzellik uzmanı, cilt bakım uzmanı,
  kirpik uzmanı, tırnak uzmanı), the word Turkish booking pages use for the person you book with ("Uzman tarafından iptal
  edildi"), and the one the legal texts already used (*veri sorumlusu uzmandır*). *Profesyonel* is an adjective in
  Turkish ("profesyonel ürün"); as a noun for her it reads translated. A health professional stays qualified (*sağlık
  uzmanı*), so the bare *uzman* is always her. Marketing may still use *profesyonel* as an adjective.
- **hi: the treatment is *ट्रीटमेंट*, never *उपचार*** (उपचार is the doctor's word, §4.4): *ट्रीटमेंट रिकॉर्ड*, *नया ट्रीटमेंट*,
  *ट्रीटमेंट प्लान*, *ट्रीटमेंट की सहमति*, *ट्रीटमेंट का विवरण*, *ट्रीटमेंट के बाद की देखभाल* (aftercare, glossary).
  *ट्रीटमेंट* takes masculine agreement (*आपके ट्रीटमेंट में*).

`LANG-03` rules in scripts/check-strings.py fail on tr *profesyonel* and hi *उपचार* in the app, the booking pages and
the e-mails; scripts/check-legal-status.py checks both in the legal texts. LANG-01 for Hindi also fails on
*आपकी क्लाइंट* (the client is *आपके क्लाइंट*, masculine generic).

**LANG-04 (decided 2026-11-25): Apple's account is called what Apple calls it on iOS 26**, never the old "Apple ID":
en/en-GB/de *Apple Account* (de: *der Apple Account*, no hyphen: *mit demselben Apple Account*), pt-BR/pt-PT *Conta Apple*
(feminine: *outra Conta Apple, a mesma*), es/es-MX/es-419 *Cuenta de Apple* (feminine), it *Account Apple* (masculine),
fr *compte Apple* (capital only at the start of a title), tr *Apple Hesabı* (*Apple Hesabınız, Apple Hesabına*, no
apostrophe), id *Akun Apple*, hi *Apple खाता* (oblique *Apple खाते* before से / के), ar *حساب Apple*. Glossary row
"Apple Account"; app, booking pages, legal texts and store texts alike. A `LANG-04` rule in scripts/check-strings.py
fails on *Apple ID, ID Apple, ID de Apple, Apple-ID, identifiant Apple, Apple Kimliği, معرّف Apple* in every
localization (Swift doc comments and translator comments are not visible and are not checked).

**LANG-05 (decided 2026-11-25): `en` is American English everywhere, `en-GB` British.** D65 makes US English the master,
so the app, the booking pages and the e-mails say *canceled, canceling* (and *cancellation*, the same in both), and en-GB
says *cancelled, cancelling*. en-GB is never written by hand for spelling: the whole-word list in
`Config/Locale/en-GB-spelling.json` (canceled, canceling, labeled, traveled, modeled ...) is applied to every derived
en-GB text by scripts/derive-locales.py (app), web/scripts/derive-locales.py (booking pages) and
firebase/functions/src/messaging/britishSpelling.ts (e-mails; a unit test keeps it equal to the JSON). Words outside
that list (colour, organise, towards, waiting list, holiday) stay in the en-GB override files. A `LANG-05` rule in
scripts/check-strings.py fails on *cancelled / cancelling* in en (app, booking pages, e-mails); the en-GB rule already
fails on the American spellings it can see.

**LANG-06 (decided 2026-11-26): one spelling of "email" per localization** (glossary row "email"). en and en-GB write
*email* (AP and Apple's US style; GOV.UK and the UK press write *email* too, so en-GB needs no override); it *email*
(feminine: *l'email, un'email, le email*), the form Italian apps and Apple use, and id *email* (KBBI). pt-BR, pt-PT and fr
keep *e-mail*; de *E-Mail* (*E-Mail-Adresse*); es, es-MX and es-419 *correo* (*correo electrónico* when it must be explicit);
tr *e-posta*; hi *ईमेल* (never *ई-मेल*); ar *البريد الإلكتروني*. `LANG-06` rules in scripts/check-strings.py fail on the
other spellings in the app, the booking pages, the e-mails and (through check-legal-status.py) the legal texts; a
`{email}` placeholder is not a word.

**LANG-07 (decided 2026-11-26): fr the treatment plan is *programme de soins*.** In France *plan de soins* is the nurse's
care plan (plan de soins infirmiers, hospital and EHPAD vocabulary), which contradicts "organizer, not clinician"; an
institut sells and follows *un programme* (programme de 6 séances, programme personnalisé). Titles say *Programme de
soins* (*Nouveau programme de soins*, *Programmes de soins* in the export), running text *le programme* (masculine like
*plan*, so *terminé, arrêté, il continue* stay). A `LANG-07` rule fails on *plan(s) de soin(s)* in fr. *Plans* for
Apple Maps is another word and is not matched.

**LANG-08 (decided 2026-11-26): one name for the quick replies, and only they carry it.** The ready-made messages are
called what WhatsApp Business calls them: tr *Hızlı yanıtlar* (not *Hazır yanıtlar*), hi *त्वरित जवाब* (*जवाब* as in
WhatsApp's *जवाब दें*; not *त्वरित उत्तर*). The chips of a record field (glossary "field options",
recordTemplate.answers.*) must not read as the same feature. Since wave 8 (2026-12-03) they are *options* in every
localization (*Options, Opções, Opciones, Opzioni, Optionen, Seçenekler, Opsi, विकल्प, الخيارات*; they were
*suggested answers*): an answer is only what a client sends. Help's subtitle (help.subtitle) says *answers to common questions, or write to us* (*Respostas às
dúvidas mais comuns*, *Sık sorulan soruların yanıtları*, *आम सवालों के जवाब* ...): support is an inbox (D79), so
"write", not "talk". **The English master follows (copywriter, 2026-11-26):** en had "Quick answers" for both the chips
and Help, one word from "Quick replies"; Help now says *Answers to common questions*, and id and ar align (they had *Jawaban cepat* / *إجابات سريعة* in both places). `LANG-08` rules fail on tr *Hazır yanıt* and
hi *त्वरित उत्तर* / *झटपट जवाब*.

**LANG-09 (decided 2026-11-26): hi save is *सहेजें*** (*सहेजा गया, सहेज लिया गया, अपने आप सहेज लिए जाते हैं*), the
word iOS itself uses in Hindi and already in a hundred keys; never the loan *सेव करें / सेव हो गया*, app and booking
pages alike. A `LANG-09` rule fails on *सेव* not followed by ा (so *सेवा*, service, passes).

**LANG-10 (decided 2026-11-26): the New badge names the visit where an adjective would gender the person.**
clients.badge.new and clients.filter.new (en "New") sit next to one person's name, so *Novo / Nuevo / Nuovo / Nouveau /
नया / جديد* would gender them. pt-BR and pt-PT *Primeira visita*, es *Primera visita*, fr *Première visite* and hi *पहली
विज़िट* are the trade's natural words and stay. it says ***Prima volta***: *prima visita* is the medical first
consultation (a CUP booking word); the booking page says *primo appuntamento*. ar says ***أول زيارة*** (the idafa
natives use), not the translated *زيارة أولى*. de *Neu*, tr *Yeni*, id *Baru* have no gender. The profession tag
firstVisit uses the same words. `LANG-10` rules fail on it *prima visita* and ar *زيارة أولى*.

**LANG-11 (decided 2026-11-26): one name for a check-in, never the follow-up's.** What a client sends after a visit (how
they feel, a note, a photo, glossary "check-in") had three or four names per language, and in es-MX, es and ar the same
word as the follow-up (*Seguimiento*, *متابعة*), so "¿Eliminar este seguimiento?" read as deleting a follow-up. Now:
pt-BR, es-MX (es-419), it, en keep the loanword *check-in*, already the word of their push, settings and Plan rows;
pt-PT *notícias* (*estas notícias*, *Notícias depois da visita*, *um link para o cliente dar notícias*); es (Spain)
*respuesta tras la visita* (feminine: *esta respuesta*, *Respuestas tras las visitas*), the word its push already used;
fr *nouvelles*; de *Rückmeldung*; tr *durum bildirimi* (*check-in* is the hotel's and the airport's word in Turkish);
id *kabar*; hi *हालचाल*; ar *رد بعد الزيارة* (masculine: *هذا الرد*; the plan feature said *تسجيلات حضور*, an
attendance check-in). Her own action (checking in on a client) stays a verb: *pedir notícias, preguntar cómo sigue,
nachfragen, الاطمئنان*. `LANG-11` rules fail on the loanword in pt-PT, es, fr, de, tr, id, hi and ar, and (a
`CONTEXT_RULES` rule, which reads the English) on *seguimiento* in es / es-MX and *متابع* in ar where the English
says check-in and not follow-up.

**LANG-12 (decided 2026-11-26): the ten free clients are "free registrations" in every place** (glossary "free
registration", D42): the paywall title, the Clients counter, the Home card and Help use one noun. it *registrazioni
gratuite* (the paywall said *10 clienti gratuiti*); hi *मुफ़्त रजिस्ट्रेशन* in the app (Help said *पंजीकरण*, which stays for a licence registration in
Credentials and in the legal texts' formal register); fr *dossiers gratuits* (LANG-02). Rules fail on it *clienti gratuiti* and hi
*मुफ़्त पंजीकरण*.

**LANG-13 (decided 2026-11-26): tr consent is *onam*, never *onay*.** The glossary said *Onam*, the health screens
*Onaylar, Uygulama onayı, Fotoğraf onayı*. *Onam* is the salon's own word (*onam formu* for lasers, lashes, permanent
make-up) and *onay* is already a booking's approval and confirmation (*Onaylandı, Onay bekliyor, Onayla*), so one
screen said "approvals" for consents. Now *Sağlık ve onamlar, Onamlar, Uygulama onamı, Veli onamı, Fotoğraf onamı,
Onam ekle, onam vermek*. A `CONTEXT_RULES` rule fails on *onay* where the English says consent(s).

**LANG-02, health form (decided 2026-11-26):** a text about a form is never written with the client record's bare
word: pt-BR *formulário de saúde* (since 2026-12-03, §4.2), the others as in LANG-33 (§4.13); the form templates are
*formulários*. A `CONTEXT_RULES` rule fails on bare *ficha* / *scheda* where the English says form and not record.
it *schede* alone is the client records, so the visit records are *schede trattamento* in lists too.

**LANG-14 (decided 2026-11-26): tr never puts a suffix or a question particle right after a name placeholder** (the
legal rule of §4.6, now in the app): *mi / mı / mu / mü* follows the name's last vowel, so "Bu %@ mi?" is wrong for
Burcu or Can. Write *Bu randevu %@ için mi?*, *%@ adlı müşterinin dosyasında*. A `LANG-14` rule fails on a particle
after `%@` or `{name}`.

**LANG-15 (decided 2026-11-26, copywriter w5-copy3): the booking link carries the booking page's word.** The link
opens the page, and the page was already *halaman pemesanan / बुकिंग पेज / صفحة الحجز* in some forty keys, while the
link was split between *tautan janji temu / अपॉइंटमेंट लिंक / رابط المواعيد* (the glossary) and *tautan pemesanan /
बुकिंग लिंक / رابط الحجز* (Help, Account, onboarding, the Help page). Now id *tautan pemesanan*, hi *बुकिंग लिंक*, ar
*رابط الحجز* everywhere (glossary rows "booking link" and the new "booking page"). On the client pages id *halaman janji
temu* stays for the client's own appointment page (Bk-9), another page. `LANG-15` rules fail on the old forms, and es
*registros gratis* fails in Spain (LANG-12: *registros gratuitos*; *gratis* is es-MX's word).

**LANG-16 (decided 2026-11-26, translator w5-copy3): an iOS name is what iOS shows, in that language.** A text
that names an iOS setting, section or button (the accessibility mail, the accessibility statement, an instruction)
writes it as iOS 26 Settings writes it, checked against the strings of iOS's own AccessibilitySettings bundle (the
simulator runtime on the Mac, not memory). **iOS 26 renamed Button Shapes to Show Borders** (*Mostrar Bordas, Mostrar
bordas, Mostrar bordes, Contornos visibles, Mostra bordi, Afficher les contours, Rahmen einblenden, Sınırları Göster,
Tampilkan Tepi, बॉर्डर दिखाएँ, إظهار الحدود*); the English master follows (a name, not a wording: the API is still
`buttonShapesEnabled`). Names that memory got wrong: pt-PT *Controlo por manípulos, Negrito, Distinguir sem cor, Esbater
luzes intermitentes*; es-MX *Negritas, Aumentar el contraste, Invertir (inteligente / clásico), Atenuar luces
parpadeantes, Modo obscuro* (Apple's Latin American words); es *Atenuar las luces destellantes*; it *Modalità scura,
Differenzia senza colore*; fr *Police plus grande, Obscurcir les flashs*; de *Ohne Farben differenzieren, Umkehren -
Intelligent / - Klassisch, Flackerndes Licht dimmen*; tr *Anahtarla Denetim, Büyük Metin, Kontrastı Artır, Renk Olmadan
Farklılaştır, Tersine Çevir, Soluklaştır*; id *Kontrol Pengalihan, Teks yang Lebih Besar, Tambah Kontras, Pembalikan,
Cahaya Kilat*; hi *गति घटाएँ, पारदर्शिता घटाएँ, इंवर्ट, फ़्लैशिंग लाइट डिम करें*; ar *التعليق الصوتي* (VoiceOver), *التحكم
بالصوت, التمييز دون لون, النمط الداكن*. With it, per language:

- **Accessibility, the concept and iOS's section.** de *Barrierefreiheit* for the concept (the Help row, the web link,
  *Erklärung zur Barrierefreiheit*, the BFSG word) and *Bedienungshilfen* only where the text means iOS's section (the
  mail line *Aktive Bedienungshilfen*); ar the same split, *إمكانية الوصول* and *تسهيلات الاستخدام*. **hi says
  *ऐक्सेसिबिलिटी* for both**, the word of iOS's Settings: *सुलभता* first reads as "easy to get" (सुलभ), which made
  "सुलभता की समस्या" an availability problem. Glossary row "accessibility".
- **hi share (glossary "share (share sheet)"):** a control or an instruction that opens the iOS share sheet says
  *शेयर करें / शेयर हो गया*, iOS's own Share button; *साझा* stays for what the client can see in Bello Hub (*क्लाइंट के
  साथ साझा*, shared products and photos) and for data that is never shared (*किसी के साथ साझा नहीं करता*). hi Undo is
  iOS's *पहले जैसा करें*.
- **tr buttons in the stem, sentences in *-in*.** A button, a row that acts, a link or a setting name is the bare stem,
  as iOS and the app's neighbours write it (*Desteğe yaz, Geri bildirim gönder, Erişilebilirlik sorunu bildir, Saat seç,
  Randevu al*); a heading or a sentence that asks something of the person is the polite *-in* (*Gün ve saat seçin,
  Hangi ekranda olduğunuzu yazın*). The e-mails follow the same split.
- **es-MX settings** are *opciones* in running text (*Opciones de accesibilidad activadas*): *Configuración* is the name
  of the Settings app there and would read as one.
- **fr apostrophe: one convention per surface.** The app writes the typographic *’* (as iOS's French does); the booking
  pages and the legal files keep the straight *'* they are written in. A new string follows its surface.
- **id "write to us"** is *Kirim email ke kami* where the channel is the inbox (D79); *Hubungi kami* stays for a
  generic contact.

`LANG-16` rules in scripts/check-strings.py fail on the old setting names (Button Shapes in every language, tr
*Karşıtlığı Artır / Anahtar Denetimi*, id *Tingkatkan Kontras / Kontrol Alih*, ar *التحكم الصوتي / التمييز بدون لون*,
hi *सुलभता / मोशन कम करें*) in the app, the booking pages, the e-mails and the legal texts, and (a `CONTEXT_RULES` rule)
on hi *साझा* in a share-sheet control.

**LANG-17 (decided 2026-11-27, translator w5-t7a): one "Mark as" verb per language, the one iOS uses.** iOS Mail and
Podcasts say *पठित के रूप में चिह्नित करें* and *تمييز كمقروءة* (checked in the iOS 27.2 simulator runtime's
MailVIPWidget and Podcasts bundles). The catalog had hi *चिह्नित* and *मार्क*, ar *تحديد*, *تعليم* and *وضع علامة* for the
same act, one per screen. Now hi buttons say *<state> के रूप में चिह्नित करें* (*पूरा हुआ के रूप में चिह्नित करें*,
*निपटाया गया के रूप में चिह्नित करें*) and toasts *<state> के रूप में चिह्नित* / *… चिह्नित नहीं हो सका*; ar buttons *تمييز
كمكتمل / كمؤكَّد / كمعالَج*, toasts *تم التمييز كـ…* / *تعذّر التمييز كـ…*. Marking a no-show stays *تسجيل عدم الحضور*
in ar (registering, not marking); *تحديد* stays for selecting. The other languages already had one verb each (glossary
"mark as"). `LANG-17` rules fail on hi *मार्क* and ar *تعليم / وضع علامة / تحديد كم…*.

**LANG-18 (decided 2026-11-27): hi the waitlist is *प्रतीक्षा सूची*.** It is iOS's word (7 uses against 2 for
*वेटलिस्ट*), the screen title, the Alerts title and every booking page; *वेटलिस्ट* is the American "waitlist"
transliterated, which Indian English does not say (it says waiting list). Glossary "waitlist"; the four app uses
followed. The legal texts in force say *वेटलिस्ट* and keep it until their next version. A `LANG-18` rule fails on
*वेटलिस्ट* in the app and the booking pages.

**LANG-19 (decided 2026-11-27): hi archive is *आर्काइव***, the word iOS uses for archiving (*आर्काइव करें, आर्काइव किया
गया*; a chip or a filter says *आर्काइव में*). The Clients screens said *संग्रहित*, which iOS uses for "stored" (passwords,
data), so "Archived" read as "Saved". Glossary "archive"; a `CONTEXT_RULES` rule fails on *संग्रहित / संग्रहीत* where
the English says archive.

**LANG-20 (decided 2026-11-27): de a failure names its object or its action, never starts with *Konnte nicht*.** The
iOS 27 German strings write "<Objekt> konnte nicht … werden" (337 short strings) or "<Vorgang> fehlgeschlagen" (736),
and a subjectless "Konnte nicht …" only 8 times. So: *Foto konnte nicht gespeichert werden*, *Person konnte nicht von der
Warteliste entfernt werden* (one person is *die Person*, §4.3), *Termin konnte nicht zur Buchungsseite hinzugefügt
werden*; where the English says "it" and no short noun fits, the action: *Entfernen fehlgeschlagen*, *Hinzufügen zur
Akte fehlgeschlagen*, *Markieren als erledigt fehlgeschlagen*, *Speichern für das nächste Mal fehlgeschlagen*. The second
half of a two-part toast is an outcome (*Gespeichert · nicht zum Plan hinzugefügt*). A `LANG-20` rule fails on
*Konnte nicht* at the start or after the ·.

**LANG-21 (decided 2026-11-27): it the app writes the typographic apostrophe *’***, as iOS does (about 30,000
Italian iOS strings with *’* against 300 with *'*): *un’email, l’attestato, dell’esportazione*. Same convention as
French (LANG-16): the booking pages and the legal files keep the straight *'*; a new app string follows its surface
(older app strings change when they are touched, not in bulk: a straight quote used as a quotation mark must become
*“ ”*, not *’*). A `KEY_RULES` rule fails on a straight apostrophe in an fr or it toast.

**LANG-22 (decided 2026-11-27): a treatment-plan toast says the glossary's full term in hi, tr and ar**
(*ट्रीटमेंट प्लान सहेजा गया*, *Seans planı kaydedildi*, *تم حفظ خطة الجلسات*). A toast stands alone, and the bare *प्लान /
Plan / خطة* is also the subscription (*आपका प्लान सक्रिय है*, toast.plan.active). pt, es, it and fr keep the bare word
as the English master does (*Plano salvo*, *Piano salvato*; fr *Programme*), because there the subscription toast says
*Seu plano / Il tuo piano* with a possessive. `KEY_RULES` rules require the full term in the plan toasts.

**LANG-23 (decided 2026-11-29, translator w5-empty): a button built on her chosen term works for all four nouns.**
clients.addClient ("Add %@", term.*.singular) and clients.importClients ("Import %@", term.*.plural) take the term
as written inside a sentence, so: no article, adjective or participle that agrees with it, except fr, which needs the
article and uses the masculine generic of §4.3 (*Ajouter un %@*: un client, un patient, un élève, un invité;
*Importer des %@*); de puts the verb last and the term is already capitalised (*Person hinzufügen, Gast hinzufügen,
Kundschaft importieren*); es-MX (and es-419) *Agregar*, es *Añadir*; hi and id need nothing. **tr never starts such a
button with the term** (it is lowercase: *müşteri ekle*) and never leaves the plural term as a bare object, which needs
an accusative that cannot follow a placeholder (*müşterileri / hastaları*, LANG-14): *Yeni %@ ekle* and *İçe aktar: %@*.
ar keeps the indefinite verbal-noun idafa (*إضافة %@، استيراد %@*), robust for every term (no ال glued to the
placeholder). A `KEY_RULES` rule fails on a tr value of these keys that starts with the placeholder.

**LANG-24 (decided 2026-11-29, translator w5-plancard): the Plan screen's counts, renewal line and link row.**
- **The ring word** (plan.ring.free) sits under a bare count from 0 to 10 with no plural variants, so it is invariant:
  pt *grátis*, es-MX, es, it, fr, de, id *gratis*, tr *ücretsiz*, hi *मुफ़्त*, ar *مجانًا*. Never an adjective that
  agrees with one number (*gratuito(s)*, *gratuits*, *gratuite*, *kostenlose*). In Spain *gratis* stays here only: in a
  noun phrase LANG-12 still asks *registros gratuitos*.
- **The free word goes with the registration, never after "clients"**: *clientes grátis / clientes gratuitos / clients
  gratuits* read as clients who are free. pt-BR *cadastros grátis de clientes*, pt-PT *registos gratuitos de clientes*,
  es-MX *registros gratis de clientes*, es *registros gratuitos de clientes*, fr *dossiers gratuits* (the dossier is
  already the client's, LANG-02); it *registrazioni clienti gratuite* is fine (*gratuite* can only agree with
  *registrazioni*).
- **The hero captions say what she has in the language's own idiom**, not "to use": pt-BR *Você tem…*, es *Tienes…*, tr
  *… hakkınız var* (the word for a quota), hi *आपके पास … हैं*; pt-PT keeps *por usar*, it *da usare*, fr *à utiliser*,
  id *siap dipakai*, which are native. de stays telegraphic in all three captions (*10 kostenlose Registrierungen
  verfügbar*, *Noch 3 von 10 …*, *Alle 10 … genutzt*). A count that can be 1 is written so that it needs no plural
  form (*3 de 10 … restantes*, *Dossiers gratuits restants : 3 sur 10*, *10 ücretsiz kayıttan 3 tanesi kaldı*,
  *التسجيلات المجانية المتبقية: 3 من 10*), never *Restam 3 / Te quedan 3*.
- **Auto-renewal is said with "automatically"** (App Review 3.1.2): es *se renueva automáticamente*, never *se renueva
  solo* (it also reads "only renews at the price shown"); pt-BR *renova automaticamente*, pt-PT *renova-se
  automaticamente*, never *sozinho*. de names the subject (*Das Abo verlängert sich automatisch…*); hi says *प्लान*,
  not a bare *यह*; id *sampai dibatalkan*.
- **The link row "Restore purchases · Terms · Privacy" is one line**, so each link is one short word: pt *Termos*, es
  *Términos*, it *Termini*, fr ***CGU***, de ***AGB***, tr *Koşullar*, id *Ketentuan*, hi *शर्तें*, ar *الشروط*;
  privacy pt *Privacidade*, es *Privacidad*, it *Privacy*, fr *Confidentialité*, de *Datenschutz*, hi *गोपनीयता* (the
  policy's word, §4.7), ar *الخصوصية*. **de AGB, not Nutzungsbedingungen**: measured at 15 pt semibold, *Käufe
  wiederherstellen · AGB · Datenschutz* is about 311 pt and fits the ~360 pt row, while *Nutzungsbedingungen* (443 pt)
  and *Bedingungen* (374 pt) break it; *AGB* is the label German buyers expect next to a purchase, and the document it
  opens keeps its title *Nutzungsbedingungen*. fr *CGU* likewise opens the *Conditions d'utilisation*.

**LANG-26 (decided 2026-11-29, translator w5-left): one term for the booking request** (glossary "booking request"), on the Inbox card, the request screen, Home's row, the Alerts empty state and the push: pt-BR *pedido de agendamento*, pt-PT *pedido de marcação*, es/es-MX *solicitud de cita*, it *richiesta di prenotazione*, fr *demande de réservation*, de *Terminanfrage*, tr *randevu talebi*, id *permintaan booking*, hi *बुकिंग अनुरोध*, ar *طلب حجز* (*طلبات الحجز*). `LANG-26` rules in scripts/check-strings.py fail on the variants that had crept in (*pedido de reserva, solicitud de reserva, richiesta di appuntamento, demande de rendez-vous, randevu isteği, permintaan janji temu / pemesanan, अपॉइंटमेंट अनुरोध, طلبات مواعيد*). The client's own e-mails and pages say just *pedido / solicitud / richiesta / demande*, the same head noun.

**LANG-27 (decided 2026-11-30, translator w5-appt, D127): marking a booking done.** The appointment's button is never a bare *Concluir* (in iOS it only closes a screen; the prototype's words table): pt-BR *Marcar como concluído* / *Marcado como concluído* / undo *Marcar como não concluído* (D135a, owner 2026-11-30, replacing the prototype's *feito*); pt-PT *Marcar como concluída* / *Marcada como concluída* / undo *Anular conclusão* (never *feita*: *fazer uma marcação* is booking it); es and es-MX undo *Marcar como no completada*, fr *Marquer comme non terminé*. pt-BR and pt-PT never use *desmarcar* for an undo: it reads as cancelling the appointment. en *Mark as completed* / *Marked as completed* (the glossary's "Mark as"; *Done* closes screens). The status chip keeps *Concluído* / *Concluída*. **D135a:** in pt-BR (and pt-PT) the completion state of an appointment or of a plan session is always *concluído/concluída* (*Sessões já concluídas*, *3 de 6 concluídas*, chip *Concluída*), never *feito/feita*; *feito* stays only where it means done in general or booked (*O que foi feito*, *agendamentos já feitos*).

**LANG-28 (decided 2026-11-30, translator w5-appt): de the health form is the *Anamnesebogen*** (13 letters, the word German Kosmetikstudios print on their own form and clients know from any practice), not *Gesundheitsfragebogen* (21), which broke letter by letter at accessibility3 (LANG-25) in preVisit.form.none and appointment.sendHealthForm; first applied to those two keys; since 2026-12-03 it is the glossary term and every de use (LANG-33, §4.13).

**LANG-25 (decided 2026-11-29, translator w5-snap): no word wider than its line at the largest text size.** SwiftUI
cannot hyphenate (it ignores soft hyphens), so at accessibility3 on the 375 pt iPhone SE a word wider than its column
breaks letter by letter with no hyphen (*Buchungsanfrag|e*). The component snapshots measured about 13 letters per word
for a bold card title, 16 for regular body text and 12 for a bold full-width button. A long compound is replaced by
the market's own shorter word with the same meaning, never by an abbreviation, and the English master stays as it is:
- **de a booking request is *Terminanfrage*** (13), everywhere: the alert card, the request screen, the Home row, the
  empty Alerts line and the push (glossary "booking request"). It is what salons and studios in Germany say, and the Home
  row already said it; *Buchungsanfrage* (15) is gone from the app. A reschedule request stays *Anfrage zum Verschieben*.
- **de a guardian is *sorgeberechtigt*** (*eine sorgeberechtigte Person*, 16; *die Sorgeberechtigten*), the holder of
  parental custody who consents to a minor's treatment and the word of the guardian consent text; never
  *erziehungsberechtigt* (21). The privacy policy 2026-10-2 keeps its published wording until its next version.
- **de the health form is *Fragebogen* (10) in a record or list line** (the record's History kind label and card title,
  its new-things line and list word, the Clients badge and the To review footnote): there *Formular* is always one of
  her own forms and *Antwort* its answers, so the bare *Fragebogen* can only be the health form, as health.answers.pick
  already says; also the form list of Send form. Everywhere else it is *Anamnesebogen* (LANG-28, LANG-33).
- **de health history is *Anamnese*** (onb.record.intake.healthHistory, 8; translator MORE-1, 2026-11-30): what Kosmetik,
  nail and PMU studios call the health questions before a first treatment (*Anamnesebogen*); *Gesundheitsanamnese* (19)
  broke letter by letter in the bold toggle title at AX3 on the SE. The export's *Gesundheitsverlauf* is another thing
  (allergies, forms and patch tests over time) and stays.
- **es, es-MX, es-419 keep *Permitir notificaciones*** (onb.permissions.notifications.allow) although *notificaciones*
  (14) is longer than the button's 12: it is the word iOS uses in Settings and in the permission alert that follows
  the button, and *avisos* or *alertas* would name something else; the button's layout must give it the line instead.

`scripts/check-strings.py` fails on pt/es *clientes grátis/gratis/gratuitos*, fr *clients gratuits*, es *se renueva
solo*, pt *renova sozinho*, an agreeing ring word (`KEY_RULES`), and a de plan.legal.terms other than *AGB*.

**LANG-27 (decided 2026-11-30, translator w5-forms-a): her own forms (D121, D122, D131).** Glossary rows "form
template", "indicator", "score range", "points", "form response" and "preview".
- **Required agrees with *question*** wherever the language has gender: pt *Obrigatória* (pergunta), es, es-MX
  *Obligatoria*, it *Obbligatoria* / *Facoltativa*, fr *Obligatoire* / *Facultative*; lower case after the position in
  the preview. pt-PT, es and it use the trade's word (Google Forms says it); **pt-BR says *Necessária***, the word of the owner's approved prototype ("As mesmas palavras": *Necessária* in place of *Obrigatória*; D131).
  checklist.required (*Obrigatório*, agreeing with an item) is the same word and stays. de *Pflicht* / *Optional*.
- **The range word is regional:** pt-BR *faixa*, pt-PT *intervalo*, es-MX (es-419) *rango*, es (Spain) *tramo*, it
  *fascia*, fr *tranche*, de *Bereich*, tr *aralık*, id *rentang*, hi *रेंज*, ar *نطاق*. de the indicator is
  *Kennzahl* (feminine), never *Indikator*. The three template range names stay neutral (D122): *Pontuação baixa*,
  es-MX *Puntaje bajo*, es *Puntuación baja*, it *Punteggio basso*, fr *Score faible*, de *Niedrige Punktzahl*, tr
  *Düşük puan*, id *Skor rendah*, hi *कम स्कोर*, ar *نتيجة منخفضة*.
- **The answer-type chips are short words** (LANG-25): *Uma opção / Várias opções*, *Una opción / Varias opciones*,
  *Una scelta / Più scelte*, *Choix unique / Choix multiple*, *Eine Option / Mehrere Optionen*, *Tek seçim / Çoklu
  seçim*, *Satu pilihan / Banyak pilihan*, *एक विकल्प / कई विकल्प*, *اختيار واحد / اختيارات متعددة*; Free text, Number
  and Yes or no are recordTemplate.kind.*.
- **The templates speak to the client** with the client address of §4.5 (de *Sie*, fr *vous*, tr *siz*, id *Anda*,
  pt-PT without *você*, ar neutral by §4.1 also there: *المنتجات المستخدمة صباحًا*, *كم عدد ساعات الجلوس يوميًا؟*), in
  the professional's own first person, which never takes a gendered form (hi *समझ सकूँ*, never *रही हूँ*). "How many
  hours do you spend sitting" is said without a participle that agrees with the client (pt *na posição sentada*, es
  *en posición sentada*, it *in posizione seduta*, fr *en position assise*). en-GB says *SPF*, *infill*, *washing-up*,
  *make-up* there; es-419 takes es-MX with *protector solar*, *piscina*, *platos*.
- ar a form response is *رد* (*الردود*) and a question's answer *إجابة*; Arabic counts take the six plural forms, and a
  number after "up to" or in a range sits after a label (*النقاط: حتى %lld*, *النقاط من %1$lld إلى %2$lld*) so it
  needs no count agreement.

A `KEY_RULES` rule in scripts/check-strings.py fails on a required word that does not agree with *question* in pt, es and it.

**Toasts: one voice per language (translator w5-t7a, 2026-11-27).** The English pattern of
docs/agent-notes/w5-t7a.md ("thing + participle", "Couldn't <verb> <object>", "outcome · what happens next") reads like
this in each language, and every toast of the family follows it:

| Language | Done | Problem | Waiting (second half, T1) |
|---|---|---|---|
| pt-BR | *Foto salva*, *Atendimento concluído* (agrees with the glossary noun) | *Não foi possível <verbo> <objeto>* | *vai quando a conexão voltar* |
| pt-PT | *Fotografia guardada*; a visit agrees with *marcação* (*Marcada como confirmada*) or goes impersonal (*Mantém-se no horário atual*) | *Não foi possível …* | *segue quando a ligação voltar* |
| es-MX / es | *Foto guardada*; es-MX *agregar*, es *añadir* | es-MX *No se pudo …*, es *No se ha podido …* | *cuando tengas internet* / *cuando tengas conexión* |
| it | *Foto salvata* | *Impossibile <verbo> <oggetto>* | *quando torni online* |
| fr | *Photo enregistrée* | *Impossible de …* | *dès le retour de la connexion* |
| de | *Foto gespeichert* | LANG-20 | *sobald du online bist* |
| tr | *Fotoğraf kaydedildi* (passive past) | *… -(y)AmAdI* (*kaydedilemedi*, *eklenemedi*) | *bağlantı gelince* |
| id | *Foto tersimpan*, *… dihapus* | *… tidak bisa <di-verb>* (never *tidak dapat*) | *saat kamu online lagi* |
| hi | *फ़ोटो सहेजी गई* (short form, agreeing with the noun) | *… नहीं … जा सका / हो सका* | *इंटरनेट आने पर* |
| ar | *تم حفظ الصورة* (تم + verbal noun) | *تعذّر + verbal noun* | *عند عودة الاتصال* |

Words that read as "now" are not used for a slot that stays where it was: fr *Horaire maintenu* (not *à l’heure
actuelle*), id *jam semula*, hi *समय वही रखा गया*, ar *بقي الموعد في وقته*. "Your booking page" keeps the glossary noun in
every language, also in a failure (*Não foi possível colocar sua página de agendamento no ar*); the toast may wrap to
two lines (docs/plans/toasts.md), so the noun is never cut to save width.

**Status words and smaller decisions (2026-11-26):**
- hi *अपॉइंटमेंट* is feminine, as in the rest of the catalog (*बुक हो गई, रद्द कर दी गई, पिछली अपॉइंटमेंट, सहेजी गई*);
  bk9.status.past stays *पिछली अपॉइंटमेंट*.
- The booking page's past-visit status agrees with the other statuses and the glossary noun: pt-BR *Agendamento
  passado* (Cancelado, Confirmado ...), pt-PT *Marcação passada* (Desmarcada, Confirmada ...). *Horário passado* reads
  as "the time is over", *Visita passada* is not the Brazilian trade word.
- A push about a client whose online booking is off covers both causes (paused by the no-show limit, stopped by her):
  pt-BR *não está liberado para ele*, pt-PT / es-MX / es *não está disponível / no está disponible*, de *nicht
  möglich*, ar *لا يتوفر له*; never *suspenso / desactivada / ausgeschaltet*, which name only one of them.
- pt-BR "doesn't match the one on file": *não corresponde ao do cadastro* (*não confere com o cadastrado* is office
  jargon). it a failed save says *Impossibile salvare. Riprova.*, like health.error.save.
- tr a visit moved to another time is *taşındı* (*Randevu taşındı*), the verb of the button *Randevuyu taşı* and of the
  cancellation policy; *Ertele* stays the reschedule action (glossary "reschedule"), because a moved visit can be
  earlier and *ertelendi* says "postponed" (translator w5-t7a, 2026-11-27).
- CSV headers are nouns where the English header leans on its value ("Every" + "4 weeks"): *Intervalo, Frecuencia,
  Frequenza, Fréquence, Abstand, अंतराल, الفاصل بين الجلسات*; done sessions are *realizadas / svolte / réalisées /
  Erledigte Sitzungen*.

**de: the booking form's key is the *Formularschlüssel*** (glossary "form" = *Formular*; *Bogen* is the health form,
*Anamnesebogen*): *Schlüssel des Buchungsformulars*, *Formularschlüssel ersetzen*, and the web form footer
*Formularschlüssel {keyId}*, so the code she reads in the app and the one the client's page prints have one name.

**E-mails are client texts (COPY-01 and every client rule).** firebase/functions/test/unit/emailLanguage.test.ts sends every
e-mail, in all fourteen localizations, to scripts/check-client-texts.py, which applies the client rules of
scripts/check-strings.py (the second COPY-01 rule included) plus its `CLIENT_ADDRESS`, the polite client address (de Sie,
id Anda, tr siz) that the booking pages are checked with too. In e-mails the professional is the subject of third-person
verbs (*ألغى {professional}*): Arabic's masculine generic there, as for the client (§4.3).

**Menu items fit one line (owner, 2026-11-28, PHOTO-2).** The owner rejects any word broken across lines. An item of a
system context menu fits one line at the default text size in every localization: at most 137.5 pt at 17 pt (measured:
the line that held "Ajustar enquadra-" before it broke), no word long enough to be hyphenated. When only the bare verb
fits, drop the object, as Apple does (pt-PT *Recortar*, de *Zuschneiden*, fr *Recadrer*). The avatar framing step uses
Apple's Contacts words in each language (title "Move and Scale", button "Choose"); a VoiceOver hint names actions with
VoiceOver's own word in that language (hi *क्रियाएँ*, *क्रियाओं* after a postposition); swipe is iOS's own word too, in
VoiceOver hints and visible text alike (ar *السحب*, not *التمرير*, which is scrolling). Indonesian (SEG-1, 2026-11-28):
the swipe gesture is *gesek* everywhere (*Gesek untuk menghapus…*, *Gesek ke atas…*, as iOS writes *Gesek ke atas untuk
membuka*), never *geser*; *geser* stays only where iOS itself uses it for moving or sliding something: the Move and
Scale step *Geser dan ubah skala* (iOS *Geser dan Ubah Skala*) and a slider, *penggeser* (iOS *Penggeser*). Drag is
*seret*, move one place is *pindahkan*. `AvatarFramingUITests` checks the reframe item in all fourteen.

**Time zone names (SEG-1, 2026-11-28).** The time zone menu shows CLDR's generic name in the reader's language with its
first letter capitalized in her locale (es, fr: CLDR writes *hora de Europa central*, *heure d’Europe centrale* for use
inside a sentence; the rest stays as CLDR writes it; tr capitalizes *i* as *İ*; hi and ar have no case). When two offered
zones share a name, CLDR's city in her language follows after " · ", which Apple uses as a separator in every one of
these languages, ar and hi included; in ar both parts are Arabic, so the line reads name, then city, right to left. CLDR
builds the name of four offered zones from the country or the city, which is not native in pt, es, fr and it (*Horário
Reino Unido*, *Hora de Reino Unido*, *Heure : Royaume-Uni*, *Ora Turchia*, *Ora Rio Branco*), so the catalog names them
(`timeZone.name.*`, Config/Locale/strings/w5-seg.json), in the style of each language's other CLDR names and with a
capital: pt-BR *Horário do Reino Unido, Horário da Irlanda*; pt-PT *Hora do Reino Unido, Hora da Irlanda, Hora padrão da
Turquia* (lower-case *padrão*, as its other names); es *Hora del Reino Unido*; it *Ora del Regno Unito, Ora dell’Irlanda,
Ora della Turchia, Ora standard dell’Acre*; fr *Heure du Royaume-Uni, Heure de l’Irlande*; de *Britische Zeit, Irische
Zeit* (adjective + *Zeit*, as *Mitteleuropäische Zeit*, not CLDR's fallback *Vereinigtes Königreich (Ortszeit)*); ar
*توقيت ريو برانكو* (CLDR joins the city as *ريوبرانكو*). Every other value is CLDR's own name.

**Menu row titles (SEG-1, 2026-11-28).** A segmented choice becomes the menu row when a segment's word does not fit
whole, so its name, until then only spoken, is read beside each of its values. The title never repeats a value's word:
"Keep it" is pt *Manter*, es *Conservar*, tr *Sakla* (bare *Saklama* also reads as "don't keep"), ar *الاحتفاظ*, iOS's
Keep Messages verbs, beside *Salvar / Guardar para reutilizar* and *حفظ لإعادة الاستخدام*; id keeps *Simpan* and its value
says *Untuk dipakai lagi*; the clock is tr *Saat biçimi*, id *Format waktu*, ar *نظام الساعة* beside *24 saat, 24 jam, 24
ساعة*. It reads with every value after it, so no preposition or article that agrees with one value: pt-BR and pt-PT
*Início da semana* (*começa em / a* needed *na segunda-feira, no domingo, à segunda-feira*). It never ends on a dangling
preposition, since the value may sit under it: ar *المستلم* for "Copy for" (not *نسخة لـ*). "View" is one noun per
language for Calendar and the photo comparison (pt-PT *Visualização*, as iOS's *Opções de visualização*).

**Home visits (HOME-1, D116, 2026-11-28).** One term per language for a home visit (hero, chip, notes, e-mail; glossary
row `home visit`): pt-BR *em domicílio*, pt-PT *ao domicílio*, es / es-MX / es-419 / it *a domicilio*, fr *à domicile*, de
*Hausbesuch(e)*, tr *evde hizmet*, id *layanan ke rumah* (salons and MUAs; *kunjungan rumah* is a doctor's visit), hi
*होम सर्विस* (as parlours advertise it; *होम विज़िट* reads medical), ar *خدمة منزلية*. The address is pt-PT *morada*, never
*endereço*. The professional's {name} never takes an article or an agreeing verb (*{name} te chama*); ar puts the client
as the receiver (*تصلك رسالة من {name}*). Without WhatsApp the lines say "get in touch" natively instead of "message".
The app's "Ask for the address" message is client-facing (key `appointment.message.askAddress.text`), so it keeps the
polite address (de *Sie*, id *Anda*, tr *siz*).

### 4.6 Legal texts: address and register (LEGAL-REG, decided 2026-11-25)

The terms are a contract with a business and carry the data processing agreement; the privacy policy is read by
professionals and clients alike; the client notice and the data-request page are read by clients. So **every legal text,
in every document, uses the address the language uses with clients**, which in each of these markets is also the register
of a contract. In ten languages that is the app's own address; in German and Indonesian the legal texts are more formal
than the app, on purpose:

| Language | App to the professional | Every legal text (terms, privacy policy, client notice, data requests) | Why |
|---|---|---|---|
| de | *du* | **Sie** | German contracts between businesses, and every AVV, are written in *Sie*; she may hand the terms to her Steuerberater or a Datenschutzbeauftragter. Moving from an app's *du* to its contract's *Sie* is ordinary German practice and reads as care, not coldness; a *du* contract would make a business tool read like a consumer app. The privacy policy and the client texts are read by clients, who get *Sie* (§1). |
| id | *kamu* | **Anda** | Indonesian contracts, policies and official texts use *Anda*; *kamu* in a contract reads like a chat. |
| fr | *vous* | *vous* | already the register of a contract |
| it | *tu* | *tu* | the Italian beauty trade and the client pages say *tu*; *Lei* in the terms would read like a bank and give one product two voices. The formality comes from the legal wording, not the pronoun. |
| tr | *siz* | *siz* | already the register of a contract |
| pt-PT | no *você*: the verb and *o seu* | the same | the formal third person is already the contract register |
| pt-BR | *você* | *você* | Brazilian contracts with professionals say *você* |
| es, es-MX, es-419 | *tú* | *tú* | the beauty trade uses *tú* with clients, and terms of *tú* brands say *tú*; never *usted* |
| hi | आप | आप | |
| ar | neutral (§4.1) | neutral (§4.1) | |
| en, en-GB | *you* | *you* | |

The link in the app that opens the terms says nothing about the address; the switch happens in the document.

Rules for legal wording that came out of the native pass over hi, id, tr and ar (version 2026-11):

- **Every language: no clinical words.** "Clinical information never reaches our servers" became "health answers and
  client records never reach our servers" in every localization that said it (organizer, not clinician).
- **tr:** never a case suffix on `{{PROFESSIONAL_NAME}}` (*'in*, *'e*, *'dir*): its vowel harmony depends on the name
  (Ayşe'nin, Ahmet'in). Write "{{PROFESSIONAL_NAME}} tarafından", "{{PROFESSIONAL_NAME}} ile", "kendi iPhone'unda", or put
  the suffix on a noun. A token is *belirteç* (not *jeton*); a request that lapses *düşer* (not *serbest bırakılır*);
  "Availability" of a service is *hizmetin sürekliliği* (*erişilebilirlik* is accessibility). The treatment in running
  text is *işlem*, because *uygulama* is the app in the same sentence; the glossary compound *uygulama kaydı* stays.
- **id:** a request accepted is *disetujui* (*diterima* is "received", which the same list also says); a request that
  lapses *otomatis gugur*; the UU PDP terms: *Pengendali / Prosesor Data Pribadi*, *data pribadi yang bersifat spesifik*,
  *kegagalan pelindungan data pribadi*, *dasar pemrosesan*; formal verbs (*memberikan*, *menggunakan*), no sentence that
  starts with a numeral.
- **hi:** *ट्रीटमेंट*, never *उपचार* (§4.4, LANG-03);
  "compromised" is *सर्वर में सेंध लगना*, never the calque *समझौता होना*; the Act is named "डिजिटल व्यक्तिगत डेटा संरक्षण
  अधिनियम, 2023 (DPDP अधिनियम)", its roles *डेटा फ़िड्यूशियरी* and *भारतीय डेटा संरक्षण बोर्ड*; *रिमाइंडर* as on the
  booking pages; a copy is *कॉपी*.
- **Facts, every language (LEGAL-FACT).** A text says what the code does, in the words of legal/README.md's facts sheet.
  For a minor, the parent or guardian **fills in the health form for them and gives the young person's name** (the form
  shows its questions and adds a name field, `web/src/routes/form/payload.ts`); never "the form asks only the minor's
  name". Terms section 7.3 keeps the US master's processor clause, "retain or use it outside providing the service", in
  every localization that follows the master (en, pt-BR, es-MX, es-419, tr, id, hi, ar); the European ones carry the GDPR
  article 28 wording ("unless the law requires it") instead.
- **tr:** the professional is *uzman* in every document (LANG-03), never *profesyonel*.
- **ar:** the roles are named once with the Saudi PDPL terms in brackets, *المتحكّم (جهة التحكم)* and *المعالِج (جهة
  المعالجة)*, then the short form; the keyed fingerprint is *بصمة رقمية مولَّدة بمفتاح سري*; replies reach *عنوان الدعم*
  (an inbox), not *فريق الدعم*; no gendered second person (§4.1), so the past "you paid" is *المبالغ المدفوعة عن حسابك*.

`scripts/check-legal-status.py` applies to the newest version of the four documents in use the client-text style rules of
`scripts/check-strings.py` (loaded from that file, one owner: glossary words per region, LANG-01 gender, COPY-01 Arabic
address and punctuation, no gender slashes) and its own `LEGAL_STYLE` list: the LEGAL-REG address per language above,
the Turkish placeholder suffix, Turkish *profesyonel*, Hindi *उपचार*, the clinical words in every language and the
LEGAL-FACT phrases above (the minor's form, and the section 7.3 clause it requires per localization in `LEGAL_REQUIRED`). Older versions are history a
professional may have accepted and are never rewritten, so they are not checked.


### 4.7 Secondary text: native rules (COPY-1, decided 2026-11-28)

COPY-1 shortened the intros, section subtitles, footers and errors (DESIGN.md "Secondary text", D111). The native pass
over the fourteen localizations settled these rules; new text follows them.

**The error pattern (every language).** A load or save error says what failed and the way out in one sentence:
*Couldn't open your services. Unlock your iPhone and try again.* / *Couldn't save this change. Check your iPhone's
storage and try again.* pt-BR *Não foi possível abrir… Desbloqueie o iPhone e tente de novo.*; pt-PT keeps *tente de
novo* after Unlock and *tente novamente* after storage; de *versuche es erneut*, never the clipped *versuch es erneut*;
id *Periksa penyimpanan iPhone kamu*, never *Cek*, and failures *tidak bisa*; es (Spain) *No se ha podido…*, es-MX
*No se pudo…*.

**Every language.**
- Records or clients that stay usable are *available* (disponíveis, disponibles, disponibili, accessibles, verfügbar,
  erişilebilir, bisa dibuka, उपलब्ध, متاحة), never the literal *open* about a person.
- *Health* that stays private is health data (dados de saúde, datos de salud, dati sulla salute, données de santé,
  Gesundheitsangaben, data kesehatan, स्वास्थ्य की जानकारी, البيانات الصحية), never the bare noun next to *notes*.
- A worked example of a setting never calques *With 2 hours*: de *Bei 2 Stunden*, fr *Avec un préavis de 2 heures*,
  tr *2 saat seçiliyse*, id *Jika 2 jam*, ar *بمهلة ساعتين*.
- *In neutral words* (a note about a client) is *em termos neutros*, *en términos neutros* (es-MX *neutrales*), *in
  termini neutri*, *en termes neutres*; Turkish *saved* is *saklanır*, never *saklı* next to *gizli* (hidden and
  secret).

**Portuguese, Spanish, Italian, French.**
- es, es-MX, it: a subjectless description never starts with a verb whose third person is also the tú/tu imperative
  (es *Define*, *Elimina*, *Solo llena*; it *Imposta*, *Compila solo*): it reads as an order. Write *Así se definen…*,
  *Solo se llenan…*, *Così si impostano…*, *Vengono compilati solo…*.
- *X follow your profession*: se baseiam na / baseiam-se na / se basan en / si basano sulla / sont adaptés à, never
  seguem / siguen / suivent (to pursue a career).
- *Nothing to do* as reassurance: pt-BR *Tudo certo:* or *Você não precisa fazer nada:*, pt-PT *Não precisa de fazer
  nada:*, fr *Vous n'avez rien à faire :*; never *Nada a fazer* / *Rien à faire* alone.
- What is left unchanged continues: pt-BR *continua (valendo)* / *não muda*, es *se mantiene* / *sigue como está*, it
  *resta com'è*; never the bare *fica* / *se queda*.
- pt-BR: a moved photo goes *no atendimento certo*, not *no seu atendimento* (her own visit).
- es, es-MX: *until you tap* takes the subjunctive (*hasta que toques*). es (Spain) puts a recent event in the perfect
  (*ha reservado*, *no se ha encontrado*); es-MX keeps the simple past (*reservó*). es-MX hair-colour processing time is
  *reposo* (es *pose*, it *posa*, pt *pausa*, fr *pose*, de *Einwirkzeit*); es-MX *agregar*.
- it: *il messaggio WhatsApp*, never *il WhatsApp*; *add one* is *Aggiungine uno*.
- fr: clock times in running text are *9 h, 9 h 15*, never *9 h 00*.

**German.** Imperatives take the full form with -e (*Ziehe*, *Wische*, *versuche*). Never start a sentence with *sie*
for a thing: it reads as the formal *Sie*; repeat the noun (*Die Nummer steht…*). A slot someone else took is
*inzwischen gebucht*; a request *wird angenommen*, she *sagt zu*.

**Turkish.** Before the More tab's name, *later* is *sonradan*. Saved records are *mevcut kayıtlar*; the client's whole
record in running text is *müşteri dosyası*, never bare *kayıt* (one visit, §4.4). Counting toward a limit is *sınıra
dahil edilir / edilmez*; *still go in the history* is *geçmişe kaydedilir*, never *geçmişte kalır*.

**Hindi.** The Privacy and security screen is *निजता और सुरक्षा* everywhere (गोपनीयता stays for the privacy policy,
*गोपनीयता नीति*). *माँग*, not *मांग*. The iOS Settings app, and every setting, is *सेटिंग* (as iOS names it), never
*सेटिंग्स* (LANG-31, §4.11). A message is *संदेश*. The oblique plural of प्रोफ़ेशनल is *प्रोफ़ेशनलों*, never *प्रोफ़ेशनल्स*.

**Arabic.** COPY-01 (§4.1) also covers what the first checks missed, and `scripts/check-strings.py` now catches the
first three: the feminine past with a kasra before a pronoun suffix (*قلتِه*, *كتبتِه*), the commands *قولي*, *احفظيه*,
*أنهيه* and the masculine *احصل*. Unvoweled second-person imperfects (*تختاره*, *تضعه*, *حتى توافق*) read as masculine
and are not caught: use a participle, a passive or a verbal noun (*الوقت المختار*, *الحد المحدَّد*, *قبل موافقتك*).
A scan is *ممسوح ضوئيًا* (bare *ممسوح* is erased); a switch that is off is *غير مفعّل / غير مفعّلة*, never *متوقف*.
Warnings are *التحذيرات* (*التنبيهات* is the Alerts tab). Shared photos are *الصور التي تمت مشاركتها*; original entries
*الإدخالات الأصلية*. *This iPhone* is *هذا الـ iPhone*, with the space iOS writes.
The w5-left sweep (2026-11-29) applied the same to the rows that still gave her a command or a second-person verb:
*Before you start* is ***قبل البدء*** (never *قبل أن تبدأ*); "Running late? Tell %@" is *هل من تأخير؟ إبلاغ %@*; "only you
see it" is *لا يراه سواك*; "until you say yes" is *قبل موافقتك / إلى حين موافقتك*; "You do not work this day" is *هذا
اليوم ليس من أيام العمل*; Skip is the verbal noun *تخطٍّ*. A choice in her own voice addressed to the app keeps the
first-person form iOS itself uses (*ذكّرني لاحقًا*): *ذكّرني بالتقاطها*, *أبلغني فقط*. About the client, a name takes the
masculine generic or a verbal noun (*يعود*, *متى موعد عودة %1$@*), never a feminine verb. Client texts too: *عند التأخر*,
*يمكن استخدامه*, *عند تأكيده*, never *إذا تأخرت / استخدمه / إذا أكدته*. The second `COPY-01` rule now also fails on
*قبل أن تبدأ* and *إذا تأخرت*.

**Calendar day line and free time (CAL-1, D118, translator w5-cal, 2026-11-28).**
- *Free* on the Calendar is available time, one word per language: pt *livre*, es *libre*, it *libero*, fr *libre*, de
  *frei*, tr *boş*, id *kosong*, hi *खाली*, ar *متاح*; never the word for free of charge. It starts lower case mid-line.
- A counted free stretch (calendar.summary.freeMany, and the rotor rotor.freeTimes in the same words) is a slot: pt
  *horário(s) livre(s)*, es *horario(s) libre(s)*, it *orari liberi*, fr *créneaux libres*, id *slot kosong*, hi *खाली
  स्लॉट*, as the week glance says; de ***freie Zeitfenster***, tr ***boş aralık***, ar ***فترات متاحة***, because *freie
  Stunden / boş saat / jam kosong / खाली घंटे* already count free hours (calendar.week.freeHours). de and id say the first
  start with *ab* / *mulai pukul*, which is true of every slot after it and keeps the line short.
- "Today" comes first where the language puts it there: de *Heute %@*, tr *Bugün %@*, hi *आज %@*; the others keep the
  count first (*%@ hoje / hoy / oggi / aujourd’hui / hari ini / اليوم*).
- The occupancy scale, mostly free → about half full → almost full → fully booked: pt-BR, pt-PT *bastante tempo livre,
  ocupado pela metade, quase lotado, lotado* (*meio ocupado* reads as "kind of busy"); es-MX *casi libre, a medio
  llenar, casi lleno, lleno*; es *casi libre, a medio llenar, casi completo, completo*; it *quasi libero, pieno a metà,
  quasi al completo, al completo*; fr *plutôt libre, à moitié rempli, presque complet, complet*; de *noch viel frei, etwa
  halb voll, fast ausgebucht, ausgebucht*; tr *çoğunlukla boş, yarı yarıya dolu, neredeyse dolu, tamamen dolu*; id *masih
  banyak kosong, setengah penuh, hampir penuh, penuh*; hi *ज़्यादातर खाली, लगभग आधा बुक, लगभग पूरा बुक, पूरा बुक*; ar *معظمه
  متاح، نصفه محجوز تقريبًا، شبه مكتمل، مكتمل الحجز*. Every word agrees with the day, never with her.
- A day with no visits says the app's word for a visit (*atendimento, visita, visite, Besuch, ziyaret, kunjungan,
  विज़िट, زيارة*); "Nothing booked yet" says the appointment or booking word, never the client's.
- A date she closed never takes an adjective that agrees with her: pt *Agenda fechada neste dia*, es *Agenda cerrada este
  día*, it *Agenda chiusa in questo giorno*, fr *Agenda fermé ce jour-là*; de *An diesem Tag hast du geschlossen*.
- **id "this day" is *tanggal ini***, and tr *bu gün*: *hari ini* and *bugün* are only today, and the calendar shows any
  day (*Klien tidak bisa memesan tanggal ini lewat tautanmu*). Every id row now follows it (w5-left, 2026-11-29: calendar.week.dayHint,
  weekGlance.day.hint, scheduling.*, bookingSettings.preview.noTimes, waitlist.section.thatDay); "these days" is
  *tanggal tersebut*.
- it the Calendar's whole free day is *Tutto libero* (*giornata libera* would read as a day off).


### 4.8 Form links (FORMS-B, D132, decided 2026-11-30)

- **Stopping a link:** pt *desativar*, es *desactivar*, it *disattivare*, fr *désactiver*, de *deaktivieren*, id
  *nonaktifkan*, en *turn off*, tr *kapat*, hi *बंद करें*, ar *إيقاف* (wave 8, 2026-12-03: en, tr, hi and ar said
  *cancel*; the button, its question and the client's page now use one verb).
  The appointment *cancel* row of the glossary does not apply to a link (in pt-PT *Cancelar* is also the button that
  closes a dialog).
- **Arabic, attached preposition before a placeholder:** written with the tatweel and a space (*بـ %@*, *لـ %@*), so a
  Latin name never fuses to it. Older strings that attach it with no space (`clientEdit.stop.title`,
  `clientMessage.paused.title`, `followUpQueue.reason.*`) are to be aligned when next touched.
- **The "To" section header** of a sheet that sends something: it *Destinatario*, fr *Destinataire*; the other
  languages use their Mail word (tr *Kime*, id *Kepada*, hi *प्रति*, de *An*).
- **"Optional" next to a question** on the client's form page is its own key (`cl10.optional`) so it agrees with
  "question" (it *facoltativa*, fr *facultative*); `common.optional` stays the field label.

### 4.9 Camera and posts (LANG-29, D143, translator, decided 2026-12-02)

- **Photo kinds.** it *Progressi* (*Foto dei progressi*); de *Fortschritt* (*Fortschrittsfoto*), never *Verlauf*, which is
  History in the app and sounds clinical on a post. tr *Öncesi / Sonrası* in every place, never *Önce / Sonra* (*Sonra* is
  Later); in a sentence the kind is quoted (*“Öncesi” fotoğrafı*). it *Foto del prima / del dopo* stays: it is what
  Italian salons say. ar quotes one kind after *صورة* (*صورة «قبل»*): without quotes it reads as an unfinished phrase; the
  pair has none (*صور قبل وبعد*).
- **"Before and after post"** is pt-BR *post de antes e depois*, pt-PT *publicação de antes e depois*, es *publicación de
  antes y después* (with *de*, the trade's phrase).
- **Post.** fr *publication* (Instagram's own French word, never *post*); pt-PT *publicação*; id *postingan*.
- **Story.** pt-PT and pt-BR *Story* (what professionals say); es *Historia*, it *Storia*, tr *Hikâye*, ar *قصة*. Feed is
  ar *موجز* with no article, as *قصة* and *مربع* beside it; tr *Akış*.
- **Swipe on a carousel** (her followers read it): id *Geser* (*Lanjut* is Continue); tr *Kaydırın*, the polite form she
  uses with clients; ar *للمزيد*, because every Arabic word for "swipe" is a gendered command.
- **To publish** in tr is *yayınlamak*, as in the booking page texts, never *yayımlamak*.
- **Face** is *cara* in Spain, *rostro* in es-MX and es-419.
- **Zoom** in tr is *yakınlaştırma / yakınlaştır*, never *büyütme*. **Flash** in id is *Flash*.
- **Change.** One verb for picking another option (service, plan, photo kind): pt-BR and pt-PT *trocar*, id *ganti*.
- **Camera roll** in de is *Aufnahmen* in all three texts that name it, never *Fotomediathek* (an imported photo stays there).
- **Preview** in pt-BR is *Prévia*, camera and quick replies included.
- **A numbered session** reads the same in a plan and on a post: pt *Sessão 3* (never *3ª sessão*), tr *3. seans*.
- **A photo that failed** (a shot, an import or a save) says the same two things: it could not be used; take it again or
  choose another. Never only "try another".
- **Overlay strength** is *Intensity* in English, as the plan calls it; de *Deckkraft*, tr *Görünürlük*, id *Intensitas*, hi
  *कितनी दिखे* and ar *درجة الظهور* stay: they name the same slider in native words.

### 4.10 Who sees the photos (LANG-30, D143m, translator, decided 2026-12-02)

- **One sentence, two places.** "Only you see each photo until you choose to share it." is the same text in
  `recordHistory.photos.private` and opens `clientRecord.photos.privateNote`. hi starts with the *जब तक … न करें* clause (after the main clause it is English
  order); id *yang bisa melihat*; fr *visible que par vous* and pt-PT *visível para si*, never *vous seul(e)* or *sozinho/a*.
- **A quoted visibility label is the label itself**, letter for letter, in the app's quotation marks for that language: « »
  with spaces in fr, « » without in ar, „ “ in de, “ ” in every other. pt, es and it join it with *como / come* (*marcadas
  como “Para o cliente”*): without it the label reads as a second complement.
- **"All, even …"** is inclusive: pt-BR *inclusive as*, pt-PT *incluindo as*, ar *بما فيها*; never *até* or *حتى*, which also
  mean "up to".
- **"For the client"** sends nothing, so it is never *shared* or *sent* in any language.
- **Portfolio** is one word in the app and on the client's page (glossary): es *porfolio*, tr *portfolyo*, never *portföy*.

`scripts/check-strings.py` checks the sentence, the quoted labels and the two portfolio words.

### 4.11 Her @, Save and the iPhone's apps (LANG-31, D143n, D143o, translator, decided 2026-12-02)

- **Her @.** Where people say the @ aloud, it is the noun: pt *seu @*, es *tu @*, it *il tuo @*, fr *votre @*, de *dein @*.
  tr, id, hi and ar do not use it that way and say username, the word of Instagram and iOS: *kullanıcı adı*, *nama
  pengguna*, *यूज़रनेम*, *اسم المستخدم*. The field and switch say which one (*Sosyal medya kullanıcı adı*, *اسم المستخدم على
  منصات التواصل*), because in Account a bare username reads as the Bello Hub sign-in. ar never *حسابك*: *الحساب* is the Bello
  Hub account, the one *حذف الحساب* deletes. The prompt keeps the @ in every language (*مثل ‎@name*).
- **As labels:** fr *@ sur les réseaux sociaux* and de *@ auf Social Media*, never *@ des réseaux sociaux* (the networks' own
  @) or *Social-Media-@* (a compound that ends in a sign).
- **Photos, the iPhone's app,** is quoted in a sentence where its name is also a common noun: de *„Fotos“*, hi *“तस्वीर”*, ar
  *«الصور»*. The short label is bare in hi and ar (*तस्वीर में सहेजें*, *حفظ في الصور*), and so is the ar result (*تم الحفظ
  في الصور*), as iOS writes them.
- **Settings, the iPhone's app,** is what iOS shows: es-MX and es-419 *Configuración* (*Abrir Configuración*), hi *सेटिंग* for every
  setting, singular and plural (iOS writes *सभी सेटिंग* too), fr *Ouvrir Réglages* with no article, tr *Ayarlar’ı aç*.
- **The result of Save agrees with the post:** pt-PT, es *guardada*, fr *enregistrée*, hi *सहेजी गई*; pt-BR *salvo*, it *salvato*.
- **de** not saved to the camera roll is *nicht … gespeichert* in every text (glossary "save").
- **pt-PT** *caracteres*, never *carateres*: the c is pronounced.

`scripts/check-strings.py` checks the username words, the Settings names and *caracteres*.

### 4.12 Names of the suggested services (LANG-32, D-ONB-1, translator, decided 2026-12-03)

- **A country's word is another word for the same service,** never a shorter, simpler or different one. The country
  chooses the services and the language only names them, so a word that names another service would make the language
  change the list. Out: AU *Manicure, No Colour*, ZA *Express Manicure*, PE *Facial básico*, hi *फ़ेस क्लीनअप*, tr *Klasik
  Cilt Bakımı* and *Saç Bakımı*. In: AU and NZ *Regrowth Colour* and *Full-Head Foils*, IN *Global Hair Colour*.
- **A language that one country speaks has no country words.** Its own names are already that country's.
- **No name says who the client is** (LANG-01). Barber: it *Taglio capelli* and *Taglio bambini*, fr *Coupe de cheveux*, de
  *Haarschnitt*. When hair and barber are both chosen, the barber's is ar *حلاقة الشعر* (never *قص شعر رجالي*).
- **No health claim.** The New Zealand facial is *Purifying Facial* in every language, never *detox*. The key
  `esthetician.detox` stays, because keys never change.
- **No diagnosis.** A first talk is fr *Bilan de peau* (never *diagnostic*) and *Consultation* for the rest, es and es-MX
  *Valoración* (CO too; AR, CL and PE *Evaluación*), pt *Avaliação*, tr *Ön Görüşme*, de *Beratung*.
- **The trade's word is the one in the profession catalog.** Fill: it *Refill*, tr *Dolgu*, AR *Service*, CL *Mantención*.
  Removal: tr *Söküm* (*Kalıcı Oje Çıkarma* stays). Gel polish: pt-PT *verniz gel*. Full color: hi *ग्लोबल हेयर कलर*. Fade: ar *فيد*.
  Beard: id *Jenggot*. Lips: id *Sulam Bibir*. Massage: ar *مساج*, never *تدليك*.
- **First touch-up** is "the first one", never a copy of *initial*: pt *Primeiro retoque*, es *Primer retoque*, id *Retouch
  Pertama*, ar *جلسة الرتوش الأولى*.
- **Powder brows** say permanent makeup where the short name could mean a tint: pt-PT, it and fr.
- **pt-PT countries in a sentence:** *Espanha, França, Itália* with no article; the others keep theirs.
- **fr "Create post"** stays *Créer une publication* beside Compare (LANG-29): the two buttons stack when they do not fit.

`scripts/check-professions.sh` checks the country words, *detox*, the gendered names, *diagnostic*, and the tr, id and ar words.
No native person has reviewed the names; every file stays `needs_review`.

### 4.13 Forms and Records, wave 8 (LANG-33 to LANG-39, translator, decided 2026-12-03)

**LANG-33: the health form has one word per language, in the app and on the web.** *Ficha*, *scheda* and *fiche* are the
client's record or the visit's record, so a form never uses them:

| pt-BR | pt-PT | es, es-MX, es-419 | it | fr | de | ar |
|---|---|---|---|---|---|---|
| formulário de saúde | questionário de saúde | cuestionario de salud | questionario salute | questionnaire santé | Anamnesebogen | الاستمارة الصحية |

- These are the words on the forms salons, institutes and studios hand out before a first visit. They are all masculine
  (ar feminine), so what agrees with them is too: *recebido, llenado, inviato, rempli*.
- it *questionario salute* is two nouns side by side, like *scheda cliente*; *scheda sanitaria* sounds medical.
- de finishes LANG-28. *Fragebogen* stays only in the short list lines (LANG-25).
- tr *sağlık formu*, id *formulir kesehatan*, hi *स्वास्थ्य फ़ॉर्म* do not change.
- Published legal texts and docs/store keep the old word until their next version.

**LANG-34: one word for each thing on these screens.**

- **Answer (ar).** All a client sends through a form is *إجابة / الإجابات*: the whole form and each question. *رد* is only the
  check-in (*رد بعد الزيارة*) and her own replies. This replaces the ar part of LANG-27.
- **To see.** The chip and filter for what she has not opened: de *Ungelesen*, tr *Okunmamış*, ar *للاطلاع*. They were *Neu /
  Yeni / جديدة*, the same word as the New-client filter beside them. ar is a verbal noun, so it has no gender or number.
- **About.** fr *Infos*, *Infos sur %@*: *À propos* is "about this app" in iOS and needs *d'* before a vowel. hi *%@ की
  जानकारी*, ar *معلومات %@*, de *Infos zu %@*, it *Info su %@* stay. tr quotes the label inside a sentence, so no suffix
  follows the name: *“%@ hakkında” bölümünde*.
- **Turn off a link.** tr *kapat*, hi *बंद करें*, ar *إيقاف* stay (§4.8). In tr *bağlantı* is the link on these screens, so the
  connection is *internet*. A link that still works is never just "open" in a calque: de *lässt sich öffnen*, ar *يعمل*.
- **Test.** One word per language: tr *test et*, *Yeniden test et*; id *Tes*, *Tes lagi*; hi *टेस्ट करें*; ar *تجربة*; it, es, fr, de and
  pt keep theirs.
- **Always remember.** The button names the action: it *Ricorda sempre*, tr *Her zaman hatırla*, ar *التذكّر دائمًا*.
- **What to record.** fr *Que noter*, ar *ما يُدوَّن* (row and screen title).

**LANG-35: nobody is ordered or given a gender.**

- ar: no *لديه* and no masculine verb after a client's name; the sentence is about the link or the answer (*يوجد رابط…*,
  *وصلت إجابة %@*).
- "Test it as a client" is *como um cliente, como un cliente, come un cliente, comme un client*, the generic of LANG-01.
- A state line after the lapse says what renewing gives, not what is forbidden (*Renouvelez pour envoyer à nouveau*).
- it *Scadenza: %@* instead of *fino al %@*: *al* changes before 8 and 11. The "since" lines keep *Dal %@*, the app's older form.

**LANG-36: in Spanish no article stands before a time (es, es-MX, es-419).** One o'clock is *la 1:00* and every other hour is
*las*, and a placeholder cannot choose. Mexico and Latin America use the 12-hour clock, so lunch time showed it every day.

- A limit is *límite: %@*, an end is *fin: %@*, a moment stands after a comma, a colon or a middle dot or in parentheses:
  *Apartado (límite: 1:00 p.m.)*, *Cita: 1:00 p.m.*, *Editable hasta mañana, 1:00 p.m.*, *el {date} ({time})*. Never *a la(s)*.
- A time never stands right before a full stop: *1:00 p.m.* would show two (*p.m..*). Parentheses solve it.
- A day with its weekday keeps its article: *antes del %@*, *hasta el {deadline}*.
- A fixed time in a text keeps its article (*a las 9:00*). The old defaults `quickReplies.default.*.text.v1` and `.v2` stay
  letter for letter: they recognize a reply nobody edited.
- pt and it keep *às / das* and *alle / delle*: their markets use the 24-hour clock, where one in the afternoon is 13:00.

**LANG-37: hi version is *संस्करण*, never *वर्ज़न*.** It is iOS's word (611 uses against 28 of the loanword in the iOS 27
simulator runtime). Eight older keys changed: `export.csv.version`, `formBuilder.saved.version`, `formReview.compare.wholeTotal`,
`formSend.choice.version`, `formSend.error.formUnavailable`, `formTemplates.version`, `formTemplates.versionNote`,
`forms.health.version`.

**LANG-29, a changed value (decided 2026-12-03).** The boxes of a change use the photos' pair. hi After is *बाद*: *बाद में* is
Later. tr *Öncesi / Sonrası* also in `formRemember.after` and `formReview.compare.spoken`.

**Earlier (the History heading).** tr *Daha önce*: *Önceki* alone is an adjective without its noun. fr *Précédemment*: *Avant* is the
Before photo. pt stays *Antes*.

**LANG-38: the sentence that goes with a link, and the words of a closed link (D148, decided 2026-12-03).** The sentences are
`formLink.message.*`, `shareLink.message` and `bookingRequest.suggest.shareMessage`. A client reads them, so they take the
client address of §1 (de *Sie / Ihre*, id *Anda*, tr *siz*).

- fr: a no-break space (U+00A0) stands before *: ? ! ; »* and after *«*, so no line of the chat starts with the mark. It is the
  character the app already used where it had one. Older French strings still have a plain space; fix each one when it is next
  changed.
- An answer that came first closes the link (`formLink.step.closed`). That is another verb than *turned off*, with another stem:
  de *nicht mehr gültig* (not *aktiv*, beside *Deaktiviert*), fr *fermé* (not *inactif*, beside *Désactivé*), it *chiuso* (not *non
  più attivo*, beside *Disattivato*).
- The source of a kept answer is de *Quelle*, id *Sumber*. *Herkunft* and *Asal* beside a client's name can read as the client's
  origin.
- pt-PT says *à hora*; *na hora* is pt-BR. hi *अपॉइंटमेंट बुक करें* when the sentence goes to a client who may not know the link. hi
  "cannot be undone" follows Undo (LANG-08): *पहले जैसा नहीं किया जा सकता*.

**LANG-39: a change in the History (board 7G, decided 2026-12-03).** The keys are `clientRecord.timeline.change.*`.

- The title is a sentence. Where the About label cannot be its subject, the sentence says information: pt-PT *A informação sobre %@
  mudou*, es *Cambió la información sobre %@*, id *Info tentang %@ berubah*. pt-BR *Sobre %@ mudou* is the owner's drawing.
- Empty agrees with nothing: hi *पहले खाली, फिर*, ar *من حقل فارغ إلى* (the adjective has its own noun), fr *d’abord vide, puis*.
- The day of an answer is "today" or a short date, so it stands after a comma, with no preposition or article (pt-BR and pt-PT
  *resposta de %@* takes both). hi drops the article: *जवाब से*, never *एक जवाब से*.
- fr has a no-break space inside « » here too (LANG-38).

`scripts/check-strings.py` checks the hi and ar words and the fr spaces of LANG-39, the French spaces, the closed link and the source (LANG-38). It also checks the health form words (app and web), To see in de, tr and ar, About in fr, *إجابة* in the
form screens, *internet* in tr, the Spanish article (app, web and message templates), hi *संस्करण*, and Before and After in tr and hi. No native person has reviewed these texts; every one stays `needs_review`.

### 4.14 Phone, Home and registering a visit (LANG-40 to LANG-44, translator, decided 2026-12-04)

**LANG-40: the country and its codes.**

- **Country** is one word per language, app and web. ar is always *البلد* (code *رمز البلد*), never *الدولة*: the list also has
  territories, and the rest of the app already said *بلدك*. Legal texts are not changed.
- **A country's name in a sentence** stands alone, after a colon or in parentheses (*… coincide con el país: %@.*). Then it needs no
  article (*les États-Unis*, *a Suíça*), no case (*in der Schweiz*) and no suffix (tr). In ar the app and the web isolate it.
- **The calling code and the area code** have different names: es *prefijo* / *prefijo de zona*, pt-PT *indicativo* / *indicativo da
  zona*, it *prefisso internazionale* / *prefisso della zona*, fr *indicatif du pays* / *indicatif régional*, de *Landesvorwahl* /
  *Vorwahl*, hi *देश कोड* / *एरिया कोड*, ar *رمز البلد* / *رمز المنطقة*. The bare *prefisso* or *prefijo* is the calling code in a list.
- **The import names the number** in it, fr, de, tr, id, hi and ar: there "the phone" is the device (*Telefon kontrol edilemedi*). pt and
  es keep *telefone / teléfono*, which is also the number.
- A control that opens a list is a verbal noun in ar (*اختيار البلد*), as in §4.1.

**LANG-41: the lines of Home's To do.** A line says a state or what is left to do, and agrees with nobody.

- **Left for later** uses the words of its button, Finish later: it *Da completare dopo*, fr *À finir plus tard*, id *Diselesaikan nanti*,
  hi *बाद में पूरा करने के लिए*, ar *للإكمال لاحقًا*. de is *Für später zurückgestellt*: *aufgehoben* also means canceled, *verschoben* is
  a moved appointment, and *abschließen* is the visit to close. Never *ditunda* or *مؤجل* (postponed).
- **Visit to close.** es and es-MX *Visita por cerrar*: *cerrar una cita* means to arrange one. de *Termin ohne Abschluss*.
- **Record to finish.** de *Unfertiger Eintrag*: *offen* is the opposite of locked. hi *अधूरा रिकॉर्ड*, ar *سجل جلسة غير مكتمل*.
- **Answers to see** keeps the word of the To see chip (LANG-34): de *Ungelesene Antworten*, tr *Okunmamış yanıtlar*, id *Jawaban belum
  dilihat*, ar *إجابات للاطلاع*. hi is *बिना देखे जवाब*, because *देखना बाकी* would have to agree.
- **The title** in ar is *مهام للإنجاز*, the words of a to-do list.

**LANG-42: one verb for registering a visit** (glossary "register (a visit)"; the words of every key are in
`docs/plans/words-register.md`; applied 2026-12-04).

- **fr *Enregistrer*.** *Noter* alone, beside a client's name, reads as rating the client. *Noter* stays for a reaction or a note.
- **de *Erfassen*.** *Eintragen* stays for a value in a field and for a booking made by hand; *festhalten* for a reaction.
- The verb is also Save in fr and tr, to record a sound in it, to note in id and to sign up in ar. So the form's title keeps the noun
  there (*Enregistrer la visite, Ziyareti kaydet, Registra visita, Catat kunjungan, تسجيل الزيارة*), and in de and hi. A round button
  or a chip has the verb alone, with the full name for VoiceOver.
- A visit with no day of its own is *registered that day*, and the word agrees with the visit (es *Registrada*, fr *Enregistrée*).
- A thing not finished has one adjective: de *unfertig*, hi *अधूरा*, ar *غير مكتمل*, for a record and for a draft.

**LANG-43: small rules.** hi *अपॉइंटमेंट* is feminine (glossary): *नई अपॉइंटमेंट*. de writes a capital after a colon before a whole sentence.
de *verlassen* needs its object (*Seite verlassen*). es "as you write them" is *tal como las escribes* (*como las escribas* means any way).

**LANG-44: the words of the client record (D161).**

- **A visit with no day of its own was registered, not written**, in every language (`clientRecord.visit.writtenOn`, `writtenThatDay`),
  and the word agrees with the visit (LANG-42). it says *Registrata in data %@*: *il* changes before 8 and 11. hi uses *दर्ज* alone, which
  agrees with nothing, and *इस दिन* for the date it stands beside.
- **The health form's review.** The line names the form as the row under it does (de *Anamnesebogen*) and uses the words of the chip: fr *à
  revoir depuis le*, id *perlu ditinjau sejak*. hi is *होनी थी*, because *देय* is an amount to pay. tr *gözden geçirme tarihi geçti (%@)* stays.
- **A photo that did not open.** de *Ladefehler*: *lesbar* is said of handwriting and *nicht geöffnet* reads as not opened yet. ar *تعذّر
  الفتح*, as in every other failure.
- **Book (id).** The round button is *Booking* and a wider one *Buat janji*, never *Pesan*, the word of Message beside it.
- **Good to remember** is a title of the Remember family: pt-PT *Para lembrar*. pt-BR *Bom lembrar* is the owner's drawing.
- **The patch test keeps its whole name** in a sentence (*prueba de alergia, uji alergi, Allergietest*); *tes* in id is trying a form (LANG-34).
  pt-BR *testes* is the owner's drawing.
- ar *المستندات المحفوظة* stays: *المحفوظات* alone means archives.

`scripts/check-strings.py` checks *دولة*, *नया अपॉइंटमेंट*, the import's number, Left for later, es *cita* in Visit to close and
the verb of LANG-42 (pt, fr, de), and of LANG-44 the registered visit, *Pesan* (id) and *देय* (hi). No native person has reviewed these texts; every one stays `needs_review`.

### 4.15 Register, Saved and the visit (LANG-45, translator, decided 2026-12-04)

**LANG-45: the words of the new visit screens (D163).**

- **pt-PT *Anotar uma reação*.** LANG-42 already said it: *registar* is for a visit only. Same verb in every key about a reaction.
- **Needed to finalize** has the same words in `visitForm.required`, `visitForm.row.needed` and `fieldEditor.required`. It uses the verb of
  the Finalize button: pt-PT *finalizar*, never *concluir* (glossary "mark as": *concluída* is an appointment).
- **Next and Previous** name the field, so they agree with it: it *Successivo / Precedente*, de *Nächstes / Vorheriges* (*das Feld*). de
  *Weiter / Zurück* would read as leaving the page.
- **Write more** is not translated word by word: fr *Préciser*, de *Ergänzen*, tr *Ayrıntı yaz*, id *Tambah keterangan*.
- **Repeated from a day.** it *Ripetuto dalla visita: %@* (*dal* changes before 8 and 11). id *Diulang dari kunjungan %@*: *dari* right
  before a date reads as "since".
- **Return booked (tr)** *Dönüş randevusu verildi*: *randevu vermek* is what the salon does, and the button says *Dönüş randevusu ver*.
- **Units of a product** are one word. The number 1 has its own plain key (`productUnit.drops.one`, `productUnit.units.one`). de, tr, id, hi
  and ar have the same word in both. ar stays singular after any number (*قطرة, وحدة*), as on a label.

`scripts/check-strings.py` checks the pt-PT verb, the same words of Needed to finalize and the one-word units. No native person has reviewed
these texts; every one stays `needs_review`.

### 4.16 The forms, second delivery (LANG-46, copywriter, decided 2026-12-04)

**LANG-46: the words of the new form screens (D163).**

- **One word each.** tr *yanıt*, never *cevap*. hi points are *अंक*, never *पॉइंट*. pt-PT *link*; *ligação* is the connection. "In the record" is
  the client record of the glossary: fr *dossier*, de *Akte*, tr *dosya*, id *berkas*.
- **Reviewed** has the verb of its chip and, outside en, pt-BR and id, a colon before the day ("today" or a date, so no preposition
  fits): it *controllata*, fr *relue*, de *geprüft*, hi *जाँच हो गई*.
- **More or fewer points than on a day.** The day is always a date, never "yesterday" (LANG-47). hi *के मुकाबले*: *से* also
  means "since". Never better or worse.
- **Changed**, the short filter, agrees with the answers or is a noun (LANG-47). hi is
  *बदले हुए*: *बदला* alone also means revenge.
- **A short date can end with a dot** (pt-BR and fr *nov.*), so no full stop follows it. it *Scadenza: %@* as in LANG-35.
- The drawing says *a cliente*; LANG-01 keeps *o cliente*.

`scripts/check-strings.py` checks *yanıt*, the client record, the pt-PT link and the tr Before. No native person has reviewed these
texts; every one stays `needs_review`.

**LANG-47: native pass over LANG-46 (translator, decided 2026-12-04).**

- **A noun stands before the date**, so no preposition changes with the number and the day is not read as a number of points: it
  *rispetto al giorno %@* (*al* changes before 8 and 11), tr *%@ tarihine göre* (the ending is on *tarih*), id *dibanding tanggal %@*,
  ar *عن يوم %@*. The same points: it *del giorno*, tr *tarihindekiyle*, id *dengan tanggal*, ar *كما في يوم*.
- **Reviewed keeps its colon** in pt-PT, es, it, fr, de, tr, hi and ar: the day is "today" or a date, and the line is a label.
- **Changed** is a noun in es *Cambios*, it *Cambiamenti*, fr *Changements*, ar *التغييرات*. it *Cambiate* is also an order; ar *ما تغيّر* is
  also "did not change".
- **Compare with** is a title over answers: tr *Karşılaştırılacak yanıt*.
- **Read only** has one wording in `forms.row.readOnly` and `clientRecord.about.readOnly`: pt-BR *Só para ler*, because *para ver* is the
  count of answers to see on the same row; es *Solo lectura*, tr *Salt okunur*, hi *सिर्फ़*, as in every other line.

`scripts/check-strings.py` checks the one wording of Read only and the ar filter.

### 4.17 Services, options and packages (LANG-48, copywriter, decided 2026-12-05)

**LANG-48: the words of the services batch (D180 to D190).** The glossary rows *package*, *service option* and
*service category* hold the terms.

- **A session in a package reads like a session in a plan** (glossary *session*, LANG-29): *Session 1 of 10*, pt *Sessão 1 de
  10*, tr *Seans 1 / 10*, hi *सेशन 10 में से 1*. In a sentence the ordinal is a word: *the first session*, *a primeira sessão*, *la
  primera sesión*, *la prima seduta*, *la première séance*, *die erste Sitzung*, *ilk seans*, *sesi pertama*; never *1ª*, *1.ª*,
  *1re* or *ke-1*.
- **id *paket perawatan***, in the app and on the page: *Paket* alone is the subscription plan. id an option is *opsi*, never *pilihan*.
- **A quoted page price quotes the page** (`services.options.hintFrom`, since removed): id *Mulai dari %@*, as the web's
  `price.from` writes it; tr is *%@ ve üzeri* since LANG-68 (§4.36).
- **The toxin suggestion says what it does, not the drug** (`injectables.toxin`, the pt-BR `toxin` category): *Anti-wrinkle
  injections* in every language (pt-BR *Aplicação antirrugas*, fr *Injections antirides*, de *Anti-Falten-Injektionen*). The
  suggestion is published on her booking page, and many markets forbid naming a prescription drug to the public. She can
  rename it.
- **US English says follow-up for an injector's check visit** (*Follow-up Visit*, *Consultations and follow-ups*); en-GB keeps
  *Review Appointment* and *review*, the UK clinics' word.
- **Lash and brow** in every language (D181): it *Lash e brow artist*, fr *Spécialiste cils et sourcils*. it *Other* is *Altro*,
  the list word; the it plurals name both forms (*estetiste(i)*).
- **No client gender in quick answers** (LANG-01): en *Own hair*, *Brings own hair*; pt *Cabelo próprio*; es *Cliente de láser*;
  hi *लाते हैं*; ar *يُحضر شعره معه*. es (Spain) *quiropodia* is a podiatrist's act: the session is *Sesión de cuidado de pies*.
- ar massage is *مساج* in the app's sentences too (LANG-32).

No native person has reviewed these texts; every one stays `needs_review`.

### 4.18 Profession names and the services catalog, native pass (LANG-49, translator, decided 2026-12-05)

**LANG-49: the native pass over the services batch (D180 to D192).** It settles the forms LANG-48 left open.

- **Both forms, in each language's usual short way (D180).** pt-BR and pt-PT use the owner's form: feminine first,
  then the masculine's last letter in brackets: *Cabeleireira(o)*, *Depiladora(o)*, *Maquiadora(o)*, *Maquilhadora(o)*.
  Barbers start with the masculine: *Barbeiro(a)*. es and it also put the feminine first, with the masculine ending in
  brackets (*Peluquera(o)*, *Maquilladora(or)*, *Massaggiatrice(tore)*).
  **fr** writes the masculine with the feminine ending in brackets, as French diplomas and job ads do:
  *Esthéticien(ne)*, *Coiffeur(euse)*, *Barbier(ère)*, plural *esthéticien(ne)s*. A reversed form like
  *Esthéticienne(ien)* looks like a typo in French.
  **de** never uses a slash, star or colon (§2.1). One person is the pair joined by *oder*: *Kosmetikerin oder
  Kosmetiker*, and barbers *Barbier oder Barbierin*. The plural pair uses *und*.
  **ar** keeps the slash between two full words, feminine first: *خبيرة/خبير تجميل*. Nothing forbids the slash in
  Arabic, and it is the usual way to write both forms. The plural pairs with و.
  en, tr, id and hi have no gendered titles.
- **No protected or medical title.** A profession's name says what she does. It never uses a title the law keeps for
  doctors or registered health professionals:
  - fr *Spécialiste des injections esthétiques*, not *Médecin esthétique*.
  - it *Specialista in trattamenti iniettivi* and *Consulenza trattamenti iniettivi*, not *medicina estetica*.
  - Foot care is *Especialista en cuidado de (los) pies* in es, es-MX and es-419, *Especialista em cuidados dos pés*
    in pt-PT and *Foot health practitioner* in en-GB. *Podólogo*, *podologista*, *podiatrist* and *chiropodist* are
    regulated titles in those markets. pt-BR keeps *Podóloga(o)* (D181, the owner's word).
  - fr massage is *Praticien(ne) en massage bien-être*: in France, *massage* alone belongs to physiotherapists.
- **No promised result in a service name.** es-MX and es-419 say *Masaje modelador*, never *reductivo*. The name shows
  on her public booking page, and *reductivo* promises weight loss.
- **A quick answer records what she did. It never gives advice.** The next step that was *See a doctor* (foot care and
  Other) now means *Referred to a doctor*: pt-BR *Encaminhamento ao médico*, pt-PT *Encaminhamento para o médico*, es
  and es-419 *Derivación al médico*, es-MX *Canalizado al médico*, it *Invio al medico*, fr *Orientation vers un
  médecin*, de *An Arztpraxis verwiesen*, tr *Doktora yönlendirildi*, id *Dirujuk ke dokter*, hi *डॉक्टर को रेफ़र
  किया*, ar *إحالة إلى الطبيب*.
- **Quick answers about the client follow LANG-01** (§4.3):
  - fr *Client laser*, *Porte des locks*, *Résultat apprécié*.
  - es *Le gustó el resultado*; it *Risultato gradito*, *Fronte aggrottata*; pt-PT *Gostou do resultado*.
  - ar uses the masculine generic: *يحب*, *يفضّل*, *يمارس*, *راضٍ*.
  - de has no *Läufer/in*: write *Läuft regelmäßig*, *Sportlich aktiv*.
- **Waxing areas use each market's own price list.**
  - es (Spain): *Ingles*, *Ingles brasileñas*, *Ingles integrales*.
  - es-MX: *Línea de bikini*, *Bikini completo*, *Bikini brasileño*.
  - it: *Inguine parziale*, *Inguine completo*, *Inguine brasiliano*.
  - pt: *Virilha simples / cavada / completa* (pt-PT *brasileira*); fr *Maillot simple / échancré / brésilien*.
  - *Flanks* is a body-contouring area: pt and es *Flancos*, it *Fianchi*, fr *Flancs*, de *Flanken*, tr *Bel
    yanları*, ar *الخاصرتان*.
  - *Shaping only* is brow design without tint: pt *Só design*, es *Solo diseño*, fr *Restructuration seule*, de *Nur
    Formen*.
- **Injectables categories.** en keeps *Anti-wrinkle* and *Consultations and follow-ups* (en-GB *Consultations and
  reviews*). tr says *Kırışıklık karşıtı uygulamalar*, because a Turkish adjective cannot stand alone as a heading.
  pt-PT says *Avaliações e revisões* and *Avaliação de harmonização facial*, because a first talk in pt is *Avaliação*
  (LANG-32).
- **en-GB uses the UK trade's words:** *Beauty therapist*, *Foot health practitioner*, *Colour*, *Make-up*, *Bridal and
  occasions*, and British spelling in quick answers (*Discoloured*, *Moisturise*, *Sterilised*). en (US) says *Bridal
  and events*.
- **pt-BR hair color** is *Coloração*, the word on Brazilian salon menus.

`scripts/check-professions.sh` checks German slashes, the French bracket order, the protected titles, *reductivo*,
*See a doctor* and the client forms above. No native person has reviewed these words; every file stays `needs_review`.

### 4.19 How long, not what time (LANG-50, translator, decided 2026-12-05)

- **A row that says how long something lasts uses the language's word for duration, never its word for a time of day.** This covers duration rows and the add-on's time row (`addOns.editor.extraTime`, en "Time").
  - id: *Durasi*, never *Waktu*.
  - hi: *अवधि*, never *समय*.
  - fr, de, tr, ar: *Durée*, *Dauer*, *Süre*, *المدة*.
  - pt, es, it: *Tempo* or *Tiempo* is fine, because a time of day there is *Hora* or *Horário* (*Ora* or *Orario* in Italian).

### 4.20 Forms, photos, files and consents by link (LANG-51, copywriter, decided 2026-12-06)

**LANG-51: the words of the forms wave (D188, D189, D191; plan `docs/plans/forms-documents-2026-12.md` section 6).** English
master first; the translator sets each localization.

- **Consent, one word in buttons and titles.** en *Consent* (the tag on her list, "Consent signed", "A client signed a
  consent"); never *consent form*, *waiver*, *release* or *agreement*, because *form* is what a client answers (§4.4) and
  the others are legal claims the app does not make. The client's verb is *Sign*, the state *Signed*, her action *Ask for a
  signature*. The name she gives her own document (*Lash extension consent*, pt-BR *Termo de …*) is hers and never a UI
  word. The other localizations keep the glossary row *consent* (pt-BR *Consentimento*, D188; tr *onam*, LANG-13).
- **Her own form, the third door of New form.** en ***From your own form***, beside *Blank* and *From a template*. It
  names what she has (the form she already uses), not the file type, so a scan, a photo, a PDF and a Word file all fit,
  and it keeps the glossary's *form* (§4.4). pt-BR must not use *ficha*, which is the client record (§4.2); the
  translator decides the words (for example *Do seu formulário*). The sheet behind it says *Bring the form you already
  use*. Until the import ships it says it is not available yet and points to Blank and templates: no date, no promise.
- **How the client sees a request.** A photo request says what to photograph and how in one line (*Photos of your face:
  from the front and from each side, in daylight, without makeup.*); a file request names the document and that it is
  optional (*Recent test results, if you have them.*). The purposes are the camera's *photo type* (Before, Progress,
  After), never *purpose* on screen.
- **Files a client brings.** US English *test results*, never *exams* (a physical examination in the US); *Doctor's note*,
  *Doctor's report*. Never *medical clearance* or *cleared*: the app organizes the document, it never says a client may
  have a treatment (organizer, not clinician).
- **The authorization box** is the client's own sentence and names the professional, never a pronoun: *kept on
  {name}'s iPhone*. Its words have a version (`AUTHORIZATION_TEXT_VERSION`, now `2026-12-3`); a change of the words in
  any language is a new version in the same change.
- **The consent page quotes the legal texts.** *I have read and agree* (the guardian: *as the parent or guardian*), *Sign
  with your finger*, *I cannot draw: sign with my typed name*, *Mother / Father / Other guardian*: the privacy policy
  (section 4 / A4) quotes the same words, so a change to one is a change to both.
- **en and en-GB.** en *Two-week follow-up*, en-GB *Review after 2 weeks* (LANG-48); en *wax* as a noun (*your first
  wax*); en-GB *make-up*, *trainers*. The form templates and the profession catalog have their own en-GB files, written
  by hand.

**LANG-51, F4 (copywriter, 2026-12-06): Documents, files and the patch test.** English master; the translator sets the
other localizations.

- **A patch test is checked**, never *read* (a dermatology word): *Check later* (the first choice of the result and the
  amber chip), *Ready to check on {date}*, the push *Patch test ready to check* / *Open Bello Hub to note what you saw.*
  (the event only). The line under the result names when the test is ready, never when the reminder rings: quiet hours
  can move the reminder and notifications can be off. pt-BR may keep the canvas *Ver depois*; no language uses its
  check-in word for it.
- **Files the client brings** have the chips *Test results*, *Doctor's report*, *Prescription*, then her professions'
  suggestions, then *Other* (pt-BR canvas *Exame, Laudo, Receita, Outro*); a chip with the same words as another shows
  once. The heading is *What it is*, like the consent's *What it is about*.
- **The three tiles** sit under *The paper or file* (the Signed paper and File sheets share it); *Scan / With the camera*,
  *Photo / From your library*, *File / From Files*, the app's name as iOS writes it in each language (like *Photos*,
  §4.11). The picker opens Files, not WhatsApp, so no tile names WhatsApp; the File sheet's line says where the file
  comes from (*A paper the client brought or a file they sent you.*), and a market may name WhatsApp there.
- **The Add sheet's two parts** say where each is done: *On the client's phone* / *On your iPhone*.
- **History** says *Sent by the client* (the words of a health form the client sent), with the count of photos and files.

**LANG-51, F5 and F6 (copywriter, 2026-12-06): her own form, Your questions and consents by link.** English master; the
translator sets the other localizations.

- **Her own form.** The door *From your own form* opens a sheet titled ***Your own form*** (*Bring the form you already
  use.*). Its three sources have the Add sheet's words (*Scan / With the camera*, *Photo / From your library*, *File /
  PDF or Word, from Files*). The privacy line promises only what is true: *Read on your iPhone. The photo or file never
  leaves it.* The questions she saves go to her forms like any other, so no screen says *nothing leaves your iPhone*.
  The next header is *What is it?* (not *this form*: it can be a consent).
- **Apple Intelligence** (D189) is Apple's name, as Apple writes it, never translated, in text only and never with
  Apple's logo: *Questions suggested by Apple Intelligence, on your iPhone.*, the claim of the privacy policy. It never
  says the app or the model checked, understood or approved anything.
- **The health form import** turns on what the health form already asks and makes the rest her own questions (*Already
  in your health form*, *Your new questions*). Lines left out say why: *Already covered by Bello Hub* (name, date,
  signature, contact) or *Text, not a question*.
- **Her own health questions** use the builder's words: *Answer type*, *Free text*, *Required*, *How your client sees
  it*; the row is *Add a question* under *Your questions*. Required says what the page does: *Clients must answer it to
  send the form.*
- **The consent editor.** *Full name and signature* (never *finger signature*: the page also takes a typed name),
  *Ask for a selfie* (*Taken live as they sign, never from their photos.*). Locked on for injectables, it says it is
  Bello Hub's rule (*For injectables, Bello Hub always asks for the selfie.*), never a law. The text box footer keeps
  *the text and its legal validity are yours* (Terms, plan G8).
- **The signed copy** is a document: no contractions (*does not*, *cannot*); *Signed text*, *Selfie taken when signing*,
  *Text code*.
- **The send sheet** labels its rows like *To* and *Form*: *Appointment*, with *None*.

**LANG-51 in each localization (translator, 2026-12-06).** The words LANG-51 leaves to the translator, as shipped; the
glossary rows (*consent*, *form*, *health form*, *appointment*, *client record*) are not repeated here.

- **Consent in buttons and titles** is the glossary word alone: pt-BR and pt-PT *Consentimento* (never *Termo*, which is
  the name she may give her own document), es *Consentimiento*, it *Consenso*, fr *Consentement*, de *Einwilligung*, tr
  *Onam*, id *Persetujuan*, hi *सहमति*, ar *موافقة*. *Ask for a signature*: pt *Pedir assinatura*, es *Pedir firma*, it
  *Chiedi la firma*, fr *Demander une signature*, de *Unterschrift anfragen*, tr *İmza iste*, id *Minta tanda tangan*, hi
  *हस्ताक्षर माँगें*, ar *طلب توقيع*.
- **The door *From your own form*** keeps the glossary *form*: pt-BR *Do seu próprio formulário* (never *ficha*, the
  client record), pt-PT *A partir do seu formulário*, es *Desde tu propio formulario*, it *Dal tuo modulo*, fr *À partir
  de votre formulaire*, de *Aus deinem eigenen Formular*, tr *Kendi formunuzdan*, id *Dari formulir kamu sendiri*, hi
  *अपने फ़ॉर्म से*, ar *من نموذجك الخاص*; the sheet title is the same noun (*Seu próprio formulário*, *Il tuo modulo*,
  *نموذجك الخاص*…).
- **Check later** (the patch test): pt-BR *Ver depois*, pt-PT *Ver mais tarde*, es-MX *Revisar después*, es *Revisar
  luego*, it *Da controllare*, fr *À vérifier*, de *Später prüfen*, tr *Sonra bakılacak*, id *Cek nanti*, hi *बाद में
  देखें*, ar *التحقق لاحقًا*; *Ready to check on {date}* keeps the same verb. Never the language's check-in word.
- **Scan**: pt-BR *Escanear* (what a Brazilian does to a paper; *digitalizar* reads as office work), also in older keys
  (*Escanear papel*, *papéis escaneados*); pt-PT *Digitalizar*, es *Escanear*, it *Scansiona*, fr *Numériser*, de
  *Scannen*, tr *Tara*, id *Pindai*, hi *स्कैन करें*, ar *مسح ضوئي*.
- **Files** is the iOS app as iOS names it: pt-BR *app Arquivos*, pt-PT *app Ficheiros*, es *app Archivos*, it *app File*,
  fr *app Fichiers*, de *„Dateien“*, tr *Dosyalar*, id *app File*, hi *“फ़ाइलें”*, ar *«الملفات»*. The photo library: pt-BR
  *galeria*, pt-PT and es *biblioteca*, it *libreria*, fr *photothèque*, de *Mediathek*, tr *kitaplık*, id *pustaka*, hi
  *लाइब्रेरी*, ar *المكتبة*.
- **Apple Intelligence** is never translated and takes no article where the language would give it a gender: pt
  *Perguntas sugeridas no seu iPhone com Apple Intelligence.*, es *Preguntas sugeridas en tu iPhone con Apple
  Intelligence.*; the others put it as the agent (*suggerite da*, *suggérées par*, *von … vorgeschlagene*).
- **Appointment** in the send sheet is the glossary row (*Agendamento*, *Marcação*, *Cita*, *Appuntamento*,
  *Rendez-vous*, *Termin*, *Randevu*, *Janji temu*, *अपॉइंटमेंट*, *الموعد*); *None* agrees with that noun (pt-PT *Nenhuma*,
  es *Ninguna*, de *Keiner*).
- **The signed copy** is in the formal register of each language, whatever the app's address: it speaks of the client
  in the third person, no contractions or colloquial verbs; its tick line quotes the language's consent page
  (pt-BR *Marcou “Li e concordo”*, ar *تم تحديد «قرأتُ وأوافق»*).
- **The selfie** is Bello Hub's rule, never a law: pt-BR *Para injetáveis, o Bello Hub sempre pede a selfie.*, de
  *Bei Injektionen fragt Bello Hub immer nach dem Selfie.*, fr *Pour les injectables …*. The word: pt *a selfie*, es-MX *la selfie*, es *el selfie*, it and fr *il*/*le
  selfie*, de *das Selfie*, tr *selfie*, id *swafoto*, hi *सेल्फ़ी*, ar *صورة سيلفي*.
- **The consent page and the legal texts** say the same words: the tick box (pt-BR *Li e concordo*, pt-PT *Li e
  concordo*, es *He leído y acepto*, it *Ho letto e accetto*, fr *J’ai lu et j’accepte*, de *Ich habe gelesen und bin
  einverstanden*, tr *Okudum ve kabul ediyorum*, id *Saya sudah membaca dan setuju*, hi *मैंने पढ़ लिया है और मैं सहमत
  हूँ*, ar *قرأتُ وأوافق*) and the person who signs for a minor: pt-BR *responsável*, pt-PT *encarregado de educação*, es
  and it *tutor*/*tutore*, fr *tuteur*, de *sorgeberechtigte Person*, tr *veli* (never *vasi* there), id *wali*, hi
  *अभिभावक*, ar *ولي الأمر* (never *الوصي* there).
- **Files a client brings**: pt-BR *Exame, Laudo, Receita, Outro*; pt-PT *Análises, Relatório médico, Receita*; es-MX
  *Estudios, Informe médico, Receta*; es *Análisis, Informe médico, Receta*; it *Analisi, Referto, Ricetta*; fr *Résultats
  d’analyses, Compte rendu médical, Ordonnance*; de *Befund, Arztbericht, Rezept, Sonstiges*; tr *Tahlil sonucu, Doktor
  raporu, Reçete*; id *Hasil lab, Laporan dokter, Resep*; hi *टेस्ट रिपोर्ट, डॉक्टर की रिपोर्ट, पर्चा*; ar *نتائج تحاليل، تقرير
  طبي، وصفة طبية، غير ذلك*. *Doctor's note* is a note, never a clearance: pt-BR *Declaração do médico*, pt-PT *Declaração
  médica*, es-MX *Nota médica*, es *Nota del médico*, it *Lettera del medico*, fr *Courrier du médecin*, de *Arztbrief*, tr
  *Doktor yazısı*, id *Surat dokter*, hi *डॉक्टर का नोट*, ar *رسالة من الطبيب*.
- **Two-week follow-up** (template): pt-BR *Retorno de 15 dias* (the injectors' word), pt-PT *Revisão às 2 semanas*, es-MX
  *Seguimiento a las 2 semanas*, es *Revisión a las 2 semanas*, it *Controllo dopo 2 settimane*, fr *Suivi à 2 semaines*,
  de *Kontrolle nach 2 Wochen*, tr *2 hafta sonra kontrol*, id *Kontrol 2 minggu*, hi *2 हफ़्ते बाद फ़ॉलो-अप*, ar *متابعة بعد
  أسبوعين*.
- **The sample client** in *formTest.message.client* is a common first name in the market, never a celebrity: en *Emma*,
  pt-BR *Ana*, pt-PT *Inês*, es-MX (and es-419) *Mariana*, es *Lucía*, it *Giulia*, fr *Camille*, de *Anna*, tr *Elif*, id
  *Dewi*, hi *प्रिया*, ar *سارة*.
- **Arabic punctuation** everywhere a client or she reads it (app, web, templates, legal): *؟* *؛* *،*, never *?* *;* or a
  Latin comma after an Arabic letter (checked by `scripts/check-strings.py` for the app; the templates, catalog and web
  had none on 2026-12-06).
- **Form templates and the catalog's photo and file requests** address the client as §4.3 does (pt-BR *você*, pt-PT
  formal third person, es and it *tú*/*tu*, fr *vous*, de *Sie*, tr *siz*, id *Anda*, hi *आप*, ar neutral); es-419 copies
  es-MX; fr keeps the no-break spaces of LANG-38 there too.

**LANG-51, the welcome loop and the last forms words (copywriter, 2026-12-07).** English master; the translator sets the
other localizations (pt-BR of the welcome loop is the owner's and final).

- **The six captions** (D194) are a picture's subtitles: two short lines at most, no period, read while they move. en
  *Clients book on their own*, *The record fills itself in*, *Signed and filed*, *Before and after, in seconds*, *Clients
  come back*, *All in one record*. The client is the plural or *the client* (LANG-01), as in the Calendar's link card
  (*Clients book on their own from your link.*). *Filed* says only that it is kept in her record.
- **The VoiceOver summary names no duration** (the loop plays at 0.7x and as stills with Reduce Motion): en *A short
  animation: …*; pt-BR *Animação curta: …* (owner, 2026-12-07: a round lasts about 21 s and Reduce Motion shows stills).
- **The loop's sample data** looks like the app in that language: the calendar's *Free*, the record's *Remember* (the
  word of `calendar.visit.toRemember`), the booking page's *Choose a time* and *Question 1 of 3*, the consent page's
  *I have read and agree* and *Sign with your finger*. Her consent's title is her own name for the document (en *Treatment
  consent*, never *Consent form*; pt-BR *Termo de consentimento*). The service is the market's everyday word for a facial
  (en *Facial*), the same in the client's message and in her follow-up. The names are made up and common in the market,
  never a celebrity: en *Emma Reed*, *Mia Lopez*, *Chloe Park*; the first client's first name follows the sample names
  above.
- **Her own question's details** (D198): her switch *If yes, ask for details* (*A yes opens an optional text box for the
  client.*); the client reads the label *Details* (the page adds *optional*), never *Tell us more* (*us* is not the
  professional).
- **No signature at booking** (D235): Bk-8 says *If {name} needs your signature, you'll get a link or sign on the day.*
  The client's verb stays *sign*.
- **The home-visit address** (D236): the fields follow the country's own words (*bairro*, *colonia*, *mahalle*, *PIN
  code*); *May be outside {name}'s area* is a note, never a refusal; *Remember on this device*. The words live in the
  lazy `home` part (`web/src/i18n/parts/`), loaded only on a home-visit booking, so the core chunk stays inside the hi
  budget (14.9 of 15 KB).
- **How to take them** is the photo request's optional field (*Optional: light, distance, angles*), the *how* of LANG-51's
  one line.

**LANG-51, the welcome loop and the last forms words in each localization (translator, 2026-12-07).** As shipped in
`welcome-loop.json`, `forms-fixes-2026-12-07.json` and the web's `cl4.details` / `cl4.consentNext`.

- **Captions** follow the English plural (LANG-01) and the Calendar's link card: pt-PT *Os clientes marcam sozinhos*, es-MX
  *Los clientes agendan por su cuenta*, es *Los clientes reservan por su cuenta*, it *I clienti prenotano da soli*, fr *Les clients réservent
  eux-mêmes*, de *Deine Kundschaft bucht selbst*, tr *Müşteriler kendileri randevu alır*, id *Klien memesan sendiri*, hi
  *क्लाइंट ख़ुद बुक करते हैं*, ar *يحجز العملاء بأنفسهم*. *Filed* is the language's filing verb (*arquivado*, *archivado*,
  *archiviato*, *classé*, *abgelegt*, *dosyalandı*); ar *تم التوقيع والحفظ* has no subject, so no gender. The record is the
  glossary row (ficha, scheda, dossier, Akte, müşteri dosyası, berkas klien, रिकॉर्ड, سجل).
- **The facial** is the word a client of that market says, the same in the agenda, the client's message and her
  follow-up: pt-BR *tratamento facial* (owner), pt-PT *limpeza de pele*, es-MX *facial*, es *limpieza facial*, it *pulizia
  viso*, fr *soin du visage*, de *Gesichtsbehandlung*, tr *cilt bakımı*, id *facial*, hi *फ़ेशियल*, ar *تنظيف البشرة*.
- **Sample names** (made up, common, three different initials): pt-PT *Inês Silva, Marta Costa, Rita Lopes*; es-MX (and
  es-419) *Mariana López, Valeria Soto, Daniela Cruz*; es *Lucía García, Marta Ruiz, Paula Sanz*; it *Giulia Rossi, Chiara
  Conti, Sara Greco*; fr *Camille Martin, Léa Bernard, Manon Petit*; de *Anna Weber, Lea Schulz, Marie Braun*; tr *Elif
  Yılmaz, Zeynep Kaya, Ayşe Demir*; id *Dewi Rahayu, Putri Amalia, Rina Kusuma* (never *Lestari* or *Sartika*: famous
  bearers); hi *प्रिया शर्मा, नेहा वर्मा, अंजलि गुप्ता*; ar *سارة أحمد، نور حسن، ريم خالد*. The business stays *Maria Beauty*.
- **Her consent's title** is what that trade calls its own paper: pt-PT *Declaração de consentimento*, es-MX *Carta de
  consentimiento*, es *Hoja de consentimiento*, it *Consenso al trattamento*, fr *Consentement aux soins*, de
  *Einverständniserklärung*, tr *Uygulama onam formu*, id *Persetujuan perawatan*, hi *सहमति पत्र*, ar *إقرار وموافقة*.
- **The Illustration tag** is the market's disclaimer for a picture that is not real: es *Imagen ilustrativa*, it
  *Immagine illustrativa*, tr *Temsili görsel*, hi *प्रतीकात्मक चित्र*, ar *صورة توضيحية*; the others *Ilustração*,
  *Illustration*, *Ilustrasi*.
- **The sample texts a client reads** (`sample.chooseTime`, `question`, `signHint`, `followUpMessage`) take the client
  address and are in `CLIENT_FACING` of scripts/check-strings.py (de *Sie*, id *Anda*, tr *siz*); the booking page's words
  are copied from web `cl3.time`, `cl10.step`, `cl11.agree` and `cl11.sign.label`, and the options from the health form.
  Her follow-up never assumes the client's gender: ar *هل نحجز الموعد التالي؟*, hi *अगला अपॉइंटमेंट बुक कर दूँ?*. The client's
  own message may be feminine (pt *obrigada*): she is the named sample client.
- **If yes, ask for details** and the client's label say the same noun: pt *detalhes / Detalhes*, es *detalles / Detalles*,
  it *dettagli / Dettagli*, fr *précisions / Précisions*, de *nähere Angaben / Nähere Angaben*, tr *ayrıntı / Ayrıntılar*, id
  *keterangan / Keterangan* (the word of Indonesian forms), hi *विवरण*, ar *التفاصيل*.
- **The consent after the health form** names the professional as the subject of *asks*, never a possessive: pt *{name}
  pede a sua assinatura*, es *{name} te pide tu firma*, it *ti chiede la firma*, fr *vous demande votre signature*, de
  *bittet um Ihre Unterschrift*, tr *imzanızı rica ediyor*, id *meminta tanda tangan Anda*; hi *{name} को आपके हस्ताक्षर
  चाहिए* and ar *التوقيع بطلب من {name}* avoid a verb that would give the professional a gender.
- **How to take them** mirrors *What to photograph* in each language (*Como fotografar*, *Cómo fotografiar*, *Come
  fotografare*, *Comment photographier*, *Wie fotografiert werden soll*, *Nasıl çekilecek*, *Cara memotret*, *फ़ोटो कैसे लेनी
  है*, *طريقة التصوير*).

### 4.21 Her two devices and the copies (LANG-52, translator, decided 2026-12-09)

The words of D206, D208, D209, D211, D215 and D217 (multi-device.json, fix-import-key.json, go-online-minimums.json), as
shipped. English master first; these are the localizations' calls.

- **Device** (glossary row "device"): pt-BR *aparelho* in the app, the everyday word for her iPhone or iPad (*Seu outro
  aparelho*, *Conta excluída em outro aparelho*); the booking pages' *Esquecer este dispositivo* (the browser idiom a
  client knows) and the legal texts keep *dispositivo*. pt-PT, es, it *dispositivo*, fr *appareil*, de *Gerät*, tr
  *cihaz*, id *perangkat*, hi *डिवाइस*, ar *جهاز* (this iPhone: *هذا الـ iPhone*). The other device's version of a visit
  (D209) is each language's *version* (*versão, versión, versione, version, Version, sürüm, versi, संस्करण*), except ar
  *نسخة*: *الإصدار* (glossary "version") is a form's numbered release, and a visit saved twice is a copy.
- **Merge (D208, D211) is the client merge screen's verb**, letter for letter (clientMerge.title, glossary row
  "merge"): pt-BR *Mesclar*, pt-PT *Juntar*, es *Combinar*, it *Unisci*, fr *Fusionner*, de *Zusammenführen*, tr
  *Birleştir*, id *Gabungkan*, hi *मिलाएँ*, ar *دمج*: the copies of a service or tag and a client on her list twice say
  the same word, and clients.doubled.message quotes the button. Where the imperative would read as the sentence's own
  verb, the label is quoted in the language's marks (it «Unisci», tr, id, hi “ ”, ar «دمج»); pt, es, fr and de read
  the bare infinitive as the subject (*Mesclar mostra os dois antes*). Toasts take its participle (*Cópias mescladas*,
  pt-PT *Cópias juntadas* as *Perfis juntados*, *Copie unite*, *Kopien zusammengeführt*).
- **Keep both agrees with "copies"** (duplicates.confirm.title), also when the question is about a doubled client: pt
  *Manter as duas*, es *Conservar las dos*, it *Tienile entrambe*, ar *الإبقاء على النسختين*; fr *Garder les deux*, de
  *Beide behalten*, hi *दोनों रखें*, id *Pertahankan keduanya* have no gender. tr keep-choices in a dialog are the
  jussive *kalsın* (*İkisi de kalsın*, *Bu sürüm kalsın*), as *Eskisi kalsın* and *Böyle kalsın* already are.
- **A service's time is its duration.** A text that names what a service has uses the field's word (*Duração,
  Duración, Durata, Durée, Dauer, Süre, Durasi, अवधि, المدة*), never pt/es *tempo/tiempo*, though the English master
  says "time".
- **Where she sees clients** (goOnline.add.place) uses the words of its Booking page row (readiness.place): it *dove
  incontri i clienti*, fr *où vous exercez*, de *wo deine Termine stattfinden*, ar *مكان تقديم الخدمة*; never a verb of
  receiving (*ricevi, recevez, empfängst, استقبال*), which leaves out home visits. ar puts a page online with *نشر*.
- **ar: a client's name is never the subject right after a verb.** A verb before `%@` or `{name}` must agree with
  that person (*أرسلت سارة*), and the app cannot know it, so the thing becomes the subject and she the receiver:
  *وصلتك صورة جديدة من %@ عبر صفحة الحجز.* (as *تصلك رسالة من {name}*, §4.5). Older keys that still put a masculine
  verb before the name (bookingRequest.subtitle, rescheduleRequest.subtitle, alerts.activity.bookedAtLimit,
  alerts.overlap.message, waitlist.chooseTime.message) change when they are next touched.
- **Screen names in running text**: hi and ar quote them (*इसे “फ़ॉर्म” में खोलें*, *في «النماذج»*), as
  forms.saved.where does; bare, hi *फ़ॉर्म में* reads "in the form". tr writes the typographic apostrophe after a name
  (*Formlar’da*, *iPhone’dan*); new fr and it keys follow LANG-16 and LANG-21 (*J’ai compris*, *Jusqu’à*), and
  deletedElsewhere.done keeps the words of alerts.mailbox.imported.done.
- **The client's Details label** on her own question (web `cl10.details`, D198) is the noun of *If yes, ask for
  details* and of `cl4.details` (LANG-51): fr *Précisions*, de *Nähere Angaben*, id *Keterangan*, ar *التفاصيل*.
- **Smaller calls.** es-MX *llenar* (not *completar*) a form, also in her own block's line; de *schriftlich*, not *in
  Worten*; fr a scanned form is *le formulaire papier* with *un schéma à annoter*; the opening words of a form are it
  *Due parole*, fr *Quelques mots*, id *Kata pengantar*, ar *كلمة*.

`LANG-52` rules in scripts/check-strings.py fail on pt-BR *dispositivo* in the app, on a duplicates.keep that does not
agree with the copies (pt, es, it, ar), on a clientMerge.title or clients.doubled.message without the verb of
duplicates.merge (`SAME_VERB`), and on a deletedElsewhere.done that differs from alerts.mailbox.imported.done
(`SAME_WORDS`).

### 4.22 Forms and consents, P1 and P2 (LANG-53, translator, decided 2026-12-09)

The native pass over `forms-p1.json`, `forms-p2.json` and `more.row.forms` (D218 to D222), after the copywriter's pass.
English master first; these are the localizations' calls.

- **The Usage counts** (`forms.detail.usage.*`) use the words the app already gives a link in that state, so a number
  and the link it counts read the same: pt-BR *Aguardando* (as `clientRecord.documents.waitingAll`) and *Expirados*
  (*Link expirado*; *vencido* is a bill), es and es-MX *Pendientes*, hi *समाप्त*, ar *منتهية الصلاحية*. A count agrees
  with the links (pt *Respondidos*, es *Firmados*), never with her.
- **Test results in a list of what a form asks** are the File request's chips (LANG-51): pt-PT *análises*, it *analisi*,
  fr *analyses*, id *hasil lab* (*tes* is trying a form, LANG-44), hi *टेस्ट रिपोर्ट* (*जाँच* is a check), ar *نتائج
  التحاليل*. pt-BR *exames*, es-MX *estudios*, es *análisis*, de *Befunde*, tr *tahliller* stay.
- **A form is filled in** where the language says so of a paper: de *ausfüllen* (also in the More row's line), tr
  *doldurmak*; it *compilare*. The English *answer* stays for a question.
- **The paper** she brings is it *il foglio* (*sul foglio*, *dal foglio*): *sulla carta* also means "in theory". ar a
  scan is always *مسح … ضوئيًا* (§4.7): *مسح الورقة* alone reads as erasing it.
- **The lines left out of an import** are a header that agrees with the lines: pt-PT *Não utilizadas*, ar *أسطر غير
  مستخدمة*; es *Sin usar* and the pt-BR canvas *Não usado* agree with nothing. Tapping one makes *the line* an item:
  pt-BR *transformá-la em item*, pt-PT *a transformar num item*.
- **What the signing records itself** is said of the thing, never as if the date or name signed: tr *imza atılırken*, id
  *saat ditandatangani*, hi *हस्ताक्षर के समय*, it *viene registrata*.
- **See it as your client does** is tr *Müşterinizin gözünden bakın* (*görün* also reads "appear") and fr *Voir comme
  votre client le voit* (*comme votre client* alone is "like your client").
- **fr** keeps the no-break space of LANG-38 on these screens too (`formSend.who.*`, the import's quoted source, the
  scan notice, the empty state).

`scripts/check-strings.py` checks the ar scan, the it paper, the fr spaces of these keys and the expired count
(LANG-53). No native person has reviewed these texts; every one stays `needs_review`.

**LANG-54: the forms P5 client pages (translator, 2026-12-09).** The keys `cl10.part(s)`, `cl10.offline`, `cl11.missing*`,
`cl11.sign.*`, `cl11.selfie.ready`, `cl11.redo` and `cl11.camera.*`, after the copywriter's pass (W1-W10).

- **Allow the camera** gives access, not the camera: pt-PT *permita o acesso à câmara*, es *permite el acceso a la cámara*,
  it *consenti l’accesso alla fotocamera*, fr *autorisez l’accès à la caméra*, de *erlauben Sie dieser Website den Zugriff auf
  die Kamera*, id *izinkan akses kamera*, ar *السماح بالوصول إلى الكاميرا*; pt-BR *libere a câmera* and tr *kamera izni verin*
  are already the everyday words. The settings paths (*Website Settings › Camera › Allow*) keep the browser's own labels.
- **Still needed: {list}** is a label that holds one item or several, so it never agrees in number: de *Noch offen:*, it *Da
  completare:*, ar *ما زال مطلوبًا:*; pt and es *Falta:* and fr *Il manque :* are impersonal and stay.
- **Ready / Taken** agree with their row's noun: the signature (pt *Pronta*, es *Lista*, it *Pronta*, fr *Prête*) and the
  selfie, whose gender is LANG-51's (fr *Pris*, it *Scattato*, es *Hecho*, pt *Tirada*). **Redo** is the language's button verb
  for doing it again: de *Wiederholen* (not *Neu machen*).
- **Sideways** is said: pt-BR *de lado*, pt-PT *na horizontal*, es *en horizontal*, it and fr *in orizzontale*, *à
  l’horizontale*; de *quer*.
- **No internet** on a form uses the word of `err.network`: pt-PT *Sem ligação*, it *Nessuna connessione*, fr *Pas de
  connexion*, de *Keine Verbindung* (never *Niente internet* or *Pas d’internet*, which are spoken).
- **Nothing more to do** in ar is *لا يلزم أي إجراء آخر* (not *لا شيء آخر مطلوب*, a calque).
- fr and it write the typographic apostrophe (’) and fr the no-break space before *:* (LANG-38) in every key of this batch.
- hi is unchanged: its file sits about 20 bytes under the 15 KB gzip budget, and its short forms (`cl10.answered.text`,
  `cl11.phone.text`, `cl10.offline`) drop only what the screen already says.

### 4.23 Forms P3 to P7: client mode, versions, link states, home visit (LANG-55, copywriter, decided 2026-12-10)

The copy pass over `forms-p3.json`, `forms-p4.json`, `forms-p6.json`, `forms-p7.json` and the web keys of P3 and P7
(`cl11.page`, `cl11.initial`, `cl11.missing.initials`, `bk8.signLater`, the `home` part). English master first.

- **Client mode speaks to the client.** The screens the client holds on her iPhone (`clientMode.*` except the chooser,
  Hand back, Face ID, the locked screen and the toast, which are hers) take the client address: de *Sie*, id *Anda*, tr
  *siz*; they are in `CLIENT_FACING` of scripts/check-strings.py, listed one by one so her own screens stay *du* /
  *kamu*. German errors there are impersonal (*Bitte noch einmal versuchen.*, *Speichern fehlgeschlagen.*, LANG-20).
- **Client mode says what the consent page says.** The privacy policy quotes the page (LANG-51), so the in-person screens
  copy its words in every language: *Sign with your finger*, *I cannot draw: sign with my typed name*, *Draw my signature
  instead*, *I have read and agree*, *Still needed: …* and its items (*the checkbox*, *the signature*, *your initials on
  every page*), the signature and selfie rows, *Take the selfie*, *So {name} knows it was you who signed.* Each key's
  comment names its web key; a change to one is a change to both.
- **Initials** are the web's word in each language: es and es-MX *iniciales* (*Poner iniciales*, *Página 2 con
  iniciales*), hi *इनिशियल*; en is American *initialed* (en-GB *initialled* by override). ar buttons are the verbal noun
  (*توقيع هذه الصفحة بالأحرف الأولى*), never the command *وقّع*.
- **es says *el selfie*** (LANG-51) in client mode too, never *selfi*.
- **The link states** use the words of the usage counts (LANG-53): pt-BR *Aguardando*, *Expirado* / *Expirou {date}*
  (the canvas said *Esperando* and *Vencido*; *vencido* is a bill), es and es-MX *Pendiente*, de *Ausstehend*, hi
  *समाप्त*, ar *قيد الانتظار* and *منتهي الصلاحية*.
- **The client record** keeps the glossary word in the Face ID reason and the toast: pt-PT and es-MX *ficha*, fr
  *dossier*, tr *müşteri dosyası*, id *berkas klien*.
- **Where to make one** names the real place, *More › Forms and consents* (`main.tab.more`, `more.row.forms`): Forms is
  not a tab.
- **A new version** says only who signed before (*2 clients signed an earlier version.*): the title already says a new
  version is being saved.
- **The home-visit address** opens a menu of map apps, so the button is *Show on map* (fr *Voir sur la carte*, de *Auf der
  Karte zeigen*), never Apple's app name (*Plans*, *Karten*).
- **The reminder a client reads** in pt-BR names *o termo de consentimento*: the glossary word inside the trade's phrase.

### 4.24 Forms P3 to P7, native pass (LANG-56, translator, decided 2026-12-10)

The native pass over the keys LANG-55 wrote (`forms-p3.json`, `forms-p4.json`, `forms-p6.json`, `forms-p7.json`) and
the web keys of P3 and P7. English master first; these are the localizations' calls. The client-mode keys that quote the
consent page (`cl11.*`) were left word for word: a change to one is a change to both.

- **The client takes masculine plural verbs in hi** (LANG-01) on these screens too: *क्लाइंट … देते हैं, हस्ताक्षर करते
  हैं, भरते हैं, पढ़ेंगे, करेंगे*, never *देता है / करेगा*. A sign in hi is *हस्ताक्षर* (*हस्ताक्षरित* for the chip and the
  history line); *साइन* is spoken and stays only on the web, where the hi file has no bytes to spare.
- **Ask them to sign again** says signing, not "ask for the version": pt *Pedir que assinem a nova versão*, es *Pedirles
  que firmen…*, it *Chiedi loro di firmare…*, fr *Leur demander de signer…*, de *Neue Version unterschreiben lassen*.
- **A card is never *scheda* or *fiche*** (LANG-02: *scheda* is the client record, *fiche* the visit's). it *card*, fr
  *carte*.
- **pt-BR saves with *salvar*** (glossary "save") also when the client reads it: *Sua assinatura foi salva*, *Não foi
  salvo*. *Guardado* stays where the English says *kept* (*Guardado na ficha de %@*, the Kept chip, the locked screen).
- **pt-PT says *fotografia*** (163 uses against 11): *PDF ou fotografia*, *Fotografar o papel*, *Fotografia 2*. *Selfie* stays.
- **tr never puts a case suffix on a number placeholder** (*Sürüm 2'yi*, *3'ü*): *Sürüm %lld olarak kaydet*. A label
  quoted in a sentence takes its noun (*“Bu sayfayı paraf et” düğmesine dokunur*), not a suffix after the quote. Her
  buttons that make the client do something are causative, as *Form doldurt*: *Burada doldurt*. tr speaks to her
  with *siz* in running text (*gönderin*).
- **es and it say who taps** when the verb could be read as a command to her: *El cliente toca “Poner mis iniciales”*,
  *Il cliente tocca “Sigla questa pagina”* (bare *Toca / Tocca* is also "tap!").
- **ar**: *الـ iPhone* with a space, as the rest of the app (§4.21); a form a client answers is *نموذج* and its answers
  *إجابات* (LANG-34), also in Alerts and in the send queue; a screen path is quoted (*في «المزيد › النماذج
  والموافقات»*); a client's name never follows a verb, so *ما أنجزه %@* became *ما أُنجز حتى الآن مع %@* and the web's
  *إذا احتاج {name}… أو توقّع* (a masculine verb before the name and a gendered "you sign") became *إن كان توقيعك
  مطلوبًا لدى {name}، فسيصلك رابط أو يتم التوقيع يوم الموعد*.
- **Show on map** (LANG-55) in every language: pt *Ver no mapa*, es *Ver en el mapa*, tr *Haritada göster*, id *Lihat di
  peta*, hi *मैप पर देखें*.
- **The app's progress lines are nouns, not an "I"**: it *Preparazione della foto…* (not *Preparo*), as *Preparazione
  delle pagine…*.
- **The two short texts of LANG-55** (`formImport.error.notOnThisIPhone`, `clientMode.locked.message`) are one
  sentence each in every language, as the English: still syncing, then what helps; idle, then what is kept. Both are
  her screens (de *du*, id *kamu*).
- **Smaller calls.** pt-PT *Já está, %@*; id *Semua selesai, %@* and *Silakan kembalikan iPhone ke %@* (the client is
  *Anda*, so not the spoken *Beres*); fr and de say who opens the app (*L’app se rouvre avec le Face ID de %@*, *%@
  öffnet die App wieder mit Face ID*); it the Kept chip is *Conservato* (*Archiviato* is the archive); web home
  address notes fr *Comment s'y rendre*, tr *Adres tarifi*.
- fr and it write the typographic apostrophe and fr the no-break space before *: ? !* in every app key of these
  families; the booking pages keep the straight apostrophe (LANG-16).

`LANG-56` rules in scripts/check-strings.py (`LANG56_KEYS`) check the fr and it apostrophes and spaces, the tr
number suffix, ar *الـ iPhone*, the hi client verbs, pt-PT *fotografia* and *scheda / fiche* in these families. No
native person has reviewed these texts; every one stays `needs_review`.

### 4.25 Forms P8 and P9: care moments, several links, the client's copy (LANG-57, copywriter, decided 2026-12-10)

The copy pass over `forms-p8.json`, `forms-p9.json` and the web part `forms` (`flink.*`). English master first.

- **Follow-up photos** (the photos a client sends by link days after a visit) never take a clinical word: de *Fotos nach
  dem Termin* (*Verlaufsfotos* breaks the glossary's ban on *Verlauf*; *Nachher-Fotos* is the camera's After kind,
  LANG-29); pt-PT *fotografias de seguimento* (glossary follow-up *Seguimento*, LANG-56 *fotografia*). pt-BR *fotos de
  acompanhamento*, es *fotos de seguimiento*, it *foto del risultato* (LANG-58 replaced *foto di controllo*),
  fr *photos de suivi*, tr *takip fotoğrafları*, id *foto lanjutan*, hi *फ़ॉलो-अप फ़ोटो*, ar *صور المتابعة* stay.
- **The To send list inside a sentence** is its title, capitalized where the language has capitals (pt *em Para
  enviar*, fr *dans À envoyer*, id *di Perlu dikirim*); hi and ar, which have none, quote it: *“भेजने के लिए” में*,
  *في «للإرسال»*.
- **A client message never puts a possessive straight before `{service}`**, which may be feminine or plural: pt-BR
  *depois do atendimento de {service}*, pt-PT *da sessão de {service}*, es *tu cita de {service}*, it *l’appuntamento per
  {service}*, fr *votre rendez-vous pour {service}*, de *Ihrem Termin für {service}*, ar *موعد {service}* (as
  `sendQueue.message.noShow` and `.cancelled`).
- **Her buttons that hand the iPhone to the client** are causative where the language has one (LANG-56): tr *Burada
  imzalat*, *Burada güncellet*; hi *यहीं हस्ताक्षर करवाएँ*, *यहीं अपडेट करवाएँ* (the app's *हस्ताक्षर*, never *साइन*).
- **The health form is filled in** in tr (LANG-53): *Henüz doldurulmadı*, *%@ tarihinde dolduruldu*.
- **Initials on the signed copy** are LANG-55's: en *Initialed pages* (en-GB *Initialled* by override), es and es-MX
  *Páginas con iniciales*, hi *इनिशियल वाले पेज*.
- **The in-person footer repeats the signed copy's promise word for word** (`consentCopy.footer`): es *no conserva …
  y no puede verlo*, fr *ne peut pas le consulter*, de *nicht einsehen*, id *tidak dapat melihatnya*, ar *بهذا المستند
  ولا يمكنه الاطلاع عليه*.
- **ar never genders the client by a verb on the copy or in a message**: *تمت الموافقة / لم تتم الموافقة على استخدام
  الصور*, *ما يصلني منك*; a consent is feminine (*مقترحة*).
- **A service that is off** reads as on the Services list (`services.badge.inactive`): *Switched off*, de
  *Ausgeschaltet*.
- **The client's copy on the web is saved, not downloaded**, and the hint names no browser's button (D230: Safari on
  iPhone has no *Save as PDF*): *Save my copy (PDF)*, *On the next screen, choose to save it as a PDF.*
- fr and it write the typographic apostrophe and fr the no-break space before *: ? !* in every app key of these two
  files (LANG-38, LANG-56).

No native person has reviewed these texts; every one stays `needs_review`.

### 4.26 Forms P8 and P9, native pass (LANG-58, translator, decided 2026-12-10)

The native pass over the keys LANG-57 wrote (`forms-p8.json`, `forms-p9.json`, the web part `forms`). English master
unchanged; these are the localizations' calls.

- **it follow-up photos are *foto del risultato*** (*Chiedi foto del risultato*, the To send kind and line, the toast),
  never *foto di controllo*: in the Italian app *controllo* is already the check visit after a reaction or an incident
  (*Controllo dopo una reazione*, *Prenota una visita di controllo*) and the web check-in (*un controllo veloce*), so the
  photos read as part of a clinical check. *Foto del risultato* is how an Italian salon asks for them on WhatsApp, and
  it does not touch the camera's After kind (*foto del dopo*). A planned send is *Programmato / programmate* (*Pianificato*
  is project language).
- **The hand-over buttons are confirmed**: tr *Burada imzalat*, *Burada güncellet* and hi *यहीं हस्ताक्षर करवाएँ*, *यहीं
  अपडेट करवाएँ*, as *Burada doldurt / यहीं भरवाएँ* (LANG-56). Languages without a causative button keep the infinitive or
  her imperative as `clientMode.fillHere` does (it *Firma qui*, de *Hier unterschreiben*).
- **tr fills a form** in the several-links message too: *“%@”, doldurmanız için* (LANG-53), as `formLink.message.health`.
- **ar never puts a gendered verb before a name on the web copy pages**: *وُقّع من قِبل {name}* (whoever signed; *باسم* would read "on behalf of", wrong when a guardian signs), *وصل إلى {name}*
  (her; the verb agrees with what arrived), and the hint is *يمكن الحفظ بصيغة PDF*, not *اختر* (COPY-01).
- **es writes the time in parentheses** on the copy pages (*el {date} ({time})*, LANG-36), never *a las {time}*.
- **hi saves with *सहेजें*** on the web copy page too (LANG-09; *सेव करें* also cost bytes the hi chunk does not have).
- **it and fr form-link pages write *’*** (*l’ha ricevuto*), as the `cl10` and `cl11` keys on the same pages; the
  booking pages proper keep the straight apostrophe (LANG-16).
- **Smaller calls.** pt-BR *Como você está depois do atendimento de {service}?* (*Como está* alone reads "how is it");
  pt-PT *só eu consigo ver o que me enviar* (without *me* it reads "what to send"); es *Sin responder todavía*, as its
  sibling *Sin firmar todavía*; it *I tuoi altri moduli e consensi*; de *Zeit, eine Aktualisierung anzufragen* (the row
  asks her to ask, as its *Per Link anfragen* button) and on the web *Speichern Sie sie im nächsten Fenster als PDF*; id
  *Masing-masing terbuka di browser* (each one, as the English).
- **Kept on purpose**: tr *%@ kişisinin iPhone’unda* and ar *على جهاز iPhone لدى %@* in `consentCopy.footer.inPerson`
  stay word for word with the sealed-copy footer of F6 (`f6-consents.json`); a later pass changes both together
  (tr *adlı kişinin*, the form of the rest of the app).

`LANG-58` rules in scripts/check-strings.py (`LANG58_KEYS`) carry the LANG-56 checks over to these families, fail on it
*controllo* in the follow-up photo keys, on de *Verlauf / Nachher* there, on a tr hand-over button that is not causative
and on a tr form line without *doldur*. The web style check now also reads the lazy parts (`web/src/i18n/parts/*`),
which is how the es times and the ar hint were caught. No native person has reviewed these texts; every one stays
`needs_review`.

### 4.27 Services: going online and Set prices (LANG-59, copywriter, decided 2026-12-10)

**LANG-59: the copy pass over the services build (D256 to D262).** Batches `w10-services-booking.json` and
`services-onboarding.json`, with the rows of `w10-services-editor.json` and `s5-services.json` that must read the same.

- **pt-BR *colocar*, not *definir*, for prices** (the canvas flag): *Colocar valores* (the Home button, the Services
  invitation and the sheet's title), *Coloque os valores…*; it is how she says it ("já colocou os valores?") and the
  editor already says *quando você colocar o valor*. *Definir* stays for a duration and a day. pt-PT keeps *Definir preços*.
- ***opcional*** stays in the private price's label: the app's form word (28 rows), shorter than *se quiser*.
- **The client stays plural** (*Os clientes veem*, LANG-01); never *A cliente vê*. *Como aparece na sua página* stays
  as the picker's label; *Na sua página: %@* is the add-on's line.
- **A quoted control quotes the control**: the Set prices footnote names the picker option of
  `services.priceCard.mode.onRequest` (en *On request*, pt *Sob consulta*, es *Bajo consulta*, de *Auf Anfrage*).
- **The list of what is missing (`goOnline.missing.*`) fits both frames** (`home.pageOffline.missing`,
  `bookingSettings.live.needs`): nothing before the slot needs a contraction or a case. pt *Ainda falta na sua página:
  %@.*, it *Alla tua pagina manca ancora: %@.*, hi *…अभी यह बाकी है: %@।*; de nouns in the nominative (*dein Name*,
  *dein Link*); id *tautanmu*; hi hours *आपके काम के घंटे*; ar *منطقة الخدمة* (no second-person imperfect).
- **A count of missing items is steps where *element* sounds technical**: es *paso(s)*, it *passaggio/passaggi*, fr
  *étape(s)*; ar avoids number agreement with *العناصر الناقصة: %lld*.
- **A live page that takes no bookings**: the link card keeps a reason true of both causes (*Online, but clients can't
  book yet: no service is switched on with a price*), because Quick access shows nothing else; on Booking page the line
  under it gives the one way out (*Clients can't book until you switch on a service*) without saying "Online" again.
- **A switched-off service is *Desativado / ativar*** in pt-BR (never *desligado*), and ar *غير مفعّلة* (§4.7) in the
  row, the badge and the readiness lines. hi duration is *अवधि* (LANG-50) and the price *कीमत* without nukta; the amber
  chip is *कीमत बाकी*. de imperatives keep the -e (*Lege … fest*, *passe … an*); de saved is *gespeichert*.

No native person has reviewed these texts; every one stays `needs_review`.

### 4.28 Services build, native pass (LANG-60, translator, decided 2026-12-10)

**LANG-60: the native pass over the services build** (`w10-services-booking.json`, `w10-services-editor.json`,
`services-onboarding.json`, and the `s5-services.json` rows that say the same thing). It settles the two questions
the copy pass (§4.27) left open.

- **One on-request term per language, in four places**: the picker option (`services.priceCard.mode.onRequest`), her
  list's price line (`services.price.onRequest`), the Set prices footnote that quotes it, and the line that says what
  clients see (`services.priceCard.onRequest`), which says what the booking page's `price.onRequest` (web) says.
  es-MX and es: *Bajo consulta* / *Precio bajo consulta*; it stands alone as a menu option and in a price column, and
  runs parallel to pt *Sob consulta* (*Precio a consultar* was the page's word only). tr: *Talep üzerine* / *Fiyat talep
  üzerine* (*Sorunuz üzerine* spoke to the wrong person; the page's *Fiyat sorulur* was a third form). pt-BR: the page
  says *Valor sob consulta*, the app's word for her price.
- **ar switching a service off is *إلغاء التفعيل***: one root with *تفعيل* and the state *غير مفعّلة* (§4.7); *إيقاف*
  pairs with *متوقفة*, which §4.27 retired. The swipe action, the delete dialog's *إلغاء التفعيل بدلًا من الحذف*, the
  form's hint (*عند إلغاء التفعيل…*) and the delete message (*يمكن إلغاء تفعيلها*) follow; *لإيقاف تقديمها* (to stop
  offering it) stays, because it is not the switch. Services and add-ons only (they share the key): fields, links, plans
  and the page keep their own verbs until a pass decides them.
- **es frame without agreement**: *Tu página aún necesita %@.* The verb agrees with the page, so one item, a plural item
  (*los precios de tus servicios*) and a list all fit; *A tu página aún le falta* broke on the plural.
- **The count names what it counts**: id *Atur harga %lld layanan lainnya*, hi *बाकी %lld सेवा की कीमत / सेवाओं की
  कीमतें*.
- **tr *aç* is the switch** (*Aç* switches a service on), so the footnote says *Hizmete dokunup* (tap the service), never
  *Hizmeti açın*. The Home line names the button's verb: *Sonra çevrimiçi olmanız yeterli* (button *Çevrimiçi ol*).
- es-MX clients *reservan* (glossary "booking"), never *agendan*; de hours are *deine Arbeitszeiten*, the screen's word;
  it *finché non c’è un servizio attivo con un prezzo*.
- fr and it write the typographic apostrophe, and fr the no-break space before *: ? ! ;* and inside « », in every key of
  the three batches (LANG-21, LANG-38).

`LANG60_KEYS` rules in scripts/check-strings.py check the fr and it typography, es-MX *agendar* and ar *إيقاف* on the
service switch; two `SAME_VERB` pairs hold the on-request option inside the other three keys and the *No price* chip
inside Set prices' intro, in every localization. No native person has reviewed these texts; every one stays
`needs_review`.

### 4.29 Forms fix batch (LANG-61, copywriter and translator, decided 2026-12-11)

The copy and native pass over `w10-forms-fix.json` and the web key `cl4.whatChanged` (D253, D263 to D265). English
master first.

- **True in every case**: the health form's line in client mode shows whether or not the client answered before, so it
  says *Free · opens with the last answers, if any* (ar *مجانية*, agreeing with *استمارة*, as `formSend.choice.free`).
- **One sentence under the Send list**: *The message opens in the client's chat, ready to send or change.* (COPY-1);
  the other languages say *the chat* and never name a gendered client.
- **"Before you start" inside a sentence** is quoted in every language but en, as `clientForm.note.footer`: pt
  *“Antes de começar”*, es and it *«…»*, fr *« … »* with no-break spaces, de *bei „Vor dem Start“*, tr *“Başlamadan önce”
  ekranında* (a quoted label takes its noun, LANG-56), hi *“शुरू करने से पहले” में*.
- **The scan is the app's word**: pt-BR *papel escaneado*, pt-PT *Fotografia … digitalização* (LANG-56), fr
  *numérisation*, ar *مسح ضوئي*.
- **The Send list headers** follow `formSend.all`: hi *दूसरे / दूसरी*, id *… lain*.
- **The web line speaks to the client** as its page does: de *Antworten Sie … wie es Ihnen heute geht*, id *keadaan
  Anda*, ar *يُرجى الإجابة بحسب حالتك اليوم، ليظهر لدى {name} ما تغيّر* (no imperative, no verb agreeing with the name,
  COPY-01, LANG-58); it and fr keep the straight apostrophe of the other `cl4` keys on the page.

**The translator's native pass (LANG-61, 2026-12-11)** read the ten strings in all fourteen localizations and kept the
address forms (pro: pt-BR *você*, pt-PT without *você*, es/it *tu*, fr *vous*, de *du*, tr *siz*, id *kamu*, hi *आप*,
ar neutral; the web line: the client's polite form) and the ungendered client. It changed:

- **The message is edited with the app's own verb** (Quick replies, `quickReplies` hints): pt-BR and pt-PT *pronta
  para / a enviar ou editar*, es-MX and es *listo para enviar o editar*, de *fertig zum Senden oder Bearbeiten*, tr
  *gönderebilir ya da düzenleyebilirsiniz*; it *modificare*, fr *modifié*, id *diubah*, hi *बदलने*, ar *التعديل* already
  were.
- id *Dianggap sudah ditandatangani* (counts as; *dihitung* is arithmetic) and *Bukan salah satu persetujuanmu* (a bare
  *milikmu* reads translated).
- es-MX *se convierte en formulario o consentimiento*, as es: *se vuelve* wants an article before a bare noun.

`LANG61_KEYS` rules in scripts/check-strings.py check the fr and it typography of the nine app keys, the edit verb of
the Send note and the id *Dianggap*. No native person has reviewed these texts; every one stays `needs_review`.

### 4.30 The track drafts: More, client visit, agenda (LANG-62, translator, decided 2026-12-11)

The ten authored localizations of the six per-track drafts (`docs/plans/strings-drafts/*.json`: 296 keys, plus 21
existing keys whose English changes, as rows marked CHANGE at the end of the file that lists them). English and pt-BR
are the copywriter's; these are the localizations' calls. `scripts/check-string-drafts.py` checks the shape.

- **"record" in the track texts is the client record** (the copywriter's pt-BR says *ficha*): pt-PT/es *ficha*, it *scheda*,
  fr *dossier*, de *Akte*, tr *dosya*, id *berkas*, hi *रिकॉर्ड*, ar *السجل*; the visit's own record keeps its glossary
  term where the English says "visit". Plural "Used in %lld records" is *Dipakai di %lld berkas* and *مستخدم في عدد من السجلات: %lld*.
- **"Suggestions", not options**, for what a record item offers (en changed it): it *suggerimenti*, fr *suggestions*, de
  *Vorschläge*, tr *öneriler*, id *saran*, hi *सुझाव*, ar *اقتراحات*; the row *Restore your profession's suggestions* follows.
- **Arabic plurals avoid the six forms where a number-first line works** (*الحد: %lld*, *الأجهزة: %lld*); only "sent
  yesterday / %lld days ago" carries all six categories, as its English changes shape at 1. id has `other` only.
- **A time in a sentence is "a las %@" in es and es-MX**, but the day before a message is **"antes de tu cita (%@)"**
  (the day word can be "mañana", so no article); it/fr/de/id/hi keep the bare word (*Prima di %@*, *Avant %@*).
- **Client-facing quoted lines** ("Clients see: ...") quote the web text of the same language word for word, so de keeps *Sie*
  inside the quotation and the app line around it keeps *du* (`bookingSettings.pause.live`, `.liveNoDate`).
- **The message she sends** (`clientSend.message`) follows the client address rules: pt-PT *o seu formulário*, es-MX *tú*, it
  *tu*, fr/de/tr/id/hi *vous/Sie/siz/Anda/आप*, ar impersonal (*يُرجى تعبئة*).
- **pt-PT never writes "você" for her**: "only you see it" is *Visível só para si*; "free changes" is *gratuitas*.
- **Names of iPhone things** use iOS's word: *Contactos / Contatti / Rehber / Kontak / संपर्क / جهات الاتصال*, *Mensajes /
  Messaggi / Nachrichten / Pesan / संदेश / الرسائل*, lock screen *Ecrã Bloqueado / Schermata di blocco / Sperrbildschirm /
  Kilit Ekranı / Layar Kunci / लॉक स्क्रीन / شاشة القفل*; the app *iPhone Calendar* is *Calendário do iPhone*, *iPhone-Kalender*,
  *iPhone Takvimi*, *iPhone कैलेंडर*, *تقويم iPhone*; it uses *account Apple*, as iOS 18 does.
- **Changed existing keys**: "Pick one / Pick several" (en stays) keep their it/fr/de/tr/id/hi/ar words; the pt-BR change is
  pt-BR and pt-PT only. `clients.filter.dueToReturn` keeps its English and now says "to come back" in every language
  (pt-BR *Para voltar*, es *Para volver*, fr *À revoir*, de *Rückkehr fällig*, tr *Dönüş zamanı*, id *Waktunya kembali*,
  hi *वापसी का समय*, ar *موعد العودة*), apart from the follow-up word; it keeps *Da richiamare*.
- **Gendered profession names (D180)** do not occur in these six drafts; the existing §4.18 forms apply where a build track adds one.
- **Derived**: es-419 comes from es-MX; en-GB needs no override here (*Neighborhoods or city*, *buzzer*, *Hold overnight* spell
  the same); the track build runs `scripts/derive-locales.py`.

`scripts/check-string-drafts.py` (new) fails on a missing localization, a missing plural category, a placeholder that differs
from the English, pt-PT *você*, es *clienta* and Arabic *العميلة / هل تريد*. No native person has read these texts; every one stays
`needs_review`.

### 4.31 W2 shared foundation: one retry word, the generic switched-off line (LANG-63, copywriter and translator, decided 2026-12-11)

- **One retry word in the whole app**: every "Try again" key (the failure notice's `common.tryAgain`, the toast, every
  screen's own retry) says the same in each language. pt-BR *Tentar de novo* (13 of 18 keys, the canvas, the booking
  page's `common.retry`; the plain spoken form), pt-PT *Tentar novamente* (12 of 18 and the page), es-MX and es
  *Intentar de nuevo* (the page's word in both; *Reintentar* and *Intentarlo de nuevo* retired). A new retry key copies it.
- **The generic switched-off line** (`itemState.off`, under a service, an add-on, a field or a link) cannot agree with
  one noun: fr takes the masculine generic *Désactivé* (§4.3; *prestation* is feminine, *supplément*, *champ*, *lien*
  are not); ar takes the impersonal *تم إلغاء التفعيل* on the root of the action *إلغاء التفعيل* (§4.1), since both
  *غير مفعّل* and *غير مفعّلة* agree with a noun. The add-on row (`addOns.row.off`) sits under the service rows and says
  the same; a line about services only (`services.badge.inactive`) keeps *Désactivée* / *غير مفعّلة* (§4.27).
- **"Only you see it" on the appointment note** is its own sentence (`appointment.note.onlyYou`, track D), after the
  shared "Shows in" line, on New appointment and the appointment, which show the message the client gets. The visit
  note's drafts in `more-b.json` (`visitForm.note.live`, and `visitForm.notes.live`, a copy of `note.appearsIn.visit`)
  are for that track's pass.

### 4.32 Devices and the key: multi-device step 6, native pass (LANG-64, translator, decided 2026-12-12)

The eleven authored localizations of `docs/plans/md-step6-strings-draft.json` (126 rows, K2-K23 and the server
answers; English master by the copywriter, why per group in `docs/plans/md-step6-copy-notes.md`). Numbered after §4.27
to §4.31, which live on the W3-W6 branches. es-419 and en-GB are derived when the rows reach the catalog; the es-MX
words below were chosen to read across Latin America (*llave*, *quitar*, *Encontrar*).

Updated in place by the W7 copy pass (2026-12-12, copywriter commits a3444326f and 6eb6adc0d, then this native pass):
the recovery key became the spare key in every language but pt-BR, K20 and K7 share "Ask again", and the Passwords
lines search for “bellohub” instead of naming a host.

- **Records are the client record**, as in `locked.*`: pt *fichas*, es *fichas*, it *schede*, fr *dossiers*, de *Akten*,
  tr *müşteri dosyaları* (bare *dosyalar* only after the word was said), id *berkas klien*, hi *रिकॉर्ड*, ar *السجلات*. The
  one exception is K3's count (`deviceAccess.allHere.message`, "91 clients, 340 records"): more records than clients
  means one per visit, so it takes the treatment-record term (pt-BR *registros*, pt-PT *registos*, it *schede
  trattamento*, fr *fiches de soin*, de *Einträge*, tr *uygulama kaydı*, id *catatan perawatan*, hi *ट्रीटमेंट रिकॉर्ड*, ar
  *سجلات الجلسات*). If W6 counts client records there instead, the client-record word goes back in.
- **The key**: pt *chave*, **es-MX *llave*** (every vault-key string already says it), es *clave*, it *chiave*, fr *clé*,
  de *Schlüssel*, tr *anahtar*, id *kunci*, hi *कुंजी*, ar *مفتاح*. **The spare key** (glossary row "spare key", called
  "recovery key" until the W7 copy pass of 2026-12-12; the 12-word "backup key" row stays only as retired, for the legal
  texts that still name it, D203) is that same key saved as a password. It never takes Apple's name for a Recovery Key:
  the Passwords app itself labels such entries (iOS 27.0 SafariCore "Recovery Key": pt-BR *Chave Reserva*, pt-PT *Chave
  de recuperação*, es and es-419 *Clave de recuperación*, *Chiave di recupero*, *Clé de secours*,
  *Wiederherstellungsschlüssel*, *Kurtarma Anahtarı*, *Kunci Pemulihan*, *रिकवरी-की*, *مفتاح الاسترداد*), and the Apple
  Account Recovery Key is also a 28-character code. So: pt-BR *chave de recuperação* (Apple says *Chave Reserva*, so the
  canvas word is free), pt-PT *chave de reserva*, es-MX and es-419 *llave de repuesto*, es *clave de reserva*, it
  *chiave di riserva*, fr *clé de réserve* (kept aside for the day it is needed; *de rechange* reads as a replacement
  part), de *Ersatzschlüssel*, tr *yedek anahtar*, id *kunci cadangan*, hi *अतिरिक्त कुंजी*, ar *المفتاح الاحتياطي*. In
  pt-PT, es, tr, id and ar these are the retired backup key's words; that key is gone from the app, and the legal texts'
  next version must describe the spare key. The K11 offer title asks with the same words (*Quer uma chave de reserva?*,
  *¿Quieres una llave de repuesto?*, ar *الاحتفاظ بمفتاح احتياطي؟*); pt-BR asks *Quer uma chave extra?*, never *chave
  reserva*, Apple's word. `recoveryKey.credentialUser` (the user name the Passwords entry shows) keeps the old words until
  its Swift defaultValue becomes "%@ · Bello Hub spare key" (CP-01); then every localization takes its spare-key word.
- **Apple's names, as iOS 27.0 writes them** (simulator runtime: Passwords.app, FindingUI.app, AppleAccountUI): Passwords
  is *Senhas, Palavras-passe, Contraseñas, Password, Mots de passe, Passwörter, Parolalar, Kata Sandi, पासवर्ड, كلمات السر*;
  Find My is pt-BR and es *Buscar*, pt-PT and es-MX *Encontrar*, *Dov’è, Localiser, Wo ist?, Bul, Lacak*, hi *Find My*, ar
  *تحديد الموقع*. Find My always goes with the app word (*o app Buscar*, *la app Encontrar*, *l’app Localiser*, *Bul
  uygulaması*), because the bare name is also a verb. de quotes app names („Passwörter“, „Wo ist?“), hi and ar quote them
  inside a sentence (“पासवर्ड”, «كلمات السر»), as LANG-31 does for Photos. pt-PT writes *Palavras-passe* with the plain
  hyphen (iOS uses a non-breaking one). iCloud Keychain, Apple Account and Sign in with Apple keep their shipped words.
- **Finding the key in Passwords** (W7): no host in the copy (the AutoFill host is keys.bellohub.app, D349a); every
  line says search for “bellohub” in the language's marks (fr « bellohub » with no-break spaces, de „bellohub“, ar
  «bellohub»). it names the app with the app word wherever she has to go there (find, open, search, the key is still, also or
  no longer there): *Nell’app Password, cerca*, *apri l’app Password*, *è ancora nell’app Password*, *La trovi anche
  nell’app Password*, *Non è più nell’app Password?*, because bare *Password* is also the common noun (as Find My
  above); what the save did keeps the bare name, as the iOS save sheet does (*Salva in Password*, *Salvata in Password
  il %@*, *Non è stata salvata in Password*, *quella salvata in Password*). de puts two quoted names side by side, each
  in „ “ (*Suche in „Passwörter“ nach „bellohub“*); that is not nesting, and a quote inside a quote would take ‚ ‘. de
  imperatives keep the -e as most of the app does (*Tippe*, *Suche*, *Frage erneut an*, *Wähle*); *Versuch es noch
  einmal* is the fixed retry phrase. ar says whose key it is (*مفتاحك الاحتياطي*).
- **Approve** a device is pt *aprovar*, es *aprobar*, it *approvare*, fr *approuver*, de ***freigeben*** (*Mit Face ID
  freigeben*, the banking-app idiom), tr *onaylamak*, id *menyetujui*, hi *मंज़ूरी देना*, ar *الموافقة*; never the booking
  request's de *Zusagen* or fr *Accepter*. id waits with *Menunggu disetujui*, not *persetujuan*, which is the consent
  noun. The four buttons copy `locked.unlock.*` with the verb swapped (pt-BR *Aprovar com código*, id *kode sandi*).
  **Remove** a device is es *quitar*, fr *retirer*, id *keluarkan*, ar *إزالة*, so it never reads as delete (*eliminar,
  supprimer, hapus, حذف*): nothing of hers is deleted.
- **A model name in `%@`**: no article that has to agree with it. it and fr would need *l’* before iPhone or iPad, so
  they say *Il dispositivo %@*, *L’appareil %@*, *il tuo %@*, *votre %@*; de says *Das Gerät %@* (*der Mac*); tr never
  adds a case suffix to the placeholder (vowel harmony is unknown), so a noun carries it (*%@ cihazınızda*, *%@ cihazı*);
  ar puts *جهازك* before it. The list in `deviceAccess.approve.message` ("iPhone 15 Pro or iPhone 13") must be joined in
  the app with a disjunctive `ListFormatter` in the device's language, never by the server in English.
- **Relative times and durations** (`asked`, `approvedBy`, `lastOpened`, `rateLimited`) are placed so the formatter's own
  phrase reads right: pt *há 3 semanas*, de *vor 3 Wochen* and *Von deinem %2$@ %1$@ freigegeben* (so *heute* stays
  mid-sentence), tr *%2$@ cihazınız %1$@ onayladı* and *%@ sonra*, ar *آخر استخدام %@*.
- **"min" does not inflect**, so the two waiting lines stay plain strings like the English (de *Min.*, tr *dk*, id *mnt*,
  hi *मिनट*); ar avoids the plural with a number-last label (*الدقائق المتبقية: %lld*, LANG-62). The client count is
  {one, other} in pt, es, it, fr, de and one form in tr, id, hi, ar (*العملاء حتى الآن: %lld*). K3's three counts are the
  plural form until W6 makes them substitutions; tr, id and hi nouns do not change after a number, and ar uses *%lld من
  العملاء*, so those four are right for every count already.
- **Gender**: "Ready" under a progress row is invariant (*Tudo pronto, Todo listo, Tutto pronto, Tout est prêt, Fertig*),
  in case W6 shows it under another row. "If it wasn't you" avoids the participle that agrees with her: it *Se non eri tu*,
  hi *अगर यह अनुरोध आपका नहीं था*, pt-PT *Se o pedido não foi seu* (no *você*); fr "only you have it" is *Elle n’est qu’à
  vous* (never *vous seule*); ar asks with a verbal noun (*الاحتفاظ بمفتاح احتياطي؟*) and checks identity with *نتحقق من
  هويتك*, never *صاحب الحساب*.
- **Quoted buttons** say the button letter for letter in the language's marks (“ ” in pt, es, it, tr, id, hi; « » with
  no-break spaces in fr; „ “ in de; « » in ar): `deviceApproval.compare.hint` quotes `deviceApproval.notMe` and
  `deviceApproval.expired` quotes “Ask again”, the one label of both K20 buttons (`deviceAccess.expired.newNumber`
  and `.askAgain` have the same words in every language, W7: pt-BR *Pedir de novo*, pt-PT *Pedir novamente*, es *Volver a
  pedir*, it *Chiedi di nuovo*, fr *Refaire la demande*, de *Erneut anfragen*, tr *Yeniden iste*, id *Minta lagi*, hi
  *फिर से अनुरोध करें*, ar *إعادة الطلب*). fr *Refaire la demande* echoes the title *Cette demande a expiré*; *Redemander*
  left the message with a bare *Redemandez*. tr adds the case after the closing mark with no apostrophe (TDK), in
  harmony with the last vowel (*“Ben değilim”e*, *“Yeniden iste”ye*). es (Spain) writes “ ” here as iOS es-ES does (27.0
  SafariCore: 51 strings with “ ”, none with « »); this is the es rule from now on, and §4.33's « » keys change when
  they are next touched. "It's not me" is pt *Não fui eu*, es-MX *No fui yo*, es *No he sido yo*, it *Non sono
  io*, fr *Ce n’est pas moi*, de *Das bin ich nicht*, tr *Ben değilim*, id *Bukan saya* (her own voice is *saya*, as in
  the shipped first-person rows), hi *यह मैं नहीं हूँ*, ar *لست أنا*.
- **The push** (`push.device.keyRequest`) names the event only, in every language: a new device wants to open her
  records, tap to check. No model, number or name.
- **Smaller calls.** pt-BR follows the approved canvas where the English kept its meaning (*Aprove no seu outro aparelho*,
  *Salvar no Senhas*); the canvas's *Este número venceu* and *Pedir um número novo* became *Este pedido venceu* and
  *Pedir de novo* in the W7 pass, because the request can lapse before any number shows (D348), and the K20 message
  drops the calqued subject (*Não foi aprovado em 10 minutos*, not *Ele não foi…*). Where the language wants an object
  for "approve it" the K20 message gives the request's pronoun (fr *approuvez-la*, it *approvala*, es *apruébala*); pt
  and the K4 title (*Aprueba en tu otro dispositivo*) need none; pt-BR and es-MX *vencer* for the 10 minutes, pt-PT
  and fr *expirar*, es *caducar*. tr "later" before the More tab is *Sonradan* (§4.7). `common.ok` and
  `recoveryKey.saved.done` copy `common.done` in every language, so dropping `common.ok` at merge changes nothing.

`scripts/check-string-drafts.py` (on the W3 to W6 branches) passes on the draft, and the `STYLE_RULES` and button-case
checks of `scripts/check-strings.py` find nothing in it. No native person has read these texts; they stay
`needs_review`.

### 4.33 W3 to W5 strings, native pass (LANG-65, translator, decided 2026-12-12)

The new and changed keys of W3 (late), W4 and W5 (`docs/plans/w3-a`, `w3-b2`, `w4-c1`, `w4-c2`, `w4-finish`,
`w5-d`, `w5-e-new-strings.md`), read in all fourteen localizations after the copywriter's English (commits 7f276af83,
6b9bc94a1, fc69ec212). Values only; no key changed.

- **One word for tags** (glossary row *tag*): de *Markierung* in every tag key, never *Tag* (a day: "Name, Tag oder
  Telefon" read as a day in the client search) or *Etikett*; the export column and its subtitle follow (*Markierungen*;
  the import does not read this header). ar *تصنيف / التصنيفات*, never *وسم*; id *label*, never *tag*. The other
  languages already said the word of `tags.title` everywhere.
- **A count beside its row title says the title's noun**: de *%lld Schnellantwort(en)* under *Schnellantworten*
  (*fertige Antwort* read as a finished reply; *Fertig* is the app's Done), as tr *hızlı yanıt*; the languages whose
  title is an adjective phrase keep the master's "ready replies" (*respostas prontas*, *réponses prêtes*, *तैयार जवाब*).
- **Arabic counts on More rows carry all six plural forms** (`more.row.tags.count`, `more.row.quickReplies.count`,
  as `clientForm.tags.count`): an exception to §4.30's number-first line, which would put *التصنيفات: %lld* beside the
  row title *التصنيفات*. few takes the plural (*%lld تصنيفات*), many the accusative singular (*%lld تصنيفًا*), other the
  genitive singular (*%lld تصنيف*).
- **"Remind" on a waiting link is not "Remember"**: it *Sollecita* (fr *Relancer*), because *Ricorda* is already
  `rememberAlways.remember` and reads as "remember" on its own. pt *Lembrar* (the canvas word) and es *Recordar* stay:
  they sit under "Waiting for an answer", on another screen than the Remember button, and read as remind there.
- **The failure line repeats the button where the language can**: hi quotes the status inside it,
  *अपॉइंटमेंट को “पूरा हुआ” के रूप में …* (a quoted status keeps its own words, so the masculine label does not clash
  with feminine *अपॉइंटमेंट*). pt-PT says *dar a marcação como concluída*: repeating the button would give
  *marcar a marcação*; *concluída* keeps the status word.
- **"Shows in:" lines**: hi *इनमें दिखता है:* in every one (the header `fieldEditor.showsIn` and the client-record lines;
  *यहाँ दिखता है* retired), and one *में* per place: *अगली विज़िट के “पिछली बार” में*. tr names the place in the locative
  and a quoted label takes its noun (LANG-56): *bu ziyarette ve bir sonrakinde “Son sefer” bölümünde*. fr *Apparaît
  dans :* with the no-break space, and inside « » (LANG-38).
- **Quotation marks in these keys**: pt-BR, pt-PT, es-MX, it, tr, id, hi “ ”; es (Spain) « » (RAE; superseded in the W7 pass by “ ”, as iOS es-ES writes it, §4.32, when these keys are next touched); fr « » with
  no-break spaces; de „ “; ar « ». pt-PT keeps “ ” as iOS pt-PT and most of the app write it; older keys with « » in
  pt-PT, es-MX or it change when they are touched, not in bulk (as LANG-21).
- **Agreement in the sealed-mailbox line** (`privacy.where.sealedFact`): hi sums a mixed-gender list with *वे* and a
  masculine plural verb (*रहते हैं*), the standard form for things of different genders; pt, es, it and fr take the
  masculine plural (*selados, sellados, sigillati, scellés*); ar a feminine singular verb for the non-human plural
  (*تنتظر*). tr *onamlar* and id *persetujuan* are the glossary's consent words.
- **Typography**: fr writes the typographic apostrophe in `bookingSettings.fullPreview.failed` (*d’ouvrir*, LANG-16) and `reschedule.error.save` (*n’a été*), it in
  `newAppointment.blockInstead` (*Blocca l’orario*, LANG-21).
- **tr a moved visit is *taşındı*** (the Edit appointment confirmation, its title and its failure: *Randevuyu taşı*,
  *Taşındı.*, *Bu randevu taşınamadı.*), as `toast.inbox.moved` and `rescheduleRequest.accepted`; *ertelemek* is to
  postpone, and a visit can move earlier.

`LANG65_KEYS` rules in scripts/check-strings.py check the fr and it apostrophes and spaces of these keys, the tag word in
de, ar and id, the hi *इनमें दिखता है* opening and the fr spaces of every "Shows in" line, it *Sollecita*, de
*Schnellantwort* and tr *taşı* on the moved visit. The open copywriter item of this
pass is closed: the W5 closing replaced `toast.integrations.calendarOn` and `.calendarFailed` with
`toast.iPhoneCalendar.on` and `.failed` (`w5-close.json`), which name the calendar with `iPhoneCalendar.title`'s words
(*Calendário do iPhone*, *Calendario dell’iPhone*, *iPhone-Kalender*, *iPhone Takvimi’nde*, *تقويم iPhone*); de says
*Deine Termine stehen im iPhone-Kalender* (appointments stand in a calendar, as German says it). The other W5-closing
rows copy their siblings: `account.live.nameOnly[.initials]` are `account.live[.initials]` with one name, and
`quickReplies.insert.word` is the chips' "+ word" in every language. No native person has read these texts; every one stays `needs_review`.

### 4.34 Tag color names (LANG-66, copywriter and translator, decided 2026-12-13)

The four tag colors (`tag.color.rose`, `.sage`, `.peach`, `.sand`, D355) are named as they are drawn, in the plain word
someone new to apps would say: Orange, Green, Blue, Gray (en-GB *Grey*). Not *Light gray*: the `sand` dot is dark grey
in dark mode. Not *Slate* or *Blue-gray* for `peach`: it would blur with the grey dot beside it. Each word is the one
VoiceOver itself says for that color (pt-PT *Cinzento*, it *Arancione*, id *Abu-abu* in sentence case), except
**hi Gray is *ग्रे***: VoiceOver's *धूसर* is the textbook word (the loanword rule of §1), and *स्लेटी* names a slate,
bluish grey, which is what the *नीला* dot looks like. No native person has read these texts; they stay `needs_review`.

### 4.35 Final canvas copy, native pass (LANG-67, translator, decided 2026-12-14)

The five keys the copywriter changed for the final canvas check (FD-07, FD-09, FD-11, CV-DP3, CV-DO4) read natively in
every localization; three things were fixed or written down.

- **Shows in a reaction note** (`incident.live`, `incident.live.visit`) is a "Shows in" line like the others (LANG-65):
  fr *Apparaît dans :* with the no-break space, and the `SHOWS_IN_KEYS` checks cover both keys now. The visit's date
  is the abbreviated one with its year, so it says *nella visita in data %@*, as LANG-44: *del* changes before 8 and 11.
  pt *de %@*, es *del %@*, fr *du %@* and de *vom %@* stay the same before every number.
- **Her own reaction rating** (`incident.severity.mild`, `.moderate`, `.severe`) is everyday words, never a clinical
  grade: pt-BR *Leve / Moderada / Forte* (pt-PT *Ligeira* for the mild one), es *Leve / Moderada / Fuerte*, it *Lieve /
  Moderata / Forte*, fr *Légère / Modérée / Forte* (agreeing with *réaction*), de *Leicht / Mittel / Stark*, hi *हल्की /
  मध्यम / तेज़*. tr *Hafif / Orta / Şiddetli*, id *Ringan / Sedang / Berat* and ar *خفيفة / متوسطة / شديدة* stay: tr and ar say
  that trio of rain or pain, and id *Ringan / Sedang / Berat* is the one everyday scale (*Kuat* would break it); *Ağır*,
  *Parah* or *خطيرة* would be the verdict. Never *Grave*, *Sévère*, *Schwer* or *गंभीर* for
  the strongest chip; a `LANG-67` rule in scripts/check-strings.py fails on them.
- **Day off or vacation** (`availability.dayOffSheet.addTitle`, the same words as `availability.add.dayOff`) is an inline
  title: measured at 17 pt semibold, the widest is fr *Jour de congé ou vacances* (216 pt) and it *Giorno di chiusura o
  ferie* (198 pt), under the 250 pt of `NavigationTitleFitTests`; en-GB says *holiday* by override.

No native person has read these texts; they stay `needs_review`.

### 4.36 W9 strings, native pass (LANG-68, translator, decided 2026-12-14)

The new and changed keys of W9 (`w9-booking.json`, `w9-clients.json` and the copywriter's FD rows of the same day), read in all
fourteen localizations. Two questions the copy pass left open are settled here.

- **A reaction is logged with each market's own verb** (FD-44, LANG-45): en *Log a reaction* stays the master; pt-BR *Registrar
  reação* (the boards' word: Brazilian professionals *registram* anything they keep, and the visit beside it is *Registrar* too,
  without clash, because the object is always said); pt-PT keeps *Anotar uma reação*, since there *registar* is the visit's verb
  only (LANG-42). Every other localization keeps its LANG-45 verb. The split is meant; the LANG-45 check stays pt-PT only.
- **Her "From" price has the page's words** (`services.price.from` in the app, `price.from` on the web): the W9 picker hint
  quotes the app's line as "the page's own words", so both must match in every language. tr was *%@'den başlayan* in the app and
  *{price} ile başlayan* on the page; both are now **`%@ ve üzeri`** (`{price} ve üzeri`). *ile başlayan* is "starting with" (a word
  that starts with a letter), not a price; *'den başlayan* is the native phrase, but its suffix follows the spoken amount
  (*60'tan*, *30'dan*, *500'den*, *TL'den*), which a fixed string cannot do. *ve üzeri* takes no suffix and is the price-list form
  (*300 ₺ ve üzeri*); the picker's plain hint says *Fiyattan sonra “ve üzeri”*. id was *Mulai %@* in the app and *Mulai dari
  {price}* on the page: the app now says *Mulai dari %@* (LANG-48).
- **hi *बुक हो गई*** for the booked confirmation: its subject is the feminine *अपॉइंटमेंट* (glossary).
- **Quotation marks of the new keys**: es (Spain) and it “ ” (LANG-65, §4.32), fr « » with no-break spaces, de „ “, ar « ».
  fr and it write *l’app* with the typographic apostrophe; fr has the no-break space before *:* and *;*.
- **A place whose name starts with a preposition is quoted**: it *In “Da sapere”*, fr *Dans « À savoir »*; the other languages
  keep the plain name, as `bookingSettings.linked.inAvailability` does. pt-BR *Na Conta*, not *Em Conta* (*em conta* reads as
  "affordable"), as pt-PT already said.
- **pt-BR *Como se responde*** for the locked kind row: *Como responde* reads as "how he or she answers".

`LANG-68` rules in scripts/check-strings.py hold the tr and id "From" lines and the hi feminine. No native person has read these
texts; they stay `needs_review`.

### 4.37 W10 strings, native pass (LANG-69, translator, decided 2026-12-16)

The keys W10 changed (FD-47, FD-71, FD-73, FD-75, FD-77 and D365, FD-81, FD-82, the Spanish LANG-36 fix), read in all
fourteen localizations, and the Training title the copywriter measured.

- **One switch verb per language on every list item** (D363): the swipe (`itemState.switchOff` / `switchOn`), the
  lighter way in the delete question (`recordTemplate.switchOff`, the words of `services.delete.switchOff`), the
  "Switched off" section, the grey line (`itemState.off`), the toasts and the field sheet's service switches
  (`recordField.services.footer`, `.none`) share one root: pt *Desativar / Ativar* (*ativo*, *desativado*; never *ligar*, which is also Call), es
  *Desactivar*, it *Disattiva*, fr *Désactiver*, de *Ausschalten / Einschalten*, tr *Kapat / Aç*, id *Nonaktifkan /
  Aktifkan*, hi *बंद / चालू करें*, ar *إلغاء التفعيل / تفعيل* (LANG-63; *إيقاف* only for a pause, *إيقاف مؤقت*). tr keeps
  *etkinleştir* in `clientRecord.about.fieldOff.hint`: that sentence starts with *Alanı açar* ("opens the field"), and a
  second *açmak* would read as "open" again. A switched-off row in What to record reads
  `itemState.off` too (`TemplateFieldRow`, 364875873); `recordField.status.off` (pt *Desligado*) stays only for the
  iPhone Calendar status on More, a setting paired with *Ligado* (`bookingSettings.suggestion.on`).
- **What she must know goes in the title** (D365): the question, then one plain sentence. "For good" is one phrase per
  localization: en *for good*, pt-BR and pt-PT *de vez*, es *para siempre*, it *definitivamente*, fr *définitivement*,
  de *endgültig*, tr *kalıcı olarak*, id *secara permanen*, hi *हमेशा के लिए*, ar *نهائيًا*. "This cannot be undone" in
  these dialogs is pt-BR *Não é possível desfazer*, ar *لا يمكن التراجع عن ذلك*. A second sentence names its subject
  where a pronoun would point wrong: de *Das Gerät löscht…* (the model can be *der Mac*), *Die Akten bleiben … versiegelt
  und werden nicht gelöscht* (*Sie* would read as the formal you); pt-BR drops *ele / ela* where the title already names
  the thing (*Entra na ficha…*, *Nunca foi enviado.*, *Continuam seladas…*). es avoids *ahora … hasta ahora* (*hasta el
  momento*); fr says a client "with the form open" is *en train de le remplir*; tr *değerleriyle birlikte silinsin mi*
  (a passive takes no accusative object).
- **Marked as sent** (`followUpQueue.delivery.markedSent`) places the moment as the opened line beside it does: pt-BR
  *em %@*, pt-PT *a %@*, it *il %@*, fr *le %@*, de *Am %@ … markiert*, id *pada %@*, hi *%@ को*, ar *في %@*; tr says
  it in her voice, *Gönderildi olarak işaretlediniz: %@.*, not the calque *Sizin tarafınızdan…*. es keeps the
  parentheses (LANG-36).
- **Link appointment** is the bare *Associar* in pt-PT, as pt-BR, it and fr: *Ligar à marcação* reads as a phone call.
- **Training is one word in every language**: `credentials.title`, the Booking page row and thumbnail heading
  (`bookingSettings.thumbnail.training`), the page's heading and sheet (web `bk1.credentials`) and the live line
  (`credentials.live`): en *Training*, pt *Formação*, es *Formación*, it *Formazione*, fr *Formation*, de
  *Ausbildung*, tr *Eğitim*, id *Pelatihan*, hi *प्रशिक्षण*, ar *التدريब*, the heading a CV or a salon page gives courses,
  certificates and a registration in each market. "and credentials" measured 156 to 211 pt at 17 pt semibold in every
  language, over the about 150 pt an inline title has beside "+ Add"; the single words are 50 to 95 pt. id and ar had
  other words on the page and thumbnail (*Pendidikan*, *التأهيل*); it, fr and id had another second noun on the screen.
- **+ Add** (`common.add`) stays the platform's own Add in each language (*Adicionar, Agregar, Añadir, Aggiungi,
  Ajouter, Hinzufügen, Ekle, Tambah, जोड़ें, إضافة*); the plus is drawn before it, never typed.

`LANG-69` rules in scripts/check-strings.py hold the typographic apostrophe and the fr no-break spaces on the W10 keys,
the pt and ar switch words, pt-PT never *Ligar* for Link, one "for good" per localization, and the same words in
`credentials.title` and `bookingSettings.thumbnail.training`. No native person has read these texts; they stay
`needs_review`.

### 4.38 W11 health form strings, native pass (LANG-70, translator, decided 2026-12-16)

The D364 keys of Questions you ask (`formTemplates.askHelp`, `.orderNote`, `.offNote`, `.section.off`,
`.versionNote`, `.own.deleteMessage`), read in all fourteen localizations.

- **Ready-made question** (glossary): one of the health questions that come with the app, the ones with a switch and
  fixed wording; hers are *Your questions*. pt-BR *pergunta pronta*, pt-PT *predefinida*, es-MX, es-419 and es
  *predefinida* (never *predeterminada*, a default setting), it *predefinita*, fr *prédéfinie*, de *vorgegebene Frage*
  (never *Standardfrage*), tr *hazır soru* (*Hazır yanıt* stays banned for the quick replies, LANG-08), id *pertanyaan
  bawaan* (as *Bawaan aplikasi*, `fieldEditor.locked.hint`), hi *पहले से तैयार सवाल* (the word for ready-made, as in
  *पहले से तैयार टेम्पलेट*; *पहले से बने* reads as "already built"), ar *سؤال جاهز* (never *افتراضي*, a default value).
  It is never the form template's word (*Modelo, Plantilla, Modello, Modèle, Vorlage, Şablon*, LANG-27).
- **Filled-in health forms keep the health form's word** (LANG-33) in the version footnote: pt-PT *questionários*, es
  and es-MX *cuestionarios*, it *questionari*, fr *questionnaires*, de *Anamnesebögen* (a footnote is not a list line,
  LANG-25). pt-BR *formulários*, tr *formlar*, id *formulir*, hi *फ़ॉर्म* and ar *الاستمارات* already were. tr says the
  order as *sıralama* (*sıralarında* also reads as rows).
- **"Switched off" over the questions agrees with them**: pt *Desativadas*, es *Desactivadas*, it *Disattivate*, fr
  *Désactivées*, ar *غير مفعّلة*; the fields of What to record are *Desativados, Desactivados, Disattivati, Désactivés*,
  and the line under one item stays the generic `itemState.off` (LANG-63).
- **"Clients answer them in the order you set"**: pt-PT says the clients in the plural (*Os clientes respondem pela
  ordem que escolher*): in *O cliente responde pela ordem que escolher* the client is the one who chooses. hi answers a
  question with *के जवाब* (*इनके जवाब देते हैं*; *इन्हें जवाब देते हैं* answers people). tr names the object (*Müşteriler
  soruları … yanıtlar*), so *yanıtlar* cannot read as the noun "answers". ar *حسب ترتيبك* keeps "you set" with the
  unvoweled suffix instead of a second-person verb (§4.1).
- **The delete message of her own question** (`formTemplates.own.deleteMessage`) says *asked* as `formTemplates.offNote`
  does: es *ya no se les hará a los clientes* (never *dejarán de verla*: clients answer a question, and in *Al guardar,
  los clientes…* the clients read as the ones who save). Its second clause takes offNote's words, except where they
  would repeat the Save verb: pt-PT *mantêm-se* (not *guardadas* after *guardar*), it *vengono conservate* (not *salvate*
  after *salvi*), id *tetap ada* (not *tersimpan* after *simpan*).
- fr writes the no-break space before *;* in both footnotes and in the delete message (LANG-38).

`LANG-70` rules in scripts/check-strings.py hold the ready-made word in `formTemplates.orderNote`, the health form
word in `formTemplates.versionNote`, the feminine plural of `formTemplates.section.off`, the switch words on the new
keys (`SWITCH_KEYS`), and the fr spaces and the typographic apostrophe (also on `formTemplates.own.deleteMessage`). No native person has read these texts; they
stay `needs_review`.

## 5. Profession catalog

`Resources/Professions/professions-<localization>.json` (flat in the bundle, so the name carries the language): per profession the localized name (the person, with both forms where the language genders the title, D180), its ready-made service categories (`categories`: key and name), suggested tags, default record fields, default contraindications, and terminology options. Suggested services are in section 5.1. The prototype's English lists (`Onb-2…Onb-6b`) are the **seed**; write each language natively (Brazil in `16-MARKETS.md` §4; Spain: *esteticista, peluquería, manicura, cejas y pestañas, barbería, micropigmentación y tatuaje, masajista*), not as literal translations. `es-419` and `en-GB` are copies of `es-MX` and `en` with a few names replaced (S3 wrote them in full: the app loads one file per language and never merges). `scripts/check-professions.sh` requires every file to have the same professions, keys and defaults as English, so a translation can never change behavior; when a language genuinely needs different services, relax that check for it and say why. Mark generated copy `needs_review` for a human native reader (H10). Data, not code: adding a profession never changes Swift. Professions and services that are culturally different are allowed to differ by language (for example henna brows in `hi`/`ar`/`id`, hammam-style massage in `tr`, threading in `hi`); do not add a profession that has no screen support, only catalog entries.

### 5.1 Suggested services: the country chooses, the language names

- **Country.** `Resources/Services/service-markets.json` lists 6 to 12 services for each of the 13 professions in each of the 24 business countries (2,102 rows): order, minutes and what starts chosen. Each service names its ready-made category (`category`, a key of the profession's `categories` in `professions-<localization>.json`, D181). The app's language never changes a list: a professional in Brazil who reads the app in English gets Brazil's services in English.
- **Language.** `service-names-<localization>.json` holds one name per service (48 characters at most). Two more lists: `regional` (a country that says it another way) and `sharedNames` (the wording used when two of her professions offer the same name, such as a haircut).
- **Fallbacks, in this order.** A missing word: the country's own language, then English. An unknown country: the one closest to the app's language, then the United States.
- **Keys.** One key per technique. A key is never used for something else: an old one becomes an alias or is retired.
- **Check.** `scripts/check-professions.sh` runs on every test run; `--differences` prints what each country offers that others do not. The rules for the words are in section 4.12. Every file stays `needs_review`: the copywriter and the translator agents went through the names, and no native person has.

## 6. Message templates

`docs/strings/message-templates.json` has, per locale, the confirmation, reminder, running-late and birthday messages exactly as the prototype shows them, with placeholders `{name} {service} {professional} {date} {time} {deadline} {minutes} {link}`. **Extend it** to the nine missing localizations (derived ones by the script). You must add in all localizations, in the same voice and with the same placeholders: `followUp`, `winBack`, `aftercareLink`, `blockedDay`, `cancelledByPro`, `waitlistOffer`, `reminderConfirmRequest`, `noShowFollowUp`, `rescheduleAccepted`, `rescheduleDeclined`, `bookingApproved`, `bookingDeclined`. Rendering fills placeholders with locale-aware dates (`{date}` = "jueves 1 de octubre" without the year; `{deadline}` = date and time) and wraps values with `BidiIsolate` for `ar`. The professional can edit her own quick replies in her locale (`QuickReplies`); the built-ins are defaults. The tokens are the stored form only: on screen she reads and types each word in her interface language (`QuickReplyWords`, `QuickReplyVariable.label`: `{Nome}`, `{Serviço}`, …), from labels the app already has, so a label used there must stay different from the other seven in every localization (`QuickReplyWordsTests`). **No message ever contains clinical content** (`06` §8). Links use the configured base URL (`BELLO_WEB_BASE_URL`; the prototype's `bello.app/…` and `bellohub.app/…` strings are placeholders for it).

## 7. The web booking pages

- Language selection order: explicit choice in the language sheet (`Bk-1`), then `navigator.languages` matched to the languages the professional offers, then her default. Persist only the language code in `localStorage` (non-sensitive). The chooser lists only the languages she offers, each in its own name (*Português (Brasil)*, *Español*, *English*, *العربية*, *हिन्दी*…).
- `<html lang>` and **`dir="rtl"` for `ar`** set per language; CSS uses **logical properties** (`margin-inline-start`, `padding-inline`, `inset-inline-end`, `text-align: start`) and never `left`/`right`; flex and grid follow `dir`; mirrored icons through CSS (`[dir=rtl] .icon-dir { transform: scaleX(-1) }`). Names, phone numbers and times inside text use `<bdi>` or `unicode-bidi: isolate`.
- `Intl.DateTimeFormat` with the **business** `timeZone`, `Intl.NumberFormat` with the business currency, `Intl.PluralRules` for plurals (Arabic has six forms), `Intl.ListFormat`. Strings come from JSON files per locale (`web/src/i18n/<localization>.json`), the same glossary, tone and key naming scheme. A build step fails on missing keys or placeholders. Derived locales (`es-419`, `en-GB`) are produced by the same `derive-locales.py`.
- **Fonts on the web**: Fraunces and DM Sans subsets for Latin only (`unicode-range`), system font stacks for Arabic and Devanagari (`system-ui`, `"Noto Sans Arabic"`, `"Noto Sans Devanagari"` as optional local names, no downloads), keeping the initial payload budget (`10-WEB-BOOKING.md`).
- **Digits typed by the client** (phone, SMS code): accept Arabic-Indic, Extended Arabic-Indic and Devanagari digits and convert to ASCII before sending. The code field uses `inputmode="numeric"` and `autocomplete="one-time-code"`.
- The rule text ("Changes are free up to 24 hours before…") is generated from the professional's policy values **and published per locale** so the iPhone and the web can never disagree (`CancelPolicy` produces it; `RD` templates in the prototype's `Bk-1-Page` show the expected phrasing in the five prototype locales; write the others in the same pattern).
- ICS files and emails use the business locale unless the client's page language differs (then her page language). ICS `SUMMARY`/`DESCRIPTION` carry bidi isolates in `ar`.

## 8. Legal texts (`LEGAL-REVIEW`)

**D55:** consents are the professional's own business; the app only records their status. Bello Hub writes no consent, treatment-agreement, photo-consent or guardian text, so the three consent documents below are no longer produced, shipped or shown anywhere (the 2026-10 drafts stay in `legal/` as history only). The app bundles only the terms and the privacy policy, copied flat into `BelloHub/Resources/Legal/` by `scripts/sync-legal-resources.sh` and checked by `scripts/check-legal-resources.sh` (`legal/STATUS.md`); it bundles no consent text; the app's own consent strings are the `health.consent.*` and `consent.*` keys of `Config/Locale/strings/s4-health-forms.json` (a status record, never a text to sign).

Stored as versioned documents `legal/<doc>/<localization>/<version>.md`, rendered in the app and on the web, referenced by `textVersion`. **All fourteen localizations get provisional drafts**, but because the legal frameworks differ, write them in **region sets**: Brazil (`pt-BR`, LGPD), Portugal (`pt-PT`), Spain (`es`), Mexico (`es-MX`), Latin America (`es-419`, generic with country notes), United States (`en`), English-speaking markets (`en-GB`, UK GDPR), Italy, France, Germany, Turkey, Indonesia, India (`hi` and `en-GB`), Arabic markets (`ar`). Each draft is marked in file headers and `legal/STATUS.md` (`draft | reviewed`, reviewer, date); the professional-facing app does not show "draft". Start with Brazil and the European core and write them most carefully (D36).

| Document | Must say (engineering checklist) |
|---|---|
| Terms for the professional + Data Processing Agreement | roles (controller / processor), what Bello hosts, sub-processors (Google Firebase, email provider), security measures (`06`), her duties (lawful basis, consent, retention), breach notice, deletion on termination. |
| Privacy policy (app and site) | data categories by class (`06` §1), purposes, legal bases per market, retention (D30), rights and how to exercise them, international transfers, sub-processors, contact, the honest limits of E2EE (`06` §6). |
| Client notice on the booking page | who is the controller (the professional), what is collected to book, rules of cancellation, link to the privacy policy. |
| ~~Health-form consent~~ | Not produced (D55). |
| ~~Photo consent~~ | Not produced (D55). |
| ~~Guardian consent (minors)~~ | Not produced (D55). |
| Data-subject requests | wording for copy and deletion requests and the professional's confirmation. |

The professional's acceptance of the terms stores `textVersion`, localization and timestamp. Nothing a client reads on the web is signed.

## 9. Tests and tooling

- `scripts/check-strings.sh` (**create it in S1**, extend as you go): fails on a missing key in any of the fourteen localizations, empty value, plural category missing (all six for `ar`), placeholder mismatch (`%@`, `%lld`, `{name}` must appear in every localization), untranslated hard-coded string in `Screens/` (regex for `Text("` literals with spaces), keys in code absent from the catalog, a derived localization out of date, and — only in S11 and later — any `needs_review` outside the allowed list in `PROGRESS.md`. It also prints a coverage table (languages × percentage translated × percentage reviewed).
- `scripts/export-strings.sh` exports a localization (or all) as spreadsheets `build/strings-<id>.csv` (app, both catalogs) and `build/web-strings-<id>.csv` (booking pages) with columns `key, en, <localization>, comment, state` for human reviewers, and `scripts/import-strings.sh` reads corrections back into the batches (never into a catalog); `--reviewed` records approvals in `Config/Locale/reviewed/` so they survive merges (H10, `docs/review/README.md`).
- **S11 additions:** `check-strings.sh --final` also enforces the style rules a script can see (one address per audience: *du*/*tu*/*kamu*/*siz* to the professional, *Sie*/*Anda*/*siz* in client texts; pt-PT never *você*; regional vocabulary per the glossary; no gender slashes, stars or brackets; Arabic punctuation; American `en`, British `en-GB`), the same rules on `web/src/i18n`, the glossary and the message templates; `NavigationTitleFitTests` measures every navigation title in every localization; `ClientTerm.countText` (`term.*.count`) gives counted nouns their plural form; `LocalizationScreenshotUITests` is the screenshots test.
- Formatter tests per localization (§2.4), locale-resolution tests (§2.2), digit and bidi helper tests (§2.5), `PhoneNormalizer` tests per preset.
- Snapshot-style UI test per localization for ten key screens (Home, Clients, Calendar, ClientProfile, NewAppointment, BookingSettings, CancelPolicy, LanguageRegion, Privacy, RecoveryKey) at default size and AX3, asserting no truncation of primary actions (accessibility element frames and `isHittable`); for `ar` also assert that the first tab is on the right and the back chevron points right.
- Web: unit tests of every locale JSON against the key list; Playwright runs the booking flow in each language (and in RTL) and checks the rendered rule text equals the published rule text.
- Human tasks: native review of the languages (H10), legal review (H11).
