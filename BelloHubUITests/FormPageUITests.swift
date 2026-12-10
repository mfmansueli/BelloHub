//
//  FormPageUITests.swift
//  BelloHubUITests
//

import XCTest

/// A saved form's own page: its answers and links, archiving (at once) and bringing back, duplicating; without a plan
/// it reads and Send says when it comes back.
@MainActor
final class FormPageUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testThePageShowsAnswersAndLinks() {
        let app = launchedOnPage(plan: "active")
        XCTAssertTrue(app.buttons["formAnswers.row.\(XCUIApplication.boardAnswerID)"].waitToExist(timeout: 10))
        app.showFormLinks()
        app.button(withPrefix: "formLinks.row.").tap()
        XCTAssertTrue(app.element("formLink.status").waitToExist(timeout: 10), "a link did not open its status")
    }

    func testFillInHereAsksWhoThenHandsTheIPhoneToTheClient() {
        let app = launchedOnPage(plan: "active")
        app.tapButton("formPage.fillHere")
        XCTAssertTrue(app.element("clientMode.who.note").waitToExist(timeout: 10), "Fill in here did not ask who")
        app.button(withPrefix: "clientPicker.client.").tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
        XCTAssertFalse(app.tabBars.firstMatch.isHittable, "her app is reachable while the client holds the iPhone")
    }

    func testArchivingAtOnceAndBringingBackReturnsIt() {
        let app = launchedOnPage(plan: "active")
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.archive")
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
        duplicate(app, menuIsOpen: true)
        let copy = app.descendants(matching: .any).matching(Self.copy).firstMatch
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.delete")
        app.tapButton("forms.delete.confirm")
        XCTAssertTrue(copy.waitToVanish(timeout: 10), "the deleted form is still on screen")
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "it did not go back")
    }

    func testAFormNeverSentIsDeletedFromTheLibrary() {
        let app = launchedOnPage(plan: "active")
        duplicate(app)
        app.goBack()
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10))
        app.goBack()
        let row = app.buttons.matching(Self.prefix("forms.form.")).matching(Self.copy).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "the copy is not in the library")
        app.scrollUntilHittable(row)
        deleteByHolding(row, in: app)
    }

    func testAnArchivedFormNeverSentIsDeletedFromTheArchive() {
        let app = launchedOnPage(plan: "active")
        duplicate(app)
        app.tapButton("formPage.menu")
        app.tapButton("forms.action.archive")
        XCTAssertTrue(app.element("formPage.archived").waitToExist(timeout: 10), "not archived")
        app.goBack()
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10))
        app.goBack()
        // "Form archived" covers the last rows for a few seconds.
        XCTAssertTrue(app.element("toast.message.done").waitToVanish(timeout: 12), "the notice stayed")
        app.scrollUntilHittable(app.buttons["forms.archivedLink"])
        app.tapButton("forms.archivedLink")
        let row = app.buttons.matching(Self.prefix("forms.archived.")).matching(Self.copy).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "the copy is not in the archive")
        deleteByHolding(row, in: app)
    }

    func testWithoutAPlanThePageReadsAndSendIsLocked() {
        let app = launchedOnPage(plan: "none")
        XCTAssertTrue(app.element("formPage.sendLocked").waitToExist(timeout: 10))
        XCTAssertTrue(app.buttons["formPage.test"].exists, "testing stays open")
        app.tapButton("formPage.send")
        XCTAssertTrue(app.buttons["paywall.closeButton"].waitToExist(timeout: 5), "sending needs the plan")
        app.tapButton("paywall.closeButton")
        XCTAssertTrue(app.buttons["paywall.closeButton"].waitToVanish(timeout: 5), "the Pro sheet stayed")
        app.openBoardAnswer()
    }

    // MARK: - Helpers

    private static let copy = NSPredicate(format: "label BEGINSWITH 'Acompanhamento da pele 2'")

    /// A copy of the board's form, saved and never sent, on its own page.
    private func duplicate(_ app: XCUIApplication, menuIsOpen: Bool = false) {
        if !menuIsOpen { app.tapButton("formPage.menu") }
        app.tapButton("forms.action.duplicate")
        app.tapButton("formBuilder.save")
        app.tapButton("formSaved.later")
        let title = app.descendants(matching: .any).matching(Self.copy).firstMatch
        XCTAssertTrue(title.waitToExist(timeout: 10), "the copy's page did not open")
    }

    private func deleteByHolding(_ row: XCUIElement, in app: XCUIApplication) {
        row.press(forDuration: 1)
        app.tapButton("forms.action.delete")
        app.tapButton("forms.delete.confirm")
        XCTAssertTrue(row.waitToVanish(timeout: 10), "the deleted form is still listed")
    }

    private static func prefix(_ text: String) -> NSPredicate {
        NSPredicate(format: "identifier BEGINSWITH %@", text)
    }

    /// P9 (F6, D251): a consent's page names the services that suggest it.
    func testAConsentPageListsTheServicesThatSuggestIt() {
        let app = XCUIApplication.launchedForUITests(
            arguments: XCUIApplication.boardArguments("plain", ["-uiClientMode", "-uiCareMoments", "-uiPlan", "active"])
        )
        app.openSettingsRow("more.formsRow")
        let consent = app.buttons["forms.form.C0FFEE00-0000-4000-8000-0000000D0001"]
        XCTAssertTrue(consent.waitToExist(timeout: 15) || app.scrollUntilExists(consent), "no consent in Forms")
        consent.tap()
        XCTAssertTrue(app.element("formPage.header").waitToExist(timeout: 10), "no form page")
        let section = app.element("formPage.suggestedIn")
        XCTAssertTrue(section.waitToExist(timeout: 10) || app.scrollUntilExists(section), "no Suggested in services")
        XCTAssertTrue(app.button(withPrefix: "formPage.suggestedIn.").exists, "no service listed")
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
