//
//  FormImportKindSection.swift
//  BelloHub
//

import SwiftUI

/// The top of the review (F3c-tipo, D225): "Type", a native menu picker already on what the rules saw in the paper,
/// with "Pro" under the kinds that need it when she has no Pro (D197). Choosing Consent hands the words to the consent
/// editor (F5c); the line under it says the type was suggested while it still is.
struct FormImportKindSection: View {
    let viewModel: FormImportViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        Section {
            MenuRow(
                title: "formImport.kind.label", selection: kind,
                value: viewModel.kind.title.resolved(in: locale)
            ) {
                ForEach(viewModel.kinds) { kind in
                    label(kind).tag(kind)
                }
            }
            .accessibilityIdentifier("formImport.kindMenu")
        } footer: {
            if viewModel.kind == viewModel.suggestedKind {
                Text("formImport.kind.suggested")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formImport.kind.suggested")
            }
        }
    }

    /// A menu item: the kind, and "Pro" as its second line when she would need the plan for it.
    private func label(_ kind: FormImportKind) -> some View {
        VStack(alignment: .leading) {
            Text(kind.title)
            if viewModel.showsPro(kind) { Text("forms.pro.badge") }
        }
        .accessibilityIdentifier("formImport.kind.\(kind.rawValue)")
    }

    private var kind: Binding<FormImportKind> {
        Binding { viewModel.kind } set: { viewModel.choose($0) }
    }
}
