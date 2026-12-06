//
//  FormBuilderSheets.swift
//  BelloHub
//

import SwiftUI

/// What opens over the builder: a question, an indicator, the order, the test and the plan.
struct FormBuilderSheets: ViewModifier {
    @Bindable var viewModel: FormBuilderViewModel

    func body(content: Content) -> some View {
        content
            .belloSheet(item: $viewModel.editedQuestion) { edit in
                if edit.question.kind.isRequest {
                    FormRequestEditorSheet(
                        edit: edit, counts: viewModel.requestCounts(for: edit),
                        suggestions: viewModel.requestSuggestions,
                        onChange: { viewModel.questionDraftChanged($0, number: edit.number) },
                        onSave: { viewModel.save($0) },
                        onDelete: edit.number == nil ? nil : { viewModel.deleteQuestion(edit.question.id) }
                    )
                } else {
                    FormQuestionEditorSheet(
                        edit: edit, scoresPoints: viewModel.draft.scoresPoints, indicators: viewModel.draft.indicators,
                        onChange: { viewModel.questionDraftChanged($0, number: edit.number) },
                        onSave: { viewModel.save($0) },
                        onDelete: edit.number == nil ? nil : { viewModel.deleteQuestion(edit.question.id) },
                        onNext: viewModel.offersNextQuestion(for: edit) ? { viewModel.saveAndNext($0) } : nil
                    )
                }
            }
            .belloSheet(item: $viewModel.editedIndicator) { edit in
                FormIndicatorEditorSheet(
                    edit: edit, maxPoints: viewModel.maxPoints(for: edit.indicator),
                    possiblePoints: viewModel.possiblePoints(for: edit.indicator),
                    canDelete: !edit.isNew && viewModel.canRemoveIndicator,
                    onChange: { viewModel.indicatorDraftChanged($0, isNew: edit.isNew) },
                    onSave: { viewModel.save($0) },
                    onDelete: { viewModel.deleteIndicator(edit.indicator.id) },
                    points: edit.isNew ? nil : points
                )
            }
            .belloSheet(isPresented: $viewModel.showsOrder) {
                FormOrderSheet(
                    title: "formOrder.questions",
                    rows: viewModel.draft.questions.map { FormOrderSheet.Row(id: $0.id, title: $0.text) },
                    move: viewModel.moveQuestions
                )
            }
            .belloSheet(isPresented: $viewModel.showsTest) {
                FormTestView(form: viewModel.testedForm, onBack: viewModel.isReadOnly ? nil : { viewModel.save() })
            }
            .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet() }
    }

    private var points: FormIndicatorEditorSheet.Points {
        let canAdd = viewModel.canAddIndicator
        return FormIndicatorEditorSheet.Points(
            turnOff: { viewModel.turnOffPoints() }, addIndicator: canAdd ? { viewModel.addIndicator() } : nil
        )
    }
}

extension View {
    func formBuilderSheets(_ viewModel: FormBuilderViewModel) -> some View {
        modifier(FormBuilderSheets(viewModel: viewModel))
    }
}
