# flow-copy2 (copywriter slice)

Branch flow/copy2, based on flow-completeness (merged again at 94d512b for flow/lighter). Values, comments, docs,
check-strings style rules and one Swift defaultValue (BookingRequestContentView, planNeeded message).

## Progress
- [x] 1. flow-gate texts reviewed (d9d758c)
- [x] 4. flow/lighter backup-key, lock and COPY-03 texts (347e904; coordinator task, mid-slice)
- [x] 2. COPY-01 and COPY-02: rules in docs/07 §4.1 and §4.2, glossary rows "client record" and "backup key",
      check-strings rules COPY-01 / COPY-02 with a shrinking COPY_PENDING set, applied in every free batch file
- [x] 3. merge, check-strings --final, test.sh fast, check-warnings: see Final checks

## Files other agents were changing (checked 2026-11-25 15:24, branches and worktrees)
- flow/settings: s10-account.json (notificationSettings.* only), flow-settings.json
- flow/mailbox: s7-record.json (exportRecord.health.detail), s8-inbox-unopened.json (two removals), flow-mailbox.json
- flow/work: flow-work.json; flow/web: every web/src/i18n/*.json
- flow/lighter: merged before this pass, so flow-session.json and s3-shell.json were edited.
- Exception on the coordinator's order: the backup-key / lock / COPY-03 keys of s10-account (task 4). flow/settings
  touches other rows of that file (one value per line), so git merges both.

## 1. flow-gate (D61)
- planNeeded.message (all 12): says that subscribing completes the approval ("Tap Approve to see the plan; once you
  subscribe, the request is approved"), so she knows there is no second step; "every new client after" -> "from now
  on"; ar neutral (was "اضغط"). Comment updated; Swift defaultValue updated to the new en.
- planNeeded.title, heldForPlan.title/.message: read well in all languages, unchanged (calm, honest, no plan talk
  beyond the fact). Checked: "Approve" matches bookingRequest.approve in every language (fr Accepter, de Zusagen,
  tr Onayla, hi मंज़ूर करें, ar موافقة).

## 2. Decisions
- COPY-01 ar: neutral address for everyone (verbal noun on buttons, يُرجى/يمكن/يلزم + verbal noun in sentences,
  verbal-noun questions, no harakat that gender ـك). Reason: mostly women, but many men in the Gulf markets (barbers);
  a masculine generic is cold, a feminine one excludes them; MSA neutral is natural and was already docs/07 §1.
- COPY-02 pt-BR: ficha = the client's whole record and, in the plural, everything she keeps; registro = one visit's
  written record and log entries; ficha de saúde = health form; never prontuário (clinical); selado, never lacrado.
  The glossary only had "treatment record = Registro", which is right for one visit; added "client record = Ficha".
- check-strings: COPY-01 rule (gendered commands and 2nd-person verbs, both genders, with or without harakat; app and
  web), COPY-02 rules (prontuário, lacrado, "registro da cliente", "ficha do atendimento"). Keys not yet rewritten are
  exempt through COPY_PENDING in scripts/check-strings.py; remove each key there when it is rewritten.
  Branches merging after this one can trip these rules with new strings: fix the string, do not extend COPY_PENDING.

## 3. Left for a later pass (files other agents were editing)
COPY_PENDING (enforced, 47 keys): account.delete.confirm.title, account.delete.done.appleRevocation, account.delete.error, account.error.nameEmpty, account.error.save, aiSettings.fields.detail, aiSettings.review.detail, alerts.mailbox.unopened.message, bk11.keepLink, bk6.help.spam, cl3.guestsUnavailable, cl3.offerUnavailable, clientProfile.record.export, export.delivery.subtitle, export.error, exportRecord.audience.doctorHint, exportRecord.error.export, exportRecord.error.load, exportRecord.intro, exportRecord.ready.message, exportRecord.title, help.section.person, help.topic.bookingLink.answer, help.topic.deleteClient.answer, ics.page, incident.error.load, incident.error.save, incident.needsSymptom, incident.save, incident.saved.message, incident.saved.title, integrations.instagram.subtitle, languageRegion.error.save, notificationSettings.error.save, notificationSettings.subtitle, plan.buy.choose, plan.error.unavailable, plan.notice.failed, plan.section.choose, recordHistory.correction.reasonMissing, recordHistory.error.load, recordHistory.error.retry, recordHistory.error.save, recordHistory.error.title, recordHistory.loading, recordHistory.missing.message, recordHistory.title.

Also to rewrite (ar gendered forms the check cannot see, found by scan; a few may be false positives):
account.delete.offer.message, export.pdf.privacy, integrations.apple.denied, integrations.apple.subtitle, integrations.subtitle, integrations.whatsapp.messages, integrations.whatsapp.subtitle, languageRegion.section.language.subtitle, languageRegion.section.pageLanguages.subtitle, notificationSettings.reminders, notificationSettings.section.forYou, plan.notice.purchased, privacy.clientData.note, privacy.photos.subtitle, privacy.retention.subtitle, aiSettings.does.3, aiSettings.subtitle, aiSettings.where.footer, recordHistory.error.dismiss, recordHistory.trail.fromManual, alerts.mailbox.dismiss, alerts.mailbox.request.message.

pt-BR, s10-account (registros/fichas by meaning): export.include.records.subtitle "Todas as fichas" -> "Todos os
registros"; export.pdf.counts "%3$lld fichas" -> "registros"; help.topic.deleteClient.answer "prontuário" ->
"registros" (pending). s7-record: every "prontuário" -> "ficha" (exportRecord.*, recordHistory.*, incident.*,
clientProfile.record.export).

Other languages, same split not yet applied (outside COPY-02): de "Felder der Akte" / it "Campi della scheda" /
fr "Champs de la fiche" name the visit-record fields with the client-record word (glossary: de Behandlungseintrag,
it scheda del trattamento, fr fiche de soin); fr mixes dossier and fiche for the client record; hi uses feminine
verb forms to the professional in some strings (e.g. visitForm.leave.message "सकती हैं") while the rest says सकते हैं.

## For a product decision
- privacy.where.icloud "Not in iCloud": true for Bello Hub's own storage, but with iCloud Backup on, her encrypted
  records travel in her iPhone backup (docs/06 §4.3). The subtitle now says "Bello Hub keeps no copy there"; the title
  could become "No Bello Hub copy in iCloud" if the owner wants it exact.

## Final checks (2026-11-25)
- merge-strings: 2700 strings, 53 batches. scripts/check-strings.sh --final: passed (web style included; web files
  not touched, so npm run check:i18n not needed).
- scripts/test.sh fast: Passed, 2658 tests, 0 failed.
- scripts/check-warnings.sh: zero warnings on simulator, device, Release and the test targets.
- Not run: UI tests (no code path changed; one Swift defaultValue).
