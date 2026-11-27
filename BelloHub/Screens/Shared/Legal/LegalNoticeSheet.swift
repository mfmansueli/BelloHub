//
//  LegalNoticeSheet.swift
//  BelloHub
//

import SwiftUI

/// The terms or the privacy policy, read in a sheet, filled with the operator, the booking site's address and the
/// effective month (`LegalTextValues.forNotice`). A value that is somehow missing is visibly pending in a debug build
/// and absent in a release build (`PendingStyle.forThisBuild`); the word "draft" never appears.
struct LegalNoticeSheet: View {
    let text: LegalNoticeText

    @Environment(\.dismiss) private var dismiss

    private var filledBody: String {
        LegalTextRenderer.fill(
            text.body, values: .forNotice(text, webBaseURL: ServerConfig.current.webBaseURL), pending: .forThisBuild
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    ForEach(Array(LegalTextRenderer.blocks(filledBody).enumerated()), id: \.offset) { _, block in
                        blockView(block)
                    }
                }
                .foregroundStyle(Palette.ink)
                // Speak Selection and the system's reader need selectable text on a long policy (excellence §2).
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.gutter)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("legalNotice.body")
            }
            .background(Palette.bg)
            .navigationTitle(Text(text.notice.title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: { Text("common.close") }
                        .accessibilityIdentifier("legalNotice.closeButton")
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .presentationBackground(Palette.bg)
    }

    // MARK: - Blocks

    /// Titles and section headings are headers for VoiceOver's rotor; a long policy is read section by section.
    @ViewBuilder
    private func blockView(_ block: LegalTextRenderer.Block) -> some View {
        let text = Text(LegalTextRenderer.attributed(block.text))
        switch block.kind {
        case .title:
            text
                .font(Typography.subtitle)
                .accessibilityAddTraits(.isHeader)
        case .section:
            text
                .font(Typography.bodyStrong)
                .padding(.top, Spacing.sm)
                .accessibilityAddTraits(.isHeader)
        case .paragraph:
            text
                .font(Typography.body)
        }
    }
}
