# flow-lang (language lead slice)

Branch flow/lang, from flow-completeness. Agent: bellohub-translator. Values, docs/07 §1/§2.1/§4, glossary.csv and
scripts/check-strings.py only; no Swift changed (none of the changed English keys has a Swift defaultValue).

## Progress
- [x] 1. Grammatical gender per language: LANG-01, docs/07 §4.3, check-strings LANG-01 rules
- [x] 2. Client record vs one visit's record per language: LANG-02, docs/07 §4.4, glossary rows aligned, LANG-02 rules
- [x] 3. Native review of §4 and the glossary: docs/07 §4.5, English first / D65 in §1 and §4, new glossary row "form"
- [x] Applied in every batch file no other slice touches (451 values); the rest is "apply after wave 2" below
- [x] merge-strings, check-strings --final, test.sh fast (see Final checks)

## Files other agents were changing (checked 2026-11-25 ~16:47)
- flow-mailbox: flow-mailbox.json, s5-booking.json, s7-record.json, s8-inbox-unopened.json
- flow-work: flow-work.json
- flow-settings: booking-confirmation.json, flow-settings.json, s10-account.json, s5-services.json, overrides/en-GB.json
- flow-web: every web/src/i18n/*.json and overrides/es-419.json; firebase/functions e-mail templates
- flow-legal: legal/STATUS.md only (no legal text touched here)
- Localizable.xcstrings is generated: re-run python3 scripts/merge-strings.py after merging.

## Decisions (owner direction 2026-11-25: English first, D65)
- English is the master; every localization adapts it (same idea, native form). A market whose language cannot carry
  the English idea gets its own version and the English stays (none needed in this pass: every change here is form,
  not idea). The English changes (she/her to they/the client) are language form inside `en`, not a new idea.
- LANG-01 gender: nothing in app, web, e-mail, push or legal assumes the gender of the professional or the client.
  Client = the grammatical generic (pt o cliente, es el cliente and never clienta, it il cliente, fr le client, hi
  masculine plural, ar العميل, de Kundschaft for the group and die Person for one, en they). Professional = no feminine
  adjective, participle or noun (sozinha/conectada/você mesma/a dona, tú misma/la dueña, te stessa/la titolare, la
  propriétaire, Hindi सकती हैं, the app's own रही हूँ). Feminine only in niche marketing campaigns the marketing agent
  approves (pt, es, it, fr); the site and the store listing stay neutral; hi and ar marketing neutral.
- LANG-02 records: pt-PT ficha/registo; es ficha/registro, never expediente; it scheda (cliente)/scheda trattamento,
  bare scheda only for the client record; fr dossier/fiche de soin, fiche never the client record; de Akte/Eintrag
  (Eintragsfelder); id berkas klien (was rekam, a calque of rekam medis)/catatan perawatan; hi ट्रीटमेंट रिकॉर्ड (was
  उपचार रिकॉर्ड); a web form is formulário/formulario/modulo/formulaire (was ficha/scheda/fiche for the booking-form key).
- Other native fixes: hi "अधिक" for the More tab (glossary और); it "Puoi chiudere questa scheda" meant the screen
  (schermata); it/fr form templates are moduli/formulaires; tr onb.record.fields aligned to uygulama kaydı.

## Applied (451 values, pt-BR 57, pt-PT 46, es 49, es-MX 56, it 83, fr 52, hi 38, ar 32, en 7, tr 1, de 21, id 9)
The full before/after is the diff of this branch; representative rows per language:

### pt-BR

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | Abre a ficha da cliente. | Abre a ficha do cliente. | LANG-01 |
| `appointment.register.message` | A reserva foi concluída. O registro pode ser feito agora ou depois; ele fica pendente na ficha da cliente. | A reserva foi concluída. O registro pode ser feito agora ou depois; ele fica pendente na ficha do cliente. | LANG-01 |
| `personalization.intro` | Renomeie, reordene ou arquive. O que já está escrito nos registros e nas clientes não muda. | Renomeie, reordene ou arquive. O que já está escrito nos registros e nos clientes não muda. | LANG-02 |
| `clientRecord.documents.fromClient` | Enviados pela cliente | Enviados pelo cliente | LANG-01 |
| `clientRecord.documents.fromClient.note` | A ficha é sua para consultar e atualizar. Ela nunca depende de a cliente se cadastrar ou autorizar algo. | A ficha é sua para consultar e atualizar. Ela nunca depende de o cliente se cadastrar ou autorizar algo. | LANG-01 |
| `clientRecord.documents.healthForm.byClient` | Enviada pela cliente | Enviada pelo cliente | LANG-01 |
| `clientRecord.documents.sharing.counts` | Com a cliente: %1$lld · Portfólio: %2$lld · Privadas: %3$lld | Com o cliente: %1$lld · Portfólio: %2$lld · Privadas: %3$lld | LANG-01 |
| `visitDetail.missing.message` | Pode ter sido apagado com os dados da cliente. Volte para a ficha. | Pode ter sido apagado com os dados do cliente. Volte para a ficha. | LANG-01 |

### pt-PT

| Key | Before | After | Rule |
|---|---|---|---|
| `services.timing.processingHint` | Fica livre enquanto atua, como a coloração a fixar. Pode atender outra cliente nesse tempo. | Fica livre enquanto atua, como a coloração a fixar. Pode atender outro cliente nesse tempo. | LANG-01 |
| `bookingSettings.requirements.workplaceOptional` | Opcional. Adicione-a se as clientes vierem até si. | Opcional. Adicione-a se os clientes vierem até si. | LANG-01 |
| `appointment.moveRefused.timeTaken` | %1$@ já foi marcado online, por isso a marcação mantém-se em %2$@. Escolha outro horário ou envie uma mensagem à cliente. | %1$@ já foi marcado online, por isso a marcação mantém-se em %2$@. Escolha outro horário ou envie uma mensagem ao cliente. | LANG-01 |
| `appointment.moveRefused.refused` | A sua página de marcações não aceitou a alteração para %1$@, por isso a marcação mantém-se em %2$@. Escolha outro horário ou envie uma mensagem à cliente. | A sua página de marcações não aceitou a alteração para %1$@, por isso a marcação mantém-se em %2$@. Escolha outro horário ou envie uma mensagem ao cliente. | LANG-01 |
| `onlineBooking.status.noPhone` | Sem um número de telemóvel, a sua página de marcações não reconhece esta cliente, por isso isto aplica-se apenas na app. | Sem um número de telemóvel, a sua página de marcações não reconhece este cliente, por isso isto aplica-se apenas na app. | LANG-01 |
| `push.booking.moved` | Uma cliente alterou uma marcação | Um cliente alterou uma marcação | LANG-01 |
| `push.booking.cancelled` | Uma cliente cancelou uma marcação | Um cliente cancelou uma marcação | LANG-01 |
| `push.booking.late` | Uma cliente avisou que se vai atrasar | Um cliente avisou que se vai atrasar | LANG-01 |

### es

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | Abre la ficha de la clienta. | Abre la ficha del cliente. | LANG-01 |
| `appointment.register.message` | La reserva está completada. El registro puede hacerse ahora o después; queda pendiente en la ficha de la clienta. | La reserva está completada. El registro puede hacerse ahora o después; queda pendiente en la ficha del cliente. | LANG-01 |
| `personalization.intro` | Cambia el nombre, reordena o archiva. Lo ya escrito en registros y clientas no cambia. | Cambia el nombre, reordena o archiva. Lo ya escrito en registros y clientes no cambia. | LANG-01 |
| `clientRecord.documents.fromClient` | Enviados por la clienta | Enviados por el cliente | LANG-01 |
| `clientRecord.documents.fromClient.note` | La ficha es tuya para consultar y actualizar. Nunca depende de que la clienta se registre o autorice algo. | La ficha es tuya para consultar y actualizar. Nunca depende de que el cliente se registre o autorice algo. | LANG-01 |
| `clientRecord.documents.healthForm.byClient` | Enviada por la clienta | Enviada por el cliente | LANG-01 |
| `clientRecord.documents.sharing.counts` | Con la clienta: %1$lld · Portfolio: %2$lld · Privadas: %3$lld | Con el cliente: %1$lld · Portfolio: %2$lld · Privadas: %3$lld | LANG-01 |
| `visitDetail.missing.message` | Puede que se haya eliminado con los datos de la clienta. Vuelve a la ficha. | Puede que se haya eliminado con los datos del cliente. Vuelve a la ficha. | LANG-01 |

### es-MX

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | Abre la ficha de la clienta. | Abre la ficha del cliente. | LANG-01 |
| `appointment.register.message` | La reserva quedó completada. El registro puede hacerse ahora o después; queda pendiente en la ficha de la clienta. | La reserva quedó completada. El registro puede hacerse ahora o después; queda pendiente en la ficha del cliente. | LANG-01 |
| `personalization.intro` | Cambia el nombre, reordena o archiva. Lo ya escrito en registros y clientas no cambia. | Cambia el nombre, reordena o archiva. Lo ya escrito en registros y clientes no cambia. | LANG-01 |
| `clientRecord.documents.fromClient` | Enviados por la clienta | Enviados por el cliente | LANG-01 |
| `clientRecord.documents.fromClient.note` | La ficha es tuya para consultar y actualizar. Nunca depende de que la clienta se registre o autorice algo. | La ficha es tuya para consultar y actualizar. Nunca depende de que el cliente se registre o autorice algo. | LANG-01 |
| `clientRecord.documents.healthForm.byClient` | Enviada por la clienta | Enviada por el cliente | LANG-01 |
| `clientRecord.documents.sharing.counts` | Con la clienta: %1$lld · Portafolio: %2$lld · Privadas: %3$lld | Con el cliente: %1$lld · Portafolio: %2$lld · Privadas: %3$lld | LANG-01 |
| `visitDetail.missing.message` | Puede que se haya eliminado con los datos de la clienta. Vuelve a la ficha. | Puede que se haya eliminado con los datos del cliente. Vuelve a la ficha. | LANG-01 |

### it

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | Apre la scheda della cliente. | Apre la scheda del cliente. | LANG-01 |
| `appointment.register.message` | La prenotazione è completata. La scheda si può compilare ora o dopo; resta in sospeso nella scheda della cliente. | La prenotazione è completata. La scheda trattamento si può compilare ora o dopo; resta in sospeso nella scheda del cliente. | LANG-01 |
| `personalization.intro` | Rinomina, riordina o archivia. Ciò che è già scritto nelle schede e sulle clienti non cambia. | Rinomina, riordina o archivia. Ciò che è già scritto nelle schede trattamento e sui clienti non cambia. | LANG-01 |
| `clientRecord.documents.fromClient` | Inviati dalla cliente | Inviati dal cliente | LANG-01 |
| `clientRecord.documents.fromClient.note` | La scheda è tua da consultare e aggiornare. Non dipende mai dalla registrazione o da un'autorizzazione della cliente. | La scheda è tua da consultare e aggiornare. Non dipende mai dalla registrazione o da un'autorizzazione del cliente. | LANG-01 |
| `clientRecord.documents.healthForm.byClient` | Inviata dalla cliente | Inviata dal cliente | LANG-01 |
| `clientRecord.documents.sharing.counts` | Con la cliente: %1$lld · Portfolio: %2$lld · Private: %3$lld | Con il cliente: %1$lld · Portfolio: %2$lld · Private: %3$lld | LANG-01 |
| `visitDetail.missing.message` | Potrebbe essere stata eliminata con i dati della cliente. Torna alla scheda. | Potrebbe essere stata eliminata con i dati del cliente. Torna alla scheda. | LANG-01 |

### fr

| Key | Before | After | Rule |
|---|---|---|---|
| `clientRecord.info.since` | Cliente depuis | Client depuis | LANG-01 |
| `appointment.moveRefused.timeTaken` | %1$@ a déjà été réservé en ligne, le rendez-vous reste donc le %2$@. Choisissez un autre horaire ou écrivez à la cliente. | %1$@ a déjà été réservé en ligne, le rendez-vous reste donc le %2$@. Choisissez un autre horaire ou écrivez au client. | LANG-01 |
| `appointment.moveRefused.refused` | Votre page de réservation n’a pas accepté le déplacement au %1$@, le rendez-vous reste donc le %2$@. Choisissez un autre horaire ou écrivez à la cliente. | Votre page de réservation n’a pas accepté le déplacement au %1$@, le rendez-vous reste donc le %2$@. Choisissez un autre horaire ou écrivez au client. | LANG-01 |
| `onlineBooking.status.noPhone` | Sans numéro de téléphone, votre page de réservation ne reconnaît pas cette cliente : cela ne s’applique que dans l’app. | Sans numéro de téléphone, votre page de réservation ne reconnaît pas ce client : cela ne s’applique que dans l’app. | LANG-01 |
| `appointment.late.chip` | Cliente en retard | Client en retard | LANG-01 |
| `treatmentFlow.missing.title` | Cliente introuvable | Client introuvable | LANG-01 |
| `clientEdit.deleteData.subtitle` | Quand une cliente demande à être oubliée | Quand un client demande à être oublié | LANG-01 |
| `bookingRequest.suggest.message` | Choisissez un horaire qui vous convient. La demande est refusée et cet horaire est réservé à la cliente pendant 3 heures. Envoyez ensuite le lien. | Choisissez un horaire qui vous convient. La demande est refusée et cet horaire est réservé au client pendant 3 heures. Envoyez ensuite le lien. | LANG-01 |

### hi

| Key | Before | After | Rule |
|---|---|---|---|
| `clientRecord.history.empty.message` | आप जो भी विज़िट दर्ज करेंगी, वह फ़ोटो और विवरण के साथ यहाँ दिखेगी। | आप जो भी विज़िट दर्ज करेंगे, वह फ़ोटो और विवरण के साथ यहाँ दिखेगी। | LANG-01 |
| `clientRecord.documents.own.private` | ये नोट और अटैचमेंट केवल आप देखती हैं। | ये नोट और अटैचमेंट केवल आप देखते हैं। | LANG-01 |
| `clientRecord.documents.sharing.consented` | फ़ोटो की हस्ताक्षरित सहमति से आप चुनी हुई फ़ोटो साझा कर सकती हैं। बस इतना ही: नोट और स्वास्थ्य निजी रहते हैं। | फ़ोटो की हस्ताक्षरित सहमति से आप चुनी हुई फ़ोटो साझा कर सकते हैं। बस इतना ही: नोट और स्वास्थ्य निजी रहते हैं। | LANG-01 |
| `visitDetail.privateField` | केवल आप देखती हैं | केवल आप देखते हैं | LANG-01 |
| `reuseVisit.intro` | नई विज़िट में क्या कॉपी करना है, चुनें। फ़ाइनल करने से पहले आप सब देख लेंगी। | नई विज़िट में क्या कॉपी करना है, चुनें। फ़ाइनल करने से पहले आप सब देख लेंगे। | LANG-01 |
| `organizePhotos.done.message` | आप इसे बंद कर सकती हैं। | आप इसे बंद कर सकते हैं। | LANG-01 |
| `bookingSettings.rules.compactHint` | क्लाइंट पहले वे समय देखती हैं जिनसे बुकिंग के लिए बहुत छोटा खाली समय नहीं बचता। सभी खाली समय एक टैप की दूरी पर रहते हैं। | क्लाइंट पहले वे समय देखते हैं जिनसे बुकिंग के लिए बहुत छोटा खाली समय नहीं बचता। सभी खाली समय एक टैप की दूरी पर रहते हैं। | LANG-01 |
| `services.timing.processingHint` | जब यह असर करता है तब आप खाली रहती हैं, जैसे रंग का चढ़ना। उस समय दूसरी क्लाइंट को देखा जा सकता है। | जब यह असर करता है तब आप खाली रहते हैं, जैसे रंग का चढ़ना। उस समय दूसरे क्लाइंट को देखा जा सकता है। | LANG-01 |

### ar

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | يفتح سجل العميلة. | يفتح سجل العميل. | LANG-01 |
| `appointment.register.message` | اكتمل الحجز. يمكن كتابة السجل الآن أو لاحقًا؛ يبقى معلّقًا في سجل العميلة. | اكتمل الحجز. يمكن كتابة السجل الآن أو لاحقًا؛ يبقى معلّقًا في سجل العميل. | LANG-01 |
| `personalization.intro` | يمكنك إعادة التسمية أو الترتيب أو الأرشفة. لا يتغير ما كُتب في السجلات ولدى العميلات. | يمكنك إعادة التسمية أو الترتيب أو الأرشفة. لا يتغير ما كُتب في السجلات ولدى العملاء. | LANG-01 |
| `clientRecord.info.since` | عميلة منذ | عميل منذ | LANG-01 |
| `clientRecord.documents.fromClient` | أرسلته العميلة | أرسله العميل | LANG-01 |
| `clientRecord.documents.fromClient.note` | السجل لك لتقرئيه وتحدّثيه. لا ينتظر أبدًا تسجيل العميلة أو موافقتها على شيء. | السجل لك للاطلاع عليه وتحديثه. لا ينتظر أبدًا تسجيل العميل أو موافقته على شيء. | LANG-01 |
| `clientRecord.documents.healthForm.byClient` | أرسلتها العميلة | أرسلها العميل | LANG-01 |
| `clientRecord.documents.sharing.counts` | مع العميلة: %1$lld · ملف الأعمال: %2$lld · خاصة: %3$lld | مع العميل: %1$lld · ملف الأعمال: %2$lld · خاصة: %3$lld | LANG-01 |

### en

| Key | Before | After | Rule |
|---|---|---|---|
| `clientRecord.documents.sharing.counts` | Shared with her: %1$lld · Portfolio: %2$lld · Private: %3$lld | Shared with the client: %1$lld · Portfolio: %2$lld · Private: %3$lld | LANG-01 |
| `clientKnowledge.allergies.footer` | Shown as a warning on her profile, before every appointment and in the export. | Shown as a warning on the client's profile, before every appointment and in the export. | LANG-01 |
| `health.forms.empty` | No health form kept yet. Use your own form at the visit, sign it with her and keep a photo or file of it here. | No health form kept yet. Use your own form at the visit, sign it with the client and keep a photo or file of it here. | LANG-01 |
| `health.forms.footnote` | Your own forms, filled in and signed with her in person. The app asks no health questions; what you keep here never leaves this iPhone. | Your own forms, filled in and signed with the client in person. The app asks no health questions; what you keep here never leaves this iPhone. | LANG-01 |
| `health.consent.empty` | No consent recorded yet. Note here what she signed with you; the paper stays with you. | No consent recorded yet. Note here what the client signed with you; the paper stays with you. | LANG-01 |
| `health.consent.footnote` | Your own record: what she signed with you, on paper. The app has no consent text and asks for no signature. | Your own record: what the client signed with you, on paper. The app has no consent text and asks for no signature. | LANG-01 |
| `consent.signed.subtitle` | She signed the paper with you | Signed on paper with you | LANG-01 |

### tr

| Key | Before | After | Rule |
|---|---|---|---|
| `onb.record.fields` | İşlem kaydı | Uygulama kaydı | LANG-01 |

### de

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.register.message` | Die Buchung ist abgeschlossen. Der Eintrag geht jetzt oder später; er bleibt in der Akte als ausstehend. | Die Buchung ist abgeschlossen. Der Eintrag kann jetzt oder später geschrieben werden; bis dahin steht er in der Akte als ausstehend. | LANG-02 |
| `more.row.recordFields` | Felder der Akte | Eintragsfelder | LANG-02 |
| `recordTemplate.title` | Felder der Akte | Eintragsfelder | LANG-02 |
| `recordTemplate.empty.message` | Die Felder deiner Akte erscheinen hier, sobald dein Arbeitsbereich bereit ist. | Deine Eintragsfelder erscheinen hier, sobald dein Arbeitsbereich bereit ist. | LANG-02 |
| `recordTemplate.error.load` | Wir konnten die Felder deiner Akte nicht lesen. Prüfe, ob dein iPhone entsperrt ist, und versuche es erneut. | Wir konnten deine Eintragsfelder nicht lesen. Prüfe, ob dein iPhone entsperrt ist, und versuche es erneut. | LANG-02 |
| `treatmentFlow.aftercare.field` | Nachsorge in der Akte | Nachsorge im Eintrag | LANG-02 |
| `treatmentFlow.aftercare.inRecord` | Bleibt in der privaten Akte dieses Termins. | Bleibt im privaten Eintrag dieses Termins. | LANG-02 |
| `treatmentFlow.aftercare.locked.title` | Diese Akte ist gesperrt | Dieser Eintrag ist gesperrt | LANG-02 |

### id

| Key | Before | After | Rule |
|---|---|---|---|
| `appointment.clientRecord.hint` | Membuka rekam klien. | Membuka berkas klien. | LANG-02 |
| `appointment.register.message` | Pemesanan selesai. Catatan bisa diisi sekarang atau nanti; tetap tertunda di rekam klien. | Pemesanan selesai. Catatan bisa diisi sekarang atau nanti; tetap tertunda di berkas klien. | LANG-02 |
| `clientRecord.documents.fromClient.note` | Rekam ini milikmu untuk dibaca dan diperbarui. Rekam tidak pernah menunggu klien mendaftar atau memberi izin. | Berkas ini milikmu untuk dibaca dan diperbarui. Berkas tidak pernah menunggu klien mendaftar atau memberi izin. | LANG-02 |
| `clientRecord.documents.sharing.private` | Tidak ada persetujuan foto yang ditandatangani: semua foto tetap pribadi. Menandatangani dokumen tidak pernah membuka bagian rekam lainnya. | Tidak ada persetujuan foto yang ditandatangani: semua foto tetap pribadi. Menandatangani dokumen tidak pernah membuka bagian berkas lainnya. | LANG-02 |
| `visitDetail.missing.message` | Mungkin sudah dihapus bersama data klien. Kembali ke rekam. | Mungkin sudah dihapus bersama data klien. Kembali ke berkas. | LANG-02 |
| `clientRecord.documents.portfolio.note` | Hanya foto yang kamu tandai satu per satu, dan hanya dengan persetujuan foto yang ditandatangani. Tidak ada isi rekam lain yang ikut. | Hanya foto yang kamu tandai satu per satu, dan hanya dengan persetujuan foto yang ditandatangani. Tidak ada isi berkas lain yang ikut. | LANG-02 |
| `clientEdit.exportData.subtitle` | PDF rekam saat salinan diminta | PDF berkas saat salinan diminta | LANG-02 |
| `onb.welcome.subtitle` | Buat janji, catat yang kamu lakukan, dan lihat riwayat, foto, serta perawatan setiap klien dalam satu rekam pribadi. | Buat janji, catat yang kamu lakukan, dan lihat riwayat, foto, serta perawatan setiap klien dalam satu berkas pribadi. | LANG-02 |

## Apply after wave 2 (362 values in files other slices are editing)
Machine-readable copy: docs/agent-notes/flow-lang-pending.json (file, key, lang, before, after, rule). Every key here is
in LANG_PENDING in scripts/check-strings.py (the app and web keys a LANG rule can see); remove each key from that set
when its value is applied. For the web files, edit web/src/i18n/<lang>.json and run the web i18n check. COPY_PENDING
keys from flow-copy2 that are also here (pt-BR prontuário, ar commands) are solved by the same new value.

### Config/Locale/strings/s10-account.json (127)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `notificationSettings.checkIns.subtitle` | pt-BR | Quando uma cliente responde como está se sentindo | Quando um cliente responde como está se sentindo | LANG-01 |
| `notificationSettings.followUps.subtitle` | pt-BR | Clientes prontas para ouvir de você | Clientes prontos para ouvir de você | LANG-01 |
| `notificationSettings.quietHours.urgent` | pt-BR | Alertas urgentes ainda passam: cliente atrasada e cancelamentos no mesmo dia. O resto espera até de manhã. | Alertas urgentes ainda passam: cliente atrasado e cancelamentos no mesmo dia. O resto espera até de manhã. | LANG-01 |
| `privacy.hideNames.subtitle` | pt-BR | As notificações dizem “Uma cliente” em vez do nome | As notificações dizem “Um cliente” em vez do nome | LANG-01 |
| `privacy.perClient` | pt-BR | Exportar ou excluir os dados de uma cliente | Exportar ou excluir os dados de um cliente | LANG-01 |
| `privacy.retention.subtitle` | pt-BR | Até você ou a cliente pedir para excluir | Até você ou o cliente pedir para excluir | LANG-01 |
| `help.topic.deleteClient.question` | pt-BR | Uma cliente pediu para excluir os dados dela. Como faço? | Um cliente pediu para excluir os próprios dados. Como faço? | LANG-01 |
| `notificationSettings.checkIns.subtitle` | pt-PT | Quando uma cliente responde como se sente | Quando um cliente responde como se sente | LANG-01 |
| `notificationSettings.followUps.subtitle` | pt-PT | Clientes prontas para ter notícias suas | Clientes prontos para ter notícias suas | LANG-01 |
| `privacy.hideNames.subtitle` | pt-PT | As notificações dizem “Uma cliente” em vez do nome | As notificações dizem “Um cliente” em vez do nome | LANG-01 |
| `privacy.perClient` | pt-PT | Exportar ou eliminar os dados de uma cliente | Exportar ou eliminar os dados de um cliente | LANG-01 |
| `help.topic.deleteClient.question` | pt-PT | Uma cliente pediu para eliminar os dados dela. Como faço? | Um cliente pediu para eliminar os próprios dados. Como faço? | LANG-01 |
| `plan.feature.records` | es | Fichas de clientas con historial de visitas y fotos | Fichas de clientes con historial de visitas y fotos | LANG-01 |
| `notificationSettings.checkIns.subtitle` | es | Cuando una clienta responde cómo se siente | Cuando un cliente responde cómo se siente | LANG-01 |
| `notificationSettings.followUps.subtitle` | es | Clientas listas para saber de ti | Clientes listos para saber de ti | LANG-01 |
| `notificationSettings.quietHours.urgent` | es | Los avisos urgentes sí llegan: una clienta que se retrasa y cancelaciones del mismo día. Lo demás espera hasta la mañana. | Los avisos urgentes sí llegan: un cliente que se retrasa y cancelaciones del mismo día. Lo demás espera hasta la mañana. | LANG-01 |
| `integrations.section.clients` | es | Clientas | Clientes | LANG-01 |
| `privacy.hideNames.subtitle` | es | Las notificaciones dicen “Una clienta” en lugar del nombre | Las notificaciones dicen “Un cliente” en lugar del nombre | LANG-01 |
| `privacy.perClient` | es | Exportar o eliminar los datos de una clienta | Exportar o eliminar los datos de un cliente | LANG-01 |
| `privacy.retention.subtitle` | es | Hasta que tú o la clienta pidáis eliminarlas | Hasta que tú o el cliente pidáis eliminarlas | LANG-01 |
| `export.include.clients` | es | Clientas | Clientes | LANG-01 |
| `export.include.photos.subtitle` | es | Fotos de antes y después, en carpetas por clienta. Hace el archivo mucho más grande. | Fotos de antes y después, en carpetas por cliente. Hace el archivo mucho más grande. | LANG-01 |
| `export.csv.client` | es | Clienta | Cliente | LANG-01 |
| `help.topic.deleteClient.question` | es | Una clienta me ha pedido eliminar sus datos. ¿Cómo lo hago? | Un cliente me ha pedido eliminar sus datos. ¿Cómo lo hago? | LANG-01 |
| `plan.feature.records` | es-MX | Fichas de clientas con historial de visitas y fotos | Fichas de clientes con historial de visitas y fotos | LANG-01 |
| `notificationSettings.checkIns.subtitle` | es-MX | Cuando una clienta responde cómo se siente | Cuando un cliente responde cómo se siente | LANG-01 |
| `notificationSettings.followUps.subtitle` | es-MX | Clientas listas para saber de ti | Clientes listos para saber de ti | LANG-01 |
| `notificationSettings.quietHours.urgent` | es-MX | Los avisos urgentes sí llegan: una clienta retrasada y cancelaciones del mismo día. Lo demás espera hasta la mañana. | Los avisos urgentes sí llegan: un cliente con retraso y cancelaciones del mismo día. Lo demás espera hasta la mañana. | LANG-01 |
| `integrations.section.clients` | es-MX | Clientas | Clientes | LANG-01 |
| `privacy.hideNames.subtitle` | es-MX | Las notificaciones dicen “Una clienta” en lugar del nombre | Las notificaciones dicen “Un cliente” en lugar del nombre | LANG-01 |
| `privacy.perClient` | es-MX | Exportar o eliminar los datos de una clienta | Exportar o eliminar los datos de un cliente | LANG-01 |
| `privacy.retention.subtitle` | es-MX | Hasta que tú o la clienta pidan eliminarlas | Hasta que tú o el cliente pidan eliminarlas | LANG-01 |
| `export.include.clients` | es-MX | Clientas | Clientes | LANG-01 |
| `export.include.photos.subtitle` | es-MX | Fotos de antes y después, en carpetas por clienta. Hace el archivo mucho más grande. | Fotos de antes y después, en carpetas por cliente. Hace el archivo mucho más grande. | LANG-01 |
| `export.csv.client` | es-MX | Clienta | Cliente | LANG-01 |
| `help.topic.deleteClient.question` | es-MX | Una clienta me pidió eliminar sus datos. ¿Cómo lo hago? | Un cliente me pidió eliminar sus datos. ¿Cómo lo hago? | LANG-01 |
| `notificationSettings.checkIns.subtitle` | it | Quando una cliente risponde come si sente | Quando un cliente risponde come si sente | LANG-01 |
| `notificationSettings.followUps.subtitle` | it | Clienti pronte a sentirti | Clienti pronti a sentirti | LANG-01 |
| `notificationSettings.quietHours.urgent` | it | Gli avvisi urgenti passano comunque: una cliente in ritardo e le cancellazioni dello stesso giorno. Il resto aspetta fino al mattino. | Gli avvisi urgenti passano comunque: un cliente in ritardo e le cancellazioni dello stesso giorno. Il resto aspetta fino al mattino. | LANG-01 |
| `privacy.hideNames.subtitle` | it | Le notifiche dicono “Una cliente” invece del nome | Le notifiche dicono “Un cliente” invece del nome | LANG-01 |
| `privacy.perClient` | it | Esporta o elimina i dati di una cliente | Esporta o elimina i dati di un cliente | LANG-01 |
| `privacy.retention.subtitle` | it | Finché tu o la cliente non chiedete di eliminarle | Finché tu o il cliente non chiedete di eliminarle | LANG-01 |
| `help.topic.whereData.question` | it | Dove sono conservate le schede delle mie clienti? | Dove sono conservate le schede dei miei clienti? | LANG-01 |
| `help.topic.deleteClient.question` | it | Una cliente mi ha chiesto di eliminare i suoi dati. Come faccio? | Un cliente mi ha chiesto di eliminare i suoi dati. Come faccio? | LANG-01 |
| `notificationSettings.followUps.subtitle` | fr | Clientes prêtes à avoir de vos nouvelles | Clients prêts à avoir de vos nouvelles | LANG-01 |
| `integrations.section.clients` | fr | Clientes | Clients | LANG-01 |
| `export.include.clients` | fr | Clientes | Clients | LANG-01 |
| `export.csv.client` | fr | Cliente | Client | LANG-01 |
| `privacy.perClient.subtitle` | pt-BR | No perfil dela, em Editar | No perfil do cliente, em Editar | LANG-01 |
| `help.topic.deleteClient.answer` | pt-BR | Abra o perfil dela, toque em Editar, depois em Exportar dados se ela quiser uma cópia, e em Excluir dados. Atendimentos, prontuário, fotos, fichas de saúde e anotações saem deste iPhone, e o servidor de agendamento também a esquece. | Abra o perfil do cliente, toque em Editar, depois em Exportar dados se ele quiser uma cópia, e em Excluir dados. Atendimentos, registros, fotos, fichas de saúde e anotações saem deste iPhone, e o servidor de agendamento também esquece essa pessoa. | LANG-02 |
| `help.topic.deleteClient.answer` | es | Abre su perfil, toca Editar, luego Exportar datos si quiere una copia, y Eliminar datos. Sus visitas, expediente, fotos, fichas de salud y notas salen de este iPhone, y el servidor de reservas también la olvida. | Abre su perfil, toca Editar, luego Exportar datos si quiere una copia, y Eliminar datos. Sus visitas, registros, fotos, fichas de salud y notas salen de este iPhone, y el servidor de reservas también olvida a esa persona. | LANG-02 |
| `help.topic.deleteClient.answer` | es-MX | Abre su perfil, toca Editar, luego Exportar datos si quiere una copia, y Eliminar datos. Sus visitas, expediente, fotos, fichas de salud y notas salen de este iPhone, y el servidor de reservas también la olvida. | Abre su perfil, toca Editar, luego Exportar datos si quiere una copia, y Eliminar datos. Sus visitas, registros, fotos, fichas de salud y notas salen de este iPhone, y el servidor de reservas también olvida a esa persona. | LANG-02 |
| `privacy.perClient.subtitle` | pt-PT | No perfil dela, em Editar | No perfil do cliente, em Editar | LANG-01 |
| `help.topic.deleteClient.answer` | pt-PT | Abra o perfil dela, toque em Editar, depois em Exportar dados se ela quiser uma cópia, e em Eliminar dados. Visitas, ficha, fotografias, fichas de saúde e notas saem deste iPhone, e o servidor de marcações também a esquece. | Abra o perfil do cliente, toque em Editar, depois em Exportar dados se ele quiser uma cópia, e em Eliminar dados. Visitas, registos, fotografias, fichas de saúde e notas saem deste iPhone, e o servidor de marcações também esquece essa pessoa. | LANG-02 |
| `export.include.records.subtitle` | it | Ogni scheda, in un foglio di calcolo e in un PDF riepilogativo | Ogni scheda trattamento, in un foglio di calcolo e in un PDF riepilogativo | LANG-02 |
| `export.pdf.counts` | it | %1$lld clienti, %2$lld appuntamenti, %3$lld schede | %1$lld clienti, %2$lld appuntamenti, %3$lld schede trattamento | LANG-01 |
| `account.delete.offer.message` | fr | Cela supprime définitivement votre espace de travail, vos clients, vos fiches et vos photos de cet iPhone et de Bello Hub. Exportez-les d’abord si vous avez besoin d’une copie. | Cela supprime définitivement votre espace de travail, vos clients, vos dossiers et vos photos de cet iPhone et de Bello Hub. Exportez-les d’abord si vous avez besoin d’une copie. | LANG-02 |
| `account.delete.confirm.message` | fr | Votre compte, vos clients et toutes les fiches disparaîtront. Rien n’est supprimé avant que vous touchiez le bouton ci-dessous. | Votre compte, vos clients et tous les dossiers disparaîtront. Rien n’est supprimé avant que vous touchiez le bouton ci-dessous. | LANG-02 |
| `account.delete.done.server` | fr | Votre espace de travail, vos clients et vos fiches ont été supprimés de cet iPhone et de Bello Hub. | Votre espace de travail, vos clients et vos dossiers ont été supprimés de cet iPhone et de Bello Hub. | LANG-02 |
| `account.delete.done.deviceOnly` | fr | Vos clients et vos fiches ont été supprimés de cet iPhone. La partie réservation de votre compte est fermée par notre équipe peu après. | Vos clients et vos dossiers ont été supprimés de cet iPhone. La partie réservation de votre compte est fermée par notre équipe peu après. | LANG-02 |
| `plan.status.none.subtitle` | fr | Vos 10 premières fiches clients sont gratuites. Un abonnement supprime la limite. | Vos 10 premiers dossiers clients sont gratuits. Un abonnement supprime la limite. | LANG-02 |
| `privacy.where.icloud.subtitle` | fr | Bello Hub n’y garde aucune copie ; seule la clé de vos fiches est dans le trousseau iCloud | Bello Hub n’y garde aucune copie ; seule la clé de vos dossiers est dans le trousseau iCloud | LANG-02 |
| `privacy.retention` | fr | Durée de conservation des fiches | Durée de conservation des dossiers | LANG-02 |
| `recoveryKey.subtitle` | fr | Vous n’avez rien à faire. La clé de vos fiches est gardée dans le trousseau iCloud : quand vous restaurez ou transférez votre iPhone vers un nouveau avec le même identifiant Apple, vos fiches s’ouvrent seules. Ces 12 mots sont une copie en plus, pour le cas où le trousseau iCloud est désactivé ou si vous changez d’identifiant Apple. | Vous n’avez rien à faire. La clé de vos dossiers est gardée dans le trousseau iCloud : quand vous restaurez ou transférez votre iPhone vers un nouveau avec le même identifiant Apple, vos dossiers s’ouvrent seuls. Ces 12 mots sont une copie en plus, pour le cas où le trousseau iCloud est désactivé ou si vous changez d’identifiant Apple. | LANG-02 |
| `help.topic.whereData.question` | fr | Où sont conservées les fiches de mes clients ? | Où sont conservés les dossiers de mes clients ? | LANG-02 |
| `help.topic.recoveryKey.answer` | fr | Une copie en plus, facultative, de la clé de vos fiches. Au quotidien, vous n’en avez jamais besoin : la clé est gardée dans le trousseau iCloud, donc quand vous restaurez ou transférez votre iPhone vers un nouveau avec le même identifiant Apple, vos fiches s’ouvrent seules. Elle ne sert que si le trousseau iCloud est désactivé ou si vous changez d’identifiant Apple. Elle se trouve dans Confidentialité et sécurité, sous Avancé. | Une copie en plus, facultative, de la clé de vos dossiers. Au quotidien, vous n’en avez jamais besoin : la clé est gardée dans le trousseau iCloud, donc quand vous restaurez ou transférez votre iPhone vers un nouveau avec le même identifiant Apple, vos dossiers s’ouvrent seuls. Elle ne sert que si le trousseau iCloud est désactivé ou si vous changez d’identifiant Apple. Elle se trouve dans Confidentialité et sécurité, sous Avancé. | LANG-02 |
| `help.topic.freeRegistrations.question` | fr | Que sont les 10 fiches gratuites ? | Que sont les 10 dossiers gratuits ? | LANG-02 |
| `help.topic.whereData.answer` | fr | Sur cet iPhone, scellées pour n’être lisibles que par vous. Bello Hub n’en garde aucune copie dans iCloud : elles passent sur un nouvel iPhone avec la sauvegarde ou le transfert de votre iPhone, et la clé qui les ouvre est gardée dans le trousseau iCloud. Vous pouvez tout exporter quand vous voulez. Les serveurs Bello Hub ne gardent que les réservations. | Sur cet iPhone, scellés pour n’être lisibles que par vous. Bello Hub n’en garde aucune copie dans iCloud : ils passent sur un nouvel iPhone avec la sauvegarde ou le transfert de votre iPhone, et la clé qui les ouvre est gardée dans le trousseau iCloud. Vous pouvez tout exporter quand vous voulez. Les serveurs Bello Hub ne gardent que les réservations. | LANG-01 |
| `account.signOut.subtitle` | hi | आप कभी भी फिर से साइन इन कर सकती हैं | आप कभी भी फिर से साइन इन कर सकते हैं | LANG-01 |
| `languageRegion.section.currency.subtitle` | hi | क़ीमतें सिर्फ़ दिखाई जाती हैं। ऐप में कुछ भी शुल्क नहीं लिया जाता। क्लाइंट आपकी मुद्रा अपनी भाषा के अंक-लेखन में देखती हैं। | क़ीमतें सिर्फ़ दिखाई जाती हैं। ऐप में कुछ भी शुल्क नहीं लिया जाता। क्लाइंट आपकी मुद्रा अपनी भाषा के अंक-लेखन में देखते हैं। | LANG-01 |
| `languageRegion.clientTerm` | hi | आपकी क्लाइंट कहलाती हैं | आपके क्लाइंट कहलाते हैं | LANG-01 |
| `languageRegion.section.pageLanguages.subtitle` | hi | क्लाइंट आपके पेज पर इनमें से एक चुनती हैं। आपकी अपनी भाषा हमेशा चालू रहती है। | क्लाइंट आपके पेज पर इनमें से एक चुनते हैं। आपकी अपनी भाषा हमेशा चालू रहती है। | LANG-01 |
| `notificationSettings.permission.ask.message` | hi | आपका iPhone एक बार पूछता है। बाद में सेटिंग्स में बदल सकती हैं। | आपका iPhone एक बार पूछता है। बाद में सेटिंग्स में बदल सकते हैं। | LANG-01 |
| `integrations.subtitle` | hi | जो टूल आप पहले से इस्तेमाल करती हैं उन्हें जोड़ें। | जो टूल आप पहले से इस्तेमाल करते हैं उन्हें जोड़ें। | LANG-01 |
| `privacy.clientData.note` | hi | क्लाइंट कभी भी अपने डेटा की कॉपी या उसे हटाने की माँग कर सकती हैं। उनके रिकॉर्ड में कौन है, यह आप तय करती हैं। | क्लाइंट कभी भी अपने डेटा की कॉपी या उसे हटाने की माँग कर सकते हैं। उनके रिकॉर्ड में कौन है, यह आप तय करते हैं। | LANG-01 |
| `help.topic.freeRegistrations.answer` | hi | आपकी पहली 10 क्लाइंट मुफ़्त हैं, चाहे वे कैसे भी जोड़ी जाएँ। हटाई गई क्लाइंट भी गिनी जाती हैं। उसके बाद प्लान सीमा हटा देता है; जो आपके पास पहले से है वह कभी लॉक नहीं होता। | आपके पहले 10 क्लाइंट मुफ़्त हैं, चाहे वे कैसे भी जोड़े जाएँ। हटाए गए क्लाइंट भी गिने जाते हैं। उसके बाद प्लान सीमा हटा देता है; जो आपके पास पहले से है वह कभी लॉक नहीं होता। | LANG-01 |
| `help.topic.bookingLink.question` | hi | क्लाइंट मेरे साथ बुकिंग कैसे करती हैं? | क्लाइंट मेरे साथ बुकिंग कैसे करते हैं? | LANG-01 |
| `help.topic.bookingLink.answer` | hi | अधिक, बुकिंग पेज से अपना बुकिंग लिंक या QR कोड साझा करें। क्लाइंट सेवा और समय चुनती हैं; नई बुकिंग आपके कैलेंडर में दिखती हैं। | और में बुकिंग पेज से अपना बुकिंग लिंक या QR कोड साझा करें। क्लाइंट सेवा और समय चुनते हैं; नई बुकिंग आपके कैलेंडर में दिखती हैं। | LANG-01 |
| `help.topic.export.question` | hi | क्या मैं अपना डेटा कहीं और ले जा सकती हूँ? | क्या मेरा डेटा कहीं और ले जाया जा सकता है? | LANG-01 |
| `account.delete.subtitle` | ar | يزيل مساحة عملك وجميع بيانات العميلات | يزيل مساحة عملك وجميع بيانات العملاء | LANG-01 |
| `account.delete.offer.message` | ar | يؤدي هذا إلى إزالة مساحة عملك وعميلاتك وسجلاتك وصورك نهائيًا من هذا iPhone ومن Bello Hub. صدّريها أولًا إذا كنتِ بحاجة إلى نسخة. | يؤدي هذا إلى إزالة مساحة عملك وعملائك وسجلاتك وصورك نهائيًا من هذا iPhone ومن Bello Hub. يُرجى التصدير أولًا عند الحاجة إلى نسخة. | LANG-01 |
| `account.delete.confirm.message` | ar | سيختفي حسابك وعميلاتك وكل السجلات. لا يُحذف أي شيء قبل أن تضغطي على الزر أدناه. | سيختفي حسابك وعملاؤك وكل السجلات. لا يُحذف أي شيء قبل الضغط على الزر أدناه. | LANG-01 |
| `account.delete.done.server` | ar | تمت إزالة مساحة عملك وعميلاتك وسجلاتك من هذا iPhone ومن Bello Hub. | تمت إزالة مساحة عملك وعملائك وسجلاتك من هذا iPhone ومن Bello Hub. | LANG-01 |
| `account.delete.done.deviceOnly` | ar | تمت إزالة عميلاتك وسجلاتك من هذا iPhone. يغلق فريقنا جانب الحجز في حسابك بعد ذلك بوقت قصير. | تمت إزالة عملائك وسجلاتك من هذا iPhone. يغلق فريقنا جانب الحجز في حسابك بعد ذلك بوقت قصير. | LANG-01 |
| `languageRegion.subtitle` | ar | كيف تُقرأ التطبيق وصفحة الحجز ورسائلك إلى العميلات. | كيف يظهر التطبيق وصفحة الحجز ورسائلك إلى العملاء. | LANG-01 |
| `languageRegion.section.language.subtitle` | ar | تقرأ العميلات رسائلك وصفحتك بهذه اللغة. تُختار لغة التطبيق نفسه في الأعلى. | يقرأ العملاء رسائلك وصفحتك بهذه اللغة. تُختار لغة التطبيق نفسه في الأعلى. | LANG-01 |
| `languageRegion.section.currency.subtitle` | ar | تُعرض الأسعار فقط. لا يُحصَّل أي مبلغ في التطبيق. ترى العميلات عملتك مكتوبة بطريقة كتابة الأرقام في لغتهن. | تُعرض الأسعار فقط. لا يُحصَّل أي مبلغ في التطبيق. يرى العملاء عملتك مكتوبة بطريقة كتابة الأرقام في لغتهم. | LANG-01 |
| `languageRegion.section.messages` | ar | رسائل إلى عميلاتك | رسائل إلى عملائك | LANG-01 |
| `languageRegion.clientTerm` | ar | تُسمّى عميلاتك | يُسمّى عملاؤك | LANG-01 |
| `languageRegion.section.pageLanguages.subtitle` | ar | تختار العميلات واحدة منها في صفحتك. لغتك دائمًا مفعّلة. | يختار العملاء واحدة منها في صفحتك. لغتك دائمًا مفعّلة. | LANG-01 |
| `plan.subtitle` | ar | هذا اشتراكك في Bello Hub. وهو منفصل عن أي مبلغ تتقاضينه من عميلاتك. | هذا اشتراكك في Bello Hub. وهو منفصل عمّا يدفعه عملاؤك مقابل خدماتك. | LANG-01 |
| `plan.status.none.subtitle` | ar | أول 10 تسجيلات عميلات مجانية. الخطة تزيل هذا الحد. | أول 10 تسجيلات عملاء مجانية. الخطة تزيل هذا الحد. | LANG-01 |
| `plan.feature.records` | ar | سجلات العميلات مع سجل الزيارات والصور | سجلات العملاء مع سجل الزيارات والصور | LANG-01 |
| `notificationSettings.subtitle` | ar | اختاري ما يصل إليكِ وما يصل إلى عميلاتك. | اختيار ما يصلك وما يصل إلى عملائك. | LANG-01 |
| `notificationSettings.permission.denied.message` | ar | فعّليها من الإعدادات لتلقي تنبيهات الحجوزات والعميلات. | يمكن تفعيلها من الإعدادات لتلقي تنبيهات الحجوزات والعملاء. | LANG-01 |
| `notificationSettings.checkIns` | ar | تسجيلات حضور العميلات | تسجيلات حضور العملاء | LANG-01 |
| `notificationSettings.checkIns.subtitle` | ar | عندما تجيب العميلة عن شعورها | عندما يجيب العميل عن شعوره | LANG-01 |
| `notificationSettings.followUps.subtitle` | ar | عميلات جاهزات لسماع أخبارك | عملاء جاهزون لسماع أخبارك | LANG-01 |
| `notificationSettings.birthdays` | ar | أعياد ميلاد العميلات | أعياد ميلاد العملاء | LANG-01 |
| `notificationSettings.quietHours.urgent` | ar | تصل التنبيهات العاجلة رغم ذلك: عميلة متأخرة وإلغاءات في اليوم نفسه. كل ما عدا ذلك ينتظر حتى الصباح. | تصل التنبيهات العاجلة رغم ذلك: عميل متأخر وإلغاءات في اليوم نفسه. كل ما عدا ذلك ينتظر حتى الصباح. | LANG-01 |
| `notificationSettings.section.forClients` | ar | لعميلاتك | لعملائك | LANG-01 |
| `notificationSettings.reminders` | ar | تذكيرات تُرسل إلى العميلات | تذكيرات تُرسل إلى العملاء | LANG-01 |
| `integrations.section.clients` | ar | العميلات | العملاء | LANG-01 |
| `privacy.subtitle` | ar | بيانات العميلات حساسة. تُبقيها هذه الإعدادات ملكًا لك. | بيانات العملاء حساسة. تُبقيها هذه الإعدادات ملكًا لك. | LANG-01 |
| `privacy.where.analytics.subtitle` | ar | لا تقرأ أدوات التحليلات أو الإعلانات بيانات عميلاتك | لا تقرأ أدوات التحليلات أو الإعلانات بيانات عملائك | LANG-01 |
| `privacy.hideNames.subtitle` | ar | تقول الإشعارات «عميلة» بدلًا من الاسم | تقول الإشعارات «عميل» بدلًا من الاسم | LANG-01 |
| `privacy.section.clientData` | ar | بيانات العميلات | بيانات العملاء | LANG-01 |
| `privacy.perClient` | ar | تصدير بيانات عميلة واحدة أو حذفها | تصدير بيانات عميل واحد أو حذفها | LANG-01 |
| `privacy.retention.subtitle` | ar | حتى تطلبي أنتِ أو العميلة الحذف | حتى يُطلب الحذف منك أو من العميل | LANG-01 |
| `privacy.clientData.note` | ar | يمكن للعميلات طلب نسخة من بياناتهن أو حذفها في أي وقت. أنتِ تقررين من يظهر في سجلهن. | يمكن للعملاء طلب نسخة من بياناتهم أو حذفها في أي وقت. ويعود إليك تحديد من يظهر في كل سجل. | LANG-01 |
| `export.include.clients` | ar | العميلات | العملاء | LANG-01 |
| `export.include.photos.subtitle` | ar | صور قبل وبعد، في مجلدات لكل عميلة. يجعل الملف أكبر بكثير. | صور قبل وبعد، في مجلدات لكل عميل. يجعل الملف أكبر بكثير. | LANG-01 |
| `export.footer` | ar | تبقى بيانات عميلاتك خاصة بك وحدك. | تبقى بيانات عملائك خاصة بك وحدك. | LANG-01 |
| `export.csv.client` | ar | العميلة | العميل | LANG-01 |
| `export.pdf.counts` | ar | %1$lld عميلات، %2$lld مواعيد، %3$lld سجلات | العملاء: %1$lld، المواعيد: %2$lld، السجلات: %3$lld | LANG-01 |
| `help.topic.whereData.question` | ar | أين تُحفظ سجلات عميلاتي؟ | أين تُحفظ سجلات عملائي؟ | LANG-01 |
| `help.topic.freeRegistrations.answer` | ar | أول 10 عميلات مجانيات مهما كانت طريقة إضافتهن. تُحتسب العميلات المحذوفات أيضًا. بعد ذلك تزيل الخطة الحد؛ ولا يُقفل أي شيء لديك بالفعل. | أول 10 عملاء مجانيون مهما كانت طريقة إضافتهم. يُحتسب العملاء المحذوفون أيضًا. بعد ذلك تزيل الخطة الحد؛ ولا يُقفل أي شيء لديك بالفعل. | LANG-01 |
| `help.topic.bookingLink.question` | ar | كيف تحجز العميلات معي؟ | كيف يحجز العملاء معي؟ | LANG-01 |
| `help.topic.bookingLink.answer` | ar | شاركي رابط الحجز أو رمز QR من «المزيد» ثم «صفحة الحجز». تختار العميلات خدمة ووقتًا؛ وتظهر الحجوزات الجديدة في تقويمك. | يمكن مشاركة رابط الحجز أو رمز QR من «المزيد» ثم «صفحة الحجز». يختار العملاء خدمة ووقتًا؛ وتظهر الحجوزات الجديدة في تقويمك. | LANG-01 |
| `help.topic.deleteClient.question` | ar | طلبت مني عميلة حذف بياناتها. كيف أفعل ذلك؟ | طلب مني عميل حذف بياناته. كيف أفعل ذلك؟ | LANG-01 |
| `notificationSettings.checkIns.subtitle` | en | When a client answers how she feels | When a client answers how they feel | LANG-01 |
| `privacy.perClient.subtitle` | en | From her profile, under Edit | From the client's profile, under Edit | LANG-01 |
| `help.topic.deleteClient.question` | en | A client asked me to delete her data. How? | A client asked me to delete their data. How? | LANG-01 |
| `help.topic.deleteClient.answer` | en | Open her profile, tap Edit, then Export data if she wants a copy, and Delete data. Her visits, record, photos, health forms and notes leave this iPhone, and the booking server forgets her too. | Open their profile, tap Edit, then Export data if they want a copy, and Delete data. Their visits, record, photos, health forms and notes leave this iPhone, and the booking server forgets them too. | LANG-01 |
| `export.include.records.subtitle` | de | Jede Akte als Tabelle und als Übersichts-PDF | Jeder Eintrag als Tabelle und als Übersichts-PDF | LANG-02 |
| `plan.feature.records` | id | Rekam klien dengan riwayat kunjungan dan foto | Berkas klien dengan riwayat kunjungan dan foto | LANG-02 |
| `help.topic.deleteClient.answer` | id | Buka profilnya, ketuk Edit, lalu Ekspor data jika ia ingin salinan, dan Hapus data. Kunjungan, rekam, foto, formulir kesehatan, dan catatannya dihapus dari iPhone ini, dan server pemesanan juga melupakannya. | Buka profilnya, ketuk Edit, lalu Ekspor data jika ia ingin salinan, dan Hapus data. Kunjungan, berkas, foto, formulir kesehatan, dan catatannya dihapus dari iPhone ini, dan server pemesanan juga melupakannya. | LANG-02 |

### Config/Locale/strings/s7-record.json (170)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `aiSettings.cloud.detail` | pt-BR | Só se este iPhone não conseguir sozinho. Pergunta à cliente antes e não guarda nada. | Só se este iPhone não conseguir sozinho. Pergunta ao cliente antes e não guarda nada. | LANG-01 |
| `recordHistory.missing.title` | pt-BR | Esta cliente não está mais aqui | Este cliente não está mais aqui | LANG-01 |
| `recordHistory.empty.message` | pt-BR | Os atendimentos que você registrar para esta cliente aparecem aqui, com o histórico de edição. | Os atendimentos que você registrar para este cliente aparecem aqui, com o histórico de edição. | LANG-01 |
| `recordHistory.photos.private` | pt-BR | As fotos são privadas. Só você as vê, a menos que a cliente tenha consentido em compartilhar. | As fotos são privadas. Só você as vê, a menos que o cliente tenha consentido em compartilhar. | LANG-01 |
| `recordHistory.photo.noConsent` | pt-BR | Compartilhar exige o consentimento de fotos assinado pela cliente. Até lá, as fotos ficam privadas. | Compartilhar exige o consentimento de fotos assinado pelo cliente. Até lá, as fotos ficam privadas. | LANG-01 |
| `incident.intro` | pt-BR | Faça uma anotação clara e neutra do que a cliente relatou ou você viu. | Faça uma anotação clara e neutra do que o cliente relatou ou você viu. | LANG-01 |
| `incident.followUp` | pt-BR | Acompanhar a cliente | Acompanhar o cliente | LANG-01 |
| `incident.error.load` | pt-BR | Não foi possível abrir esta cliente. Tente de novo. | Não foi possível abrir este cliente. Tente de novo. | LANG-01 |
| `incident.action.advisedClient` | pt-BR | Orientei a cliente | Orientei o cliente | LANG-01 |
| `exportRecord.intro` | pt-BR | Um PDF do prontuário da cliente para guardar ou compartilhar. | Um PDF da ficha do cliente para guardar ou compartilhar. | LANG-01 |
| `exportRecord.audience.client` | pt-BR | A cliente | O cliente | LANG-01 |
| `exportRecord.audience.clientHint` | pt-BR | A cópia da cliente nunca inclui suas notas internas. | A cópia do cliente nunca inclui suas notas internas. | LANG-01 |
| `exportRecord.photos.detail` | pt-BR | Privadas por padrão. A cópia da cliente leva só as fotos compartilhadas. | Privadas por padrão. A cópia do cliente leva só as fotos compartilhadas. | LANG-01 |
| `exportRecord.notes.clientCopy` | pt-BR | Nunca na cópia da cliente | Nunca na cópia do cliente | LANG-01 |
| `exportRecord.footer` | pt-BR | Compartilhe só com a cliente ou com um profissional de saúde que ela autorizar. | Compartilhe só com o cliente ou com um profissional de saúde que ele autorizar. | LANG-01 |
| `exportRecord.error.load` | pt-BR | Não foi possível abrir esta cliente. Tente de novo. | Não foi possível abrir este cliente. Tente de novo. | LANG-01 |
| `exportRecord.doc.title` | pt-BR | %@ · Prontuário da cliente | %@ · Ficha do cliente | LANG-01 |
| `aiSettings.cloud.detail` | pt-PT | Só se este iPhone não o conseguir fazer sozinho. Pergunta primeiro à cliente e não guarda nada. | Só se este iPhone não o conseguir fazer sozinho. Pergunta primeiro ao cliente e não guarda nada. | LANG-01 |
| `recordHistory.missing.title` | pt-PT | Esta cliente já não está aqui | Este cliente já não está aqui | LANG-01 |
| `recordHistory.empty.message` | pt-PT | Os atendimentos que registar para esta cliente aparecem aqui, com o histórico de edições. | Os atendimentos que registar para este cliente aparecem aqui, com o histórico de edições. | LANG-01 |
| `recordHistory.photo.noConsent` | pt-PT | Partilhar exige o consentimento de fotografias assinado pela cliente. Até lá, as fotografias ficam privadas. | Partilhar exige o consentimento de fotografias assinado pelo cliente. Até lá, as fotografias ficam privadas. | LANG-01 |
| `incident.intro` | pt-PT | Faça uma nota clara e neutra do que a cliente relatou ou do que viu. | Faça uma nota clara e neutra do que o cliente relatou ou do que viu. | LANG-01 |
| `incident.followUp` | pt-PT | Acompanhar a cliente | Acompanhar o cliente | LANG-01 |
| `incident.followUp.detail` | pt-PT | Lembra-a de falar com a cliente amanhã | Lembrete para falar com o cliente amanhã | LANG-01 |
| `incident.error.load` | pt-PT | Não foi possível abrir esta cliente. Tente novamente. | Não foi possível abrir este cliente. Tente novamente. | LANG-01 |
| `incident.action.advisedClient` | pt-PT | Aconselhei a cliente | Aconselhei o cliente | LANG-01 |
| `exportRecord.intro` | pt-PT | Um PDF da ficha da cliente para guardar ou partilhar. | Um PDF da ficha do cliente para guardar ou partilhar. | LANG-01 |
| `exportRecord.audience.client` | pt-PT | A cliente | O cliente | LANG-01 |
| `exportRecord.audience.clientHint` | pt-PT | A cópia da cliente nunca inclui as suas notas internas. | A cópia do cliente nunca inclui as suas notas internas. | LANG-01 |
| `exportRecord.photos.detail` | pt-PT | Privadas por predefinição. A cópia da cliente leva só as fotografias partilhadas. | Privadas por predefinição. A cópia do cliente leva só as fotografias partilhadas. | LANG-01 |
| `exportRecord.notes.clientCopy` | pt-PT | Nunca na cópia da cliente | Nunca na cópia do cliente | LANG-01 |
| `exportRecord.footer` | pt-PT | Partilhe só com a cliente ou com um profissional de saúde que ela autorize. | Partilhe só com o cliente ou com um profissional de saúde que o cliente autorize. | LANG-01 |
| `exportRecord.error.load` | pt-PT | Não foi possível abrir esta cliente. Tente novamente. | Não foi possível abrir este cliente. Tente novamente. | LANG-01 |
| `exportRecord.doc.title` | pt-PT | %@ · Ficha da cliente | %@ · Ficha do cliente | LANG-01 |
| `aiSettings.cloud.detail` | es | Solo si este iPhone no puede hacerlo por sí mismo. Pregunta primero a la clienta y no guarda nada. | Solo si este iPhone no puede hacerlo por sí mismo. Pregunta primero al cliente y no guarda nada. | LANG-01 |
| `recordHistory.missing.title` | es | Esta clienta ya no está aquí | Este cliente ya no está aquí | LANG-01 |
| `recordHistory.empty.message` | es | Los tratamientos que registres para esta clienta aparecen aquí, con su historial de cambios. | Los tratamientos que registres para este cliente aparecen aquí, con su historial de cambios. | LANG-01 |
| `recordHistory.photos.private` | es | Las fotos son privadas. Solo tú las ves, salvo que la clienta haya consentido compartirlas. | Las fotos son privadas. Solo tú las ves, salvo que el cliente haya consentido compartirlas. | LANG-01 |
| `recordHistory.photo.noConsent` | es | Compartir requiere el consentimiento de fotos firmado por la clienta. Hasta entonces, las fotos son privadas. | Compartir requiere el consentimiento de fotos firmado por el cliente. Hasta entonces, las fotos son privadas. | LANG-01 |
| `incident.intro` | es | Haz una nota clara y neutral de lo que la clienta reportó o viste. | Haz una nota clara y neutral de lo que el cliente reportó o viste. | LANG-01 |
| `incident.client` | es | Clienta | Cliente | LANG-01 |
| `incident.followUp` | es | Dar seguimiento a la clienta | Dar seguimiento al cliente | LANG-01 |
| `incident.error.load` | es | No pudimos abrir a esta clienta. Inténtalo de nuevo. | No pudimos abrir los datos de este cliente. Inténtalo de nuevo. | LANG-01 |
| `incident.action.advisedClient` | es | Orienté a la clienta | Orienté al cliente | LANG-01 |
| `exportRecord.intro` | es | Un PDF del expediente de la clienta para guardar o compartir. | Un PDF de la ficha del cliente para guardar o compartir. | LANG-01 |
| `exportRecord.audience.client` | es | La clienta | El cliente | LANG-01 |
| `exportRecord.audience.clientHint` | es | La copia de la clienta nunca incluye tus notas internas. | La copia del cliente nunca incluye tus notas internas. | LANG-01 |
| `exportRecord.photos.detail` | es | Privadas por defecto. La copia de la clienta lleva solo las fotos compartidas. | Privadas por defecto. La copia del cliente lleva solo las fotos compartidas. | LANG-01 |
| `exportRecord.notes.clientCopy` | es | Nunca en la copia de la clienta | Nunca en la copia del cliente | LANG-01 |
| `exportRecord.footer` | es | Comparte solo con la clienta o con un profesional de salud que ella autorice. | Comparte solo con el cliente o con un profesional de salud que el cliente autorice. | LANG-01 |
| `exportRecord.error.load` | es | No pudimos abrir a esta clienta. Inténtalo de nuevo. | No pudimos abrir los datos de este cliente. Inténtalo de nuevo. | LANG-01 |
| `exportRecord.doc.title` | es | %@ · Expediente de la clienta | %@ · Ficha del cliente | LANG-01 |
| `aiSettings.cloud.detail` | es-MX | Solo si este iPhone no puede hacerlo por sí mismo. Pregunta primero a la clienta y no guarda nada. | Solo si este iPhone no puede hacerlo por sí mismo. Pregunta primero al cliente y no guarda nada. | LANG-01 |
| `recordHistory.missing.title` | es-MX | Esta clienta ya no está aquí | Este cliente ya no está aquí | LANG-01 |
| `recordHistory.empty.message` | es-MX | Los tratamientos que registres para esta clienta aparecen aquí, con su historial de cambios. | Los tratamientos que registres para este cliente aparecen aquí, con su historial de cambios. | LANG-01 |
| `recordHistory.photos.private` | es-MX | Las fotos son privadas. Solo tú las ves, salvo que la clienta haya consentido compartirlas. | Las fotos son privadas. Solo tú las ves, salvo que el cliente haya consentido compartirlas. | LANG-01 |
| `recordHistory.photo.noConsent` | es-MX | Compartir requiere el consentimiento de fotos firmado por la clienta. Hasta entonces, las fotos son privadas. | Compartir requiere el consentimiento de fotos firmado por el cliente. Hasta entonces, las fotos son privadas. | LANG-01 |
| `incident.intro` | es-MX | Haz una nota clara y neutral de lo que la clienta reportó o viste. | Haz una nota clara y neutral de lo que el cliente reportó o viste. | LANG-01 |
| `incident.client` | es-MX | Clienta | Cliente | LANG-01 |
| `incident.followUp` | es-MX | Dar seguimiento a la clienta | Dar seguimiento al cliente | LANG-01 |
| `incident.error.load` | es-MX | No pudimos abrir a esta clienta. Inténtalo de nuevo. | No pudimos abrir los datos de este cliente. Inténtalo de nuevo. | LANG-01 |
| `incident.action.advisedClient` | es-MX | Orienté a la clienta | Orienté al cliente | LANG-01 |
| `exportRecord.intro` | es-MX | Un PDF del expediente de la clienta para guardar o compartir. | Un PDF de la ficha del cliente para guardar o compartir. | LANG-01 |
| `exportRecord.audience.client` | es-MX | La clienta | El cliente | LANG-01 |
| `exportRecord.audience.clientHint` | es-MX | La copia de la clienta nunca incluye tus notas internas. | La copia del cliente nunca incluye tus notas internas. | LANG-01 |
| `exportRecord.photos.detail` | es-MX | Privadas por defecto. La copia de la clienta lleva solo las fotos compartidas. | Privadas por defecto. La copia del cliente lleva solo las fotos compartidas. | LANG-01 |
| `exportRecord.notes.clientCopy` | es-MX | Nunca en la copia de la clienta | Nunca en la copia del cliente | LANG-01 |
| `exportRecord.footer` | es-MX | Comparte solo con la clienta o con un profesional de salud que ella autorice. | Comparte solo con el cliente o con un profesional de salud que el cliente autorice. | LANG-01 |
| `exportRecord.error.load` | es-MX | No pudimos abrir a esta clienta. Inténtalo de nuevo. | No pudimos abrir los datos de este cliente. Inténtalo de nuevo. | LANG-01 |
| `exportRecord.doc.title` | es-MX | %@ · Expediente de la clienta | %@ · Ficha del cliente | LANG-01 |
| `aiSettings.cloud.detail` | it | Solo se questo iPhone non riesce da solo. Chiede prima alla cliente e non conserva nulla. | Solo se questo iPhone non riesce da solo. Chiede prima al cliente e non conserva nulla. | LANG-01 |
| `recordHistory.missing.title` | it | Questa cliente non c'è più | Questo cliente non c'è più | LANG-01 |
| `recordHistory.empty.message` | it | I trattamenti che registri per questa cliente compaiono qui, con la cronologia delle modifiche. | I trattamenti che registri per questo cliente compaiono qui, con la cronologia delle modifiche. | LANG-01 |
| `recordHistory.photos.private` | it | Le foto sono private. Le vedi solo tu, a meno che la cliente non abbia acconsentito alla condivisione. | Le foto sono private. Le vedi solo tu, a meno che il cliente non abbia acconsentito alla condivisione. | LANG-01 |
| `recordHistory.photo.noConsent` | it | Condividere richiede il consenso foto firmato dalla cliente. Fino ad allora le foto restano private. | Condividere richiede il consenso foto firmato dal cliente. Fino ad allora le foto restano private. | LANG-01 |
| `incident.intro` | it | Scrivi una nota chiara e neutra di ciò che la cliente ha riferito o hai visto. | Scrivi una nota chiara e neutra di ciò che il cliente ha riferito o hai visto. | LANG-01 |
| `incident.followUp` | it | Ricontattare la cliente | Ricontattare il cliente | LANG-01 |
| `incident.error.load` | it | Non siamo riusciti ad aprire questa cliente. Riprova. | Non siamo riusciti ad aprire i dati di questo cliente. Riprova. | LANG-01 |
| `incident.action.advisedClient` | it | Ho consigliato la cliente | Ho consigliato il cliente | LANG-01 |
| `exportRecord.intro` | it | Un PDF della scheda della cliente da conservare o condividere. | Un PDF della scheda del cliente da conservare o condividere. | LANG-01 |
| `exportRecord.audience.client` | it | La cliente | Il cliente | LANG-01 |
| `exportRecord.audience.clientHint` | it | La copia della cliente non include mai le tue note interne. | La copia del cliente non include mai le tue note interne. | LANG-01 |
| `exportRecord.photos.detail` | it | Private per impostazione predefinita. La copia della cliente ha solo le foto condivise. | Private per impostazione predefinita. La copia del cliente ha solo le foto condivise. | LANG-01 |
| `exportRecord.notes.clientCopy` | it | Mai nella copia della cliente | Mai nella copia del cliente | LANG-01 |
| `exportRecord.footer` | it | Condividi solo con la cliente o con un professionista sanitario da lei autorizzato. | Condividi solo con il cliente o con un professionista sanitario autorizzato dal cliente. | LANG-01 |
| `exportRecord.error.load` | it | Non siamo riusciti ad aprire questa cliente. Riprova. | Non siamo riusciti ad aprire i dati di questo cliente. Riprova. | LANG-01 |
| `exportRecord.doc.title` | it | %@ · Scheda della cliente | %@ · Scheda del cliente | LANG-01 |
| `incident.client` | fr | Cliente | Client | LANG-01 |
| `incident.action.advisedClient` | fr | Cliente conseillée | Client conseillé | LANG-01 |
| `recordHistory.missing.message` | pt-BR | Ela pode ter sido apagada. Volte para a lista. | Este cliente pode ter sido excluído. Volte para a lista. | LANG-01 |
| `incident.followUp.detail` | pt-BR | Lembra você de falar com ela amanhã | Lembra você de falar com o cliente amanhã | LANG-01 |
| `exportRecord.audience.doctorHint` | pt-BR | Para um profissional de saúde que ela autorizar. Escolha com cuidado o que incluir. | Para um profissional de saúde que o cliente autorizar. Escolha com cuidado o que incluir. | LANG-01 |
| `exportRecord.audience.doctorHint` | es | Para un profesional de salud que ella autorice. Elige con cuidado qué incluir. | Para un profesional de salud que el cliente autorice. Elige con cuidado qué incluir. | LANG-01 |
| `clientProfile.record.title` | es | Expediente | Ficha | LANG-01 |
| `clientProfile.record.export` | es | Exportar expediente | Exportar ficha | LANG-01 |
| `recordHistory.title` | es | Historial del expediente | Historial de la ficha | LANG-01 |
| `recordHistory.loading` | es | Cargando el expediente | Cargando la ficha | LANG-01 |
| `recordHistory.error.title` | es | No pudimos abrir el expediente | No pudimos abrir la ficha | LANG-01 |
| `recordHistory.error.load` | es | No pudimos leer este expediente. Inténtalo de nuevo. | No pudimos leer esta ficha. Inténtalo de nuevo. | LANG-01 |
| `incident.save` | es | Guardar en el expediente | Guardar en la ficha | LANG-01 |
| `incident.saved.title` | es | Guardado en el expediente. | Guardado en la ficha. | LANG-01 |
| `incident.saved.message` | es | El expediente de %@ ahora tiene esta entrada con la fecha y hora de hoy. No se puede editar. | La ficha de %@ ahora tiene esta entrada con la fecha y hora de hoy. No se puede editar. | LANG-01 |
| `exportRecord.title` | es | Exportar expediente | Exportar ficha | LANG-01 |
| `exportRecord.ready.message` | es | El expediente se exportó con los elementos que elegiste. Las fotos y las notas internas siguen privadas, salvo que las hayas incluido. | La ficha se exportó con los elementos que elegiste. Las fotos y las notas internas siguen privadas, salvo que las hayas incluido. | LANG-01 |
| `exportRecord.doc.fileSuffix` | es | expediente | ficha | LANG-01 |
| `exportRecord.audience.doctorHint` | es-MX | Para un profesional de salud que ella autorice. Elige con cuidado qué incluir. | Para un profesional de salud que el cliente autorice. Elige con cuidado qué incluir. | LANG-01 |
| `clientProfile.record.title` | es-MX | Expediente | Ficha | LANG-01 |
| `clientProfile.record.export` | es-MX | Exportar expediente | Exportar ficha | LANG-01 |
| `recordHistory.title` | es-MX | Historial del expediente | Historial de la ficha | LANG-01 |
| `recordHistory.loading` | es-MX | Cargando el expediente | Cargando la ficha | LANG-01 |
| `recordHistory.error.title` | es-MX | No pudimos abrir el expediente | No pudimos abrir la ficha | LANG-01 |
| `recordHistory.error.load` | es-MX | No pudimos leer este expediente. Inténtalo de nuevo. | No pudimos leer esta ficha. Inténtalo de nuevo. | LANG-01 |
| `incident.save` | es-MX | Guardar en el expediente | Guardar en la ficha | LANG-01 |
| `incident.saved.title` | es-MX | Guardado en el expediente. | Guardado en la ficha. | LANG-01 |
| `incident.saved.message` | es-MX | El expediente de %@ ahora tiene esta entrada con la fecha y hora de hoy. No se puede editar. | La ficha de %@ ahora tiene esta entrada con la fecha y hora de hoy. No se puede editar. | LANG-01 |
| `exportRecord.title` | es-MX | Exportar expediente | Exportar ficha | LANG-01 |
| `exportRecord.ready.message` | es-MX | El expediente se exportó con los elementos que elegiste. Las fotos y las notas internas siguen privadas, salvo que las hayas incluido. | La ficha se exportó con los elementos que elegiste. Las fotos y las notas internas siguen privadas, salvo que las hayas incluido. | LANG-01 |
| `exportRecord.doc.fileSuffix` | es-MX | expediente | ficha | LANG-01 |
| `exportRecord.audience.doctorHint` | pt-PT | Para um profissional de saúde que ela autorize. Escolha com cuidado o que incluir. | Para um profissional de saúde que o cliente autorize. Escolha com cuidado o que incluir. | LANG-01 |
| `exportRecord.audience.doctorHint` | it | Per un professionista sanitario che lei autorizza. Scegli con cura cosa includere. | Per un professionista sanitario autorizzato dal cliente. Scegli con cura cosa includere. | LANG-01 |
| `aiSettings.subtitle` | it | Trasforma la tua voce in una scheda ordinata. Hai sempre tu il controllo. | Trasforma la tua voce in una scheda trattamento ordinata. Hai sempre tu il controllo. | LANG-02 |
| `aiSettings.where.footer` | it | Se questo iPhone non può, compili la scheda a mano o la detti. | Se questo iPhone non può, compili la scheda trattamento a mano o la detti. | LANG-02 |
| `aiSettings.does.1` | it | Organizza ciò che hai detto nei campi della tua scheda | Organizza ciò che hai detto nei campi della tua scheda trattamento | LANG-02 |
| `aiSettings.never.3` | it | Condividere una scheda con qualcuno | Condividere una scheda trattamento con qualcuno | LANG-02 |
| `aiSettings.ai.detail` | it | Lascia che l'assistente compili i campi della scheda con ciò che hai detto | Lascia che l'assistente compili i campi della scheda trattamento con ciò che hai detto | LANG-02 |
| `aiSettings.fields.title` | it | Campi della scheda | Campi della scheda trattamento | LANG-02 |
| `clientProfile.record.history` | it | Schede | Schede trattamento | LANG-01 |
| `recordHistory.empty.title` | it | Ancora nessun registro | Ancora nessuna scheda trattamento | LANG-02 |
| `recordHistory.trail.locked` | it | Scheda bloccata | Scheda trattamento bloccata | LANG-02 |
| `recordHistory.edit.title` | it | Modifica scheda | Modifica la scheda trattamento | LANG-02 |
| `recordHistory.edit.intro` | it | Questa scheda è ancora aperta, quindi la modifica sostituisce il testo. Dopo il blocco, le modifiche vengono registrate come correzioni. | Questa scheda trattamento è ancora aperta, quindi la modifica sostituisce il testo. Dopo il blocco, le modifiche vengono registrate come correzioni. | LANG-02 |
| `exportRecord.audience.doctorHint` | fr | Pour un professionnel de santé qu'elle autorise. Choisissez avec soin ce qu'il faut inclure. | Pour un professionnel de santé autorisé par le client. Choisissez avec soin ce qu'il faut inclure. | LANG-01 |
| `aiSettings.cloud.detail` | ar | فقط إذا لم يستطع هذا الـ iPhone القيام بذلك بنفسه. تُسأل العميلة أولًا ولا يُحفظ شيء. | فقط إذا لم يستطع هذا الـ iPhone القيام بذلك بنفسه. يُسأل العميل أولًا ولا يُحفظ شيء. | LANG-01 |
| `recordHistory.missing.title` | ar | هذه العميلة لم تعد موجودة | هذا العميل لم يعد موجودًا | LANG-01 |
| `recordHistory.empty.message` | ar | العلاجات التي تسجلينها لهذه العميلة تظهر هنا مع سجل تعديلاتها. | الجلسات المسجّلة لهذا العميل تظهر هنا مع سجل تعديلاتها. | LANG-01 |
| `recordHistory.photos.private` | ar | الصور خاصة. لا يراها غيرك إلا إذا وافقت العميلة على المشاركة. | الصور خاصة. لا يراها غيرك إلا إذا وافق العميل على المشاركة. | LANG-01 |
| `recordHistory.photo.noConsent` | ar | تتطلب المشاركة موافقة العميلة الموقّعة على الصور. حتى ذلك الحين تبقى الصور خاصة. | تتطلب المشاركة موافقة العميل الموقّعة على الصور. حتى ذلك الحين تبقى الصور خاصة. | LANG-01 |
| `incident.intro` | ar | دوّني ملاحظة واضحة ومحايدة عمّا أبلغت به العميلة أو ما رأيتِه. | تدوين ملاحظة واضحة ومحايدة عمّا أبلغ به العميل أو ما لوحظ. | LANG-01 |
| `incident.client` | ar | العميلة | العميل | LANG-01 |
| `incident.followUp` | ar | متابعة العميلة | متابعة العميل | LANG-01 |
| `incident.error.load` | ar | تعذّر فتح هذه العميلة. حاولي مرة أخرى. | تعذّر فتح بيانات هذا العميل. يُرجى المحاولة مرة أخرى. | LANG-01 |
| `incident.action.advisedClient` | ar | قدّمتُ نصيحة للعميلة | قدّمتُ نصيحة للعميل | LANG-01 |
| `exportRecord.intro` | ar | ملف PDF لسجل العميلة للاحتفاظ به أو مشاركته. | ملف PDF لسجل العميل للاحتفاظ به أو مشاركته. | LANG-01 |
| `exportRecord.audience.client` | ar | العميلة | العميل | LANG-01 |
| `exportRecord.audience.clientHint` | ar | نسخة العميلة لا تتضمن ملاحظاتك الداخلية أبدًا. | نسخة العميل لا تتضمن ملاحظاتك الداخلية أبدًا. | LANG-01 |
| `exportRecord.photos.detail` | ar | خاصة افتراضيًا. نسخة العميلة تتضمن الصور المشتركة فقط. | خاصة افتراضيًا. نسخة العميل تتضمن الصور المشتركة فقط. | LANG-01 |
| `exportRecord.notes.clientCopy` | ar | لا تظهر أبدًا في نسخة العميلة | لا تظهر أبدًا في نسخة العميل | LANG-01 |
| `exportRecord.footer` | ar | شاركيه فقط مع العميلة أو مع مختصّ صحي تأذن به. | يُشارك فقط مع العميل أو مع مختصّ صحي يأذن به. | LANG-01 |
| `exportRecord.error.load` | ar | تعذّر فتح هذه العميلة. حاولي مرة أخرى. | تعذّر فتح بيانات هذا العميل. يُرجى المحاولة مرة أخرى. | LANG-01 |
| `exportRecord.doc.title` | ar | %@ · سجل العميلة | %@ · سجل العميل | LANG-01 |
| `recordHistory.missing.message` | en | She may have been deleted. Go back to the list. | This client may have been deleted. Go back to the list. | LANG-01 |
| `exportRecord.audience.doctorHint` | en | For a health professional she authorizes. Choose carefully what to include. | For a health professional the client authorizes. Choose carefully what to include. | LANG-01 |
| `exportRecord.footer` | en | Share only with the client or a health professional she authorizes. | Share only with the client or a health professional they authorize. | LANG-01 |
| `incident.save` | de | Im Eintrag speichern | In der Akte speichern | LANG-01 |
| `incident.saved.title` | de | Im Eintrag festgehalten. | In der Akte festgehalten. | LANG-01 |
| `incident.saved.message` | de | Der Eintrag von %@ enthält jetzt diese Notiz mit heutigem Datum und Uhrzeit. Sie lässt sich nicht bearbeiten. | Die Akte von %@ enthält jetzt diese Notiz mit heutigem Datum und Uhrzeit. Sie lässt sich nicht bearbeiten. | LANG-01 |
| `clientProfile.record.title` | id | Rekam | Berkas | LANG-02 |
| `clientProfile.record.export` | id | Ekspor rekam | Ekspor berkas | LANG-02 |
| `recordHistory.title` | id | Riwayat rekam | Riwayat berkas | LANG-02 |
| `recordHistory.loading` | id | Memuat rekam | Memuat berkas | LANG-02 |
| `recordHistory.error.title` | id | Rekam tidak bisa dibuka | Berkas tidak bisa dibuka | LANG-02 |
| `recordHistory.error.load` | id | Rekam ini tidak bisa dibaca. Coba lagi. | Berkas ini tidak bisa dibaca. Coba lagi. | LANG-02 |
| `incident.save` | id | Simpan ke rekam | Simpan ke berkas | LANG-02 |
| `incident.saved.title` | id | Tercatat di rekam. | Tercatat di berkas. | LANG-02 |
| `incident.saved.message` | id | Rekam %@ kini memiliki entri ini dengan tanggal dan jam hari ini. Entri ini tidak bisa diedit. | Berkas %@ kini memiliki entri ini dengan tanggal dan jam hari ini. Entri ini tidak bisa diedit. | LANG-02 |
| `exportRecord.title` | id | Ekspor rekam | Ekspor berkas | LANG-02 |
| `exportRecord.intro` | id | PDF rekam klien untuk disimpan atau dibagikan. | PDF berkas klien untuk disimpan atau dibagikan. | LANG-02 |
| `exportRecord.ready.message` | id | Rekam diekspor dengan item yang kamu pilih. Foto dan catatan internal tetap pribadi kecuali kamu menyertakannya. | Berkas diekspor dengan item yang kamu pilih. Foto dan catatan internal tetap pribadi kecuali kamu menyertakannya. | LANG-02 |
| `exportRecord.doc.title` | id | %@ · Rekam klien | %@ · Berkas klien | LANG-02 |
| `exportRecord.doc.fileSuffix` | id | rekam | berkas | LANG-02 |

### Config/Locale/strings/s8-inbox-unopened.json (22)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `alerts.section.fromClients` | pt-BR | Das suas clientes | Dos seus clientes | LANG-01 |
| `alerts.mailbox.imported.message` | pt-BR | Adicionadas às fichas das clientes: %lld | Adicionadas às fichas dos clientes: %lld | LANG-01 |
| `alerts.mailbox.request.message` | pt-BR | De %1$@, %2$@. Exporte ou exclua os dados no perfil da cliente e depois marque como resolvido. | De %1$@, %2$@. Exporte ou exclua os dados no perfil do cliente e depois marque como resolvido. | LANG-01 |
| `alerts.mailbox.unopened.message` | pt-BR | Peça à cliente que envie de novo pelo link de agendamento. | Peça ao cliente que envie de novo pelo link de agendamento. | LANG-01 |
| `alerts.mailbox.unmatched.message` | pt-BR | Ela entra na ficha da cliente assim que o agendamento chegar a este iPhone. | Ela entra na ficha do cliente assim que o agendamento chegar a este iPhone. | LANG-01 |
| `alerts.section.fromClients` | pt-PT | Das suas clientes | Dos seus clientes | LANG-01 |
| `alerts.mailbox.imported.message` | pt-PT | Adicionadas aos registos das clientes: %lld | Adicionadas às fichas dos clientes: %lld | LANG-01 |
| `alerts.mailbox.request.message` | pt-PT | De %1$@, %2$@. Exporte ou elimine os dados no perfil da cliente e depois marque como tratado. | De %1$@, %2$@. Exporte ou elimine os dados no perfil do cliente e depois marque como tratado. | LANG-01 |
| `alerts.mailbox.unopened.message` | pt-PT | Peça à cliente que a envie novamente pelo link de marcação. | Peça ao cliente que a envie novamente pelo link de marcação. | LANG-01 |
| `alerts.mailbox.unmatched.message` | pt-PT | Entra no registo da cliente assim que a marcação chegar a este iPhone. | Entra na ficha do cliente assim que a marcação chegar a este iPhone. | LANG-01 |
| `alerts.mailbox.request.message` | es | De %1$@, %2$@. Exporta o elimina los datos desde el perfil de la clienta y después márcalo como atendido. | De %1$@, %2$@. Exporta o elimina los datos desde el perfil del cliente y después márcalo como atendido. | LANG-01 |
| `alerts.mailbox.unopened.message` | es | Pide a la clienta que la envíe de nuevo desde el enlace de reserva. | Pide al cliente que la envíe de nuevo desde el enlace de reserva. | LANG-01 |
| `alerts.mailbox.request.message` | es-MX | De %1$@, %2$@. Exporta o elimina los datos desde el perfil de la clienta y después márcalo como atendido. | De %1$@, %2$@. Exporta o elimina los datos desde el perfil del cliente y después márcalo como atendido. | LANG-01 |
| `alerts.mailbox.unopened.message` | es-MX | Pide a la clienta que la envíe de nuevo desde el enlace de reserva. | Pide al cliente que la envíe de nuevo desde el enlace de reserva. | LANG-01 |
| `alerts.section.fromClients` | fr | De vos clientes | De vos clients | LANG-01 |
| `alerts.mailbox.request.message` | fr | De %1$@, %2$@. Exportez ou supprimez les données depuis le profil de la cliente, puis marquez la demande comme traitée. | De %1$@, %2$@. Exportez ou supprimez les données depuis le profil du client, puis marquez la demande comme traitée. | LANG-01 |
| `alerts.mailbox.unopened.message` | fr | Demandez à la cliente de la renvoyer depuis le lien de réservation. | Demandez au client de la renvoyer depuis le lien de réservation. | LANG-01 |
| `alerts.mailbox.unmatched.message` | fr | Elle rejoint le dossier de la cliente dès que la réservation arrive sur cet iPhone. | Elle rejoint le dossier du client dès que la réservation arrive sur cet iPhone. | LANG-01 |
| `alerts.mailbox.unmatched.message` | es-MX | Se agrega al expediente en cuanto la reserva llegue a este iPhone. | Se agrega a la ficha en cuanto la reserva llegue a este iPhone. | LANG-01 |
| `alerts.mailbox.unopened.title` | fr | Une fiche n'a pas pu être ouverte | Une fiche santé n'a pas pu être ouverte | LANG-02 |
| `alerts.mailbox.imported.message` | de | Zu den Einträgen hinzugefügt: %lld | Zu den Akten deiner Kundschaft hinzugefügt: %lld | LANG-01 |
| `alerts.mailbox.unmatched.message` | de | Er kommt in den Eintrag, sobald die Buchung auf diesem iPhone ankommt. | Er kommt in die Akte, sobald die Buchung auf diesem iPhone ankommt. | LANG-01 |

### Config/Locale/strings/s5-services.json (24)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `team.footer` | pt-BR | Você é a dona e sempre vê tudo. Cada profissional tem a própria agenda e os próprios horários de agendamento. | A conta é sua e você sempre vê tudo. Cada profissional tem a própria agenda e os próprios horários de agendamento. | LANG-01 |
| `team.subtitle` | pt-BR | Adicione profissionais e decida o que elas podem ver. | Adicione profissionais e decida o que cada um pode ver. | LANG-01 |
| `team.footer` | es | Eres la dueña y siempre lo ves todo. Cada profesional tiene su propio calendario y sus propios horarios de reserva. | La cuenta es tuya y siempre lo ves todo. Cada profesional tiene su propio calendario y sus propios horarios de reserva. | LANG-01 |
| `team.later.message` | es | En esta versión, Bello Hub es para una sola profesional, así que aquí todavía no se puede cambiar nada. | En esta versión, Bello Hub es para una sola persona, así que aquí todavía no se puede cambiar nada. | LANG-01 |
| `team.footer` | es-MX | Eres la dueña y siempre ves todo. Cada profesional tiene su propio calendario y sus propios horarios de reserva. | La cuenta es tuya y siempre ves todo. Cada profesional tiene su propio calendario y sus propios horarios de reserva. | LANG-01 |
| `team.later.message` | es-MX | En esta versión, Bello Hub es para una sola profesional, así que aquí aún no se puede cambiar nada. | En esta versión, Bello Hub es para una sola persona, así que aquí aún no se puede cambiar nada. | LANG-01 |
| `services.contra.pickerHint` | pt-PT | Assinale tudo o que deve avisá-la ao marcar este serviço. | Assinale tudo o que deve gerar um aviso ao marcar este serviço. | LANG-01 |
| `team.footer` | pt-PT | É a dona e vê sempre tudo. Cada profissional tem a sua própria agenda e os seus próprios horários de marcação. | A conta é sua e vê sempre tudo. Cada profissional tem a sua própria agenda e os seus próprios horários de marcação. | LANG-01 |
| `team.footer` | it | Sei la titolare e vedi sempre tutto. Ogni professionista ha il proprio calendario e i propri orari di prenotazione. | L'account è tuo e vedi sempre tutto. Ogni professionista ha il proprio calendario e i propri orari di prenotazione. | LANG-01 |
| `team.later.message` | it | In questa versione Bello Hub è per una sola professionista, quindi qui non si può ancora cambiare nulla. | In questa versione Bello Hub è per una sola persona, quindi qui non si può ancora cambiare nulla. | LANG-01 |
| `products.delete.message` | it | Le schede di trattamento che lo citano mantengono le loro parole. | Le schede trattamento che lo citano mantengono le loro parole. | LANG-01 |
| `team.plan.history.subtitle` | it | Schede, note e consenso | Schede trattamento, note e consenso | LANG-01 |
| `team.footer` | fr | Vous êtes la propriétaire et voyez toujours tout. Chaque professionnel a son propre calendrier et ses propres horaires de réservation. | Le compte est à vous et vous voyez toujours tout. Chaque professionnel a son propre calendrier et ses propres horaires de réservation. | LANG-01 |
| `team.later.message` | fr | Dans cette version, Bello Hub est pour une seule professionnelle : rien ne peut encore être modifié ici. | Dans cette version, Bello Hub est pour une seule personne : rien ne peut encore être modifié ici. | LANG-01 |
| `products.chip.hint.private` | hi | यह उत्पाद सिर्फ़ आप देखती हैं। क्लाइंट के साथ साझा करने के लिए टैप करें। | यह उत्पाद सिर्फ़ आप देखते हैं। क्लाइंट के साथ साझा करने के लिए टैप करें। | LANG-01 |
| `products.empty.message` | hi | जो आप इस्तेमाल करती हैं और सुझाती हैं, उसे जोड़ें। साझा करने तक हर उत्पाद निजी रहता है। | जो आप इस्तेमाल करते हैं और सुझाते हैं, उसे जोड़ें। साझा करने तक हर उत्पाद निजी रहता है। | LANG-01 |
| `products.subtitle` | hi | जो आप इस्तेमाल करती हैं और सुझाती हैं। चुनें कि क्लाइंट कौन से देख सकते हैं। | जो आप इस्तेमाल करते हैं और सुझाते हैं। चुनें कि क्लाइंट कौन से देख सकते हैं। | LANG-01 |
| `services.aftercare.prompt` | hi | विज़िट के बाद आप जो साझा करती हैं, वह लिखें | विज़िट के बाद आप जो साझा करते हैं, वह लिखें | LANG-01 |
| `services.empty.message` | hi | जो सेवाएँ आप देती हैं, उन्हें अवधि, कीमत और फ़ॉलो-अप के साथ जोड़ें। आप इन्हें कभी भी बदल सकती हैं। | जो सेवाएँ आप देते हैं, उन्हें अवधि, कीमत और फ़ॉलो-अप के साथ जोड़ें। आप इन्हें कभी भी बदल सकते हैं। | LANG-01 |
| `services.link.products.subtitle` | hi | जो आप इस्तेमाल करती हैं और सुझाती हैं | जो आप इस्तेमाल करते हैं और सुझाते हैं | LANG-01 |
| `team.footer` | hi | आप मालिक हैं और हमेशा सब कुछ देखती हैं। हर प्रोफ़ेशनल का अपना कैलेंडर और बुकिंग समय होता है। | आप मालिक हैं और हमेशा सब कुछ देखते हैं। हर प्रोफ़ेशनल का अपना कैलेंडर और बुकिंग समय होता है। | LANG-01 |
| `team.section.plans` | hi | आप क्या तय कर सकेंगी | आप क्या तय कर सकेंगे | LANG-01 |
| `products.delete.message` | hi | जिन उपचार रिकॉर्ड में इसका ज़िक्र है, वे अपने शब्दों में वैसे ही रहते हैं। | जिन ट्रीटमेंट रिकॉर्ड में इसका ज़िक्र है, वे अपने शब्दों में वैसे ही रहते हैं। | LANG-02 |
| `team.plan.history.subtitle` | de | Dokumentation, Notizen und Einwilligung | Einträge, Notizen und Einwilligung | LANG-01 |

### web/src/i18n/pt-BR.json (4)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `bk9.cancel.late` | pt-BR | Depois do prazo gratuito · {name} é avisada na hora | Depois do prazo gratuito · {name} recebe o aviso na hora | LANG-01 |
| `br.afterCancelAllow` | pt-BR | Depois disso, você ainda pode cancelar aqui e {name} é avisada na hora. | Depois disso, você ainda pode cancelar aqui e {name} recebe o aviso na hora. | LANG-01 |
| `cl4.minor.text` | pt-BR | Um responsável responde por ela ou ele e vai junto ao atendimento. | Um responsável responde pelo menor e o acompanha no atendimento. | LANG-01 |
| `cl4.keyId` | pt-BR | Chave da ficha {keyId} | Chave do formulário {keyId} | LANG-02 |

### web/src/i18n/pt-PT.json (3)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `bk9.cancel.late` | pt-PT | Depois do prazo gratuito · {name} é avisada de imediato | Depois do prazo gratuito · {name} recebe o aviso de imediato | LANG-01 |
| `br.afterCancelAllow` | pt-PT | Depois disso, ainda pode cancelar aqui e {name} é avisada de imediato. | Depois disso, ainda pode cancelar aqui e {name} recebe o aviso de imediato. | LANG-01 |
| `cl4.keyId` | pt-PT | Chave da ficha {keyId} | Chave do formulário {keyId} | LANG-02 |

### web/src/i18n/it.json (3)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `bk9.cancel.late` | it | Dopo il periodo gratuito · {name} viene avvisata subito | Dopo il periodo gratuito · {name} riceve subito un avviso | LANG-01 |
| `br.afterCancelAllow` | it | Dopo, puoi ancora annullare da qui e {name} viene avvisata subito. | Dopo, puoi ancora annullare da qui e {name} riceve subito un avviso. | LANG-01 |
| `cl4.keyId` | it | Chiave della scheda {keyId} | Chiave del modulo {keyId} | LANG-02 |

### web/src/i18n/fr.json (3)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `bk9.cancel.late` | fr | Après le délai gratuit · {name} est prévenue aussitôt | Après le délai gratuit · {name} reçoit aussitôt une alerte | LANG-01 |
| `br.afterCancelAllow` | fr | Passé ce délai, vous pouvez encore annuler ici et {name} est prévenue aussitôt. | Passé ce délai, vous pouvez encore annuler ici et {name} reçoit aussitôt une alerte. | LANG-01 |
| `cl4.keyId` | fr | Clé de la fiche {keyId} | Clé du formulaire {keyId} | LANG-02 |

### web/src/i18n/hi.json (2)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `br.afterRescheduleRequest` | hi | उसके बाद आप {name} से दूसरा समय माँग सकते हैं, और {name} जवाब देती हैं। | उसके बाद आप {name} से दूसरा समय माँग सकते हैं, और {name} जवाब देते हैं। | LANG-01 |
| `br.confirm` | hi | {name} आपसे आने की पुष्टि करने के लिए कह सकती हैं। | {name} आपसे आने की पुष्टि करने के लिए कह सकते हैं। | LANG-01 |

### web/src/i18n/es-MX.json (1)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `cl4.keyId` | es-MX | Llave de la ficha {keyId} | Llave del formulario {keyId} | LANG-02 |

### web/src/i18n/es.json (1)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `cl4.keyId` | es | Clave de la ficha {keyId} | Clave del formulario {keyId} | LANG-02 |

### Config/Locale/overrides/en-GB.json (2)

| Key | Lang | Before | After | Rule |
|---|---|---|---|---|
| `exportRecord.audience.doctorHint` | en-GB | For a health professional she authorises. Choose carefully what to include. | For a health professional the client authorises. Choose carefully what to include. | LANG-01 |
| `exportRecord.footer` | en-GB | Share only with the client or a health professional she authorises. | Share only with the client or a health professional they authorise. | LANG-01 |

## Appolium site (site-bello/src/bello/text, not edited): lines that break LANG-01 / LANG-02
- pt-BR `desc_page`: O app para iPhone de profissionais independentes de beleza e estética: um link para as suas clientes agendarem, a sua agenda e a ficha privada de cada cliente. Em breve na App Store.
- pt-BR `desc_privacy`: A política de privacidade do Bello Hub: o que o app e as páginas de agendamento coletam, onde ficam as fichas das clientes e quais são os seus direitos.
- pt-BR `page_lead`: O Bello Hub é o app para iPhone de profissionais independentes de beleza e estética. Suas clientes agendam pelo seu link a qualquer hora, até quando você está com as mãos ocupadas. E o Bello Hub cuida da sua agenda e lem
- pt-BR `f3_p`: Suas clientes agendam pelo seu link em qualquer navegador, sem app e sem senha, e recebem a confirmação por e-mail.
- pt-BR `contact_meta`: Para proteger a privacidade das suas clientes, não envie nomes, fotos nem informações de saúde delas.
- pt-BR `a3`: De um iPhone com iOS 26 ou posterior. Suas clientes não precisam do app: elas agendam por uma página da web que abre em qualquer celular, tablet ou computador.
- pt-BR `a6`: Suas 10 primeiras clientes são grátis. Depois disso, um plano mensal ou anual, cobrado pela Apple, remove o limite. Nada do que você já tem é bloqueado. O Bello Hub não intermedeia pagamentos entre você e as suas cliente
- hi `a5`: नहीं। Bello Hub आपका कैलेंडर संभालता है, आप जो दर्ज करती हैं उसे व्यवस्थित करता है और आपकी नोट की हुई बातें, जैसे कोई एलर्जी, आपको दिखाता है। यह कभी निदान नहीं करता और कभी आपकी जगह फ़ैसला नहीं करता।
- id `desc_page`: Aplikasi iPhone untuk profesional kecantikan dan estetika yang bekerja mandiri: tautan janji temu untuk klienmu, kalendermu, dan rekam pribadi untuk setiap klien. Segera hadir di App Store.
- id `desc_privacy`: Kebijakan privasi Bello Hub: apa yang dikumpulkan aplikasi dan halaman janji temunya, di mana rekam klien disimpan, dan hak-hak yang berlaku.
- id `page_lead`: Bello Hub adalah aplikasi iPhone untuk profesional kecantikan dan estetika yang bekerja mandiri. Klienmu membuat janji temu dari tautanmu kapan saja, bahkan saat tanganmu sedang sibuk. Bello Hub juga mengatur kalendermu 
- id `f2_t`: Rekam pribadi untuk setiap klien
- id `f2_p`: Riwayat kunjungan, catatan, dan foto sebelum dan sesudah. Yang kamu catat, misalnya alergi, langsung terlihat di kunjungan berikutnya. Rekam klienmu tetap tersegel di iPhone-mu; Bello Hub tidak menyimpan salinan di iClou
- id `q4`: Di mana rekam klienku disimpan?
- id `a4`: Di iPhone-mu, tersegel oleh aplikasi. Saat kamu ganti iPhone, rekam klien ikut pindah lewat cadangan atau transfer iPhone-mu. Server Bello Hub hanya menyimpan pemesanan, tidak pernah rekam klienmu. [Kebijakan privasi](pr
- id `a5`: Tidak. Bello Hub mengatur kalendermu, merapikan apa yang kamu rekam, dan menunjukkan apa yang kamu catat, misalnya alergi. Bello Hub tidak pernah mendiagnosis dan tidak pernah memutuskan untukmu.

## For the owner
- pt-BR, pt-PT, es, it, fr now say "o cliente / el cliente / il cliente / le client" (the generic) instead of "a
  cliente / la clienta / la cliente / la cliente". Brazilian nail, lash and brow professionals mostly say "minhas
  clientes"; if the owner wants that voice back for those niches, it needs a per-profession article in the term system
  (a product change), not a string change.
- The site's pt-BR lines (above) say "suas clientes": neutral per LANG-01, or approve a women-niche exception for the
  Brazilian site.
- de keeps Akte for the client record (German beauty software says "digitale Kundenakte"); the alternative is
  Kundenkartei. tr keeps "ertele" for reschedule (salons say it, although it means postpone).
- pt-PT and es also use registo/registro for a client registration on the plan screens; the context is plain, so it
  stays.

## Final checks (2026-11-25)
- merge-strings: 2700 strings, 53 batches. scripts/check-strings.sh --final: passed (LANG-01/LANG-02 included, app and
  booking pages; 99 keys in LANG_PENDING).
- scripts/test.sh fast: first run failed NavigationTitleFitTests (it "Campi della scheda trattamento", fr "Champs de la
  fiche de soin" as large titles); titles shortened to "Campi trattamento" / "Champs de la fiche" (rows keep the long
  form); second run passed, 2658 tests, 0 failed.
- Not run: UI tests and check-warnings (no Swift or project file changed).
