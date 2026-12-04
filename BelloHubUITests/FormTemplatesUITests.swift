//
//  FormTemplatesUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client forms settings (screen 6.14): switch a health question on, choose how often to ask again and save.
/// No consent texts live here (D55). More, which pushes this screen, belongs to another stage, so the test opens it
/// directly (`-uiRoute formTemplates`).
@MainActor
final class FormTemplatesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChangeTheQuestionsAndHowOftenToAskAgain() {
        let app = XCUIApplication.launchedOnFormTemplates()

        let save = app.buttons["formTemplates.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 20))
        XCTAssertFalse(save.isEnabled, "nothing has changed yet")
        XCTAssertTrue(app.element("formTemplates.version").label.contains("1"))

        // An esthetician's form starts with her default questions; sun exposure starts off.
        let sun = app.switches["formTemplates.question.sunExposure"]
        XCTAssertTrue(sun.waitToExist(timeout: 15))
        XCTAssertEqual(sun.value as? String, "0")
        app.flipSwitch("formTemplates.question.sunExposure")
        XCTAssertEqual(sun.value as? String, "1")
        // How often is a native menu on one row (PICK-1, D108): choosing 6 months shows it as the row's value.
        let sixMonths = app.buttons.matching(NSPredicate(
            format: "identifier == 'formTemplates.monthsMenu' AND label CONTAINS '6 months'"
        )).firstMatch
        app.chooseMenuItem(
            "formTemplates.months.6", englishLabel: "6 months", from: "formTemplates.monthsMenu", opens: sixMonths
        )
        XCTAssertTrue(save.isEnabled)
        save.tap()

        // Saved: the questions changed, so this is the next version.
        let version = app.element("formTemplates.version")
        XCTAssertTrue(version.waitToExist(timeout: 15))
        XCTAssertTrue(version.label.contains("2"), version.label)
        XCTAssertFalse(save.isEnabled)

        // No consent text is offered anywhere on the screen (D55).
        let consentRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'formTemplates.consent.'"))
        XCTAssertEqual(consentRows.count, 0)
    }
}
