//
//  PlanFitsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Plan fits on one page at the default text size (owner, 2026-11-29): from More, with 0, 4 and 10 free registrations
/// used, the hero says how many are left, and the purchase button and the row of links (Restore, Terms, Privacy) can
/// be tapped where they are, above the tab bar, without scrolling. Sized for an iPhone 17; skipped on a smaller screen.
@MainActor
final class PlanFitsUITests: XCTestCase {
    private static let reachable = [
        "plan.buyButton", "plan.restoreButton", "plan.legal.termsButton", "plan.legal.privacyButton"
    ]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testPlanFitsOnOnePageAtEveryCount() throws {
        let cases = [
            (used: 0, caption: "10 free client registrations to use"),
            (used: 4, caption: "6 of 10 free registrations left"),
            (used: 10, caption: "You've used all 10 free registrations")
        ]
        for (index, entry) in cases.enumerated() {
            let app = XCUIApplication.launchedForUITests(
                arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "\(entry.used)"]
            )
            if index == 0 { try skipOnSmallScreens(app) }
            app.openMoreRow("more.planRow")
            let status = app.element("plan.status")
            XCTAssertTrue(status.waitToExist(timeout: 5), "Plan did not open")
            XCTAssertTrue(waitUntil { status.label.contains(entry.caption) }, "\(entry.used) used: \(status.label)")
            XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5), "the offers")
            for identifier in Self.reachable {
                assertReachableWithoutScrolling(app, app.buttons[identifier], "\(identifier) at \(entry.used) used")
            }
            keepScreenshot(app, named: "plan-\(entry.used)-used")
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// On the page as it opened: hittable, and above the tab bar.
    private func assertReachableWithoutScrolling(_ app: XCUIApplication, _ element: XCUIElement, _ name: String) {
        XCTAssertTrue(element.waitToExist(timeout: 5), "\(name) missing")
        XCTAssertTrue(element.isHittable, "\(name) is not hittable without scrolling")
        let tabBar = app.tabBars.firstMatch
        if tabBar.exists {
            XCTAssertLessThanOrEqual(element.frame.maxY, tabBar.frame.minY + 1, "\(name) sits under the tab bar")
        }
        XCTAssertLessThanOrEqual(element.frame.maxY, app.windows.firstMatch.frame.maxY, "\(name) is off screen")
    }

    private func skipOnSmallScreens(_ app: XCUIApplication) throws {
        let height = app.windows.firstMatch.frame.height
        guard height >= 850 else {
            throw XCTSkip("Plan's one-page check is sized for an iPhone 17 (874 pt); this screen is \(Int(height)) pt")
        }
    }

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
