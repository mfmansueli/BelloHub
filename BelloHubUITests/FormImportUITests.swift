//
//  FormImportUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her own form, imported (plan section F): the paper is read (a scripted reader, `-uiFormImport`, because a UI test
/// can drive neither the document camera nor the file importer), then turned into her health form without Apple
/// Intelligence (`-uiNoAI`), or into a form of her questions with the scripted model (`-uiFormModel scripted`).
final class FormImportUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testPaperHealthFormSwitchesQuestionsOnWithoutAI() {
        let app = launch(fixture: "health", extra: ["-uiNoAI"])
        app.tapButton("formImport.source.file")
        XCTAssertTrue(app.buttons["formImport.kind.health"].waitToExist(timeout: 10), "What is it? did not open")
        XCTAssertFalse(app.buttons["formImport.kind.consent"].exists, "the consent waits for its own package")
        app.tapButton("formImport.kind.health")
        app.tapButton("formImport.continueButton")

        XCTAssertTrue(element(app, "formImport.health.match.allergies").waitToExist(timeout: 10))
        XCTAssertTrue(element(app, "formImport.health.match.medication").exists)
        XCTAssertTrue(element(app, "formImport.health.match.pregnancy").exists)
        XCTAssertTrue(app.buttons["formImport.health.own.1"].exists, "her own questions are listed")
        XCTAssertFalse(element(app, "formImport.review.intelligence").exists, "no AI line without AI")

        app.tapButton("formImport.health.saveButton")
        let saved = app.staticTexts["formImportRoute.saved"]
        XCTAssertTrue(saved.waitToExist(timeout: 10), "the sheet did not close after saving")
        XCTAssertEqual(saved.label, "health v2")
    }

    /// Through the Forms screen's own door, so the hook F2 left is proven too.
    @MainActor
    func testFormOfQuestionsWithAppleIntelligence() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active",
            "-uiFormModel", "scripted", "-uiFormImport", "sample"
        ])
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        app.tapButton("forms.new.ownForm")
        app.tapButton("formImport.source.scan")
        app.tapButton("formImport.kind.questions")
        app.tapButton("formImport.continueButton")

        XCTAssertTrue(element(app, "formImport.review.intelligence").waitToExist(timeout: 10),
                      "the review does not say Apple Intelligence arranged it")
        XCTAssertTrue(app.buttons["formImport.review.question.1"].exists)
        XCTAssertTrue(app.buttons["formImport.review.question.2"].exists)

        app.buttons["formImport.review.question.1"].tap()
        XCTAssertTrue(app.textFields["formImport.question.text"].waitToExist(timeout: 5)
                      || app.textViews["formImport.question.text"].exists, "the question did not open")
        app.tapButton("formImport.question.save")

        app.tapButton("formImport.review.saveButton")
        XCTAssertTrue(app.element("formPage.scroll").waitToExist(timeout: 10), "the new form's page did not open")
    }

    /// Form import fidelity (C10, D212): a long document shows which page and how far right above the orange button,
    /// which reads Stop, and Stop ends it quietly on the first screen.
    @MainActor
    func testLongReadShowsItsProgressAndStops() {
        let app = launch(fixture: "slow", extra: ["-uiNoAI"])
        app.tapButton("formImport.source.file")
        let bar = element(app, "formImport.reading")
        XCTAssertTrue(bar.waitToExist(timeout: 5), "no progress bar while reading")
        let stop = app.buttons["formImport.reading.stop"]
        XCTAssertTrue(stop.waitToExist(timeout: 5), "no Stop")
        XCTAssertLessThanOrEqual(bar.frame.maxY, stop.frame.minY, "the bar is not above the button")
        XCTAssertLessThan(stop.frame.minY - bar.frame.maxY, 40, "the bar is not right above the button")
        shot("import-reading")
        app.tapButton("formImport.reading.stop")
        XCTAssertTrue(bar.waitToVanish(timeout: 5), "the bar stays after Stop")
        XCTAssertFalse(element(app, "formImport.error").exists, "Stop is not an error")
        XCTAssertFalse(app.buttons["formImport.kind.questions"].exists, "a stopped read goes nowhere")
    }

    /// Form import fidelity (C7): the review counts what the paper asks and marks what to check, keeping it.
    @MainActor
    func testReviewSaysWhatToCheck() {
        let app = launch(fixture: "sample", extra: ["-uiNoAI", "-uiPlan", "active"])
        app.tapButton("formImport.source.file")
        app.tapButton("formImport.kind.questions")
        app.tapButton("formImport.continueButton")
        XCTAssertTrue(element(app, "formImport.review.summary").waitToExist(timeout: 10), "no summary")
        XCTAssertTrue(app.buttons["formImport.review.question.1"].exists)
        shot("import-review")
    }

    @MainActor
    func testUnreadablePaperSaysWhy() {
        let app = launch(fixture: "empty", extra: ["-uiNoAI"])
        app.tapButton("formImport.source.file")
        XCTAssertTrue(element(app, "formImport.error").waitToExist(timeout: 10), "no reason shown")
        XCTAssertFalse(app.buttons["formImport.kind.health"].exists)
    }

    // MARK: - Helpers

    @MainActor
    private func launch(fixture: String, extra: [String]) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiRoute", "formImport", "-uiFormImport", fixture] + extra
        )
        XCTAssertTrue(app.buttons["formImport.source.file"].waitToExist(timeout: 15), "the import did not open")
        return app
    }

    /// A PNG for a person to look at, only with `TEST_RUNNER_SHOTS_DIR` set.
    @MainActor
    private func shot(_ name: String) {
        guard let path = ProcessInfo.processInfo.environment["SHOTS_DIR"], !path.isEmpty else { return }
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }

    @MainActor
    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }
}
