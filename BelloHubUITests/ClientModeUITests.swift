//
//  ClientModeUITests.swift
//  BelloHubUITests
//

import XCTest

/// Client mode (P4, D240, D241): her iPhone in the client's hands. A consent signed from Documents goes word, tick,
/// name, the signature on its own landscape screen, the selfie, Sign, and Hand back with her Face ID, and is kept as
/// signed here; a form goes one question at a time; two minutes idle lock it (shortened with `-uiClientModeIdle`); a
/// Face ID that fails keeps the client's screen. Rotation is not real in a test: the signature screen says what it
/// asked for (`clientMode.debug.orientation`).
@MainActor
final class ClientModeUITests: XCTestCase {
    private let consentFormID = "C0FFEE00-0000-4000-8000-0000000D0001"
    private let formID = "C0FFEE00-0000-4000-8000-0000000D0002"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAConsentSignedHereIsKeptAfterHandBack() {
        let app = launchedInClientMode(consent: true)
        XCTAssertTrue(app.element("clientMode.header").label.contains("Ana"), "the header does not name her")
        XCTAssertFalse(app.buttons["clientMode.sign"].isEnabled, "Sign is on before anything is done")
        XCTAssertTrue(app.element("clientMode.missing").exists, "nothing says what is missing")
        agree(app)
        app.type("Ana Costa", intoField: "clientMode.name")
        app.dismissKeyboard()
        sign(app)
        XCTAssertTrue(app.element("clientMode.selfie.title").waitToExist(timeout: 10), "no selfie step after Done")
        app.tapButton("clientMode.selfie.take")
        XCTAssertTrue(app.element("clientMode.selfie.thumbnail").waitToExist(timeout: 15), "the selfie is not shown")
        XCTAssertTrue(app.element("clientMode.signature.thumbnail").exists, "the signature is not shown")
        let signButton = app.buttons["clientMode.sign"]
        if !signButton.waitToBeHittable(timeout: 5) { app.scrollUntilHittable(signButton) }
        XCTAssertTrue(signButton.isEnabled, "Sign is still off with everything done")
        signButton.tap()
        XCTAssertTrue(app.element("clientMode.done").waitToExist(timeout: 15), "no All set")
        app.tapButton("clientMode.done.handBack")
        XCTAssertTrue(app.element("clientMode").waitToVanish(timeout: 15), "Hand back did not close client mode")
        let kept = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'clientRecord.documents.consent.' AND label CONTAINS 'Microneedling'"
        )).firstMatch
        XCTAssertTrue(kept.waitToExist(timeout: 15) || app.scrollUntilExists(kept), "the consent is not kept")
    }

    func testAFormIsFilledOneQuestionAtATime() {
        let app = launchedInClientMode(consent: false)
        XCTAssertTrue(app.element("clientMode.position").label.contains("1"), app.element("clientMode.position").label)
        app.tapButton("clientMode.continue")
        XCTAssertTrue(app.element("clientMode.problem").waitToExist(timeout: 5), "a required question let it go on")
        app.tapButton("clientMode.option.1")
        app.tapButton("clientMode.continue")
        XCTAssertTrue(app.element("clientMode.text").waitToExist(timeout: 5), "no second question")
        app.tapButton("clientMode.continue")
        app.type("Ana Costa", intoField: "clientMode.signature.name")
        app.dismissKeyboard()
        sign(app)
        XCTAssertTrue(app.element("clientMode.signature.thumbnail").waitToExist(timeout: 10), "no signature shown")
        app.tapButton("clientMode.finish")
        XCTAssertTrue(app.element("clientMode.done").waitToExist(timeout: 15), "no All set after the last question")
        app.tapButton("clientMode.done.handBack")
        XCTAssertTrue(app.element("clientMode").waitToVanish(timeout: 15), "Hand back did not close client mode")
    }

    func testIdleLocksAndHerFaceIDContinuesWhereItWas() {
        let app = launchedInClientMode(consent: true, extraArguments: ["-uiClientModeIdle", "8"])
        app.type("Ana Costa", intoField: "clientMode.name")
        app.dismissKeyboard()
        XCTAssertTrue(app.element("clientMode.locked").waitToExist(timeout: 15), "it did not lock when idle")
        app.tapButton("clientMode.locked.continue")
        XCTAssertTrue(app.element("clientMode.locked").waitToVanish(timeout: 10), "her Face ID did not open it")
        XCTAssertEqual(app.textFields["clientMode.name"].value as? String, "Ana Costa", "what was typed is gone")
    }

    /// `successOnce`: the launch opens the app; every later prompt, Hand back's, is dismissed.
    func testHandBackStaysWhenHerFaceIDFails() {
        let app = launchedInClientMode(consent: true, extraArguments: ["-uiBiometrics", "successOnce"])
        app.tapButton("clientMode.handBack")
        app.tapButton("clientMode.handBack.confirm")
        XCTAssertFalse(app.element("clientMode").waitToVanish(timeout: 3), "it closed without her Face ID")
        XCTAssertTrue(app.element("clientMode.header").exists, "the client's screen is gone")
    }

    // MARK: - Helpers

    /// Ana Costa's Documents, then "Sign a consent" or "Fill in a form" on her iPhone and the seeded one.
    private func launchedInClientMode(consent: Bool, extraArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication.launchedOnHealth(
            extraArguments: ["-uiClientMode", "-uiPlan", "active", "-uiCamera", "scripted"] + extraArguments
        )
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        app.addDocument(consent ? "clientRecord.documents.signConsent" : "clientRecord.documents.fillForm")
        let choice = app.buttons["clientMode.choose.\(consent ? consentFormID : formID)"]
        XCTAssertTrue(choice.waitToExist(timeout: 15) || app.scrollUntilExists(choice), "it is not offered")
        choice.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
        return app
    }

    private func agree(_ app: XCUIApplication) {
        let tick = app.switches["clientMode.agree"].firstMatch
        XCTAssertTrue(tick.waitToExist(timeout: 5) || app.scrollUntilExists(tick), "no I agree")
        app.scrollUntilHittable(tick)
        tick.tap()
    }

    /// Opens the signature's own screen, checks it asked for landscape, draws a line and taps Done.
    private func sign(_ app: XCUIApplication) {
        let open = app.buttons["clientMode.signature.open"].firstMatch
        XCTAssertTrue(open.waitToExist(timeout: 5) || app.scrollUntilExists(open), "no Signature row")
        app.scrollUntilHittable(open)
        open.tap()
        let pad = app.element("clientMode.signature.pad")
        XCTAssertTrue(pad.waitToExist(timeout: 10), "the signature screen did not open")
        XCTAssertEqual(app.element("clientMode.debug.orientation").label, "landscape", "it did not ask for landscape")
        XCTAssertFalse(app.buttons["clientMode.signature.done"].isEnabled, "Done is on with an empty pad")
        let start = pad.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: pad.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.4)))
        app.tapButton("clientMode.signature.done")
        XCTAssertTrue(pad.waitToVanish(timeout: 10), "Done did not close the signature")
    }
}
