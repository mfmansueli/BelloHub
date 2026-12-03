//
//  QuickReplyRow.swift
//  BelloHub
//

import SwiftUI

/// One reply in the list: its name and the first line of its message, cut with an ellipsis. The words in curly braces
/// are in her language (`QuickReplyWords`), as in the editor the row opens. It is the label of a button; the caller
/// gives the button its identifier.
struct QuickReplyRow: View {
    let reply: QuickReply

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.row) {
            IconTile(icon: .chat, area: .messages)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: reply.title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(verbatim: QuickReplyWords.shown(reply.text, in: locale))
                    .font(Typography.meta).foregroundStyle(Palette.ink2).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(icon: .forward).iconFont(14, weight: .semibold).foregroundStyle(Palette.ink3)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
