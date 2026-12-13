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

    /// Apple answered, the server has not yet (3 s here, `-uiSlowAuth`): the capsule stays where it was, in its own
    /// color, with a spinner inside, so she sees it working and cannot tap twice; the phone way in waits; the setup
    /// opens when the sign-in ends. Dark and light.
    func testTheAppleButtonShowsItIsWorkingUntilTheSignInEnds() {
        for appearance in ["dark", "light"] {
            let app = XCUIApplication.launchedForUITests(
                arguments: ["-uiSlowAuth"] + (appearance == "dark" ? ["-uiDark"] : [])
            )
            // The Apple control and its UI-test overlay share the identifier (`UITestAppleOverlay`).
            let button = app.buttons["signIn.appleButton"].firstMatch
            XCTAssertTrue(button.waitToExist(timeout: 5))
            let before = button.frame

            app.createAccountWithApple()

            let working = app.element("signIn.appleButton.progress")
            XCTAssertTrue(working.waitToExist(timeout: 1), "no busy state (\(appearance))")
            XCTAssertFalse(button.exists, "the button can be tapped again while it works")
            let frame = working.frame
            XCTAssertEqual(frame.minY, before.minY, accuracy: 1, "the capsule moved (\(appearance))")
            XCTAssertEqual(frame.height, before.height, accuracy: 1, "the capsule changed height (\(appearance))")
            XCTAssertEqual(frame.width, before.width, accuracy: 1, "the capsule changed width (\(appearance))")
            XCTAssertFalse(app.buttons["welcome.phoneButton"].isEnabled, "the phone way in races the Apple sign-in")
            keepScreenshot(app, named: "appleSignIn-working-\(appearance)")
            XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 10))
            app.terminate()
        }
    }

    func testAppleSignInPrefillsTheNameAndReachesHome() {
        let app = XCUIApplication.launchedForUITests()

        app.createAccountWithApple()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        let name = app.textFields["onboarding.about.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5))
        XCTAssertEqual(name.value as? String, "Helena Duarte")
        XCTAssertNotEqual(name.placeholderValue, name.value as? String)

        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.greeting"].label.contains("Helena"))
    }

    /// D62-1: Apple gives no phone, so the setup asks the WhatsApp number her page offers clients (optional); a wrong
    /// number stops on About you with the reason, a right one reaches Booking page, WhatsApp for clients.
    func testSetupAsksWhatsAppForClients() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccountWithApple()
        let field = app.textFields["onboarding.about.whatsAppField"]
        XCTAssertTrue(field.waitToExist(timeout: 5))
        XCTAssertEqual(field.value as? String, field.placeholderValue, "Apple gives no phone to prefill")

        app.type("12", intoField: "onboarding.about.whatsAppField")
        app.tapButton("onboarding.about.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].exists, "a wrong number keeps her on About you")
        app.replaceText(inField: "onboarding.about.whatsAppField", with: "+5511977771234")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        // ENTRY-01, D115: Ready's checklist shows the number she gave, checked.
        let row = app.element("onboarding.ready.whatsAppRow")
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("97777"), row.label)
        app.tapButton("onboarding.ready.continueButton")

        app.openSettingsRow("more.bookingPageRow")
        // Booking page edits the number in place (D288): the field shows the one she gave.
        let saved = app.textFields["clientWhatsApp.numberField"]
        XCTAssertTrue(app.scrollUntilExists(saved))
        let value = saved.value as? String ?? ""
        XCTAssertTrue(value.contains("97777"), value)
    }

    func testThePhoneStepOffersAppleToo() {
        let app = XCUIApplication.launchedForUITests()
        app.tapButton("welcome.phoneButton")
        XCTAssertTrue(app.textFields["signIn.phoneField"].waitToExist(timeout: 5))

        app.tapButton("signIn.appleButton")

        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
    }

    func testThePhoneWayStillWorks() {
        let app = XCUIApplication.launchedForUITests()

        app.createAccount()

        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        let name = app.textFields["onboarding.about.nameField"]
        // An empty field reports its placeholder as its value, so "nothing prefilled" means value == placeholder.
        XCTAssertEqual(name.value as? String, name.placeholderValue, "a phone sign-in has no name to prefill")
    }
}
