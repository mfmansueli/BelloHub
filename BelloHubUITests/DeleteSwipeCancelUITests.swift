//
//  DeleteSwipeCancelUITests.swift
//  BelloHubUITests
//

import XCTest

/// A Delete swipe that asks first leaves the row on its list when she answers Cancel, and the app keeps running; Delete
/// then confirm takes the row out (owner, 2026-11-28). A destructive role on such a swipe let the system list drop the
/// row before her answer, and the next update of the list stopped the app (the visit form's products, 0ca7f207). One
/// case per list that asks: Services, Tags, her own record fields. A client's preferences ask nothing: Remove takes
/// the entry out at once, so the list and its data never disagree.
@MainActor
final class DeleteSwipeCancelUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testServicesCancelKeepsTheRowAndDeleteRemovesIt() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        cancelThenDelete(
            app.button(prefix: "services.row.", containing: "Glow Facial"),
            action: "services.deleteAction.", confirm: "services.deleteConfirmButton", in: app
        )
    }

    func testTagsCancelKeepsTheRowAndDeleteRemovesIt() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app, row: "more.tagsRow")
        cancelThenDelete(
            app.button(prefix: "tags.row.", containing: "Sensitive Skin"),
            action: "tags.deleteAction.", confirm: "tags.deleteConfirmButton", in: app
        )
    }

    func testRecordFieldCancelKeepsTheRowAndDeleteRemovesIt() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app, row: "more.recordFieldsRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.addFieldButton"]))
        app.tapButton("recordTemplate.addFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.saveButton")
        cancelThenDelete(
            app.button(prefix: "recordTemplate.custom.edit.", containing: "Mood"),
            action: "recordTemplate.deleteAction.", confirm: "recordTemplate.deleteConfirmButton", in: app
        )
    }

    /// The knowledge lists are held in edit mode, so the swipe may not open: the row's minus shows the same Remove.
    func testClientPreferenceRemoveTakesItOutAtOnce() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clientWithHealth"])
        app.openClientsTab()
        let client = app.clientRows.firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 15), "no client")
        client.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no client record")
        app.showRecordSection(2)
        app.tapRow("clientProfile.knowledgeEditButton", expecting: "clientKnowledge.lists")
        let add = app.textFields["clientKnowledge.addField.preferences"]
        XCTAssertTrue(app.scrollUntilExists(add), "no preferences list")
        app.bringIntoView(add)
        app.type("Quiet room", intoField: "clientKnowledge.addField.preferences")
        app.tapButton("clientKnowledge.addButton.preferences")
        let entry = app.textFields["clientKnowledge.entry.preferences.0"]
        XCTAssertTrue(entry.waitToExist(timeout: 5), "the preference was not added")
        app.dismissKeyboard()
        app.bringIntoView(entry)
        entry.swipeLeft()
        let remove = app.buttons.matching(NSPredicate(format: "label == 'Remove' OR label == 'Delete'")).firstMatch
        if !remove.waitToExist(timeout: 3) {
            entry.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).withOffset(CGVector(dx: -28, dy: 0)).tap()
        }
        XCTAssertTrue(remove.waitToExist(timeout: 3), "no Remove")
        remove.tap()
        XCTAssertTrue(entry.waitToVanish(timeout: 5), "the preference stayed")
        XCTAssertEqual(app.state, .runningForeground, "the app stopped after Remove")
        XCTAssertTrue(add.exists, "the list is gone")
    }

    // MARK: - Helpers

    /// Delete, Cancel: the row is still there and the app runs. Delete, confirm: the row is gone and the app runs (with
    /// the old swipe this second delete is the list update that stopped the app).
    private func cancelThenDelete(
        _ row: XCUIElement, action prefix: String, confirm: String, in app: XCUIApplication,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertTrue(row.waitToExist(timeout: 5), "no row", file: file, line: line)
        app.bringIntoView(row)
        let name = row.label
        openDelete(row, action: prefix, confirm: confirm, in: app, file: file, line: line)
        app.cancelDeletion(confirm: confirm, file: file, line: line)
        XCTAssertEqual(app.state, .runningForeground, "the app stopped after Cancel", file: file, line: line)
        XCTAssertTrue(row.waitToExist(timeout: 3), "Cancel took \(name) off the list", file: file, line: line)

        openDelete(row, action: prefix, confirm: confirm, in: app, file: file, line: line)
        app.tapButton(confirm, file: file, line: line)
        XCTAssertTrue(row.waitToVanish(timeout: 5), "\(name) stayed after Delete", file: file, line: line)
        XCTAssertEqual(app.state, .runningForeground, "the app stopped after Delete", file: file, line: line)
    }

    private func openDelete(
        _ row: XCUIElement, action prefix: String, confirm: String, in app: XCUIApplication,
        file: StaticString, line: UInt
    ) {
        row.swipeLeft()
        let delete = app.button(withPrefix: prefix)
        XCTAssertTrue(delete.waitToExist(timeout: 5), "no Delete on the swipe", file: file, line: line)
        delete.tap()
        XCTAssertTrue(
            app.buttons[confirm].waitToExist(timeout: 5), "no question before deleting", file: file, line: line
        )
    }

    private func openMore(_ app: XCUIApplication, row identifier: String) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        let row = app.buttons[identifier]
        XCTAssertTrue(app.scrollUntilExists(row), "no row \(identifier)")
        app.bringIntoView(row)
        app.tapButton(identifier)
    }
}
