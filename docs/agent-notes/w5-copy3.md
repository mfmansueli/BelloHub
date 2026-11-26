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
