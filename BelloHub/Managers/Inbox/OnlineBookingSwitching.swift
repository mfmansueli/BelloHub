//
//  OnlineBookingSwitching.swift
//  BelloHub
//

/// Sends her "online booking" switch for one client to the booking server and says where it stands
/// (`BookingSyncService` through the outbound queue; fakes in tests).
@MainActor
protocol OnlineBookingSwitching: AnyObject {
    /// "Stop online booking" (or its undo) for the client with `phone`.
    func setOnlineBookingStopped(phone: String, stopped: Bool)
    /// "Allow online booking again" on her no-show history: the count starts from zero and the switch is off.
    func allowOnlineBookingAgain(phone: String)
    /// Where the last switch for `phone` stands; `.noPhone` without one.
    func onlineBookingState(phone: String?) -> OnlineBookingSendState
}
