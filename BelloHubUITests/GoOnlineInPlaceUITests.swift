//
//  GoOnlineInPlaceUITests.swift
//  BelloHubUITests
//

import XCTest

/// D261 (canvas `servicos-editor-2026-12` B2-B4, H2, V1-V4): Go online never renames or hides; with something missing
/// it validates in place, like a form's submit, and Set prices fills every missing value on one screen. The seed has
/// her link and address and two services with no value (`-uiSeed onboardedNoPrices`).
@MainActor
final class GoOnlineInPlaceUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testGoOnlineWithPricesMissingShowsWhatIsMissingInPlace() {
        let app = launch()
        app.openSettingsRow("more.bookingPageRow")
        let goOnline = app.buttons["bookingSettings.goOnlineButton"]
        XCTAssertTrue(goOnline.waitToExist(timeout: 8), "Go online is hidden while something is missing")
        let label = goOnline.label
        XCTAssertTrue(goOnline.isEnabled, "Go online is never disabled")

        goOnline.tap()

        let line = app.element("bookingSettings.requirements.missingLine")
        XCTAssertTrue(line.waitToExist(timeout: 5), "no warning line above the list")
        XCTAssertTrue(line.label.contains("1 item missing"), "the line says: \(line.label)")
        let services = app.buttons["bookingSettings.requirements.servicesRow"]
        XCTAssertTrue(services.waitToExist(timeout: 5) && services.isHittable, "the list was not scrolled to")
        XCTAssertTrue(services.label.contains("No price"), "the services row says: \(services.label)")
        XCTAssertFalse(services.label.contains("Required"), "values are not 'Required': \(services.label)")
        XCTAssertFalse(app.addButton(of: "services").exists, "Go online pushed Services")
        XCTAssertTrue(app.element("bookingSettings.notOnline").exists, "something was published")
        XCTAssertTrue(app.scrollUntilExists(goOnline))
        XCTAssertEqual(goOnline.label, label, "Go online renamed itself")
    }

    func testSeeWhatsMissingShowsTheListWithoutTheWarning() {
        let app = launch()
        app.openSettingsRow("more.bookingPageRow")
        let status = app.element("bookingSettings.notOnline")
        XCTAssertTrue(status.waitToExist(timeout: 8))
        XCTAssertTrue(status.label.contains("1 item missing"), "the status says: \(status.label)")

        app.tapButton("bookingSettings.seeMissingButton")

        let services = app.buttons["bookingSettings.requirements.servicesRow"]
        XCTAssertTrue(services.waitToExist(timeout: 5) && services.isHittable, "the list was not scrolled to")
        XCTAssertFalse(app.element("bookingSettings.requirements.missingLine").exists, "a look is not an attempt")
    }

    func testSetPricesFromTheServicesRowPutsThePageInReach() {
        let app = launch()
        app.openSettingsRow("more.bookingPageRow")
        let services = app.buttons["bookingSettings.requirements.servicesRow"]
        XCTAssertTrue(app.scrollUntilExists(services))
        app.bringIntoView(services)
        services.tap()

        setTwoPrices(app)

        XCTAssertTrue(app.scrollUntilExists(services))
        XCTAssertTrue(waitForLabel(services, lacking: "No price"), "the chip stayed: \(services.label)")
        XCTAssertTrue(app.scrollUntilExists(app.element("bookingSettings.requirements.readyNotice")), "not ready")
    }

    func testHomeCardWithOnlyPricesMissingOpensSetPrices() {
        let app = launch(extra: ["-uiHome"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        let card = app.element("home.pageOffline")
        XCTAssertTrue(card.waitToExist(timeout: 8), "no page card")

        app.tapButton("home.pageOffline.setPricesButton")

        setTwoPrices(app)
        let goOnline = app.buttons["home.pageOffline.button"]
        XCTAssertTrue(goOnline.waitToExist(timeout: 8), "the card does not offer Go online")
    }

    // MARK: - Helpers

    private func launch(extra: [String] = []) -> XCUIApplication {
        XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-uiSeed", "onboardedNoPrices", "-uiOnline", "fake"] + extra
        )
    }

    /// Set prices (V1-V4): types a value in both rows, "Next" moving between them, and saves; the sheet closes.
    private func setTwoPrices(_ app: XCUIApplication) {
        let save = app.buttons["setPrices.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 5), "Set prices did not open")
        XCTAssertFalse(save.isEnabled, "Save before any value")
        let first = app.textFields["setPrices.priceField.0"]
        XCTAssertTrue(first.waitToExist(timeout: 5))
        first.tap()
        first.typeText("60")
        app.tapButton("setPrices.nextButton")
        app.textFields["setPrices.priceField.1"].typeText("180")
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.waitUntilGone(save, timeout: 8), "Set prices stayed open")
    }

    private func waitForLabel(_ element: XCUIElement, lacking text: String, timeout: TimeInterval = 8) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.exists && !element.label.contains(text) }
    }
}
