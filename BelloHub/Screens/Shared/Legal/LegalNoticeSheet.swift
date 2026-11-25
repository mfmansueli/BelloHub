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
                Text(LegalTextRenderer.attributed(filledBody))
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.gutter)
                .accessibilityIdentifier("legalNotice.body")
            }
            .background(Palette.bg)
            .navigationTitle(Text(text.notice.title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: { Text("common.close") }
                        .accessibilityIdentifier("legalNotice.closeButton")
                }
            }
        }
        .presentationBackground(Palette.bg)
    }
}
