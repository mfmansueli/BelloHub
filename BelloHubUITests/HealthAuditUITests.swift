//
//  HealthAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the client's papers (Documents and its sheets: a health form or consent record, and the patch
/// test), the health form answer page (D173) and the form settings (6.14), in several localizations, at the default
/// size and at AX5. Slow, so it
/// runs in the Audit plan and
/// is skipped by UISmoke. Every audit type but pixel contrast, which unit tests measure (CLAUDE.md section 5).
@MainActor
final class HealthAuditUITests: XCTestCase {
    /// `AUDIT_LOCALES=en,ar` narrows the run to some localizations while iterating.
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales
    /// `HealthFormUITestSeeding.minorFormID`.
    private static let minorFormID = "C0FFEE00-0000-4000-8000-00000000B002"

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testHealthAtDefaultSize() throws {
        try auditHealth(largestText: false)
    }

    func testHealthAtLargestSize() throws {
        try auditHealth(largestText: true)
    }

    func testFormTemplatesAtDefaultSize() throws {
        try auditFormTemplates(largestText: false)
    }

    func testFormTemplatesAtLargestSize() throws {
        try auditFormTemplates(largestText: true)
    }

    // MARK: - Walks

    private func auditHealth(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnHealth(
                locale: locale, largestText: largestText, extraArguments: ["-uiHealthForms"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            let minor = app.buttons["clientRecord.documents.form.\(Self.minorFormID)"]
            XCTAssertTrue(minor.waitToExist(timeout: 20), "\(tag) documents")
            try audit(app, "\(tag) documents")

            // The answer page of a form for someone under 18, and the guardian's consent it opens (D173).
            app.scrollUntilHittable(minor)
            minor.tap()
            XCTAssertTrue(app.element("healthAnswer.minor").waitToExist(timeout: 15), "\(tag) answer page")
            try audit(app, "\(tag) answer page")
            app.tapButton("healthAnswer.minor.recordConsent")
            XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15), "\(tag) guardian sheet")
            try audit(app, "\(tag) guardian consent sheet")
            app.tapButton("consent.cancelButton")
            XCTAssertTrue(app.buttons["consent.saveButton"].waitToVanish(timeout: 10), "\(tag) guardian sheet closed")
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(minor.waitToExist(timeout: 15), "\(tag) back on documents")

            app.addDocument("clientRecord.documents.addConsent")
            XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15), "\(tag) consent sheet")
            try audit(app, "\(tag) consent sheet")
            app.setSwitch("consent.signedToggle", on: false)
            try audit(app, "\(tag) consent sheet, not signed")
            app.tapButton("consent.saveButton")
            try walkSavedConsent(app, tag: tag)

            app.addDocument("clientRecord.documents.recordPatchTest")
            XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15), "\(tag) patch sheet")
            try audit(app, "\(tag) patch test")
            app.typeIntoField("Calming serum", identifier: "patch.productField")
            app.dismissKeyboard()
            app.chooseSegment("patch.resultPicker", index: 1) // no reaction
            app.tapButton("patch.saveButton")
            XCTAssertTrue(app.buttons["patch.saveButton"].waitToVanish(timeout: 15), "\(tag) patch sheet did not save")
            let patch = app.element(withPrefix: "clientRecord.documents.patchTest.")
            // At AX5 the list keeps only the rows near the screen, and the new row can sit above where the consent
            // left the list (de and hi, 2026-12-06): look down, then from the top.
            let found = patch.waitToExist(timeout: 10) || app.scrollUntilExists(patch, limit: 12) || {
                app.scrollToTop(limit: 12)
                return app.scrollUntilExists(patch)
            }()
            XCTAssertTrue(found, "\(tag) patch row")
            try audit(app, "\(tag) patch log")
            app.terminate()
        }
    }

    private func auditFormTemplates(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnFormTemplates(locale: locale, largestText: largestText)
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.buttons["formTemplates.saveButton"].waitToExist(timeout: 20), "\(tag) settings")
            try audit(app, "\(tag) form settings")
            app.terminate()
        }
    }

    /// The saved consent: its row, its read-only page (A23d), and Edit with More open, so the audit covers Delete too
    /// (D130, F4).
    private func walkSavedConsent(_ app: XCUIApplication, tag: String) throws {
        let consent = app.button(withPrefix: "clientRecord.documents.consent.")
        // At AX5 the list only has the rows near the screen in its tree.
        XCTAssertTrue(consent.waitToExist(timeout: 20) || app.scrollUntilExists(consent), "\(tag) consent row")
        app.bringIntoView(consent)
        try audit(app, "\(tag) consents")
        consent.tap()
        XCTAssertTrue(app.buttons["documentDetail.edit"].waitToExist(timeout: 10), "\(tag) consent page")
        try audit(app, "\(tag) consent page")
        app.tapButton("documentDetail.edit")
        XCTAssertTrue(app.openConsentMore(), "\(tag) consent edit")
        try audit(app, "\(tag) consent edit")
        app.closeConsentFromBelow()
    }

    // MARK: - Audit

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`). Also left: the
    /// title of a sheet, which wraps in the space left by the close button and grows with the text size; a long single
    /// word ("Anamnesebogen") is reported at the default size although it fits on one line.
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        options.exceptions.clipped = ["sheetHeader."]
        try app.auditAccessibility(screen, options)
    }
}
