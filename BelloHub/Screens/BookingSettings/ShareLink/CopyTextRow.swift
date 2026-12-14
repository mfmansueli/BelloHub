//
//  CopyTextRow.swift
//  BelloHub
//

import SwiftUI

/// A text she pastes somewhere (an Instagram bio, a WhatsApp greeting), as a row of "Where to put it" (MR-B6): what
/// it is for, the start of the text in grey, and Copy at the end, which says "Copied" for a moment after it worked.
struct CopyTextRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: LocalizedStringKey
    let text: String
    let isCopied: Bool
    let identifier: String
    let action: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.row) {
            IconTile(icon: icon, area: area)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                // The start of it; VoiceOver reads it whole, and Copy takes it whole.
                Text(verbatim: text).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Button(action: action) {
                Text(isCopied ? "shareLink.copy.done" : "shareLink.copy.short")
            }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier(identifier)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
    }
}
