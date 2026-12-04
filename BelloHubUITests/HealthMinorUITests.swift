//
//  HealthMinorUITests.swift
//  BelloHubUITests
//

import XCTest

/// A visit for someone under 18 (D17): the guardian's consent is noted as a consent record of the guardian kind, on
/// the record's Documents, not as a health form. No guardian text and no signature (D55, D60). A health form filled in
/// for a minor says so on its answer page in one line, whose action opens the consent sheet on the guardian kind
/// (D173). Part of the Full plan only; the logic is covered by unit tests.
@MainActor
final class HealthMinorUITests: XCTestCase {
    /// `HealthFormUITestSeeding.minorFormID`.
    private static let minorFormID = "C0FFEE00-0000-4000-8000-00000000B002"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheGuardianConsentIsAConsentOnDocuments() {
        let app = XCUIApplication.launchedOnHealth()
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))

        app.addDocument("clientRecord.documents.addConsent")
        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15))
        app.chooseConsentKind("Guardian consent")
        app.tapButton("consent.saveButton")

        let consent = app.button(withPrefix: "clientRecord.documents.consent.")
        XCTAssertTrue(consent.waitToExist(timeout: 20))
        XCTAssertTrue(consent.label.contains("Guardian consent"), consent.label)
        XCTAssertFalse(app.element(withPrefix: "clientRecord.documents.form.").exists, "a consent is not a health form")
        XCTAssertFalse(app.element("health.guardianName").exists, "no guardian name is stored (D55)")
    }

    /// D173: one line says the form is for someone under 18, and its action opens the guardian's consent.
    func testTheMinorLineOpensTheGuardianConsent() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiHealthForms"])
        let row = app.buttons["clientRecord.documents.form.\(Self.minorFormID)"]
        XCTAssertTrue(row.waitToExist(timeout: 20) || app.scrollUntilExists(row), "no minor health form on Documents")
        app.scrollUntilHittable(row)
        row.tap()

        let line = app.element("healthAnswer.minor")
        XCTAssertTrue(line.waitToExist(timeout: 15), "no minor line on the answer page")
        XCTAssertTrue(line.label.contains("under 18"), line.label)
        XCTAssertTrue(app.element("healthAnswer.minorName").exists, "the young person's name is not with the answers")
        app.tapButton("healthAnswer.minor.recordConsent")

        XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15), "the consent sheet did not open")
        let kind = app.buttons["consent.kindPicker"]
        XCTAssertTrue(
            "\(kind.label) \(kind.value as? String ?? "")".contains("Guardian consent"),
            "the sheet is not on the guardian kind: \(app.saveScreenshot(named: "guardian-kind"))"
        )
    }
}
