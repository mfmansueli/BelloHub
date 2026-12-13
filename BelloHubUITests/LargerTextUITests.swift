//
//  LargerTextUITests.swift
//  BelloHubUITests
//

import XCTest

/// Larger Text (Apple's Accessibility Nutrition Labels, parity item 9): the common tasks at the largest text size
/// (AX5), in English and German (the longest words). On each screen the main action can be brought into view and
/// tapped, and answers in 44 pt (`assertReach`); and the text really grows: a line at AX5 is at least twice as tall as
/// at the default size (WCAG 1.4.4, 200 %). The audits check clipping on the same screens; this checks that she can
/// still finish the task. Slow, so it runs in the Audit plan and is skipped by UISmoke. Once per release on the small
/// screen too: `SIM_NAME="Cue v10 iPhone SE" scripts/test.sh only BelloHubUITests/LargerTextUITests` (an iPhone SE
/// simulator that already exists on this Mac; never create one by hand, scripts/lib.sh).
@MainActor
final class LargerTextUITests: XCTestCase {
    /// English, and German for the longest words; `TEST_RUNNER_AUDIT_LOCALES` narrows or widens it.
    private static let locales: [String] = {
        ProcessInfo.processInfo.environment["AUDIT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en", "de"]
    }()

    override func setUp() async throws {
        continueAfterFailure = true
    }

    // MARK: - 200 %

    /// The greeting on Home and the line under the Alerts title: at AX5 each is at least twice as tall as at the
    /// default size.
    func testTheTextAtLeastDoublesAtTheLargestSize() {
        let standard = textHeights(largestText: false)
        let large = textHeights(largestText: true)
        XCTAssertEqual(Set(standard.keys), Set(large.keys), "not every text was found at both sizes")
        for (name, height) in standard {
            guard let grown = large[name], height > 0 else { continue }
            XCTAssertGreaterThanOrEqual(
                grown, height * 2, "\(name): \(height) pt at the default size, \(grown) pt at AX5"
            )
        }
    }

    // MARK: - The main action of each task

    /// T3 and T4: New appointment from Home, and its Book button at the end of the sheet.
    func testNewAppointmentFromHome() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnHome(locale: locale, largestText: true)
            let new = app.buttons["home.quick.newAppointment"]
            // At AX5 the booking-page card (NOTICE-1) sits above the quick actions, so they are a scroll away.
            XCTAssertTrue(app.scrollUntilExists(new), "\(locale) New appointment never came into the tree")
            app.bringIntoView(new)
            assertTappable(new, "\(locale) New appointment")
            new.tap()
            // Book is the sheet's toolbar confirm button now (ToolbarConfirmButton): a bar item, drawn by the system.
            assertTappable(app.buttons["newAppointment.confirmButton"], "\(locale) Book")
            app.tapButton("newAppointment.cancelButton")
            app.terminate()
        }
    }

    /// T7: a new client from the Clients tab, and Save at the end of the form.
    func testANewClient() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: true, arguments: ["-uiSeed", "onboarded"]
            )
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 15), "\(locale) home")
            app.openClientsTab()
            let add = app.buttons["clients.addButton"]
            assertTappable(add, "\(locale) Add client")
            add.tap()
            XCTAssertTrue(app.textFields["newClient.nameField"].waitToExist(timeout: 8), "\(locale) new client")
            reachAfterScrolling(app, "newClient.saveButton", "\(locale) Save")
            app.terminate()
        }
    }

    /// T5: a booked visit, and Cancel at the end of its actions.
    func testABookedVisit() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnAppointments(locale: locale, largestText: true)
            app.tapButton("debugAppointments.upcoming")
            XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20), "\(locale) visit")
            reachAfterScrolling(app, "appointment.cancelButton", "\(locale) Cancel visit")
            app.terminate()
        }
    }

    /// T9: a booking request from Alerts, and Accept.
    func testABookingRequest() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: true, arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"]
            )
            app.openAlertsTab()
            XCTAssertTrue(app.element("alerts.request.req-ana").waitToExist(timeout: 15), "\(locale) request")
            app.scrollToAndTap(prefix: "alerts.request.req-ana")
            XCTAssertTrue(
                app.element("bookingRequest.reason").waitToExist(timeout: 8), "\(locale) request open"
            )
            reachAfterScrolling(app, "bookingRequest.acceptButton", "\(locale) Accept")
            app.terminate()
        }
    }

    /// T11: the plan, and Subscribe.
    func testThePlan() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: true, arguments: ["-uiSeed", "onboarded"]
            )
            app.openSettingsRow("more.planRow")
            XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 10), "\(locale) plan")
            reachAfterScrolling(app, "plan.buyButton", "\(locale) Subscribe")
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// A navigation-bar item: the system draws a 36 pt capsule and answers in more (`AuditedElement.isSystemSized`),
    /// so it only has to be there and tappable at AX5.
    private func assertTappable(
        _ item: XCUIElement, _ name: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertTrue(item.waitToExist(timeout: 10), "\(name) is not there", file: file, line: line)
        XCTAssertTrue(item.isHittable, "\(name) cannot be tapped", file: file, line: line)
    }

    /// Scrolls until the button is clear of the bars, then checks that it answers in 44 pt and can be tapped.
    private func reachAfterScrolling(
        _ app: XCUIApplication, _ identifier: String, _ name: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let button = app.buttons[identifier].firstMatch
        XCTAssertTrue(app.scrollUntilExists(button), "\(name) never came into the tree", file: file, line: line)
        app.bringIntoView(button)
        app.assertReach(button, name, file: file, line: line)
    }

    /// The heights of the texts `testTheTextAtLeastDoublesAtTheLargestSize` compares, in English at one text size.
    private func textHeights(largestText: Bool) -> [String: CGFloat] {
        let app = XCUIApplication.launchedOnHome(largestText: largestText)
        var heights: [String: CGFloat] = [:]
        let greeting = app.staticTexts["home.greeting"]
        if greeting.waitToExist(timeout: 10) { heights["home.greeting"] = greeting.frame.height }
        app.openAlertsTab()
        // The Alerts tab has no intro line since COPY-1; its first text (a section title or the empty state) stands in.
        let alertsText = app.element("alerts.screen").staticTexts.firstMatch
        if alertsText.waitToExist(timeout: 10) { heights["alerts.firstText"] = alertsText.frame.height }
        app.terminate()
        return heights
    }
}
