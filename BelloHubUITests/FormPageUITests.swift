//
//  FormPageUITests.swift
//  BelloHubUITests
//

import XCTest

/// A saved form's own page: its answers and links, archiving (asked) and bringing back, duplicating; without a plan it
/// reads and Send says when it comes back.
@MainActor
final class FormPageUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testThePageShowsAnswersAndLinks() {
        let app = launchedOnPage(plan: "active")
        XCTAssertTrue(app.buttons["formAnswers.row.\(XCUIApplication.boardAnswerID)"].waitToExist(timeout: 10))
        app.tapButton("formPage.links")
        XCTAssertTrue(app.element("formLinks.scroll").waitToExist(timeout: 10), "no links")
        XCTAssertEqual(app.buttons.matching(Self.prefix("formLinks.row.")).count, 5)
        app.button(withPrefix: "formLinks.row.").tap()
        XCTAssertTrue(app.element("formLink.status").waitToExist(timeout: 10), "a link did not open its status")
    }

    func testArchivingAsksAndBringingBackReturnsIt() {
        let app = launchedOnPage(plan: "active")
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.archive")
        app.tapButton("forms.archive.confirm")
        XCTAssertTrue(app.element("formPage.archived").waitToExist(timeout: 10), "the page does not say it is archived")
        app.tapButton("formPage.restore")
        XCTAssertTrue(app.buttons["formPage.send"].waitToExist(timeout: 10), "it did not come back")
    }

    func testDuplicatingOpensACopyInTheBuilder() {
        let app = launchedOnPage(plan: "active")
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.duplicate")
        let title = app.element("formBuilder.titleField")
        XCTAssertTrue(title.waitToExist(timeout: 10), "no builder")
        XCTAssertEqual(title.value as? String, "Acompanhamento da pele 2")
        XCTAssertTrue(app.element("formBuilder.copy").exists, "it does not say it is a copy")
    }

    func testOnlyAFormNeverSentIsDeleted() {
        let app = launchedOnPage(plan: "active")
        app.tapButton("formPage.menu")
        XCTAssertTrue(app.buttons["forms.action.archive"].waitToExist(timeout: 5), "no menu")
        XCTAssertFalse(app.buttons["forms.action.delete"].exists, "a sent form can only be archived")
        app.tapButton("forms.action.duplicate")
        app.tapButton("formBuilder.save")
        app.tapButton("formSaved.later")
        let copy = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Acompanhamento da pele 2'")).firstMatch
        XCTAssertTrue(copy.waitToExist(timeout: 10), "the copy's page did not open")
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.delete")
        app.tapButton("forms.delete.confirm")
        XCTAssertTrue(copy.waitToVanish(timeout: 10), "the deleted form is still on screen")
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "it did not go back")
    }

    func testWithoutAPlanThePageReadsAndSendIsLocked() {
        let app = launchedOnPage(plan: "none")
        XCTAssertTrue(app.element("formPage.sendLocked").waitToExist(timeout: 10))
        XCTAssertTrue(app.buttons["formPage.test"].exists, "testing stays open")
        app.tapButton("formPage.send")
        XCTAssertTrue(app.buttons["formsPro.notNow"].waitToExist(timeout: 5), "sending needs the plan")
        app.tapButton("formsPro.notNow")
        XCTAssertTrue(app.buttons["formsPro.notNow"].waitToVanish(timeout: 5), "the Pro sheet stayed")
        app.openBoardAnswer()
    }

    // MARK: - Helpers

    private static func prefix(_ text: String) -> NSPredicate {
        NSPredicate(format: "identifier BEGINSWITH %@", text)
    }

    private func launchedOnPage(plan: String) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiPlan", plan]
        )
        app.openSettingsRow("more.formsRow")
        app.openBoardForm()
        return app
    }
}
