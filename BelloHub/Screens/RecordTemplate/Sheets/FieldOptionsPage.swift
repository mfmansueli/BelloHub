//
//  FieldOptionsPage.swift
//  BelloHub
//

import SwiftUI

/// The options of a field that exists (8G): the same rows as a new field's, one step in from the editor's "Options"
/// row. They are the editor's draft, saved with it.
struct FieldOptionsPage: View {
    @Binding var answers: [String]
    let error: LocalizedStringKey?

    var body: some View {
        List { FieldOptionsSection(answers: $answers, error: error, showsTitle: false) }
            .listStyle(.insetGrouped)
            .listSectionSpacing(Spacing.sm)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text("recordField.options.title"))
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    @Previewable @State var answers = ["Normal", "Oleosa", "Seca"]
    NavigationStack { FieldOptionsPage(answers: $answers, error: nil) }
}
