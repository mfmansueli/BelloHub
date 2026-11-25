//
//  OnlineBookingSwitchTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnlineBookingSwitch")
struct OnlineBookingSwitchTests {
    private func makeClient(phone: String? = "+5511981234410", stopped: Bool = false) -> Client {
        Client(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-AAAAAAAAAAAA") ?? UUID(), name: "Ana Costa", phoneE164: phone,
            onlineBookingStopped: stopped, createdAt: TestClock.now
        )
    }

    @Test("Switching it on or off sends it for her phone; saving without a change sends nothing")
    func toggles() {
        let open = makeClient()
        let stopped = makeClient(stopped: true)
        #expect(OnlineBookingSwitch.changes(from: open, to: stopped) == [.init(phone: "+5511981234410", stopped: true)])
        #expect(
            OnlineBookingSwitch.changes(from: stopped, to: open) == [.init(phone: "+5511981234410", stopped: false)]
        )
        #expect(OnlineBookingSwitch.changes(from: open, to: open).isEmpty)
        #expect(OnlineBookingSwitch.changes(from: stopped, to: stopped).isEmpty)
    }

    @Test("A new client saved already stopped is sent; one saved open is not")
    func newClient() {
        #expect(OnlineBookingSwitch.changes(from: nil, to: makeClient(stopped: true)).count == 1)
        #expect(OnlineBookingSwitch.changes(from: nil, to: makeClient()).isEmpty)
    }

    @Test("A stopped client's new phone is stopped and the old one released")
    func phoneChanged() {
        let before = makeClient(stopped: true)
        let after = makeClient(phone: "+5511900000000", stopped: true)
        #expect(OnlineBookingSwitch.changes(from: before, to: after) == [
            .init(phone: "+5511981234410", stopped: false), .init(phone: "+5511900000000", stopped: true)
        ])
    }

    @Test("Without a phone there is nothing to send")
    func noPhone() {
        #expect(OnlineBookingSwitch.changes(from: makeClient(phone: nil), to: makeClient(phone: nil, stopped: true))
            .isEmpty)
    }

    @Test("ClientEdit says 'no phone' while stopping a client without one, else only an unsent saved switch")
    func shownOnEdit() {
        #expect(OnlineBookingSendState.shownOnEdit(draftStopped: true, draftPhone: " ", saved: .sent) == .noPhone)
        #expect(OnlineBookingSendState.shownOnEdit(draftStopped: true, draftPhone: "+55", saved: .sent) == nil)
        #expect(OnlineBookingSendState.shownOnEdit(draftStopped: false, draftPhone: "", saved: .waiting) == .waiting)
        #expect(OnlineBookingSendState.shownOnEdit(draftStopped: false, draftPhone: "", saved: .noPhone) == nil)
        #expect(OnlineBookingSendState.shownOnEdit(draftStopped: false, draftPhone: "+55", saved: .failed) == .failed)
    }
}
