//
//  FormAnswerReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// FORMS-C (D133): a new answer to one of her forms shows as the record's one "Para ver" line and opens its review
/// directly: her result, where the points come from, the comparison, every answer and her note. Opening it takes it
/// out of "Para ver" (P6, D231); a note she writes is saved and she stays on the answer. "Always remember" keeps an
/// answer in a client field, with what it says now and what it will say; when the vault refuses, nothing changes and
/// her choice stays.
@MainActor
final class FormAnswerReviewUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testANewAnswerOpensItsReviewAndOpeningTakesItOutOfParaVer() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiFormAnswers"])
        let news = app.element("clientRecord.news")
        XCTAssertTrue(news.waitToExist(timeout: 10), "the new answer shows under Para ver")
        news.tap()
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "one new answer opens its review")
        let result = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'formReview.result.'")).firstMatch
        XCTAssertTrue(result.exists, "her result shows")

        app.tapButton("formReview.pointsRow")
        XCTAssertTrue(app.element("formReview.points").waitToExist(timeout: 5), "no sum of points")
        app.tapButton("formReview.points.close")
        // D163, F1: one page. Filter leaves only what changed, and the comparison's details are a row under the line.
        app.chooseFilter("formReview.filter.changed", at: 1, in: "formReview.filter")
        XCTAssertTrue(app.element("formReview.sameCount").waitToExist(timeout: 5), "only what changed says nothing")
        app.chooseFilter("formReview.filter.all", at: 0, in: "formReview.filter")
        XCTAssertTrue(app.element("formReview.sameCount").waitToVanish(timeout: 5))
        XCTAssertTrue(app.scrollUntilExists(app.buttons["formReview.compareRow"]))
        app.tapButton("formReview.compareRow")
        XCTAssertTrue(app.element("formReview.compare").waitToExist(timeout: 5), "no comparison")
        app.tapButton("formReview.compare.close")

        app.typeIntoNote("Dryness went up on the cheeks.", identifier: "formReview.note")
        app.tapButton("formReview.finish")
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "she stays on the answer")
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "back on the record")
        XCTAssertTrue(news.waitToVanish(timeout: 10), "the answer left Para ver")
    }

    /// D163, F2: a face of "To see" opens its answer, and "See all" opens Clients on To see.
    func testAFaceOfToSeeOpensItsAnswerAndSeeAllOpensClients() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards"]
        )
        app.openSettingsRow("more.formsRow")
        let seeAll = app.buttons["forms.toSee.seeAll"]
        XCTAssertTrue(seeAll.waitToExist(timeout: 10), "no answers to see")
        let faces = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'forms.toSee.' AND identifier != 'forms.toSee.seeAll'"
        ))
        faces.firstMatch.tap()
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "the face opened nothing")
        app.goBack()
        XCTAssertTrue(seeAll.waitToExist(timeout: 10))
        seeAll.tap()
        XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 10), "Clients did not open")
    }

    /// Straight from Clients, with the forms library never opened: History names each answer's form all the same.
    func testSeveralNewAnswersOpenHistoryWithThemFirst() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiFormBoardsState", "several"
        ])
        app.openClientsTab()
        let row = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Marina Costa")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row), "no Marina")
        app.scrollAboveBottomBar(row)
        row.tap()
        let news = app.element("clientRecord.news")
        XCTAssertTrue(news.waitToExist(timeout: 10), "nothing to see")
        news.tap()
        XCTAssertTrue(app.scrollUntilExists(app.element("clientRecord.timeline.group.toSee")), "no To see")
        XCTAssertTrue(app.scrollUntilExists(app.element("clientRecord.timeline.group.before")), "no Before")
    }

    func testRememberAlwaysKeepsAnAnswerInAField() {
        let app = launchedOnBoardAnswer()
        openRemember(app)
        app.tapButton("formRemember.field.custom-routine")
        XCTAssertTrue(app.element("formRemember.before").waitToExist(timeout: 5), "it does not say what is there now")
        app.tapButton("formRemember.confirm")
        XCTAssertTrue(app.element("formReview.remembered.custom-routine").waitToExist(timeout: 10), "not kept")
        XCTAssertTrue(app.buttons["formReview.seeAbout"].exists)
        XCTAssertTrue(app.buttons["formReview.remember"].firstMatch.exists, "another answer cannot be kept")
    }

    func testANewFieldMadeFromAnAnswerComesBackChosen() {
        let app = launchedOnBoardAnswer()
        openRemember(app)
        app.tapButton("formRemember.newField")
        let name = app.element("fieldEditor.nameField")
        XCTAssertTrue(name.waitToExist(timeout: 10), "no new-field sheet")
        XCTAssertFalse((name.value as? String ?? "").isEmpty, "the name did not come from the question")
        // The note is the last line of the sheet, below the options.
        XCTAssertTrue(app.scrollUntilExists(app.element("fieldEditor.note")), "it does not say where it comes back")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.element("formRemember.scroll").waitToExist(timeout: 10), "it did not come back")
        let chosen = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH 'formRemember.field.' AND isSelected == true")
        )
        XCTAssertTrue(chosen.firstMatch.waitToExist(timeout: 5), "the new field is not chosen")
        XCTAssertFalse(["custom-routine", "custom-skin"].contains { chosen.firstMatch.identifier.hasSuffix($0) })
        app.tapButton("formRemember.confirm")
        XCTAssertTrue(app.buttons["formReview.seeAbout"].waitToExist(timeout: 10), "not kept")
    }

    func testRememberAlwaysAsksBeforeDroppingWordsSheTyped() {
        let app = launchedOnBoardAnswer()
        openRemember(app)
        app.tapButton("formRemember.field.custom-routine")
        app.typeIntoNote(" and at night", identifier: "formRemember.value")
        app.tapButton("formRemember.close")
        let discard = app.buttons["formRemember.discard"].firstMatch
        XCTAssertTrue(discard.waitToExist(timeout: 5), "the words went without asking")
        discard.tap()
        XCTAssertTrue(app.element("formRemember.scroll").waitToVanish(timeout: 10))
        XCTAssertFalse(app.element("formReview.remembered.custom-routine").exists, "nothing was kept")
    }

    func testAFailedRememberChangesNothingAndKeepsTheChoice() {
        let app = launchedOnBoardAnswer(arguments: ["-uiFormFailure", "update"])
        openRemember(app)
        app.tapButton("formRemember.field.custom-routine")
        app.tapButton("formRemember.confirm")
        XCTAssertTrue(app.element("formRemember.error").waitToExist(timeout: 10), "the failure is not said")
        XCTAssertTrue(app.buttons["formRemember.field.custom-routine"].isSelected, "the choice was lost")
        app.tapButton("formRemember.close")
        XCTAssertFalse(app.element("formReview.remembered.custom-routine").exists)
    }

    func testAFailedReviewKeepsHerNote() {
        let app = launchedOnBoardAnswer(arguments: ["-uiFormFailure", "review"])
        // Her note comes after the answers (#34), at the end of the page.
        let note = app.noteField("formReview.note")
        app.scrollUntilHittable(note)
        app.typeIntoNote("Ask about sun", identifier: "formReview.note")
        app.tapButton("formReview.finish")
        // D275: one notice where she is, no alert.
        XCTAssertTrue(app.element("formReview.saveFailed").waitToExist(timeout: 10), "the failure is not said")
        XCTAssertFalse(app.alerts.firstMatch.exists)
        app.scrollUntilHittable(note)
        XCTAssertEqual(note.value as? String, "Ask about sun")
    }

    // MARK: - Helpers

    private func launchedOnBoardAnswer(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards"] + arguments
        )
        app.openSettingsRow("more.formsRow")
        app.openBoardForm()
        app.openBoardAnswer()
        return app
    }

    private func openRemember(_ app: XCUIApplication) {
        app.scrollUntilHittable(app.buttons["formReview.remember"].firstMatch)
        app.buttons["formReview.remember"].firstMatch.tap()
        XCTAssertTrue(app.element("formRemember.scroll").waitToExist(timeout: 10), "Always remember did not open")
    }
}
