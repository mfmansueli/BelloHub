//
//  MoreAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of More, the tag list and its sheet, the record fields and the field sheet (in its pick-from-
/// options form), in several localizations, at the default size and at AX5. Slow, so it runs in the Audit plan and is
/// skipped by UISmoke. Exit criterion of stage S4: no clipped text and every element described, in `ar` and `hi` too.
@MainActor
final class MoreAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testMoreScreensAtDefaultSize() throws {
        try auditMoreScreens(largestText: false)
    }

    func testMoreScreensAtLargestSize() throws {
        try auditMoreScreens(largestText: true)
    }

    // MARK: - Walk

    private func auditMoreScreens(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "\(tag) home")
            app.tab(4).tap()
            XCTAssertTrue(app.buttons["more.tagsRow"].waitToExist(timeout: 5), "\(tag) more")
            try audit(app, "\(tag) more")

            try walkTags(app, tag: tag)
            app.navigationBars.buttons.element(boundBy: 0).tap()
            try walkRecordFields(app, tag: tag)
            app.terminate()
        }
    }

    private func walkTags(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.tagsRow")
        XCTAssertTrue(scrollTo(app.buttons["tags.newButton"], in: app), "\(tag) tags")
        try audit(app, "\(tag) tags")

        // At AX5 in Arabic the last row came to rest under the tab bar, half off the screen, where it has no point to
        // tap (AUD-1 run 2026-11-27): bring it up into the screen first.
        app.bringIntoView(app.buttons["tags.newButton"])
        app.tapButton("tags.newButton")
        XCTAssertTrue(app.textFields["tagEditor.nameField"].waitToExist(timeout: 5), "\(tag) tag sheet")
        try audit(app, "\(tag) tag sheet")
        // "Regular" is one of the tags the seed saves (it always uses the English catalog), so the name is taken and
        // the sheet shows its error.
        app.type("Regular", intoField: "tagEditor.nameField")
        try audit(app, "\(tag) tag sheet with an error")
        app.tapButton("tagEditor.cancelButton")
        // She typed a name: Cancel asks before dropping it (S64).
        app.tapButton("tagEditor.discardButton")
    }

    private func walkRecordFields(_ app: XCUIApplication, tag: String) throws {
        // Coming back from the tags the list is where it was left, and at AX5 this row is above the screen: a tap on
        // an element outside it does not scroll to it here, so bring it back first.
        let row = app.buttons["more.recordFieldsRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5), "\(tag) record fields row")
        var drags = 0
        // The frame, not `isHittable`: XCUITest reports a row scrolled off the top of a list as hittable.
        let screenHeight = app.windows.firstMatch.frame.height
        while !(row.frame.minY > screenHeight * 0.15 && row.frame.maxY < screenHeight * 0.85), drags < 24 {
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            from.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55)))
            drags += 1
        }
        row.tap()
        XCTAssertTrue(app.navigationBars.firstMatch.waitToExist(timeout: 5), "\(tag) record fields")
        try audit(app, "\(tag) record fields")
        // Any element type: at AX5 the list may expose this row as a cell, not as a button.
        let addField = app.element("recordTemplate.addClientFieldButton")
        XCTAssertTrue(scrollTo(addField, in: app), "\(tag) add field row")
        try audit(app, "\(tag) record fields, scrolled")
        // The audit re-lays the lazy list out at AX5 and the row can leave the tree (S12 Full run): find it again.
        if !addField.waitToExist(timeout: 2) {
            let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
            let lower = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            for _ in 0..<8 where !addField.waitToExist(timeout: 1) {
                top.press(forDuration: 0.05, thenDragTo: lower)
            }
            if !addField.exists { _ = scrollTo(addField, in: app) }
        }

        addField.tap()
        let nameField = app.textFields["fieldEditor.nameField"]
        if !nameField.waitToExist(timeout: 5) {
            // In Arabic at AX5 the tap once found the screen unchanged (Full run 2026-11-27): the audit's re-layout
            // was still moving the lazy list. Bring the row back and tap it once more.
            _ = scrollTo(addField, in: app)
            if addField.exists { addField.tap() }
        }
        XCTAssertTrue(nameField.waitToExist(timeout: 5), "\(tag) field sheet")
        try audit(app, "\(tag) field sheet")
        // "Pick one" (the answer types are chips since RECORD-2, not a menu): its answers list appears.
        let choice = app.buttons["fieldEditor.kind.choice"]
        if !choice.isHittable { _ = scrollTo(choice, in: app) }
        choice.tap()
        // The options are rows of the list: at AX5 they start below the screen, where the list has not built them yet.
        XCTAssertTrue(scrollTo(app.element("fieldEditor.answers.addButton"), in: app), "\(tag) options")
        try audit(app, "\(tag) field sheet, options")
        app.tapButton("fieldEditor.cancelButton")
    }

    /// Scrolls up the list until `element` exists: a list builds only the rows near the screen, and at AX5 the row the
    /// test wants can be several screens down.
    private func scrollTo(_ element: XCUIElement, in app: XCUIApplication, limit: Int = 24) -> Bool {
        // A short drag, not a swipe: at AX5 a swipe moves past a row that is only a few lines tall, and a list that
        // recycles its rows then never has it on screen between two looks (seen with the add-field row in pt-BR).
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        var drags = 0
        while !element.waitToExist(timeout: 1.5), drags < limit {
            start.press(forDuration: 0.05, thenDragTo: end)
            drags += 1
        }
        return element.exists
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
