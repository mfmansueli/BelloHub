//
//  FormSendMessagePreview.swift
//  BelloHub
//

import SwiftUI

/// The message before its link, as the client will read it: the address shows only after it exists.
struct FormSendMessagePreview: View {
    let sentence: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "formSend.message")
            MessageBubble {
                Text(verbatim: sentence)
                    .font(Typography.callout)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formSend.message")
            }
            Text("formLink.footnote.lifetime")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Spacing.sm)
                .accessibilityIdentifier("formSend.lifetime")
        }
    }
}
