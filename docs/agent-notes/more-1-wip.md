# MORE-1 WIP (paused 2026-11-30 ~08:35 by the coordinator)

Branch flow/w5-more, worktree .claude/worktrees/w5-more. layout-tweaks (KIT-1 kit, NOTICE-1 step 1, APPT-1) merged at 1b3a837f.

## Done
- D130 contract (RecordFieldPlace, showsInImportant, archivedOptions), Ficha e atendimento (tabs, one field editor),
  Respostas salvas (one list per field, usage counts, BeforeAfterView, removalDialog), Etiquetas, Importar sources/mapping,
  NoticeStack in Record template and Quick replies, MoreOptionsDisclosure shared component, More rows (SettingsRow).
- Copy: copywriter + translator, batch Config/Locale/strings/w5-more.json (84 keys, 14 localizations), check-strings green.
- Docs: D130, DESIGN.md, docs/flows/business-settings.md.
- Run 1 (07:26, whole unit target + MoreUITests, ClientKitUITests, DeleteSwipeCancelUITests): 3930 passed, 7 failed.
  Fixed after it (10d68db5): client "+ Adicionar campo" opened the visit editor (stale @State); Mais opções identifier
  hid Delete/Restore; pt-BR import intro too long; Arabic AX3 snapshot data; ClientKit test scroll.

## Next
1. scripts/test.sh only BelloHubTests/MoreClientRowsSnapshotTests BelloHubTests/SecondaryTextFitTests
   BelloHubTests/FieldAnswerRulesTests BelloHubTests/RecordTemplatePlacesTests BelloHubTests/RecordTemplateChangesTests
   BelloHubTests/SavedAnswersRulesTests BelloHubUITests/MoreUITests BelloHubUITests/ClientKitUITests
   BelloHubUITests/DeleteSwipeCancelUITests --parallel 1 (run 2 was queued, never ran); then scripts/test.sh fast.
2. ImportantToKnowTests/longListCut failed in run 1: KIT-1's test, not touched by MORE-1; check on layout-tweaks.
3. Batch shots (pt-BR, en, de, ar; AX3; dark/light; SE/Pro Max) not taken; 4 en screenshots from run 1 are in the
   session scratchpad w5-more-shots.
4. Owner/coordinator notes: LANG-02 rule ("Campos da ficha" banned in pt-PT/es) predates client record fields;
   more.row.recordFields.split uses two numbers without substitutions; tag suggestions per profession not built (D130).
