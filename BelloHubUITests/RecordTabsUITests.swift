//
//  RecordTabsUITests.swift
//  BelloHubUITests
//

import XCTest

/// D175 (canvas ficha-abas-2026-12): a tap on any tab of the client record folds the top away and parks the tabs at the
/// same place under the bar, whatever the tab holds; the bar then shows the client with her allergy. Message and Call
/// are in the ⋯ menu. Seeded with `-uiSeed clients`: Ana Costa has a number, an allergy and five visits.
@MainActor
final class RecordTabsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testEveryTabParksThePickerAtTheSamePlace() {
        let app = launchOnAna()
        let navClient = app.buttons["clientRecord.navClient"]
        XCTAssertFalse(navClient.exists, "the bar shows the client while the whole top is on screen")

        var places: [CGFloat] = []
        // Each other tab, then History, which the record opens on, then Photos again after the longest tab. The system
        // segmented control sends nothing for the tab already chosen, so History is tapped once another one is.
        for index in [1, 2, 3, 0, 1] {
            app.showRecordSection(index)
            XCTAssertTrue(navClient.waitToExist(timeout: 5), "tab \(index): the bar does not show the client")
            places.append(settledTop(of: app.element("clientRecord.sections")))        }
        for (step, place) in places.enumerated() {
            XCTAssertEqual(place, places[0], accuracy: 1, "step \(step): the tabs parked at \(place), not \(places[0])")
        }
        XCTAssertTrue(navClient.label.contains("Fragrance"), "the bar does not say her allergy: \(navClient.label)")
        XCTAssertLessThan(navClient.frame.maxY, places[0] + 1, "the client is not above the parked tabs")
        // Clear of the bar's soft edge, which blurred the tab names while they touched the bar (owner, 2026-12-05).
        let gap = places[0] - app.navigationBars.firstMatch.frame.maxY
        XCTAssertGreaterThanOrEqual(gap, 15, "the tabs parked \(gap) pt under the bar, inside its soft edge")

        navClient.tap()
        XCTAssertTrue(app.element("clientProfile.knowledge").waitToExist(timeout: 5), "her name did not open About")
    }

    func testMessageAndCallAreInTheMenu() {
        let app = launchOnAna()
        app.showRecordSection(1)
        app.tapButton("clientRecord.menu")
        XCTAssertTrue(app.buttons["clientRecord.menu.message"].waitToExist(timeout: 5), "no Message in the menu")
        XCTAssertTrue(app.buttons["clientRecord.menu.call"].exists, "no Call in the menu")
        app.tapButton("clientRecord.menu.message")
        XCTAssertTrue(app.element("clientMessage.form").waitToExist(timeout: 10), "Message did not open its sheet")
    }

    // MARK: - Helpers

    private func launchOnAna() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients"])
        app.openClientsTab()
        XCTAssertTrue(app.waitForClientRow(), "no client row")
        let ana = app.clientRows.matching(NSPredicate(format: "label CONTAINS 'Ana Costa'")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(ana), "no Ana Costa in the list")
        ana.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "her record did not open")
        return app
    }

    /// The element's top once it stops moving: two reads in a row that agree.
    private func settledTop(of element: XCUIElement) -> CGFloat {
        XCTAssertTrue(element.waitToExist(timeout: 5), "no \(element)")
        var last = element.frame.minY
        for _ in 0..<20 {
            let now = element.frame.minY
            if abs(now - last) < 0.5 { return now }
            last = now
        }
        return last
    }
}
