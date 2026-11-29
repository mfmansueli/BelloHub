//
//  PlanTestResetUITests.swift
//  BelloHubUITests
//

import XCTest

/// Test builds only: Plan's reset puts the free registrations back to 0 of 10, so the owner can test the limit again
/// on her own iPhone (the count lives on the iPhone, D59; reinstalling does not reset it). UI-test launches hide the
/// reset unless they pass `-uiShowsTestReset`.
@MainActor
final class PlanTestResetUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheResetPutsTheFreeRegistrationsBack() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "10", "-uiShowsTestReset"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        app.tab(4).tap()
        let planRow = app.buttons["more.planRow"]
        XCTAssertTrue(planRow.waitToExist(timeout: 5))
        XCTAssertTrue(waitUntil { planRow.label.contains("10 of 10 free registrations used") }, planRow.label)
        planRow.tap()
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["plan.testReset.button"])
        app.tapButton("plan.testReset.button")
        app.tapButton("plan.testReset.confirmButton")
        // At 0 used the hero shows the full ring, as for a new account (a read 0 is known, not "nothing yet"); More's
        // row goes back to "No plan yet", which it says while none is used.
        XCTAssertTrue(
            waitUntil { app.element("plan.status").label.contains("10 free client registrations to use") },
            app.element("plan.status").label
        )
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitUntil { Self.showsNoCount(planRow.label) }, planRow.label)
    }

    // MARK: - Helpers

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }

    /// No "N of 10 free registrations used" left: the count is back at zero.
    private static func showsNoCount(_ label: String) -> Bool {
        !label.contains("of 10 free registrations used")
    }
}
