//
//  HelpUITests.swift
//  BelloHubUITests
//

import XCTest

/// Screen 7.10, Help and support: the answers open their screens, and writing to support without a mail app gives the
/// address on the page.
@MainActor
final class HelpUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// SET-20: with no mail app (the Simulator has none), Write to support says so and offers to copy the address.
    func testWriteToSupportWithoutMailOffersTheAddress() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.helpRow")
        app.tapButton("help.contactButton")
        let copy = app.buttons["help.noMail.copyButton"].firstMatch
        guard copy.waitToExist(timeout: 5) else {
            throw XCTSkip("A mail app opened: the fallback is only for a phone without one")
        }
        // MA-76: on the page, whole and on screen; the system alert cut the end of the sentence.
        XCTAssertEqual(app.alerts.count, 0)
        let notice = app.element("help.noMail.notice")
        XCTAssertTrue(notice.label.contains("appolium.labs@gmail.com"), notice.label)
        XCTAssertTrue(copy.isHittable)
        copy.tap()
        XCTAssertTrue(app.waitUntilGone(copy))
        XCTAssertFalse(notice.exists, "the notice goes once she has the address")
        XCTAssertTrue(app.buttons["help.contactButton"].exists)
    }

    /// AX-S: Accessibility feedback sits with the other ways to reach a person and opens a pre-filled e-mail; with no
    /// mail app (the Simulator) it offers the address, like Write to support.
    func testAccessibilityFeedbackOpensAMail() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.helpRow")
        let row = app.buttons["help.accessibilityButton"]
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(row.isHittable)
        row.tap()
        let copy = app.buttons["help.noMail.copyButton"].firstMatch
        guard copy.waitToExist(timeout: 5) else {
            throw XCTSkip("A mail app opened: the fallback is only for a phone without one")
        }
        copy.tap()
        XCTAssertTrue(app.waitUntilGone(copy))
        XCTAssertTrue(row.exists)
    }

    /// LP-04: Send problem reports shows only when the iPhone kept a report, and opens the share sheet (she chooses
    /// where it goes; the app sends nothing itself).
    func testProblemReportsShowOnlyWhenThereAreSome() {
        let none = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        none.openSettingsRow("more.helpRow")
        XCTAssertTrue(none.scrollUntilExists(none.buttons["help.feedbackButton"]))
        XCTAssertFalse(none.element("help.diagnosticsButton").exists, "no row without a report")
        none.terminate()

        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDiagnostics"])
        app.openSettingsRow("more.helpRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["help.diagnosticsButton"]))
        app.tapButton("help.diagnosticsButton")
        XCTAssertTrue(app.otherElements["ActivityListView"].waitToExist(timeout: 10), "the share sheet opens")
    }

    /// SET-20: an answer that names a screen opens it; the client one goes to the Clients tab.
    func testHelpAnswersOpenTheirScreens() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.helpRow")
        app.tapButton("help.topic.freeRegistrations")
        app.tapButton("help.link.freeRegistrations")
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 10))
        app.navigationBars.buttons.firstMatch.tap()
        app.tapButton("help.topic.deleteClient")
        app.tapButton("help.link.deleteClient")
        // The system tab bar does not carry identifiers to XCUITest, so the Clients tab is found by position.
        XCTAssertTrue(waitUntil { app.tab(1).isSelected })
    }

    /// The license texts of the phone rules are shown to people (MIT and Apache 2.0).
    func testSoftwareLicensesAreShown() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.helpRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["help.licensesButton"]))
        app.tapButton("help.licensesButton")
        XCTAssertTrue(app.staticTexts["help.licenses.paragraph.0"].waitToExist(timeout: 5))
    }

    // MARK: - Helpers

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
