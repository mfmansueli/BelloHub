# w3-lang2: the w3-lang "apply after wave 3" list, and the new checks (2026-11-25)

Branch flow/w3-lang2 (from flow-completeness with w3-server, w3-settings, w3-lang, w3-work, w3-webcal). Language lead:
bellohub-translator. Source list: docs/agent-notes/w3-lang.md, "Apply after wave 3".

## Applied (every "before" checked against the current file first)

| File | Key | Before | After | Rule |
|---|---|---|---|---|
| s7-record.json | aiSettings.voice.detail (hi) | उपचार दर्ज करते समय बोलकर लिखवाने का विकल्प दें | ट्रीटमेंट दर्ज करते समय बोलकर लिखवाने का विकल्प दें | LANG-03 hi |
| s7-record.json | recordHistory.empty.message (hi) | इस क्लाइंट के लिए दर्ज किए गए उपचार संपादन इतिहास के साथ यहाँ दिखते हैं। | इस क्लाइंट के लिए दर्ज किए गए ट्रीटमेंट संपादन इतिहास के साथ यहाँ दिखते हैं। | LANG-03 hi |
| s7-record.json | exportRecord.summary.treatments (hi) | उपचार: %lld | ट्रीटमेंट: %lld | LANG-03 hi |
| s7-record.json | exportRecord.treatments (hi) | उपचार | ट्रीटमेंट | LANG-03 hi |
| s5-booking.json | quickReplies.default.aftercare.title (hi) | उपचार के बाद की देखभाल | ट्रीटमेंट के बाद की देखभाल | LANG-03 hi, glossary aftercare |
| s5-booking.json | noShowPolicy.footer (tr) | … başka profesyonellerle hiçbir şey paylaşılmaz. | … başka uzmanlarla hiçbir şey paylaşılmaz. | LANG-03 tr |
| s5-booking.json | cancelPolicy.cancelling (en) | Cancelling | Canceling (en-GB derives Cancelling) | LANG-05 |
| s5-booking.json | noShowPolicy.counts.late.title (en) | Cancelled inside %@ | Canceled inside %@ (en-GB Cancelled) | LANG-05 |
| s4-clients-ui.json | clientProfile.habits.cancelled (en) | Cancelled | Canceled (en-GB Cancelled) | LANG-05 |
| legal/privacy-policy/en/2026-11.md (draft) | §"Booking emails", line 32 | … a visit moved or cancelled; … | … a visit moved or canceled; … (en-GB keeps cancelled; bundled copy re-synced) | LANG-05, found by the new rule through check-legal-status.py |

Not applied, no longer needed: s7-record clientProfile.record.history.detail no longer exists (w3-work removed the key);
web/src/i18n/hi.json had no उपचार left (applied in the w3-lang third pass). No Swift defaultValue changed.

## Apply after w3-entry (flow/w3-entry edits s3-shell.json)

flow/w3-entry's s3-shell.json still has this value unchanged (checked on that branch); it is the only hit of the new
rules in its five string files. Until it is applied, the key sits in `LANG_PENDING` of scripts/check-strings.py: remove
it from the set in the same change.

| File | Key | Before | After |
|---|---|---|---|
| s3-shell.json | more.signOut.confirmMessage (en) | Your records stay sealed on this iPhone. Sign in again with the same Apple ID to open them. | Your records stay sealed on this iPhone. Sign in again with the same Apple Account to open them. |
| s3-shell.json | more.signOut.confirmMessage (pt-BR) | Suas fichas continuam seladas neste iPhone. Entre de novo com o mesmo ID Apple para abri-las. | Suas fichas continuam seladas neste iPhone. Entre de novo com a mesma Conta Apple para abri-las. |
| s3-shell.json | more.signOut.confirmMessage (pt-PT) | Os seus registos continuam selados neste iPhone. Inicie sessão novamente com o mesmo ID Apple para os abrir. | Os seus registos continuam selados neste iPhone. Inicie sessão novamente com a mesma Conta Apple para os abrir. |
| s3-shell.json | more.signOut.confirmMessage (es-MX) | Tus registros se quedan sellados en este iPhone. Vuelve a iniciar sesión con el mismo Apple ID para abrirlos. | Tus registros se quedan sellados en este iPhone. Vuelve a iniciar sesión con la misma Cuenta de Apple para abrirlos. |
| s3-shell.json | more.signOut.confirmMessage (es) | Tus fichas se quedan selladas en este iPhone. Vuelve a iniciar sesión con el mismo ID de Apple para abrirlas. | Tus fichas se quedan selladas en este iPhone. Vuelve a iniciar sesión con la misma Cuenta de Apple para abrirlas. |
| s3-shell.json | more.signOut.confirmMessage (it) | I tuoi dati restano sigillati su questo iPhone. Accedi di nuovo con lo stesso ID Apple per aprirli. | I tuoi dati restano sigillati su questo iPhone. Accedi di nuovo con lo stesso Account Apple per aprirli. |
| s3-shell.json | more.signOut.confirmMessage (fr) | Vos données restent scellées sur cet iPhone. Reconnectez-vous avec le même identifiant Apple pour les ouvrir. | Vos données restent scellées sur cet iPhone. Reconnectez-vous avec le même compte Apple pour les ouvrir. |
| s3-shell.json | more.signOut.confirmMessage (de) | Deine Daten bleiben versiegelt auf diesem iPhone. Melde dich mit derselben Apple-ID wieder an, um sie zu öffnen. | Deine Daten bleiben versiegelt auf diesem iPhone. Melde dich mit demselben Apple Account wieder an, um sie zu öffnen. |
| s3-shell.json | more.signOut.confirmMessage (tr) | Kayıtlarınız bu iPhone’da mühürlü kalır. Onları açmak için aynı Apple Kimliği ile yeniden oturum açın. | Kayıtlarınız bu iPhone’da mühürlü kalır. Onları açmak için aynı Apple Hesabı ile yeniden oturum açın. |
| s3-shell.json | more.signOut.confirmMessage (id) | Catatan kamu tetap tersegel di iPhone ini. Masuk lagi dengan Apple ID yang sama untuk membukanya. | Catatan kamu tetap tersegel di iPhone ini. Masuk lagi dengan Akun Apple yang sama untuk membukanya. |
| s3-shell.json | more.signOut.confirmMessage (hi) | आपके रिकॉर्ड इस iPhone पर सील रहते हैं। उन्हें खोलने के लिए उसी Apple ID से फिर साइन इन करें। | आपके रिकॉर्ड इस iPhone पर सील रहते हैं। उन्हें खोलने के लिए उसी Apple खाते से फिर साइन इन करें। |
| s3-shell.json | more.signOut.confirmMessage (ar) | تبقى سجلاتك مختومة على هذا iPhone. لفتحها، يلزم تسجيل الدخول مجددًا بمعرّف Apple نفسه. | تبقى سجلاتك مختومة على هذا iPhone. لفتحها، يلزم تسجيل الدخول مجددًا بحساب Apple نفسه. |

## Checks (scripts/check-strings.py)

- `LANG-03` tr `(?i)\bprofesyonel` and hi `उपचार` (replaces the narrower LANG-02 "उपचार रिकॉर्ड" rule); `LANG-01` hi
  `आपकी क्लाइंट`; `LANG-04` Apple ID in every localization (Apple ID(s), ID Apple, ID de Apple, Apple-ID, identifiant
  Apple, Apple Kimli…, معرّف/معرف Apple); `LANG-05` en `cancelled / cancelling` (en-GB is derived and keeps British).
  All are "all" scope: app, booking pages and, through check-client-texts.py, the e-mails.
- The Arabic masculine commands (استخدم, احتفظ بـ, هل تحتاج / هل تريد) are now a second `COPY-01` rule
  (`COPY01_MASCULINE`), so they also run on the app catalog and the booking pages; "استخدم %@" is excluded like
  "استخدم {name}" (past tense). `CLIENT_ADDRESS` is a module constant used by check_web_style and check-client-texts.py,
  which now keeps no lists of its own.
- `COPY_PENDING`: the 16 s10-account keys fixed in the w3-lang third pass are gone (flow/w3-entry's s10-account.json was
  swept with every rule too: no COPY-01 hit, so they stay clean after that merge).
- `LANG_PENDING`: more.signOut.confirmMessage only (above).

## Sweep with the new rules

App catalog, web/src/i18n, e-mails (emailLanguage.test.ts), the newest legal texts (check-legal-status): clean apart
from the LANG_PENDING key. Outside the checks, not changed: docs/store/tr.md "profesyoneller" (store text, kept by
w3-lang), docs/store/README.md "Apple ID (App Store id)" (App Store Connect's own field name for the app's id), the hi
2026-10 consent drafts' उपचार (consents not produced, D55; history), Swift doc and translator comments saying Apple ID
(not visible).

## Fourth pass (2026-11-26, after flow/w3-entry merged)

- **LANG-04 applied:** more.signOut.confirmMessage in s3-shell.json, the 12 values of the "Apply after w3-entry" table
  above; `LANG_PENDING` is empty again.
- **LANG-06 "email"** (glossary row "email", docs/07 §4.5): en, en-GB, it, id *email*; pt-BR, pt-PT, fr *e-mail*; de
  *E-Mail*; es, es-MX, es-419 *correo*; tr *e-posta*; hi *ईमेल*; ar *البريد الإلكتروني*. Checked by `LANG-06` rules in
  scripts/check-strings.py (app, booking pages, e-mails, legal).

| Place | Key | Before | After |
|---|---|---|---|
| w3-entry.json | bookingRequest.decline.confirmMessage (en) | If %@ gave an e-mail, … | If %@ gave an email, … |
| w3-entry.json | bookingRequest.decline.confirmMessage (it) | Se %@ ha lasciato un’e-mail, … | Se %@ ha lasciato un’email, … |
| w3-entry.json | bookingRequest.decline.confirmMessage (id) | Jika %@ memberikan e-mail, … | Jika %@ memberikan email, … |
| w3-entry.json | account.delete.upcoming.message (en) | …know by e-mail, if they gave one. | …know by email, if they gave one. |
| w3-entry.json | account.delete.upcoming.message (it) | Avvisiamo via e-mail … | Avvisiamo via email … |
| w3-entry.json | account.delete.upcoming.message (id) | …lewat e-mail … alamat e-mail. | …lewat email … alamat email. |
| client-messages-location.json | workplace.visibility.confirmed.detail (en) | In the confirmation e-mail and page, … | In the confirmation email and page, … |
| client-messages-location.json | workplace.visibility.confirmed.detail (it) | Nell'e-mail e nella pagina … | Nell'email e nella pagina … |
| flow-work.json | appointmentEdit.service.onPage (it) | …ha lasciato l’e-mail… | …ha lasciato l’email… |
| s4-import.json | import.field.email (pt-BR, pt-PT, it, fr) | Email, Email, E-mail, Email | E-mail, E-mail, Email, E-mail |
| s4-import.json | import.issue.invalidEmail (it) | L'e-mail non è valida | L'email non è valida |
| s4-import.json | import.result.malformed.detail (it) | …un'e-mail non validi. | …un'email non validi. |
| s5-booking.json | policy.rule.personalLink (it) | …e via e-mail. | …e via email. |
| web it.json | bk10.sentText, bk9.attend.confirmEmail, bk9.attend.err.emailMismatch, cl3.sentText, cl9.doneAskedText | e-mail | email |
| legal it 2026-11 | terms-dpa (5), privacy-policy (11), client-notice (5), data-requests (2) | e-mail / l'e-mail | email / l'email |

  The e-mail templates already followed the rule (only code comments say e-mail).
- **Privacy policy 2026-11, no recordings (D53, PRIV-05)**, all 14 localizations, the list of what she keeps:
  en/en-GB "notes, allergies, treatment photos and recordings." -> "notes, allergies and treatment photos."; pt-BR
  "fotos e gravações dos atendimentos" -> "e fotos dos atendimentos"; pt-PT "fotografias e gravações dos tratamentos" ->
  "e fotografias dos tratamentos"; es/es-MX/es-419 "fotos y grabaciones de los tratamientos" -> "y fotos de los
  tratamientos"; it "foto e registrazioni dei trattamenti" -> "e foto dei trattamenti"; fr "photos et enregistrements
  des soins" -> "et photos des soins"; de "Behandlungsfotos und Aufnahmen" -> "und Behandlungsfotos"; tr "işlem
  fotoğrafları ve ses kayıtları" -> "ve işlem fotoğrafları"; id "foto dan rekaman perawatan" -> "dan foto perawatan"
  (PUEBI comma before dan); hi "ट्रीटमेंट की फ़ोटो और रिकॉर्डिंग" -> "और ट्रीटमेंट की फ़ोटो"; ar "وصور الجلسات وتسجيلاتها" ->
  "وصور الجلسات". legal/README.md facts item 2 says the same. Bundled copies re-synced. A LEGAL-FACT rule in
  scripts/check-legal-status.py fails if a recording comes back in any localization.
