//
//  BoardsFormsUITests+Answers.swift
//  BelloHubUITests
//

import XCTest

/// The boards of what came back: where a new answer shows, its review, and keeping it in a field.
extension BoardsFormsUITests {
    func testNews() {
        let app = launch()
        app.openClientsTab()
        shot(app, "5J", "clients.list")
        app.tapButton("clients.filters")
        let toSee = app.menuItem("clients.filter.toReview", labelPrefix: "Para ver")
        XCTAssertTrue(toSee.waitToBeHittable(timeout: 5), "the filter has no To see")
        toSee.tap()
        shot(app, "5C", "clients.list")
        openRow(app, "Marina Costa")
        shot(app, "5B", "clientRecord.news")
        app.terminate()

        let several = launch(["-uiFormBoardsState", "several"])
        openClient(several, "Marina Costa")
        several.element("clientRecord.news").tap()
        scrollToSections(several)
        // Both groups in one picture: the first heading back from under the bar.
        let group = several.element("clientRecord.timeline.group.toSee")
        for _ in 0..<6 where !group.exists || group.frame.minY < 120 {
            let start = several.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.5))
            start.press(
                forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: 80)),
                withVelocity: .slow, thenHoldForDuration: 0.3
            )
        }
        shot(several, "5D", "clientRecord.timeline.group.toSee")
    }

    func testAlerts() {
        let app = launch(["-uiInbox", "fixtures"])
        _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10)
        app.tab(3).tap()
        shot(app, "5G", "alerts.screen")
    }

    func testReview() {
        let app = launch()
        openAnswer(app)
        shot(app, "6A", "formReview.header")
        app.tapButton("formReview.pointsRow")
        shot(app, "6B", "formReview.points")
        app.tapButton("formReview.points.close")
        app.tapButton("formReview.compareRow")
        shot(app, "6C", "formReview.compare")
        app.tapButton("formReview.compare.close")
        app.scrollUntilHittable(app.element("formReview.note"))
        app.typeIntoNote("Pele mais sensível. Reforçar o protetor.", identifier: "formReview.note")
        shot(app, "6F", "formReview.finish")
        app.tapButton("formReview.finish")
        app.scrollToTop()
        shot(app, "6G", "formReview.header")
    }

    func testComparisons() {
        let app = launch(["-uiFormBoardsState", "partial"])
        openAnswer(app)
        app.tapButton("formReview.compareRow")
        shot(app, "6D", "formReview.compare.partial")
        app.tapButton("formReview.compare.close")
        app.navigationBars.buttons.firstMatch.tap()
        app.tapButton("formAnswers.row.B0A2D500-0000-4000-8000-000000000202")
        shot(app, "6E", "formReview.header")
    }

    func testReviewFailed() {
        let app = launch(["-uiFormFailure", "review"])
        openAnswer(app)
        app.typeIntoNote("Pele mais sensível. Reforçar o protetor.", identifier: "formReview.note")
        app.tapButton("formReview.finish")
        // A failed save is one notice on the page, never a system alert (D275).
        XCTAssertTrue(app.element("formReview.saveFailed").waitToExist(timeout: 10), "the failure is not said")
        keepScreenshot(app, named: "board-6H")
    }

    func testRemember() {
        let app = launch()
        openAnswer(app)
        openRemember(app)
        chooseBoardAnswer(app)
        app.tapButton("formRemember.field.custom-routine")
        shot(app, "7A", "formRemember.before")
        shot(app, "7D", "formRemember.field.custom-skin")
        app.tapButton("formRemember.newField")
        shot(app, "7C", "fieldEditor.kindPicker", or: "fieldEditor.saveButton")
        app.swipeUp(velocity: .slow)
        shot(app, "7C2", "fieldEditor.note")
        app.tapButton("fieldEditor.cancelButton")
        if app.buttons["fieldEditor.discardButton"].waitToExist(timeout: 2) {
            app.tapButton("fieldEditor.discardButton")
        }
        XCTAssertTrue(app.buttons["formRemember.confirm"].waitToExist(timeout: 5), "the answer is gone")
        app.tapButton("formRemember.confirm")
        XCTAssertTrue(app.buttons["formReview.seeAbout"].waitToExist(timeout: 10), "not kept")
        app.scrollUntilHittable(app.buttons["formReview.remember"].firstMatch)
        // The pinned Finish button floats over the last row.
        app.swipeUp(velocity: .slow)
        shot(app, "7E", "formReview.seeAbout")
        app.scrollUntilHittable(app.buttons["formReview.seeAbout"])
        app.tapButton("formReview.seeAbout")
        let field = app.element("clientProfile.knowledge.field.custom-routine")
        _ = app.scrollUntilExists(field)
        app.scrollAboveBottomBar(field)
        shot(app, "7F", "clientProfile.knowledge.field.custom-routine")
        app.showRecordSection(0)
        let change = app.element("clientRecord.timeline.change.custom-routine")
        app.scrollUntilHittable(change)
        app.scrollAboveBottomBar(change)
        shot(app, "7G", "clientRecord.timeline.change.custom-routine")
        app.tapButton("clientRecord.timeline.change.custom-routine")
        XCTAssertTrue(field.waitToExist(timeout: 10), "the change does not open About")
    }

    /// The answer of the boards: how often she used sunscreen.
    private func chooseBoardAnswer(_ app: XCUIApplication) {
        app.tapButton("formRemember.changeAnswer")
        let question = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Com que frequência'")).firstMatch
        XCTAssertTrue(question.waitToExist(timeout: 5), "no such answer")
        question.tap()
        _ = question.waitToVanish(timeout: 5)
    }

    /// Brings the record's section picker to the top, with what the section shows under it.
    private func scrollToSections(_ app: XCUIApplication) {
        let sections = app.element("clientRecord.sections")
        for _ in 0..<6 where !sections.exists || sections.frame.minY > 160 {
            app.swipeUp(velocity: .slow)
        }
    }

    func testRememberWithoutAField() {
        let app = launch(["-uiFormBoardsState", "noFields"])
        openAnswer(app)
        openRemember(app)
        shot(app, "7B", "formRemember.noFields")
    }

    func testRememberFailed() {
        let app = launch(["-uiFormFailure", "update"])
        openAnswer(app)
        openRemember(app)
        chooseBoardAnswer(app)
        app.tapButton("formRemember.field.custom-routine")
        app.tapButton("formRemember.confirm")
        shot(app, "7H", "formRemember.error")
    }
}
