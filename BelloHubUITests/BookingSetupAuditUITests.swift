//
//  BookingSetupAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the booking setup screens (Availability and its sheets, the booking page with its pause
/// sheet, the share link, the two policies and the quick replies with their editor), in several localizations, at the
/// default size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke. Exit criterion of stage S5:
/// no clipped text and every element described, in `ar` and `hi` too.
@MainActor
final class BookingSetupAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testAvailabilityAtDefaultSize() throws {
        try audit(largestText: false) { app, tag in try self.walkAvailability(app, tag: tag) }
    }

    func testAvailabilityAtLargestSize() throws {
        try audit(largestText: true) { app, tag in try self.walkAvailability(app, tag: tag) }
    }

    func testBookingPageAtDefaultSize() throws {
        try audit(largestText: false) { app, tag in try self.walkBookingPage(app, tag: tag) }
    }

    func testBookingPageAtLargestSize() throws {
        try audit(largestText: true) { app, tag in try self.walkBookingPage(app, tag: tag) }
    }

    func testPoliciesAndQuickRepliesAtDefaultSize() throws {
        try audit(largestText: false) { app, tag in try self.walkPoliciesAndReplies(app, tag: tag) }
    }

    func testPoliciesAndQuickRepliesAtLargestSize() throws {
        try audit(largestText: true) { app, tag in try self.walkPoliciesAndReplies(app, tag: tag) }
    }

    /// The states S8 adds (preview with Go online, online, paused online, the failure notice without a server, Stop):
    /// against the fake server in `en` and `ar`, the two directions.
    func testPublishStatesAtDefaultSize() throws {
        try audit(largestText: false, locales: ["en", "ar"], online: true) { app, tag in
            try self.walkPublishStates(app, tag: tag)
        }
    }

    func testPublishFailureAtDefaultSize() throws {
        try audit(largestText: false, locales: ["en", "ar"]) { app, tag in try self.walkPublishFailure(app, tag: tag) }
    }

    // MARK: - Walks

    private func audit(
        largestText: Bool, locales: [String]? = nil, online: Bool = false,
        walk: (XCUIApplication, String) throws -> Void
    ) throws {
        for locale in locales ?? Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText,
                arguments: ["-uiSeed", "onboarded"] + (online ? ["-uiOnline", "fake"] : [])
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "\(tag) home")
            app.tab(4).tap()
            XCTAssertTrue(app.buttons["more.bookingPageRow"].waitToExist(timeout: 5), "\(tag) more")
            try walk(app, tag)
            app.terminate()
        }
    }

    /// Scrolls down to a row of the availability list, and from the top when the list came back scrolled past it.
    private func findRow(_ row: XCUIElement, in app: XCUIApplication) {
        if !app.scrollUntilExists(row) {
            app.scrollToTop(limit: 16)
            _ = app.scrollUntilExists(row, limit: 40)
        }
    }

    private func walkAvailability(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.availabilityRow")
        XCTAssertTrue(app.element("availability.starterNotice").waitToExist(timeout: 8), "\(tag) hours")
        try audit(app, "\(tag) availability")
        // Down the list in one direction: the hours sheet, then the break sheet, then the days-off sheet.
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.day.3"]), "\(tag) Tuesday")
        app.tapButton("availability.day.3")
        XCTAssertTrue(app.buttons["availability.hoursSheet.saveButton"].waitToExist(timeout: 5), "\(tag) hours")
        try audit(app, "\(tag) hours sheet")
        app.tapButton("availability.hoursSheet.addButton")
        try audit(app, "\(tag) hours sheet with two stretches")
        app.tapButton("availability.hoursSheet.cancelButton")

        // At the largest size the list once came back from the sheet scrolled to its end with the rows not yet
        // rebuilt, so the downward search found nothing; from the top it does.
        let addBreak = app.buttons["availability.addBreakButton"]
        findRow(addBreak, in: app)
        XCTAssertTrue(addBreak.exists, "\(tag) add break row")
        try audit(app, "\(tag) availability, scrolled")
        // The audit re-lays the lazy list out at AX5 and the row can leave the tree (S12 Full run, fourth language):
        // find it again before the tap.
        if !addBreak.waitToExist(timeout: 2) { findRow(addBreak, in: app) }
        app.tapButton("availability.addBreakButton")
        XCTAssertTrue(app.textFields["availability.breakSheet.nameField"].waitToExist(timeout: 5), "\(tag) break")
        try audit(app, "\(tag) break sheet")
        app.tapButton("availability.breakSheet.cancelButton")

        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addDayOffButton"]), "\(tag) add day off row")
        app.tapButton("availability.addDayOffButton")
        XCTAssertTrue(app.buttons["availability.dayOffSheet.saveButton"].waitToExist(timeout: 5), "\(tag) day off")
        try audit(app, "\(tag) days off sheet")
        app.tapButton("availability.dayOffSheet.cancelButton")
    }

    private func walkBookingPage(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.linkText").waitToExist(timeout: 8), "\(tag) booking page")
        try audit(app, "\(tag) booking page")
        // The pause sheet, then the paused state with a return date.
        XCTAssertTrue(app.scrollUntilExists(app.switches["bookingSettings.acceptingSwitch"]), "\(tag) switch")
        app.flipSwitch("bookingSettings.acceptingSwitch", opens: app.switches["bookingSettings.pauseSheet.dateSwitch"])
        XCTAssertTrue(app.scrollUntilExists(app.switches["bookingSettings.pauseSheet.dateSwitch"]), "\(tag) pause")
        // At the largest size in pt-BR and de the message pushes the switch under the pinned confirm button.
        app.flipSwitch(
            "bookingSettings.pauseSheet.dateSwitch", clearOf: app.buttons["bookingSettings.pauseSheet.confirmButton"]
        )
        try audit(app, "\(tag) pause sheet")
        app.tapButton("bookingSettings.pauseSheet.confirmButton")
        XCTAssertTrue(app.element("bookingSettings.returnDatePicker").waitToExist(timeout: 5), "\(tag) paused")
        try audit(app, "\(tag) booking page paused")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.noShowRow"]), "\(tag) rules")
        try audit(app, "\(tag) booking page paused, rules")

        // The share link, with an address saved.
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.shareRow"]), "\(tag) share row")
        // Coming up from the rules, the row exists while it is still under the navigation bar: a tap there hits the
        // bar (or the status bar, which scrolls the page to the top) instead of opening Share your link.
        app.bringIntoView(app.buttons["bookingSettings.shareRow"])
        app.tapButton("bookingSettings.shareRow")
        try audit(app, "\(tag) share link, no address")
        app.tapButton("shareLink.suggestion.maria-silva")
        app.tapButton("shareLink.saveAddressButton")
        XCTAssertTrue(app.element("shareLink.qr").waitToExist(timeout: 5), "\(tag) qr")
        try audit(app, "\(tag) share link")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["shareLink.whatsappCopy"]), "\(tag) where to put it")
        try audit(app, "\(tag) share link, scrolled")
    }

    private func walkPublishStates(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8), "\(tag) preview")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        app.tapButton("shareLink.saveAddressButton")
        XCTAssertTrue(app.element("shareLink.notOnline").waitToExist(timeout: 5), "\(tag) share preview")
        try audit(app, "\(tag) share link, preview")
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.online").waitToExist(timeout: 10), "\(tag) online")
        try audit(app, "\(tag) share link, online")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("bookingSettings.onlineStatus").waitToExist(timeout: 5), "\(tag) card online")
        try audit(app, "\(tag) booking page, online")
        XCTAssertTrue(app.scrollUntilExists(app.switches["bookingSettings.acceptingSwitch"]), "\(tag) switch")
        app.flipSwitch("bookingSettings.acceptingSwitch", opens: app.switches["bookingSettings.pauseSheet.dateSwitch"])
        app.tapButton("bookingSettings.pauseSheet.confirmButton")
        XCTAssertTrue(app.buttons["bookingSettings.resumeButton"].waitToExist(timeout: 5), "\(tag) paused")
        try audit(app, "\(tag) booking page, paused online")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.stopButton"]), "\(tag) stop")
        app.bringIntoView(app.buttons["bookingSettings.stopButton"])
        app.tapButton("bookingSettings.stopButton")
        XCTAssertTrue(app.buttons["bookingSettings.stopConfirmButton"].waitToExist(timeout: 5), "\(tag) confirm")
        // The system's confirmation dialog over the booking page: its title is the system's, drawn without a heading
        // trait (no SwiftUI modifier reaches it), and the page under it keeps its own heading (F2-12).
        var dialog = AuditOptions()
        dialog.needsHeader = false
        try audit(app, "\(tag) stop confirmation", dialog)
        // After the audit the dialog's button closes it without running its action (seen at every size, Audit
        // 2026-12-01): the audit reads the popover in a way that leaves it a dead copy. Asked again, it takes the tap.
        app.tapButton("bookingSettings.stopCancelButton")
        XCTAssertTrue(app.buttons["bookingSettings.stopConfirmButton"].waitToVanish(timeout: 5), "\(tag) dialog closed")
        app.tapButton("bookingSettings.stopButton")
        XCTAssertTrue(app.buttons["bookingSettings.stopConfirmButton"].waitToExist(timeout: 5), "\(tag) confirm again")
        app.tapButton("bookingSettings.stopConfirmButton")
        XCTAssertTrue(app.buttons["bookingSettings.stopConfirmButton"].waitToVanish(timeout: 5), "\(tag) dialog closed")
        XCTAssertTrue(
            app.element("bookingSettings.notOnline").waitToExist(timeout: 8),
            "\(tag) stopped (publish error shown: \(app.element("bookingSettings.publishError").exists))"
        )
    }

    private func walkPublishFailure(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8), "\(tag) preview")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        app.tapButton("shareLink.saveAddressButton")
        XCTAssertTrue(app.buttons["shareLink.goOnlineButton"].waitToExist(timeout: 5), "\(tag) go online")
        app.tapButton("shareLink.goOnlineButton")
        XCTAssertTrue(app.element("shareLink.publishError").waitToExist(timeout: 10), "\(tag) failure")
        try audit(app, "\(tag) share link, failure")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("bookingSettings.publishError").waitToExist(timeout: 8), "\(tag) card failure")
        try audit(app, "\(tag) booking page, failure")
    }

    private func walkPoliciesAndReplies(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.cancelRow"]), "\(tag) cancel row")
        app.tapButton("bookingSettings.cancelRow")
        XCTAssertTrue(app.element("cancelPolicy.ruleText").waitToExist(timeout: 8), "\(tag) cancel policy")
        try audit(app, "\(tag) cancel policy")
        XCTAssertTrue(app.scrollUntilExists(app.element("cancelPolicy.noShowRow")), "\(tag) cancel policy, related")
        try audit(app, "\(tag) cancel policy, scrolled")

        app.tapButton("cancelPolicy.noShowRow")
        XCTAssertTrue(app.element("noShowPolicy.ruleText").waitToExist(timeout: 8), "\(tag) no-show")
        try audit(app, "\(tag) no-show")
        XCTAssertTrue(app.scrollUntilExists(app.element("noShowPolicy.messagesRow")), "\(tag) no-show, messages")
        try audit(app, "\(tag) no-show, scrolled")
        app.flipSwitch("noShowPolicy.masterSwitch")
        XCTAssertTrue(app.element("noShowPolicy.offNote").waitToExist(timeout: 5), "\(tag) no-show off")
        try audit(app, "\(tag) no-show off")

        // The quick replies: from the no-show screen's own row.
        XCTAssertTrue(app.scrollUntilExists(app.element("noShowPolicy.masterSwitch")), "\(tag) switch back")
        app.flipSwitch("noShowPolicy.masterSwitch")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["noShowPolicy.messagesRow"]), "\(tag) messages row")
        app.tapButton("noShowPolicy.messagesRow")
        let first = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'quickReplies.row.'")).firstMatch
        XCTAssertTrue(first.waitToExist(timeout: 8), "\(tag) quick replies")
        try audit(app, "\(tag) quick replies")
        first.tap()
        XCTAssertTrue(app.element("quickReplyEditor.messageField").waitToExist(timeout: 5), "\(tag) editor")
        try audit(app, "\(tag) quick reply editor")
        app.tapButton("quickReplyEditor.word.link")
        XCTAssertTrue(app.scrollUntilExists(app.element("quickReplyEditor.preview")), "\(tag) preview")
        try audit(app, "\(tag) quick reply editor, scrolled")
        app.tapButton("quickReplyEditor.closeButton")
    }

    // MARK: - Audit

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String, _ options: AuditOptions = AuditOptions()) throws {
        try app.auditAccessibility(screen, options)
    }
}
