//
//  ChoiceRowReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of choice rows with long values in the languages whose words run
/// longest (pt-BR, de, tr, hi, ar), to see that a row's title and value are never cut (owner, 2026-11-28: "Business
/// time zone" was cut off at the bottom). Germany has one time zone (the menu row), the United States many (the row
/// that pushes the list); New appointment shows the Client and Service rows. It only runs when a folder is given, so
/// every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots scripts/test.sh only BelloHubUITests/ChoiceRowReviewUITests`.
@MainActor
final class ChoiceRowReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private static let locales = ["pt-BR", "de", "tr", "hi", "ar"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testTimeZoneRowsInLongLanguages() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded"])
            _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10)
            app.tab(4).tap()
            XCTAssertTrue(app.scrollUntilExists(app.buttons["more.languageRegionRow"]), "\(locale) no row")
            app.tapButton("more.languageRegionRow")
            for region in ["DE", "US"] {
                choose(region: region, locale: locale, in: app)
                let timeZone = app.buttons["languageRegion.timeZoneMenu"]
                _ = timeZone.waitToExist(timeout: 5)
                app.bringIntoView(timeZone)
                save(app, "timezone-\(region)-\(locale)")
                app.scrollToTop()
            }
            app.terminate()
        }
    }

    func testNewAppointmentRowsInLongLanguages() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded", "-uiHome"])
            _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10)
            let newAppointment = app.buttons["home.quick.newAppointment"]
            if newAppointment.waitToExist(timeout: 5) {
                if !newAppointment.isHittable { app.swipeUp() }
                newAppointment.tap()
                _ = app.buttons["newAppointment.clientRow"].waitToExist(timeout: 5)
                save(app, "new-appointment-\(locale)")
            }
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// Picks a region in the pushed list by its name in the app's language (the runner names it the same way).
    private func choose(region code: String, locale: String, in app: XCUIApplication) {
        let row = app.buttons["languageRegion.regionRow"]
        guard row.waitToExist(timeout: 5) else { return }
        app.bringIntoView(row)
        row.tap()
        let name = Locale(identifier: locale).localizedString(forRegionCode: code) ?? code
        let option = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'languageRegion.region.' AND label CONTAINS %@", name
        )).firstMatch
        guard option.waitToExist(timeout: 5) else { return }
        app.scrollUntilVisible(option)
        option.tap()
        _ = row.waitToExist(timeout: 5)
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
