//
//  MailboxCheckinRow.swift
//  BelloHub
//

import SwiftUI

/// A check-in a client sent after her visit: who and which visit, how she feels, her note and her photo. Bello Hub
/// only shows what she wrote and never judges it. When the phone knows whose it is, the row leads to the next step:
/// for some irritation, the reaction note in her record and a check visit first; for "I want to talk to you" her chat,
/// as the one step (D281, D312); always a message and her record. Without a client, she chooses her. "Mark as
/// handled" asks first (FT-10): with a client, keep the note and the photo in the record or delete them; without one,
/// delete them. Nothing a client sent goes without a word.
struct MailboxCheckinRow: View {
    let item: MailboxAlerts.Item
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale
    @State private var confirmsHandled = false

    var body: some View {
        if case .checkin(let id, let feeling, let note, let photo, let who, let likely) = item {
            AlertRow(
                icon: .chat, area: .messages,
                title: Text("alerts.mailbox.checkin.title"),
                message: Text(
                    spoken: lines([whoText(who, likely: likely), feelingText(feeling), quoted(note)]), locale: locale
                ),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let photo { checkinPhoto(photo, id: id) }
                    actions(id: id, feeling: feeling, who: who, likely: likely)
                }
            }
        }
    }

    // MARK: - Actions

    @ViewBuilder
    private func actions(
        id: String, feeling: MailboxAlerts.Feeling, who: MailboxAlerts.Who?, likely: MailboxAlerts.Who?
    ) -> some View {
        if let who {
            if feeling.asksToTalk {
                // D281, D312: she asked to talk, so her chat is the one next step, said first and in full.
                Button { onAction(.message(clientID: who.clientID)) } label: { Text(messageTitle(who)) }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).talk")
            } else if feeling.needsAttention {
                Button {
                    onAction(.logReaction(clientID: who.clientID, appointmentID: who.appointmentID, checkinID: id))
                } label: { Text("alerts.mailbox.checkin.logReaction") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).logReaction")
                Button {
                    onAction(.bookCheckVisit(clientID: who.clientID, serviceID: who.serviceID))
                } label: { Text("incident.saved.bookCheck") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).bookCheck")
            }
            if feeling.asksToTalk {
                openRecordLink(id: id, who: who)
            } else {
                MailboxButtonPair {
                    Button { onAction(.message(clientID: who.clientID)) } label: { Text(messageTitle(who)) }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).message")
                } trailing: {
                    openRecordLink(id: id, who: who)
                }
            }
        } else if let likely {
            MailboxLikelyClient(itemID: id, likely: likely, isForm: false, onAction: onAction)
        } else {
            Button { onAction(.chooseClient(itemID: id, isForm: false)) } label: {
                Text("alerts.mailbox.chooseClient")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
        }
        handledButton(id: id, who: who)
    }

    private func openRecordLink(id: String, who: MailboxAlerts.Who) -> some View {
        NavigationLink(value: AgendaRoute.clientRecord(clientID: who.clientID)) {
            Text("alerts.mailbox.openRecord")
        }
        .buttonStyle(.belloTertiary)
        .accessibilityIdentifier("alerts.mailbox.\(id).openRecord")
    }

    /// "Mark as handled" asks first: keep it in the record, or delete it (FT-10).
    private func handledButton(id: String, who: MailboxAlerts.Who?) -> some View {
        Button { confirmsHandled = true } label: { Text("alerts.mailbox.handled") }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("alerts.mailbox.\(id).action")
            .anchoredConfirmation(handledTitle(who), isPresented: $confirmsHandled) {
                if who != nil {
                    Button { onAction(.keepCheckin(item)) } label: { Text("alerts.mailbox.checkin.keep") }
                        .accessibilityIdentifier("alerts.mailbox.\(id).keep")
                    Button(role: .destructive) { onAction(.resolve(item)) } label: {
                        Text("alerts.mailbox.checkin.deleteWithoutKeeping")
                    }
                    .accessibilityIdentifier("alerts.mailbox.\(id).delete")
                } else {
                    Button(role: .destructive) { onAction(.resolve(item)) } label: {
                        Text("alerts.mailbox.checkin.delete")
                    }
                    .accessibilityIdentifier("alerts.mailbox.\(id).delete")
                }
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text(who == nil ? "alerts.mailbox.checkin.delete.message" : "alerts.mailbox.checkin.keep.message")
            }
    }

    /// Kept or deleted: she decides before the check-in leaves Alerts and the server.
    private func handledTitle(_ who: MailboxAlerts.Who?) -> Text {
        guard let who else { return Text("alerts.mailbox.checkin.delete.title") }
        let name = BidiIsolate.wrap(who.name)
        return Text(LocalizedStringResource(
            "alerts.mailbox.checkin.keep.title", defaultValue: "Keep this check-in in the record of \(name)?"
        ).localized(in: locale))
    }

    /// The photo, as the client sent it, inside the app only. It lives in memory with the message (the sealed envelope
    /// was opened on this iPhone) until she keeps it in the record (sealed in the vault) or deletes it.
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

    private func whoText(_ who: MailboxAlerts.Who?, likely: MailboxAlerts.Who?) -> String {
        if who == nil, let likely { return MailboxLikelyClient.line(likely, locale: locale) }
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

    /// The option the client tapped, in the check-in page's own words (JOURNEY-12).
    private func feelingText(_ feeling: MailboxAlerts.Feeling) -> String {
        feeling.cardTitle.resolved(in: locale)
    }

    /// Her note as she wrote it, in quotes.
    private func quoted(_ note: String?) -> String? {
        note.map { "“\($0)”" }
    }

    private func lines(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.joined(separator: "\n")
    }
}
