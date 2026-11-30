//
//  FormSendUITests.swift
//  BelloHubUITests
//

import XCTest

/// D132: "Send form" from the client's record. The health form is free; creating its link shows the address, Copy
/// counts as sharing, and Cancel link asks first, then goes back to the list. Without her booking page on the server
/// the link is not made and the sheet says why. With a plan, "Create new form" opens FORMS-A's builder and the saved
/// form comes back chosen.
@MainActor
final class FormSendUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testCreateCopyAndCancelHealthFormLink() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiInbox", "fixtures"])

        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        XCTAssertTrue(app.buttons["formSend.choice.health"].waitToExist(timeout: 10), "the health form is offered")
        XCTAssertTrue(app.element("formSend.notice").exists)
        app.tapButton("formSend.createLinkButton")

        XCTAssertTrue(app.element("formLink.status").waitToExist(timeout: 15))
        let url = app.staticTexts.matching(NSPredicate(format: "label CONTAINS '/f/'")).firstMatch
        XCTAssertTrue(url.waitToExist(timeout: 10), "the link's address shows in full")
        XCTAssertTrue(app.element("formLink.step.created").exists)
        XCTAssertTrue(app.element("formLink.step.waiting").exists)

        app.tapButton("formLink.copyButton")
        XCTAssertTrue(app.element("formLink.step.shared").waitToExist(timeout: 10), "copying it counts as sharing")

        app.tapButton("formLink.cancelButton")
        app.tapButton("formLink.cancelConfirmButton")
        XCTAssertTrue(app.element("formSend.choose").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("formLink.status").waitToVanish(timeout: 5))
    }

    func testANewFormMadeFromTheSheetComesBackChosen() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiPlan", "active"])

        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        app.tapButton("formSend.createForm")
        app.tapButton("formsNew.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.type("UI Aftercare check", intoField: "formBuilder.titleField")
        app.tapButton("formBuilder.addQuestion")
        XCTAssertTrue(app.element("formQuestion.textField").waitToExist(timeout: 5), "no question editor")
        app.type("How does your skin feel today?", intoField: "formQuestion.textField")
        app.type("Calm", intoField: "formQuestion.answer.1")
        app.type("Tight", intoField: "formQuestion.answer.2")
        app.tapButton("formQuestion.save")
        app.tapButton("formBuilder.save")

        let made = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formSend.choice.' AND identifier != 'formSend.choice.health'"
        )).firstMatch
        XCTAssertTrue(made.waitToExist(timeout: 10), "the new form is not offered")
        XCTAssertTrue(made.isSelected, "the new form comes back chosen")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToVanish(timeout: 5), "the builder stayed")
    }

    func testWithoutTheServerTheLinkIsNotMade() {
        let app = XCUIApplication.launchedOnSeededProfile()

        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        XCTAssertTrue(app.buttons["formSend.choice.health"].waitToExist(timeout: 10))
        app.tapButton("formSend.createLinkButton")

        XCTAssertTrue(app.element("formSend.error").waitToExist(timeout: 10), "the sheet says why")
        XCTAssertFalse(app.element("formLink.status").exists)
        app.tapButton("formSend.closeButton")
        XCTAssertTrue(app.element("formSend.choose").waitToVanish(timeout: 5))
    }
}
