//
//  HomeLayoutReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a design-review tool for HOME-2 (D120) that saves screenshots of Home with a next visit, Home on a
/// clear day and Quick access with iCloud full, in en, pt-BR, de and ar, at the default size and xxxLarge, in light
/// and dark, on whatever iPhone the run uses (an SE and a Pro Max for the review). It only runs when a folder is
/// given, so every plan skips it: `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots/home2 \`
/// `scripts/test.sh only BelloHubUITests/HomeLayoutReviewUITests`.
@MainActor
final class HomeLayoutReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private static let locales = ["en", "pt-BR", "de", "ar"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testHomeAndQuickAccess() {
        for locale in Self.locales {
            for size in ["default", "xxxLarge"] {
                for mode in ["light", "dark"] {
                    shoot(locale: locale, size: size, mode: mode)
                }
            }
        }
    }

    // MARK: - Helpers

    /// The screen's width in points names the iPhone in the file name: 375 is an SE, 440 a Pro Max.
    private func shoot(locale: String, size: String, mode: String) {
        let app = launch(locale: locale, size: size, mode: mode, arguments: ["-uiHome", "-uiSync", "full"])
        let tag = "\(locale)-\(size)-\(mode)-\(Int(app.windows.firstMatch.frame.width))pt"
        let next = app.element("home.next")
        _ = next.waitToExist(timeout: 10)
        save(app, "home-next-\(tag)")
        // The next visit and the two starts under it, as she sees them after one swipe on a small iPhone.
        app.swipeUp()
        _ = waitUntilStill(next)
        save(app, "home-next-scrolled-\(tag)")
        app.scrollToTop()
        app.buttons["home.avatarButton"].tap()
        let line = app.element("home.quickAccess.iCloudFull")
        _ = line.waitToExist(timeout: 5)
        _ = waitUntilStill(line)
        save(app, "quickAccess-iCloudFull-\(tag)")
        app.terminate()

        let clear = launch(locale: locale, size: size, mode: mode, arguments: [])
        _ = clear.element("home.empty").waitToExist(timeout: 10)
        save(clear, "home-clear-\(tag)")
        clear.swipeUp()
        _ = waitUntilStill(clear.element("home.empty"))
        save(clear, "home-clear-scrolled-\(tag)")
        clear.terminate()
    }

    private func launch(locale: String, size: String, mode: String, arguments: [String]) -> XCUIApplication {
        let sizeArguments = size == "xxxLarge"
            ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXXL"] : []
        return XCUIApplication.launchedForUITests(
            locale: locale,
            arguments: ["-uiSeed", "onboarded"] + arguments + sizeArguments + (mode == "dark" ? ["-uiDark"] : [])
        )
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let url = folder.appendingPathComponent("\(name).png")
        try? app.screenshot().pngRepresentation.write(to: url)
    }
}
