//
//  ClientSendRecipient.swift
//  BelloHub
//

import Foundation

/// The one person a message is for: her record when she is a client (so the chat is logged and the app she used is
/// remembered), and the number her chat opens on. A person who only asked for a booking has a number and no record.
struct ClientSendRecipient: Equatable, Sendable {
    let clientID: UUID?
    let phoneE164: String?

    init(clientID: UUID?, phoneE164: String?) {
        self.clientID = clientID
        self.phoneE164 = phoneE164
    }

    init(client: Client) {
        self.init(clientID: client.id, phoneE164: client.phoneE164)
    }
}
