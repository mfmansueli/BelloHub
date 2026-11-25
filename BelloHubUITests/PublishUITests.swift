//
//  PublishUITests.swift
//  BelloHubUITests
//

import XCTest

/// Putting the booking page online against the in-memory fake server (`-uiOnline fake`, DEBUG only): the link is a
/// preview until she goes online, the More row and the link card follow the real state, and Stop takes it down again.
@MainActor
final class PublishUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testGoOnlineFromShareLinkThenStop() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])

        // Before an address, nothing is online and the More row says so.
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["bookingSettings.goOnlineButton"].exists, "no address, nothing to publish")
        XCTAssertFalse(app.buttons["bookingSettings.stopButton"].exists)

        // Choose the suggested address: the link is still a preview, with the button that puts her online.
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("shareLink.linkText").label.hasSuffix("bellohub.app/maria-silva"))

        // Go online: the fake server accepts the page and the screen says the link works.
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["shareLink.goOnlineButton"].exists)

        // Share your link offers her live page too.
        XCTAssertTrue(app.buttons["shareLink.viewPageButton"].waitForExistence(timeout: 5))

        // The link card and the More row follow.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("bookingSettings.onlineStatus").waitForExistence(timeout: 5))
        openAndCloseLivePage(app)
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.stopButton"]))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "Taking bookings"))

        // Stop: the page says it is offline (not "not online yet": it was online) and the link goes back to a preview.
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.stopButton"]))
        app.tapButton("bookingSettings.stopButton")
        app.tapButton("bookingSettings.stopConfirmButton")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitForExistence(timeout: 8))
        XCTAssertTrue(app.waitUntilGone(app.buttons["bookingSettings.stopButton"]))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "Offline"))
    }

    /// ENTRY-02: once her page is online, Share your link and the booking page settings offer notifications with the
    /// Home offer's words, so the first booking request does not arrive without a sound. Never before.
    func testGoingOnlineOffersNotifications() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitForExistence(timeout: 8))
        XCTAssertFalse(app.element("bookingSettings.notificationOffer").exists, "offered before the page is online")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitForExistence(timeout: 10))

        let offer = app.buttons["shareLink.notificationOffer.button"]
        XCTAssertTrue(offer.waitForExistence(timeout: 5), "no notification offer once online")
        app.scrollUntilHittable(offer)
        offer.tap()
        XCTAssertTrue(app.waitUntilGone(offer), "the offer stayed after she said yes")
    }

    /// SET-05: once the page is online, a new address asks first and says the old links keep working for a while.
    func testChangingTheAddressWhileOnlineWarnsFirst() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        app.openMoreRow("more.bookingPageRow")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitForExistence(timeout: 10))

        app.replaceText(inField: "shareLink.addressField", with: "maria-silva-studio")
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        let confirm = app.buttons["shareLink.changeConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 5), "a live address does not change without a word")
        XCTAssertTrue(app.element("shareLink.linkText").label.hasSuffix("bellohub.app/maria-silva"), "not yet")
        confirm.tap()
        XCTAssertTrue(waitForLabel(app.element("shareLink.linkText"), containing: "maria-silva-studio"))
    }

    func testWithoutAServerThePageStaysAPreview() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitForExistence(timeout: 8))
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitForExistence(timeout: 5))
        // No server: going online fails honestly, and the link stays a preview.
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.publishError").waitForExistence(timeout: 10))
        XCTAssertTrue(app.element("shareLink.notOnline").exists)
    }

    /// Every readiness row opens what fixes it (SET-03): services and hours, before the page is online.
    func testReadinessRowsOpenWhatFixesThem() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.requirements.servicesRow"]))
        app.tapButton("bookingSettings.requirements.servicesRow")
        XCTAssertTrue(app.buttons["services.addButton"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.requirements.hoursRow"]))
        app.tapButton("bookingSettings.requirements.hoursRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addBreakButton"]))
    }

    // MARK: - Helpers

    /// "View my page" (SET-04): her live page opens in the in-app browser over the screen, and Done brings her back.
    private func openAndCloseLivePage(_ app: XCUIApplication) {
        let viewPage = app.buttons["bookingSettings.viewPageButton"]
        XCTAssertTrue(viewPage.waitForExistence(timeout: 5))
        viewPage.tap()
        // The in-app browser's own Done button has no identifier of ours; it is the only way the system offers back.
        let done = app.buttons["Done"].firstMatch
        XCTAssertTrue(done.waitForExistence(timeout: 10))
        done.tap()
        XCTAssertTrue(viewPage.waitForExistence(timeout: 5))
    }

    private func waitForLabel(_ element: XCUIElement, containing text: String, timeout: TimeInterval = 8) -> Bool {
        let matches = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", text), object: element
        )
        return XCTWaiter().wait(for: [matches], timeout: timeout) == .completed
    }

    private func waitUntilEnabled(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: element)
        return XCTWaiter().wait(for: [enabled], timeout: timeout) == .completed
    }
}
