//
//  TreatmentFlowAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the treatment flow (register, listening, organizing, review, form, saved, next session,
/// photos, camera), in several localizations, at the default size and at AX5. Slow, so it runs in the Audit plan and is
/// skipped by UISmoke.
@MainActor
final class TreatmentFlowAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar` narrows the run to some localizations while iterating.
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testFlowAtDefaultSize() throws {
        try auditFlow(largestText: false)
    }

    func testFlowAtLargestSize() throws {
        try auditFlow(largestText: true)
    }

    // MARK: - Walk

    private func auditFlow(largestText: Bool) throws {
        for locale in Self.locales {
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            try auditVoicePath(locale: locale, largestText: largestText, tag: tag)
            try auditManualPath(locale: locale, largestText: largestText, tag: tag)
        }
    }

    private func auditVoicePath(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnTreatmentFlow(voice: true, locale: locale, largestText: largestText)
        let voiceButton = app.buttons["treatmentFlow.register.voiceButton"]
        XCTAssertTrue(voiceButton.waitToExist(timeout: 30), "\(tag) form with voice")
        try audit(app, "\(tag) form with voice")
        app.tapButton("treatmentFlow.register.voiceButton")
        XCTAssertTrue(app.element("treatmentFlow.listening").waitToExist(timeout: 10), "\(tag) listening")
        try audit(app, "\(tag) listening")
        app.tapButton("treatmentFlow.listening.finishButton")
        XCTAssertTrue(app.element("treatmentFlow.review").waitToExist(timeout: 20), "\(tag) review")
        try audit(app, "\(tag) review")
        app.terminate()
    }

    private func auditManualPath(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnTreatmentFlow(locale: locale, largestText: largestText)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30), "\(tag) form")
        try audit(app, "\(tag) form")
        app.swipeUp()
        try audit(app, "\(tag) form, lower half")
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.form.emptyError").waitToExist(timeout: 5), "\(tag) form error")
        try audit(app, "\(tag) form with the error")
        app.swipeDown()
        app.swipeDown()
        // At AX5 in German the button sat half under the form's Save bar, which took the tap.
        app.scrollAboveBottomBar(app.buttons["treatmentFlow.photos.takeButton"])
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15), "\(tag) camera")
        try audit(app, "\(tag) camera")
        app.tapButton("treatmentFlow.camera.captureButton")
        XCTAssertTrue(app.element("treatmentFlow.camera.reviewScreen").waitToExist(timeout: 10), "\(tag) shot")
        try audit(app, "\(tag) review photo")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
        try audit(app, "\(tag) form with a photo and a draft")
        app.typeNotes("Skin a little sensitive.")
        // With the keyboard up (Arabic at AX5) the first tap on Finish only closed it.
        app.dismissKeyboard()
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15), "\(tag) saved")
        try audit(app, "\(tag) saved")
        app.terminate()
    }

    // MARK: - Audit

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`), with the glove
    /// size: the treatment flow and the camera are used with gloves on, so every control answers in 56 pt
    /// (`ReachSize.glove`, accessibility-excellence.md 2.5.5).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        options.reach = .glove
        try app.auditAccessibility(screen, options)
    }
}
