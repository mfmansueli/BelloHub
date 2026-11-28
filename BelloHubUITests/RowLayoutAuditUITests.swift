//
//  RowLayoutAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// ROW-1 (D110): the rows that changed keep every word whole in long languages and at the accessibility sizes. Each
/// screen is checked for clipped text (the system audit) and, with `TEST_RUNNER_ROW_SHOTS_DIR=<folder>`, saved as a
/// PNG (`<localization>-<screen>.png`) so a person sees the chips under the names and the values under their labels.
/// A sweep of several screens in two languages and at AX3, so it runs in the Audit plan.
@MainActor
final class RowLayoutAuditUITests: XCTestCase {
    private var folder: URL?

    override func setUp() async throws {
        continueAfterFailure = true
        if let path = ProcessInfo.processInfo.environment["ROW_SHOTS_DIR"], !path.isEmpty {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            folder = url
        }
    }

    func testRowsKeepWordsWholeInPortugueseAndGerman() throws {
        for locale in ["pt-BR", "de"] {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiInbox", "fixtures"]
            )
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(locale) home")
            weekGlance(app, locale)
            clients(app, locale)
            moreScreens(app, locale)
            languageRegion(app, locale)
            app.terminate()
        }
    }

    func testRowsKeepWordsWholeAtAX3() throws {
        let app = XCUIApplication.launchedForUITests(
            locale: "pt-BR",
            arguments: ["-uiSeed", "onboarded", "-uiHome",
                        "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "AX3 home")
        clients(app, "pt-BR-AX3")
        languageRegion(app, "pt-BR-AX3")
    }

    /// Arabic: the choice and menu rows mirror (the title at the right, the value and the chevron at the left, the
    /// chevron pointing left). Saved as screenshots only: the clipped-text audit reads Arabic with Latin metrics.
    func testLanguageRegionRowsMirrorInArabic() throws {
        let app = XCUIApplication.launchedForUITests(locale: "ar", arguments: ["-uiSeed", "onboarded", "-uiHome"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "ar home")
        languageRegion(app, "ar")
    }

    // MARK: - Screens

    private func weekGlance(_ app: XCUIApplication, _ locale: String) {
        let entry = app.buttons["home.quick.weekGlance"]
        XCTAssertTrue(app.scrollUntilExists(entry), "\(locale) week glance entry")
        app.bringIntoView(entry)
        entry.tap()
        let slots = app.element("weekGlance.tile.openSlots")
        XCTAssertTrue(slots.waitToExist(timeout: 8), "\(locale) week glance")
        let today = app.element("weekGlance.tile.leftToday")
        if today.exists {
            // Side by side or one under the other, never overlapping.
            XCTAssertFalse(today.frame.intersects(slots.frame), "\(locale) week glance tiles overlap")
        }
        check(app, locale, "week-glance")
        app.scrollToBottom(limit: 2)
        check(app, locale, "week-glance-days")
        app.goBack()
    }

    private func clients(_ app: XCUIApplication, _ locale: String) {
        app.openClientsTab()
        XCTAssertTrue(app.waitForClientRow(), "\(locale) a client row")
        check(app, locale, "clients")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.element("clientProfile.name").waitToExist(timeout: 8), "\(locale) client profile")
        check(app, locale, "client-profile")
        app.scrollToBottom(limit: 2)
        check(app, locale, "client-profile-lower")
        app.scrollToBottom(limit: 4)
        check(app, locale, "client-profile-end")
        app.goBack()
    }

    private func moreScreens(_ app: XCUIApplication, _ locale: String) {
        for (row, name) in [("more.servicesRow", "services"), ("more.personalizationRow", "personalization"),
                            ("more.recordFieldsRow", "record-fields")] {
            app.tab(4).tap()
            let button = app.buttons[row]
            XCTAssertTrue(app.scrollUntilExists(button), "\(locale) \(row)")
            app.bringIntoView(button)
            button.tap()
            XCTAssertTrue(app.navigationBars.buttons.element(boundBy: 0).waitToExist(timeout: 8), "\(locale) \(name)")
            check(app, locale, name)
            app.goBack()
        }
    }

    /// Language and region: the region, app language and page language rows (`ChoiceRow`), the currency, time zone
    /// and client-term menus (`MenuRow`), each value beside its label only while both fit whole.
    private func languageRegion(_ app: XCUIApplication, _ locale: String) {
        app.tab(4).tap()
        let account = app.buttons["more.accountRow"]
        XCTAssertTrue(app.scrollUntilExists(account), "\(locale) account row")
        app.bringIntoView(account)
        account.tap()
        app.tapButton("account.languageRegionRow")
        let currency = app.element("languageRegion.sets.currency")
        XCTAssertTrue(currency.waitToExist(timeout: 8), "\(locale) language and region")
        check(app, locale, "language-region")
        app.scrollToBottom(limit: 2)
        check(app, locale, "language-region-middle")
        app.scrollToBottom(limit: 4)
        check(app, locale, "language-region-end")
        app.goBack()
        app.goBack()
    }

    // MARK: - Helpers

    /// Saves the screen when a folder is given, then fails on clipped text outside fields. Arabic and Devanagari are
    /// not measured here (the audit reads their fallback fonts with Latin metrics, see LocalizationScreenshotUITests).
    private func check(_ app: XCUIApplication, _ locale: String, _ screen: String) {
        save(app, "\(locale)-\(screen)")
        guard !locale.hasPrefix("ar") else { return }
        try? app.performAccessibilityAudit(for: [.textClipped]) { issue in
            guard let element = issue.element else { return true }
            let editors: [XCUIElement.ElementType] = [.textView, .textField, .searchField]
            if editors.contains(element.elementType) { return true }
            if element.label.isEmpty || element.frame == .zero { return true }
            // The navigation bar's own title and the system search prompt are the system's to fit.
            if element.frame.minY < 140 { return true }
            XCTFail("[\(locale) \(screen)] \(issue.compactDescription): \(element.identifier) | \(element.label)")
            return true
        }
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        guard let folder else { return }
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
