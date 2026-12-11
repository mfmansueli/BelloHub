//
//  HealthUITests.swift
//  BelloHubUITests
//

import XCTest

/// The papers of one client on her record's Documents (D60, D173: the "Health and consents" folder is gone): her own
/// health form, signed with the client in person, is kept as a record (a label, signed or not, the date; the app asks
/// no health question), a consent is noted the same way (D55), the record reopens for editing and can be marked not
/// signed, and a patch test is recorded. The test opens the seeded client's Documents directly (`-uiRoute health`).
@MainActor
final class HealthUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testKeepAHealthFormAndRecordAPatchTest() {
        let app = XCUIApplication.launchedOnHealth()

        // Nothing kept yet, and no questionnaire to fill in the app (D60).
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        XCTAssertFalse(app.buttons["health.fillButton"].exists, "the app asks no health question (D60)")
        XCTAssertFalse(app.element(withPrefix: "healthAnswer.answer.").exists)
        app.addDocument("clientRecord.documents.addConsent")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        app.chooseConsentKind("Health form")

        // The record sheet is on the health-form kind, signed today.
        assertKind(app, is: "Health form")
        XCTAssertEqual(app.switches["consent.signedToggle"].value as? String, "1", "starts signed")
        app.typeIntoField("Anamnesis, paper form", identifier: "consent.labelField")
        app.dismissKeyboard()
        app.tapButton("consent.saveButton")

        // The paper is kept, and the review counts from it.
        let form = app.button(withPrefix: "clientRecord.documents.consent.")
        XCTAssertTrue(form.waitToExist(timeout: 20))
        XCTAssertTrue(form.label.contains("Anamnesis, paper form"), form.label)
        XCTAssertTrue(form.label.contains("Signed"), form.label)
        // The review line is gone (decision 3, D304): an answered health form's row carries its review month.

        // A patch test is kept too.
        app.addDocument("clientRecord.documents.recordPatchTest")
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        XCTAssertFalse(app.buttons["patch.saveButton"].isEnabled, "a patch test needs a product")
        app.typeIntoField("Calming serum", identifier: "patch.productField")
        app.typeIntoField("Inner arm", identifier: "patch.areaField")
        app.dismissKeyboard()
        app.chooseSegment("patch.hoursPicker", index: 1) // 48 h
        // A new test starts on "See later" with its reminder time (D265), never on a result she did not pick (CLI-05).
        XCTAssertTrue(app.element("patch.reminder").exists, "no reminder time on See later")
        XCTAssertTrue(app.buttons["patch.saveButton"].isEnabled, "See later saves once the product is there")
        // The result is the shared segmented choice (SEG-1): "See later" first (D188), so option 2 is "Mild reaction".
        app.chooseSegment("patch.resultPicker", index: 2)
        XCTAssertTrue(app.buttons["patch.saveButton"].isEnabled)
        app.tapButton("patch.saveButton")

        let patch = app.element(withPrefix: "clientRecord.documents.patchTest.")
        XCTAssertTrue(patch.waitToExist(timeout: 20))
        XCTAssertTrue(patch.label.contains("Calming serum"), patch.label)
        XCTAssertTrue(patch.label.contains("Inner arm"), patch.label)
        XCTAssertTrue(patch.label.contains("Mild reaction"), patch.label)

        // The saved test opens again (CLI-05): she changes the result she read later, and the same row says so.
        app.scrollUntilHittable(patch)
        patch.tap()
        app.tapButton("documentDetail.edit") // read-only first (D305)
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        assertResult(app, is: "Mild reaction") // it opens with what she saved
        XCTAssertFalse(app.buttons["patch.saveButton"].isEnabled, "nothing changed yet")
        app.chooseSegment("patch.resultPicker", index: 1) // no reaction
        app.tapButton("patch.saveButton")
        // The row was already there with the old result: wait for its label, not for the row (QA-04a: the label was
        // read a moment before it changed).
        let edited = app.element(withPrefix: "clientRecord.documents.patchTest.")
        XCTAssertTrue(XCUIElement.poll(timeout: 20) { edited.exists && edited.label.contains("No reaction") },
                      edited.label)
        XCTAssertEqual(app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH 'clientRecord.documents.patchTest.'")
        ).count, 1, "the same test, not a second one")
    }

    /// CLI-15: the paper is scanned (the scripted document camera: two pages, kept as one PDF), and Close asks before
    /// throwing the filled sheet away.
    func testScanThePaperAndCloseAsksFirst() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiCamera", "scripted"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        app.addDocument("clientRecord.documents.addConsent")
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
        XCTAssertFalse(app.element(withPrefix: "clientRecord.documents.consent.").exists, "nothing was saved")
    }

    func testNoteAConsentThenEditItToNotSigned() {
        let app = XCUIApplication.launchedOnHealth()
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        XCTAssertFalse(app.element(withPrefix: "clientRecord.documents.consent.").exists, "no consent recorded yet")

        // A consent is noted: a label of her own, signed, dated today.
        app.addDocument("clientRecord.documents.addConsent")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        XCTAssertTrue(app.buttons["consent.saveButton"].isEnabled, "the kind alone names a record")
        XCTAssertEqual(app.textViews.matching(identifier: "consent.text").count, 0, "no consent text (D55)")
        app.chooseConsentKind("Photo consent")
        app.typeIntoField("Photos, paper form", identifier: "consent.labelField")
        app.dismissKeyboard()
        XCTAssertEqual(app.switches["consent.signedToggle"].value as? String, "1", "starts signed")
        XCTAssertTrue(app.element("consent.datePicker").exists)
        app.tapButton("consent.saveButton")

        let row = app.button(withPrefix: "clientRecord.documents.consent.")
        XCTAssertTrue(row.waitToExist(timeout: 20))
        XCTAssertTrue(row.label.contains("Photos, paper form"), row.label)
        XCTAssertTrue(row.label.contains("Signed"), row.label)

        // The record opens read-only (D305); Edit in its corner reopens it, and it can be marked not signed; the date
        // goes away with it.
        row.tap()
        app.tapButton("documentDetail.edit")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        // Delete sits under "More" (D130, F4), so the sheet opens on what she edits.
        XCTAssertTrue(app.openConsentMore(), "an existing record can be deleted")
        app.setSwitch("consent.signedToggle", on: false)
        XCTAssertFalse(app.element("consent.datePicker").exists)
        app.tapButton("consent.saveButton")
        // The row stays while it changes: wait for its label, not for the row (QA-04a).
        let edited = app.button(withPrefix: "clientRecord.documents.consent.")
        XCTAssertTrue(XCUIElement.poll(timeout: 20) { edited.exists && edited.label.contains("Not signed") },
                      edited.label)
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'clientRecord.documents.consent.'"))
        XCTAssertEqual(rows.count, 1, "editing updates the same record")
    }

    // MARK: - Helpers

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

    /// The result that is on: the grid says it in its value (D187).
    private func assertResult(
        _ app: XCUIApplication, is title: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertEqual(app.element("patch.resultPicker").value as? String, title, file: file, line: line)
    }
}
