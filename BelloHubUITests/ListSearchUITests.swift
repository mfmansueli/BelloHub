//
//  ListSearchUITests.swift
//  BelloHubUITests
//

import XCTest

/// The one search of every list (D151): a magnifying glass at the top trailing corner that opens the field and narrows
/// the list, on Clients, the client picker, the merge and a long choice list.
@MainActor
final class ListSearchUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testClientsHasTheGlassAtTheTopAndFindsOne() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 10), "no client")
        expectGlassAtTopTrailing(app)
        narrow(app, rows: "clients.row.")
    }

    func testTheClientPickerHasTheGlassAndFindsOne() {
        let app = XCUIApplication.launchedOnHome()
        app.tapButton("home.quick.registerVisit")
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 10), "no picker")
        expectGlassAtTopTrailing(app)
        narrow(app, rows: "clientPicker.client.")
    }

    func testTheMergeHasTheGlassAndFindsOne() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        let ana = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa")).firstMatch
        XCTAssertTrue(ana.waitToExist(timeout: 10), "no Ana Costa")
        ana.tap()
        app.tapButton("clientProfile.editAction")
        XCTAssertTrue(app.textFields["clientEdit.nameField"].waitToExist(timeout: 5))
        app.swipeUp()
        app.tapButton("clientEdit.mergeRow")
        XCTAssertTrue(app.element("clientMerge.list").waitToExist(timeout: 5))
        expectGlassAtTopTrailing(app)
        narrow(app, rows: "clientMerge.row.")
    }

    /// The glass is found by its system name, so every language has to open it.
    func testTheGlassOpensInTurkishHindiAndIndonesian() {
        for language in ["tr", "hi", "id"] {
            let app = XCUIApplication.launchedOnHome(locale: language)
            app.openClientsTab()
            XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 10), "no client in \(language)")
            XCTAssertNotNil(app.openSearch(), "no search in \(language)")
            app.terminate()
        }
    }

    // MARK: - Helpers

    private func expectGlassAtTopTrailing(_ app: XCUIApplication) {
        let glass = app.searchGlass
        XCTAssertTrue(glass.waitToExist(timeout: 5), "no magnifying glass")
        XCTAssertGreaterThan(glass.frame.midX, app.frame.width / 2, "not at the trailing side")
        XCTAssertLessThan(glass.frame.midY, app.frame.height / 4, "not at the top")
    }

    private func narrow(_ app: XCUIApplication, rows prefix: String) {
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
        XCTAssertGreaterThan(rows.count, 1, "one row cannot show that the search narrows")
        app.searchList("Beatriz")
        let other = rows.matching(NSPredicate(format: "NOT label CONTAINS %@", "Beatriz")).firstMatch
        XCTAssertTrue(other.waitToVanish(timeout: 5), "the search left other people in the list")
        XCTAssertTrue(
            rows.matching(NSPredicate(format: "label CONTAINS %@", "Beatriz")).firstMatch.waitToExist(timeout: 5)
        )
    }
}
