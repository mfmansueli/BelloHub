//
//  ConfirmationAnchorUITests.swift
//  BelloHubUITests
//

import XCTest

/// Every question opens next to what asked (owner, 2026-11-28): on iOS 26 a confirmation dialog is a popover, and on
/// Account "Sign out of Bello Hub?" pointed at the middle of the screen, near Details, far from the Sign out row.
/// One case per kind of anchor (`anchoredConfirmation`): an in-screen row (Sign out), an in-screen destructive row
/// (a client's Delete data), a toolbar button (Language and region's Cancel) and a list row a swipe asked about
/// (`anchor: .row`, Services). Dark, with a screenshot of each (`assertAnchored`). Delete account asks nothing in a
/// popover: it opens its own sheet, whose last step is the confirmation.
@MainActor
final class ConfirmationAnchorUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSignOutAsksFromTheSignOutRow() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDark"])
        openAccount(app)
        let signOut = app.buttons["account.signOutButton"]
        XCTAssertTrue(app.scrollUntilExists(signOut), "no Sign out")
        app.bringIntoView(signOut)
        signOut.tap()
        XCTAssertTrue(app.buttons["account.signOutConfirmButton"].firstMatch.waitToExist(timeout: 5), "no question")
        assertAnchored(app, to: signOut, named: "anchor-signOut")
        app.cancelDeletion(confirm: "account.signOutConfirmButton")
        XCTAssertTrue(signOut.exists, "Cancel left Account")
    }

    func testDeletingAClientsDataAsksFromItsRow() {
        // The Home seed has clients; the plain onboarded seed has none.
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiDark"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.openSettingsRow("more.privacyRow")
        let perClient = app.buttons["privacy.perClientRow"]
        XCTAssertTrue(perClient.waitToExist(timeout: 5), "no per-client row")
        app.bringIntoView(perClient)
        perClient.tap()
        let client = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "clientPicker.client."))
            .firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 5), "no client to choose")
        client.tap()
        let deleteData = app.buttons["clientEdit.deleteDataRow"]
        XCTAssertTrue(app.scrollUntilExists(deleteData), "no Delete data")
        app.bringIntoView(deleteData)
        deleteData.tap()
        XCTAssertTrue(app.buttons["clientEdit.deleteDataConfirmButton"].firstMatch.waitToExist(timeout: 5))
        assertAnchored(app, to: deleteData, named: "anchor-deleteData")
        app.cancelDeletion(confirm: "clientEdit.deleteDataConfirmButton")
    }

    func testDiscardingLanguageAndRegionAsksFromCancel() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDark"])
        openAccount(app)
        app.tapButton("account.languageRegionRow")
        XCTAssertTrue(app.buttons["languageRegion.regionRow"].waitToExist(timeout: 5)
            || app.element("languageRegion.regionRow").waitToExist(timeout: 2), "no Language and region")
        app.choose("languageRegion.region.DE", from: "languageRegion.regionRow")
        let cancel = app.buttons["languageRegion.cancelButton"]
        XCTAssertTrue(cancel.waitToExist(timeout: 5), "no Cancel after a change")
        // The popover takes the toolbar button's place, so its frame is read before the tap.
        waitUntilStill(cancel)
        let cancelFrame = cancel.frame
        cancel.tap()
        XCTAssertTrue(app.buttons["languageRegion.discardButton"].firstMatch.waitToExist(timeout: 5), "no question")
        assertAnchored(app, to: cancel, seenAt: cancelFrame, named: "anchor-discard")
    }

    func testDeletingAServiceBySwipeAsksFromItsRow() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDark"])
        app.openBusinessScreen(row: "more.servicesRow")
        let row = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(row.waitToExist(timeout: 5), "no Glow Facial")
        row.swipeLeft()
        let delete = app.button(withPrefix: "services.deleteAction.")
        XCTAssertTrue(delete.waitToExist(timeout: 5), "no Delete on the swipe")
        delete.tap()
        XCTAssertTrue(app.buttons["services.deleteConfirmButton"].firstMatch.waitToExist(timeout: 5), "no question")
        assertAnchored(app, to: row, named: "anchor-serviceSwipe")
        app.cancelDeletion(confirm: "services.deleteConfirmButton")
        XCTAssertTrue(row.waitToExist(timeout: 3), "Cancel took the service off the list")
    }

    // MARK: - Helpers

    private func openAccount(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "no Home")
        app.tab(4).tap()
        app.tapButton("more.accountRow")
        XCTAssertTrue(app.textFields["account.nameField"].waitToExist(timeout: 5), "no Account")
    }
}
