# Rerun after the audit-fix merges (started 2026-12-01 13:48)

## Unit: snapshots and policy (13:48)
Result: Failed: 12 passed, 2 failed, 0 skipped, 0 expected failures in 121 s
  failed: SegmentedChoiceRowSnapshotTests/sweep()
    Issue recorded: SegmentedChoiceRow · record sections: “Informações” is cut off with an ellipsis, in 10 of 126 cells: pt-BR · accessibility3 · 375 · contrast; pt-PT · accessibility3 · 375 · light; es-MX · accessibility3 · 375 · dark and 7 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/build/snapshots/SegmentedChoiceRow/01-record-sections-truncated-pt-BR-accessibility3-375-contra
  failed: SegmentedChoiceRowSnapshotTests/twoRows()
    Issue recorded: SegmentedChoiceRow · record sections: “Informações” is cut off with an ellipsis, in 6 of 48 cells: pt-BR · accessibility1 · 375 · light; pt-BR · accessibility1 · 375 · dark; pt-BR · accessibility3 · 375 · light and 3 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/build/snapshots/SegmentedChoiceRow/01-record-sections-truncated-pt-BR-accessibility1-375-light.png

## Audits 1/2 (13:50)
Result: Passed: 13 passed, 0 failed, 0 skipped, 0 expected failures in 2406 s

## Audits 2/2 (14:30)
Result: Failed: 10 passed, 2 failed, 0 skipped, 0 expected failures in 4191 s
  failed: ClientsAuditUITests/testClientsAtDefaultSize()
    failed - [en edit] dynamicType: March (107.0, 821.1666666666666, 49.333333333333314, 22.33333333333337) -- Dynamic Type font sizes are partially unsupported: User will not be able to change the font size of this SwiftUI.AccessibilityNode
  failed: TreatmentFlowAuditUITests/testFlowAtDefaultSize()
    failed - [de camera] dynamicType: Nur bei diesem Besuch gespeichert, nicht in deiner Fotomediathek (22.0, 598.0, 358.0, 39.33333333333337) -- Dynamic Type font sizes are partially unsupported: User will not be able to change the font size of this SwiftUI.AccessibilityNode

Finished 2026-12-01 15:41. Result bundles in build/results/.

## To fix (summary)
1. SegmentedChoiceRow, record sections: "Informações" truncated at AX1/AX3 on 375 pt (pt-BR, pt-PT, es-MX…). Introduced by the audit-final change (AX sizes use one line of 56 pt SegmentGrid cells); the row must wrap or stack instead of truncating.
2. ClientsAudit default size, client edit: the date picker month ("March") does not scale with Dynamic Type (likely the compact DatePicker inside the new DateFieldRow, or the birthday field). Check DateFieldRow.
3. TreatmentFlowAudit default size, German camera: the privacy line under the preview does not scale (CameraFrameLayout ViewThatFits). Superseded by the camera rewrite (docs/plans/camera-photos-posts-2026-12.md, D143h): fix there.
4. PolicyViewModelTests.cancelControls: passes alone, failed twice inside the whole fast suite (flaky; possible out-of-order save).
Everything else of the 25 audit failures passes now (23/25).
