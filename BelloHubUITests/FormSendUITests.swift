//
//  FormSendUITests.swift
//  BelloHubUITests
//

import XCTest

/// D132: sending a form, from the client's record or from the form's page. Copying is not sharing; turning the link
/// off asks, and stays on the ended link. A link already open for that client is shown instead of a second one.
/// Without a connection the sheet says so and makes no second link. "New form" opens the builder and the form comes
/// back chosen. With a number, the link opens the client's own WhatsApp chat in the same touch (D179), and the sheet
/// closes with no "link ready" screen (D220).
@MainActor
final class FormSendUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testCreateCopyAndTurnOffHealthFormLink() {
        let app = launchedOnChoice(arguments: ["-uiInbox", "fixtures"])
        XCTAssertTrue(app.element("formSend.notice").exists)
        // From the record the sheet is the tick list (D250): one line says the message opens ready in her chat (D264).
        XCTAssertTrue(app.element("formSend.batch.messageNote").exists, "no line about the message before the link")
        app.createFormLink()
        let url = app.staticTexts.matching(NSPredicate(format: "label CONTAINS '/f/'")).firstMatch
        XCTAssertTrue(url.waitToExist(timeout: 10), "the link's address shows in full")
        XCTAssertTrue(app.element("formLink.step.created").exists)

        XCTAssertEqual(
            app.buttons["formLink.copyButton"].label, "Copy message and link", "VoiceOver hears what is copied"
        )
        app.tapButton("formLink.copyButton")
        XCTAssertTrue(app.element("formLink.step.copied").waitToExist(timeout: 10), "copying is its own step")
        XCTAssertFalse(app.element("formLink.step.shared").exists, "copying is not sharing")

        app.askToTurnOffFormLink()
        app.tapButton("formLink.cancelConfirmButton")
        XCTAssertTrue(app.buttons["formLink.sendAnotherButton"].waitToExist(timeout: 10), "the ended link stays shown")
        app.tapButton("formLink.sendAnotherButton")
        XCTAssertTrue(app.element("formSend.choose").waitToExist(timeout: 10))
    }

    func testALinkAlreadyOpenIsShownInsteadOfASecondOne() {
        let app = launchedOnChoice(arguments: ["-uiInbox", "fixtures"])
        app.createFormLink()
        XCTAssertTrue(app.element("formLink.address").waitToExist(timeout: 10), "the address is not on screen")
        let address = app.element("formLink.address").label
        app.tapButton("formSend.closeButton")
        XCTAssertTrue(app.element("formLink.status").waitToVanish(timeout: 5))
        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        app.tapButton("formSend.createLinkButton")
        XCTAssertTrue(app.element("formLink.reusedNotice").waitToExist(timeout: 10), "not said to be the same link")
        XCTAssertEqual(app.element("formLink.address").label, address)
    }

    func testWithANumberTheLinkOpensHerWhatsAppChat() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiInbox", "fixtures"])
        app.openClientsTab()
        let row = app.clientRows.matching(NSPredicate(format: "label CONTAINS 'Camila Rocha'")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row), "no Camila Rocha")
        app.scrollAboveBottomBar(row)
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no record")
        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        XCTAssertTrue(app.buttons["formSend.choice.health"].waitToExist(timeout: 10), "the health form is offered")
        XCTAssertEqual(app.buttons["formSend.createLinkButton"].label, "Open in WhatsApp", "her chat, not a sheet")
        app.tapButton("formSend.createLinkButton")
        // Her chat opened: the sheet closes, with no "link ready" screen (D220).
        XCTAssertTrue(app.element("formSend.choose").waitToVanish(timeout: 15), "the sheet stayed after her chat")
        XCTAssertFalse(app.element("formLink.status").exists, "no link-ready screen")
        XCTAssertFalse(app.otherElements["ActivityListView"].exists, "no share sheet on the way")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].exists, "back on her record")
    }

    func testANewFormMadeFromTheSheetComesBackChosen() {
        let app = launchedOnChoice(arguments: ["-uiPlan", "active"])
        app.openOtherFormChoices()
        app.tapButton("formSend.create.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder")
        app.type("UI Aftercare check", intoField: "formBuilder.titleField")
        app.addFormQuestion()
        app.tapButton("formBuilder.save")
        let made = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formSend.choice.' AND identifier != 'formSend.choice.health'"
        )).firstMatch
        XCTAssertTrue(made.waitToExist(timeout: 10), "the new form is not offered")
        XCTAssertTrue(made.isSelected, "the new form comes back chosen")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToVanish(timeout: 5), "the builder stayed")
    }

    func testFromTheFormSheChoosesTheClient() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiPlan", "active", "-uiInbox", "fixtures"
        ])
        app.openSettingsRow("more.formsRow")
        app.openBoardForm()
        app.tapButton("formPage.send")
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 10), "the client is not asked")
        app.tapButton("clientPicker.client.B0A2D500-0000-4000-8000-000000000001")
        app.expectFormLinkSent()
    }

    func testASwipeDownKeepsTheNoteSheIsWriting() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards"])
        app.openSettingsRow("more.formsRow")
        app.openBoardForm()
        app.showFormLinks()
        let row = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formLinks.row.' AND label CONTAINS 'Marina Costa'"
        )).firstMatch
        app.scrollUntilHittable(row)
        XCTAssertTrue(row.exists, "no answered link")
        row.tap()
        app.tapButton("formLink.openAnswerButton")
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "no answer")
        app.typeIntoNote("Ask about sun", identifier: "formReview.note")

        let top = app.navigationBars.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        top.press(forDuration: 0.1, thenDragTo: top.withOffset(CGVector(dx: 0, dy: 500)))

        XCTAssertFalse(app.element("formReview.header").waitToVanish(timeout: 2), "the sheet went with her note")
        let note = app.noteField("formReview.note")
        app.scrollUntilHittable(note)
        XCTAssertEqual(note.value as? String, "Ask about sun")
    }

    func testWithoutAConnectionNoLinkIsMadeAndTryingAgainIsOffered() {
        let app = launchedOnChoice(arguments: ["-uiInbox", "fixtures", "-uiFormFailure", "offline"])
        app.tapButton("formSend.createLinkButton")
        XCTAssertTrue(app.element("formSend.error").waitToExist(timeout: 10), "the sheet says why")
        XCTAssertFalse(app.element("formLink.status").exists)
        XCTAssertTrue(app.buttons["formSend.createLinkButton"].isEnabled, "she can try again")
        app.tapButton("formSend.closeButton")
        XCTAssertTrue(app.element("formSend.choose").waitToVanish(timeout: 5))
    }

    // MARK: - Helpers

    /// P9 (F8a, D250): from Renata's record, Send ticks what her visit needs (her health form is due, her service
    /// suggests a consent), Other opens the rest, and one press sends them all in one message to her chat.
    func testTheRecordSendTicksWhatTheVisitNeedsAndSendsThemTogether() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en",
            arguments: XCUIApplication.boardArguments(
                "plain", ["-uiClientMode", "-uiCareMoments", "-uiPlan", "active", "-uiInbox", "fixtures"]
            )
        )
        app.openBoardClient("Renata")
        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.batch")
        let health = app.buttons["formSend.choice.health"]
        XCTAssertTrue(health.waitToExist(timeout: 10), "the health form is not offered")
        let consent = app.buttons["formSend.choice.C0FFEE00-0000-4000-8000-0000000D0001"]
        XCTAssertTrue(consent.waitToExist(timeout: 10), "the service's consent is not offered")
        XCTAssertTrue(health.isSelected, "the due health form does not start ticked")
        XCTAssertTrue(consent.isSelected, "the suggested consent does not start ticked")
        XCTAssertTrue(consent.label.contains("Suggested"), consent.label)
        // D264: one line says the message opens ready in her chat; no bubble between the list and Send.
        XCTAssertTrue(app.element("formSend.batch.messageNote").exists, "no line about the message")
        XCTAssertFalse(app.element("formSend.message").exists, "the message bubble is back")
        app.tapButton("formSend.batch.other")
        XCTAssertTrue(app.buttons["formSend.create.blank"].waitToExist(timeout: 5) || app.scrollUntilExists(
            app.buttons["formSend.create.blank"]
        ), "Other does not open the whole list")
        XCTAssertFalse(app.buttons["formSend.batch.other"].exists, "Other stays after opening the rest")
        XCTAssertTrue(health.isSelected && consent.isSelected, "opening the rest changed the ticks")
        app.tapButton("formSend.createLinkButton")
        app.expectFormLinkSent()
    }

    private func launchedOnChoice(arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: arguments)
        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        XCTAssertTrue(app.buttons["formSend.choice.health"].waitToExist(timeout: 10), "the health form is offered")
        return app
    }
}
