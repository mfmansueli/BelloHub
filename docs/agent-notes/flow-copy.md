# flow-copy (copywriter slice)

Branch flow/copy, based on flow-completeness. Values and developer comments only; no Swift, no key or placeholder change.

## 1. Health and records copy: organizer, not clinician (done)
Every pre-visit check and scheduling warning about health now compares what the client wrote on the health form with
what the professional flagged on the service, or repeats what she recorded (patch tests). No "checked", "no
contraindications", "not suitable", "review first", "before you treat".

Keys rewritten (all fourteen localizations, comments updated):
- preVisit.contra.warning, preVisit.contra.clear, preVisit.contra.noForm
- preVisit.patch.clear, preVisit.patch.reaction
- scheduling.warning.contraindication.title / .message, scheduling.warning.noForm.message
- scheduling.warning.patchReaction.title / .message
- Glossary alignment (patch test = tr "alerji testi", id "uji alergi", hi "एलर्जी टेस्ट"; health form ar "استمارة صحية"):
  onb.record.intake.patchTestLog, health.section.patchTests, health.patch.empty, health.patch.record, patch.save,
  preVisit.patch.notRequired, preVisit.patch.missing, preVisit.patch.observing, preVisit.form.none (ar).

Searched and left as they are (already factual): web/src/i18n (bk7.noteWarn, cl5.* check-in options), e-mail and
server texts in firebase/functions (no health wording), help topics, services.contra.* (her own settings),
appointment.allergy, clientKnowledge.allergies.footer, newAppointment.incomplete.message.

### For the coordinator (code, not copy)
- PreVisitChecksCard.swift and SchedulingWarningText.swift still carry the old English as defaultValue
  ("not suitable", "Checked against ... no contraindications", "Review it before you treat"). The catalog wins at
  runtime, but the next developer reads the old wording: replace the defaultValues with the catalog en text.
- PreVisitChecksCard shows the .clear contraindication line and the patch "no reaction" line with the .good (green)
  tone. Green next to a health comparison reads as "cleared". Suggest the neutral tone for both.
- preVisit.contra.minor ("Form filled in for a minor") and scheduling.warning.contraindication.minor ("Under 18") are
  list items inside the new "On the health form: %2$@" lines; they read correctly, no change needed.

## 2. Review of the copy added on this branch since main (done)
Reviewed the 63 new keys (flow-booking, flow-session, flow-visit) and the 12 changed ones (booking-confirmation,
s1-design-system, s10-account, s3-shell, s5-booking) plus the three web keys (bk5.guestTotal, cl3.guestsUnavailable,
cl3.offerUnavailable). Web keys read well in all fourteen and keep Sie/Anda: unchanged.

Changed:
- syncNotice.waiting (all): "We will try again by ourselves" was awkward; now says Bello Hub keeps trying on its own.
- onlineBooking.status.waiting (all): shorter, and no gendered "conectada/ligada/connessa/connectée" for the professional.
- publish.blocked.needsService (en, pt-BR): plain next step ("Switch on a service and clients can book again").
- bookingSettings.requirements.workplaceOptional (pt-BR): "se as clientes forem até você".
- appointment.moveRefused.title (en, pt-BR), alerts.moveRefused.title (en), alerts.moveRefused.message (en, pt-BR),
  appointment.moveRefused.timeTaken (en, pt-BR), appointment.moveRefused.refused (all): "move" -> "new time"; "the booking
  site" -> "your booking page", the name she sees in More.
- alerts.overlap.message (en, pt-BR, pt-PT, es-MX, id, ar), alerts.activity.moved (en, pt-BR, pt-PT, es-MX): glossary
  "reschedule" (Remarcar, Reprogramar, Jadwalkan ulang, إعادة جدولة).
- alerts.activity.more (it): "agenda", the Italian calendar tab name.
- otherWorkspace.message (pt-BR): no gendered "conectado". otherWorkspace.erase.confirmMessage (en, pt-BR): said
  clearly that she cannot export them while signed in with this Apple ID. otherWorkspace.erase.error (en, pt-BR, ar):
  plain "Could not erase the other workspace".
- visitForm.saved.bookingOpen / bookingCompleted (all): "This visit's booking is still marked as booked" -> "This
  appointment is not marked completed yet", matching the Mark completed button.
- treatmentFlow.booking.* and visitDetail.linkBooking(.title) (en, it, de, hi, ar): glossary "appointment" (a calendar
  entry), not "booking" (the online act); these link a record to any appointment, also manual ones.
- privacy.where.icloud (pt-BR, pt-PT, es-MX, es, it): "Fora do iCloud" instead of the literal "Não no iCloud".
- tr: booking page is "Randevu sayfası" (the More row) in the six new strings that said "Rezervasyon sayfası".

## 3. Left alone (other agents)
clientForm.confirm*, the lock grace texts (not on this branch yet), and per the coordinator's scope change every
recovery-key / 12-words text: recoveryKey.*, locked.noWords, locked.restoreKey, help.topic.recoveryKey*,
help.topic.whereData*, home.recoveryKey.*, more.row.privacy.keyNotSaved, privacy.where.icloud.subtitle.
What I would change there, for whoever owns them next:
- locked.noWords pt-BR says "lacrados"; the glossary term is "selados".
- privacy.where.icloud.subtitle and help.topic.whereData.answer say "yet" / "por enquanto" / "ainda" about an iCloud
  copy: that hints at a feature not shipped. Drop "yet" unless the copy is planned and dated.
- home.recoveryKey.message: "If it ever loses its key" is engineer talk; she does not know the iPhone has a key.

## Notes for later (outside this slice)
- ar: second person to the professional is mixed across the catalog (masculine "حاول", "اختر" ~90 times, feminine
  "حاولي", "اختاري" ~35). docs/07 asks for noun and infinitive forms. A one-pass ar cleanup is worth its own slice.
- pt-BR uses both "ficha" and "registro" for the client record (52 and 89 values); the glossary says "Registro".

## Final state (2026-11-25)
- Commits: 0afb82c (health copy), 37cdb4c (branch copy review), plus this notes update.
- merge-strings: 2713 strings. check-strings.sh --final: passed. web npm run i18n: 14 localizations, 434 keys, 0 problems
  (npm ci was run in web/ of this worktree; node_modules is ignored).
- scripts/test.sh fast: passed, 2646 tests, 0 failed.
- Not run: check-warnings.sh and UI tests (no code changed).
