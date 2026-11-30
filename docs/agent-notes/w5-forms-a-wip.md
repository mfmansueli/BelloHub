# FORMS-A WIP (paused 2026-11-30 by the coordinator)

Done and committed on flow/w5-forms-a: step 1 (03bb9cb8, contract + model), step 2 (64df48a6, vault, FormsService,
templates, Pro rule), step 3 UI (35ff6d0f + c6582497: library, New form, builder, question and indicator editors,
preview, Pro sheet; DESIGN.md, docs/flows 6.14, D131a). layout-tweaks merged at f769f349 (before APPT-1).

Tested after that merge: 53 unit tests (FormsWording, FormBuilderRules, FormsLibraryViewModel, FormBuilderViewModel,
FormsSnapshotTests, SecondaryTextFit, NavigationTitleFit, FormsService, CustomFormRules) and FormsUITests (3) pass;
zero warnings in that build. Fast before the UI (3943/3943) passed.

Next steps:
1. git merge layout-tweaks (APPT-1, D127), then scripts/test.sh fast --sheets (sheets for FormRows/FormEditors under
   build/snapshots) and scripts/test.sh only BelloHubUITests/FormsUITests.
2. Shots (pt-BR, en, de, ar; default and AX3; light and dark; SE and Pro Max) into the scratchpad w5-forms-a-shots
   folder: not taken yet.
3. Pending by decision: Export all of her forms goes with FORMS-C (D131a). FORMS-B: FormResponseCounting, markUsed
   before publishing PublicForm, FormBuilderView(draft:onSaved:) for the send sheet.
