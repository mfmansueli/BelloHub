//
//  RecordAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the record screens (history with a locked record, the correction sheet, the incident sheet
/// and its saved state, the export sheet and its ready state, the AI settings), in several localizations, at the
/// default size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke.
@MainActor
final class RecordAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar` narrows the run to some localizations while iterating.
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testRecordScreensAtDefaultSize() throws {
        try auditRecords(largestText: false)
    }

    func testRecordScreensAtLargestSize() throws {
        try auditRecords(largestText: true)
    }

    // MARK: - Walk

    private func auditRecords(largestText: Bool) throws {
        for locale in Self.locales {
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            try auditHistory(locale: locale, largestText: largestText, tag: tag)
            try auditSheets(locale: locale, largestText: largestText, tag: tag)
            try auditAISettings(locale: locale, largestText: largestText, tag: tag)
        }
    }

    private func auditHistory(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnRecordHistory(locale: locale, largestText: largestText)
        XCTAssertTrue(app.element("recordHistory.overview").waitToExist(timeout: 30), "\(tag) history")
        try audit(app, "\(tag) history")
        app.swipeUp()
        try audit(app, "\(tag) history, lower half")
        app.swipeUp()
        try audit(app, "\(tag) history, photos")

        app.swipeDown()
        app.swipeDown()
        app.tapRow("recordHistory.change.\(XCUIApplication.lockedRecordID)", expecting: "recordHistory.correction.form")
        try audit(app, "\(tag) correction")
        // Save waits for a change (VISIT-2); with one and no reason, the locked record refuses it.
        app.typeIntoNote(" Cheeks calmer the next day.", identifier: "recordHistory.correction.newValueField")
        app.tapButton("recordHistory.correction.saveButton")
        XCTAssertTrue(app.element("recordHistory.correction.problem").waitToExist(timeout: 5))
        try audit(app, "\(tag) correction refused")
        app.terminate()
    }

    private func auditSheets(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnSeededProfile(locale: locale, largestText: largestText)

        app.chooseRecordMenuItem("clientRecord.menu.incident", expecting: "incident.form")
        try audit(app, "\(tag) incident")
        // Nothing is chosen for her (CLI-05): a symptom and the severity before saving.
        app.selectChip("incident.symptom.redness")
        app.selectSegment(0, in: "incident.severityPicker") // mild
        app.swipeUp()
        try audit(app, "\(tag) incident, lower half")
        app.tapButton("incident.saveButton")
        XCTAssertTrue(app.element("incident.saved").waitToExist(timeout: 10), "\(tag) incident saved")
        try audit(app, "\(tag) incident saved")
        app.tapButton("incident.doneButton")
        XCTAssertTrue(app.element("incident.saved").waitToVanish(timeout: 5))

        app.chooseRecordMenuItem("clientRecord.menu.export", expecting: "exportRecord.form")
        try audit(app, "\(tag) export")
        app.swipeUp()
        try audit(app, "\(tag) export, lower half")
        app.tapButton("exportRecord.exportButton")
        XCTAssertTrue(app.element("exportRecord.ready").waitToExist(timeout: 20), "\(tag) export ready")
        try audit(app, "\(tag) export ready")
        app.tapButton("exportRecord.backButton")
        app.terminate()
    }

    private func auditAISettings(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnAISettings(locale: locale, largestText: largestText)
        XCTAssertTrue(app.element("aiSettings.screen").waitToExist(timeout: 30), "\(tag) AI settings")
        try audit(app, "\(tag) AI settings")
        app.swipeUp()
        try audit(app, "\(tag) AI settings, lower half")
        app.swipeUp()
        try audit(app, "\(tag) AI settings, preferences")
        app.terminate()
    }

    // MARK: - Audit

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
