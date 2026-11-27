# w5-t7a (wave 5, T7 first half): copy pass over the toast keys of T2, T3, T4 and T5

Branch flow/w5-t7a (from flow-completeness, with flow/w5-ts5 merged in on the coordinator's request so T5 is in the
same pass). Batches: Config/Locale/strings/w5-ts2.json, w5-ts3.json, w5-ts4.json, w5-ts5.json, and w5-toast1.json
(T1: French apostrophes only). Commit c76b0c9c. `python3 scripts/merge-strings.py --prune` removed 2 keys;
`scripts/check-strings.sh --final` passes (3268 keys). iOS tests not run (not asked); the four unit tests that compare
English literals were updated with the copy.

## The voice (what every toast now follows)

- **Done:** the thing, then the past participle ("Photo saved", "Service deleted"); a bare participle only when the
  screen names the thing ("Saved", "Archived"). After Undo: what is true now ("Photo restored", "Back in the list",
  "Restored", "Reopened").
- **Problem:** always "Couldn't <verb> <object>", with a named object, never "this" / "them" / "it" alone where the
  object can be named ("Couldn't merge the profiles", "Couldn't update the photo"). The four "didn't" / "Your page..."
  drafts became "Couldn't ..." too.
- **Two parts:** "outcome · what happens next", the · family of T1: "· the client gets an email", "· it goes out when
  you're online", "· booked visits stay", and now "Saved · couldn't add it to the plan" (the record is safe; only the
  plan link failed), "Saved · updating your booking page", "Deleted here · the rest once you're online".
- **Her booking page is always "your booking page"** (glossary), never "your page": Quick access and Booking page now
  say the same thing ("Your booking page is online / offline").
- **Waiting:** the second half is T1's sample in every language (pt-BR "vai quando a conexão voltar", es-MX "cuando
  tengas internet", es "cuando tengas conexión", it "quando torni online", fr "dès le retour de la connexion", tr
  "bağlantı gelince", id "saat kamu online lagi", hi "इंटरनेट आने पर", ar "عند عودة الاتصال").
- **Same English, same words** in every localization: "Chat opened" (T2/T4), "Couldn't start the count again" (T2/T4,
  now following the button noShowHistory.reset.button in each language), "Marked as sent" (T2/T3), "Deleted from this
  iPhone" (T3/T4), "Link copied" (T4/T5), "Couldn't save it for next time" (T2/T3), "Archived" (T3/T5).
- Length: every toast.* English master is at most 40 characters except toast.clients.deletedWaiting (42; "here" and
  "online" both have to stay to be honest about D74; it was 61).

## English master changes (old -> new)

| Key | Before | After |
|---|---|---|
| toast.visit.undoTooLate | This can only be undone right after the change | Too late to undo this change |
| toast.noShow.countReset | Count starts again | Count back to zero |
| toast.visitForm.photoBack | Photo back | Photo restored |
| toast.visitForm.photoFailed | Couldn't change the photo | Couldn't restore the photo |
| toast.visitForm.planLinkFailed | Couldn't link it to the plan | Saved · couldn't add it to the plan |
| toast.photo.changeFailed | Couldn't change it | Couldn't update the photo |
| newAppointment.booked.pageWaiting | Your booking page gets it when you're online. | It goes to your booking page when you're online. |
| toast.visit.pageAdded | On your booking page | Added to your booking page |
| toast.followUps.saveFailed | Couldn't save this | Couldn't mark it as sent |
| toast.followUps.setAside | Set aside | Set aside for a week |
| toast.clients.savedBookingPage | Saved · your booking page follows | Saved · updating your booking page |
| toast.clients.deletedWaiting | Deleted here · the booking server finishes when you're online | Deleted here · the rest once you're online |
| toast.clients.mergeFailed | Couldn't merge them | Couldn't merge the profiles |
| toast.clients.moreImported | %lld more imported | one: %lld more client imported / other: %lld more clients imported |
| toast.waitlist.removeFailed | Couldn't remove from the waitlist | Couldn't remove them from the waitlist |
| toast.alerts.attachFailed | Couldn't attach it | Couldn't add it to the record |
| toast.quickAccess.online | Your page is online | Your booking page is online |
| toast.quickAccess.onlineFailed | Your page didn't go online | Couldn't put your booking page online |
| toast.plan.active | Plan active | Your plan is active |
| toast.publishing.pageNotUpdated | Your booking page didn't update | Couldn't update your booking page |
| toast.bookingSettings.pageOnline | Your page is online | Your booking page is online |
| toast.bookingSettings.pageOffline | Your page is offline | Your booking page is offline |
| toast.languageRegion.hoursNotMoved | Hours didn't move to the new time zone | Couldn't move hours to the new time zone |

Why, in one line each: undoTooLate said a rule instead of what happened (and was 46 characters); countReset was a
present tense, now a result; photoBack read clipped; photoFailed only ever runs after Undo, so it names the undo;
planLinkFailed now says the record is saved first; photo.changeFailed named "it"; pageAdded pairs with "Adding it to
your booking page…" and "Couldn't add it to your booking page"; booked.pageWaiting uses the "goes" verb of the waiting
family; followUps.saveFailed only fails for the "I sent it" mark; setAside says when it comes back (the button is
"Later (one week)"); savedBookingPage "follows" was vague; deletedWaiting was 61 characters and named a server; the
other "Couldn't" rows name their object; moreImported is VoiceOver-only and now says what was imported; plan.active is
warmer and a full sentence; the two page toasts and pageNotUpdated / hoursNotMoved join the "Couldn't" and "booking
page" patterns. en-GB override toast.waitlist.removeFailed follows ("...from the waiting list").

Swift defaultValues changed with them (check-strings CP-01): AgendaToast, TreatmentToast, RecordToast,
FollowUpsViewModel, ClientFormFeedback, ClientMergeViewModel, ImportResultView (plural draft), WaitlistViewModel,
AlertsToastLine, QuickAccessViewModel, PlanViewModel, PaywallSheet, PublishFailureToaster, BookingSettingsToast,
LanguageRegionViewModel. Tests: WaitlistToastTests, FollowUpsToastTests, ClientMergeViewModelTests (literals),
AppointmentViewModelTests (a test name).

## Localization-only changes (same English)

- **Glossary and LANG rules:** id *halaman pemesanan* everywhere (was *halaman booking*, *server booking*, LANG-15),
  id *Tautan disalin* (was *Link*), id "file" for an attached file (*Berkas* is the client record, LANG-02); tr *Randevu
  sayfası* (quickAccess.loadError said *Rezervasyon sayfası*); es and es-MX *página de reservas* (savedBookingPage said
  *página de citas*); exportRecord.error.healthQuestions uses the glossary health form (es/es-MX *ficha de salud*, it
  *scheda sanitaria*, fr *fiche santé*, de *Gesundheitsfragebogen*, ar *الاستمارة الصحية*); es-MX, id and ar "Visit moved"
  follow the glossary reschedule (*reprogramada*, *dijadwalkan ulang*, *إعادة جدولة*).
- **Treatment plan vs subscription:** tr and ar treatment-plan toasts say the glossary term (*Seans planı*, *خطة الجلسات*),
  because the bare *Plan* / *الخطة* is also the subscription (toast.plan.active).
- **ar availability:** hours are *ساعات العمل*; T5 wrote *المواعيد*, which is the glossary word for appointments.
- **pt-BR:** a visit is *atendimento* (T5 wrote *visitas*); pt-PT "Marked as confirmed" agrees with *marcação*
  (*Marcada como confirmada*, as the button).
- **Register per language:** es-MX *agregar* (T3 wrote *añadir*); de full imperatives *Füge, Prüfe, Wähle, versuche*
  (the catalog's form, 18-35 uses against 1-3); id *tidak bisa* in every toast (T3 used *tidak dapat*; *bisa* is the
  *kamu* register); hi *सहेजा गया* and *हटाया गया* (T3/T5 had *सहेज लिया गया*, *हटा दिया गया*, T1 and T2 the short
  form); fr typographic *’* in every app string of these five batches (LANG-16, "a new string follows its surface");
  tr *iPhone’dan*; ar *هذا الـ iPhone* (the catalog's form, 23 to 1).
- it *Bozza conservata* (was *tenuta*); it "On your booking page" agreements follow *appuntamento*; fr and pt-BR the
  "booked visits stay" lines spell out *rendez-vous* / *atendimentos* (fr *RDV* read as a note to self).
- Plurals: toast.waitlist.offeredAll ar uses the catalog's count form ("عدد من عُرض عليهم الموعد: %lld"; the six forms
  mixed agreements); toast.clients.moreImported got real one/other forms (it one form had *Altri*, plural).

## Pruned

- appointment.error.undoTooLate (w3-work.json): no code, test or script names it (rg, 2026-11-27); toast.visit.undoTooLate
  replaced it.
- followUpQueue.error.save: already gone from routine-a.json (T3); `--prune` dropped it from the catalog.

## Flags (product decisions): none

No toast promises a delivery (the e-mail family says "gets", the server sends it), none names a client or record
content, none judges health. "Set aside for a week" states what the Later button already promises.

## Questions for the translator

1. hi waitlist: the glossary says *वेटलिस्ट*, but waitlist.title and alerts.waitlist.title say *प्रतीक्षा सूची*; the toasts
   follow the screen title. Which one is the term?
2. hi and ar "Marked as ..." verbs follow each screen's own button: hi *चिह्नित* (appointment, follow-ups) and *मार्क*
   (Alerts' buttons); ar *تحديد* (appointment), *تعليم* (follow-ups, now also the visit's "Marked as sent"), *وضع علامة*
   (Alerts). One verb per language?
3. tr "Visit moved" is *Randevu taşındı*; the glossary reschedule is *Ertele*, which reads as "postponed" when a visit
   moves earlier. Keep *taşındı*?
4. de subjectless failures ("Konnte nicht als gesendet markiert werden", "Konnte nicht entfernt werden"): natural in a
   German toast, or should each name its object ("Markierung fehlgeschlagen")?
5. hi treatment plan toasts say *प्लान* like the subscription (*आपका प्लान सक्रिय है*); tr and ar now use the glossary's
   full term. Should hi say *ट्रीटमेंट प्लान* too?
6. it *un'email* keeps the straight apostrophe (LANG-16 names only French); should Italian app strings use *’* as well?

## Translator pass (2026-11-27)

Native-lead pass over the six questions and every toast.* key of w5-toast1, w5-ts2, w5-ts3, w5-ts4 and w5-ts5 in
the twelve hand-written localizations (es-419 and en-GB derived; en-GB overrides untouched). The English master is
unchanged. Rules written as LANG-17 to LANG-22 and a "Toasts: one voice per language" table in docs/07 §4.5; glossary
rows waitlist (hi), reschedule (tr note), treatment plan (note), and the new rows "mark as" and "archive";
scripts/check-strings.py gains the LANG-17 to LANG-20 style rules, a LANG-19 context rule and a KEY_RULES list
(LANG-21 apostrophe in fr/it toasts, LANG-22 plan toasts in hi/tr/ar). `merge-strings.py` and
`check-strings.sh --final` pass (3268 keys). iOS evidence came from the iOS 27.2 simulator runtime's own strings.

### Answers

1. **hi waitlist: *प्रतीक्षा सूची*** (LANG-18). iOS uses it (7 against 2), so do the screen titles and every booking
   page; *वेटलिस्ट* is the American "waitlist" transliterated, which Indian English does not say. Glossary fixed, and the
   four app keys that said *वेटलिस्ट* follow (catalog.sample.tile.waitlist, weekGlance.tile.waitlist,
   home.today.waitlist, cancelPolicy.cancel.allow.subtitle). The legal texts in force keep *वेटलिस्ट* until their next
   version; docs/store/hi.md (marketing writer) says *वेटलिस्ट* twice.
2. **One "Mark as" verb per language, iOS's** (LANG-17): iOS Mail says *पठित के रूप में चिह्नित करें* and *تمييز
   كمقروءة*. hi buttons *<state> के रूप में चिह्नित करें*, toasts *<state> के रूप में चिह्नित* / *… चिह्नित नहीं हो सका*
   (never *मार्क*); ar buttons *تمييز كـ…*, toasts *تم التمييز كـ…* / *تعذّر التمييز كـ…* (never *تعليم / وضع علامة /
   تحديد كـ*). The buttons follow, so toast and button match: appointment.action.complete,
   appointment.reminder.sheConfirmed, followUpQueue.action.finish, followUpQueue.delivery.marked,
   alerts.activity.allSeen, alerts.mailbox.handled, alerts.mailbox.request.matched, sessionPlan.finish,
   sessionPlan.allDone.message, incident.followUp.detailNoAlerts (ar), noShowMark.confirm / .unavailable /
   .unavailable.closed (hi). ar no-show stays *تسجيل عدم الحضور* (registering, not marking).
3. **tr keep *Randevu taşındı*.** It is the verb of the button *Randevuyu taşı* (rescheduleRequest.accept) and of the
   policy texts; *ertelendi* says "postponed" and a moved visit can be earlier. *Ertele* stays the reschedule action
   (glossary note, docs/07 smaller decisions).
4. **de: never a bare *Konnte nicht*** (LANG-20). iOS German has 337 "<Objekt> konnte nicht …", 736 "<Vorgang>
   fehlgeschlagen" and 8 subjectless ones. Each failure names its object or its action (table below).
5. **hi yes, *ट्रीटमेंट प्लान*** in the plan toasts (LANG-22), as tr and ar: *आपका प्लान सक्रिय है* is the subscription.
6. **it yes, *’*** in app strings (LANG-21): iOS's Italian writes it about 30,000 times against 300. Applied to every it
   value of the five batches; older strings change when touched (a straight quote used as quotation marks must not
   become *’*); booking pages and legal keep *'*.

### Changes per language (before -> after)

| Language | Key | Before | After | Rule |
|---|---|---|---|---|
| pt-BR | toast.visitForm.reminderTomorrow | Lembrete para amanhã criado | Lembrete criado para amanhã | word order |
| pt-BR | toast.quickAccess.onlineFailed | ... colocar sua página no ar | ... colocar sua página de agendamento no ar | glossary booking page, as the English |
| pt-PT | toast.visit.keptTime | Mantido no horário atual | Mantém-se no horário atual | no agreement with marcação needed |
| pt-PT | toast.visitForm.reminderTomorrow | Lembrete para amanhã criado | Lembrete criado para amanhã | word order |
| pt-PT | toast.quickAccess.onlineFailed | ... pôr a sua página online | ... pôr a sua página de marcações online | glossary |
| es-MX, es | toast.visitForm.reminderTomorrow | Recordatorio para mañana listo | Recordatorio programado para mañana | *listo* read as a form being done |
| es-MX | toast.quickAccess.onlineFailed | ... en línea tu página | ... en línea tu página de reservas | glossary |
| es | toast.quickAccess.onlineFailed | ... en línea tu página | ... en línea tu página de reservas | glossary |
| it | toast.visitForm.planLinkFailed | Salvata · impossibile collegarla al piano | Salvata · impossibile aggiungerla al piano | the English says add |
| it | toast.alerts.answered | Spostata tra le richieste risposte | Spostata tra le richieste a cui hai risposto | *richieste risposte* is not Italian; matches the section |
| it | toast.quickAccess.onlineFailed | ... la tua pagina | ... la tua pagina di prenotazione | glossary |
| it | 14 values (un'email, all'orario, d'attesa, l'attestato, un'app, dell'esportazione, Quell'orario, l'appuntamento) | ' | ’ | LANG-21 |
| fr | toast.visit.keptTime | Gardé à l’heure actuelle | Horaire maintenu | *l’heure actuelle* is "now" |
| fr | toast.visitForm.draftKept | Brouillon gardé | Brouillon conservé | the natural verb for a draft |
| fr | toast.alerts.answered | Déplacée dans les demandes traitées | Déplacée dans les demandes auxquelles vous avez répondu | *traité* is "handled" (toast.alerts.handled); matches the section title |
| fr | toast.quickAccess.onlineFailed | ... votre page en ligne | ... votre page de réservation en ligne | glossary |
| de | toast.noShow.countReset | Zähler auf null | Zähler steht wieder auf null | a result, not a label |
| de | toast.visit.pageAdding | ...hinzugefügt … | ...hinzugefügt… | one ellipsis form, as catalog.sample.toast.working and iOS |
| de | toast.visitForm.reuseFailed, toast.clients.optionFailed | Konnte nicht für das nächste Mal gespeichert werden | Speichern für das nächste Mal fehlgeschlagen | LANG-20 |
| de | toast.visitForm.planLinkFailed | Gespeichert · konnte nicht zum Plan hinzugefügt werden | Gespeichert · nicht zum Plan hinzugefügt | LANG-20 (outcome after the ·) |
| de | toast.visit.pageFailed | Konnte nicht zu deiner Buchungsseite hinzugefügt werden | Termin konnte nicht zur Buchungsseite hinzugefügt werden | LANG-20 |
| de | toast.followUps.saveFailed | Konnte nicht als gesendet markiert werden | Markieren als gesendet fehlgeschlagen | LANG-20 |
| de | toast.followUps.doneFailed, toast.alerts.handleFailed | Konnte nicht als erledigt markiert werden | Markieren als erledigt fehlgeschlagen | LANG-20 |
| de | toast.waitlist.removeFailed | Konnte nicht von der Warteliste entfernt werden | Person konnte nicht von der Warteliste entfernt werden | LANG-20, §4.3 *die Person* |
| de | toast.alerts.removeFailed | Konnte nicht entfernt werden | Entfernen fehlgeschlagen | LANG-20 |
| de | toast.alerts.attachFailed | Konnte nicht zur Akte hinzugefügt werden | Hinzufügen zur Akte fehlgeschlagen | LANG-20 |
| tr | toast.visitForm.photoBack | Fotoğraf geri geldi | Fotoğraf geri getirildi | pairs with *geri getirilemedi* |
| tr | toast.visitForm.reuseSaved | Bir dahaki sefere kaydedildi | Bir dahaki sefer için kaydedildi | *sefere* read "saved next time" |
| tr | toast.visitForm.reuseFailed, toast.clients.optionFailed | Bir dahaki sefere kaydedilemedi | Bir dahaki sefer için kaydedilemedi | same |
| id | toast.visit.keptTime | Tetap di waktu sekarang | Tetap di jam semula | *waktu sekarang* is "now" |
| id | toast.visitForm.draftKept | Draf disimpan | Draf tetap disimpan | kept, not saved |
| id | toast.alerts.answered | Dipindah ke ... | Dipindahkan ke ... | the standard form |
| id | toast.availability.hoursSavedVisitsStay | Jam tersimpan · janji tetap ada | Jam kerja tersimpan · janji temu tetap ada | glossary (jam kerja, janji temu) |
| id | toast.services.deletedVisitsStay | Layanan dihapus · janji tetap ada | Layanan dihapus · janji temu tetap ada | glossary |
| id | toast.clientWhatsApp.hidden | ... dari halaman | ... dari halamanmu | "your page" |
| hi | 9 mark toasts + 13 buttons/lines | ... चिह्नित किया गया / मार्क किया गया | <state> के रूप में चिह्नित | LANG-17 |
| hi | toast.plan.saved / saveFailed / finished / stopped / resumed, toast.visitForm.planLinkFailed | प्लान ... | ट्रीटमेंट प्लान ... | LANG-22 |
| hi | 4 waitlist keys (above) | वेटलिस्ट | प्रतीक्षा सूची | LANG-18 |
| hi | toast.clients.archived, toast.personalization.archived | संग्रहित किया गया / आर्काइव हो गया | आर्काइव किया गया | LANG-19, same English same words |
| hi | clients.filter.archived, clientProfile.chip.archived, clientMerge.archived, export.csv.archived, personalization.archived | संग्रहित / संग्रहीत / आर्काइव की गईं | आर्काइव में | LANG-19 (the last also had a feminine agreement with the masculine विकल्प) |
| hi | clientEdit.archive.title / .confirm / .dialogTitle, clients.noMatches.showArchived, personalization.archived.footer | संग्रहित करें ... | आर्काइव करें / आर्काइव में देखें / आर्काइव किए गए विकल्प | LANG-19 |
| hi | toast.visit.keptTime | मौजूदा समय पर रखा गया | समय वही रखा गया | *मौजूदा समय* is "now" |
| hi | toast.clients.pickFromList | जोड़ दिया गया · ... | जोड़ा गया · ... | the short form of T1/T2 |
| ar | 10 mark toasts + 9 buttons/lines | تم التعليم / التحديد / وضع علامة | تم التمييز كـ… / تمييز كـ… | LANG-17 |
| ar | toast.visit.keptTime | بقي في الوقت الحالي | بقي الموعد في وقته | *الوقت الحالي* is "now" |
| ar | toast.alerts.kept | تم الاحتفاظ في السجل | تم الاحتفاظ به في السجل | the verb needs its object |
| ar | clientRecord.documents.portfolio.note | التي تحددينها واحدة واحدة | التي يتم تحديدها واحدةً تلو الأخرى | COPY-01 slip (feminine second person) found on the way; the COPY-01 verb list does not see *تحددين* with a suffix |

### Uncertain or for the owner

- de *Markieren als gesendet / erledigt fehlgeschlagen* is the iOS pattern but reads technical; the alternative was a
  named object (*Nachfrage konnte nicht …*, 50+ characters, two lines). Kept short; easy to revisit.
- hi buttons now carry *के रूप में* (*पूरा हुआ के रूप में चिह्नित करें*, 32 characters; alerts.activity.allSeen 39): check
  on the device at the largest text size that no button truncates (they should wrap).
- Legal hi (privacy policy 2026-11) and docs/store/hi.md still say *वेटलिस्ट*: next legal version / marketing writer.
