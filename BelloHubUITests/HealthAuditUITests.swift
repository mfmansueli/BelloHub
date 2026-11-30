//
//  HealthAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the health screen (4.5 and its sheets: a health form or consent record, and the patch
/// test) and the form settings (6.14), in several localizations, at the default size and at AX5. Slow, so it
/// runs in the Audit plan and
/// is skipped by UISmoke. Every audit type but pixel contrast, which unit tests measure (CLAUDE.md section 5).
@MainActor
final class HealthAuditUITests: XCTestCase {
    /// `AUDIT_LOCALES=en,ar` narrows the run to some localizations while iterating.
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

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
            let app = XCUIApplication.launchedOnHealth(locale: locale, largestText: largestText)
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.buttons["health.addFormButton"].waitToExist(timeout: 20), "\(tag) empty")
            try audit(app, "\(tag) empty")

            app.tapButton("health.addFormButton")
            XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15), "\(tag) form sheet")
            try audit(app, "\(tag) health form sheet")
            app.tapButton("consent.saveButton")
            XCTAssertTrue(app.button(withPrefix: "health.forms.").waitToExist(timeout: 20), "\(tag) form row")
            try audit(app, "\(tag) health forms")

            app.tapButton("health.addConsentButton")
            XCTAssertTrue(app.buttons["consent.saveButton"].waitToExist(timeout: 15), "\(tag) consent sheet")
            try audit(app, "\(tag) consent sheet")
            app.setSwitch("consent.signedToggle", on: false)
            try audit(app, "\(tag) consent sheet, not signed")
            app.tapButton("consent.saveButton")
            let consent = app.button(withPrefix: "health.consent.")
            // At AX5 in Arabic the new health form row pushes the consents below the fold, and the list only has
            // the rows near the screen in its tree.
            XCTAssertTrue(consent.waitToExist(timeout: 20) || app.scrollUntilExists(consent), "\(tag) consent row")
            app.bringIntoView(consent)
            try audit(app, "\(tag) consents")
            consent.tap()
            XCTAssertTrue(app.buttons["consent.deleteButton"].waitToExist(timeout: 15), "\(tag) consent edit")
            try audit(app, "\(tag) consent edit")
            app.tapButton("consent.closeButton")

            // At the largest size the consents push the patch-test button below the screen, where it has no frame.
            app.scrollUntilHittable(app.buttons["health.recordPatchTestButton"])
            app.tapButton("health.recordPatchTestButton")
            XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15), "\(tag) patch sheet")
            try audit(app, "\(tag) patch test")
            app.typeIntoField("Calming serum", identifier: "patch.productField")
            app.dismissKeyboard()
            app.chooseSegment("patch.resultPicker", index: 0) // no reaction
            app.tapButton("patch.saveButton")
            XCTAssertTrue(app.element(withPrefix: "health.patchTest.").waitToExist(timeout: 20))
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

    // MARK: - Audit

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`). Also left: the
    /// title of a sheet, which wraps in the space left by the close button and grows with the text size; a long single
    /// word ("Gesundheitsfragebogen") is reported at the default size although it fits on one line.
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        options.exceptions.clipped = ["sheetHeader."]
        try app.auditAccessibility(screen, options)
    }
}
