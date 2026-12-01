//
//  HeldClientsUITests.swift
//  BelloHubUITests
//

import XCTest

/// D61, owner 2026-11-29: after the free ten, with no plan, the new clients who booked online and wait for her approval
/// show on Home with what their visits are worth (Ana's and Lara's requests, Brazilian Glow at R$ 120 each:
/// `-uiInbox newClientHeld`), the card opens the plan and the requests, and Plan's hero says the same under "No plan
/// yet". With a plan, nothing waits and no card shows.
@MainActor
final class HeldClientsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testHomeShowsTheWaitingClientsAndOpensThePlanAndTheRequests() {
        let app = launchHeld(plan: "none")
        let card = app.element("home.heldClientsCard")
        XCTAssertTrue(card.waitToExist(timeout: 10), "no card for the waiting clients")
        XCTAssertTrue(app.element("home.heldClientsCard.title").label.contains("2"), "the count is missing")
        let message = app.element("home.heldClientsCard.message").label
        XCTAssertTrue(message.contains("240"), "the value is missing: \(message)")
        XCTAssertFalse(app.element("home.registrationCard").exists, "the plain card showed too")
        keepScreenshot(app, named: "home-held-card")

        app.bringIntoView(app.buttons["home.heldClientsCard.plansButton"])
        app.tapButton("home.heldClientsCard.plansButton")
        let caption = app.element("plan.status")
        XCTAssertTrue(caption.waitToExist(timeout: 5), "Plan did not open")
        XCTAssertTrue(caption.label.contains("240"), "Plan's hero does not say what waits: \(caption.label)")
        app.tapButton("paywall.closeButton")

        // Two requests wait: "See requests" opens Alerts, where both are.
        app.bringIntoView(app.buttons["home.heldClientsCard.requestsButton"])
        app.tapButton("home.heldClientsCard.requestsButton")
        XCTAssertTrue(app.element("alerts.request.req-lara").waitToExist(timeout: 5), "the requests did not open")
        XCTAssertTrue(app.element("alerts.request.req-ana").exists, "Ana's request is missing")

        app.tab(0).tap()
        XCTAssertTrue(card.waitToExist(timeout: 5), "back on Home, the card is gone")
        app.bringIntoView(app.buttons["home.heldClientsCard.dismissButton"])
        app.tapButton("home.heldClientsCard.dismissButton")
        XCTAssertTrue(app.waitUntilGone(card), "Not now left the card")
        XCTAssertFalse(app.element("home.registrationCard").exists, "the plain card stepped in")
    }

    func testPlanSaysWhatWaitsUnderNoPlanYet() {
        let app = launchHeld(plan: "none")
        XCTAssertTrue(app.element("home.heldClientsCard").waitToExist(timeout: 10), "the inbox did not sync")
        app.openSettingsRow("more.planRow")
        let caption = app.element("plan.registrations")
        XCTAssertTrue(caption.waitToExist(timeout: 5), "no caption on Plan's hero")
        XCTAssertTrue(caption.label.contains("2") && caption.label.contains("240"), caption.label)
        keepScreenshot(app, named: "plan-held-caption")
    }

    func testNoCardWithAPlan() {
        let app = launchHeld(plan: "active")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        // Proving something does not show: the card would appear with the inbox's first sync.
        XCTAssertFalse(app.element("home.heldClientsCard").waitToExist(timeout: 4), "a card with a plan")
        XCTAssertFalse(app.element("home.registrationCard").exists, "a registration card with a plan")
    }

    // MARK: - Helpers

    private func launchHeld(plan: String) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", plan
        ])
    }
}
