//
//  DocumentsAddUITests.swift
//  BelloHubUITests
//

import XCTest

/// D188 H2: Documents' Add sheet in two parts, the File sheet, and a patch test seen later that waits.
final class DocumentsAddUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testAddSheetHasTwoPartsAndAFileIsKept() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiCamera", "scripted"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        let add = app.buttons["clientRecord.documents.add"].firstMatch
        XCTAssertTrue(add.waitToExist(timeout: 15) || app.scrollUntilExists(add))
        app.scrollUntilHittable(add)
        add.tap()
        // On her phone: send a form. Here: signed paper, file, patch test.
        XCTAssertTrue(app.element("clientRecord.documents.add.part.phone").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("clientRecord.documents.add.part.here").exists)
        XCTAssertTrue(app.buttons["clientRecord.documents.sendForm"].exists)
        XCTAssertTrue(app.buttons["clientRecord.documents.addFile"].exists)
        app.tapButton("clientRecord.documents.addFile")

        // The File sheet: the file first, then what it is.
        XCTAssertTrue(app.buttons["clientFile.saveButton"].waitToExist(timeout: 15))
        XCTAssertFalse(app.buttons["clientFile.saveButton"].isEnabled, "a file needs the file")
        let scan = app.buttons["clientFile.scanButton"]
        XCTAssertTrue(scan.waitToExist(timeout: 10))
        scan.tap()
        app.tapButton("clientFile.kind.exam")
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { app.buttons["clientFile.saveButton"].isEnabled })
        app.tapButton("clientFile.saveButton")

        let row = app.element(withPrefix: "clientRecord.documents.file.")
        XCTAssertTrue(row.waitToExist(timeout: 20) || app.scrollUntilExists(row), "the file is not kept")
    }

    @MainActor
    func testAPatchTestSeenLaterWaits() {
        let app = XCUIApplication.launchedOnHealth()
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        app.addDocument("clientRecord.documents.recordPatchTest")
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        app.typeIntoField("Brow tint", identifier: "patch.productField")
        app.dismissKeyboard()
        app.chooseSegment("patch.resultPicker", index: 0) // See later
        XCTAssertTrue(app.element("patch.reminder").waitToExist(timeout: 5), "no reminder line")
        XCTAssertTrue(app.buttons["patch.saveButton"].isEnabled, "See later can be saved")
        app.tapButton("patch.saveButton")

        let row = app.element(withPrefix: "clientRecord.documents.patchTest.")
        XCTAssertTrue(row.waitToExist(timeout: 20))
        XCTAssertTrue(app.staticTexts["Waiting"].exists || row.label.contains("Brow tint"), row.label)
    }
}
