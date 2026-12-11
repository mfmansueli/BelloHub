# W3 web strings (agent 2), 2026-12-11: drafts, then the copy pass

Copy and language pass done 2026-12-11 (copywriter, English first): the tables below are the words as shipped.

Drafted in English first and adapted to the twelve source localizations; en-GB and es-419 are derived
(`web/scripts/derive-locales.py`). Every one is `needs_review` (web/src/i18n/manifest.json). The copywriter decides the
words; the translator passes each language. Keys live in `web/src/i18n/<locale>.json` unless noted.

## Page preview (D280, BB11/BB12): catalog part `web/src/i18n/parts/preview/<locale>.json`

| Key | English (master) | pt-BR | Where |
|---|---|---|---|
| `pv.banner` | Preview: nothing is booked from here. | Prévia: nada é agendado daqui. | First line of every preview screen (copy-more MR-BB11, word for word) |
| `pv.end.title` | Next, clients add their details | Em seguida, os clientes preenchem os dados | End step, title (after the time) |
| `pv.end.text` | The time stays free and no one is notified. | O horário continua livre e ninguém é avisado. | End step, line. The banner already says nothing is booked on this screen, so the line says what it does not |
| `pv.end.back` | Back to the page | Voltar à página | End step, button to the preview's first screen |
| `pv.ended.title` | This preview has ended | Esta prévia terminou | Token past its 30 minutes or replaced |
| `pv.ended.text` | Open it again from the app to see your page as it is now. | Abra de novo pelo app para ver sua página como está agora. | Same |

## Check-in after the visit (CV-LK1, D281)

| Key | English | pt-BR | Note |
|---|---|---|---|
| `cl5.talk` | I want to talk to {name} | Quero falar com {name} | copy-client-visit CV-LK1, word for word; replaces `cl5.reaction` ("Irritated"), removed |

## Your information (CV-LK2, D282)

| Key | English | pt-BR | Note |
|---|---|---|---|
| `cl7.sub` (changed) | This is what {name} keeps about you. | Isto é o que {name} guarda sobre você. | First sentence only, in every language (the rows now say what each request does) |
| `cl7.requestSub` | {name} gets the request | {name} recebe o pedido | Under both requests |
| `cl7.healthSealed` | Your health answers are sealed: only {name} can read them. | Suas respostas de saúde são seladas: só {name} consegue lê-las. | Page footer; `cl7.sealed` moves into the request sheet |

## The other localizations (drafts as committed)

| Key | pt-PT | es-MX | es | it | fr | de | tr | id | hi | ar |
|---|---|---|---|---|---|---|---|---|---|---|
| `pv.banner` | Pré-visualização: nada é marcado a partir daqui. | Vista previa: desde aquí no se agenda nada. | Vista previa: desde aquí no se reserva nada. | Anteprima: da qui non si prenota nulla. | Aperçu : rien n'est réservé depuis cette page. | Vorschau: Von hier aus wird nichts gebucht. | Önizleme: Buradan randevu alınmaz. | Pratinjau: tidak ada yang dipesan dari sini. | पूर्वावलोकन: यहाँ से कोई बुकिंग नहीं होती। | معاينة: لا يُحجز أي شيء من هنا. |
| `pv.end.title` | A seguir, os clientes preenchem os dados | Después, los clientes escriben sus datos | Después, los clientes escriben sus datos | Poi i clienti inseriscono i loro dati | Ensuite, les clients indiquent leurs coordonnées | Danach gibt die Kundschaft ihre Daten ein | Ardından müşteriler bilgilerini girer | Berikutnya, klien mengisi data mereka | इसके बाद क्लाइंट अपनी जानकारी भरते हैं | بعد ذلك يُدخل العملاء بياناتهم |
| `pv.end.text` | O horário continua livre e ninguém é avisado. | El horario sigue libre y no se avisa a nadie. | La hora sigue libre y no se avisa a nadie. | L'orario resta libero e nessuno viene avvisato. | Le créneau reste libre et personne n'est prévenu. | Die Uhrzeit bleibt frei und niemand wird benachrichtigt. | Saat boş kalır ve kimseye bildirim gitmez. | Waktunya tetap tersedia dan tidak ada yang diberi tahu. | समय खाली रहता है और किसी को सूचना नहीं जाती। | يبقى الوقت متاحًا ولا يصل إشعار إلى أحد. |
| `pv.end.back` | Voltar à página | Volver a la página | Volver a la página | Torna alla pagina | Revenir à la page | Zurück zur Seite | Sayfaya dön | Kembali ke halaman | पेज पर वापस जाएँ | العودة إلى الصفحة |
| `pv.ended.title` | Esta pré-visualização terminou | Esta vista previa terminó | Esta vista previa ha terminado | Questa anteprima è scaduta | Cet aperçu a expiré | Diese Vorschau ist abgelaufen | Bu önizlemenin süresi doldu | Pratinjau ini sudah berakhir | यह पूर्वावलोकन खत्म हो गया है | انتهت هذه المعاينة |
| `pv.ended.text` | Abra-a novamente na app para ver a sua página como está agora. | Ábrela otra vez desde la app para ver tu página como está ahora. | Ábrela de nuevo desde la app para ver tu página tal como está ahora. | Riaprila dall'app per vedere la tua pagina com'è adesso. | Rouvrez-le depuis l'app pour voir votre page telle qu'elle est maintenant. | In der App erneut öffnen, um die aktuelle Seite zu sehen. | Sayfanızı şu anki haliyle görmek için uygulamadan yeniden açın. | Buka lagi dari aplikasi untuk melihat halaman versi terbaru. | अपना पेज अभी जैसा है वैसा देखने के लिए इसे ऐप से फिर खोलें। | يمكن فتحها مرة أخرى من التطبيق لرؤية صفحتك كما هي الآن. |
| `cl5.talk` | Quero falar com {name} | Quiero hablar con {name} | Quiero hablar con {name} | Vorrei parlare con {name} | Je voudrais parler à {name} | Ich möchte mit {name} sprechen | {name} ile konuşmak istiyorum | Saya ingin bicara dengan {name} | मुझे {name} से बात करनी है | أريد التحدث مع {name} |
| `cl7.requestSub` | {name} recebe o pedido | {name} recibe la solicitud | {name} recibe la solicitud | {name} riceve la richiesta | {name} reçoit la demande | {name} erhält die Anfrage | Talep {name} kişisine iletilir | {name} menerima permintaannya | अनुरोध {name} को मिलता है | يصل الطلب إلى {name} |
| `cl7.healthSealed` | As suas respostas de saúde são seladas: só {name} as consegue ler. | Tus respuestas de salud están selladas: solo {name} puede leerlas. | Tus respuestas de salud están selladas: solo {name} puede leerlas. | Le tue risposte sulla salute sono sigillate: solo {name} può leggerle. | Vos réponses de santé sont scellées : elles ne sont lisibles que par {name}. | Ihre Gesundheitsangaben sind versiegelt: Nur {name} kann sie lesen. | Sağlık yanıtlarınız mühürlüdür: Yalnızca {name} okuyabilir. | Jawaban kesehatan Anda disegel: hanya {name} yang bisa membacanya. | आपके सेहत से जुड़े जवाब सील रहते हैं: सिर्फ़ {name} इन्हें पढ़ सकते हैं। | إجاباتك الصحية مختومة: لا يستطيع قراءتها سوى {name}. |
| `cl7.sub` | Isto é o que {name} guarda sobre si. | Esto es lo que guarda {name} sobre ti. | Esto es lo que guarda {name} sobre ti. | Questo è ciò che {name} conserva su di te. | Voici ce que {name} conserve sur vous. | Das speichert {name} zu Ihnen. | {name} hakkınızda bunları saklıyor. | Inilah yang disimpan {name} tentang Anda. | {name} आपके बारे में यह जानकारी सहेजते हैं। | هذا ما يُحفظ عنك لدى {name}. |

Language notes: only the professional opens a preview, but the web pages may not say *du* (de) or *kamu* (id), so
de and id `pv.ended.text` use no address at all rather than the clients' *Sie* / *Anda*; ar follows docs/07 §4.1
(يمكن + verbal noun); hi uses the glossary's *पूर्वावलोकन*. fr `cl7.sealed` (the request sheet) now says "Elle n'est
lisible que par {name}.", like the page footer, instead of "Seul {name} peut la lire."

## Cancelled form link (W8c, forms capture defect #33): catalog part `web/src/i18n/parts/forms/<locale>.json` (needs copy pass)

Drafted 2026-12-11 by the implementation agent, English first; **needs copy pass** (copywriter, then the translator per
language). In the lazy `forms` part because the language files are at their size budget. The page reuses the expired
link's page (W8a: her name and photo, "Message {name} on WhatsApp", the footer); the title stays `cl10.gone.title`
("This link no longer works."). Also the line under the kept answers when the link is cancelled while she writes.
en-GB and es-419 are derived (en-GB respells "canceled" as "cancelled").

| Key | en (master) | pt-BR | pt-PT | es-MX | es | it | fr | de | tr | id | hi | ar |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `flink.cancelled` | {name} canceled this request. | {name} cancelou este pedido. | {name} cancelou este pedido. | {name} canceló esta solicitud. | {name} ha cancelado esta solicitud. | {name} ha annullato questa richiesta. | {name} a annulé cette demande. | {name} hat diese Anfrage zurückgezogen. | {name} bu isteği iptal etti. | {name} membatalkan permintaan ini. | {name} ने यह अनुरोध रद्द कर दिया। | تم إلغاء هذا الطلب من {name}. |

Language notes for the pass: ar uses the passive with من (no gender for {name}), like `bk9.cancelledByProText`; de
says the request was withdrawn (`zurückgezogen`) rather than `abgesagt` (an appointment's word).

## For the app (not web strings)

- D281: the app's `alerts.mailbox.checkin.reaction` ("Skin: “Irritated”") should become "Wants to talk to you" in every localization (W4, CV-DP3).
