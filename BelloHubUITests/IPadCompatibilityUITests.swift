//
//  IPadCompatibilityUITests.swift
//  BelloHubUITests
//

import XCTest

/// The iPad pass of D98 (wave 5 ST-02): v1 is iPhone only, but the iPhone app still installs on an iPad in
/// compatibility mode and App Review may test it there. This walks the tasks a reviewer would try (sign-in, the vault
/// opening, the agenda, a client, the treatment flow, the paywall), portrait and landscape, and saves a screenshot of
/// each screen for a person to read. It needs a folder, so it skips everywhere else:
/// `SIM_NAME="iPad Pro 11-inch (M5)" TEST_RUNNER_IPAD_PASS_DIR=<folder>` before
/// `scripts/test.sh only BelloHubUITests/IPadCompatibilityUITests` (docs/store/README.md, "iPad compatibility pass").
/// The assertions are the ones the iPhone flow tests make, so a layout that hides a primary action on the iPad window
/// fails here.
@MainActor
final class IPadCompatibilityUITests: XCTestCase {
    private var folder: URL!

    override func setUp() async throws {
        continueAfterFailure = false
        guard let path = ProcessInfo.processInfo.environment["IPAD_PASS_DIR"], !path.isEmpty else {
            throw XCTSkip("The iPad pass runs only with TEST_RUNNER_IPAD_PASS_DIR set (see the type's comment).")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        XCUIDevice.shared.orientation = .portrait
    }

    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
    }

    /// Welcome, the phone sign-in with the development code, the setup, Home; then a relaunch lands on the Locked
    /// screen and the unlock opens the vault.
    func testSignInAndTheVaultOpening() {
        let first = XCUIApplication.launchedForUITests()
        XCTAssertTrue(first.buttons["signIn.appleButton"].waitForExistence(timeout: 10), "Welcome")
        save("01-welcome")
        first.tapButton("welcome.phoneButton")
        first.type("+14155552671", intoField: "signIn.phoneField")
        save("02-sign-in-phone")
        first.tapButton("signIn.sendButton")
        first.type(XCUIApplication.developmentCode, intoField: "signIn.codeField")
        XCTAssertTrue(first.staticTexts["onboarding.about.title"].waitForExistence(timeout: 5), "About you")
        save("03-setup-about")
        first.completeSetup()
        XCTAssertTrue(first.staticTexts["onboarding.ready.title"].waitForExistence(timeout: 5), "Ready")
        save("04-setup-ready")
        first.tapButton("onboarding.ready.continueButton")
        XCTAssertTrue(first.staticTexts["home.greeting"].waitForExistence(timeout: 5), "Home after the setup")
        first.terminate()

        let second = XCUIApplication.launchedForUITests(arguments: ["-uiKeepState", "-uiBiometrics", "cancelFirst"])
        XCTAssertTrue(second.staticTexts["locked.title"].waitForExistence(timeout: 5), "Locked")
        save("05-locked")
        second.tapButton("locked.unlockButton")
        XCTAssertTrue(second.staticTexts["home.greeting"].waitForExistence(timeout: 5), "the vault opens")
    }

    /// Home, the calendar and a client, in portrait and then in landscape (an iPad is often held that way, and the
    /// compatibility window rotates with it).
    func testAgendaAndAClient() {
        let app = XCUIApplication.launchedOnHome()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 10), "Home")
        save("06-home")
        app.openCalendarTab()
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 8), "Calendar")
        save("07-calendar")
        app.openClientsTab()
        XCTAssertTrue(app.waitForClientRow(timeout: 8), "a client row")
        save("08-clients")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.element("clientProfile.name").waitForExistence(timeout: 8), "the client")
        save("09-client")

        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.element("clientProfile.name").waitForExistence(timeout: 5), "the client in landscape")
        save("10-client-landscape")
        app.goBack()
        app.tab(0).tap()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5), "Home in landscape")
        save("11-home-landscape")
        app.openCalendarTab()
        save("12-calendar-landscape")
    }

    /// The treatment flow for the seeded client: the form, a (scripted) photo, the note, Finalize.
    func testTreatmentFlow() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitForExistence(timeout: 30), "the form")
        save("13-treatment-form")
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitForExistence(timeout: 15), "the camera")
        save("14-treatment-camera")
        app.tapButton("treatmentFlow.camera.captureButton")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitForExistence(timeout: 20), "the photo")
        app.typeNotes("Skin a little sensitive around the cheeks.")
        save("15-treatment-filled")
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitForExistence(timeout: 15), "Finalized")
        save("16-treatment-saved")
    }

    /// The 11th registration opens the paywall, with restore and the legal links on it (App Review 3.1.2), then the
    /// Plan screen from More.
    func testPaywallAndPlan() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiRegisteredClients", "10", "-uiPlan", "none"]
        )
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Carla Dias", intoField: "newClient.nameField")
        app.type("11981230011", intoField: "newClient.phoneField")
        app.type("11981230011", intoField: "newClient.confirmPhoneField")
        app.type("carla@example.com", intoField: "newClient.emailField")
        app.type("carla@example.com", intoField: "newClient.confirmEmailField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["paywall.title"].waitForExistence(timeout: 5), "the paywall")
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitForExistence(timeout: 5), "the offers")
        save("17-paywall")
        let terms = app.buttons["plan.legal.termsButton"]
        app.bringIntoView(terms)
        XCTAssertTrue(app.buttons["plan.restoreButton"].exists, "Restore on the paywall")
        XCTAssertTrue(app.buttons["plan.legal.privacyButton"].exists, "Privacy on the paywall")
        save("18-paywall-legal")
        app.tapButton("paywall.closeButton")
        app.terminate()

        let again = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", "none"])
        again.openMoreRow("more.planRow")
        XCTAssertTrue(again.buttons["plan.choice.yearly"].waitForExistence(timeout: 5), "the Plan screen")
        save("19-plan")
    }

    // MARK: - Helpers

    /// The whole screen, not the app's element: on an iPad the iPhone app is a window, and what surrounds it (its
    /// position, the wallpaper, the window controls) is part of what a reviewer sees.
    private func save(_ name: String) {
        let shot = XCUIScreen.main.screenshot()
        try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
