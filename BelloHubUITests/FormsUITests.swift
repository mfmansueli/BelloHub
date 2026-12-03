//
//  FormsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her own forms (FORMS-A, D121): with a plan she builds a form from Blank with one question, saves it and finds it in
/// the library; leaving in the middle keeps a draft; a form is tested as the client answers it; without a plan Create
/// opens the Pro sheet, which "Not now" closes.
@MainActor
final class FormsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testABlankFormWithOneQuestionIsSavedAndOpensItsPage() {
        let app = launchedOnForms(plan: "active")
        startBlank(app)
        app.type("UI Aftercare check", intoField: "formBuilder.titleField")
        app.addFormQuestion()
        app.tapButton("formBuilder.save")
        XCTAssertTrue(app.element("formSaved.scroll").waitToExist(timeout: 10), "no saved page")
        app.tapButton("formSaved.later")
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "the form's page did not open")
        XCTAssertTrue(app.buttons["formPage.send"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.button(withPrefix: "forms.form.").waitToExist(timeout: 10), "not in the library")
    }

    func testClosingInTheMiddleKeepsADraftAndDiscardingItAsks() {
        let app = launchedOnForms(plan: "active")
        startBlank(app)
        app.type("UI half done", intoField: "formBuilder.titleField")
        app.tapButton("formBuilder.close")
        let draft = app.button(withPrefix: "forms.draft.")
        XCTAssertTrue(draft.waitToExist(timeout: 10), "closing did not keep a draft")
        draft.tap()
        app.tapButton("forms.draft.continue")
        let title = app.element("formBuilder.titleField")
        XCTAssertTrue(title.waitToExist(timeout: 10), "the draft did not open")
        XCTAssertEqual(title.value as? String, "UI half done")
        app.tapButton("formBuilder.close")
        XCTAssertTrue(draft.waitToExist(timeout: 10))
        draft.tap()
        app.tapButton("forms.draft.discard")
        app.tapButton("forms.draft.discard.confirm")
        XCTAssertTrue(draft.waitToVanish(timeout: 10), "the draft stayed")
    }

    func testAFormIsTestedAsTheClientAnswersIt() {
        let app = launchedOnForms(plan: "active", arguments: ["-uiFormBoards"])
        app.openBoardForm()
        app.tapButton("formPage.test")
        XCTAssertTrue(app.element("formTest.question").waitToExist(timeout: 10), "the test did not open")
        app.tapButton("formTest.continue")
        XCTAssertTrue(app.element("formTest.problem").waitToExist(timeout: 5), "a required question let go on")
        for option in [2, 1, 2, 3] {
            app.tapButton("formTest.option.\(option)")
            app.tapButton("formTest.continue")
        }
        app.tapButton("formTest.continue")
        XCTAssertTrue(app.element("formTest.result").waitToExist(timeout: 10), "no result at the end")
        app.tapButton("formTest.close")
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "closing did not go back to the page")
    }

    func testWithoutAPlanCreateOpensTheProSheet() {
        let app = launchedOnForms(plan: nil)
        app.tapButton("forms.empty.create")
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

    private func launchedOnForms(plan: String?, arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome"] + (plan.map { ["-uiPlan", $0] } ?? []) + arguments
        )
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        return app
    }

    private func startBlank(_ app: XCUIApplication) {
        app.tapButton("forms.createButton")
        app.tapButton("formsNew.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
    }
}
