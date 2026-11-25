//
//  ClientWhatsAppUITests.swift
//  BelloHubUITests
//

import XCTest

/// "WhatsApp for clients" (D62-1): from the booking page settings she sets the number her page offers, or shows none.
@MainActor
final class ClientWhatsAppUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSetAndHideTheNumberClientsWriteTo() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.whatsAppRow"]))
        app.tapButton("bookingSettings.whatsAppRow")

        app.replaceText(inField: "clientWhatsApp.numberField", with: "+5511977771234")
        app.tapButton("clientWhatsApp.saveButton")
        XCTAssertTrue(app.buttons["clientWhatsApp.hideButton"].waitForExistence(timeout: 5))

        app.tapButton("clientWhatsApp.hideButton")
        XCTAssertTrue(app.element("clientWhatsApp.hiddenNotice").waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["clientWhatsApp.hideButton"].exists)
    }
}
