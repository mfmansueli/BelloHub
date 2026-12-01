//
//  QuickReplyPicker.swift
//  BelloHub
//

import SwiftUI

/// "Quick reply" on a message sheet (D108): one row with the chosen reply's name that pushes the list of her replies
/// (`QuickReplyChoiceList`), "New reply" first. Her replies grow, so they are a list on its own screen and not cards
/// or chips on the sheet; the message stays on the sheet under the row. Used by the visit's message (3.6) and the
/// client's message. A reply of hers deleted from the list leaves the choice (`onDeleted`).
struct QuickReplyPicker: View {
    let replies: [QuickReply]
    let selectedID: UUID?
    /// `messageClient` or `clientMessage`: the row is `<idPrefix>.replyRow`, the list's rows
    /// `<idPrefix>.reply.<index>`.
    let idPrefix: String
    let onSelect: (QuickReply) -> Void
    let onClosedEditor: (_ before: Set<UUID>) -> Void
    var onDeleted: (UUID) -> Void = { _ in }

    var body: some View {
        ChoiceLink(
            title: LocalizedStringResource("messageClient.replyRow", defaultValue: "Quick reply"),
            value: replies.first { $0.id == selectedID }?.title,
            identifier: "\(idPrefix).replyRow"
        ) {
            QuickReplyChoiceList(
                replies: replies, selection: selection, idPrefix: "\(idPrefix).reply", onClosedEditor: onClosedEditor,
                onDeleted: onDeleted
            )
        }
        .belloCard(cornerRadius: Radius.tile)
    }

    private var selection: Binding<UUID?> {
        Binding(
            get: { selectedID },
            set: { id in
                if let reply = replies.first(where: { $0.id == id }) { onSelect(reply) }
            }
        )
    }
}
