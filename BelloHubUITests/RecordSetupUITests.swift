//
//  RecordSetupUITests.swift
//  BelloHubUITests
//

import XCTest

/// Track B's record setup (W3 B2): one of the app's own things switched off from What to record (D336), her About lines
/// on the new-client form (D336) and Edit what to record on the client record (D337).
@MainActor
final class RecordSetupUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testNotesSwitchOffAndBackFromTheirRow() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiRecordSetup", "full"])
        openWhatToRecord(app)
        XCTAssertTrue(app.element("recordTemplate.tabs").waitToExist(timeout: 10), "no tabs")
        app.chooseSegment("recordTemplate.tabs", index: 1)
        let notes = app.element("recordTemplate.field.notes")
        XCTAssertTrue(app.scrollUntilExists(notes), "no notes row")
        notes.press(forDuration: 1)
        let switchOff = app.buttons["recordTemplate.switchAction.notes"]
        XCTAssertTrue(switchOff.waitToExist(timeout: 5), "no switch in the long press")
        let offLabel = switchOff.label
        switchOff.tap()
        // Now in Off: the same row offers Switch on.
        XCTAssertTrue(app.scrollUntilExists(notes), "notes left What to record")
        notes.press(forDuration: 1)
        let switchOn = app.buttons["recordTemplate.switchAction.notes"]
        XCTAssertTrue(switchOn.waitToExist(timeout: 5), "no switch on the Off row")
        XCTAssertNotEqual(switchOn.label, offLabel, "notes did not switch off")
        switchOn.tap()
    }

    func testTheNewClientFormAsksHerAboutLines() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiRecordSetup", "full"])
        XCTAssertTrue(app.tab(1).waitToExist(timeout: 20))
        app.tab(1).tap()
        app.tapButton("clients.addButton")
        let lines = app.element("newClient.fieldLines")
        XCTAssertTrue(app.scrollUntilExists(lines), "the lines are not on the form")
    }

    func testTheClientRecordOpensWhatToRecord() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRecordSetup", "full"]
        )
        XCTAssertTrue(app.tab(1).waitToExist(timeout: 20))
        app.tab(1).tap()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10))
        row.tap()
        let sections = app.element("clientRecord.sections")
        XCTAssertTrue(app.scrollUntilExists(sections), "no sections")
        app.chooseSegment("clientRecord.sections", index: 2)
        let link = app.buttons["clientRecord.editWhatToRecord"]
        XCTAssertTrue(app.scrollUntilExists(link), "no Edit what to record")
        link.tap()
        XCTAssertTrue(app.element("recordTemplate.tabs").waitToExist(timeout: 10), "What to record did not open")
        app.tapButton("clientRecord.editWhatToRecord.closeButton")
        XCTAssertTrue(link.waitToExist(timeout: 5), "the record is not back")
    }

    // MARK: - Helpers

    private func openWhatToRecord(_ app: XCUIApplication) {
        XCTAssertTrue(app.tab(4).waitToExist(timeout: 20), "no More tab")
        app.tab(4).tap()
        let row = app.buttons["more.recordFieldsRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no What to record row")
        row.tap()
    }
}
