//
//  NoticeLevelsReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of the notice levels (D125, NOTICE-1) where they changed most:
/// Home's and Calendar's one notice place (the time-zone row), the booking page, the delete-account sheet (one card,
/// the billing line, the action line), a booking request (its one notice place) and Availability; in dark and light.
/// It only runs when a folder is given, so every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder> TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/NoticeLevelsReviewUITests`. `TEST_RUNNER_SCREENSHOT_AX3=1` shoots the same
/// screens at the accessibility size AX3, named with `-ax3`; `TEST_RUNNER_SCREENSHOT_DEVICE` prefixes the names.
@MainActor
final class NoticeLevelsReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var environment: [String: String] { ProcessInfo.processInfo.environment }
    private var locales: [String] {
        environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private var isAX3: Bool { environment["SCREENSHOT_AX3"] == "1" }
    private var device: String { environment["SCREENSHOT_DEVICE"] ?? "iphone" }
    private static let modes = ["dark", "light"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testHomeAndCalendarNoticePlace() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, ["-uiSeed", "onboarded", "-uiTimeZoneNotice", "-uiTab", "home"],
                                 environment: ["TZ": "Europe/Rome"])
                _ = app.element("home.timeZoneNotice").waitToExist(timeout: 15)
                save(app, "home-\(mode)-\(locale)")
                app.openCalendarTab()
                _ = app.element("calendar.timeZoneNotice").waitToExist(timeout: 10)
                save(app, "calendar-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    func testSettingsNotices() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, ["-uiSeed", "onboarded", "-uiUpcomingBookings", "2"])
                app.openSettingsRow("more.bookingPageRow")
                waitForScreen(app, leaving: "more.bookingPageRow")
                save(app, "booking-page-\(mode)-\(locale)")
                app.goBack()
                app.tapButton("more.availabilityRow")
                waitForScreen(app, leaving: "more.availabilityRow")
                save(app, "availability-\(mode)-\(locale)")
                app.goBack()
                app.tapButton("more.accountRow")
                app.bringIntoView(app.buttons["account.deleteButton"])
                app.tapButton("account.deleteButton")
                _ = app.element("deleteAccount.upcomingNotice").waitToExist(timeout: 10)
                save(app, "delete-account-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    func testBookingRequestNotices() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, ["-uiSeed", "onboarded", "-uiInbox", "fixtures"])
                app.openAlertsTab()
                _ = app.element("alerts.request.req-ana").waitToExist(timeout: 15)
                app.scrollToAndTap(prefix: "alerts.request.req-ana.action")
                _ = app.element("bookingRequest.notices").waitToExist(timeout: 10)
                save(app, "booking-request-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    private func launch(
        _ locale: String, _ mode: String, _ arguments: [String], environment: [String: String] = [:]
    ) -> XCUIApplication {
        let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
        return XCUIApplication.launchedForUITests(
            locale: locale, arguments: arguments + size + (mode == "dark" ? ["-uiDark"] : []),
            environment: environment
        )
    }

    /// Waits for a screen with no single element to wait on (its list loads), without a fixed sleep: the navigation
    /// bar settles first.
    /// The pushed screen is in place once the row that opened it is gone: a navigation bar alone already exists
    /// mid-push, which shot the booking page half slid in.
    private func waitForScreen(_ app: XCUIApplication, leaving row: String) {
        _ = app.descendants(matching: .any)[row].firstMatch.waitToVanish(timeout: 10)
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let file = "\(device)-\(name)\(isAX3 ? "-ax3" : "")"
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(file).png"))
    }
}
