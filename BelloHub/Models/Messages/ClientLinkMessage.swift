//
//  ClientLinkMessage.swift
//  BelloHub
//

import Foundation

/// A link she sends to a client together with the sentence that says what it is (owner, 2026-12-03: no link reaches a
/// client alone, so nobody wonders what it opens). Shared and copied as one text: some chat apps keep only the address
/// when the sentence and the link go as two things. The link follows `ClientLinkText` (full address, own line).
struct ClientLinkMessage: Equatable, Sendable {
    let sentence: String
    let url: URL

    var text: String {
        ClientLinkText.appendOnOwnLine(ClientLinkText.text(url), to: sentence)
    }
}
