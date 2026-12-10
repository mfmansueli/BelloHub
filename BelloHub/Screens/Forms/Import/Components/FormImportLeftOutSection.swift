//
//  FormImportLeftOutSection.swift
//  BelloHub
//

import SwiftUI

/// "Not used (3)" (F3c, D225): every line of the paper that is not an item yet, open, with its words as printed and
/// why it was not used (the app already asks for name, date and signature; a heading or a paragraph is text). Nothing
/// is dropped without her seeing it: a tap makes the line a question, which opens to be set. Shared by both reviews.
struct FormImportLeftOutSection: View {
    let leftOut: [FormImportLeftOut]
    let onUse: (FormImportLeftOut) -> Void

    var body: some View {
        Section {
            ForEach(leftOut) { line in
                Button { onUse(line) } label: {
                    ListRowContent(title: Text(verbatim: "“\(line.text)”"), accessories: [.chevron]) {
                        Text(reason(line.reason))
                    }
                }
                .buttonStyle(RowPressStyle())
                .accessibilityElement(children: .combine)
                .accessibilityHint(Text("formImport.unused.hint"))
                .accessibilityIdentifier("formImport.leftOut.\(line.line)")
            }
        } header: {
            Text(LocalizedStringResource("formImport.unused.title", defaultValue: "Not used (\(leftOut.count))"))
                .accessibilityIdentifier("formImport.leftOut")
        } footer: {
            Text("formImport.unused.hint")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
        }
    }

    private func reason(_ reason: FormImportLeftOut.Reason) -> LocalizedStringResource {
        switch reason {
        case .personalDetails: LocalizedStringResource("formImport.leftOut.personal")
        case .notAQuestion: LocalizedStringResource("formImport.leftOut.notQuestion")
        case .pageFurniture: LocalizedStringResource("formImport.leftOut.furniture")
        case .pdfInstruction: LocalizedStringResource("formImport.leftOut.pdfInstruction")
        case .coveredBySignature: LocalizedStringResource("formImport.leftOut.coveredBySignature")
        }
    }
}
