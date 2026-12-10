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

    private func decide(sure: UUID? = nil, likely: UUID? = nil, handled: Bool = false, hasPhoto: Bool = false)
        -> ClientPhotoArrival {
        ClientPhotoArrival.decide(sure: sure, likely: likely, alreadyHandled: handled) { _ in hasPhoto }
    }

    @Test("Her client for sure: no photo, it becomes her photo; a photo, it is offered. Handled before: nothing again")
    func decidesForHerClient() {
        let ana = UUID()
        #expect(decide(sure: ana) == .setAsPhoto(clientID: ana))
        #expect(decide(sure: ana, hasPhoto: true) == .offer(clientID: ana))
        #expect(decide(sure: ana, handled: true) == .alreadyHandled)
        #expect(decide(sure: ana, handled: true, hasPhoto: true) == .alreadyHandled)
    }

    @Test("D206: a client it only looks like is asked first, a sure client wins over a likely one, nobody waits")
    func asksWhenNotSure() {
        let ana = UUID()
        let bia = UUID()
        #expect(decide(likely: ana) == .ask(clientID: ana))
        #expect(decide(likely: ana, hasPhoto: true) == .ask(clientID: ana), "asked whether she has a photo or not")
        #expect(decide(sure: bia, likely: ana) == .setAsPhoto(clientID: bia))
        #expect(decide() == .wait)
        #expect(decide(likely: ana, handled: true) == .alreadyHandled)
    }

    @Test("D206: an offer her other iPhone answered (its item left the server) leaves this one too")
    func answeredElsewhereLeaves() {
        let offers = [makeOffer("a1", client: UUID()), makeOffer("b1", client: UUID())]

        let kept = ClientPhotoArrival.stillOnServer(offers, itemIDs: ["b1", "c1"])

        #expect(kept.map(\.id) == ["b1"])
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
