//
//  ClientLinkShareButton.swift
//  BelloHub
//

import SwiftUI

/// The system share sheet with a link and its sentence, as one text (`ClientLinkMessage`): how a screen shares a link
/// meant for anyone, such as her booking page (the booking settings card, "Fill this day", Share link). A link for
/// one client goes straight to her chat with `ClientSendButton` instead (D179).
struct ClientLinkShareButton<Title: View>: View {
    let message: ClientLinkMessage
    @ViewBuilder let title: Title

    var body: some View {
        ShareLink(item: message.text) { title }
    }
}
