//
//  ClientFormsStatus.swift
//  BelloHub
//

import Foundation

/// What a client's record shows about her form links and answers (D132), in one value for RECORD-1: the link still
/// waiting for an answer ("Link compartilhado · ainda sem resposta", with its state), and the answers she has not
/// reviewed yet ("Para ver", timeline "Nova resposta"). Pure: built by `make`, `now` a parameter.
struct ClientFormsStatus: Equatable, Sendable {
    /// The newest open link of the client, nil when none waits.
    let waitingLink: FormLink?
    /// Its state (created or shared), nil with no waiting link.
    let waitingState: FormLinkState?
    /// Answers to her own forms not reviewed yet, newest first.
    let newResponses: [FormResponse]

    static let empty = ClientFormsStatus(waitingLink: nil, waitingState: nil, newResponses: [])

    static func make(clientID: UUID, links: [FormLink], newResponses: [FormResponse], now: Date) -> ClientFormsStatus {
        let waiting = FormLinkRules.waitingLink(for: clientID, among: links, now: now)
        return ClientFormsStatus(
            waitingLink: waiting,
            waitingState: waiting.map { FormLinkRules.state(of: $0, now: now) },
            newResponses: newResponses.filter { $0.clientID == clientID }
                .sorted { ($0.receivedAt, $0.id.uuidString) > ($1.receivedAt, $1.id.uuidString) }
        )
    }

    var hasNews: Bool { !newResponses.isEmpty }
}
