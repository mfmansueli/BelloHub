//
//  FormImportAddRow.swift
//  BelloHub
//

import SwiftUI

/// "Add" at the end of the review (F3c-mais, D225): the native menu of the builder's Add, so what the paper lacks is
/// added right here: a question, a section, photos, files or a signature, each only while the form has room for it
/// (`FormItemRules`). The health form takes only questions of its own. The new item opens in its editor.
struct FormImportAddRow: View {
    let viewModel: FormImportViewModel
    let onAdd: (CustomFormQuestion) -> Void

    private var items: [FormItemKind] {
        viewModel.kind == .health ? [.question] : FormItemKind.allCases
    }

    var body: some View {
        Section {
            Menu {
                ForEach(items, id: \.self) { item in
                    Button { add(item) } label: {
                        Label { Text(item.title) } icon: { Image(icon: item.icon) }
                    }
                    .disabled(!viewModel.canAdd(item))
                    .accessibilityIdentifier("formImport.add.\(String(describing: item))")
                }
            } label: {
                Label { Text("formImport.add") } icon: { Image(icon: .plus) }
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.roseText)
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .accessibilityIdentifier("formImport.add")
        } footer: {
            Text("formImport.add.hint")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
        }
    }

    private func add(_ item: FormItemKind) {
        guard var question = viewModel.newItem(item) else { return }
        // The health form's own questions are answered in its three ways; a new one starts on yes or no.
        if viewModel.kind == .health { question = CustomFormRules.withKind(.yesNo, question) }
        onAdd(question)
    }
}
