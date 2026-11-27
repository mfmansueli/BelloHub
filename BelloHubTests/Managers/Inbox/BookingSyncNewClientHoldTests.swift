//
//  BookingSyncNewClientHoldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D61: "hold new online clients" reaches the server through the outbound queue, once per value and session, and a
/// failure never shows on the request screens.
@MainActor
@Suite("BookingSyncService: new online clients hold")
struct BookingSyncNewClientHoldTests {
    private func started() async -> InboxRig {
        let rig = InboxRig(repository: FakeInboxRepository())
        await rig.start()
        return rig
    }

    @Test("The flag is sent once per value, and a change is sent again")
    func sentOncePerValue() async {
        let rig = await started()
        defer { rig.cleanUp() }
        rig.sync.sendNewClientHold(true)
        rig.sync.sendNewClientHold(true)
        await rig.queue.flushAsync()
        rig.sync.sendNewClientHold(false)
        await rig.queue.flushAsync()
        #expect(await rig.repository.writes == ["setHoldNewClients:true", "setHoldNewClients:false"])
    }

    @Test("Nothing is queued before the session starts, and every new session sends it again")
    func perSession() async {
        let rig = InboxRig(repository: FakeInboxRepository())
        defer { rig.cleanUp() }
        rig.sync.sendNewClientHold(true)
        #expect(rig.queue.pending.isEmpty)

        await rig.start()
        rig.sync.sendNewClientHold(true)
        await rig.queue.flushAsync()
        rig.sync.stopListening()
        await rig.start()
        rig.sync.sendNewClientHold(true)
        await rig.queue.flushAsync()
        #expect(await rig.repository.writes == ["setHoldNewClients:true", "setHoldNewClients:true"])
    }

    @Test("Offline the flag waits in the queue; a refusal is sent again later and is no request error")
    func offlineAndRefused() async {
        let rig = await started()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        rig.sync.sendNewClientHold(true)
        await rig.queue.flushAsync()
        #expect(rig.queue.pending.count == 1)

        await rig.repository.setWriteFailure(.rejected)
        await rig.queue.flushAsync()
        #expect(await Wait.untilMain { rig.queue.pending.isEmpty })
        #expect(rig.sync.lastFailure == nil, "the request screens' error line is not this")

        await rig.repository.setWriteFailure(nil)
        rig.sync.sendNewClientHold(true)
        await rig.queue.flushAsync()
        #expect(await rig.repository.writes == ["setHoldNewClients:true"])
    }

    @Test("New clients saved from the booking page tell the registration gate to read the count again")
    func clientsArrive() async {
        let booking = makeIncomingBooking(status: .confirmed)
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking]))
        defer { rig.cleanUp() }
        var arrivals = 0
        rig.sync.clientsDidArrive = { arrivals += 1 }
        await rig.start()
        #expect(await Wait.untilMain { arrivals == 1 })
    }
}
