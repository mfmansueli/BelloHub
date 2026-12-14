//
//  XCUIElement+Wait.swift
//  BelloHubUITests
//

import XCTest

extension XCUIElement {
    /// How often the waits below look again. XCTest's own `waitForExistence(timeout:)` and
    /// `XCTNSPredicateExpectation` look once a second, so every wait cost a whole second even when the element was
    /// already on screen: about 2,300 s of the 5,800 s the functional UI tests took in the Full run of 2026-11-27
    /// (SPD-1, docs/agent-notes/w5-spd1.md). A quarter of a second keeps the accessibility snapshot requests few.
    private static let pollInterval: TimeInterval = 0.25

    /// Waits until the element exists, for at most `timeout` seconds; true when it does. Use it instead of
    /// `waitForExistence(timeout:)`: it answers at once when the element is there and checks four times a second.
    /// An element that never comes still costs the whole timeout, so keep short timeouts for what should not appear.
    @MainActor
    @discardableResult
    func waitToExist(timeout: TimeInterval) -> Bool {
        Self.poll(timeout: timeout) { exists }
    }

    /// Waits until the element is gone, for at most `timeout` seconds; true when it is.
    @MainActor
    @discardableResult
    func waitToVanish(timeout: TimeInterval) -> Bool {
        Self.poll(timeout: timeout) { !exists }
    }

    /// Waits until the element exists and can be tapped: a button behind a sheet still sliding away exists but is not
    /// hittable for a moment.
    @MainActor
    @discardableResult
    func waitToBeHittable(timeout: TimeInterval) -> Bool {
        // An element laid out but not drawn yet has an empty frame, and asking isHittable then fails the test instead
        // of answering false (ConsentByLinkUITests, Add on Documents right after the record opened).
        Self.poll(timeout: timeout) { exists && !frame.isEmpty && isHittable }
    }

    /// Waits until the element exists and is enabled: a Save button stays disabled while what it saves is still being
    /// checked (the booking link's availability), and a tap on it then does nothing.
    @MainActor
    @discardableResult
    func waitToBeEnabled(timeout: TimeInterval) -> Bool {
        Self.poll(timeout: timeout) { exists && isEnabled }
    }

    /// Waits until the element exists and is disabled: a corner Save dims again once what it saved is stored (D271).
    @MainActor
    @discardableResult
    func waitToBeDisabled(timeout: TimeInterval) -> Bool {
        Self.poll(timeout: timeout) { exists && !isEnabled }
    }

    /// Checks `condition` now and then every `pollInterval` until it holds or `timeout` has passed, letting the run
    /// loop turn in between (no `sleep`: the test's own run loop keeps serving XCTest).
    @MainActor
    static func poll(timeout: TimeInterval, _ condition: () -> Bool) -> Bool {
        let end = Date().addingTimeInterval(timeout)
        while !condition() {
            guard Date() < end else { return false }
            RunLoop.current.run(until: Date().addingTimeInterval(pollInterval))
        }
        return true
    }
}
