//
//  MailboxRequestCard.swift
//  BelloHub
//

import SwiftUI

/// A client asked for a copy of her data or for its deletion (D30) through her link. The card says when it came and
/// by when the law asks for an answer (D71: `DataRequestDeadline`), and walks the round trip (JOURNEY-01): export her
/// data, for a deletion delete it here (the same row as on her edit screen, with its own confirmation), then Tell
/// <name> (a WhatsApp chat to the number the client typed, with the answer ready; it works after the client is
/// deleted), then Mark as handled, which goes into the answered list on Privacy. Without a client, she chooses her.
struct MailboxRequestCard: View {
    let item: MailboxAlerts.Item
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.openURL) private var openURL
    @Environment(\.locale) private var locale

    var body: some View {
        if case .dataRequest(let id, let isDeletion, let name, let phone, let note, let who) = item {
            let progress = mailbox?.dataRequests[id] ?? DataRequestProgress()
            AlertCard(
                icon: .shield, tone: .peach,
                title: Text(isDeletion ? "alerts.mailbox.delete.title" : "alerts.mailbox.copy.title"),
                message: Text(verbatim: lines([
                    requestText(name: name, phone: phone, matched: who != nil || progress.deletedAt != nil),
                    quoted(note), deadlineText(id: id)
                ] + progressLines(progress))),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let who, progress.deletedAt == nil {
                        answers(id: id, isDeletion: isDeletion, who: who)
                    } else if progress.deletedAt == nil {
                        Button { onAction(.chooseClient(itemID: id, isForm: false)) } label: {
                            Text("alerts.mailbox.chooseClient")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
                    }
                    if progress.canTell {
                        tellButton(id: id, isDeletion: isDeletion, name: name, phone: phone)
                    }
                    if who == nil || progress.deletedAt != nil { handledButton(id: id) }
                }
            }
        }
    }

    // MARK: - Actions

    @ViewBuilder
    private func answers(id: String, isDeletion: Bool, who: MailboxAlerts.Who) -> some View {
        Button {
            mailbox?.noteDataRequest(.exported, itemID: id)
            onAction(.exportData(clientID: who.clientID))
        } label: {
            Text("alerts.mailbox.request.export")
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("alerts.mailbox.\(id).export")
        if isDeletion {
            // The card stays after the deletion: the client is told, then she marks it handled (JOURNEY-01).
            ClientDeleteDataRow(
                clientID: who.clientID, firstName: who.firstName,
                identifier: "alerts.mailbox.\(id).deleteData",
                onDeleted: { mailbox?.noteDataRequest(.deleted, itemID: id) }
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
    }

    /// A chat to the number the client typed, with the answer ready (no data in it: a WhatsApp link cannot carry a
    /// file, so the text says the file follows and she sends it in the same chat).
    private func tellButton(id: String, isDeletion: Bool, name: String, phone: String) -> some View {
        let first = BidiIsolate.wrap(firstName(name))
        return Button {
            let text = isDeletion
                ? LocalizedStringResource(
                    "clientText.dataRequest.deleted",
                    defaultValue: "Hi \(first), your data has been deleted, as you asked."
                ).resolved(in: locale)
                : LocalizedStringResource(
                    "clientText.dataRequest.copy",
                    defaultValue: """
                        Hi \(first), as you asked, I'm sending you a copy of your data. The file comes right after \
                        this message.
                        """
                ).resolved(in: locale)
            guard let url = MessageLinks.whatsApp(phoneE164: phone, text: text) else { return }
            mailbox?.noteDataRequest(.told, itemID: id)
            openURL(url)
        } label: {
            Text(LocalizedStringResource("alerts.mailbox.request.tell", defaultValue: "Tell \(first)")
                .localized(in: locale))
        }
        .buttonStyle(.belloSecondary)
        .disabled(MessageLinks.digits(ofE164: phone) == nil)
        .accessibilityIdentifier("alerts.mailbox.\(id).tell")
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

    /// "Received Oct 1 · answer by Oct 16", by her business's region (D71).
    private func deadlineText(id: String) -> String? {
        guard let received = mailbox?.receivedAt(itemID: id) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = formatters.timeZone
        let due = DataRequestDeadline.due(
            receivedAt: received, regionCode: profile?.profile?.regionCode, calendar: calendar
        )
        let receivedText = formatters.shortDate(received)
        let dueText = formatters.shortDate(due)
        return LocalizedStringResource(
            "alerts.mailbox.request.deadline", defaultValue: "Received \(receivedText) · answer by \(dueText)"
        ).resolved(in: locale)
    }

    private func progressLines(_ progress: DataRequestProgress) -> [String?] {
        [
            progress.exportedAt.map { date in
                let day = formatters.shortDate(date)
                return LocalizedStringResource("alerts.mailbox.request.exported", defaultValue: "Export opened \(day)")
                    .resolved(in: locale)
            },
            progress.deletedAt.map { date in
                let day = formatters.shortDate(date)
                return LocalizedStringResource("alerts.mailbox.request.deleted", defaultValue: "Data deleted \(day)")
                    .resolved(in: locale)
            },
            progress.toldAt.map { date in
                let day = formatters.shortDate(date)
                return LocalizedStringResource("alerts.mailbox.request.told", defaultValue: "Chat opened \(day)")
                    .resolved(in: locale)
            }
        ]
    }

    private func firstName(_ name: String) -> String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    private func quoted(_ note: String?) -> String? {
        note.map { "“\($0)”" }
    }

    private func lines(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.joined(separator: "\n")
    }
}
