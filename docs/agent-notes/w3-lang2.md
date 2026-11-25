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
