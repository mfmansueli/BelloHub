//
//  FormsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her own forms (FORMS-A, D121): with a plan she builds a form from Blank with one question and finds it in the
/// library, and a template opens the builder with "View as client"; without a plan Create and Use open the Pro sheet,
/// which "Not now" closes.
@MainActor
final class FormsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testABlankFormWithOneQuestionIsSavedToTheLibrary() {
        let app = launchedOnForms(plan: "active")
        app.tapButton("forms.createButton")
        app.tapButton("formsNew.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.type("UI Aftercare check", intoField: "formBuilder.titleField")
        app.tapButton("formBuilder.addQuestion")
        XCTAssertTrue(app.element("formQuestion.textField").waitToExist(timeout: 5), "no question editor")
        app.type("How does your skin feel today?", intoField: "formQuestion.textField")
        app.type("Calm", intoField: "formQuestion.answer.1")
        app.type("Tight", intoField: "formQuestion.answer.2")
        app.tapButton("formQuestion.save")
        XCTAssertTrue(app.buttons["formBuilder.question.1"].waitToExist(timeout: 5), "the question is not listed")
        app.tapButton("formBuilder.save")
        XCTAssertTrue(app.buttons["forms.createButton"].waitToExist(timeout: 10), "the builder did not close")
        XCTAssertTrue(app.button(withPrefix: "forms.form.").waitToExist(timeout: 5), "the form is not in the library")
    }

    func testATemplateOpensTheBuilderAndThePreview() {
        let app = launchedOnForms(plan: "active")
        let template = app.button(withPrefix: "forms.template.")
        XCTAssertTrue(template.waitToExist(timeout: 10), "no template for her profession")
        template.tap()
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.tapButton("formBuilder.preview")
        XCTAssertTrue(app.buttons["formPreview.close"].waitToExist(timeout: 5), "no preview")
        XCTAssertTrue(app.element("formPreview.question.1").waitToExist(timeout: 5), "the preview shows no question")
        app.tapButton("formPreview.close")
        XCTAssertTrue(app.buttons["formPreview.close"].waitToVanish(timeout: 5), "the preview stayed")
    }

    func testWithoutAPlanCreateAndUseOpenTheProSheet() {
        let app = launchedOnForms(plan: nil)
        app.tapButton("forms.createButton")
        XCTAssertTrue(app.buttons["formsPro.seePlans"].waitToExist(timeout: 5), "no Pro sheet")
        app.tapButton("formsPro.notNow")
        XCTAssertTrue(app.buttons["formsPro.seePlans"].waitToVanish(timeout: 5), "the Pro sheet stayed")
        let template = app.button(withPrefix: "forms.template.")
        XCTAssertTrue(template.waitToExist(timeout: 5), "no template")
        template.tap()
        XCTAssertTrue(app.buttons["formsPro.seePlans"].waitToExist(timeout: 5), "Use did not ask for Pro")
        XCTAssertFalse(app.element("formBuilder.titleField").exists, "the builder opened without Pro")
    }

    // MARK: - Helpers

    private func launchedOnForms(plan: String?) -> XCUIApplication {
        var arguments = ["-uiSeed", "onboarded", "-uiHome"]
        if let plan { arguments += ["-uiPlan", plan] }
        let app = XCUIApplication.launchedForUITests(arguments: arguments)
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.buttons["forms.createButton"].waitToExist(timeout: 10), "Forms did not open")
        return app
    }
}
