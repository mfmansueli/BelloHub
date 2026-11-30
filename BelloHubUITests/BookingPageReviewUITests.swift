//
//  BookingPageReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of Booking page's "Before going online" section (owner,
/// 2026-11-28): the link Required, the place Optional, the starter hours Check and the notice, then the same section
/// once the link is chosen (ready, the hours still Check), in dark and light. It only runs when a folder is given, so
/// every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/BookingPageReviewUITests`.
@MainActor
final class BookingPageReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var locales: [String] {
        ProcessInfo.processInfo.environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private static let modes = ["dark", "light"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testBeforeGoingOnlineSection() {
        for locale in locales {
            for mode in Self.modes {
                let app = XCUIApplication.launchedForUITests(
                    locale: locale,
                    arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"] + (mode == "dark" ? ["-uiDark"] : [])
                )
                app.openSettingsRow("more.bookingPageRow")
                let link = app.buttons["bookingSettings.requirements.linkRow"]
                // The "Add the required items" notice is gone (D125): the section itself is the landmark.
                let section = app.element("bookingSettings.requirementsSection")
                _ = app.scrollUntilExists(section)
                app.bringIntoView(section)
                app.bringIntoView(link)
                save(app, "readiness-pending-\(mode)-\(locale)")

                link.tap()
                app.tapButton("shareLink.suggestion.maria-silva")
                let saveLink = app.buttons["shareLink.saveAddressButton"]
                _ = saveLink.waitToBeEnabled(timeout: 5)
                saveLink.tap()
                _ = app.element("shareLink.notOnline").waitToExist(timeout: 5)
                app.goBack()
                let ready = app.element("bookingSettings.requirements.readyNotice")
                _ = app.scrollUntilExists(ready)
                app.bringIntoView(ready)
                app.bringIntoView(link)
                save(app, "readiness-ready-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    private func save(_ app: XCUIApplication, _ name: String) {
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
