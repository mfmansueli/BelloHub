//
//  ToastScheduling.swift
//  BelloHub
//

import Foundation

/// Runs a piece of work after a delay and can call it off: the timers of `ToastService` (how long a toast stays, how
/// long `showOnReturn` waits). Behind a protocol so the service's tests move time by hand instead of sleeping.
@MainActor
protocol ToastScheduling: AnyObject {
    /// Schedules `work` after `seconds`; the token cancels it.
    func schedule(after seconds: Double, _ work: @escaping @MainActor () -> Void) -> UUID
    func cancel(_ token: UUID)
}
