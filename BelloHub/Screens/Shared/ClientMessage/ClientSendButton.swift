//
//  ClientSendButton.swift
//  BelloHub
//

import SwiftUI

/// Sends a ready text to ONE client (D179): her chat opens with it, the share sheet is "Another way". The one way a
/// screen sends something to one person (a suggested time, a link); a link for anyone (her booking page) keeps
/// `ClientLinkShareButton`. It reads the services from the environment and hands them to `ClientSendControls`.
struct ClientSendButton: View {
    let text: String?
    let recipient: ClientSendRecipient?
    /// The kind the message log keeps (`MessageLog.template`), never the text.
    let template: String
    let shareTitle: LocalizedStringKey
    let screen: String
    let identifier: String

    @Environment(MessageService.self) private var messages: MessageService?
    @Environment(SendQueueService.self) private var memory: SendQueueService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ClientSendControls(
            sender: ClientSendViewModel(
                messages: messages, memory: memory,
                region: AgendaBusinessContext(profile: profile?.profile).preferredChannel, template: template
            ),
            recipient: recipient, text: text, shareTitle: shareTitle, screen: screen, identifier: identifier
        )
    }
}
