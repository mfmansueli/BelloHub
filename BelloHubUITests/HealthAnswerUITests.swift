//
//  HealthAnswerUITests.swift
//  BelloHubUITests
//

import XCTest

/// D173: a health form on the client's Documents opens its own answer page (who answered, when, and the answers), with
/// none of the old "Health and consents" folder around it, and back returns to Documents. The seeded client's two
/// health forms come from `-uiHealthForms`.
@MainActor
final class HealthAnswerUITests: XCTestCase {
    /// `HealthFormUITestSeeding.adultFormID`.
    private static let adultFormID = "C0FFEE00-0000-4000-8000-00000000B001"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAHealthFormOpensOnlyItsAnswersAndBackReturnsToDocuments() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiHealthForms"])
        app.showRecordSection(3)
        let row = app.buttons["clientRecord.documents.form.\(Self.adultFormID)"]
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "no health form on Documents")
        app.scrollUntilHittable(row)
        row.tap()

        // Who answered and when, then the answers.
        let header = app.element("healthAnswer.header")
        XCTAssertTrue(header.waitToExist(timeout: 15), "the answer page did not open")
        XCTAssertTrue(header.label.contains("Ana Costa"), header.label)
        XCTAssertTrue(header.label.contains("Health form"), header.label)
        let allergies = app.element("healthAnswer.answer.allergies")
        XCTAssertTrue(allergies.exists, "no answers")
        XCTAssertTrue(allergies.label.contains("Fragrance"), allergies.label)
        XCTAssertTrue(app.element("healthAnswer.answer.medication").exists)
        // An adult's form: no minor line; and nothing of the old folder.
        XCTAssertFalse(app.element("healthAnswer.minor").exists, "a minor line on an adult's form")
        for folderPart in [
            "health.addFormButton", "health.addConsentButton", "health.recordPatchTestButton", "health.review",
            "health.answers.picker", "health.minorNotice", "clientRecord.documents.add"
        ] {
            XCTAssertFalse(app.element(folderPart).exists, "\(folderPart) is on the answer page")
        }
        XCTAssertTrue(app.tab(1).exists, "the tab bar is gone")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(header.waitToVanish(timeout: 10), "back did not leave the answer page")
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 10), "not back on Documents")
    }
}
