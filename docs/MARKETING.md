# Marketing copy: approved phrases and how to use them

Approved by the owner on 2026-10-11 (task `docs/tasks/routine-simplification.md`, "Frase aprovada para marketing
futuro"). Store listing drafts live in `docs/store/`; markets and channels in `docs/16-MARKETS.md`. Copy rules for any
claim about privacy: `docs/06-PRIVACY-SECURITY.md` section 12.

## English first (owner, 2026-11-25)

Every marketing text is written in English first; that English is the master. Each other localization adapts it to
its market: same idea, claim and structure, in that market's own words and idiom (not word for word). When the English
idea does not land in a market, that market alone gets its own version, written down here with the reason; the English
master is not changed for it. Marketing texts are written by the `bellohub-marketing-writer` agent; gender and
address follow docs/07 §4 and the `bellohub-translator` (neutral wherever the reader may be a man or a woman).

## The /bello presentation page (Appolium Labs site, 2026-11-25)

Where: the site repo's `src/bello/text/<localization>.json` (keys `page_h1`, `page_lead`, `desc_page`,
`f1`–`f3`, `page_note`). Status: written by the marketing writer, `needs_review` (D41: no native reader yet).

**Master (en):** headline "“Any openings tomorrow?” Now you just send your link." Lead: "Bello Hub is the iPhone app
for independent beauty and aesthetics pros. Clients book from your link at any hour, even while your hands are busy.
And Bello Hub keeps your calendar and remembers every client in a private record." Closing: "For iPhone. Your first
10 clients are free. After that, one plan, monthly or yearly, billed by Apple."

- **Idea:** the message every independent professional gets all day ("any openings tomorrow?") and answers by hand,
  between clients. With Bello Hub the answer is her link. Then the calendar and the record of every client.
- **Claims it rests on (all in the build):** the booking link works in any browser with no app and no password, and
  the client gets the confirmation by e-mail (D46, D31); calendar with working hours and free slots; the client record
  with history, notes and before and after photos, and what she noted (an allergy) shown at the next visit (Before
  you start); records sealed on her iPhone, no copy in iCloud (help `whereData`); the free 10 and one plan, monthly
  or yearly, billed by Apple (D42, help `freeRegistrations`). Never: a price, a date, SMS or WhatsApp sending, a
  reminder (WEB-13 is not decided), any health statement.
- **Alternative master:** "Treat every client like a regular." (the record angle), adapted below.
- **Own versions:** none. The client's question exists in every market; each language asks it the way its clients
  write it on WhatsApp or Instagram.

| Localization | Headline (on the page) | Alternative |
|---|---|---|
| en | “Any openings tomorrow?” Now you just send your link. | Treat every client like a regular. |
| en-GB | “Have you got anything tomorrow?” Now you just send your link. | Treat every client like a regular. |
| pt-BR | “Tem horário amanhã?” Agora é só mandar o seu link. | Trate cada cliente como cliente de casa. |
| pt-PT | «Tem vaga para amanhã?» Agora basta enviar o seu link. | Trate cada cliente como um cliente da casa. |
| es | «¿Tienes hueco mañana?» Ahora solo envías tu enlace. | Trata a cada cliente como si fuera de toda la vida. |
| es-MX | “¿Tienes espacio para mañana?” Ahora nada más le mandas tu enlace. | Atiende a cada cliente como si fuera de toda la vida. |
| es-419 | “¿Tienes un espacio mañana?” Ahora solo envías tu enlace. | Atiende a cada cliente como si fuera de toda la vida. |
| it | «Hai un buco domani?» Ora ti basta mandare il tuo link. | Tratta ogni cliente come se fosse di casa. |
| fr | « Une dispo demain ? » Désormais, il suffit d’envoyer votre lien. | Recevez chaque client comme un habitué. |
| de | „Hast du morgen noch was frei?“ Jetzt schickst du einfach deinen Link. | Behandle jede Person wie Stammkundschaft. |
| tr | “Yarın boş saatiniz var mı?” Artık bağlantınızı göndermeniz yeterli. | Her müşterinizi bir müdavim gibi ağırlayın. |
| id | “Kak, besok ada slot?” Sekarang cukup kirim tautanmu. | Layani setiap klien seperti pelanggan setia. |
| hi | “कल कोई स्लॉट खाली है?” अब बस अपना लिंक भेजिए। | हर क्लाइंट को रेगुलर क्लाइंट जैसा ख़ास महसूस कराइए। |
| ar | «هل يوجد موعد متاح غدًا؟» الآن يكفي إرسال رابطك. | كل عميل يُستقبل كأنه من الزبائن الدائمين. |

Notes for a reviewer: every headline is neutral to the reader (imperatives and impersonal forms; Arabic per COPY-01:
"يكفي إرسال", "يُستقبل"; Hindi imperative "भेजिए", never "अकेली"). The question is the client's, in her market's words:
es *hueco* (Spain), it *buco*, fr *dispo*, id *Kak* (how clients address a professional), hi *स्लॉट*. Address and
terms follow the app (de *du* and *Kundschaft*, fr *vous*, tr *siz*, id *kamu*, pt-PT without *você*; glossary:
pt-PT *marcação*, de *Akte*, fr *dossier*, id *janji temu*). The closing line follows the app's help text in each
language (de "Registrierungen", hi and pt-BR feminine clients as in the app).

## The owner's phrases (2026-10-11, pt-BR, verbatim)

| Use | Phrase |
|---|---|
| Main | **"Você não está mais sozinha. Bello Hub, com você em cada etapa."** |
| Contextual (when the subject is the visit itself) | **"Você não está mais sozinha. Bello Hub está com você em cada atendimento."** |

## Where to use them

- **App Store listing**: the opening line of the description, in its neutral form (every `docs/store/<localization>.md`
  since ST-01; see "In the store drafts" below).
- **Social profiles**: sub-headline next to what the app does (agenda, booking link, client record). The /bello
  page no longer uses them as its headline (2026-11-25, see above).
- **E-mails to professionals** (welcome, newsletters, release notes): as an opening or a sign-off. The contextual
  variant fits messages about the visit flow (records, photos, follow-ups).
- **Presentations, flyers, trade fairs.**

## Where not to use them

- **Never as a new onboarding step** or an extra screen in the app (the owner's rule: no step is added to onboarding
  for this). If it ever appears in the app, it is in an existing place (for example the About screen), never in a flow.
- **Never in messages to clients** (WhatsApp, booking e-mails, the booking page): clients are not the audience, and
  those texts carry booking facts only (`docs/06` section 8).
- **Never next to a promise the app does not keep.** "With you in every step" is about support and continuity, not a
  feature list: do not pair it with features that are not in the build (voice notes are not in v1, automated WhatsApp
  is post-v1, there is no human support line, no payments). Store copy rule: only features in this build
  (`docs/store/README.md`).
- **Not as a legal or medical claim** (it does not mean supervision, insurance or clinical advice).

## Adaptations (all `needs_review`, D41: no native reader yet)

The Portuguese phrase speaks to a woman ("sozinha"), which is the owner's choice for the main audience. The feminine
is approved for pt-BR only (owner). Everywhere else the reader may be a man or a woman (barbers, tattoo artists, the
Gulf's men's salons), so the **neutral alternative is the line to use** and the feminine "Main" and "Contextual" cells
below are kept only as the record of the first draft. Arabic is neutral by rule (COPY-01, docs/07 §4.1).
English, German, Turkish and Indonesian are neutral already.

| Localization | Main | Contextual | Neutral alternative | Status |
|---|---|---|---|---|
| pt-BR | Você não está mais sozinha. Bello Hub, com você em cada etapa. | Você não está mais sozinha. Bello Hub está com você em cada atendimento. | Bello Hub, com você em cada etapa. | approved (owner) |
| pt-PT | Já não está sozinha. Bello Hub, consigo em cada etapa. | Já não está sozinha. Bello Hub está consigo em cada marcação. | Bello Hub, consigo em cada etapa. | needs_review |
| en, en-GB | You're not alone anymore. Bello Hub, with you every step of the way. | You're not alone anymore. Bello Hub is with you at every appointment. | (already neutral) | needs_review |
| es, es-MX, es-419 | Ya no estás sola. Bello Hub, contigo en cada paso. | Ya no estás sola. Bello Hub está contigo en cada cita. | Bello Hub, contigo en cada paso. | needs_review |
| it | Non sei più sola. Bello Hub, con te in ogni fase. | Non sei più sola. Bello Hub è con te a ogni appuntamento. | Bello Hub, con te in ogni fase. | needs_review |
| fr | Vous n'êtes plus seule. Bello Hub, à vos côtés à chaque étape. | Vous n'êtes plus seule. Bello Hub est à vos côtés à chaque rendez-vous. | Bello Hub, à vos côtés à chaque étape. | needs_review |
| de | Du bist nicht mehr allein. Bello Hub, an deiner Seite bei jedem Schritt. | Du bist nicht mehr allein. Bello Hub ist bei jedem Termin an deiner Seite. | (already neutral) | needs_review |
| tr | Artık yalnız değilsiniz. Bello Hub, her adımda yanınızda. | Artık yalnız değilsiniz. Bello Hub her randevuda yanınızda. | (already neutral) | needs_review |
| id | Kamu tidak sendirian lagi. Bello Hub, menemanimu di setiap langkah. | Kamu tidak sendirian lagi. Bello Hub menemanimu di setiap janji temu. | (already neutral) | needs_review |
| hi | अब आप अकेली नहीं हैं। Bello Hub, हर क़दम पर आपके साथ। | अब आप अकेली नहीं हैं। Bello Hub हर अपॉइंटमेंट में आपके साथ है। | Bello Hub, हर क़दम पर आपके साथ। | needs_review |
| ar | لستِ وحدكِ بعد الآن. Bello Hub معكِ في كل خطوة. | لستِ وحدكِ بعد الآن. Bello Hub معكِ في كل موعد. | Bello Hub معك في كل خطوة. | needs_review |

Notes for a reviewer: the register follows the app's (de *du*, id *kamu*, tr *siz*, fr *vous*, hi *आप*, pt-PT
without *você*); the visit word follows the glossary (`docs/strings/glossary.csv`: pt-PT *marcação*, es *cita*, de
*Termin*, tr *randevu*, id *janji temu*); the French store drafts use *vous*, so the feminine *seule* is the only
gendered word and the neutral line drops it.

## The /bello page on launch day (ST-01, 2026-11-27; not deployed, D80)

The page goes live only after App Review approves the app (D80), so its "coming soon" lines are false on the day it
is published. Below is what replaces them, plus the fixes the language rules now require, as a patch per
localization for the site repo's `src/bello/text/<localization>.json` (keys absent here stay as they are). Not applied:
this slice works only in the Bello Hub repository; the site agent applies it when the owner says yes (OW-05).

- **Launch-day keys** (every localization): `title_page`, `desc_page`, `page_eyebrow`, `sup_lead`, `q1`, `a1`
  say the app is on the App Store, with no date. `a1` says what to do when a storefront does not list it (SA and AE
  stay closed until the residency opinion, docs/16), without promising when it opens.
- **`f3_p`** (every localization) adds the reminder e-mail the day before (D62-4, WEB-13 shipped; the privacy policy
  and terms already say so). Claim: `bookingReminder`, one per visit (docs/flows/client-web.md).
- **Language fixes** found by running the app's own `STYLE_RULES` (scripts/check-strings.py) on the site texts:
  pt-BR feminine clients in 9 keys (LANG-01: *os clientes*); tr *profesyonel* in 4 keys (LANG-03: *uzman*); id *rekam*
  and *tautan / halaman janji temu* in 9 keys (LANG-02, LANG-15: *berkas*, *tautan / halaman pemesanan*); hi *आपकी
  क्लाइंट*, *दर्ज करती हैं* and *अपॉइंटमेंट लिंक* in 6 keys (LANG-01, LANG-15); ar *رابط المواعيد* (LANG-15). The de and
  id `a7` hits are not errors: that answer speaks to a client, who gets *Sie* / *Anda*.
- Headline, lead and the other features are unchanged: the idea still holds and every claim is in the build (the lead's
  "remembers every client in a private record" and `f2_p` "no copy in iCloud" stay true while iCloud sync is off; if
  LP-08 turns it on, `f2_p` and `a4` change, see docs/agent-notes/w5-st1.md).
- Own versions: none. The App Store link for the page, once live: `https://apps.apple.com/app/id6820558484` (use
  Apple's official localized badge artwork, never a hand-made button text).

**en**

```json
{
  "title_page": "Bello Hub for iPhone: bookings and client records",
  "desc_page": "The iPhone app for independent beauty and aesthetics pros: a booking link for your clients, your calendar and a private record of every client. On the App Store.",
  "page_eyebrow": "On the App Store",
  "sup_lead": "If your question isn't answered here, write to us.",
  "q1": "Where do I get Bello Hub?",
  "a1": "On the App Store, for iPhone with iOS 26 or later. If your country's App Store doesn't show it, Bello Hub isn't offered there.",
  "f3_p": "Clients book from your link in any browser, with no app and no password, and get their confirmation by email and a reminder the day before."
}
```

**en-GB**

```json
{
  "title_page": "Bello Hub for iPhone: bookings and client records",
  "desc_page": "The iPhone app for self-employed beauty and aesthetics professionals: a booking link for your clients, your diary and a private record of every client. On the App Store.",
  "page_eyebrow": "On the App Store",
  "sup_lead": "If your question isn't answered here, write to us.",
  "q1": "Where do I get Bello Hub?",
  "a1": "On the App Store, for iPhone with iOS 26 or later. If your country's App Store doesn't show it, Bello Hub isn't offered there.",
  "f3_p": "Clients book from your link in any browser, with no app and no password, and receive their confirmation by email and a reminder the day before."
}
```

**pt-BR**

```json
{
  "title_page": "Bello Hub para iPhone: agenda e fichas de clientes",
  "desc_page": "O app para iPhone de profissionais independentes de beleza e estética: um link para os seus clientes agendarem, a sua agenda e a ficha privada de cada cliente. Na App Store.",
  "page_eyebrow": "Já na App Store",
  "sup_lead": "Se a sua dúvida não estiver respondida aqui, escreva para a gente.",
  "q1": "Onde eu baixo o Bello Hub?",
  "a1": "Na App Store, para iPhone com iOS 26 ou posterior. Se a App Store do seu país não mostrar o app, o Bello Hub não é oferecido por lá.",
  "f3_p": "Seus clientes agendam pelo seu link em qualquer navegador, sem app e sem senha, e recebem a confirmação e um lembrete na véspera por e-mail.",
  "page_lead": "O Bello Hub é o app para iPhone de profissionais independentes de beleza e estética. Seus clientes agendam pelo seu link a qualquer hora, até quando você está com as mãos ocupadas. E o Bello Hub cuida da sua agenda e lembra de cada cliente numa ficha privada.",
  "desc_privacy": "A política de privacidade do Bello Hub: o que o app e as páginas de agendamento coletam, onde ficam as fichas dos clientes e quais são os seus direitos.",
  "page_note": "Para iPhone. Seus 10 primeiros clientes são grátis. Depois, um plano mensal ou anual, cobrado pela Apple.",
  "contact_meta": "Para proteger a privacidade dos seus clientes, não envie nomes, fotos nem informações de saúde deles.",
  "a3": "De um iPhone com iOS 26 ou posterior. Seus clientes não precisam do app: eles agendam por uma página da web que abre em qualquer celular, tablet ou computador.",
  "q4": "Onde ficam as fichas dos meus clientes?",
  "a6": "Seus 10 primeiros clientes são grátis. Depois disso, um plano mensal ou anual, cobrado pela Apple, remove o limite. Nada do que você já tem é bloqueado. O Bello Hub não intermedeia pagamentos entre você e os seus clientes. Os [termos](terms) trazem os detalhes."
}
```

**pt-PT**

```json
{
  "title_page": "Bello Hub para iPhone: marcações e fichas de clientes",
  "desc_page": "A app para iPhone de profissionais independentes de beleza e estética: um link para os seus clientes marcarem, a sua agenda e uma ficha privada de cada cliente. Na App Store.",
  "page_eyebrow": "Já na App Store",
  "sup_lead": "Se não encontrar aqui resposta à sua pergunta, escreva-nos.",
  "q1": "Onde descarrego o Bello Hub?",
  "a1": "Na App Store, para iPhone com iOS 26 ou posterior. Se a App Store do seu país não a mostrar, o Bello Hub não está disponível aí.",
  "f3_p": "Os seus clientes marcam pelo seu link em qualquer navegador, sem app e sem palavra-passe, e recebem por e-mail a confirmação e um lembrete na véspera."
}
```

**es**

```json
{
  "title_page": "Bello Hub para iPhone: citas y fichas de clientes",
  "desc_page": "La app para iPhone de profesionales independientes de la belleza y la estética: un enlace para que tus clientes reserven, tu agenda y una ficha privada de cada cliente. Ya en el App Store.",
  "page_eyebrow": "Ya en el App Store",
  "sup_lead": "Si tu pregunta no tiene respuesta aquí, escríbenos.",
  "q1": "¿Dónde descargo Bello Hub?",
  "a1": "En el App Store, para iPhone con iOS 26 o posterior. Si el App Store de tu país no la muestra, Bello Hub no se ofrece allí.",
  "f3_p": "Tus clientes reservan desde tu enlace en cualquier navegador, sin app y sin contraseña, y reciben por correo electrónico la confirmación y un recordatorio el día antes."
}
```

**es-MX**

```json
{
  "title_page": "Bello Hub para iPhone: citas y fichas de clientes",
  "desc_page": "La app para iPhone de profesionales independientes de belleza y estética: un enlace para que tus clientes reserven, tu agenda y una ficha privada de cada cliente. Ya en el App Store.",
  "page_eyebrow": "Ya en el App Store",
  "sup_lead": "Si tu pregunta no tiene respuesta aquí, escríbenos.",
  "q1": "¿Dónde descargo Bello Hub?",
  "a1": "En el App Store, para iPhone con iOS 26 o posterior. Si el App Store de tu país no la muestra, Bello Hub no se ofrece ahí.",
  "f3_p": "Tus clientes reservan desde tu enlace en cualquier navegador, sin app y sin contraseña, y reciben por correo su confirmación y un recordatorio un día antes."
}
```

**es-419**

```json
{
  "title_page": "Bello Hub para iPhone: citas y fichas de clientes",
  "desc_page": "La app para iPhone de profesionales independientes de belleza y estética: un enlace para que tus clientes reserven, tu agenda y una ficha privada de cada cliente. Ya en el App Store.",
  "page_eyebrow": "Ya en el App Store",
  "sup_lead": "Si tu pregunta no tiene respuesta aquí, escríbenos.",
  "q1": "¿Dónde descargo Bello Hub?",
  "a1": "En el App Store, para iPhone con iOS 26 o posterior. Si el App Store de tu país no la muestra, Bello Hub no se ofrece ahí.",
  "f3_p": "Tus clientes reservan desde tu enlace en cualquier navegador, sin app y sin contraseña, y reciben por correo electrónico su confirmación y un recordatorio un día antes."
}
```

**it**

```json
{
  "title_page": "Bello Hub per iPhone: appuntamenti e schede clienti",
  "desc_page": "L'app per iPhone di chi lavora in proprio nella bellezza e nell'estetica: un link per far prenotare i tuoi clienti, la tua agenda e una scheda privata per ogni cliente. Su App Store.",
  "page_eyebrow": "Disponibile sull'App Store",
  "sup_lead": "Se qui non trovi risposta alla tua domanda, scrivici.",
  "q1": "Dove scarico Bello Hub?",
  "a1": "Sull'App Store, per iPhone con iOS 26 o versioni successive. Se l'App Store del tuo Paese non la mostra, Bello Hub lì non è disponibile.",
  "f3_p": "I tuoi clienti prenotano dal tuo link in qualsiasi browser, senza app e senza password, e ricevono via email la conferma e un promemoria il giorno prima."
}
```

**fr**

```json
{
  "title_page": "Bello Hub pour iPhone : rendez-vous et dossiers clients",
  "desc_page": "L’app pour iPhone des indépendants de la beauté et de l’esthétique : un lien pour que vos clients réservent, votre agenda et un dossier privé pour chaque client. Sur l’App Store.",
  "page_eyebrow": "Disponible sur l’App Store",
  "sup_lead": "Si votre question n’a pas de réponse ici, écrivez-nous.",
  "q1": "Où télécharger Bello Hub ?",
  "a1": "Sur l’App Store, pour iPhone sous iOS 26 ou version ultérieure. Si l’App Store de votre pays ne l’affiche pas, Bello Hub n’y est pas proposé.",
  "f3_p": "Vos clients réservent depuis votre lien dans n’importe quel navigateur, sans app et sans mot de passe, et reçoivent par e-mail leur confirmation et un rappel la veille."
}
```

**de**

```json
{
  "title_page": "Bello Hub für iPhone: Termine und Akten",
  "desc_page": "Die iPhone-App für Selbstständige in Beauty und Kosmetik: ein Buchungslink für deine Kundschaft, dein Kalender und eine private Akte für jede Person. Im App Store.",
  "page_eyebrow": "Jetzt im App Store",
  "sup_lead": "Wenn deine Frage hier nicht beantwortet wird, schreib uns.",
  "q1": "Wo bekomme ich Bello Hub?",
  "a1": "Im App Store, für iPhone mit iOS 26 oder neuer. Wenn der App Store deines Landes es nicht zeigt, wird Bello Hub dort nicht angeboten.",
  "f3_p": "Deine Kundschaft bucht über deinen Link in jedem Browser, ohne App und ohne Passwort, und bekommt die Bestätigung und am Vortag eine Erinnerung per E-Mail."
}
```

**tr**

```json
{
  "title_page": "iPhone için Bello Hub: randevular ve müşteri dosyaları",
  "desc_page": "Güzellik ve estetik alanında kendi işini yürüten uzmanlar için iPhone uygulaması: müşterileriniz için bir randevu bağlantısı, takviminiz ve her müşteri için özel bir dosya. App Store'da.",
  "page_eyebrow": "Şimdi App Store'da",
  "sup_lead": "Sorunuzun yanıtı burada yoksa bize yazın.",
  "q1": "Bello Hub'ı nereden indirebilirim?",
  "a1": "App Store'dan, iOS 26 veya sonrası yüklü iPhone için. Ülkenizin App Store'unda görünmüyorsa Bello Hub orada sunulmuyor demektir.",
  "f3_p": "Müşterileriniz bağlantınızdan her tarayıcıda, uygulama ve şifre olmadan randevu alır; onay ve bir gün önceki hatırlatma e-postayla gelir.",
  "page_lead": "Bello Hub, güzellik ve estetik alanında kendi işini yürüten uzmanlar için bir iPhone uygulaması. Müşterileriniz bağlantınızdan günün her saati randevu alır, elleriniz doluyken bile. Bello Hub da takviminizi tutar ve her müşteriyi özel bir dosyada hatırlar.",
  "desc_terms": "Uygulamayı kullanan uzmanlar için Bello Hub kullanım koşulları ve veri işleme sözleşmesi.",
  "a2": "Güzellik ve estetik alanında kendi başına çalışan ve takvimini kendisi yöneten uzmanlar için."
}
```

**id**

```json
{
  "title_page": "Bello Hub untuk iPhone: pemesanan dan berkas klien",
  "desc_page": "Aplikasi iPhone untuk profesional kecantikan dan estetika yang bekerja mandiri: tautan pemesanan untuk klienmu, kalendermu, dan berkas pribadi untuk setiap klien. Di App Store.",
  "page_eyebrow": "Sudah ada di App Store",
  "sup_lead": "Jika pertanyaanmu belum terjawab di sini, tulis kepada kami.",
  "q1": "Di mana saya bisa mengunduh Bello Hub?",
  "a1": "Di App Store, untuk iPhone dengan iOS 26 atau yang lebih baru. Jika App Store di negaramu tidak menampilkannya, Bello Hub tidak tersedia di sana.",
  "f3_p": "Klienmu memesan dari tautanmu di browser apa pun, tanpa aplikasi dan tanpa kata sandi, lalu menerima konfirmasi dan pengingat sehari sebelumnya lewat email.",
  "page_lead": "Bello Hub adalah aplikasi iPhone untuk profesional kecantikan dan estetika yang bekerja mandiri. Klienmu memesan dari tautanmu kapan saja, bahkan saat tanganmu sedang sibuk. Bello Hub juga mengatur kalendermu dan mengingat setiap klien dalam berkas pribadi.",
  "desc_privacy": "Kebijakan privasi Bello Hub: apa yang dikumpulkan aplikasi dan halaman pemesanannya, di mana berkas klien disimpan, dan hak-hak yang berlaku.",
  "f2_t": "Berkas pribadi untuk setiap klien",
  "f2_p": "Riwayat kunjungan, catatan, dan foto sebelum dan sesudah. Yang kamu catat, misalnya alergi, langsung terlihat di kunjungan berikutnya. Berkas klienmu tetap tersegel di iPhone-mu; Bello Hub tidak menyimpan salinan di iCloud.",
  "f3_t": "Tautan pemesanan",
  "q4": "Di mana berkas klienku disimpan?",
  "a4": "Di iPhone-mu, tersegel oleh aplikasi. Saat kamu ganti iPhone, berkas klien ikut pindah lewat cadangan atau transfer iPhone-mu. Server Bello Hub hanya menyimpan pemesanan, tidak pernah berkas klienmu. [Kebijakan privasi](privacy) menjelaskan apa yang disimpan halaman pemesanan dan berapa lama.",
  "a5": "Tidak. Bello Hub mengatur kalendermu, merapikan apa yang kamu catat, dan menunjukkan catatanmu, misalnya alergi. Bello Hub tidak pernah mendiagnosis dan tidak pernah memutuskan untukmu."
}
```

**hi**

```json
{
  "title_page": "iPhone के लिए Bello Hub: बुकिंग और क्लाइंट रिकॉर्ड",
  "desc_page": "स्वतंत्र रूप से काम करने वाले ब्यूटी और एस्थेटिक प्रोफ़ेशनल के लिए iPhone ऐप: क्लाइंट के लिए बुकिंग लिंक, आपका कैलेंडर और हर क्लाइंट का निजी रिकॉर्ड। App Store पर उपलब्ध।",
  "page_eyebrow": "अब App Store पर",
  "sup_lead": "अगर आपके सवाल का जवाब यहाँ नहीं है, तो हमें लिखें।",
  "q1": "Bello Hub कहाँ से डाउनलोड करें?",
  "a1": "App Store से, iOS 26 या उसके बाद के वर्शन वाले iPhone के लिए। अगर आपके देश के App Store में यह नहीं दिखता, तो Bello Hub वहाँ उपलब्ध नहीं है।",
  "f3_p": "किसी भी ब्राउज़र में, बिना ऐप और बिना पासवर्ड, आपके लिंक से बुकिंग हो जाती है, और कन्फ़र्मेशन और एक दिन पहले का रिमाइंडर ईमेल पर पहुँचता है।",
  "f3_t": "बुकिंग लिंक",
  "page_note": "iPhone के लिए। आपके पहले 10 क्लाइंट मुफ़्त हैं। उसके बाद मासिक या सालाना सदस्यता, जिसका बिल Apple के ज़रिए आता है।",
  "a3": "iOS 26 या उसके बाद के वर्शन वाला iPhone। आपके क्लाइंट को ऐप की ज़रूरत नहीं है: वे एक वेब पेज से बुक करते हैं, जो किसी भी फ़ोन, टैबलेट या कंप्यूटर पर खुलता है।",
  "a5": "नहीं। Bello Hub आपका कैलेंडर संभालता है, आप जो दर्ज करते हैं उसे व्यवस्थित करता है और आपकी नोट की हुई बातें, जैसे कोई एलर्जी, आपको दिखाता है। यह कभी निदान नहीं करता और कभी आपकी जगह फ़ैसला नहीं करता।",
  "a6": "आपके पहले 10 क्लाइंट मुफ़्त हैं। उसके बाद मासिक या वार्षिक प्लान, जिसका बिल Apple से आता है, सीमा हटा देता है। जो आपके पास पहले से है वह कभी लॉक नहीं होता। Bello Hub आपके और आपके क्लाइंट के बीच कोई भुगतान नहीं संभालता। [शर्तें](terms) पूरी जानकारी देती हैं।"
}
```

**ar**

```json
{
  "title_page": "Bello Hub لأجهزة iPhone: الحجوزات وسجلات العملاء",
  "desc_page": "تطبيق iPhone للمختصين المستقلين في التجميل والعناية بالبشرة: رابط حجز لعملائك، وتقويمك، وسجل خاص لكل عميل. متوفر على App Store.",
  "page_eyebrow": "متوفر الآن على App Store",
  "sup_lead": "إذا لم يكن سؤالك مُجابًا هنا، فيُرجى مراسلتنا.",
  "q1": "من أين يمكن تنزيل Bello Hub؟",
  "a1": "من App Store، لأجهزة iPhone بنظام iOS 26 أو أحدث. إذا لم يظهر في App Store في بلدك، فهذا يعني أن Bello Hub غير متوفر هناك.",
  "f3_p": "يحجز عملاؤك من رابطك في أي متصفح، دون تطبيق ودون كلمة مرور، ويصلهم التأكيد وتذكير قبل الموعد بيوم بالبريد الإلكتروني.",
  "f3_t": "رابط الحجز"
}
```

## In the store drafts

Rewritten in wave 5 ST-01 (2026-11-27, docs/agent-notes/w5-st1.md). Every `docs/store/<localization>.md` description
opens with the line of its localization; the listing speaks to every professional (docs/07 §4.3, LANG-01), so all of
them use the neutral form: en and en-GB the full phrase (en-GB writes *any more*), every other localization the neutral
alternative above. **pt-BR too, for now**: the feminine *Você não está mais sozinha.* is the owner's approved line, but
docs/07 §4.3 keeps the store listing neutral (Brazil's barbers are in the app's profession list); restoring it is one
line in `docs/store/pt-BR.md` if the owner prefers it (question in the notes). The 170-character promotional texts now
carry the /bello headline (the client's question, "Any openings tomorrow?"), not the phrase, because the question is
the moment she recognises; the phrase stays the description's first line.
