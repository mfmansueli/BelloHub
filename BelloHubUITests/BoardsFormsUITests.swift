//
//  BoardsFormsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: one picture per approved board of the forms (design/prototype/app/proposals/forms-2026-12), in the same
/// state and with the same example data, in pt-BR, light and standard text (13x in their own theme, size or language).
/// The pictures are kept in the result bundle as `board-<code>`. Audit plan only.
@MainActor
final class BoardsFormsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = true
    }

    // MARK: - Library and page

    func testLibrary() {
        let app = launch()
        openMore(app)
        app.scrollUntilHittable(app.buttons["more.formsRow"])
        app.swipeUp(velocity: .slow)
        shot(app, "1B", "more.formsRow")
        app.tapButton("more.formsRow")
        shot(app, "1E", "forms.scroll")
        app.tapButton("forms.createButton")
        shot(app, "1F", "formsNew.blank")
        app.tapButton("formsNew.blank")
        app.type("Retorno de 30 dias", intoField: "formBuilder.titleField")
        app.dismissKeyboard()
        shot(app, "1W", "formBuilder.noQuestions")
        app.tapButton("formBuilder.close")
        shot(app, "1U", "forms.scroll")
        let draft = app.button(withPrefix: "forms.draft.")
        draft.press(forDuration: 1)
        shot(app, "1V", "forms.draft.discard")
    }

    func testEmptyLibrary() {
        let app = launch(seed: [], plan: "active")
        openForms(app)
        shot(app, "1C", "forms.empty.create")
    }

    func testPage() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        shot(app, "5E", "formPage.header")
        app.tapButton("formPage.menu")
        shot(app, "11A", "forms.action.archive")
        app.tapButton("forms.action.archive")
        shot(app, "11E", "forms.archive.confirm")
        app.tapButton("forms.archive.confirm")
        app.navigationBars.buttons.firstMatch.tap()
        app.tapButton("forms.archivedLink")
        shot(app, "11F", "forms.archived.empty", or: "forms.archived.restore.\(XCUIApplication.boardFormID)")
        app.tapButton("forms.archived.restore.\(XCUIApplication.boardFormID)")
        app.navigationBars.buttons.firstMatch.tap()
        shot(app, "11G", "forms.form.\(XCUIApplication.boardFormID)")
    }

    func testAnswersAndLinks() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        app.chooseSegment("formAnswers.filter", index: 1)
        let seeAll = app.buttons["formAnswers.seeAll"]
        _ = app.scrollUntilExists(seeAll)
        app.scrollAboveBottomBar(seeAll)
        app.tapButton("formAnswers.seeAll")
        shot(app, "5F", "formResponses.scroll")
        app.navigationBars.buttons.firstMatch.tap()
        app.scrollToTop()
        app.tapButton("formPage.links")
        shot(app, "3A", "formLinks.scroll")
        for (code, name) in [("3B", "Carla Souza"), ("3C", "Duda Melo"), ("3D", "Marina Costa"), ("3E", "Eva Prado")] {
            openLink(app, of: name)
            shot(app, code, "formLink.status")
            app.tapButton("formSend.closeButton")
            _ = app.element("formLink.status").waitToVanish(timeout: 5)
        }
        openLink(app, of: "Carla Souza")
        app.tapButton("formLink.cancelButton")
        shot(app, "3F", "formLink.cancelConfirmButton")
        app.tapButton("formLink.cancelConfirmButton")
        shot(app, "3H", "formLink.sendAnotherButton")
    }

    func testEndingOffline() {
        let app = launch(["-uiFormFailure", "offline"])
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.links")
        openLink(app, of: "Carla Souza")
        app.tapButton("formLink.cancelButton")
        app.tapButton("formLink.cancelConfirmButton")
        shot(app, "3G", "formLink.endingNotice")
    }

    func testAnsweredBeforeItEnded() {
        let app = launch(["-uiFormBoardsState", "raced"])
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.links")
        openLink(app, of: "Marina Costa")
        shot(app, "3I", "formLink.racedNotice")
    }

    func testCountsFailed() {
        let app = launch(["-uiFormFailure", "counts"])
        openForms(app)
        shot(app, "5H", "forms.counts.failed")
    }

    // MARK: - Builder and test

    func testBuilder() {
        let app = launch()
        openForms(app)
        app.tapButton("forms.createButton")
        XCTAssertTrue(app.buttons["formsNew.blank"].waitToExist(timeout: 5), "no menu")
        // The form of the same name is in the list, under the menu.
        let named = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Acompanhamento da pele'"))
        named.allElementsBoundByIndex.last(where: \.isHittable)?.tap()
        shot(app, "1H", "formBuilder.titleField")
        app.buttons["formBuilder.question.1"].press(forDuration: 1)
        shot(app, "1J", "formBuilder.deleteQuestion")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)).tap()
        _ = app.buttons["formBuilder.deleteQuestion"].waitToVanish(timeout: 5)
        app.tapButton("formBuilder.question.1")
        shot(app, "1I", "formQuestion.textField")
        app.tapButton("formQuestion.close")
        _ = app.buttons["formQuestion.close"].waitToVanish(timeout: 5)
        app.tapButton("formBuilder.save")
        shot(app, "1Q", "formSaved.scroll")
    }

    func testPointsAndVersions() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.edit")
        let points = app.button(withPrefix: "formBuilder.indicator.")
        _ = app.scrollUntilExists(points)
        app.scrollAboveBottomBar(points)
        points.tap()
        shot(app, "1K", "formIndicator.nameField")
        let later = app.buttons["formIndicator.range.3.later"]
        app.scrollUntilHittable(later)
        for _ in 0..<3 { later.tap() }
        app.swipeUp(velocity: .slow)
        shot(app, "1L", "formIndicator.range.3.warning")
        app.tapButton("formIndicator.close")
        if app.buttons["formIndicator.discard"].waitToExist(timeout: 2) { app.tapButton("formIndicator.discard") }
        // A new title alone keeps the version: a question makes the next one.
        app.scrollUntilHittable(app.buttons["formBuilder.addQuestion"])
        app.addFormQuestion()
        // A long swipe at the top would close the sheet, so it stops as soon as the notice shows.
        let notice = app.element("formBuilder.newVersion")
        for _ in 0..<5 where !(notice.exists && notice.isHittable) { app.swipeDown(velocity: .slow) }
        shot(app, "11C", "formBuilder.newVersion")
        app.tapButton("formBuilder.save")
        shot(app, "11D", "formPage.header")
    }

    func testDuplicate() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.duplicate")
        shot(app, "11B", "formBuilder.copy")
    }

    func testTesting() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.edit")
        app.tapButton("formBuilder.test")
        shot(app, "1N", "formTest.question")
        app.tapButton("formTest.continue")
        shot(app, "1O", "formTest.problem")
        for options in [[2], [1, 2], [2], [3]] {
            for option in options { app.tapButton("formTest.option.\(option)") }
            app.tapButton("formTest.continue")
        }
        app.tapButton("formTest.continue")
        shot(app, "1P", "formTest.result")
    }

    // MARK: - Dark, large text, Arabic

    func testDark() {
        shootLook(["-uiDark"], locale: "pt-BR", textSize: nil, codes: [nil, "13A", "13B", "13C"])
    }

    func testLargeText() {
        shootLook(
            [], locale: "pt-BR", textSize: "UICTContentSizeCategoryAccessibilityL", codes: ["13F", nil, "13G", "13H"]
        )
    }

    func testArabic() {
        shootLook([], locale: "ar", textSize: nil, codes: ["13K", nil, "13L", "13M"])
    }

    // MARK: - Helpers

    /// More, the library, the form's page and the answer.
    func shootLook(_ arguments: [String], locale: String, textSize: String?, codes: [String?]) {
        let app = launch(arguments, locale: locale, textSize: textSize)
        openMore(app)
        app.scrollUntilHittable(app.buttons["more.formsRow"])
        app.swipeUp(velocity: .slow)
        if let code = codes[0] { shot(app, code, "more.formsRow") }
        app.scrollUntilHittable(app.buttons["more.formsRow"])
        app.tapButton("more.formsRow")
        if let code = codes[1] { shot(app, code, "forms.scroll") }
        app.scrollUntilHittable(app.buttons["forms.form.\(XCUIApplication.boardFormID)"])
        app.openBoardForm()
        if let code = codes[2] { shot(app, code, "formPage.header") }
        app.scrollUntilHittable(app.buttons["formAnswers.row.\(XCUIApplication.boardAnswerID)"])
        app.openBoardAnswer()
        if let code = codes[3] { shot(app, code, "formReview.header") }
    }

    func launch(
        _ arguments: [String] = [], seed: [String] = ["-uiFormBoards"], plan: String = "active",
        locale: String = "pt-BR", textSize: String? = nil
    ) -> XCUIApplication {
        let inbox = arguments.contains("-uiInbox") ? [] : ["-uiInbox", "fixtures"]
        return XCUIApplication.launchedForUITests(
            locale: locale, textSize: textSize,
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", plan] + seed + inbox + arguments
        )
    }

    func shot(_ app: XCUIApplication, _ code: String, _ identifier: String, or other: String? = nil) {
        let ready = app.element(identifier)
        if ready.waitToExist(timeout: 8) {
            waitUntilStill(ready)
        } else if let other, app.element(other).waitToExist(timeout: 2) {
            waitUntilStill(app.element(other))
        } else {
            XCTFail("board \(code): \(identifier) is not on screen")
        }
        keepScreenshot(app, named: "board-\(code)")
    }

    func openMore(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        _ = app.buttons["more.formsRow"].waitToExist(timeout: 5)
    }

    func openForms(_ app: XCUIApplication) {
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
    }

    func openAnswer(_ app: XCUIApplication) {
        openForms(app)
        app.openBoardForm()
        app.openBoardAnswer()
    }

    func openRemember(_ app: XCUIApplication) {
        let remember = app.buttons["formReview.remember"].firstMatch
        app.scrollUntilHittable(remember)
        // The pinned Finish button floats over the last rows: a tap there finished the review.
        app.swipeUp(velocity: .slow)
        app.scrollUntilHittable(remember)
        remember.tap()
        XCTAssertTrue(app.element("formRemember.scroll").waitToExist(timeout: 10), "no Remember always")
    }

    func openClient(_ app: XCUIApplication, _ name: String) {
        app.openClientsTab()
        openRow(app, name)
    }

    func openRow(_ app: XCUIApplication, _ name: String) {
        let row = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row), "no \(name)")
        app.scrollAboveBottomBar(row)
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no record")
    }
}
