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
