# VISIT-1 WIP (paused 2026-11-30 by the coordinator)

Branch flow/w5-visit, merged with layout-tweaks at 7ed64d12 (KIT-1, NOTICE-1 step 1, APPT-1).

## Done (committed, builds; check-strings, check-ui-patterns, check-project-settings green)
- Draft time on the phone's clock (Formatters.onPhoneClock); "Keep writing" drawn in the close question.
- Visit form as the prototype: ClientSummaryHeader, service/plan rows with Change + VisitServiceSheet/VisitPlanSheet,
  Dictate / Use as base stacked, photo tiles, three sections, VisitFieldLabel with "Needed", always chips
  (OptionChipsPicker + showsTitle), result and Come back in as chips, reaction field on demand.
- Review: Use / Don't use, Add to record (ReviewMerge.result). Saved: chips, Next steps rows, Summary.
- Camera: Before/After/Progress segments, previous-photo tag, "Who can see it" segments.
- Notice levels (D125) in Treatment and Visit detail. Strings w5-visit + w5-visit-2 (copywriter + translator), merged.
- D129, DESIGN.md, docs/flows/daily-work.md rows. Unit tests + VisitFormRowsSnapshotTests written.

## Not yet run (the xcodebuild queue never reached this worktree)
scripts/test.sh only BelloHubTests/{FormattersPhoneClockTests,TreatmentFlowPhoneClockTests,ReviewMergeTests,
SavedNextStepsTests,TreatmentFlowTopCardTests,TreatmentFlowVoiceTests,VisitReactionFieldTests,VisitRecapTests,
VisitReturnChoicesTests,VisitServiceLineTests,TreatmentFlowViewModelTests,ManualFormTests,TreatmentChoiceLayoutTests,
VisitDetailViewModelTests,VisitFormRowsSnapshotTests,ClientKitSnapshotTests,TreatmentFlowContrastTests,
NavigationTitleFitTests,SecondaryTextFitTests} BelloHubUITests/TreatmentFlowUITests — then fix failures in one pass.

## Left
1. Run the tests above; zero warnings after the APPT-1 merge.
2. Visit detail per prototype: "Record" header link Edit (<24 h) / Correct; corrections through KIT-1's
   ChangeConfirmSheet + BeforeAfterView (field chips, Reason chips, "Corrected <rel> · <why>"); "After the visit"
   section with "+ Log a reaction"; Incident reaction chips (OptionChipsPicker).
3. Delete-draft confirmation through the kit's removalDialog.
4. Shots (pt-BR/en/de/ar, default/AX3, dark/light, SE/Pro Max) into the w5-visit-shots folder, fix, reshoot.
5. Prune old keys (treatmentFlow.review.keepAll/pending/toForm/keep/drop, visitForm.finalize, sameAsLast) with
   merge-strings.py --prune once nothing names them.
