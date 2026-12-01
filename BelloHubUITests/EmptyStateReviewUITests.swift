//
//  EmptyStateReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// The full-screen empty states (owner's Proposal A for the Clients tab, 2026-11-29): every button of a state at the
/// full content width, Add and Import the same width on Clients with no Import in the toolbar while the list is empty,
/// and the block in the middle of the space between the bars instead of at the top. Clients, Alerts, Products, Tags,
/// Add-ons and the block list, each kept as an attachment.
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder>` also saves `<localization>-<theme>[-ax5]-<screen>.png`;
/// `TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar`, `TEST_RUNNER_SCREENSHOT_THEMES=light,dark` and
/// `TEST_RUNNER_SCREENSHOT_SIZES=regular,largest` pick the runs (English, light, both sizes by default, so Full stays
/// fast). On an iPhone SE: `SIM_NAME="Cue v10 iPhone SE"`.
@MainActor
final class EmptyStateReviewUITests: XCTestCase {
    /// One launch: a localization, a theme and a text size.
    private struct Run {
        let name: String
        let largest: Bool
        let rightToLeft: Bool
    }

    private var folder: URL?

    /// The screen margin the state's buttons reach (`Spacing.gutter`).
    private static let gutter: CGFloat = 20

    private static func list(_ key: String, default value: [String]) -> [String] {
        ProcessInfo.processInfo.environment[key]?.split(separator: ",").map(String.init) ?? value
    }

    private static let locales = list("SCREENSHOT_LOCALES", default: ["en"])
    private static let themes = list("SCREENSHOT_THEMES", default: ["light"])
    private static let sizes = list("SCREENSHOT_SIZES", default: ["regular", "largest"])

    override func setUp() async throws {
        continueAfterFailure = true
        if let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            folder = url
        }
    }

    func testFullScreenEmptyStates() {
        for locale in Self.locales {
            for theme in Self.themes {
                for size in Self.sizes {
                    review(locale: locale, theme: theme, largest: size == "largest")
                }
            }
        }
    }

    // MARK: - Screens

    private func review(locale: String, theme: String, largest: Bool) {
        let run = Run(name: "\(locale)-\(theme)\(largest ? "-ax5" : "")", largest: largest, rightToLeft: locale == "ar")
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largest,
            arguments: ["-uiSeed", "onboarded"] + (theme == "dark" ? ["-uiDark"] : [])
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(run.name): Home did not open")
        clients(app, run: run)
        alerts(app, run: run)
        moreScreens(app, run: run)
        dayOff(app, run: run)
        blockList(app, run: run)
        app.terminate()
    }

    private func clients(_ app: XCUIApplication, run: Run) {
        app.openClientsTab()
        let state = app.element("clients.empty")
        XCTAssertTrue(state.waitToExist(timeout: 8), "\(run.name): no Clients empty state")
        let add = app.buttons["clients.empty.addButton"]
        let importButton = app.buttons["clients.empty.importButton"]
        XCTAssertTrue(add.waitToExist(timeout: 5), "\(run.name): no Add client")
        XCTAssertTrue(app.buttons["clients.addButton"].exists, "\(run.name): the toolbar lost its +")
        XCTAssertFalse(app.buttons["clients.importButton"].exists, "\(run.name): the toolbar repeats Import")
        save(app, run, "1-clients")
        if run.largest {
            XCTAssertTrue(app.scrollUntilVisible(importButton), "\(run.name): Import clients cannot be reached")
            save(app, run, "1b-clients-scrolled")
        } else {
            assertCentered(state, in: app, run: run, screen: "Clients")
        }
        XCTAssertTrue(importButton.exists, "\(run.name): no Import clients")
        XCTAssertEqual(add.frame.width, importButton.frame.width, accuracy: 1, "\(run.name): Add and Import differ")
        assertFullWidth(add, in: app, run: run)
    }

    private func alerts(_ app: XCUIApplication, run: Run) {
        app.openAlertsTab()
        let state = app.element("alerts.empty")
        XCTAssertTrue(state.waitToExist(timeout: 8), "\(run.name): no Alerts empty state")
        // The notifications notice stays at the top; the block is centered in the space under it.
        let notice = ["alerts.permission.turnOn", "alerts.permission.settings"].map { app.buttons[$0] }
            .first { $0.exists }
        if !run.largest { assertCentered(state, in: app, run: run, screen: "Alerts", below: notice) }
        save(app, run, "2-alerts")
    }

    /// Products, Tags and Add-ons, each pushed from More.
    private func moreScreens(_ app: XCUIApplication, run: Run) {
        app.tab(4).tap()
        for (row, state, button, name) in [
            ("more.productsRow", "products.empty", "products.empty.addButton", "3-products"),
            ("more.tagsRow", "tags.empty", "tags.empty.addButton", "4-tags")
        ] {
            let link = app.buttons[row]
            XCTAssertTrue(link.waitToExist(timeout: 5), "\(run.name): no \(row)")
            app.scrollUntilVisible(link)
            link.tap()
            checkState(app, state: state, button: button, run: run, name: name)
            app.goBack()
        }
        let services = app.buttons["more.servicesRow"]
        app.scrollUntilVisible(services)
        services.tap()
        // Under the services list, so at the largest sizes it exists only once scrolled to.
        let addOns = app.buttons["services.addOnsLink"]
        XCTAssertTrue(app.scrollUntilVisible(addOns), "\(run.name): no Add-ons link")
        addOns.tap()
        checkState(app, state: "addOns.empty", button: "addOns.empty.addButton", run: run, name: "5-addons")
        app.goBack()
        app.goBack()
    }

    /// The Calendar's next day off (the seeds work Monday to Friday): centered in the day's page, under the strip.
    private func dayOff(_ app: XCUIApplication, run: Run) {
        app.openCalendarTab()
        let off = SeedWorkingDays.next(working: false).offset
        for _ in 0..<off { app.swipeCalendar(forward: true, rightToLeft: run.rightToLeft) }
        let state = app.element("calendar.dayOff")
        XCTAssertTrue(state.waitToExist(timeout: 8), "\(run.name): no day-off state")
        _ = waitUntilStill(state)
        save(app, run, "7-dayoff")
        let bookAnyway = app.buttons["calendar.dayOff.bookAnyway"]
        if run.largest {
            XCTAssertTrue(app.scrollUntilVisible(bookAnyway), "\(run.name): Book anyway cannot be reached")
            save(app, run, "7-dayoff-scrolled")
        } else {
            let page = app.descendants(matching: .any)
                .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.page.'"))
                .allElementsBoundByIndex.first { $0.frame.minX >= 0 && $0.frame.minX < app.frame.width / 2 }
            let tabs = app.tabBars.firstMatch
            if let page {
                assertCentered(
                    state, top: page.frame.minY, bottom: tabs.exists ? tabs.frame.minY : page.frame.maxY, run: run,
                    screen: "dayOff"
                )
            }
        }
        assertFullWidth(bookAnyway, in: app, run: run)
    }

    private func blockList(_ app: XCUIApplication, run: Run) {
        app.chooseMenuItem(
            "calendar.blockListButton", englishLabel: "Blocked time", from: "calendar.moreMenu",
            opens: app.element("blockList.empty"), timeout: 8
        )
        checkState(
            app, state: "blockList.empty", button: "blockList.emptyAddButton", run: run, name: "6-blocklist",
            inSheet: true
        )
    }

    /// A state that may not be empty in the seed (a default tag, say): then it is noted, not failed.
    private func checkState(
        _ app: XCUIApplication, state identifier: String, button: String, run: Run, name: String, inSheet: Bool = false
    ) {
        let state = app.element(identifier)
        guard state.waitToExist(timeout: 8) else {
            keepNote("\(identifier) is not empty in this seed", named: "\(run.name)-\(name)")
            save(app, run, name)
            return
        }
        save(app, run, name)
        let action = app.buttons[button]
        if run.largest {
            XCTAssertTrue(app.scrollUntilVisible(action), "\(run.name): \(button) cannot be reached")
            save(app, run, "\(name)-scrolled")
        } else {
            assertCentered(state, in: app, run: run, screen: identifier, inSheet: inSheet)
        }
        assertFullWidth(action, in: app, run: run)
    }

    // MARK: - Helpers

    /// The block's middle sits in the upper half of the space between the bars (or under `below`, a view kept above
    /// it, plus the screen's 12 pt spacing), and not against the top. A sheet ends at the window's bottom: the tab bar
    /// under it still exists for the query.
    private func assertCentered(
        _ block: XCUIElement, in app: XCUIApplication, run: Run, screen: String, below: XCUIElement? = nil,
        inSheet: Bool = false, file: StaticString = #filePath, line: UInt = #line
    ) {
        let bar = app.navigationBars.firstMatch
        let tabs = app.tabBars.firstMatch
        let barBottom = bar.exists ? bar.frame.maxY : app.frame.minY
        assertCentered(
            block, top: max(barBottom, below.map { $0.frame.maxY + 12 } ?? barBottom),
            bottom: tabs.exists && !inSheet ? tabs.frame.minY : app.frame.maxY, run: run, screen: screen,
            file: file, line: line
        )
    }

    private func assertCentered(
        _ block: XCUIElement, top: CGFloat, bottom: CGFloat, run: Run, screen: String,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let free = bottom - top
        let middle = block.frame.midY
        keepNote(
            "\(screen): bars \(top)...\(bottom), block \(block.frame.minY)...\(block.frame.maxY)",
            named: "\(run.name)-\(screen)"
        )
        // No room to move (the day off on an iPhone SE; 80 is the screen's and the state's own vertical padding): it
        // starts at the top and scrolls.
        guard block.frame.height + 80 < free else {
            XCTAssertLessThan(block.frame.minY, top + 50, "\(run.name) \(screen): a tall block not at the top")
            return
        }
        XCTAssertLessThanOrEqual(
            middle, top + free / 2 + 2, "\(run.name) \(screen): below the middle", file: file, line: line
        )
        XCTAssertGreaterThan(middle, top + free * 0.3, "\(run.name) \(screen): hugs the top", file: file, line: line)
    }

    private func assertFullWidth(
        _ button: XCUIElement, in app: XCUIApplication, run: Run, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard button.exists else { return }
        XCTAssertEqual(
            button.frame.width, app.frame.width - 2 * Self.gutter, accuracy: 2,
            "\(run.name): \(button.identifier) is not at the full content width", file: file, line: line
        )
    }

    private func save(_ app: XCUIApplication, _ run: Run, _ name: String) {
        // The shot waits until the screen is still: just after a push the toolbar's glass is drawn before its glyph
        // fades in, so a shot taken at once showed Add-ons' + as an empty circle (2026-11-29).
        var last = app.screenshot().pngRepresentation
        _ = waitUntil(timeout: 3) {
            let now = app.screenshot().pngRepresentation
            defer { last = now }
            return now == last
        }
        let shot = keepScreenshot(app, named: "\(run.name)-\(name)")
        guard let folder else { return }
        try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(run.name)-\(name).png"))
    }

    private func waitUntil(timeout: TimeInterval, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
