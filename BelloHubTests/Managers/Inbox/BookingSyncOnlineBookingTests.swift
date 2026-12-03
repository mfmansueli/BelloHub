//
//  BookingSyncOnlineBookingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Stop online booking" and "Allow online booking again" reach the server through the outbound queue, and the screens
/// can say whether they are waiting or failed (CLIENTS-HEALTH-02, CALENDAR-APPOINTMENTS-06, BUSINESS-SETUP-15).
@MainActor
@Suite("BookingSyncService: online booking per client")
struct BookingSyncOnlineBookingTests {
    private let phone = "+5511981234410"

    private func started() async -> InboxRig {
        let rig = InboxRig(repository: FakeInboxRepository())
        await rig.start()
        return rig
    }

    @Test("Stopping online booking for a client is sent to the server by phone")
    func stopIsSent() async {
        let rig = await started()
        defer { rig.cleanUp() }
        rig.sync.setOnlineBookingStopped(phone: phone, stopped: true)
        await rig.sendQueued()
        #expect(await rig.repository.writes.contains("setOnlineBookingStopped:\(phone):true"))
        #expect(rig.sync.onlineBookingState(phone: phone) == .sent)
    }

    @Test("Offline, the switch waits in the queue and says so")
    func waitsOffline() async {
        let rig = await started()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        rig.sync.setOnlineBookingStopped(phone: phone, stopped: true)
        await rig.sendQueued()
        #expect(rig.sync.onlineBookingState(phone: phone) == .waiting)
        #expect(rig.queue.pending.count == 1)
    }

    @Test("A refusal says failed, and trying again clears it")
    func failsThenRetries() async {
        let rig = await started()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.rejected)
        rig.sync.setOnlineBookingStopped(phone: phone, stopped: true)
        await rig.sendQueued()
        #expect(await Wait.untilMain { rig.sync.onlineBookingState(phone: phone) == .failed })
        #expect(rig.sync.lastFailure == nil, "the request screens' error line is not this")

        await rig.repository.setWriteFailure(nil)
        rig.sync.setOnlineBookingStopped(phone: phone, stopped: true)
        await rig.sendQueued()
        #expect(rig.sync.onlineBookingState(phone: phone) == .sent)
    }

    @Test("Allow online booking again starts her count from zero, then switches the stop off")
    func allowAgain() async {
        let rig = await started()
        defer { rig.cleanUp() }
        rig.sync.allowOnlineBookingAgain(phone: phone)
        await rig.sendQueued()
        let writes = await rig.repository.writes
        #expect(writes.suffix(2) == ["resetNoShowCount:\(phone)", "setOnlineBookingStopped:\(phone):false"])
    }

    @Test("A queued phone is sent byte for byte, even one the rules refuse now (P7.5b)", arguments: [
        "+8109012345678", "+0123456789", "+55 11 98123-4410"
    ])
    func oddPhoneIsSentAsItIs(odd: String) async throws {
        let rig = await started()
        defer { rig.cleanUp() }
        rig.sync.setOnlineBookingStopped(phone: odd, stopped: true)
        await rig.sendQueued()
        #expect(await rig.repository.writes.contains("setOnlineBookingStopped:\(odd):true"))

        let action = OutboundAction(
            kind: .setOnlineBookingStopped(phone: odd, stopped: true), createdAt: TestClock.now
        )
        let read = try JSONDecoder().decode(OutboundAction.self, from: JSONEncoder().encode(action))
        #expect(read == action && read.aggregate == "contact:\(odd)")
    }

    @Test("Without a phone there is nothing the server can stop")
    func noPhone() async {
        let rig = await started()
        defer { rig.cleanUp() }
        #expect(rig.sync.onlineBookingState(phone: nil) == .noPhone)
        #expect(rig.sync.onlineBookingState(phone: "") == .noPhone)
    }
}
