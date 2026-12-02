//
//  ClientsAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the Clients screens (list, empty state, profile, new client, edit, knowledge, merge), in
/// several localizations, at the default size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke.
/// Exit criterion of stage S4: each screen renders without clipped text and with spoken descriptions in `ar` and `hi`
/// and at the largest text size.
@MainActor
final class ClientsAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testClientsAtDefaultSize() throws {
        try auditClients(largestText: false)
    }

    func testClientsAtLargestSize() throws {
        try auditClients(largestText: true)
    }

    func testEmptyList() throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded"])
            app.openClientsTab()
            XCTAssertTrue(app.element("clients.empty").waitToExist(timeout: 10), "\(locale) empty")
            try audit(app, "\(locale) empty list")
            app.terminate()
        }
    }

    // MARK: - Walk

    private func auditClients(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText, arguments: ["-uiSeed", "clients"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.openClientsTab()
            // At AX5 the large title, the search field, the filters and the win-back strip fill the first screen, and a
            // lazy list does not build rows below it: scroll until the first client is built.
            var scrolls = 0
            while !app.clientRows.firstMatch.waitToExist(timeout: 3), scrolls < 3 {
                app.swipeUp()
                scrolls += 1
            }
            XCTAssertTrue(app.clientRows.firstMatch.exists, "\(tag) list")
            try audit(app, "\(tag) list")
            for _ in 0..<scrolls { app.swipeDown() }

            try auditNewClient(app, tag: tag)
            try auditProfile(app, tag: tag)
            app.terminate()
        }
    }

    private func auditNewClient(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("clients.addButton")
        XCTAssertTrue(app.textFields["newClient.nameField"].waitToExist(timeout: 5), "\(tag) new client")
        try audit(app, "\(tag) new client")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.element("newClient.nameField").waitToExist(timeout: 5))
        try audit(app, "\(tag) new client with the name missing")
        app.tapButton("newClient.cancelButton")
        XCTAssertTrue(app.waitForClientRow(), "\(tag) back on the list")
    }

    private func auditProfile(_ app: XCUIApplication, tag: String) throws {
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5), "\(tag) profile")
        try audit(app, "\(tag) profile")
        app.swipeUp()
        try audit(app, "\(tag) profile, lower half")
        app.swipeUp()
        try audit(app, "\(tag) profile, timeline")
        for (offset, name) in ["photos", "information", "documents"].enumerated() {
            app.swipeDown()
            app.swipeDown()
            app.showRecordSection(offset + 1)
            try audit(app, "\(tag) record \(name)")
            app.swipeUp()
            try audit(app, "\(tag) record \(name), lower half")
        }
        app.swipeDown()
        app.swipeDown()
        app.showRecordSection(0)

        app.tapButton("clientProfile.editAction")
        XCTAssertTrue(app.textFields["clientEdit.nameField"].waitToExist(timeout: 5), "\(tag) edit")
        try audit(app, "\(tag) edit")
        app.swipeUp()
        try audit(app, "\(tag) edit, lower half")
        app.tapButton("clientEdit.mergeRow")
        XCTAssertTrue(app.element("clientMerge.list").waitToExist(timeout: 5), "\(tag) merge")
        try audit(app, "\(tag) merge")
        app.tapButton("clientMerge.cancelButton")
        app.tapButton("clientEdit.cancelButton")

        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))
        app.showRecordSection(2)
        app.tapRow("clientProfile.knowledgeEditButton", expecting: "clientKnowledge.lists")
        try audit(app, "\(tag) knowledge")
    }

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`). Also left, each
    /// checked by eye: tag chips, which wrap their text and grow (132 pt wide at the default size, 324 pt at AX5 for
    /// the same words), and the record's Details values (phone, e-mail, dates), which wrap at the default size and
    /// stack under their label at accessibility sizes (`ClientInfoSection.row`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        options.exceptions.clipped = [".tag.", "clientRecord.info.value"]
        // The record's section switch is the system's segments at the standard sizes and the app's own growing row at
        // the accessibility ones (`SegmentedChoiceForm`). While the audit enlarges the text in place one gives way to
        // the other, so it reports a word that is already gone, another one each run (Histórico, then Fotos, pt-BR,
        // 2026-12-02). The row at the large sizes is measured by its snapshots and by the AX5 audit.
        let switchRow = app.element("clientRecord.sections")
        let switchFrame = switchRow.exists ? switchRow.frame.insetBy(dx: -8, dy: -8) : .null
        options.exceptions.custom = { kind, element in
            kind == .dynamicType && switchFrame.contains(CGPoint(x: element.frame.midX, y: element.frame.midY))
        }
        try app.auditAccessibility(screen, options)
    }
}
