//
//  OnboardingReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// The setup's screens for the owner's review (D115), in dark mode: About you, Where do you see clients (her place
/// with an address, then home visits with an area), Profession, Services and Ready. Each is kept as an attachment;
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder>` also saves `<localization>-<screen>.png`, and
/// `TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de` picks the localizations (English alone by default, so Full stays fast).
/// The Profession step must fit the screen without scrolling at the default text size: the last card and Continue are
/// both on screen.
@MainActor
final class OnboardingReviewUITests: XCTestCase {
    private var folder: URL?
    /// The band above Continue that its bar's background covers.
    private static let barClearance: CGFloat = 24
    /// The screen height the Profession step must fit without scrolling (the canvas iPhone).
    private static let fitHeight: CGFloat = 844

    private static let locales: [String] = {
        ProcessInfo.processInfo.environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }()

    override func setUp() async throws {
        continueAfterFailure = true
        if let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            folder = url
        }
    }

    func testSetupStepsInDark() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiDark"])
            app.createAccount()
            XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 8), "\(locale) about")
            app.type("Maria Silva", intoField: "onboarding.about.nameField")
            app.type("Maria Beauty", intoField: "onboarding.about.businessField")
            app.dismissKeyboard()
            save(app, locale, "1-about")
            app.tapButton("onboarding.about.continueButton")

            XCTAssertTrue(app.staticTexts["onboarding.workplace.title"].waitToExist(timeout: 5), "\(locale) where")
            app.tapButton("onboarding.workplace.mode.studio")
            app.pickFirstAddress()
            save(app, locale, "2-where-place")
            app.tapButton("onboarding.workplace.mode.clientHomes")
            let area = app.textFields["onboarding.workplace.areaField"]
            XCTAssertTrue(area.waitToExist(timeout: 5))
            // On a small iPhone the field sits under the Continue bar until the step scrolls.
            let bar = app.buttons["onboarding.workplace.continueButton"]
            if area.frame.maxY > bar.frame.minY - Self.barClearance { app.swipeUp() }
            area.waitToBeHittable(timeout: 5)
            area.tap()
            XCTAssertTrue(app.keyboards.firstMatch.waitToExist(timeout: 5), "\(locale): the area field took no focus")
            area.typeText("Zona Sul")
            // The bar's top is the button's less its 16 pt padding.
            XCTAssertLessThanOrEqual(
                area.frame.maxY, bar.frame.minY - 16, "\(locale): the focused area field is under the bar"
            )
            save(app, locale, "2c-where-typing")
            app.dismissKeyboard()
            save(app, locale, "2b-where-homes")
            app.tapButton("onboarding.workplace.mode.both")
            app.tapButton("onboarding.workplace.continueButton")

            XCTAssertTrue(app.staticTexts["onboarding.profession.title"].waitToExist(timeout: 5))
            app.tapButton("onboarding.profession.choice.esthetician")
            app.tapButton("onboarding.profession.choice.lash")
            let other = app.buttons["onboarding.profession.choice.other"]
            let next = app.buttons["onboarding.profession.continueButton"]
            // The canvas size (390 × 844) and larger; an iPhone SE scrolls the last row.
            if app.frame.height >= Self.fitHeight {
                XCTAssertTrue(other.isHittable && other.frame.maxY <= next.frame.minY,
                              "\(locale): every profession fits above Continue without scrolling")
            }
            save(app, locale, "3-profession")
            app.tapButton("onboarding.profession.continueButton")

            XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5))
            save(app, locale, "4-services")
            app.tapButton("onboarding.services.continueButton")

            XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
            XCTAssertTrue(app.element("onboarding.ready.linkRow").waitToExist(timeout: 5))
            save(app, locale, "5-ready")
            app.terminate()
        }
    }

    // MARK: - Helpers

    private func save(_ app: XCUIApplication, _ locale: String, _ name: String) {
        let shot = keepScreenshot(app, named: "\(locale)-\(name)")
        guard let folder else { return }
        try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(locale)-\(name).png"))
    }
}
