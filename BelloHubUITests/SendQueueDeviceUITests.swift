//
//  SendQueueDeviceUITests.swift
//  BelloHubUITests
//

import XCTest

/// "Don't send" on a real iPhone, on her own signed-in workspace (2026-12-07: a suggestion given up on the 15 Pro was
/// still offered on the 18 Pro Max). It gives up the first message of "To send" in Alerts, the way she does, so the
/// store can be read right after (`scripts/test.sh device "<iPhone>" BelloHubUITests/SendQueueDeviceUITests`, then a
/// read-only copy of the app's store). It writes one decision, so it runs only when asked (`--writes`).
@MainActor
final class SendQueueDeviceUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        throw XCTSkip("Real iPhone only: SendQueueUITests covers the seeded queue on the simulator.")
        #endif
    }

    func testDontSendInAlerts() throws {
        guard ProcessInfo.processInfo.environment["BELLO_DEVICE_WRITES"] == "1" else {
            throw XCTSkip("Writes only when asked: scripts/test.sh device <iPhone> --writes")
        }
        let app = XCUIApplication()
        app.launch()
        guard app.staticTexts["home.greeting"].waitToExist(timeout: 45) else {
            throw XCTSkip("Not on Home: locked or not signed in.")
        }
        openAlerts(app)
        let oneByOne = app.buttons["sendQueue.sendOneByOne"]
        guard oneByOne.waitToExist(timeout: 15), oneByOne.isEnabled else {
            keep(app, "Alerts with nothing to send")
            throw XCTSkip("Nothing to send in Alerts now.")
        }
        keep(app, "1 Alerts before")
        oneByOne.tap()
        let client = app.element("sendQueue.oneByOne.client")
        XCTAssertTrue(client.waitToExist(timeout: 10), "the sheet did not open on a message")
        keep(app, "2 The message")
        attach("Gave up at \(ISO8601DateFormatter().string(from: Date())) the message for: \(client.label)")
        app.tapButton("sendQueue.dontSend")
        let changed = NSPredicate(format: "label != %@", client.label)
        let moved = XCTNSPredicateExpectation(predicate: changed, object: client)
        let done = app.element("sendQueue.oneByOne.done")
        _ = XCTWaiter().wait(for: [moved], timeout: 5)
        keep(app, "3 After Don't send")
        XCTAssertTrue(done.exists || client.label != "", "the sheet did not move on")
    }

    // MARK: - Helpers

    /// The fourth tab. On the iPhone the Liquid Glass bar sometimes reports its buttons late, so a tap at the fourth
    /// fifth of the bar is the fallback.
    private func openAlerts(_ app: XCUIApplication) {
        let bar = app.tabBars.firstMatch
        XCTAssertTrue(bar.waitToExist(timeout: 10), "no tab bar")
        let buttons = bar.buttons
        attach("Tab bar buttons: \(buttons.count) \(buttons.allElementsBoundByIndex.map(\.label))")
        if buttons.count > 3 { buttons.element(boundBy: 3).tap() }
        if !app.element("alerts.screen").waitToExist(timeout: 5) {
            bar.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5)).tap()
        }
        keep(app, "0 After the Alerts tab")
        XCTAssertTrue(app.element("alerts.screen").waitToExist(timeout: 10), "Alerts did not open")
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func attach(_ text: String) {
        let note = XCTAttachment(string: text)
        note.name = "note"
        note.lifetime = .keepAlways
        add(note)
    }
}
