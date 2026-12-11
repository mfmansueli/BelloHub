//
//  ConsentByLinkUITests.swift
//  BelloHubUITests
//

import XCTest

/// Consents by link (D188 G, D191, F6): "Ask for a signature" in Documents' Add sheet opens the send sheet on her
/// consents only; a consent the client signed by link is To review (D231) and Signed until she opens its signed copy
/// as a PDF, then kept; a
/// new consent in Forms is her own words, saved and opened on its page. P3 (D227, D228): the image-use tick needs her
/// words, "Attach a document" asks for a file and adds initials, and a consent's Versions page lists who signed.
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

    func testASignedConsentIsToReviewUntilItsSignedCopyOpens() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiConsentByLink"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        let row = app.buttons["clientRecord.documents.consent.\(signedConsentID)"].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "the signed consent is not listed")
        XCTAssertTrue(row.label.contains("Chemical peel consent"), row.label)
        XCTAssertTrue(row.label.contains("Signed"), "not marked Signed: \(row.label)")
        // No chip on file (#11): the dot on the icon, read as "To see" (D304).
        let said = { (row.value as? String) ?? "" }
        XCTAssertTrue(said().contains("To see"), "not To see before she opens it: \(said())")
        app.scrollUntilHittable(row)
        row.tap()
        XCTAssertTrue(app.element("consentCopy.pdf").waitToExist(timeout: 15), "the signed copy did not open")
        XCTAssertTrue(app.buttons["consentCopy.share"].exists, "the copy cannot be shared")
        app.tapButton("consentCopy.close")
        XCTAssertTrue(app.element("consentCopy.pdf").waitToVanish(timeout: 10), "the copy did not close")
        XCTAssertTrue(
            XCUIElement.poll(timeout: 10) { row.exists && !said().contains("To see") },
            "opening the signed copy did not keep it: \(said())"
        )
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

    func testImageUseNeedsHerWordsAndADocumentAddsInitials() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active"]
        )
        app.openSettingsRow("more.formsRow")
        let newConsent = app.buttons["forms.create.consent"].firstMatch
        XCTAssertTrue(newConsent.waitToExist(timeout: 10) || app.scrollUntilExists(newConsent), "no New consent")
        app.scrollUntilHittable(newConsent)
        newConsent.tap()
        XCTAssertTrue(app.element("consentEditor.titleField").waitToExist(timeout: 10), "no consent editor")
        XCTAssertFalse(app.element("consentEditor.initials").exists, "initials are only for a document")

        app.selectSegment(1, in: "consentEditor.mode")
        let choose = app.buttons["consentEditor.document.choose"].firstMatch
        XCTAssertTrue(choose.waitToExist(timeout: 5), "no Choose a PDF or photo")
        let initials = app.element("consentEditor.initials")
        XCTAssertTrue(initials.waitToExist(timeout: 5) || app.scrollUntilExists(initials), "no initials switch")
        app.selectSegment(0, in: "consentEditor.mode")
        XCTAssertTrue(app.textViews["consentEditor.textField"].waitToExist(timeout: 5), "the words did not come back")

        app.type("UI Photos consent", intoField: "consentEditor.titleField")
        let text = app.textViews["consentEditor.textField"]
        text.tap()
        text.typeText("I agree to the session explained to me.")
        app.dismissKeyboard()
        app.setSwitch("consentEditor.imageUse", on: true)
        app.tapButton("consentEditor.save")
        let issue = app.element("consentEditor.imageUseIssue")
        XCTAssertTrue(issue.waitToExist(timeout: 5) || app.scrollUntilExists(issue), "empty image use not said")
        let field = app.descendants(matching: .any)["consentEditor.imageUseField"].firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 5) || app.scrollUntilExists(field), "no field for her words")
        field.tap()
        field.typeText("Photos of my session on her page.")
        app.dismissKeyboard()
        app.tapButton("consentEditor.save")
        XCTAssertTrue(app.element("consentEditor.list").waitToVanish(timeout: 15), "the editor did not close")
    }

    func testAConsentsVersionsListWhoSigned() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clientWithHealth", "-uiPlan", "active", "-uiConsentByLink"]
        )
        app.openSettingsRow("more.formsRow")
        let row = app.buttons["forms.form.\(consentFormID)"].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "the consent is not in Forms")
        app.scrollUntilHittable(row)
        row.tap()
        let versions = app.buttons["formPage.versions"].firstMatch
        XCTAssertTrue(versions.waitToExist(timeout: 10) || app.scrollUntilExists(versions), "no Versions row")
        app.scrollUntilHittable(versions)
        versions.tap()
        XCTAssertTrue(app.element("consentVersions.version.1").waitToExist(timeout: 10), "no version 1")
        let signer = app.element("consentVersions.signer.\(signedConsentID.lowercased())")
        XCTAssertTrue(signer.waitToExist(timeout: 10), "the client who signed is not listed")
        XCTAssertTrue(signer.label.contains("Signed"), signer.label)
    }
}
