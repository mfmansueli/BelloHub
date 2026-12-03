//
//  MailboxRequestCard.swift
//  BelloHub
//

import SwiftUI

/// A client asked for a copy of her data or for its deletion (D30) through her link. The card says when it came and,
/// where a deadline is set, by when to answer (D71, D73, D99: `DataRequestDeadline`, per market; elsewhere
/// "answer as soon as you can"), and walks the round trip (JOURNEY-01): export her data, for a deletion delete it here
/// (the same row as on her edit screen, with its own confirmation), then Tell <name> (a WhatsApp chat to the client's
/// number on file, never only the one typed on the page, SEC-04, with the answer ready; after a deletion it uses the
/// typed number only when it was her number on file, and for a deletion it waits until the
/// server confirmed it, D74: until then the card says it finishes when she is online, or, if the server refused it for
/// good, that the booking server could not delete it, with Try again), then Mark as handled, which
/// goes into the answered list on Privacy. Without a client, she chooses her; a client it only looks like (the
/// booking's phone) she confirms first (D82). A typed number that is neither the client's nor the booking's leaves the
/// card with no answer at all: only Mark as handled.
struct MailboxRequestCard: View {
    let item: MailboxAlerts.Item
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.openURL) private var openURL
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        if case .dataRequest(let id, let isDeletion, let name, let phone, let note, let who, let likely, let mismatch)
            = item {
            let progress = mailbox?.dataRequests[id] ?? DataRequestProgress()
            // The client's own writing of it may have spaces: a chat opens only with the number itself.
            let tellPhone = who?.phoneE164
                ?? (progress.typedPhoneOnFile == true ? PhoneMatcher.app.canonical(phone) : nil)
            AlertCard(
                icon: .shield, area: .clients,
                title: Text(isDeletion ? "alerts.mailbox.delete.title" : "alerts.mailbox.copy.title"),
                message: Text(spoken: lines([
                    requestText(
                        name: name, phone: phone, matched: who != nil || progress.deletedAt != nil,
                        mismatch: mismatch, looksLike: likely != nil
                    ),
                    likely.map { MailboxLikelyClient.line($0, locale: locale) },
                    quoted(note), deadlineText(id: id)
                ] + progressLines(progress, deletion: mailbox?.deletion(itemID: id) ?? .notDeleted)), locale: locale),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if mismatch {
                        handledButton(id: id)
                    } else {
                        actions(Request(
                            id: id, isDeletion: isDeletion, name: name, phone: phone, who: who, likely: likely,
                            tellPhone: tellPhone, progress: progress
                        ))
                    }
                }
            }
        }
    }

    // MARK: - Actions

    /// One request as the card reads it.
    private struct Request {
        let id: String
        let isDeletion: Bool
        let name: String
        let phone: String
        let who: MailboxAlerts.Who?
        let likely: MailboxAlerts.Who?
        let tellPhone: String?
        let progress: DataRequestProgress
    }

    /// What she can do: answer for a sure client; confirm or choose one first; then Try again, Tell and Handled.
    @ViewBuilder
    private func actions(_ request: Request) -> some View {
        let id = request.id, isDeletion = request.isDeletion, who = request.who, progress = request.progress
        if let who, progress.deletedAt == nil {
            answers(id: id, isDeletion: isDeletion, who: who, typedPhone: request.phone)
        } else if let likely = request.likely, progress.deletedAt == nil {
            MailboxLikelyClient(itemID: id, likely: likely, isForm: false, onAction: onAction)
        } else if progress.deletedAt == nil {
            Button { onAction(.chooseClient(itemID: id, isForm: false)) } label: {
                Text("alerts.mailbox.chooseClient")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
        }
        if mailbox?.deletion(itemID: id) == .failed { retryButton(id: id) }
        if let tellPhone = request.tellPhone, mailbox?.canTell(itemID: id, isDeletion: isDeletion) == true {
            tellButton(id: id, isDeletion: isDeletion, name: request.name, phone: tellPhone)
        }
        if who == nil || progress.deletedAt != nil { handledButton(id: id) }
    }

    @ViewBuilder
    private func answers(id: String, isDeletion: Bool, who: MailboxAlerts.Who, typedPhone: String) -> some View {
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
                onDeleted: {
                    mailbox?.noteDeletion(
                        itemID: id, serverActions: $0,
                        typedPhoneOnFile: PhoneMatcher.app.isSame(typedPhone, who.phoneE164)
                    )
                    // I26: the card's lines show it; VoiceOver hears it. Never an Undo: a legal deletion.
                    toasts?.announce(
                        String(interface: LocalizedStringResource(
                            "toast.alerts.deletedHere", defaultValue: "Deleted from this iPhone"
                        )),
                        haptic: true
                    )
                }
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

    /// A chat to the client's number on file (`phone`), with the answer ready (no data in it: a WhatsApp link cannot
    /// carry a file, so the text says the file follows and she sends it in the same chat).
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
            guard let url = MessageLinks.whatsApp(phoneE164: phone, text: text) else { return chatFailed() }
            // I27: "told" only once WhatsApp opened, not before.
            openURL(url) { opened in
                guard opened else { return chatFailed() }
                mailbox?.noteDataRequest(.told, itemID: id)
                toasts?.announce(
                    String(interface: LocalizedStringResource("toast.inbox.chatOpened", defaultValue: "Chat opened")),
                    haptic: true
                )
            }
        } label: {
            Text(LocalizedStringResource("alerts.mailbox.request.tell", defaultValue: "Tell \(first)")
                .localized(in: locale))
        }
        .buttonStyle(.belloSecondary)
        .disabled(MessageLinks.digits(ofE164: phone) == nil)
        .accessibilityIdentifier("alerts.mailbox.\(id).tell")
    }

    private func chatFailed() {
        toasts?.show(
            String(interface: LocalizedStringResource(
                "toast.inbox.chatFailed", defaultValue: "Couldn't open the chat"
            )),
            kind: .problem
        )
    }

    /// D74: the server refused the deletion for good; this sends it again (the same server calls), and the card waits
    /// for the server once more.
    private func retryButton(id: String) -> some View {
        Button { mailbox?.retryDeletion(itemID: id) } label: {
            Text(LocalizedStringResource("alerts.mailbox.request.retryDeletion", defaultValue: "Try again")
                .localized(in: locale))
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("alerts.mailbox.\(id).retryDeletion")
    }

    private func handledButton(id: String) -> some View {
        Button { onAction(.resolve(item)) } label: { Text("alerts.mailbox.handled") }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("alerts.mailbox.\(id).action")
    }

    // MARK: - Words

    /// The name and phone she typed, and what is left to do.
    private func requestText(name: String, phone: String, matched: Bool, mismatch: Bool, looksLike: Bool) -> String {
        let who = BidiIsolate.wrap(name)
        let number = PhoneFormatter.shown(PhoneMatcher.app.canonical(phone) ?? phone)
        if mismatch, !matched {
            return LocalizedStringResource(
                "alerts.mailbox.request.numberMismatch",
                defaultValue: """
                    From \(who), \(number). This number doesn't match the one on file, so nothing can be sent or \
                    deleted from here.
                    """
            ).resolved(in: locale)
        }
        if matched {
            return LocalizedStringResource(
                "alerts.mailbox.request.matched",
                defaultValue: "From \(who), \(number). Answer here, then mark this as handled."
            ).resolved(in: locale)
        }
        if looksLike {
            return LocalizedStringResource("alerts.mailbox.request.from", defaultValue: "From \(who), \(number).")
                .resolved(in: locale)
        }
        return LocalizedStringResource(
            "alerts.mailbox.request.noClient",
            defaultValue: """
                From \(who), \(number). No visit here links it to a client: choose one to answer.
                """
        ).resolved(in: locale)
    }

    /// "Received Oct 1 · answer by Oct 16" by her business's region (D71); where the deadline is not verified (D73),
    /// "Received Oct 1 · answer as soon as you can".
    private func deadlineText(id: String) -> String? {
        guard let received = mailbox?.receivedAt(itemID: id) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = formatters.timeZone
        let receivedText = formatters.shortDate(received)
        guard let due = DataRequestDeadline.due(
            receivedAt: received, regionCode: profile?.profile?.regionCode, calendar: calendar
        ) else {
            return LocalizedStringResource(
                "alerts.mailbox.request.received", defaultValue: "Received \(receivedText) · answer as soon as you can"
            ).resolved(in: locale)
        }
        let dueText = formatters.shortDate(due)
        return LocalizedStringResource(
            "alerts.mailbox.request.deadline", defaultValue: "Received \(receivedText) · answer by \(dueText)"
        ).resolved(in: locale)
    }

    /// `deletion` (D74): while the server deletion is queued the line says it finishes back online; once the server
    /// refused it, that the server kept her data (with Try again under it).
    private func progressLines(_ progress: DataRequestProgress, deletion: DataRequestProgress.Deletion) -> [String?] {
        [
            progress.exportedAt.map { date in
                let day = formatters.shortDate(date)
                return LocalizedStringResource("alerts.mailbox.request.exported", defaultValue: "Export opened \(day)")
                    .resolved(in: locale)
            },
            progress.deletedAt.map { date in
                if deletion == .failed {
                    return LocalizedStringResource(
                        "alerts.mailbox.request.deletionFailed",
                        defaultValue: "Data deleted from this iPhone · the booking server could not delete it"
                    ).resolved(in: locale)
                }
                if deletion == .waiting {
                    return LocalizedStringResource(
                        "alerts.mailbox.request.deletionWaits",
                        defaultValue: "Data deleted from this iPhone · deletion finishes when you're back online"
                    ).resolved(in: locale)
                }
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
