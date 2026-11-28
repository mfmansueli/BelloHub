//
//  OnboardingAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of every onboarding screen and the Locked screen, in several localizations, at the default
/// size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke. Exit criterion of stage S3: each
/// screen renders without clipped text and with spoken descriptions in `ar` and `hi` and at the largest text size.
@MainActor
final class OnboardingAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testOnboardingAtDefaultSize() throws {
        try auditOnboarding(largestText: false)
    }

    func testOnboardingAtLargestSize() throws {
        try auditOnboarding(largestText: true)
    }

    /// Welcome (D114) in the four reference localizations, dark and light: audited and kept as screenshots, so the
    /// owner sees the sample record, the headline and the rows as each market reads them (Arabic right to left).
    func testWelcomeInDarkAndLight() throws {
        for locale in ["pt-BR", "en", "de", "ar"] {
            for dark in [true, false] {
                let look = dark ? "dark" : "light"
                let app = XCUIApplication.launchedForUITests(locale: locale, arguments: dark ? ["-uiDark"] : [])
                XCTAssertTrue(app.staticTexts["welcome.headline"].waitToExist(timeout: 5), "\(locale) \(look)")
                keepScreenshot(app, named: "welcome-\(locale)-\(look)")
                try audit(app, "\(locale) \(look) welcome")
                app.terminate()
            }
        }
    }

    func testLockedScreen() throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "fail"]
            )
            XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5), "\(locale) locked")
            try audit(app, "\(locale) locked")
            app.terminate()
        }
    }

    // MARK: - Walk

    private func auditOnboarding(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(locale: locale, largestText: largestText)
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.staticTexts["welcome.headline"].waitToExist(timeout: 5), "\(tag) welcome")
            try audit(app, "\(tag) welcome")
            XCTAssertTrue(app.buttons["signIn.appleButton"].exists, "\(tag) apple button on welcome")

            app.tapButton("welcome.phoneButton")
            XCTAssertTrue(app.staticTexts["signIn.title"].waitToExist(timeout: 5))
            try audit(app, "\(tag) signIn phone")
            XCTAssertTrue(app.buttons["signIn.appleButton"].exists, "\(tag) apple button on sign-in")
            app.type("+14155552671", intoField: "signIn.phoneField")
            app.tapButton("signIn.sendButton")
            XCTAssertTrue(app.textFields["signIn.codeField"].waitToExist(timeout: 5))
            try audit(app, "\(tag) signIn code")
            app.type(XCUIApplication.developmentCode, intoField: "signIn.codeField")

            try walkSetup(app, tag: tag)
            app.terminate()
        }
    }

    private func walkSetup(_ app: XCUIApplication, tag: String) throws {
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5), "\(tag) about")
        try audit(app, "\(tag) about")
        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.workplace.title"].waitToExist(timeout: 5), "\(tag) where")
        app.tapButton("onboarding.workplace.mode.both")
        try audit(app, "\(tag) where")
        app.tapButton("onboarding.workplace.continueButton")

        app.tapButton("onboarding.profession.choice.esthetician")
        try audit(app, "\(tag) profession")
        app.tapButton("onboarding.profession.continueButton")

        XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5), "\(tag) services")
        try audit(app, "\(tag) first service")
        app.tapButton("onboarding.services.continueButton")

        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5), "\(tag) ready")
        try audit(app, "\(tag) ready")
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5), "\(tag) home")
        try audit(app, "\(tag) home")
        app.tab(4).tap()
        try audit(app, "\(tag) more")
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
