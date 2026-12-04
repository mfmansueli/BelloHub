//
//  HealthUITests.swift
//  BelloHubUITests
//

import XCTest

/// The health folder of one client (screen 4.5, D60): her own health form, signed with the client in person, is kept
/// as a record (a label, signed or not, the date; the app asks no health question), a consent is noted the same way
/// (D55), the record reopens for editing and can be marked not signed, and a patch test is recorded. The Clients tab
/// that pushes this screen belongs to another stage, so the test opens it directly (`-uiRoute health`) for the seeded
/// client.
@MainActor
final class HealthUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testKeepAHealthFormAndRecordAPatchTest() {
        let app = XCUIApplication.launchedOnHealth()

        // An empty folder, and no questionnaire to fill in the app (D60).
        XCTAssertTrue(app.buttons["health.addFormButton"].waitToExist(timeout: 20))
        assertEmptyFolderWithAddInItsTitle(app)
        XCTAssertFalse(app.buttons["health.fillButton"].exists, "the app asks no health question (D60)")
        XCTAssertFalse(app.element(withPrefix: "health.answer.").exists)
        app.tapButton("health.addFormButton")

        // The record sheet opens on the health-form kind, signed today.
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        assertKind(app, is: "Health form")
        XCTAssertEqual(app.switches["consent.signedToggle"].value as? String, "1", "starts signed")
        app.typeIntoField("Anamnesis, paper form", identifier: "consent.labelField")
        app.dismissKeyboard()
        app.tapButton("consent.saveButton")

        // The paper is in the folder, the review counts from it, and no consent was made.
        let form = app.button(withPrefix: "health.forms.")
        XCTAssertTrue(form.waitToExist(timeout: 20))
        XCTAssertTrue(form.label.contains("Anamnesis, paper form"), form.label)
        XCTAssertTrue(form.label.contains("Signed"), form.label)
        XCTAssertTrue(app.element("health.review").label.contains("12"), "the default review period is 12 months")
        XCTAssertTrue(app.staticTexts["health.consent.empty"].exists, "a health form is not a consent")

        // A patch test goes into the log.
        app.scrollUntilHittable(app.buttons["health.recordPatchTestButton"])
        app.tapButton("health.recordPatchTestButton")
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        XCTAssertFalse(app.buttons["patch.saveButton"].isEnabled, "a patch test needs a product")
        app.typeIntoField("Calming serum", identifier: "patch.productField")
        app.typeIntoField("Inner arm", identifier: "patch.areaField")
        app.dismissKeyboard()
        app.chooseSegment("patch.hoursPicker", index: 1) // 48 h
        // No result is chosen for her (CLI-05): the sheet waits for the one she saw.
        XCTAssertTrue(app.element("patch.result.choose").exists)
        XCTAssertFalse(app.buttons["patch.saveButton"].isEnabled, "a patch test needs the result she saw")
        // The result is the shared segmented choice (SEG-1): option 1 is "Mild reaction" in every language.
        app.chooseSegment("patch.resultPicker", index: 1)
        XCTAssertTrue(app.buttons["patch.saveButton"].isEnabled)
        app.tapButton("patch.saveButton")

        let patch = app.element(withPrefix: "health.patchTest.")
        XCTAssertTrue(patch.waitToExist(timeout: 20))
        XCTAssertTrue(patch.label.contains("Calming serum"), patch.label)
        XCTAssertTrue(patch.label.contains("Inner arm"), patch.label)
        XCTAssertTrue(patch.label.contains("Mild reaction"), patch.label)
        XCTAssertFalse(app.staticTexts["health.patch.empty"].exists)

        // The saved test opens again (CLI-05): she changes the result she read later, and the same row says so.
        app.scrollUntilHittable(patch)
        patch.tap()
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        assertResultSegment(app, is: 1) // it opens with what she saved: mild reaction
        XCTAssertFalse(app.buttons["patch.saveButton"].isEnabled, "nothing changed yet")
        app.chooseSegment("patch.resultPicker", index: 0) // no reaction
        app.tapButton("patch.saveButton")
        // The row was already there with the old result: wait for its label, not for the row (QA-04a: the label was
        // read a moment before it changed).
        let edited = app.element(withPrefix: "health.patchTest.")
        XCTAssertTrue(XCUIElement.poll(timeout: 20) { edited.exists && edited.label.contains("No reaction") },
                      edited.label)
        XCTAssertEqual(app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH 'health.patchTest.'")
        ).count, 1, "the same test, not a second one")
    }

    /// CLI-15: the paper is scanned (the scripted document camera: two pages, kept as one PDF), and Close asks before
    /// throwing the filled sheet away.
    func testScanThePaperAndCloseAsksFirst() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiCamera", "scripted"])
        XCTAssertTrue(app.buttons["health.addConsentButton"].waitToExist(timeout: 20))
        app.tapButton("health.addConsentButton")
        let scan = app.buttons["consent.scanButton"]
        XCTAssertTrue(scan.waitToExist(timeout: 15))
        // The paper's buttons sit at the bottom of the sheet, below the fold.
        app.bringIntoView(scan, clearOf: app.buttons["consent.saveButton"])
        scan.tap()
        XCTAssertTrue(app.element("consent.documentPreview").waitToExist(timeout: 20), "the scan is not attached")

        app.tapButton("consent.closeButton")
        XCTAssertTrue(app.buttons["consent.discardConfirmButton"].waitToExist(timeout: 5), "Close did not ask")
        app.tapButton("consent.discardConfirmButton")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToVanish(timeout: 5))
        XCTAssertTrue(app.staticTexts["health.consent.empty"].exists, "nothing was saved")
    }

    func testNoteAConsentThenEditItToNotSigned() {
        let app = XCUIApplication.launchedOnHealth()
        XCTAssertTrue(app.buttons["health.addConsentButton"].waitToExist(timeout: 20))
        XCTAssertTrue(app.staticTexts["health.consent.empty"].exists, "no consent recorded yet")

        // A consent is noted: a label of her own, signed, dated today.
        app.tapButton("health.addConsentButton")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        XCTAssertTrue(app.buttons["consent.saveButton"].isEnabled, "the kind alone names a record")
        XCTAssertEqual(app.textViews.matching(identifier: "consent.text").count, 0, "no consent text (D55)")
        app.chooseConsentKind("Photo consent")
        app.typeIntoField("Photos, paper form", identifier: "consent.labelField")
        app.dismissKeyboard()
        XCTAssertEqual(app.switches["consent.signedToggle"].value as? String, "1", "starts signed")
        XCTAssertTrue(app.element("consent.datePicker").exists)
        app.tapButton("consent.saveButton")

        let row = app.button(withPrefix: "health.consent.")
        XCTAssertTrue(row.waitToExist(timeout: 20))
        XCTAssertTrue(row.label.contains("Photos, paper form"), row.label)
        XCTAssertTrue(row.label.contains("Signed"), row.label)
        XCTAssertFalse(app.staticTexts["health.consent.empty"].exists)

        // The record reopens for editing and can be marked not signed; the date goes away with it.
        row.tap()
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        XCTAssertTrue(app.buttons["consent.deleteButton"].exists, "an existing record can be deleted")
        app.setSwitch("consent.signedToggle", on: false)
        XCTAssertFalse(app.element("consent.datePicker").exists)
        app.tapButton("consent.saveButton")
        // The row stays while it changes: wait for its label, not for the row (QA-04a).
        let edited = app.button(withPrefix: "health.consent.")
        XCTAssertTrue(XCUIElement.poll(timeout: 20) { edited.exists && edited.label.contains("Not signed") },
                      edited.label)
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'health.consent.'"))
        XCTAssertEqual(rows.count, 1, "editing updates the same record")
    }

    // MARK: - Helpers

    /// D170: Add is in the title of the folder, above its words, as in every list.
    private func assertEmptyFolderWithAddInItsTitle(
        _ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line
    ) {
        let empty = app.staticTexts["health.forms.empty"]
        XCTAssertTrue(empty.exists, file: file, line: line)
        XCTAssertLessThan(
            app.buttons["health.addFormButton"].frame.minY, empty.frame.minY, "Add is not in the title",
            file: file, line: line
        )
    }

    /// The kind row (a native menu, D108) names the chosen kind in its label or value.
    private func assertKind(
        _ app: XCUIApplication, is englishTitle: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let kind = app.buttons["consent.kindPicker"]
        XCTAssertTrue(
            "\(kind.label) \(kind.value as? String ?? "")".contains(englishTitle),
            app.saveScreenshot(named: "consent-kind"), file: file, line: line
        )
    }

    /// The result segment that is on, when the choice shows as segments (the grid and the menu forms say it in their
    /// value, which the saved row's label checks instead).
    private func assertResultSegment(
        _ app: XCUIApplication, is index: Int, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard app.segmentedChoiceForm("patch.resultPicker") == .segments else { return }
        XCTAssertTrue(
            app.segmentedControls["patch.resultPicker"].buttons.element(boundBy: index).isSelected,
            "result \(index) is not on", file: file, line: line
        )
    }
}
