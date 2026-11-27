//
//  OnlineBookingPauseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnlineBookingPause (JOURNEY-08)")
struct OnlineBookingPauseTests {
    private let calendar = TestClock.calendar()

    private func policy(_ action: NoShowAction, isOn: Bool = true) -> NoShowPolicy {
        NoShowPolicy(isOn: isOn, limit: 1, action: action, lateCancelCounts: false, countingMonths: 12)
    }

    private func missed(_ client: Client) -> [Appointment] {
        [makeVisit(clientID: client.id, start: TestClock.days(-5), status: .noShow)]
    }

    @Test("Stopped online booking is a pause whatever the rule says")
    func stopped() {
        var client = makeClient()
        client.onlineBookingStopped = true
        #expect(OnlineBookingPause.of(client: client, policy: policy(.tell), appointments: [], now: TestClock.now,
                                      calendar: calendar) == .stopped)
    }

    @Test("The limit pauses only under Pause online booking, with the protection on",
          arguments: [(NoShowAction.pauseOnline, true, true), (.tell, true, false), (.approveNewBookings, true, false),
                      (.pauseOnline, false, false)])
    func limit(action: NoShowAction, isOn: Bool, paused: Bool) {
        let client = makeClient()
        let pause = OnlineBookingPause.of(
            client: client, policy: policy(action, isOn: isOn), appointments: missed(client), now: TestClock.now,
            calendar: calendar
        )
        #expect((pause == .noShowLimit) == paused)
    }

    @Test("Under the limit there is no pause")
    func underLimit() {
        #expect(OnlineBookingPause.of(client: makeClient(), policy: policy(.pauseOnline), appointments: [],
                                      now: TestClock.now, calendar: calendar) == nil)
    }

    @Test("Lifting starts the count from now and turns booking back on")
    func lifted() {
        var client = makeClient()
        client.onlineBookingStopped = true
        client.stopReason = "Too many changes"
        let updated = OnlineBookingPause.lifted(client, now: TestClock.now)
        #expect(updated.noShowCountResetAt == TestClock.now)
        #expect(!updated.onlineBookingStopped)
        #expect(updated.stopReason == nil)
        #expect(OnlineBookingPause.of(client: updated, policy: policy(.pauseOnline), appointments: missed(client),
                                      now: TestClock.now, calendar: calendar) == nil)
    }
}
