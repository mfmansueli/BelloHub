//
//  UnsentChangesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// E16: sign-out deletes the changes still waiting for the server, so the dialog counts them first.
@MainActor
@Suite("Unsent changes before sign-out")
struct UnsentChangesTests {
    @Test("A change waiting for the network is counted live and while locked, and none after sign-out")
    func countsWaitingChanges() async {
        let rig = InboxRig(repository: FakeInboxRepository())
        await rig.start()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        #expect(rig.sync.unsentChangeCount(userID: InboxRig.userID) == 0)

        rig.queue.enqueue(.resetNoShowCount(phone: "+5511981234410"))
        #expect(await Wait.untilMain { rig.queue.waitingOn != nil })
        #expect(rig.sync.unsentChangeCount(userID: InboxRig.userID) == 1)

        // The lock stops the queue; the change stays saved and is still counted from there.
        rig.sync.stopListening()
        #expect(rig.sync.unsentChangeCount(userID: InboxRig.userID) == 1)

        rig.sync.clearForSignOut(userID: InboxRig.userID)
        #expect(rig.sync.unsentChangeCount(userID: InboxRig.userID) == 0)
    }

    @Test("The device's own bookkeeping is not one of her changes")
    func bookkeepingIsNotCounted() {
        #expect(!OutboundAction.Kind.registerDevice(fcmToken: "t", locale: nil).isHerChange)
        #expect(!OutboundAction.Kind.unregisterDevice(fcmToken: "t").isHerChange)
        #expect(!OutboundAction.Kind.reserveRegistrations(claims: []).isHerChange)
        #expect(OutboundAction.Kind.respondBookingRequest(bookingId: "bk-1", approve: true).isHerChange)
        #expect(OutboundAction.Kind.deleteClientServerData(phone: nil, bookingIds: []).isHerChange)
    }

    @Test("The dialog keeps its words alone with nothing waiting and adds the count otherwise")
    func dialogWords() {
        #expect(SignOutWarning.message("Your records stay.", unsentChanges: 0) == "Your records stay.")
        let message = SignOutWarning.message("Your records stay.", unsentChanges: 2)
        #expect(message.hasPrefix("Your records stay.\n\n"))
        #expect(message.hasSuffix(SignOutWarning.unsentLine(2)))
        #expect(SignOutWarning.unsentLine(2).contains("2"))
        #expect(SignOutWarning.unsentLine(1) != SignOutWarning.unsentLine(2))
    }
}
