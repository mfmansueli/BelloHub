//
//  FormImportUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her own form, imported (plan section F, D225): the paper is read (a scripted reader, `-uiFormImport`, because a UI
/// test can drive neither the document camera nor the file importer) and opens straight on the review, which is the
/// editor: its Type already on what the paper looks like, the lines not used, and Add. Without Apple Intelligence
/// (`-uiNoAI`) or with the scripted model (`-uiFormModel scripted`). A paper consent opens in the consent editor
/// with its words as printed and the words to check (F5c, D226).
final class FormImportUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testPaperHealthFormSwitchesQuestionsOnWithoutAI() {
        let app = launch(fixture: "health", extra: ["-uiNoAI"])
        app.tapButton("formImport.source.file")

        XCTAssertTrue(element(app, "formImport.health.match.allergies").waitToExist(timeout: 10),
                      "the review did not open on the health form")
        XCTAssertTrue(element(app, "formImport.kind.suggested").exists, "the type is not said to be suggested")
        XCTAssertTrue(element(app, "formImport.health.match.medication").exists)
        XCTAssertTrue(element(app, "formImport.health.match.pregnancy").exists)
        XCTAssertTrue(app.buttons["formImport.health.own.1"].exists, "her own questions are listed")
        XCTAssertFalse(element(app, "formImport.review.intelligence").exists, "no AI line without AI")

        app.tapButton("formImport.health.saveButton")
        let saved = app.staticTexts["formImportRoute.saved"]
        XCTAssertTrue(saved.waitToExist(timeout: 10), "the sheet did not close after saving")
        XCTAssertEqual(saved.label, "health v2")
    }

    /// Through the Forms screen's own door (F1-ia): a native menu of where the paper comes from, then the review, and
    /// after saving the new form's page.
    @MainActor
    func testFormOfQuestionsWithAppleIntelligence() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active",
            "-uiFormModel", "scripted", "-uiFormImport", "sample"
        ])
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        app.tapButton("forms.new.ownForm")
        XCTAssertTrue(app.buttons["formImport.menu.photos"].waitToExist(timeout: 5), "the door's menu did not open")
        app.tapButton("formImport.menu.files")

        XCTAssertTrue(element(app, "formImport.review.intelligence").waitToExist(timeout: 10),
                      "the review does not say Apple Intelligence arranged it")
        XCTAssertTrue(app.buttons["formImport.kindMenu"].exists, "no Type at the top of the review")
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
        XCTAssertFalse(app.buttons["formImport.kindMenu"].exists, "a stopped read goes nowhere")
    }

    /// Form import fidelity (C7) and F3c: the review counts what the paper asks and marks what to check; a line not
    /// used becomes a question, and Add adds what the paper lacks.
    @MainActor
    func testReviewIsTheEditor() {
        let app = launch(fixture: "sample", extra: ["-uiNoAI", "-uiPlan", "active"])
        app.tapButton("formImport.source.file")
        XCTAssertTrue(element(app, "formImport.review.summary").waitToExist(timeout: 10), "no summary")
        XCTAssertTrue(app.buttons["formImport.review.question.1"].exists)
        shot("import-review")

        let name = app.buttons["formImport.leftOut.2"]
        XCTAssertTrue(name.waitToExist(timeout: 5) || app.scrollUntilExists(name), "the name line is not listed")
        app.scrollUntilHittable(name)
        name.tap()
        XCTAssertTrue(app.buttons["formImport.question.save"].waitToExist(timeout: 5), "the line did not open")
        app.tapButton("formImport.question.save")
        XCTAssertTrue(name.waitToVanish(timeout: 5), "a line used stays in Not used")

        let add = app.buttons["formImport.add"]
        XCTAssertTrue(add.waitToExist(timeout: 5) || app.scrollUntilExists(add), "no Add")
        app.scrollUntilHittable(add)
        add.tap()
        app.tapButton("formImport.add.section")
        XCTAssertTrue(app.buttons["formImport.question.save"].waitToExist(timeout: 5), "the section did not open")
    }

    @MainActor
    func testUnreadablePaperSaysWhy() {
        let app = launch(fixture: "empty", extra: ["-uiNoAI"])
        app.tapButton("formImport.source.file")
        XCTAssertTrue(element(app, "formImport.error").waitToExist(timeout: 10), "no reason shown")
        XCTAssertFalse(app.buttons["formImport.kindMenu"].exists)
    }

    /// F5a and F5c: "From a file" in a new consent brings the words as printed, a word Vision was unsure of to fix,
    /// and the signature, initials and date lines left to the signing.
    @MainActor
    func testConsentFromPaper() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active", "-uiNoAI", "-uiFormImport", "consent"
        ])
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        let newConsent = app.buttons["forms.create.consent"].firstMatch
        XCTAssertTrue(newConsent.waitToExist(timeout: 10) || app.scrollUntilExists(newConsent), "no New consent")
        app.scrollUntilHittable(newConsent)
        newConsent.tap()
        app.tapButton("consentEditor.paper.file")

        let text = app.textViews["consentEditor.textField"]
        XCTAssertTrue(text.waitToExist(timeout: 10), "no field for her words")
        XCTAssertTrue(element(app, "consentEditor.paper.check").waitToExist(timeout: 10), "nothing says to check it")
        let read = (text.value as? String) ?? ""
        XCTAssertTrue(read.hasPrefix("I declare that I was told"), "the words were not read")
        XCTAssertFalse(app.buttons["consentEditor.paper.file"].exists, "her words could be replaced")

        let word = app.buttons["consentEditor.check.0"]
        XCTAssertTrue(word.waitToExist(timeout: 5) || app.scrollUntilExists(word), "no word to check")
        app.scrollUntilHittable(word)
        word.tap()
        app.tapButton("consentEditor.check.fix")
        XCTAssertTrue(word.waitToVanish(timeout: 5), "the fixed word is still to check")
        XCTAssertTrue((text.value as? String)?.contains("passing redness.") == true, "the fix did not land")
        let signature = element(app, "consentEditor.mark.signature")
        XCTAssertTrue(signature.exists || app.scrollUntilExists(signature), "the signature line is not listed")
        let date = element(app, "consentEditor.mark.date")
        XCTAssertTrue(date.exists || app.scrollUntilExists(date), "the date line is not listed")
        shot("consent-paper")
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
