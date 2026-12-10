//
//  ConsentPaperSourceSection.swift
//  BelloHub
//

import SwiftUI

/// Above the text of a new consent (F5a, F5c, D226): "Scan paper" and "From a file" while there are no words yet;
/// "Reading…" while the paper is read; why it could not be read; and once read, "Check the text: it was read from
/// paper", with how many words to check.
struct ConsentPaperSourceSection: View {
    let viewModel: ConsentEditorViewModel
    @Binding var start: FormImportStart?

    var body: some View {
        if viewModel.canReadPaper || viewModel.isReadingPaper || viewModel.paperError != nil
            || viewModel.paper != nil {
            Section {
                if viewModel.canReadPaper { buttons }
                if viewModel.isReadingPaper {
                    ProgressView { Text("formImport.reading") }
                        .accessibilityIdentifier("consentEditor.paper.reading")
                }
                if let error = viewModel.paperError {
                    InlineNotice(style: .warning, title: Text(FormImportWording.error(error)))
                        .accessibilityIdentifier("consentEditor.paper.error")
                }
                if viewModel.paper != nil { check }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
        }
    }

    private var buttons: some View {
        FittingRow(spacing: Spacing.sm, fillsWidth: true) {
            if FormImportSourcePicker.canScan() {
                button(.scan, title: "consentScan.scan", icon: .scan, identifier: "consentEditor.paper.scan")
            }
            button(.files, title: "consentScan.file", icon: .document, identifier: "consentEditor.paper.file")
        }
    }

    private func button(
        _ source: FormImportStart, title: LocalizedStringKey, icon: Icon, identifier: String
    ) -> some View {
        Button { start = source } label: {
            Label { Text(title) } icon: { Image(icon: icon) }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier(identifier)
    }

    /// "Check the text: it was read from paper." and, while some remain, "2 words to check".
    private var check: some View {
        let count = viewModel.wordsToCheck.count
        return InlineNotice(
            style: .info, title: Text("consentScan.check"),
            message: count > 0
                ? Text(LocalizedStringResource("consentScan.check.words", defaultValue: "\(count) words to check"))
                : nil
        )
        .accessibilityIdentifier("consentEditor.paper.check")
    }
}
