//
//  ServicesDeleteToastUITests.swift
//  BelloHubUITests
//

import XCTest

/// Toasts on Services (docs/plans/toasts.md S58, S59): the form closes and the list says "Service saved"; a swiped
/// service she confirmed deleting leaves the list and the toast says it is gone, with no Undo (she confirmed).
@MainActor
final class ServicesDeleteToastUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSavingAndDeletingAServiceSaySo() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiToastHold"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5))

        // Saved: the sheet closes and the toast lands on the list.
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Brow Lamination", intoField: "serviceEditor.nameField")
        app.tapButton("serviceEditor.saveButton")
        let done = app.staticTexts["toast.message.done"]
        XCTAssertTrue(done.waitToExist(timeout: 5), "Service saved")
        XCTAssertFalse(app.buttons["toast.action"].exists, "a save has nothing to undo")
        done.tap()
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Brow Lamination").waitToExist(timeout: 5))

        // Deleted after her yes: the row goes and the toast says so, with no button.
        glow.swipeLeft()
        let delete = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "services.deleteAction."))
            .firstMatch
        XCTAssertTrue(delete.waitToExist(timeout: 5))
        delete.tap()
        app.tapButton("services.deleteConfirmButton")
        XCTAssertTrue(app.staticTexts["toast.message.done"].waitToExist(timeout: 5), "Service deleted")
        XCTAssertFalse(app.buttons["toast.action"].exists, "a confirmed delete has no Undo")
        XCTAssertFalse(glow.exists)
    }
}
