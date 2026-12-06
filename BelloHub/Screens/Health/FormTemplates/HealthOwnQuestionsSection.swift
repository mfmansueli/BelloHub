//
//  HealthOwnQuestionsSection.swift
//  BelloHub
//

import SwiftUI

/// "Your questions" on the health form settings (canvas 12.2): the questions she wrote, under the catalog's, each
/// with how it is answered, and "+ Add my own question" last. The health form stays free.
struct HealthOwnQuestionsSection: View {
    let questions: [HealthOwnQuestion]
    let onEdit: (HealthOwnQuestion) -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formTemplates.own.section")
            ListCard(dividerInset: Spacing.md) {
                ForEach(Array(questions.enumerated()), id: \.element.key) { index, question in
                    Button { onEdit(question) } label: {
                        ListRowContent(title: Text(verbatim: question.prompt), accessories: [.chevron]) {
                            Text(HealthOwnQuestionWording.kind(question))
                        }
                        .padding(.horizontal, Spacing.md)
                    }
                    .buttonStyle(RowPressStyle())
                    .accessibilityIdentifier("formTemplates.own.question.\(index + 1)")
                }
                Button(action: onAdd) {
                    AddRowLabel(title: "formTemplates.own.add").padding(.horizontal, Spacing.md)
                }
                .buttonStyle(RowPressStyle())
                .accessibilityIdentifier("formTemplates.own.addButton")
            }
            .environment(\.isOnMist, false)
        }
    }
}
