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
        app.openSettingsRow("more.bookingPageRow")
        // The number is edited on Booking page itself (MR-B10), under "On your page".
        XCTAssertTrue(app.scrollUntilExists(app.textFields["clientWhatsApp.numberField"]))
        app.scrollUntilHittable(app.textFields["clientWhatsApp.numberField"])

        app.replaceText(inField: "clientWhatsApp.numberField", with: "+5511977771234")
        app.tapButton("clientWhatsApp.saveButton")
        XCTAssertTrue(app.buttons["clientWhatsApp.hideButton"].waitToExist(timeout: 5))

        app.tapButton("clientWhatsApp.hideButton")
        XCTAssertTrue(app.element("clientWhatsApp.hiddenNotice").waitToExist(timeout: 5))
        XCTAssertFalse(app.buttons["clientWhatsApp.hideButton"].exists)
    }
}
