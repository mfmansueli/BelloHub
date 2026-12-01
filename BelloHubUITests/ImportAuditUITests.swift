//
//  ImportAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the Ready screen and the client import (4.6), opened from the Clients tab: every audit
/// type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`), in the audit localizations, at the default
/// size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke. One launch per localization walks
/// the contacts path (with only two free registrations left, so the limit notice, the blocked rows and the plan offer
/// are on screen) and then the spreadsheet path (mapping, the list with skipped rows, the result).
@MainActor
final class ImportAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testImportAtDefaultSize() throws {
        try auditImport(largestText: false)
    }

    func testImportAtLargestSize() throws {
        try auditImport(largestText: true)
    }

    // MARK: - Walk

    private func auditImport(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText,
                arguments: ["-uiContacts", "four", "-uiSpreadsheet", "clients", "-uiRegisteredClients", "8"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.createAccount()
            app.completeSetup()
            let ready = app.staticTexts["onboarding.ready.title"]
            XCTAssertTrue(ready.waitToExist(timeout: 10), "\(tag) ready")
            try audit(app, "\(tag) ready")

            app.tapButton("onboarding.ready.continueButton")
            app.openClientsTab()
            openImportFromClients(app)
            XCTAssertTrue(app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5), "\(tag) sources")
            try audit(app, "\(tag) sources")

            try auditContactsPath(app, tag: tag)
            try auditSpreadsheetPath(app, tag: tag)
            app.terminate()
        }
    }

    private func auditContactsPath(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("importClients.source.contacts")
        XCTAssertTrue(app.staticTexts["importClients.choose.title"].waitToExist(timeout: 5), "\(tag) choose")
        try audit(app, "\(tag) choose contacts")

        app.tapButton("importClients.importButton")
        XCTAssertTrue(app.staticTexts["importClients.result.title"].waitToExist(timeout: 5), "\(tag) result")
        try audit(app, "\(tag) result with plan offer")

        app.tapButton("importClients.result.viewClientsButton")
        XCTAssertTrue(app.buttons["clients.importButton"].waitToExist(timeout: 5), "\(tag) back to the clients")
        openImportFromClients(app)
        XCTAssertTrue(app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5))
    }

    private func auditSpreadsheetPath(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("importClients.source.spreadsheet")
        XCTAssertTrue(app.staticTexts["importClients.mapping.file"].waitToExist(timeout: 5), "\(tag) mapping")
        try audit(app, "\(tag) mapping")

        app.tapButton("importClients.mapping.continueButton")
        XCTAssertTrue(app.staticTexts["importClients.choose.title"].waitToExist(timeout: 5), "\(tag) choose rows")
        try audit(app, "\(tag) choose rows with skipped entries")

        app.tapButton("importClients.importButton")
        XCTAssertTrue(app.staticTexts["importClients.result.title"].waitToExist(timeout: 5), "\(tag) result 2")
        try audit(app, "\(tag) result of the spreadsheet")
    }

    /// Ready no longer offers Import (ONB-1): the Clients tab does, in the body while the list is empty and in the
    /// bar once it has clients (as `ImportClientsUITests` opens it).
    private func openImportFromClients(_ app: XCUIApplication) {
        let empty = app.buttons["clients.empty.importButton"]
        let identifier = empty.waitToExist(timeout: 5) ? "clients.empty.importButton" : "clients.importButton"
        app.bringIntoView(app.buttons[identifier])
        app.tapButton(identifier)
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
