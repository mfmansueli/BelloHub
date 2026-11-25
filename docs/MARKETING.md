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

- **App Store listing**: the opening line of the description (added to every `docs/store/<localization>.md` draft;
  the 170-character promotional texts are already full, see below).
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

## In the store drafts

The main phrase (in the localization's version above) is the first line of the description in every
`docs/store/<localization>.md`, and each description's length was recounted (all far under 4000). It was **not** put
in the promotional text (≤ 170 characters): those are 92 to 158 characters already and say what the app does; adding
the phrase would pass 170 in every language but Arabic, and the slot is better kept the same everywhere. If a
promotional text is rewritten later, the phrase alone fits (72 characters at most, in German).
