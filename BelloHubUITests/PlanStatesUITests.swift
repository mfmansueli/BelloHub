//
//  PlanStatesUITests.swift
//  BelloHubUITests
//

import XCTest

/// What the Plan screen says when the store is not simply "plan" or "no plan" (`-uiPlan`, the scripted store): a
/// purchase waiting for approval keeps saying so after the screen closes, a failed payment offers Update payment and no
/// purchase, a refund says so and offers the plans again, and a purchase shows the welcome once, then the member card.
@MainActor
final class PlanStatesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAPendingPurchaseStillSaysSoWhenPlanOpensAgain() {
        let app = launch(plan: "pending")
        app.openSettingsRow("more.planRow")
        let buy = app.buttons["plan.buyButton"]
        XCTAssertTrue(buy.waitToExist(timeout: 5))
        app.bringIntoView(buy)
        buy.tap()
        XCTAssertTrue(app.element("plan.notice").waitToExist(timeout: 5), "no word about the approval")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.planRow")

        XCTAssertTrue(app.element("plan.notice").waitToExist(timeout: 5), "the wait was forgotten")
    }

    func testAFailedPaymentOffersUpdatePaymentAndNoPurchase() {
        let app = launch(plan: "paymentIssue")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        app.tab(4).tap()
        let row = app.buttons["more.planRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("Payment failed"), row.label)
        row.tap()

        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("Payment failed"))
        XCTAssertTrue(app.buttons["plan.manageButton"].waitToExist(timeout: 5))
        XCTAssertFalse(app.buttons["plan.buyButton"].exists, "buying again does not fix a card")
        XCTAssertFalse(app.buttons["plan.choice.yearly"].exists)
    }

    func testARefundSaysSoAndOffersThePlansAgain() {
        let app = launch(plan: "revoked")
        app.openSettingsRow("more.planRow")

        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("refunded"), app.element("plan.status").label)
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5))
    }

    /// D178: a purchase opens the welcome over everything, once; Continue shows her member card with What Pro includes.
    func testAPurchaseShowsTheWelcomeOnceThenTheMemberCard() {
        let app = launch(plan: "none")
        app.openSettingsRow("more.planRow")
        let buy = app.buttons["plan.buyButton"]
        XCTAssertTrue(buy.waitToExist(timeout: 5))
        app.bringIntoView(buy)
        buy.tap()

        XCTAssertTrue(app.staticTexts["plan.welcome.title"].waitToExist(timeout: 5), "no welcome")
        XCTAssertFalse(app.element("plan.notice").exists, "a second message beside the welcome")
        app.tapButton("plan.welcome.continueButton")
        XCTAssertTrue(app.staticTexts["plan.welcome.title"].waitToVanish(timeout: 5), "the welcome stayed")

        let card = app.element("plan.status")
        XCTAssertTrue(card.waitToExist(timeout: 5))
        XCTAssertTrue(card.label.contains("Bello Hub Pro"), card.label)
        XCTAssertTrue(app.buttons["plan.manageButton"].exists, "no Manage subscription")
        app.bringIntoView(app.buttons["plan.includedButton"])
        app.tapButton("plan.includedButton")
        XCTAssertTrue(app.buttons["plan.included.closeButton"].waitToExist(timeout: 5), "What Pro includes")
        app.tapButton("plan.included.closeButton")
        XCTAssertFalse(app.staticTexts["plan.welcome.title"].exists, "the welcome came back")
    }

    // MARK: - Helpers

    private func launch(plan: String) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", plan])
    }
}
