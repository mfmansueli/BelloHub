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
        let title = app.element("formBuilder.titleField")
        XCTAssertTrue(title.waitToExist(timeout: 10), "the draft did not open")
        XCTAssertEqual(title.value as? String, "UI half done")
        app.tapButton("formBuilder.close")
        XCTAssertTrue(draft.waitToExist(timeout: 10))
        draft.press(forDuration: 1)
        app.tapButton("forms.draft.discard")
        app.tapButton("forms.draft.discard.confirm")
        XCTAssertTrue(draft.waitToVanish(timeout: 10), "the draft stayed")
    }

    func testAFormIsTestedAsTheClientAnswersIt() {
        let app = launchedOnForms(plan: "active", arguments: ["-uiFormBoards"])
        app.openBoardForm()
        app.tapButton("formPage.test")
        XCTAssertTrue(app.element("formTest.intro.title").waitToExist(timeout: 10), "the test did not open")
        app.tapButton("formTest.start")
        XCTAssertTrue(app.element("formTest.question").waitToExist(timeout: 5), "no first question")
        app.tapButton("formTest.continue")
        XCTAssertTrue(app.element("formTest.problem").waitToExist(timeout: 5), "a required question let go on")
        for option in [2, 1, 2, 3] {
            app.tapButton("formTest.option.\(option)")
            app.tapButton("formTest.continue")
        }
        app.tapButton("formTest.continue")
        XCTAssertTrue(app.element("formTest.review.title").waitToExist(timeout: 5), "no check of the answers")
        app.tapButton("formTest.change.1")
        XCTAssertTrue(app.element("formTest.question").waitToExist(timeout: 5), "Change opened no question")
        app.tapButton("formTest.continue")
        app.tapButton("formTest.seeResult")
        XCTAssertTrue(app.element("formTest.result").waitToExist(timeout: 10), "no result at the end")
        app.tapButton("formTest.back")
        XCTAssertTrue(app.element("formTest.review.title").waitToExist(timeout: 5), "the answers cannot be changed")
        app.tapButton("formTest.seeResult")
        app.tapButton("formTest.close")
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "closing did not go back to the page")
    }

    func testAnswersAreDraggedAndSwipedAwayInTheirList() {
        let app = launchedOnForms(plan: "active", arguments: ["-uiFormBoards"])
        app.openBoardForm()
        app.tapButton("formPage.edit")
        app.tapButton("formBuilder.question.1")
        let first = app.element("formQuestion.answer.1")
        let second = app.element("formQuestion.answer.2")
        XCTAssertTrue(app.element("formQuestion.textField").waitToExist(timeout: 10), "no question editor")
        XCTAssertTrue(app.scrollUntilExists(second, limit: 6), "no list of answers")
        app.scrollAboveBottomBar(second)
        let words = [first.value as? String, second.value as? String]
        handle(of: first).press(
            forDuration: 1, thenDragTo: handle(of: second, down: 24), withVelocity: .slow, thenHoldForDuration: 0.5
        )
        let moved = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", words[1] ?? ""), object: first
        )
        XCTAssertEqual(XCTWaiter().wait(for: [moved], timeout: 5), .completed, "the handle did not move the answer")
        XCTAssertEqual(second.value as? String, words[0])

        let count = answerCount(app)
        let row = handle(of: first)
        row.withOffset(CGVector(dx: 100, dy: 0)).press(forDuration: 0.05, thenDragTo: row)
        app.tapButton("formQuestion.answer.delete")
        XCTAssertTrue(app.element("formQuestion.answer.\(count)").waitToVanish(timeout: 5), "the answer stayed")
        XCTAssertEqual(first.value as? String, words[0])
    }

    func testARangeMovesWithItsStepper() {
        let app = launchedOnForms(plan: "active", arguments: ["-uiFormBoards"])
        app.openBoardForm()
        app.tapButton("formPage.edit")
        let points = app.button(withPrefix: "formBuilder.indicator.")
        _ = app.scrollUntilExists(points)
        app.scrollAboveBottomBar(points)
        points.tap()
        XCTAssertTrue(app.element("formIndicator.range.3").waitToExist(timeout: 10), "no ranges")
        XCTAssertTrue(app.element("formIndicator.range.3").isHittable, "the ranges do not fit on one screen")
        let start = app.steppers["formIndicator.range.2.start"]
        let before = start.label
        start.buttons.element(boundBy: 1).tap()
        XCTAssertNotEqual(start.label, before, "the stepper did not move the range")
        start.buttons.element(boundBy: 0).tap()
        XCTAssertEqual(start.label, before)
    }

    func testWithoutAPlanCreateOpensTheProSheet() {
        let app = launchedOnForms(plan: nil)
        app.startBlankForm()
        XCTAssertTrue(app.buttons["paywall.closeButton"].waitToExist(timeout: 5), "no Pro sheet")
        app.tapButton("paywall.closeButton")
        XCTAssertTrue(app.buttons["paywall.closeButton"].waitToVanish(timeout: 5), "the Pro sheet stayed")
        app.tapButton("forms.create.form")
        let template = app.button(withPrefix: "formTemplate.row.")
        XCTAssertTrue(template.waitToExist(timeout: 5), "no template")
        template.tap()
        app.tapButton("formTemplate.use")
        XCTAssertTrue(app.buttons["paywall.closeButton"].waitToExist(timeout: 5), "Use did not ask for Pro")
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

    /// The handle at the leading edge of an answer's row.
    private func handle(of answer: XCUIElement, down: CGFloat = 0) -> XCUICoordinate {
        answer.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).withOffset(CGVector(dx: -22, dy: down))
    }

    private func answerCount(_ app: XCUIApplication) -> Int {
        (1...20).first { !app.element("formQuestion.answer.\($0 + 1)").exists } ?? 0
    }

    private func startBlank(_ app: XCUIApplication) {
        app.startBlankForm()
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
    }
}
