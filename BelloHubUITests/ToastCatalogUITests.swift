//
//  ToastCatalogUITests.swift
//  BelloHubUITests
//

import XCTest

/// The toast component through the Design Catalog (`-designCatalog -catalogSection toasts`): every kind's identifier,
/// the button's, the layout at AX5 and in Arabic, and a live toast through the real service and host with
/// `-uiToastHold`.
@MainActor
final class ToastCatalogUITests: XCTestCase {
    private let kinds = ["done", "sent", "waiting", "problem", "working"]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testEveryKindHasItsIdentifier() {
        let app = launchCatalog()

        for kind in kinds {
            XCTAssertTrue(reveal(app.staticTexts["catalog.toast.\(kind).message.\(kind)"], in: app), "\(kind)")
        }
        XCTAssertTrue(reveal(app.buttons["catalog.toast.undo.action"], in: app))
        XCTAssertTrue(reveal(app.buttons["catalog.toast.tryAgain.action"], in: app))
    }

    func testHeldToastStaysAndItsButtonRuns() throws {
        let app = launchCatalog(arguments: ["-uiToastHold"])
        let show = app.buttons["catalog.toast.show.undo"]
        try XCTSkipUnless(show.waitToExist(timeout: 5), "the catalog's live toasts need the app's toast service")

        show.tap()
        let message = app.staticTexts["toast.message.done"]
        XCTAssertTrue(message.waitToExist(timeout: 5))
        let undo = app.buttons["toast.action"]
        XCTAssertTrue(undo.exists)

        // Proving it does not leave: past the 6 s a toast with a button stays without the hold.
        sleep(7)
        XCTAssertTrue(message.exists, "-uiToastHold keeps the toast past its usual time")

        undo.tap()
        XCTAssertTrue(message.waitToVanish(timeout: 5))
        XCTAssertEqual(app.staticTexts["catalog.toast.actionRuns"].label, "Undo ran 1")
    }

    func testTappingTheWordsDismissesAToastWithoutAButton() throws {
        let app = launchCatalog(arguments: ["-uiToastHold"])
        let show = app.buttons["catalog.toast.show.sent"]
        try XCTSkipUnless(show.waitToExist(timeout: 5), "the catalog's live toasts need the app's toast service")

        show.tap()
        let message = app.staticTexts["toast.message.sent"]
        XCTAssertTrue(message.waitToExist(timeout: 5))
        XCTAssertFalse(app.buttons["toast.action"].exists)
        XCTAssertGreaterThan(
            message.frame.midY, app.windows.firstMatch.frame.midY, "the pill sits near the bottom of the screen"
        )

        message.tap()
        XCTAssertTrue(message.waitToVanish(timeout: 5))
    }

    func testTheButtonGoesUnderTheWordsAtAX5() {
        let app = launchCatalog(arguments: ["-catalogTextSize", "accessibility5"])
        let message = app.staticTexts["catalog.toast.undo.message.done"]
        let button = app.buttons["catalog.toast.undo.action"]
        XCTAssertTrue(reveal(button, in: app))

        XCTAssertGreaterThanOrEqual(button.frame.minY, message.frame.maxY - 1, "the button sits under the words")
        let window = app.windows.firstMatch.frame
        let pill = message.frame.union(button.frame)
        XCTAssertLessThanOrEqual(pill.height, window.height / 3, "the pill stays under a third of the screen")
    }

    func testArabicPutsTheButtonOnTheLeft() {
        let app = launchCatalog(locale: "ar")
        let message = app.staticTexts["catalog.toast.undo.message.done"]
        let button = app.buttons["catalog.toast.undo.action"]
        XCTAssertTrue(reveal(button, in: app))

        XCTAssertLessThan(
            button.frame.midX, message.frame.midX, "in Arabic the icon and words are on the right, the button left"
        )
    }

    // MARK: - Helpers

    /// Scrolls the catalog until the element is on screen: rows below the fold are not in the accessibility tree.
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        for _ in 0..<6 {
            if element.waitToExist(timeout: 2), element.isHittable { return true }
            app.swipeUp()
        }
        return element.exists
    }

    private func launchCatalog(locale: String? = nil, arguments: [String] = []) -> XCUIApplication {
        XCUIApplication.launchedForUITests(
            locale: locale, arguments: ["-designCatalog", "-catalogSection", "toasts"] + arguments
        )
    }
}
