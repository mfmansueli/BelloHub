//
//  NotificationTapService.swift
//  BelloHub
//

import Foundation
import Observation

/// Keeps the last notification she tapped until the app can open it (T1). `AppDelegate` hands the tap over here
/// instead of only posting it: on a cold start, or while the app is locked or signed out, no screen is listening yet,
/// and the tap used to be lost. `MainView` exists only while she is signed in and unlocked, so it takes the route when
/// it appears (or when a new one arrives) and opens it. A singleton because the AppDelegate sits outside the view tree
/// (CLAUDE.md section 2).
@MainActor
@Observable
final class NotificationTapService {
    static let shared = NotificationTapService()

    /// The route waiting to be opened; nil once `MainView` took it.
    private(set) var pending: NotificationRoute?

    /// A tapped notification. A payload that is not ours leaves nothing pending.
    func receive(userInfo: [AnyHashable: Any]) {
        guard let route = NotificationRoute(userInfo: userInfo) else { return }
        pending = route
    }

    func receive(_ route: NotificationRoute) {
        pending = route
    }

    /// The pending route, handed out once.
    func take() -> NotificationRoute? {
        defer { pending = nil }
        return pending
    }

    /// Sign-out: a tap about the previous session never opens in the next one.
    func clear() {
        pending = nil
    }
}
