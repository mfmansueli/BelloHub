//
//  FakeNewClientHoldSending.swift
//  BelloHubTests
//

@testable import BelloHub

/// Records every "hold new online clients" value the registration gate sends (D61).
@MainActor
final class FakeNewClientHoldSending: NewClientHoldSending {
    private(set) var sent: [Bool] = []

    func sendNewClientHold(_ hold: Bool) {
        sent.append(hold)
    }
}
