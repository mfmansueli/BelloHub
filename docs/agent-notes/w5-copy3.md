# w5-copy3: copy pass of wave 5 R2 (accessibility S, toasts T1, web info pages, statement, e-mail)

Branch `flow/w5-copy3` from `flow-completeness` (c4889617). Copywriter pass, English first (en is the master), then
every localization adapted from it. Nothing here was reviewed by a native (D41: every string stays `needs_review`).

## Commits

| Commit | Unit |
|---|---|
| 99b4498b | App: accessibility row and mail, toast words, booking link in id/hi/ar, es registros gratuitos, three ar COPY-01 fixes, glossary, LANG-15 rules |
| 3d703df5 | Web: Help page, info links, bk4.hold (14 localizations) |
| 066c0f3e | Legal: accessibility statement 2026-11, 14 files; en-GB app override Differentiate Without Colour |
| 384e3874 | E-mail: the inbox preview ends with a full stop instead of a dangling colon; test |
| (this) | docs/07 LANG-15, these notes |

Checks: `scripts/check-strings.sh --final` passed (3095 keys); `scripts/test-web.sh quick` green (after the web and the
legal edits); `scripts/test-firebase.sh unit` 1092/1092; `python3 scripts/check-legal-status.py` exit 0 (112
documents). iOS tests not run (task); the only Swift edits are one `defaultValue` string and doc comments.

## App keys (English master, old -> new)

Config/Locale/strings/w5-axs.json
- `help.accessibility`: "Accessibility feedback" -> "Report an accessibility problem" (all 12 written localizations rewritten as a verb).
- `help.accessibility.subtitle`: "Tell us what got in your way. We answer within 5 working days." -> "... We reply within 5 business days." (en-GB override: working days; tr and id reworded).
- `help.accessibilityMail.prompt`: "What got in your way? Tell us the screen and what you were trying to do:" -> "What got in your way? Tell us which screen you were on and what you were trying to do:" (all).
- `help.accessibilityMail.details`: "For support (you can change or delete any line):" -> "Details that help us (you can edit or delete any line):" (all).
- `help.accessibilityMail.settings`: "Settings in use: %@" -> "Accessibility settings on: %@" (all; de *Aktive Bedienungshilfen*, ar *إعدادات تسهيلات الاستخدام*, the names iOS gives the section). Swift `defaultValue` updated to match.
- `help.accessibilityMail.noSettings`: "Settings in use: none the app can see" -> "Accessibility settings on: none the app can detect" (all).
- `help.accessibilityMail.setting.invertColors`: "Invert Colors" -> "Smart Invert or Classic Invert" (all): iOS has had two switches since iOS 13 and no setting called Invert Colors; the app sees only that one is on.
- `help.accessibilityMail.setting.darkMode`: unchanged en; it "Modalità Scuro" -> "Modalità Scura", tr "Karanlık Mod" -> "Koyu Mod".
- `help.accessibilityMail.setting.largerText`: unchanged en; fr "Police plus grande (%@)" -> "Texte plus grand (%@)".
- `help.accessibilityMail.setting.switchControl`: unchanged en; pt-PT "Controlo por seleção" -> "Controlo por manípulo".
- `help.accessibilityMail.setting.differentiateWithoutColor`: unchanged en; en-GB override "Differentiate Without Colour".
- Reviewed, kept: `help.mail.accessibilitySubject`, `help.accessibilityMail.app`, `.device`, `.language`, the other setting names; `help.feedback.subtitle` (AX-S's neutral ar "يمكن إخبارنا بما قد يساعد" is right).

Config/Locale/strings/w5-toast1.json
- `toast.action.undo`, `.tryAgain`, `.open`, `.settings`, `toastAnnouncement.withAction`: words kept (they match the app's other Try again, Open and Open Settings keys and iOS's Settings app names); the Undo comment now records the fr/it decision.
- `catalog.sample.toast.problem`: en kept; pt-BR "Não deu para salvar a alteração" -> "Não foi possível salvar a alteração" (the app's error register). Other catalog samples kept.

Other batches (booking link alignment, LANG-15; English unchanged)
- id, hi, ar: `messageClient.link.addedByHand`, `.notActive`, `.offline`, `.failed`, `catalog.sample.emptyAction`, `clientProfile.source.bookingLink`, `bookingSettings.link.title`, `alerts.mailbox.unopened.message`, `clientRecord.next.sendLink`, `clients.empty.shareLink`, `onb.welcomeBack.messageWithLink`, `timeZoneNotice.follows`; id only: `workplace.visibility.public`, `workplace.visibility.public.detail`. *tautan janji temu / अपॉइंटमेंट लिंक / رابط المواعيد* -> *tautan pemesanan / बुकिंग लिंक / رابط الحجز*; *halaman janji temu / अपॉइंटमेंट पेज / صفحة المواعيد* -> the booking page's word.
- es: `help.topic.freeRegistrations.question` "¿Qué son los 10 registros gratis?" -> "¿Qué son los 10 registros gratuitos?" (glossary, es Spain).
- ar COPY-01 (gendered commands found while aligning): `quickAccess.hint` (تستخدمينها -> الأكثر استخدامًا), `credentials.subtitle` (ابنِ الثقة -> لبناء الثقة; إذا اخترت -> عند اختيار ذلك), `services.editor.offeredHint` (أوقفها -> يمكن إيقافها).

## Web keys (web/src/i18n, English master, old -> new)

- `info.help.lead`: "...independent beauty and wellness professionals..." -> "...independent beauty and aesthetics professionals..." (all; the product is beauty and aesthetic health, the marketing master says "beauty and aesthetics pros"; id "Kirim email ke kami").
- `info.help.answerTime`: "We answer within 5 working days." -> "We reply within 5 business days." (en-GB override: working days; id membalas).
- `info.help.clients.text`: "Open the link in your booking email to see, change or cancel your visit. For anything about the visit itself, contact the professional directly." -> "Use the link you got when you booked to see, change or cancel your visit. For anything about the visit itself, contact the professional you booked with." (all; the link also comes by WhatsApp or on the done page, not only by e-mail; de *die Person, bei der Sie gebucht haben*).
- `info.help.start.q`: "How do I start?" -> "How do I get started?" (en only).
- `info.help.records.q`: "Where are my client records kept?" -> "Where are my clients' records kept?" (en only, as Help in the app).
- `info.help.records.a`: "On your iPhone, encrypted, and in your iPhone's own backup. Bello Hub keeps no copy, and our servers cannot read the health forms your clients send you." -> "On your iPhone, sealed so only you can read them, and in your iPhone's own backup. Bello Hub keeps no copy, and the health forms your clients send you travel sealed: our servers cannot read them." (all; "sealed" is the app's and the glossary's word; fr/pt-PT avoid a gendered "seul"/"só você").
- `info.help.price.a`: "...After that, Bello Hub Pro, monthly or yearly, gives you unlimited registrations. Prices are shown in the App Store before you buy..." -> "Your first 10 client registrations are free, however they are added. After that, Bello Hub Pro, monthly or yearly, removes the limit. You see the price in the App Store before you buy, and Apple handles the billing. Nothing you already have is ever locked." (all; same facts as help.topic.freeRegistrations).
- `info.help.delete.a`: "...Your account and its booking data leave our servers within 30 days." -> "In the app, open More, then Account, then Delete account. Your clients and records leave your iPhone, and your account and bookings leave our servers within 30 days. Deleting your account does not cancel your subscription: cancel it first." (all; the app's own warning, account.delete.subscription.message).
- `bk4.hold`: "We keep the time you pick for a few minutes while you finish. If someone else books it first, you will see the next free times, and what you typed stays." -> "We hold the time you pick for a few minutes while you finish. If someone else books it first, you'll see the next free times, and nothing you typed is lost." (en, pt-BR, pt-PT, es-MX, it, fr, id; es, de, tr, hi, ar already said it well). True: holdSlot keeps it 5 minutes, 10 after a code is sent.
- Reviewed, kept: `info.nav.label`, `info.link.terms`, `info.link.help`, `info.link.accessibility`, `info.accessibility.title`, `info.help.write`, `info.help.clients.title`, `info.help.pros.title`, `info.help.price.q`, `info.help.cancel.q`, `info.help.cancel.a`, `info.help.delete.q`.

## Accessibility statement (legal/accessibility-statement/<loc>/2026-11.md)

en master rewritten plainer (short paragraphs, "What we aim for", "Tell us what got in your way", "We want everyone to be
able to..."); the 11 written localizations edited to the same meaning; en-GB from en (working days, colours, towards,
Differentiate Without Colour); es-419 a copy of es-MX. Facts kept: no full-conformance claim, known limits, 5 working
(US: business) days, the operator e-mail, `{{OPERATOR_ADDRESS}}` ("Italia", D84), no UK representative (D81).
Changed facts: Bold Text removed from the known limits (AX-D merged Bold Text with DM Sans and Fraunces) and listed with
Button Shapes and Differentiate Without Color among the supported settings; axe-core also runs on the booking e-mails
(AX-W); the app path is Help and support, then the row's new name. The version stays 2026-11: nothing has published it.

## E-mail

- `EMAIL_LABELS.chooseTime`: kept in all 12 ("Choose a time"; it fits the four bodies that lead into the page:
  "You can choose another time here", "You can book again here", "You can book another time here").
- Preheaders: none written. The default (first paragraph without the address) already leads with the booking fact
  and the subject names the event; a second text per template would have to follow every body change in 12 languages.
  The one flaw was a dangling colon in four previews ("...choose another time here:"): `defaultPreheader` now ends
  such a line with the language's full stop (hi ।). Test in emailAccessibility.test.ts.

## Decisions (with reasons)

1. **Help row is a verb**: "Report an accessibility problem", as "Write to support" and "Send feedback" beside it; plain
   "problem", not "barrier" (jargon) or "feedback" (a noun on a button row).
2. **US "business days", British "working days"** (LANG-05 spirit: en is American): app subtitle, web answerTime,
   statement; en-GB through the override files.
3. **fr Annuler / it Annulla stay for Undo.** They are the undo word of iOS, Gmail and Google Calendar in France and
   Italy and already the app's own (appointment.action.undoComplete "Annuler « terminé »", undoCancel "Annulla
   cancellazione"); the alternatives are another command (fr *Rétablir* is Redo in Apple's French menus) or another idea
   (it *Ripristina*, restore). The clash with cancelling a visit cannot happen on a toast: toasts.md 3.2 gives no toast
   Undo to any visit cancellation (the client was told). The nearest case is W22/W33, "mark completed": T2 should check
   that its toast text there names the completion ("Visite terminée"), so "Annuler" reads as undoing that.
4. **Booking link carries the booking page's word in id, hi, ar** (LANG-15, docs/07 §4.5): the page was already
   *halaman pemesanan / बुकिंग पेज / صفحة الحجز* in some forty keys; the link was split 11 to 5. Glossary row changed,
   new row "booking page", rules in check-strings.py. id *halaman janji temu* is allowed on the client pages, where it
   is the client's own appointment page (cl9.doneAskedText).
5. **"Beauty and aesthetics", never "wellness"**, on the Help page and in the statement: the product's scope (01-PRODUCT)
   and the approved marketing master.
6. **No dedicated e-mail preheaders** (see E-mail), and the colon fix instead.
7. **Statement 2026-11 edited in place**, not a new version: no professional or client has seen or accepted it yet
   (the pages deploy at the end of R2), and it is not a contract.

## Flags (product, not words)

- `onb.apple.error.failed` says "Try again, or use your phone number", but sign-in is Sign in with Apple only (legal
  facts sheet item 3): the text promises a way out that does not exist. Needs the owner of onboarding (or confirm a phone
  sign-in exists); not changed here.
- The statement's supported-settings line now names Bold Text, Button Shapes and Differentiate Without Color from AX-D's
  tests; the device pass (H23) is still the owner's. If H23 finds a gap, it goes back into "Known limits".
- "Before each release, we go through the main tasks ... with VoiceOver, Voice Control, Switch Control" is a promise
  (D95); it holds only if the release checklist keeps it.

## For the translator

- iOS setting names written from memory, to check on a device in each language: pt-PT *Controlo por manípulo*
  (Switch Control), *Inversão inteligente ou clássica*; es-MX *Texto en negritas* vs *Texto en negrita*; it *Inversione
  smart*, *Modalità Scura*; fr *Texte plus grand*, *Atténuer les flashs lumineux*, *Inversion intelligente*; de
  *Blinkende Lichter abdunkeln*, *Intelligent invertieren*; tr *Koyu Mod*, *Karşıtlığı Artır*, *Yanıp Sönen Işıkları
  Karart*, *Akıllı / Klasik Ters Çevir*; id *Inversi Cerdas*, *Redupkan Cahaya Berkedip*; hi *मोशन कम करें*, *रंग के बिना
  अंतर करें*, *फ़्लैश होती लाइटें मंद करें*, and whether iOS Hindi calls Accessibility *सुलभता* or *ऐक्सेसिबिलिटी*
  (the row, the web link and the statement use सुलभता); ar *عكس ذكي أو كلاسيكي*, *تسهيلات الاستخدام* as the section.
- de: the help row says *Barrierefreiheit* (the concept, and the statement's title) while the mail line says
  *Bedienungshilfen* (iOS's section name). Right split?
- ar: the statement heading is a question (*ما الذي أعاق الاستخدام؟*), the app row a verbal noun. Fine together?
- fr: `help.accessibility` uses the typographic apostrophe (*d’accessibilité*) like the rest of w5-axs, the statement
  the straight one (as every legal file). One convention per surface, or one everywhere?
- id: Help page lead ends "Kirim email ke kami" (was "Tulis ke kami"): natural, or *Hubungi kami*?
- hi: `clients.empty.shareLink` says *शेयर करें*, `catalog.sample.emptyAction` *साझा करें* (not changed here): one verb?
- es-MX `help.accessibilityMail.settings` uses *Opciones de accesibilidad* (es-MX iOS says *Configuración*, which would
  read as the Settings app): confirm.
- tr: `chooseTime` stays *Saat seç* (bare stem, as the web buttons *Randevu al*); the title *Gün ve saat seçin* is polite.
  Buttons in the stem, headings in *-in*: confirm for e-mails.


## Translator pass (bellohub-translator, 2026-11-26)

Commits b8b59704 (app, glossary, LANG-16 rules), 6afe304e (web), 43a46a5f (statement). Checks:
`scripts/check-strings.sh --final` passed (3095 keys); `scripts/test-web.sh quick` green; `scripts/test-firebase.sh unit`
1092/1092; `python3 scripts/check-legal-status.py` exit 0.

**Source of the iOS names.** Not memory: the strings of iOS's own AccessibilitySettings bundle, Control Center and
UIKit, read from the iOS 27.2 simulator runtime on this Mac (no iOS 26 runtime is installed). AccessibilityUtilities'
"what's new" lists for 26.0 and 27.0 name the only rename since iOS 26: **Button Shapes became Show Borders in iOS
26.0**. The English master follows for that one name (a name, not a wording; copywriter to confirm). Apple's es-MX words
come from its Latin American localization (es_419), the one iOS shows in Mexico.

### Answers to the questions

| Question | Decision | Why |
|---|---|---|
| iOS setting names | Corrected where memory was off (table below); kept where right | LANG-16: iOS's own strings |
| hi सुलभता vs ऐक्सेसिबिलिटी | **ऐक्सेसिबिलिटी** everywhere (row, subject, mail lines, web link, statement title) | iOS Settings says ऐक्सेसिबिलिटी; सुलभता first reads as "easy to get" (सुलभ), so "सुलभता की समस्या" sounded like an availability problem |
| de Barrierefreiheit vs Bedienungshilfen | **Right split**, kept | Barrierefreiheit is the concept and the BFSG word (*Erklärung zur Barrierefreiheit*); Bedienungshilfen only where the line means iOS's section |
| ar statement heading as a question next to the row's verbal noun | **Fine together**, kept | a heading may ask; both are neutral (COPY-01), and the row is an action. Same concept/section split as de: إمكانية الوصول / تسهيلات الاستخدام |
| fr apostrophes | **One convention per surface**: app *’* (as iOS), web and legal *'* (as they are written) | changing 500 app strings or every legal file is churn with no reader benefit; never mix inside one surface |
| id "Kirim email ke kami" | **Kept** | the channel is the inbox (D79); *Hubungi kami* is vaguer. The statement now says *kirim email ke* too |
| hi शेयर vs साझा | **शेयर करें for the share sheet** (iOS's Share), **साझा** for what the client can see in Bello Hub and for data never shared | 15 share-sheet keys moved to शेयर (catalog.sample.emptyAction, export.*, messageClient.share, appointment.share.button, exportRecord.*, help.topic.bookingLink/export answers, the two noNumber subtitles); clientRecord.documents.sharing (which photos the client sees) moved from शेयरिंग to साझा करना |
| es-MX "Opciones de accesibilidad" | **Confirmed** | *Configuración* is the Settings app's name in es-MX and would read as it |
| tr button verb forms | **Buttons, rows, links and setting names in the stem; headings and sentences in -in** | iOS and the app's neighbours (*Desteğe yaz, Geri bildirim gönder*); so `chooseTime` *Saat seç* stays, `help.accessibility` and web `info.help.write` move to the stem |

### iOS setting names (help.accessibilityMail.setting.*), before -> after

| Setting | Changed |
|---|---|
| VoiceOver | ar VoiceOver -> التعليق الصوتي |
| Switch Control | pt-PT Controlo por manípulo -> manípulos; tr Anahtar Denetimi -> Anahtarla Denetim; id Kontrol Alih -> Kontrol Pengalihan |
| Larger Text | fr Texte plus grand -> Police plus grande (the copywriter's change reverted: iOS says Police); tr Daha Büyük Metin -> Büyük Metin; id Teks Lebih Besar -> Teks yang Lebih Besar |
| Bold Text | pt-PT Texto em negrito -> Negrito; es-MX Texto en negritas -> Negritas |
| Increase Contrast | es-MX -> Aumentar el contraste; tr Karşıtlığı Artır -> Kontrastı Artır; id Tingkatkan Kontras -> Tambah Kontras |
| Reduce Motion / Transparency | hi मोशन कम करें -> गति घटाएँ, पारदर्शिता कम करें -> पारदर्शिता घटाएँ |
| Differentiate Without Color | pt-PT -> Distinguir sem cor; it -> Differenzia senza colore; de -> Ohne Farben differenzieren; tr -> Renk Olmadan Farklılaştır; ar -> التمييز دون لون |
| Smart / Classic Invert | es-MX -> Invertir (inteligente o clásico); de -> Umkehren - Intelligent oder Klassisch; tr -> Akıllı veya Klasik Tersine Çevir; id -> Pembalikan Cerdas atau Klasik; hi इनवर्ट -> इंवर्ट |
| Button Shapes | every language -> Show Borders (en), Mostrar Bordas, Mostrar bordas, Mostrar bordes, Contornos visibles (es), Mostra bordi, Afficher les contours, Rahmen einblenden, Sınırları Göster, Tampilkan Tepi, बॉर्डर दिखाएँ, إظهار الحدود |
| Dim Flashing Lights | pt-BR Reduzir Luzes Intermitentes; pt-PT Esbater luzes intermitentes; es-MX Atenuar luces parpadeantes; es Atenuar las luces destellantes; fr Obscurcir les flashs; de Flackerndes Licht dimmen; tr Yanıp Sönen Işıkları Soluklaştır; id Redupkan Cahaya Kilat; hi फ़्लैशिंग लाइट डिम करें |
| Dark Mode | es-MX Modo obscuro; it Modalità scura; ar النمط الداكن |

Confirmed as written: the other pt-BR and es names; it Inversione smart o classica, Testo in grassetto; fr Inversion
intelligente ou classique, Texte en gras, Contrôle de sélection; de Schaltersteuerung, Fetter Text, Kontrast erhöhen and
the section Bedienungshilfen; tr Koyu Mod, Kalın Metin; hi बोल्ड टेक्स्ट, रंग के बिना अंतर करें; ar عكس ذكي أو كلاسيكي and
the section تسهيلات الاستخدام.

### Other changes per language

- **hi:** `help.accessibilityMail.details` "ये जानकारी हमारे काम आती है" -> "यह जानकारी हमारी मदद करती है" (agreement);
  `toast.action.undo` पूर्ववत करें -> पहले जैसा करें (iOS's Undo, plainer than the Sanskrit पूर्ववत); web
  `info.help.start.a` साझा -> शेयर; statement: "आपके रास्ते में आती है" (a calque of "gets in your way") -> "किसी चीज़ से
  आपको दिक्कत होती है ... ईमेल करें", setting names in quotes so the imperative names read as names, बिंदुओं -> मानदंडों.
- **tr:** `help.accessibility` -> *Erişilebilirlik sorunu bildir*; web `info.help.write` -> *Desteğe yaz* (the app's
  `help.contact`), `info.help.clients.title` *Randevu mu aldınız?* (focus on "an appointment?") -> *Randevu aldınız mı?*,
  `bk4.hold` word order (*Siz randevuyu tamamlarken ...*).
- **id:** `help.accessibilityMail.prompt` word order (*Ceritakan di layar mana kamu berada ...*); web
  `info.help.clients.text` *profesional tempat Anda memesan* (tempat is a place) -> *profesional yang menerima pemesanan
  Anda*; statement *poin ... di tempat* -> *kriteria ... di bagian*, *tulis ke* -> *kirim email ke*.
- **fr:** `help.accessibilityMail.details` -> *Informations qui nous aident (... n’importe quelle ligne)*.
- **de:** web `bk4.hold` *während Sie fertig werden* -> *während Sie die Buchung abschließen*; web lead and statement
  *Beauty und Kosmetik* (two words for beauty) -> *Beauty und Ästhetik* (the master's "beauty and aesthetics").
- **it:** statement *Le pagine parlano la tua lingua* (calque) -> *sono nella tua lingua*; *dimensioni più grandi di
  Accessibilità* -> *per l'accessibilità*.
- **pt-PT / es / es-MX / es-419:** glossary "booking page": web lead and statement *páginas de marcação* -> *de marcações*,
  *páginas de reserva* -> *de reservas* (47 and 104 app keys already say so).
- **ar:** statement intro without a gendered verb about the operator (*وهو من تطوير*), VoiceOver -> «التعليق الصوتي»
  (VoiceOver) then the Arabic name.
- **Statement, every localization:** the paragraphs of the en master (date line alone, the own-testing note and the reply
  time in their own paragraphs; the localizations had merged them), and the supported-settings line as "the app
  supports / works with ..." instead of a passive list. en / en-GB: Show Borders only.
- **Kept after the native read:** every `toast.*` key but hi Undo, the catalog samples, `chooseTime` in all 12, `bk4.hold`
  in pt-BR, pt-PT, es-MX, es, it, fr, id, hi, ar, the other info.* keys.

### Rules written

docs/07 §4.5 **LANG-16** (iOS names as iOS shows them; accessibility concept vs iOS section; hi share and Undo; tr stem
vs -in; es-MX opciones; fr apostrophe per surface; id email); glossary rows "accessibility" and "share (share sheet)";
`LANG-16` STYLE_RULES (old setting names, hi सुलभता) and a CONTEXT_RULES rule (hi साझा in a share-sheet control) in
scripts/check-strings.py.

### Still uncertain / for the owner

- **en master "Show Borders"**: changed as a name fix (iOS 26 renamed the setting); the copywriter should confirm, and
  docs/DESIGN.md, the accessibility plan and the code comments still say Button Shapes (the API name, left as is).
- The names come from the iOS 27.2 runtime; iOS 26 strings may differ in a word (Apple retouches translations). That
  runtime also calls the Settings app *System Settings* in most languages (*Configuración del Sistema, Sistem Ayarları,
  सिस्टम सेटिंग* ...): if iOS 27 ships that, `toast.action.settings` and every "open Settings" line need a pass.
- Older legal texts of 2026-11 (privacy, terms) still say pt-PT *página de marcação* (6) and es *páginas de reserva*
  (5): not touched, since accepted versions are not rewritten; the next version should follow the glossary.
- `help.contact` / web `info.help.write` id *Tulis ke dukungan* reads translated; *Kirim email ke dukungan* would be
  native. Left as is (not an R2 key, and the two must change together).
