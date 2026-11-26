//
//  PlanStatesUITests.swift
//  BelloHubUITests
//

import XCTest

/// What the Plan screen says when the store is not simply "plan" or "no plan" (`-uiPlan`, the scripted store): a
/// purchase waiting for approval keeps saying so after the screen closes, a failed payment offers Update payment and no
/// purchase, a refund says so and offers the plans again.
@MainActor
final class PlanStatesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAPendingPurchaseStillSaysSoWhenPlanOpensAgain() {
        let app = launch(plan: "pending")
        app.openMoreRow("more.planRow")
        let buy = app.buttons["plan.buyButton"]
        XCTAssertTrue(buy.waitForExistence(timeout: 5))
        app.bringIntoView(buy)
        buy.tap()
        XCTAssertTrue(app.element("plan.notice").waitForExistence(timeout: 5), "no word about the approval")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.planRow")

        XCTAssertTrue(app.element("plan.notice").waitForExistence(timeout: 5), "the wait was forgotten")
    }

    func testAFailedPaymentOffersUpdatePaymentAndNoPurchase() {
        let app = launch(plan: "paymentIssue")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 8))
        app.tab(4).tap()
        let row = app.buttons["more.planRow"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Payment failed"), row.label)
        row.tap()

        XCTAssertTrue(app.element("plan.status").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("Payment failed"))
        XCTAssertTrue(app.buttons["plan.manageButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["plan.buyButton"].exists, "buying again does not fix a card")
        XCTAssertFalse(app.buttons["plan.choice.yearly"].exists)
    }

    func testARefundSaysSoAndOffersThePlansAgain() {
        let app = launch(plan: "revoked")
        app.openMoreRow("more.planRow")

        XCTAssertTrue(app.element("plan.status").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("refunded"), app.element("plan.status").label)
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitForExistence(timeout: 5))
    }

    // MARK: - Helpers

    private func launch(plan: String) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", plan])
    }
}
