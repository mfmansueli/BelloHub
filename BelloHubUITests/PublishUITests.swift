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
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))
        XCTAssertFalse(app.buttons["bookingSettings.goOnlineButton"].exists, "no address, nothing to publish")
        XCTAssertFalse(app.buttons["bookingSettings.stopButton"].exists)

        // Choose the suggested address: the link is still a preview, with the button that puts her online.
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("shareLink.linkText").label.hasSuffix("bellohub.app/maria-silva"))

        // Go online: the fake server accepts the page and the screen says the link works.
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitToExist(timeout: 10))
        XCTAssertFalse(app.buttons["shareLink.goOnlineButton"].exists)

        // Share your link offers her live page too.
        XCTAssertTrue(app.buttons["shareLink.viewPageButton"].waitToExist(timeout: 5))

        // The link card and the More row follow.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("bookingSettings.onlineStatus").waitToExist(timeout: 5))
        openAndCloseLivePage(app)
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.stopButton"]))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        // The row's words since the More canvas (MR-M1): "Online · taking bookings".
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "taking bookings"))

        // Stop: the page says it is offline (not "not online yet": it was online) and the link goes back to a preview.
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.stopButton"]))
        app.tapButton("bookingSettings.stopButton")
        app.tapButton("bookingSettings.stopConfirmButton")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))
        XCTAssertTrue(app.waitUntilGone(app.buttons["bookingSettings.stopButton"]))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "Offline"))
    }

    /// D261: Go online with her own place chosen and no address yet publishes nothing and opens no screen: the place
    /// row is shown missing in the list, and the row opens the address step; Back returns, still not online.
    func testGoOnlineWithoutAddressShowsThePlaceRow() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboardedNoAddress", "-uiOnline", "fake"]
        )
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitToExist(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.tapButton("bookingSettings.goOnlineButton")

        XCTAssertTrue(app.element("bookingSettings.requirements.missingLine").waitToExist(timeout: 5), "no warning")
        XCTAssertFalse(app.buttons["workplace.saveButton"].exists, "Go online opened another screen")
        let place = app.buttons["bookingSettings.requirements.placeRow"]
        XCTAssertTrue(place.waitToExist(timeout: 5) && place.label.contains("Required"), "place: \(place.label)")
        app.bringIntoView(place)
        place.tap()
        XCTAssertTrue(app.buttons["workplace.saveButton"].waitToExist(timeout: 5), "the address step did not open")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 5), "nothing was published")
    }

    /// D205: her page lives at an address her other device chose, and that device took it offline. This device shows
    /// that address and that state, never its own; Go online changes the state only, never the address.
    func testASecondDeviceShowsTheLivePageAndGoOnlineKeepsItsAddress() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "otherDevice"])
        app.openSettingsRow("more.bookingPageRow")
        let link = app.element("bookingSettings.linkText")
        XCTAssertTrue(link.waitToExist(timeout: 10))
        XCTAssertTrue(waitForLabel(link, containing: "bellohub.app/maria-studio"), "the address the server holds")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))

        app.tapButton("bookingSettings.goOnlineButton")

        XCTAssertTrue(app.element("bookingSettings.onlineStatus").waitToExist(timeout: 10))
        XCTAssertTrue(link.label.hasSuffix("bellohub.app/maria-studio"), "Go online changed the address")
    }

    /// ENTRY-02: once her page is online, Share your link and the booking page settings offer notifications with the
    /// Home offer's words, so the first booking request does not arrive without a sound. Never before.
    func testGoingOnlineOffersNotifications() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))
        XCTAssertFalse(app.element("bookingSettings.notificationOffer").exists, "offered before the page is online")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitToExist(timeout: 10))

        let offer = app.buttons["shareLink.notificationOffer.button"]
        XCTAssertTrue(offer.waitToExist(timeout: 5), "no notification offer once online")
        app.scrollUntilHittable(offer)
        offer.tap()
        XCTAssertTrue(app.waitUntilGone(offer), "the offer stayed after she said yes")
    }

    /// SET-05: once the page is online, a new address asks first and says the old links keep working for a while.
    func testChangingTheAddressWhileOnlineWarnsFirst() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        app.openSettingsRow("more.bookingPageRow")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitToExist(timeout: 10))

        app.replaceText(inField: "shareLink.addressField", with: "maria-silva-studio")
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        let confirm = app.buttons["shareLink.changeConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "a live address does not change without a word")
        XCTAssertTrue(app.element("shareLink.linkText").label.hasSuffix("bellohub.app/maria-silva"), "not yet")
        confirm.tap()
        XCTAssertTrue(waitForLabel(app.element("shareLink.linkText"), containing: "maria-silva-studio"))
    }

    func testWithoutAServerThePageStaysAPreview() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8))
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitToExist(timeout: 5))
        // No server: going online fails honestly, and the link stays a preview.
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.publishError").waitToExist(timeout: 10))
        // One notice at a time (D125): the failure stands in for the "Not online yet" line; Go online stays.
        XCTAssertFalse(app.element("shareLink.notOnline").exists)
        XCTAssertTrue(app.buttons["shareLink.goOnlineButton"].exists)
    }

    /// Every readiness row opens what fixes it (SET-03): services and hours, before the page is online. The seed has a
    /// service waiting for its value, so the services row opens Set prices (V1); Cancel returns.
    func testReadinessRowsOpenWhatFixesThem() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.requirements.servicesRow"]))
        app.tapButton("bookingSettings.requirements.servicesRow")
        XCTAssertTrue(app.buttons["setPrices.saveButton"].waitToExist(timeout: 5), "Set prices did not open")
        app.tapButton("setPrices.cancelButton")

        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.requirements.hoursRow"]))
        app.tapButton("bookingSettings.requirements.hoursRow")
        XCTAssertTrue(app.buttons["availability.addButton"].waitToExist(timeout: 5), "Availability did not open")
    }

    /// "Before going online" (owner, 2026-11-28): only the link and a service read as required. Before her link the
    /// link row says Required (no separate notice repeats it, D125); the place never says Required and the starter
    /// hours say Check, and neither keeps the page offline. Once the link is chosen nothing says Required and the
    /// status line says she is ready, while the hours still say Check.
    func testBeforeGoingOnlineMarksOnlyTheLinkAndServicesRequired() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"]
        )
        app.openSettingsRow("more.bookingPageRow")
        let section = app.element("bookingSettings.requirementsSection")
        XCTAssertTrue(app.scrollUntilExists(section), "no Before going online section")
        let link = app.buttons["bookingSettings.requirements.linkRow"]
        let place = app.buttons["bookingSettings.requirements.placeRow"]
        let services = app.buttons["bookingSettings.requirements.servicesRow"]
        let hours = app.buttons["bookingSettings.requirements.hoursRow"]
        XCTAssertTrue(link.waitToExist(timeout: 5))
        XCTAssertTrue(link.label.contains("Required"), "the link row says: \(link.label)")
        XCTAssertTrue(app.scrollUntilExists(hours))
        // The seed has her studio's address: the place is done; unset it would say Required (D215).
        XCTAssertFalse(place.label.contains("Required"), "the place is never required: \(place.label)")
        XCTAssertFalse(services.label.contains("Required"), "the seeded services are set: \(services.label)")
        XCTAssertTrue(hours.label.contains("Check"), "the starter hours say: \(hours.label)")
        XCTAssertFalse(hours.label.contains("Required"), "the hours never block: \(hours.label)")
        XCTAssertFalse(app.element("bookingSettings.requirements.readyNotice").exists)

        // Her link chosen: nothing required is missing, the notice says ready, the hours still say Check.
        app.bringIntoView(link)
        link.tap()
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.element("shareLink.notOnline").waitToExist(timeout: 5))
        app.goBack()
        XCTAssertTrue(app.scrollUntilExists(app.element("bookingSettings.requirements.readyNotice")), "not ready")
        XCTAssertTrue(waitForLabel(link, containing: "maria-silva"), "the link row says: \(link.label)")
        XCTAssertFalse(link.label.contains("Required"), "a chosen link is not required: \(link.label)")
        XCTAssertTrue(hours.label.contains("Check"), "the hours still say: \(hours.label)")
    }

    // MARK: - Helpers

    /// "View my page" (SET-04): her live page opens in the in-app browser over the screen, and Done brings her back.
    private func openAndCloseLivePage(_ app: XCUIApplication) {
        let viewPage = app.buttons["bookingSettings.viewPageButton"]
        XCTAssertTrue(viewPage.waitToExist(timeout: 5))
        viewPage.tap()
        // The in-app browser's own Done button has no identifier of ours; it is the only way the system offers back.
        let done = app.buttons["Done"].firstMatch
        XCTAssertTrue(done.waitToExist(timeout: 10))
        done.tap()
        XCTAssertTrue(viewPage.waitToExist(timeout: 5))
    }

    private func waitForLabel(_ element: XCUIElement, containing text: String, timeout: TimeInterval = 8) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.exists && element.label.contains(text) }
    }
}
