//
//  SoftwareLicensesView.swift
//  BelloHub
//

import SwiftUI

/// The license texts of the software of others the app carries, as their authors wrote them (English). Pushed from
/// Help.
struct SoftwareLicensesView: View {
    private let paragraphs: [String]

    init(paragraphs: [String] = PhoneLicenses.paragraphs()) {
        self.paragraphs = paragraphs
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.md) {
                ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, paragraph in
                    Text(verbatim: paragraph)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("help.licenses.paragraph.\(index)")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
            // The texts are English in every language.
            .environment(\.layoutDirection, .leftToRight)
        }
        .background(Palette.bg)
        .navigationTitle(Text("help.licenses.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("help.licenses")
    }
}

#if DEBUG
#Preview {
    NavigationStack { SoftwareLicensesView() }
}
#endif
