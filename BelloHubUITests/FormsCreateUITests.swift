//
//  FormsCreateUITests.swift
//  BelloHubUITests
//

import XCTest

/// Making a form (D188, A, B, E): Blank opens with no warning and the three tiles; "Next question" writes the
/// questions in a row; a photo request joins the list; saving an empty form says what is missing; From a template
/// shows the template before its copy opens; the test looks like the client's page and ends with where the photos
/// would land.
@MainActor
final class FormsCreateUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testBlankWritesQuestionsInARowAndAsksForPhotos() {
        let app = launchedOnForms()
        app.tapButton("forms.new.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        XCTAssertFalse(app.element("formBuilder.noQuestions").exists, "a blank form opened with a warning")
        for tile in ["formBuilder.addQuestion", "formBuilder.addPhotos", "formBuilder.addFiles"] {
            XCTAssertTrue(app.buttons[tile].exists, "no \(tile)")
        }
        app.type("UI Before your visit", intoField: "formBuilder.titleField")
        app.dismissKeyboard()
        app.tapButton("formBuilder.addQuestion")
        writeQuestion(app, "How does your skin feel today?")
        app.scrollUntilHittable(app.buttons["formQuestion.next"])
        XCTAssertTrue(app.buttons["formQuestion.next"].isHittable, "no Next question")
        app.tapButton("formQuestion.next")
        let text = app.element("formQuestion.textField")
        XCTAssertTrue(text.waitToExist(timeout: 10), "Next opened no question")
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { (text.value as? String ?? "").isEmpty
            || text.value as? String == text.placeholderValue }, "the next question is not blank")
        writeQuestion(app, "Any reaction last time?")
        app.tapButton("formQuestion.save")
        XCTAssertTrue(app.buttons["formBuilder.question.2"].waitToExist(timeout: 10), "the questions are not listed")

        app.scrollUntilHittable(app.buttons["formBuilder.add"])
        app.tapButton("formBuilder.add")
        app.tapButton("formBuilder.addPhotos")
        XCTAssertTrue(app.element("formRequest.textField").waitToExist(timeout: 10), "no photo request")
        app.type("Your face", intoField: "formRequest.textField")
        app.dismissKeyboard()
        XCTAssertTrue(app.element("formRequest.count").exists, "no count")
        app.tapButton("formRequest.save")
        XCTAssertTrue(app.buttons["formBuilder.question.3"].waitToExist(timeout: 10), "the request is not listed")
        app.tapButton("formBuilder.save")
        XCTAssertTrue(app.element("formSaved.scroll").waitToExist(timeout: 10), "not saved")
    }

    func testSavingAnEmptyFormSaysWhatIsMissing() {
        let app = launchedOnForms()
        app.tapButton("forms.new.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.type("UI Empty", intoField: "formBuilder.titleField")
        app.dismissKeyboard()
        XCTAssertFalse(app.element("formBuilder.noQuestions").exists)
        app.tapButton("formBuilder.save")
        XCTAssertTrue(app.element("formBuilder.noQuestions").waitToExist(timeout: 5), "an empty save said nothing")
        XCTAssertTrue(app.buttons["formBuilder.addQuestion"].exists, "the way out is not beside it")
    }

    func testATemplateIsSeenBeforeItsCopyOpens() {
        let app = launchedOnForms()
        app.tapButton("forms.new.template")
        XCTAssertTrue(app.element("formTemplate.list").waitToExist(timeout: 10), "no templates")
        let row = app.button(withPrefix: "formTemplate.row.")
        XCTAssertTrue(row.waitToExist(timeout: 5), "no template row")
        row.tap()
        XCTAssertTrue(app.element("formTemplate.preview").waitToExist(timeout: 10), "no preview")
        XCTAssertTrue(app.element("formTemplate.copyNote").exists)
        app.tapButton("formTemplate.use")
        let title = app.element("formBuilder.titleField")
        XCTAssertTrue(title.waitToExist(timeout: 10), "Use did not open the builder")
        XCTAssertFalse((title.value as? String ?? "").isEmpty, "the copy has no name")
        XCTAssertTrue(app.buttons["formBuilder.question.1"].exists, "the copy has no questions")
    }

    func testTheTestLooksLikeTheClientsPage() {
        let app = launchedOnForms()
        app.tapButton("forms.new.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.type("UI Photo check", intoField: "formBuilder.titleField")
        app.dismissKeyboard()
        app.tapButton("formBuilder.addPhotos")
        XCTAssertTrue(app.element("formRequest.textField").waitToExist(timeout: 10), "no photo request")
        app.type("Your face", intoField: "formRequest.textField")
        app.dismissKeyboard()
        app.tapButton("formRequest.save")
        XCTAssertTrue(app.buttons["formBuilder.question.1"].waitToExist(timeout: 10), "the request is not listed")
        app.tapButton("formBuilder.test")
        XCTAssertTrue(app.element("formTest.strip").waitToExist(timeout: 10), "no test strip")
        XCTAssertTrue(app.element("formTest.message").exists, "the client's message is not shown first")
        app.tapButton("formTest.start")
        XCTAssertTrue(app.element("formTest.request").waitToExist(timeout: 5), "the photo step shows nothing")
        app.tapButton("formTest.continue")
        XCTAssertTrue(app.element("formTest.review.title").waitToExist(timeout: 5), "no check of the answers")
        app.tapButton("formTest.seeResult")
        XCTAssertTrue(app.element("formTest.result").waitToExist(timeout: 10), "no end of the test")
        XCTAssertTrue(app.scrollUntilExists(app.element("formTest.landing")), "not said where the photos would go")
    }

    // MARK: - Helpers

    private func launchedOnForms() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active"]
        )
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        return app
    }

    /// In the question editor: the words and two answers of a one-choice question.
    private func writeQuestion(_ app: XCUIApplication, _ words: String) {
        XCTAssertTrue(app.element("formQuestion.textField").waitToExist(timeout: 5), "no question editor")
        app.type(words, intoField: "formQuestion.textField")
        app.dismissKeyboard()
        XCTAssertTrue(app.scrollUntilExists(app.element("formQuestion.answer.2"), limit: 6), "no answers")
        app.type("Calm", intoField: "formQuestion.answer.1")
        app.type("Tight", intoField: "formQuestion.answer.2")
        app.dismissKeyboard()
    }
}
