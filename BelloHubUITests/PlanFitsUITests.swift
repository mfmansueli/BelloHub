//
//  PlanFitsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Plan fits on one page at the default text size (owner, 2026-11-29), on an iPhone 17 and on a 375 x 667 SE: from
/// More, with 0, 4 and 10 free registrations used, the hero says how many are left, and the purchase button and the
/// row of links (Restore, Terms, Privacy) end above the tab bar, without scrolling; the paywall sheet the same above
/// the bottom of the screen. German is the longest language, so it runs too.
@MainActor
final class PlanFitsUITests: XCTestCase {
    private static let reachable = [
        "plan.buyButton", "plan.restoreButton", "plan.legal.termsButton", "plan.legal.privacyButton"
    ]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testPlanFitsOnOnePageAtEveryCount() {
        let cases = [
            (used: 0, caption: "10 free client registrations to use"),
            (used: 4, caption: "6 of 10 free registrations left"),
            (used: 10, caption: "You've used all 10 free registrations")
        ]
        for entry in cases {
            let app = openPlan(locale: "en", used: entry.used)
            let status = app.element("plan.status")
            XCTAssertTrue(waitUntil { status.label.contains(entry.caption) }, "\(entry.used) used: \(status.label)")
            assertFits(app, "en, \(entry.used) used")
            keepScreenshot(app, named: "plan-\(entry.used)-used")
            app.terminate()
        }
    }

    /// D61: with new clients waiting for the plan the caption is the longest one; it still fits, in English and German.
    func testPlanFitsWithClientsWaiting() {
        for locale in ["en", "de"] {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: [
                "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
            ])
            XCTAssertTrue(app.element("home.heldClientsCard").waitToExist(timeout: 10), "the inbox did not sync")
            app.openSettingsRow("more.planRow")
            let status = app.element("plan.status")
            XCTAssertTrue(waitUntil { status.label.contains("240") }, "\(locale): \(status.label)")
            XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5), "the offers")
            assertFits(app, "held \(locale)")
            keepScreenshot(app, named: "plan-held-\(locale)")
            app.terminate()
        }
    }

    func testPlanFitsInGerman() {
        let app = openPlan(locale: "de", used: 4)
        assertFits(app, "de")
        app.terminate()
    }

    func testPaywallFits() {
        for locale in ["en", "de"] {
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: [
                "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
            ])
            app.openAlertsTab()
            XCTAssertTrue(app.element("alerts.request.req-lara").waitToExist(timeout: 10), "the held request")
            app.scrollToAndTap(prefix: "alerts.request.req-lara.action")
            app.tapButton("bookingRequest.acceptButton")
            XCTAssertTrue(app.staticTexts["paywall.title"].waitToExist(timeout: 5), "the paywall")
            XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5), "the offers")
            assertFits(app, "paywall \(locale)", insideSheet: true)
            keepScreenshot(app, named: "paywall-\(locale)")
            app.terminate()
        }
    }

    // MARK: - Helpers

    private func openPlan(locale: String, used: Int) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "\(used)"]
        )
        app.openSettingsRow("more.planRow")
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5), "Plan did not open")
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5), "the offers")
        return app
    }

    /// Every element ends where she can see it as the page opened: above the tab bar (whose glass would otherwise show
    /// it through), or, in the sheet, above the home indicator. Being hittable alone is not proof: an element under
    /// the tab bar's glass still is.
    private func assertFits(_ app: XCUIApplication, _ name: String, insideSheet: Bool = false) {
        let window = app.windows.firstMatch.frame
        let tabBar = app.tabBars.firstMatch
        // XCUITest has no safe area: a Face ID iPhone (812 pt or taller) keeps 34 pt for the home indicator.
        let homeIndicator: CGFloat = window.height >= 812 ? 34 : 0
        let bottom = insideSheet || !tabBar.exists ? window.maxY - homeIndicator : tabBar.frame.minY
        for identifier in Self.reachable {
            let element = app.buttons[identifier]
            XCTAssertTrue(element.waitToExist(timeout: 5), "\(identifier) missing (\(name))")
            XCTAssertTrue(element.isHittable, "\(identifier) is not hittable (\(name))")
            XCTAssertLessThanOrEqual(
                element.frame.maxY, bottom, "\(identifier) ends at \(element.frame.maxY), under \(bottom) (\(name))"
            )
        }
    }

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
