//
//  FakeOnlineBookingSwitching.swift
//  BelloHubTests
//

@testable import BelloHub

/// Records the online-booking switches a screen or Service sends, and answers a fixed state.
@MainActor
final class FakeOnlineBookingSwitching: OnlineBookingSwitching {
    private(set) var switches: [OnlineBookingSwitch] = []
    private(set) var allowedAgain: [String] = []
    var state: OnlineBookingSendState = .sent

    func setOnlineBookingStopped(phone: String, stopped: Bool) {
        switches.append(OnlineBookingSwitch(phone: phone, stopped: stopped))
    }

    func allowOnlineBookingAgain(phone: String) {
        allowedAgain.append(phone)
    }

    func onlineBookingState(phone: String?) -> OnlineBookingSendState {
        phone == nil ? .noPhone : state
    }
}
