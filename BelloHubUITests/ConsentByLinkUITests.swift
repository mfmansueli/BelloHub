//
//  ConsentByLinkUITests.swift
//  BelloHubUITests
//

import XCTest

/// Consents by link (D188 G, D191, F6): "Ask for a signature" in Documents' Add sheet opens the send sheet on her
/// consents only; a consent the client signed by link is kept, marked Signed, and opens its signed copy as a PDF; a
/// new consent in Forms is her own words, saved and opened on its page.
@MainActor
final class ConsentByLinkUITests: XCTestCase {
    private let consentFormID = "C0FFEE00-0000-4000-8000-0000000C0001"
    private let signedConsentID = "C0FFEE00-0000-4000-8000-0000000C0002"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAskForASignatureOffersHerConsentsOnly() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiConsentByLink", "-uiPlan", "active"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        app.addDocument("clientRecord.documents.askSignature")
        let consent = app.buttons["formSend.choice.\(consentFormID)"]
        XCTAssertTrue(consent.waitToExist(timeout: 15) || app.scrollUntilExists(consent), "her consent is not offered")
        XCTAssertFalse(app.buttons["formSend.choice.health"].exists, "a signature sheet offered the health form")
    }

    func testBlankInAskForASignatureOpensTheConsentEditorAndComesBackChosen() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiConsentByLink", "-uiPlan", "active"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        app.addDocument("clientRecord.documents.askSignature")
        let blank = app.buttons["formSend.create.blank"]
        XCTAssertTrue(blank.waitToExist(timeout: 15) || app.scrollUntilExists(blank), "no Blank door")
        XCTAssertFalse(app.buttons["formSend.create.template"].exists, "a signature offered the form templates")
        app.scrollUntilHittable(blank)
        blank.tap()
        XCTAssertTrue(app.element("consentEditor.titleField").waitToExist(timeout: 10), "no consent editor")
        XCTAssertFalse(app.element("formBuilder.titleField").exists, "Blank opened the form builder")
        app.type("UI Brow consent", intoField: "consentEditor.titleField")
        let text = app.textViews["consentEditor.textField"]
        XCTAssertTrue(text.waitToExist(timeout: 5), "no field for her words")
        text.tap()
        text.typeText("I agree to the brow session explained to me.")
        app.dismissKeyboard()
        app.tapButton("consentEditor.save")
        XCTAssertTrue(app.element("consentEditor.list").waitToVanish(timeout: 15), "the editor did not close")
        let made = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formSend.choice.' AND label CONTAINS 'UI Brow consent'"
        )).firstMatch
        XCTAssertTrue(made.waitToExist(timeout: 10) || app.scrollUntilExists(made), "the new consent is not offered")
        XCTAssertTrue(made.isSelected, "the new consent comes back chosen")
    }

    func testASignedConsentIsKeptAndOpensItsSignedCopy() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiConsentByLink"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        let row = app.buttons["clientRecord.documents.consent.\(signedConsentID)"].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "the signed consent is not kept")
        XCTAssertTrue(row.label.contains("Chemical peel consent"), row.label)
        XCTAssertTrue(row.label.contains("Signed"), "not marked Signed: \(row.label)")
        app.scrollUntilHittable(row)
        row.tap()
        XCTAssertTrue(app.element("consentCopy.pdf").waitToExist(timeout: 15), "the signed copy did not open")
        XCTAssertTrue(app.buttons["consentCopy.share"].exists, "the copy cannot be shared")
    }

    func testANewConsentIsHerOwnWordsAndOpensItsPage() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active"]
        )
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        let newConsent = app.buttons["forms.create.consent"].firstMatch
        XCTAssertTrue(newConsent.waitToExist(timeout: 10) || app.scrollUntilExists(newConsent), "no New consent")
        app.scrollUntilHittable(newConsent)
        newConsent.tap()
        XCTAssertTrue(app.element("consentEditor.titleField").waitToExist(timeout: 10), "no consent editor")
        app.tapButton("consentEditor.save")
        let issue = app.element("consentEditor.textIssue")
        XCTAssertTrue(issue.waitToExist(timeout: 5) || app.scrollUntilExists(issue), "no words, and nothing said")
        app.type("UI Laser consent", intoField: "consentEditor.titleField")
        let text = app.textViews["consentEditor.textField"]
        XCTAssertTrue(text.waitToExist(timeout: 5), "no field for her words")
        text.tap()
        text.typeText("I agree to the laser session explained to me.")
        app.dismissKeyboard()
        app.tapButton("consentEditor.save")
        XCTAssertTrue(app.element("consentEditor.list").waitToVanish(timeout: 15), "the editor did not close")
        let title = app.staticTexts["UI Laser consent"].firstMatch
        XCTAssertTrue(title.waitToExist(timeout: 15), "the new consent's page did not open")
    }
}
