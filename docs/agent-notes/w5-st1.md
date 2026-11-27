# w5-st1: ST-01 store materials (bellohub-marketing-writer, 2026-11-27)

Branch `flow/w5-st1` from `flow-completeness`. Scope: docs/plans/wave-5.md row ST-01. Nothing pushed, deployed or
published; App Store Connect untouched; the Appolium Labs site repo untouched (its patch is in docs/MARKETING.md).
English master first (`docs/store/en.md`), then en-GB and pt-BR, then every other localization (D65). All texts true
to the current build: records on the iPhone and in its backup, **no iCloud copy** (D2 state 2026-11-26, LP-08 open).

## 1. What changed, per file

| File | Change |
|---|---|
| `docs/store/en.md` (master) | Rewritten. New subtitle (Calendar, not agenda); promotional text leads with the client's question; description opens on her day (the question that comes while her hands are busy, the allergy she must remember in six weeks), then Home, calendar, reminders, Apple Calendar, Undo; booking link with the confirmation and the reminder e-mail the day before; the record with Before you start, health forms filled in before the visit and arriving sealed, the 24-hour edit window, import and export; privacy without iCloud and without the 12-word key; an accessibility paragraph; Help and Accessibility URLs. New sections: Bello Hub Pro localization, seven screenshot captions. TestFlight notes: real link address, health form round trip, Undo, Apple Calendar, an accessibility step, no recovery-key step, known limits of this build |
| `en-GB.md` | Adapted: diary, beauty therapists, make-up, mobile, waiting list, organises, "any more"; "consultation" in the keywords (UK salons call the health form a consultation form) while the description keeps the app's "health form" |
| `pt-BR.md` | Adapted; clients are *os clientes* (LANG-01, the old draft had *suas clientes* throughout); trades listed as activities (estética, cabelo, manicure e pedicure…), never a feminine noun; opening line in its neutral form (question 1) |
| `pt-PT.md` | Adapted: *marcação, telemóvel, registo, guardar, rolo da câmara*, no *você*, no object pronoun about her; *Boas-vindas* (not *Bem-vindo*) |
| `es.md`, `es-MX.md` | Adapted per market: Spain *hueco, móvil, rellenar, cabina, copia de seguridad, Contornos visibles*; Mexico *espacio, celular, llenar, platicar, respaldo, inasistencias, Negritas, Modo obscuro, opciones*; es-MX subtitle no longer says *expedientes* (LANG-02) and the promo no longer says *clientas* (LANG-01) |
| `it.md` | Adapted: *buco, scheda cliente / scheda trattamento, scheda sanitaria, richiami, Ti diamo il benvenuto*; no *clienti* in the feminine |
| `fr.md` | Adapted: *dispo, dossier / fiche de soin / fiche santé, programmes de soins* (LANG-07), *institut*; keywords without *esthéticienne / coiffeuse* |
| `de.md` | Adapted: *du, Kundschaft, die Person, Akte / Eintrag, Gesundheitsfragebogen, Stammkundschaft, mobil*; keywords without *Kosmetikerin / Friseurin*; subtitle without *Kundenkartei* |
| `tr.md` | Adapted: *siz, uzman* (LANG-03), *müşteri dosyası, uygulama kaydı, seans planı, Sesle Denetim*; buttons as stems, sentences in *-in* |
| `id.md` | Adapted: *kamu, berkas klien, catatan perawatan, tautan / halaman pemesanan* (LANG-02, LANG-15), *Kak* in the headline |
| `hi.md` | Adapted: आप + masculine plural, *आपके क्लाइंट*, *ट्रीटमेंट*, *बुकिंग लिंक*, *प्रतीक्षा सूची*, *सहेजें*, *चिह्नित करें*, *पहले जैसा करें*; *पार्लर / parlour* in the keywords (India's word for the salon) |
| `ar.md` | Adapted: neutral address (COPY-01: verbal nouns, يُرجى, unvoweled suffixes), *العملاء*, *سجل الجلسة*, *رابط الحجز*, *التعليق الصوتي*; keywords without *خبيرة تجميل*, with *مشغل* (the Gulf's women's salon) |
| `docs/store/README.md` | Header and field list updated (subscription, captions, What's New only from the first update, Latin commas in keywords); open item 3 closed |
| `docs/store/app-privacy.md` | Only the two iCloud sentences (vault and photos) made true to the build, and the voice mention removed (D53); the re-audit itself is ST-02 |
| `docs/MARKETING.md` | New section "The /bello page on launch day": per-localization JSON patch for the site repo (launch-day keys, reminder in `f3_p`, language fixes); "In the store drafts" rewritten |

Every text went through the app's own `STYLE_RULES` (scripts/check-strings.py, loaded by a scratch script, `app` and
`all` scopes) line by line: clean, except the Arabic keyword field (Latin commas are App Store Connect's separator) and
the de/id `a7` site answers that speak to a client (`Sie` / `Anda` are right there).

## 2. Character counts (App Store limits: 30 / 30 / 100 / 170 / 4000 / 4000 / 4000)

Computed by script (Unicode characters), the same numbers as in each file.

| Localization | Name | Subtitle | Keywords | Promo | Description | What's New | TestFlight |
|---|---|---|---|---|---|---|---|
| en | 29 | 27 | 99 | 156 | 3107 | 281 | 1582 |
| en-GB | 29 | 29 | 94 | 165 | 3237 | 284 | 1597 |
| pt-BR | 28 | 28 | 99 | 169 | 3562 | 313 | 1668 |
| pt-PT | 28 | 25 | 97 | 166 | 3458 | 313 | 1697 |
| es | 27 | 27 | 100 | 162 | 3516 | 316 | 1661 |
| es-MX | 27 | 27 | 97 | 169 | 3502 | 313 | 1651 |
| it | 27 | 29 | 97 | 167 | 3617 | 332 | 1690 |
| fr | 26 | 26 | 98 | 164 | 3706 | 317 | 1878 |
| de | 30 | 29 | 93 | 165 | 3585 | 316 | 1832 |
| tr | 29 | 28 | 89 | 167 | 3327 | 290 | 1767 |
| id | 29 | 27 | 95 | 168 | 3418 | 304 | 1690 |
| hi | 28 | 26 | 99 | 161 | 3290 | 284 | 1650 |
| ar | 28 | 28 | 87 | 131 | 2883 | 226 | 1458 |

Subscription localization: display names `Monthly` / `Yearly` (and the 12 localized pairs) stay as created on 2026-11-25,
because they match the paywall's own words (`plan.monthly`, `plan.yearly`) and App Review compares the two; the
description stays `plan.unlimited` ("Unlimited client registrations", 22 to 32 characters, under Apple's 45 for an
in-app purchase description; flow-store.md §5 said 55). Nothing to change in App Store Connect. No trial or offer is
mentioned anywhere (D33, D42).

Names, subtitles and keywords, before → after:

| Localization | Name | Subtitle | Keywords |
|---|---|---|---|
| en | Bello Hub: Bookings & Clients → Bello Hub: Bookings & Clients | Your agenda and client records → Calendar and client records | esthetician,salon,nails,lash,brow,barber,appointment,scheduler,booking link,health form,waitlist,PMU → esthetician,salon,nails,lash,brow,barber,tattoo,PMU,massage,facial,appointment,intake,form,waitlist |
| en-GB | Bello Hub: Bookings & Clients → Bello Hub: Bookings & Clients | Your diary and client records → Your diary and client records | beauty therapist,salon,nails,lash,brow,barber,appointment,scheduler,booking link,health form,PMU → beauty therapist,salon,nails,lash,brow,barber,tattoo,PMU,massage,appointment,consultation,form |
| pt-BR | Bello Hub: Agenda e Clientes → Bello Hub: Agenda e Clientes | Link de agendamento e fichas → Link de agendamento e fichas | esteticista,salão,manicure,cílios,sobrancelha,barbeiro,micropigmentação,link de agendamento,anamnese → esteticista,salão,manicure,unhas,cílios,sobrancelha,barbearia,micropigmentação,cabelo,anamnese,lash |
| pt-PT | Bello Hub: Agenda e Clientes → Bello Hub: Agenda e Clientes | Link de marcação e registos → Link de marcação e fichas | esteticista,cabeleireira,unhas,pestanas,sobrancelhas,barbeiro,link de marcação,ficha de saúde → esteticista,salão,unhas,manicure,pestanas,sobrancelhas,barbearia,cabelo,micropigmentação,massagem |
| es | Bello Hub: Citas y Clientes → Bello Hub: Citas y Clientes | Tu agenda y fichas de clientes → Enlace de reservas y fichas | esteticista,uñas,pestañas,cejas,barbero,micropigmentación,enlace de reserva,ficha de salud → esteticista,peluquería,uñas,manicura,pestañas,cejas,barbería,micropigmentación,masaje,estética,salón |
| es-MX | Bello Hub: Citas y Clientes → Bello Hub: Citas y Clientes | Tu agenda y expedientes → Enlace de reservas y fichas | cosmetóloga,estética,uñas,pestañas,cejas,barbero,microblading,enlace de reserva,ficha de salud → esteticista,estética,uñas,manicurista,pestañas,cejas,barbería,microblading,estilista,masaje,salón |
| it | Bello Hub: Agenda e Clienti → Bello Hub: Agenda e Clienti | Appuntamenti e schede clienti → Link di prenotazione e schede | estetista,parrucchiera,unghie,ciglia,sopracciglia,barbiere,trucco permanente,prenotazioni → estetista,parrucchiere,unghie,nail,ciglia,sopracciglia,barbiere,trucco permanente,massaggi,salone |
| fr | Bello Hub : RDV et Clients → Bello Hub : RDV et clients | Agenda et fiches clients → Agenda et dossiers clients | esthéticienne,coiffeuse,ongles,cils,sourcils,barbier,maquillage permanent,prise de rendez-vous → esthétique,institut,coiffure,ongles,cils,sourcils,barbier,maquillage permanent,massage,rendez-vous |
| de | Bello Hub: Termine, Kundschaft → Bello Hub: Termine, Kundschaft | Kalender und Kundenkartei → Kalender, Buchungslink, Akten | Kosmetikerin,Friseurin,Nageldesign,Wimpern,Augenbrauen,Barbier,Permanent Make-up,Terminbuchung → Kosmetikstudio,Friseursalon,Nageldesign,Wimpern,Augenbrauen,Barbier,Permanent Make-up,Massage |
| tr | Bello Hub: Randevu ve Müşteri → Bello Hub: Randevu ve Müşteri | Ajanda ve müşteri kayıtları → Takvim, bağlantı ve dosyalar | estetisyen,kuaför,tırnak,kirpik,kaş,berber,kalıcı makyaj,randevu bağlantısı,sağlık formu → estetisyen,kuaför,tırnak,kirpik,kaş,berber,kalıcı makyaj,masaj,güzellik,salon,cilt bakımı |
| id | Bello Hub: Janji Temu & Klien → Bello Hub: Janji Temu & Klien | Agenda dan catatan klien → Tautan pemesanan dan berkas | kecantikan,salon,kuku,bulu mata,alis,barber,sulam alis,tautan janji temu,formulir kesehatan → kecantikan,salon,kuku,nail art,bulu mata,eyelash,alis,barber,sulam alis,makeup,pijat,spa,facial |
| hi | Bello Hub: बुकिंग और क्लाइंट → Bello Hub: बुकिंग और क्लाइंट | कैलेंडर और क्लाइंट रिकॉर्ड → कैलेंडर और क्लाइंट रिकॉर्ड | ब्यूटीशियन,सैलून,नेल,लैश,आइब्रो,बार्बर,मेकअप,अपॉइंटमेंट लिंक,स्वास्थ्य फ़ॉर्म,beauty,salon → ब्यूटीशियन,सैलून,पार्लर,नेल,लैश,आइब्रो,बार्बर,मेकअप,अपॉइंटमेंट,मसाज,स्किन केयर,beauty,parlour,salon |
| ar | Bello Hub: المواعيد والعملاء → Bello Hub: المواعيد والعملاء | التقويم وسجلات العملاء → التقويم ورابط الحجز والسجلات | تجميل,صالون,أظافر,رموش,حواجب,حلاق,مكياج دائم,رابط المواعيد,استمارة صحية,خبيرة تجميل → تجميل,صالون,أظافر,رموش,حواجب,حلاق,باربر,مكياج دائم,مساج,عناية بالبشرة,استمارة صحية,مشغل |

Keyword rule used (LANG-01 nouns): a profession is written as the activity (*Kosmetik, coiffure, cabelo*) or as a
noun that is the same for both genders (*esteticista, estetista, manicurista, PMU, barber*); the grammatical masculine
only where it is the trade's generic and the search term (*barbiere, parrucchiere* in it); never a feminine form. No
word repeats the name or subtitle (checked by script), no other brand (Apple 2.3.7), no price.

## 3. If iCloud sync ships (LP-08): the exact sentences that change

Two lines per store file, plus four places outside them. "Now" is the current text, verbatim; "Then" is the
replacement, already adapted per market and checked by the same rules. After the swap, recount the description (all
stay under 4000: en 3082, fr 3655 at most).

| Localization | Where | Now | Then |
|---|---|---|---|
| en | description | • Your records stay on your iPhone, encrypted by the app. Bello Hub keeps no copy in iCloud; they move to a new iPhone with your iPhone backup or transfer | • Your records stay on your iPhone and in your iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account |
| en | TestFlight | • Your records stay on this iPhone and in its backup. There is no iCloud sync in this build. | • Your records stay on this iPhone and in your iCloud, encrypted by the app. |
| en-GB | description | • Your records stay on your iPhone, encrypted by the app. Bello Hub keeps no copy in iCloud; they move to a new iPhone with your iPhone backup or transfer | • Your records stay on your iPhone and in your iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account |
| en-GB | TestFlight | • Your records stay on this iPhone and in its backup. There is no iCloud sync in this build. | • Your records stay on this iPhone and in your iCloud, encrypted by the app. |
| pt-BR | description | • Suas fichas ficam no seu iPhone, criptografadas pelo app. O Bello Hub não guarda cópia no iCloud; elas passam para um iPhone novo com o backup ou a transferência do seu iPhone | • Suas fichas ficam no seu iPhone e no seu iCloud, criptografadas pelo app, e abrem num iPhone novo com a mesma Conta Apple |
| pt-BR | TestFlight | • Suas fichas ficam neste iPhone e no backup dele. Esta versão não sincroniza com o iCloud. | • Suas fichas ficam neste iPhone e no seu iCloud, criptografadas pelo app. |
| pt-PT | description | • As suas fichas ficam no seu iPhone, cifradas pela app. O Bello Hub não guarda cópia em iCloud; passam para um iPhone novo com a cópia de segurança ou a transferência do seu iPhone | • As suas fichas ficam no seu iPhone e em iCloud, cifradas pela app, e abrem num iPhone novo com a mesma Conta Apple |
| pt-PT | TestFlight | • As suas fichas ficam neste iPhone e na cópia de segurança dele. Esta versão não sincroniza com iCloud. | • As suas fichas ficam neste iPhone e em iCloud, cifradas pela app. |
| es | description | • Tus fichas se quedan en tu iPhone, cifradas por la app. Bello Hub no guarda ninguna copia en iCloud; pasan a un iPhone nuevo con la copia de seguridad o la transferencia de tu iPhone | • Tus fichas se quedan en tu iPhone y en tu iCloud, cifradas por la app, y se abren en un iPhone nuevo con la misma Cuenta de Apple |
| es | TestFlight | • Tus fichas se quedan en este iPhone y en su copia de seguridad. Esta versión no sincroniza con iCloud. | • Tus fichas se quedan en este iPhone y en tu iCloud, cifradas por la app. |
| es-MX | description | • Tus fichas se quedan en tu iPhone, cifradas por la app. Bello Hub no guarda ninguna copia en iCloud; pasan a un iPhone nuevo con el respaldo o la transferencia de tu iPhone | • Tus fichas se quedan en tu iPhone y en tu iCloud, cifradas por la app, y se abren en un iPhone nuevo con la misma Cuenta de Apple |
| es-MX | TestFlight | • Tus fichas se quedan en este iPhone y en su respaldo. Esta versión no sincroniza con iCloud. | • Tus fichas se quedan en este iPhone y en tu iCloud, cifradas por la app. |
| it | description | • Le tue schede restano sul tuo iPhone, cifrate dall'app. Bello Hub non ne tiene copie in iCloud; passano a un nuovo iPhone con il backup o il trasferimento del tuo iPhone | • Le tue schede restano sul tuo iPhone e nel tuo iCloud, cifrate dall'app, e si aprono su un nuovo iPhone con lo stesso Account Apple |
| it | TestFlight | • Le tue schede restano su questo iPhone e nel suo backup. Questa versione non sincronizza con iCloud. | • Le tue schede restano su questo iPhone e nel tuo iCloud, cifrate dall'app. |
| fr | description | • Vos dossiers restent sur votre iPhone, chiffrés par l'app. Bello Hub n'en garde aucune copie dans iCloud ; ils passent sur un nouvel iPhone avec la sauvegarde ou le transfert de votre iPhone | • Vos dossiers restent sur votre iPhone et dans votre iCloud, chiffrés par l'app, et s'ouvrent sur un nouvel iPhone avec le même compte Apple |
| fr | TestFlight | • Vos dossiers restent sur cet iPhone et dans sa sauvegarde. Cette version ne synchronise pas avec iCloud. | • Vos dossiers restent sur cet iPhone et dans votre iCloud, chiffrés par l'app. |
| de | description | • Deine Akten bleiben auf deinem iPhone, von der App verschlüsselt. Bello Hub legt keine Kopie in iCloud ab; sie kommen mit dem Backup oder der Übertragung deines iPhone auf ein neues iPhone | • Deine Akten bleiben auf deinem iPhone und in deiner iCloud, von der App verschlüsselt, und öffnen sich auf einem neuen iPhone mit demselben Apple Account |
| de | TestFlight | • Deine Akten bleiben auf diesem iPhone und in seinem Backup. Dieser Build synchronisiert nicht mit iCloud. | • Deine Akten bleiben auf diesem iPhone und in deiner iCloud, von der App verschlüsselt. |
| tr | description | • Müşteri dosyalarınız iPhone’unuzda kalır, uygulama tarafından şifrelenir. Bello Hub iCloud’da kopya tutmaz; dosyalar iPhone yedeğiniz veya aktarımınızla yeni iPhone’a geçer | • Müşteri dosyalarınız iPhone’unuzda ve iCloud’unuzda kalır, uygulama tarafından şifrelenir ve aynı Apple Hesabıyla yeni bir iPhone’da açılır |
| tr | TestFlight | • Müşteri dosyalarınız bu iPhone’da ve yedeğinde kalır. Bu sürüm iCloud ile eşzamanlama yapmaz. | • Müşteri dosyalarınız bu iPhone’da ve iCloud’unuzda, uygulama tarafından şifrelenmiş olarak kalır. |
| id | description | • Berkas klienmu tetap di iPhone-mu, dienkripsi oleh aplikasi. Bello Hub tidak menyimpan salinan di iCloud; berkas pindah ke iPhone baru lewat cadangan atau transfer iPhone-mu | • Berkas klienmu tetap di iPhone-mu dan iCloud-mu, dienkripsi oleh aplikasi, dan terbuka di iPhone baru dengan Akun Apple yang sama |
| id | TestFlight | • Berkas klienmu tetap di iPhone ini dan cadangannya. Versi ini tidak sinkron dengan iCloud. | • Berkas klienmu tetap di iPhone ini dan iCloud-mu, dienkripsi oleh aplikasi. |
| hi | description | • क्लाइंट के रिकॉर्ड आपके iPhone पर रहते हैं, ऐप द्वारा एन्क्रिप्ट किए हुए। Bello Hub iCloud में कोई कॉपी नहीं रखता; रिकॉर्ड आपके iPhone के बैकअप या ट्रांसफ़र के साथ नए iPhone पर जाते हैं | • क्लाइंट के रिकॉर्ड आपके iPhone और आपके iCloud में रहते हैं, ऐप द्वारा एन्क्रिप्ट किए हुए, और उसी Apple खाते वाले नए iPhone पर खुल जाते हैं |
| hi | TestFlight | • क्लाइंट के रिकॉर्ड इसी iPhone और उसके बैकअप में रहते हैं। यह वर्ज़न iCloud के साथ सिंक नहीं करता। | • क्लाइंट के रिकॉर्ड इसी iPhone और आपके iCloud में रहते हैं, ऐप द्वारा एन्क्रिप्ट किए हुए। |
| ar | description | • تبقى سجلات العملاء على iPhone، مشفّرة بواسطة التطبيق. لا يحتفظ Bello Hub بأي نسخة في iCloud؛ وتنتقل السجلات إلى iPhone جديد مع النسخة الاحتياطية للجهاز أو عند نقله | • تبقى سجلات العملاء على iPhone وفي iCloud الخاص بك، مشفّرة بواسطة التطبيق، وتُفتح على iPhone جديد بحساب Apple نفسه |
| ar | TestFlight | • تبقى سجلات العملاء على هذا iPhone وفي نسخته الاحتياطية. لا يتزامن هذا الإصدار مع iCloud. | • تبقى سجلات العملاء على هذا iPhone وفي iCloud الخاص بك، مشفّرة بواسطة التطبيق. |

Also, the same day:
- TestFlight notes: add a step after 6, en master "Sign in on a second iPhone with the same Apple Account and check
  that your clients are there." (adapt per file).
- `docs/store/app-privacy.md` lines 15-16 and the Photos row: "in her own iCloud (CloudKit private database), sealed".
- `docs/store/README.md` TestFlight item 6 ("records stay on the iPhone and its backup while iCloud sync is off").
- /bello page (site repo): `f2_p` "Your records stay sealed on your iPhone; Bello Hub keeps no copy in iCloud." →
  "Your records stay sealed on your iPhone and in your iCloud."; `a4` "On your iPhone, sealed by the app. When you
  change iPhones, they move with your iPhone's backup or transfer." → "On your iPhone and in your iCloud, sealed by the
  app, so a new iPhone with the same Apple Account opens them." (14 localizations, site agent).
- Screenshot caption 6 ("Your records stay on your iPhone") stays true either way.

## 4. Decisions (small and reversible, taken here)

1. **en subtitle says Calendar, not agenda**: the app's tab is Calendar, and "agenda" reads as a meeting agenda in
   the US. en-GB says *diary*, the UK trade word.
2. **The promotional text carries the /bello headline** (the client's question) in every market: it is the moment she
   recognises, it is editable without a build, and it ties the store to the page.
3. **The description opens with the approved phrase in its neutral form everywhere**, pt-BR included (question 1).
4. **WhatsApp is named only where it is functional** (the reminders open it) in the description and TestFlight notes,
   never in the name, subtitle, keywords or promotional text. *Messages* is named only in en and en-GB (the US default
   channel, docs/16 §3); every other market reads WhatsApp only.
5. **Undo is claimed for one case only**, "Marked a visit done by mistake? Tap Undo" (toast rows W22/W33, a true Undo
   with a 15-minute lasting path), not as "everything can be undone".
6. **Accessibility paragraph** names only merged work: AX-V rotors, AX-M Voice Control, AX-D Bold Text, Show Borders,
   Increase Contrast, Reduce Motion, Dark Mode, text to the largest sizes (Differentiate Without Color is supported too
   but left out of the list to keep it readable). Each setting is written as iOS 26 writes it in that language (LANG-16, the app's
   `help.accessibilityMail.setting.*` values; Voice Control from the accessibility statement). Large Content Viewer is
   not named: it is the developer's name, users meet it inside Larger Text. No conformance claim.
7. **"Records lock 24 hours after the visit" became "a record can be edited for 24 hours"**: the lock runs from when
   the record is written (RecordLockPolicy, product rule 3), not from the visit.
8. **Health forms**: "filled in before the visit, arriving sealed on your iPhone" (clientMessage.healthForm, the booking
   page form, Alerts "Health forms received"); her own signed paper forms kept as photos (D60) are not claimed, to keep
   the bullet short; never "the app asks health questions", never a verdict.
9. **What's New for 1.0** is written but marked as not asked for by App Store Connect on a first version.
10. **Screenshot captions**: seven per localization, one line each, paired with the screens
    `LocalizationScreenshotUITests` already saves (booking page, booking request, Home, Calendar week, a client,
    Privacy); number 7 (Before you start) needs a new capture in ST-02.

## 5. Claims and where they rest

| Claim (en master) | Where the app does it |
|---|---|
| Clients book from your link in any browser, no app, no password | docs/10, D46 (e-mail code), web/ |
| Confirmation by email, and a reminder the day before | D31, D62-4, WEB-13 (bookingReminder), privacy policy and terms 2026-11 |
| Instant booking or your approval, your cancellation rules | Booking page settings, CancelPolicy |
| Waitlist; no-show protection with a limit you set | alerts.waitlist.*, noShowPolicy.* (approve, pause, just tell me) |
| Home: today's visits, requests, reminders to send | home.today.* |
| Reminders ready the evening before, open WhatsApp or Messages, you tap send | notification.remindersReady, followUpQueue.reason.reminder, D14, D57 |
| Apple Calendar, names hidden | integrations.apple, privacy.hideNames |
| Undo after marking a visit done | docs/plans/toasts.md §3.1 W22, W33 |
| Before you start: what you noted and the last visit | beforeYouStart.*, preVisit.* |
| Before and after photos never in the camera roll | privacy.photos.subtitle, treatmentFlow.camera.private |
| Health forms filled in before the visit, sealed | clientMessage.healthForm, appointment.sendHealthForm, alerts.mailbox.*, docs/06 |
| Edited for 24 hours, then dated corrections | recordHistory.*, RecordLockPolicy |
| Follow-ups by service interval; haven't returned | treatmentFlow.next.interval, weekGlance.tile.notReturned |
| Import from contacts or a spreadsheet; export PDF and all data | clientForm.import.subtitle (IM-01 fix merged, b91f7448), help.topic.export |
| Records on the iPhone, encrypted, no iCloud copy, move with backup or transfer | help.topic.whereData, privacy.where.icloud, D2 |
| Bello Hub can't read health forms | docs/06 §12 (allowed sentence), D55 sealed mailbox |
| Face ID lock; no client name on the lock screen | privacy.lock.faceID, product rule 5 |
| No ads, no tracking, no analytics | app-privacy.md §1 (no SDK, no IDFA); problem reports are hers to send (help.diagnostics) |
| First 10 client registrations free, deleted clients count, nothing locked | D42, registration.limit.explainer, help.topic.freeRegistrations |

Never claimed: a price, a date, iCloud, the backup key, voice notes, AI, automatic WhatsApp or SMS, the client portal,
check-ins sent to clients, a clinical or safety statement, a conformance or compliance statement, a UK representative
(D81: no text names one).

## 6. Questions for the owner

1. **pt-BR opening line.** Your approved line is *"Você não está mais sozinha. Bello Hub, com você em cada etapa."*
   The store files now open with *"Bello Hub, com você em cada etapa."* because docs/07 §4.3 keeps the App Store
   listing neutral and barbers are one of the professions the app offers in Brazil. Keep it neutral, or restore the
   feminine line in `docs/store/pt-BR.md` (one line, 29 characters more)?
2. **The /bello patch** in docs/MARKETING.md fixes language errors that are live in the site repo's texts today
   (pt-BR feminine clients, tr *profesyonel*, id *rekam*, hi *आपकी क्लाइंट*): apply the language fixes now, with the
   launch-day keys kept for the day of approval (D80), or everything together on that day?

## 7. Left for others

- **ST-02**: a Before you start capture for caption 7; screenshots per localization with these captions; the App
  Privacy re-audit (only the iCloud sentences were touched here); paste the texts into App Store Connect.
- **Copywriter / legal**: the accessibility statement's "Known limits" (`legal/accessibility-statement/*/2026-11.md`)
  still says VoiceOver has no rotor and some lists reorder only by dragging; both were fixed by AX-V and AX-M, so the
  next version of the statement should drop them before it is published.
- **Translator**: en-GB's app strings say *Health form*; UK salons say *consultation form*. Worth an en-GB override?
- **Site agent**: apply the /bello patch on the owner's word (OW-05); the App Store badge must be Apple's official
  artwork per localization.
