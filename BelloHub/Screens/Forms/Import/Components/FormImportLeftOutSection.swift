//
//  FormImportLeftOutSection.swift
//  BelloHub
//

import SwiftUI

/// "Left out (3)": the lines that did not become questions, collapsed, each with why (the app already asks for name,
/// date and signature; a heading or a paragraph is text, not a question). Shared by both reviews.
struct FormImportLeftOutSection: View {
    let leftOut: [FormImportLeftOut]
    @State private var isExpanded = false

    var body: some View {
        Section {
            DisclosureGroup(isExpanded: $isExpanded) {
                ForEach(leftOut) { line in
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: line.text)
                            .font(Typography.callout)
                            .foregroundStyle(Palette.ink)
                        Text(reason(line.reason))
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("formImport.leftOut.\(line.line)")
                }
            } label: {
                Text(LocalizedStringResource("formImport.leftOut.title", defaultValue: "Left out (\(leftOut.count))"))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
            }
            .accessibilityIdentifier("formImport.leftOut")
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
