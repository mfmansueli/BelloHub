//
//  ClientPhotoArrivalTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientPhotoArrival")
struct ClientPhotoArrivalTests {
    private func makeOffer(_ id: String, client: UUID) -> ClientPhotoOffer {
        ClientPhotoOffer(id: id, clientID: client, photo: Data([1]), receivedAt: TestClock.now)
    }

    @Test("No photo: it becomes her photo. A photo: it is offered. Handled before: nothing again")
    func decides() {
        #expect(ClientPhotoArrival.decide(clientHasPhoto: false, alreadyHandled: false) == .setAsPhoto)
        #expect(ClientPhotoArrival.decide(clientHasPhoto: true, alreadyHandled: false) == .offer)
        #expect(ClientPhotoArrival.decide(clientHasPhoto: false, alreadyHandled: true) == .alreadyHandled)
        #expect(ClientPhotoArrival.decide(clientHasPhoto: true, alreadyHandled: true) == .alreadyHandled)
    }

    @Test("One offer per client: a newer photo replaces the older offer, other clients keep theirs")
    func oneOfferPerClient() {
        let ana = UUID()
        let bia = UUID()
        let current = [makeOffer("a1", client: ana), makeOffer("b1", client: bia)]

        let next = ClientPhotoArrival.offers(adding: makeOffer("a2", client: ana), to: current)

        #expect(next.kept.map(\.id) == ["b1", "a2"])
        #expect(next.replaced == ["a1"])
    }
}
