//
//  ClientLinkShareButton.swift
//  BelloHub
//

import SwiftUI

/// The system share sheet with a link and its sentence, as one text (`ClientLinkMessage`): the only way a screen
/// shares a link with a client.
struct ClientLinkShareButton<Title: View>: View {
    let message: ClientLinkMessage
    @ViewBuilder let title: Title

    var body: some View {
        ShareLink(item: message.text) { title }
    }
}
