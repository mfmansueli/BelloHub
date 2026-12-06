//
//  FormImportQuestionSheet.swift
//  BelloHub
//

import SwiftUI

/// One imported question, to fix before saving: its words, how it is answered (a native menu), and its choices when it
/// has its own. A native `List` so a choice is swiped away and added in place. The health form's own questions offer
/// only the kinds the health form has (yes or no, choices, text).
struct FormImportQuestionSheet: View {
    static let formKinds = FormsWording.kinds
    static let healthKinds: [FormQuestionKind] = [.yesNo, .singleChoice, .text]

    @State private var question: CustomFormQuestion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    let kinds: [FormQuestionKind]
    let onSave: (CustomFormQuestion) -> Void
    let onDelete: () -> Void

    init(
        question: CustomFormQuestion, kinds: [FormQuestionKind] = FormImportQuestionSheet.formKinds,
        onSave: @escaping (CustomFormQuestion) -> Void, onDelete: @escaping () -> Void
    ) {
        _question = State(initialValue: question)
        self.kinds = kinds
        self.onSave = onSave
        self.onDelete = onDelete
    }

    private var canSave: Bool {
        !question.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(text: $question.text, axis: .vertical) { Text("formImport.question.prompt") }
                        .font(Typography.bodyStrong)
                        .accessibilityIdentifier("formImport.question.text")
                } header: {
                    Text("formImport.question.textHeader")
                }
                Section {
                    MenuRow(
                        title: "formImport.question.kind", selection: kindBinding,
                        value: FormsWording.kind(question.kind).resolved(in: locale)
                    ) {
                        ForEach(kinds) { kind in
                            Text(FormsWording.kind(kind)).tag(kind)
                        }
                    }
                    .accessibilityIdentifier("formImport.question.kindMenu")
                }
                if question.kind.hasOwnOptions { optionsSection }
                Section {
                    Button(role: .destructive) {
                        onDelete()
                        dismiss()
                    } label: {
                        Text("formImport.question.delete")
                    }
                    .accessibilityIdentifier("formImport.question.delete")
                }
            }
            .navigationTitle(Text("formImport.question.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("formImport.question.close")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        onSave(question)
                        dismiss()
                    }
                    .disabled(!canSave)
                    .accessibilityIdentifier("formImport.question.save")
                }
            }
        }
    }

    private var optionsSection: some View {
        Section {
            ForEach($question.options) { $option in
                TextField(text: $option.text) { Text("formImport.question.optionPrompt") }
                    .accessibilityIdentifier("formImport.question.option")
            }
            .onDelete { question.options.remove(atOffsets: $0) }
            Button {
                question.options.append(FormOption(text: ""))
            } label: {
                Label { Text("formImport.question.addOption") } icon: { Image(icon: .plus) }
            }
            .accessibilityIdentifier("formImport.question.addOption")
        } header: {
            Text("formImport.question.options")
        }
    }

    /// Changing the kind keeps the words; the answers follow the builder's rule (`CustomFormRules.withKind`).
    private var kindBinding: Binding<FormQuestionKind> {
        Binding(
            get: { question.kind },
            set: { question = CustomFormRules.withKind($0, question) }
        )
    }
}
