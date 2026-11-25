//
//  MailboxRequestCard.swift
//  BelloHub
//

import SwiftUI

/// A client asked for a copy of her data or for its deletion (D30) through her link. When the phone knows whose it
/// is, the card holds the two answers: export her data, and for a deletion, delete it here (the same row as on her
/// edit screen, with its own confirmation; once deleted the request is marked handled). Without a client, she chooses
/// her. "Mark as handled" clears it.
struct MailboxRequestCard: View {
    let item: MailboxAlerts.Item
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        if case .dataRequest(let id, let isDeletion, let name, let phone, let note, let who) = item {
            AlertCard(
                icon: .shield, tone: .peach,
                title: Text(isDeletion ? "alerts.mailbox.delete.title" : "alerts.mailbox.copy.title"),
                message: Text(verbatim: lines([
                    requestText(name: name, phone: phone, matched: who != nil), quoted(note)
                ])),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let who {
                        Button { onAction(.exportData(clientID: who.clientID)) } label: {
                            Text("alerts.mailbox.request.export")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).export")
                        if isDeletion {
                            ClientDeleteDataRow(
                                clientID: who.clientID, firstName: who.firstName,
                                identifier: "alerts.mailbox.\(id).deleteData",
                                onDeleted: { onAction(.resolve(item)) }
                            )
                        }
                        MailboxButtonPair {
                            NavigationLink(value: AgendaRoute.clientRecord(clientID: who.clientID)) {
                                Text("alerts.mailbox.openRecord")
                            }
                            .buttonStyle(.belloTertiary)
                            .accessibilityIdentifier("alerts.mailbox.\(id).openRecord")
                        } trailing: {
                            handledButton(id: id)
                        }
                    } else {
                        Button { onAction(.chooseClient(itemID: id, isForm: false)) } label: {
                            Text("alerts.mailbox.chooseClient")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
                        handledButton(id: id)
                    }
                }
            }
        }
    }

    private func handledButton(id: String) -> some View {
        Button { onAction(.resolve(item)) } label: { Text("alerts.mailbox.handled") }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("alerts.mailbox.\(id).action")
    }

    // MARK: - Words

    /// The name and phone she typed, and what is left to do.
    private func requestText(name: String, phone: String, matched: Bool) -> String {
        let who = BidiIsolate.wrap(name)
        let number = BidiIsolate.wrapLeftToRight(phone)
        if matched {
            return LocalizedStringResource(
                "alerts.mailbox.request.matched",
                defaultValue: "From \(who), \(number). Answer here, then mark this as handled."
            ).resolved(in: locale)
        }
        return LocalizedStringResource(
            "alerts.mailbox.request.unmatched",
            defaultValue: """
                From \(who), \(number). No client on this iPhone has this number: choose the client to answer.
                """
        ).resolved(in: locale)
    }

    private func quoted(_ note: String?) -> String? {
        note.map { "“\($0)”" }
    }

    private func lines(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.joined(separator: "\n")
    }
}
