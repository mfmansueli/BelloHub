# w3-lang: legal register and the native pass over hi, id, tr, ar (2026-11-25)

Branch flow/w3-lang (from flow-completeness, legal version 2026-11). Language lead: bellohub-translator.

## Decisions

- **LEGAL-REG** (docs/07 §4.6): every legal text uses the address the language uses with clients, which is also the
  register of a contract there. de keeps **Sie** and id keeps **Anda** in all four documents although the app says du and
  kamu; fr vous, it tu, tr siz, pt-PT (no você), pt-BR você, es/es-MX/es-419 tú, hi आप and ar neutral already match the
  app. No address change was needed in any 2026-11 file: the texts already followed this rule; it is now written down and
  checked.
- Native pass over the 2026-11 terms, privacy policy, client notice and data requests in hi, id, tr, ar: wording only.
  The per-language rules it produced are in docs/07 §4.6.
- Organizer, not clinician: the privacy policy said "clinical information never reaches our servers" in en-GB, pt-BR,
  pt-PT, es, it, fr, de (and tr, id, hi, ar). Every one now says "health answers and client records", in the glossary's
  record word. Same fact, no clinical word.

## Checks added

- scripts/check-legal-status.py now runs the client-text style rules of scripts/check-strings.py (loaded from that file)
  and its own LEGAL_STYLE list on the newest version of terms-dpa, privacy-policy, client-notice and data-requests:
  de no du, id no kamu, tr no sen and no suffix after a placeholder, pt-PT no você/tu, es no usted, fr no tu, hi no तुम /
  उपचार, clinical words in any language. LEGAL_EXEMPT keeps the pt-PT legal "salvo se" (unless).
- scripts/check-strings.py: the en-GB "-ize" rule needed three letters before "iz", so "size" (and "seize", "prize") no
  longer counts as American spelling.

## Second pass (2026-11-25): the four open items, decided

- **LANG-03 tr "professional" = uzman** for the whole product (docs/07 §4.5 note). Glossary row "professional" tr
  Profesyonel -> Uzman. The booking pages and the legal texts already said *uzman*; the app said *profesyonel* in four
  strings. docs/store/tr.md keeps "bağımsız çalışan profesyoneller için" (store text, the marketing writer's; an
  adjective-like plural before a list that already says "kirpik ve kaş uzmanları").
- **LANG-03 hi treatment = ट्रीटमेंट** in the app and web strings; glossary aftercare hi -> ट्रीटमेंट के बाद की देखभाल.
- **terms-dpa 7.3** restored "retain or use it outside providing the service" in tr, id, hi, ar, and also in pt-BR,
  es-MX and es-419, which had the same omission. The European six keep the GDPR art. 28 wording (a market adaptation
  of the master, not an omission). Checked by `LEGAL_REQUIRED` in scripts/check-legal-status.py.
- **Minor's health form**: the code (web/src/routes/form/payload.ts, IntakePage.tsx) keeps every question when "under 18"
  is chosen, shows "A parent or guardian answers for them" and adds the young person's name. The privacy policies in
  13 localizations said the form "asks only the young person's name": fixed in all 13 (en never said it), and the fact
  added to legal/README.md item 5. Checked by a LEGAL-FACT rule in LEGAL_STYLE.

## Apply after wave 3 (files other branches are editing)

Config/Locale/strings/s7-record.json, s5-booking.json, s4-clients-ui.json and s3-shell.json (flow/w3-work). The web/src/i18n/hi.json rows were applied in the third pass, once flow/w3-server had merged.

| File | Key | Before | After |
|---|---|---|---|
| s7-record.json | aiSettings.voice.detail (hi) | उपचार दर्ज करते समय बोलकर लिखवाने का विकल्प दें | ट्रीटमेंट दर्ज करते समय बोलकर लिखवाने का विकल्प दें |
| s7-record.json | clientProfile.record.history.detail (hi) | उपचार, सुधार और फ़ोटो | ट्रीटमेंट, सुधार और फ़ोटो |
| s7-record.json | recordHistory.empty.message (hi) | इस क्लाइंट के लिए दर्ज किए गए उपचार संपादन इतिहास के साथ यहाँ दिखते हैं। | इस क्लाइंट के लिए दर्ज किए गए ट्रीटमेंट संपादन इतिहास के साथ यहाँ दिखते हैं। |
| s7-record.json | exportRecord.summary.treatments (hi) | उपचार: %lld | ट्रीटमेंट: %lld |
| s7-record.json | exportRecord.treatments (hi) | उपचार | ट्रीटमेंट |
| s5-booking.json | quickReplies.default.aftercare.title (hi) | उपचार के बाद की देखभाल | ट्रीटमेंट के बाद की देखभाल |
| s5-booking.json | noShowPolicy.footer (tr) | … başka profesyonellerle hiçbir şey paylaşılmaz. | … başka uzmanlarla hiçbir şey paylaşılmaz. |
| s5-booking.json | cancelPolicy.cancelling (en) | Cancelling | Canceling (LANG-05; en-GB derives Cancelling) |
| s5-booking.json | noShowPolicy.counts.late.title (en) | Cancelled inside %@ | Canceled inside %@ |
| s4-clients-ui.json | clientProfile.habits.cancelled (en) | Cancelled | Canceled |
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

Then add to STYLE_RULES in scripts/check-strings.py (also edited on flow/w3-work), next to the LANG-02 hi rule:

    ("tr", "all", r"(?i)\bprofesyonel", "LANG-03 tr: the professional is uzman (glossary)"),
    ("hi", "all", r"उपचार", "LANG-03 hi: ट्रीटमेंट, never उपचार (glossary)"),

    ("hi", "all", r"आपकी क्लाइंट", "LANG-01 hi: आपके क्लाइंट (masculine generic)"),
    ("*", "all", r"Apple ?ID|ID (de )?Apple|Apple-ID|identifiant Apple|Apple Kimli|معرّف Apple", "LANG-04: Apple Account"),
    ("en", "all", r"\b[Cc]ancell(ed|ing)\b", "LANG-05: en is American (canceled)"),

and drop the now redundant hi "उपचार रिकॉर्ड" rule. Also in check-strings.py: move COPY01_MASCULINE and CLIENT_ADDRESS
from scripts/check-client-texts.py into the COPY-01 rule and a module constant (check_web_style uses it), and remove
from COPY_PENDING the s10-account keys fixed in the third pass: account.error.nameEmpty, account.error.save,
account.delete.confirm.title, account.delete.error, account.delete.done.appleRevocation, languageRegion.error.save,
plan.section.choose, plan.buy.choose, plan.error.unavailable, plan.notice.failed, notificationSettings.error.save,
notificationSettings.subtitle, integrations.instagram.subtitle, export.delivery.subtitle, export.error,
help.section.person. Run merge-strings.py and check-strings.sh --final.

## Third pass (2026-11-25): items 5 to 8 from the copy reviews

- **LANG-05 en spelling:** en is American everywhere (D65): canceled / canceling in the app (13 keys in free batch
  files), the booking pages (8 keys) and the e-mails (bookingCancelled, bookingCancelledClosed). en-GB is derived with
  Config/Locale/en-GB-spelling.json by both derive scripts and by britishSpelling.ts for the e-mails, so the en-GB
  override for push.booking.cancelled went away. No exception documented: Apple's own US UI says Canceled.
- **COPY-01 e-mails:** the Arabic e-mails had masculine commands (استخدم ×5, احتفظ, تجاهل) and a masculine question
  (هل تحتاج); now يمكن / يُرجى + verbal noun and a verbal-noun question. Checked by
  firebase/functions/test/unit/emailLanguage.test.ts through scripts/check-client-texts.py.
- **s10-account.json** (no running branch edits it; flow/w3-work only has it staged from an in-progress merge of
  flow-completeness): hi आपकी क्लाइंट ×7 -> आपके क्लाइंट, the client's feminine verb in checkIns.subtitle; ar every
  feminine command and question of the file (16 keys, all in COPY_PENDING), لكِ -> لك, أنتِ -> حسابك.
- **LANG-04 Apple Account** in flow-lighter, flow-session, s10-account and w3-settings, the terms 2026-11 in pt-BR,
  pt-PT, es, es-MX, es-419, it and tr (Apple's capitalised name), and a glossary row. s3-shell.json is in the table above.
  Swift doc comments still say "Apple ID": not visible, and in files other branches edit.

## Facts that look worth a second look (not changed)

- privacy-policy tr §8 rests the transfer on KVKK art. 9 "to the extent needed to perform the contract" plus standard
  contracts; after the 2024 amendment standard contracts must be notified to the Board. A question for the lawyer, not
  for the wording.
