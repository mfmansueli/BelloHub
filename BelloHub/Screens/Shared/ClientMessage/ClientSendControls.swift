//
//  ClientSendControls.swift
//  BelloHub
//

import SwiftUI

/// The send of a message to ONE client (D179): the main button opens her chat with the text ready ("Open in WhatsApp"
/// or "Send by SMS"), and "Another way" under it has the other chat app and the share sheet. With no number, or when
/// no chat app opened, the main button is the share sheet. The share sheet is shown from here, so the screen keeps
/// nothing about it. `ClientSendButton` makes one for a screen that only has a text; a screen that makes its text
/// first (a form's link) owns the `ClientSendViewModel` and passes it in.
struct ClientSendControls: View {
    @State private var sender: ClientSendViewModel

    private let recipient: ClientSendRecipient?
    private let text: String?
    private let shareTitle: LocalizedStringKey
    private let screen: String
    private let identifier: String

    /// `text` nil keeps the buttons off (the link is on its way). `screen` prefixes the ids of "Another way"
    /// ("<screen>.otherWay", ".sms", ".whatsApp", ".share"); `identifier` is the main button's.
    init(
        sender: ClientSendViewModel, recipient: ClientSendRecipient?, text: String?,
        shareTitle: LocalizedStringKey, screen: String, identifier: String
    ) {
        _sender = State(initialValue: sender)
        self.recipient = recipient
        self.text = text
        self.shareTitle = shareTitle
        self.screen = screen
        self.identifier = identifier
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if sender.chatsFailed {
                StatusLine(text: Text("appointment.share.title"), icon: .alert, tone: .attention)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("\(screen).chatsFailed")
            }
            Button {
                guard let text else { return }
                sender.send(text, to: recipient)
            } label: {
                ClientSendLabel(main: sender.main(for: recipient), shareTitle: shareTitle)
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(sender.isWorking)
            .disabled(text == nil)
            .accessibilityIdentifier(identifier)
            if let other = sender.otherChat(for: recipient) { otherWay(other) }
        }
        .systemSheet(isPresented: sharing) {
            if let shareText = sender.shareText {
                MessageShareSheet(text: shareText) { sender.shareFinished($0) }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    /// The other chat app and the share sheet, in one native menu.
    private func otherWay(_ other: MessagingChannel) -> some View {
        Menu {
            Button {
                guard let text else { return }
                sender.send(text, to: recipient, via: other)
            } label: {
                ClientSendLabel(main: .chat(other), shareTitle: shareTitle)
            }
            .accessibilityIdentifier("\(screen).otherWay.\(other == .whatsapp ? "whatsApp" : "sms")")
            Button {
                guard let text else { return }
                sender.share(text)
            } label: {
                ClientSendLabel(main: .shareSheet, shareTitle: shareTitle)
            }
            .accessibilityIdentifier("\(screen).otherWay.share")
        } label: {
            Text(LocalizedStringResource("clientSend.otherWay", defaultValue: "Another way"))
                .frame(minHeight: Spacing.touchTarget)
        }
        .buttonStyle(.belloLink)
        .disabled(text == nil || sender.isWorking)
        .accessibilityIdentifier("\(screen).otherWay")
    }

    private var sharing: Binding<Bool> {
        Binding(get: { sender.shareText != nil }, set: { if !$0 { sender.shareFinished(nil) } })
    }
}
