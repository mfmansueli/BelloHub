//
//  HealthOwnQuestionDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The question before one of her own health questions is deleted (D363: Delete asks first), shared by the swipe and
/// the long press on the list and by her question's sheet: one rule per item. The app's questions are never offered
/// for deletion; they switch off. Answers already given keep the question in the version they answered (D131).
private struct HealthOwnQuestionDeletionDialog: ViewModifier {
    @Binding var question: HealthOwnQuestion?
    let anchor: ConfirmationAnchor
    let onConfirm: (HealthOwnQuestion) -> Void

    func body(content: Content) -> some View {
        content.deletionDialog(
            $question,
            anchor: anchor,
            title: { _ in Text("formQuestion.delete.confirm") },
            message: { _ in Text("formTemplates.own.deleteMessage") },
            confirm: DeletionConfirm(
                title: "formTemplates.own.delete", identifier: "formTemplates.own.deleteConfirmButton"
            ),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting `question` (set it to present the dialog); calls `onConfirm` when she agrees.
    /// `anchor`: as `deletionDialog`'s.
    func healthOwnQuestionDeletionDialog(
        _ question: Binding<HealthOwnQuestion?>, anchor: ConfirmationAnchor = .control,
        onConfirm: @escaping (HealthOwnQuestion) -> Void
    ) -> some View {
        modifier(HealthOwnQuestionDeletionDialog(question: question, anchor: anchor, onConfirm: onConfirm))
    }
}
