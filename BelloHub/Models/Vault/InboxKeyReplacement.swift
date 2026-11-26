//
//  InboxKeyReplacement.swift
//  BelloHub
//

/// A form key she is about to switch to: its generation and the public half the booking page will publish.
struct InboxKeyReplacement: Equatable, Sendable {
    let generation: Int
    let key: InboxPublicKey
}
