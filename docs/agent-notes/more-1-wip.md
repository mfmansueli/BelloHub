# MORE-1 status (resumed and finished 2026-11-30)

Branch flow/w5-more, worktree .claude/worktrees/w5-more. layout-tweaks merged last at 9927987c (KIT-1 final, APPT-1,
FIX-1 D124).

## Done
- D130: Ficha e atendimento (tabs, one field editor), Respostas salvas (one list per field, usage, BeforeAfterView on
  every rename, removalDialog), Etiquetas, Importar, NoticeStack, MoreOptionsDisclosure, More rows (SettingsRow;
  "Personalização" became "Respostas salvas").
- After the resume: kind chips kept their ids (`.contain` on the FlowLayout), "só <services>" on its own line, tests
  follow the empty list and the restore that closes the editor, de *Anamnese* (LANG-25), review shots tool
  `MoreClientsReviewUITests` (three parts; KIT-1's `ClientKitReviewUITests` follows Respostas salvas).

## Open (not MORE-1's to fix)
- SNAP-1 harness: a right-to-left line that wraps is measured with the space at its break past the leading edge; the
  field row's two Arabic AX3 cells are `knownIssue`s in MoreClientRowsSnapshotTests until the harness reads glyph
  bounds.
- de: more.row.forms.subtitle "Gesundheitsfragebogens" (22) breaks at AX3 on the SE (FORMS-A's row);
  appointment.sendHealthForm and preVisit.form.none do not follow the glossary "Gesundheitsfragebogen" (translator).
- Tag suggestions per profession (D130) not built; LANG-02 bans "Campos da ficha" in pt-PT/es (predates D130).
