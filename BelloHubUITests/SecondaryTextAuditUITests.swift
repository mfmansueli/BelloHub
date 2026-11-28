//
//  SecondaryTextAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// COPY-1 (2026-11-28): the screens whose secondary text (screen intros, section subtitles, footers) was made lighter,
/// photographed in pt-BR, English and German (the longest) so a person can see the result: Language and region,
/// Booking page, Availability, Notifications, Account, a client's record, New appointment and the setup steps. Every
/// screen is scrolled page by page and each page is kept as an attachment (`.keepAlways`), named
/// `<localization>-<screen>-<page>`. Slow (a minute or two per localization), so it runs in the Audit plan.
/// `TEST_RUNNER_SECONDARY_TEXT_LOCALES=pt-BR` narrows the run.
@MainActor
final class SecondaryTextAuditUITests: XCTestCase {
    private static let locales: [String] = {
        let chosen = ProcessInfo.processInfo.environment["SECONDARY_TEXT_LOCALES"]?.split(separator: ",")
        return chosen.map { $0.map(String.init) } ?? ["pt-BR", "en", "de"]
    }()

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testSettingsScreens() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded"])
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(locale) home")
            app.tab(4).tap()
            XCTAssertTrue(app.buttons["more.accountRow"].waitToExist(timeout: 8), "\(locale) more")

            openFromMore(app, row: "more.accountRow", first: app.buttons["account.languageRegionRow"])
            app.bringIntoView(app.buttons["account.languageRegionRow"])
            app.tapButton("account.languageRegionRow")
            XCTAssertTrue(app.element("languageRegion.sets.currency").waitToExist(timeout: 8), "\(locale) region")
            app.scrollToTop()
            capturePages(app, "\(locale)-language-region", pages: 6)
            app.goBack()
            XCTAssertTrue(app.buttons["account.languageRegionRow"].waitToExist(timeout: 8), "\(locale) account")
            app.scrollToTop()
            capturePages(app, "\(locale)-account", pages: 3)
            app.goBack()

            openFromMore(app, row: "more.bookingPageRow", first: app.buttons["bookingSettings.cancelRow"])
            app.scrollToTop()
            capturePages(app, "\(locale)-booking-page", pages: 6)
            app.goBack()

            openFromMore(app, row: "more.availabilityRow", first: app.element(withPrefix: "availability.day"))
            capturePages(app, "\(locale)-availability", pages: 4)
            app.goBack()

            openFromMore(app, row: "more.notificationsRow", first: app.switches.firstMatch)
            capturePages(app, "\(locale)-notifications", pages: 3)
            app.goBack()
            app.terminate()
        }
    }

    func testClientRecordAndNewAppointment() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded", "-uiHome"])
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(locale) home")
            let newAppointment = app.buttons["home.quick.newAppointment"]
            XCTAssertTrue(app.scrollUntilExists(newAppointment), "\(locale) New appointment on Home")
            app.bringIntoView(newAppointment)
            newAppointment.tap()
            XCTAssertTrue(app.buttons["newAppointment.cancelButton"].waitToExist(timeout: 8), "\(locale) sheet")
            capturePages(app, "\(locale)-new-appointment", pages: 3)
            app.tapButton("newAppointment.cancelButton")

            app.openClientsTab()
            XCTAssertTrue(app.waitForClientRow(timeout: 8), "\(locale) a client row")
            app.clientRows.firstMatch.tap()
            XCTAssertTrue(app.element("clientProfile.name").waitToExist(timeout: 8), "\(locale) client record")
            capturePages(app, "\(locale)-client-record", pages: 5)
            app.terminate()
        }
    }

    func testOnboardingSteps() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale)
            XCTAssertTrue(app.buttons["welcome.phoneButton"].waitToExist(timeout: 10), "\(locale) welcome")
            capture(app, "\(locale)-onboarding-0-welcome")
            app.tapButton("welcome.phoneButton")
            XCTAssertTrue(app.textFields["signIn.phoneField"].waitToExist(timeout: 5), "\(locale) sign in")
            capture(app, "\(locale)-onboarding-1-sign-in")
            app.type("+14155552671", intoField: "signIn.phoneField")
            app.tapButton("signIn.sendButton")
            app.type(XCUIApplication.developmentCode, intoField: "signIn.codeField")
            XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 8), "\(locale) about")
            capturePages(app, "\(locale)-onboarding-2-about", pages: 2)
            app.type("Maria Silva", intoField: "onboarding.about.nameField")
            app.tapButton("onboarding.about.continueButton")
            XCTAssertTrue(app.staticTexts["onboarding.workplace.title"].waitToExist(timeout: 5), "\(locale) where")
            capturePages(app, "\(locale)-onboarding-2b-where", pages: 2)
            app.tapButton("onboarding.workplace.continueButton")
            XCTAssertTrue(
                app.buttons["onboarding.profession.choice.esthetician"].waitToExist(timeout: 5), "\(locale) profession"
            )
            capturePages(app, "\(locale)-onboarding-3-profession", pages: 2)
            app.tapButton("onboarding.profession.choice.esthetician")
            app.tapButton("onboarding.profession.continueButton")
            XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5), "\(locale) services")
            capturePages(app, "\(locale)-onboarding-4-services", pages: 3)
            app.tapButton("onboarding.services.continueButton")
            XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5), "\(locale) ready")
            capturePages(app, "\(locale)-onboarding-5-ready", pages: 2)
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// Opens a row of More and waits for the screen it pushes.
    private func openFromMore(_ app: XCUIApplication, row: String, first: XCUIElement) {
        XCTAssertTrue(app.buttons[row].waitToExist(timeout: 8), "no \(row)")
        app.bringIntoView(app.buttons[row])
        app.tapButton(row)
        XCTAssertTrue(first.waitToExist(timeout: 8), "\(row) opened nothing")
    }

    /// The screen, then a page further down each time, until the page stops changing or `pages` is reached.
    private func capturePages(_ app: XCUIApplication, _ name: String, pages: Int) {
        var last = capture(app, "\(name)-1")
        guard pages > 1 else { return }
        for page in 2...pages {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
            start.press(forDuration: 0.05, thenDragTo: end)
            let shot = app.screenshot()
            if shot.pngRepresentation == last { return }
            last = keep(shot, "\(name)-\(page)")
        }
    }

    @discardableResult
    private func capture(_ app: XCUIApplication, _ name: String) -> Data {
        keep(app.screenshot(), name)
    }

    private func keep(_ screenshot: XCUIScreenshot, _ name: String) -> Data {
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        return screenshot.pngRepresentation
    }
}
