//
//  AppleSignInUITests.swift
//  BelloHubUITests
//

import XCTest

/// Sign in with Apple, the main way in (D44). The system sheet cannot be driven, so the button signs the fixed dev
/// Apple user in through `LocalDevAuthProvider` when the app runs with `-uiTesting`.
@MainActor
final class AppleSignInUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAppleSignInPrefillsTheNameAndReachesHome() {
        let app = XCUIApplication.launchedForUITests()

        app.createAccountWithApple()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitForExistence(timeout: 5))
        let name = app.textFields["onboarding.about.nameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        XCTAssertEqual(name.value as? String, "Helena Duarte")
        XCTAssertNotEqual(name.placeholderValue, name.value as? String)

        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.greeting"].label.contains("Helena"))
    }

    /// D62-1: Apple gives no phone, so the setup asks the WhatsApp number her page offers clients (optional); a wrong
    /// number stops on About you with the reason, a right one reaches Booking page, WhatsApp for clients.
    func testSetupAsksWhatsAppForClients() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccountWithApple()
        let field = app.textFields["onboarding.about.whatsAppField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertEqual(field.value as? String, field.placeholderValue, "Apple gives no phone to prefill")

        app.type("12", intoField: "onboarding.about.whatsAppField")
        app.tapButton("onboarding.about.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].exists, "a wrong number keeps her on About you")
        app.replaceText(inField: "onboarding.about.whatsAppField", with: "+5511977771234")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        // ENTRY-01: Ready says the page is next; with a number given, nothing about WhatsApp is left.
        let card = app.element("onboarding.ready.linkCard")
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        XCTAssertTrue(card.label.contains("go online"), card.label)
        XCTAssertFalse(card.label.contains("WhatsApp"), card.label)
        app.tapButton("onboarding.ready.continueButton")

        app.openMoreRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.whatsAppRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(row.label.contains("97777"), row.label)
    }

    func testThePhoneStepOffersAppleToo() {
        let app = XCUIApplication.launchedForUITests()
        app.tapButton("welcome.phoneButton")
        XCTAssertTrue(app.textFields["signIn.phoneField"].waitForExistence(timeout: 5))

        app.tapButton("signIn.appleButton")

        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitForExistence(timeout: 5))
    }

    func testThePhoneWayStillWorks() {
        let app = XCUIApplication.launchedForUITests()

        app.createAccount()

        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitForExistence(timeout: 5))
        let name = app.textFields["onboarding.about.nameField"]
        // An empty field reports its placeholder as its value, so "nothing prefilled" means value == placeholder.
        XCTAssertEqual(name.value as? String, name.placeholderValue, "a phone sign-in has no name to prefill")
    }
}
