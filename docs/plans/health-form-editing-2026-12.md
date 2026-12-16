# The free health form: see and edit it (D364)

Approved by the owner on 2026-12-15 ("gostei da sua sugestão"). Queued after W10. No canvas for now: build it with the
app's existing editors and rows.

## Today

More › Forms and consents › Health form › Questions you ask (`Screens/Health/FormTemplates`):
- The app's questions show only by their short name, each with a switch. The wording the client reads appears only in
  "See it as the client does".
- Her own questions ("Your questions") can be added and edited.
- Nothing can be put in order.

## To build

1. The health form's screen lists every question written in full, in the order the client sees them. The app's questions
   and hers go in one list.
2. Free on every plan:
   - switch any question off or on;
   - put the questions in order;
   - add, edit and delete her own questions.
3. The app's questions can be switched off and moved, but their wording stays. They are translated into the page's
   fourteen localizations, and the allergy question feeds Important to know. To word one differently, she switches it off
   and writes her own.
4. It is never locked. Each save is a new version (D131), and an answer keeps the version it answered.
5. The rows follow D363 (swipe: Edit, then Delete for hers or Switch off for the app's; the same in the long-press menu).
6. Check the booking page's health step, client mode ("Fill in here", "Update here") and the answer page with a reordered
   form and a deleted question of hers: the order follows her list; an old answer still shows its question.

## Built (2026-12-16, branch feat/w11, on top of feat/w10)

- **Model.** `HealthFormTemplate.questionKeys` now places every asked question, the app's and hers (`own.`), in the
  client's order. `allQuestionKeys` is the one reader of that order; a version stored before D364 reads as before
  (the app's, then hers). `HealthFormTemplateRules.edited(_:asking:…)` takes the ordered list; a move alone is the next
  version, and `accepts` compares the order. The import adds matched questions after what she asks, hers last.
- **Readers that follow her order with no change of their own:** the booking page (`PublishPayloads.intake`; the
  page renders `intake.questions` in array order), "Fill in here" / "Update here" (`ClientModeHealth`), the answer
  list (`HealthAnswerSummary`, by the version answered), the question counts.
- **Screen.** One native list (`FormTemplatesContentView`): the app's questions as switches showing the client's
  sentence and how it is answered; hers open her editor. D363: the app's switch off from the leading swipe, hers have
  Edit and Delete trailing; the long press holds Move up, Move down, Move to top and the row's actions (no drag, as in
  What to record). Switched-off app questions wait under "Switched off"; one switched back on returns to its place, or
  comes last if it was off when she opened the screen (`HealthFormTemplateRules.askingAgain`).
- **Delete asks first** (D363, and `check-ui-patterns.py` rule 8 requires it), from the row and from her question's
  sheet (`healthOwnQuestionDeletionDialog`); once saved, answers already given keep it in their version.
- **Copy:** `formTemplates.orderNote`, `offNote`, `section.off`, `own.deleteMessage` (new); `askHelp`, `versionNote` rewritten
  (copywriter, translator, LANG-70, glossary "ready-made question").
- **Tests:** `HealthFormTemplateOrderTests`, new cases in `FormTemplatesViewModelTests`, `HealthOwnQuestionTests`
  (booking page order), `ClientModeHealthTests` (Update here order), `HealthAnswerSummaryTests` (an old answer keeps a
  question since deleted), `FormImportHealthRulesTests`; UI `FormTemplatesUITests.testHerQuestionMovesAmongTheAppsAndDeletes`.
- **Verified:** Fast 6110/0, check-warnings zero, strings check, `FormTemplatesUITests` 4/4, capture FO-11 and FO-28
  in pt-BR dark (the list, "Desativadas", the notes, the months menu). The same walk misses FO-06 to FO-10: it taps
  `forms.template.*`, an identifier the app dropped on 2026-12-09 (004df3490), so that walk is stale, not D364.
- **Open (product, not built):** if she switches off the app's allergy question, the form stops feeding Important to
  know with allergies; she still writes them in the record. The copywriter flagged it; no line was added.
