# VISIT-1: "Log visit" and the visit details as the approved prototype (D129)

Branch flow/w5-visit (layout-tweaks merged: KIT-1, APPT-1, FIX-1, FORMS-A).

## Done
- Draft time on the phone's clock (`Formatters.onPhoneClock`); "Keep writing" drawn in the close question.
- Visit form: ClientSummaryHeader, service/plan rows with Change (VisitServiceSheet/VisitPlanSheet), Dictate / Use as
  base stacked, photo tiles, three sections, VisitFieldLabel with "Needed", always chips (OptionChipsPicker +
  showsTitle), result and Come back in as chips, reaction field on demand.
- Review: Use / Don't use, Add to record (ReviewMerge.result). Saved: chips, Next steps rows, Summary with Open.
- Camera: Before/After/Progress segments, previous-photo tag, "Who can see it" segments.
- Visit details: Add correction / Edit on the kit's ChangeConfirmSheet (field chips, before → after, quick reasons);
  "Corrected <relative day> · <reason>" under a corrected field (VisitCorrectionMarks). Reaction note: symptoms, area
  and actions as OptionChipsPicker chips. Delete draft asks again with the kit's removalDialog (D129 i-k).
- Notice levels (D125) in Treatment and Visit details. Strings w5-visit, -2, -3 (copywriter + translator). Old keys
  pruned (treatmentFlow.review.keepAll/pending/toForm/keep/drop/badge/hint, visitForm.finalize, sameAsLast).
- check-strings reads a ChangeConfirmSheet's `intro:` as a screen intro (personalization.rename.message listed).

## Tests
Unit + snapshots (79) green; TreatmentFlowUITests, RecordUITests correction, ClientRecordUITests locked visit green
after one fix pass (container identifiers swallowed children; dialogs need firstMatch).

## Left / for others
- The kit's reason field prompt reads "Optional: why it changed" (changeConfirm.reason.prompt) while a locked record
  needs a reason: KIT owner to add a prompt parameter or a required variant.
- Visit details' "After the visit" section with "+ Log a reaction" stays in the menu and the links card (not moved).
