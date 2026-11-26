//
//  MailboxCheckinCard.swift
//  BelloHub
//

import SwiftUI

/// A check-in a client sent after her visit: who and which visit, how she feels, her note and her photo. Bello Hub
/// only shows what she wrote and never judges it. When the phone knows whose it is, the card leads to the next step:
/// for a reaction or some irritation, the reaction note in her record and a check visit first; always a message and
/// her record. Without a client, she chooses her. "Mark as handled" clears it.
struct MailboxCheckinCard: View {
    let item: MailboxAlerts.Item
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        if case .checkin(let id, let feeling, let note, let photo, let who) = item {
            AlertCard(
                icon: .chat, tone: feeling.needsAttention ? .rose : .sage,
                title: Text("alerts.mailbox.checkin.title"),
                message: Text(verbatim: lines([whoText(who), feelingText(feeling), quoted(note)])),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let photo { checkinPhoto(photo, id: id) }
                    actions(id: id, feeling: feeling, who: who)
                }
            }
        }
    }

    // MARK: - Actions

    @ViewBuilder
    private func actions(id: String, feeling: MailboxAlerts.Feeling, who: MailboxAlerts.Who?) -> some View {
        if let who {
            if feeling.needsAttention {
                Button {
                    onAction(.logReaction(clientID: who.clientID, appointmentID: who.appointmentID))
                } label: { Text("alerts.mailbox.checkin.logReaction") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).logReaction")
                Button {
                    onAction(.bookCheckVisit(clientID: who.clientID, serviceID: who.serviceID))
                } label: { Text("incident.saved.bookCheck") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).bookCheck")
            }
            MailboxButtonPair {
                Button { onAction(.message(clientID: who.clientID)) } label: { Text(messageTitle(who)) }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).message")
            } trailing: {
                NavigationLink(value: AgendaRoute.clientRecord(clientID: who.clientID)) {
                    Text("alerts.mailbox.openRecord")
                }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("alerts.mailbox.\(id).openRecord")
            }
        } else {
            Button { onAction(.chooseClient(itemID: id, isForm: false)) } label: {
                Text("alerts.mailbox.chooseClient")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
        }
        Button { onAction(.resolve(item)) } label: { Text("alerts.mailbox.handled") }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("alerts.mailbox.\(id).action")
    }

    /// Her photo, as the client sent it, inside the app only. It lives in memory with the message (the sealed envelope
    /// was opened on this iPhone) and is gone when the card is handled; nothing is written to disk.
    private func checkinPhoto(_ data: Data, id: String) -> some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .overlay { DataImage(data: data) }
            .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            .accessibilityElement()
            .accessibilityLabel(Text("alerts.mailbox.checkin.photoLabel"))
            .accessibilityAddTraits(.isImage)
            .accessibilityIdentifier("alerts.mailbox.\(id).photo")
    }

    // MARK: - Words

    private func whoText(_ who: MailboxAlerts.Who?) -> String {
        guard let who else {
            return LocalizedStringResource("alerts.mailbox.who.unknown", defaultValue: "Not linked to a client yet.")
                .resolved(in: locale)
        }
        guard let service = who.serviceName, let start = who.visitStart else { return who.name }
        let name = BidiIsolate.wrap(who.name)
        let visit = BidiIsolate.wrap(service)
        let day = formatters.weekdayDayMonth(start)
        return LocalizedStringResource("alerts.mailbox.who.visit", defaultValue: "\(name) · \(visit), \(day)")
            .resolved(in: locale)
    }

    private func messageTitle(_ who: MailboxAlerts.Who) -> LocalizedStringResource {
        LocalizedStringResource("messageClient.title", defaultValue: "Message \(who.firstName)").localized(in: locale)
    }

    /// The option the client tapped, in the check-in page's own words (JOURNEY-12): her words, never a stronger one.
    private func feelingText(_ feeling: MailboxAlerts.Feeling) -> String {
        let resource: LocalizedStringResource = switch feeling {
        case .good: LocalizedStringResource("alerts.mailbox.checkin.good", defaultValue: "Feeling: “Great”")
        case .okay: LocalizedStringResource("alerts.mailbox.checkin.okay", defaultValue: "Feeling: “All normal”")
        case .irritated:
            LocalizedStringResource("alerts.mailbox.checkin.irritated", defaultValue: "Feeling: “A bit irritated”")
        case .reaction: LocalizedStringResource("alerts.mailbox.checkin.reaction", defaultValue: "Feeling: “Irritated”")
        }
        return resource.resolved(in: locale)
    }

    /// Her note as she wrote it, in quotes.
    private func quoted(_ note: String?) -> String? {
        note.map { "“\($0)”" }
    }

    private func lines(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.joined(separator: "\n")
    }
}
