//
//  ClientFlowsTourUITests.swift
//  BelloHubUITests
//

import XCTest

/// CAP-1: a photographic tour of every screen about the client, in Brazilian Portuguese, so a prototype can be checked
/// against the app as it is today. One walk per area (the visit flow, the visit details, the client record, More ›
/// Clients); each screen, sheet, dialog and step it reaches is kept as an attachment named
/// `tour-<area>-<NN>-<screen>`, dark, plus light for the main screen of each area.
///
/// It proves nothing: a step it cannot reach is listed in the `tour-<area>-missed` note instead of failing, so one
/// run keeps every shot it can. Long and evidence only, so it is in the Audit plan and Full skips it.
@MainActor
final class ClientFlowsTourUITests: XCTestCase {
    static let locale = "pt-BR"
    static let ana = "C0FFEE00-0000-4000-8000-00000000A001"
    static let draftRecord = "C0FFEE00-0000-4000-8000-00000000A003"
    static let pendingAppointment = "C0FFEE00-0000-4000-8000-00000000A004"

    var area = ""
    var count = 0
    var missed: [String] = []

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testTreatmentFlow() {
        begin("treatment")
        walkTreatmentEntryPoints()
        walkTreatmentForm()
        walkTreatmentPhotos()
        walkTreatmentSaved()
        walkTreatmentReaction()
        walkTreatmentVoice()
        walkTreatmentFromRecord()
        finish()
    }

    func testVisitDetail() {
        begin("visit")
        walkVisitDetail()
        walkVisitSheets()
        walkRecordHistory()
        finish()
    }

    func testClientRecord() {
        begin("record")
        walkRecordSections()
        walkRecordCards()
        walkRecordMenu()
        walkHealth()
        finish()
    }

    func testMoreClients() {
        begin("more")
        walkRecordFields()
        walkRecordFieldSheets()
        walkFormTemplates()
        walkPersonalization()
        walkTags()
        walkImport()
        finish()
    }
}

// MARK: - Helpers

extension ClientFlowsTourUITests {
    func begin(_ name: String) {
        area = name
        count = 0
        missed = []
    }

    func finish() {
        keepNote(missed.isEmpty ? "nothing missed" : missed.joined(separator: "\n"), named: "tour-\(area)-missed")
    }

    /// Launches in pt-BR, dark unless `light`.
    func launch(_ arguments: [String], light: Bool = false) -> XCUIApplication {
        XCUIApplication.launchedForUITests(locale: Self.locale, arguments: arguments + (light ? [] : ["-uiDark"]))
    }

    /// The treatment flow opened directly, as `launchedOnTreatmentFlow` does, with the theme.
    func launchFlow(voice: Bool = false, light: Bool = false) -> XCUIApplication {
        var arguments = [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
        ]
        if voice { arguments += ["-uiVoice", "scripted"] }
        return launch(arguments, light: light)
    }

    /// Ana Costa's record, from the Clients tab.
    func launchProfile(light: Bool = false, extra: [String] = []) -> XCUIApplication {
        let app = launch(["-uiSeed", "clientWithHealth", "-uiRecords"] + extra, light: light)
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        if row.waitToExist(timeout: 15) { row.tap() } else { miss("clients row") }
        if !app.staticTexts["clientProfile.name"].waitToExist(timeout: 10) { miss("client profile") }
        return app
    }

    /// Keeps one screenshot, numbered in the order of the walk, after the screen has settled.
    func shot(_ app: XCUIApplication, _ name: String, light: Bool = false) {
        count += 1
        let number = String(format: "%02d", count)
        RunLoop.current.run(until: Date().addingTimeInterval(0.6))
        keepScreenshot(app, named: "tour-\(area)-\(number)-\(name)\(light ? "-light" : "")")
    }

    func miss(_ what: String) {
        missed.append(what)
    }

    /// Any element with this identifier, a button first.
    func find(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        let button = app.buttons[identifier].firstMatch
        return button.exists ? button : app.descendants(matching: .any)[identifier].firstMatch
    }

    /// Waits for an element; notes it when it never comes.
    @discardableResult
    func wait(_ app: XCUIApplication, _ identifier: String, timeout: TimeInterval = 10) -> Bool {
        if app.descendants(matching: .any)[identifier].firstMatch.waitToExist(timeout: timeout) { return true }
        miss("no \(identifier)")
        return false
    }

    /// Taps the element with this identifier when it shows within `timeout`, scrolling it clear of the bars first.
    @discardableResult
    func tap(_ app: XCUIApplication, _ identifier: String, timeout: TimeInterval = 8, scroll: Bool = true) -> Bool {
        let any = app.descendants(matching: .any)[identifier].firstMatch
        guard any.waitToExist(timeout: timeout) else {
            miss("no \(identifier) to tap")
            return false
        }
        let element = find(app, identifier)
        if scroll { app.scrollAboveBottomBar(element) }
        element.tap()
        return true
    }

    /// Taps the first element whose identifier starts with `prefix`.
    @discardableResult
    func tap(_ app: XCUIApplication, prefix: String, timeout: TimeInterval = 8) -> Bool {
        let element = app.element(withPrefix: prefix)
        guard element.waitToExist(timeout: timeout) else {
            miss("no \(prefix)* to tap")
            return false
        }
        app.scrollAboveBottomBar(element)
        element.tap()
        return true
    }

    /// Scrolls down `pages` times, a shot after each.
    func scrollShots(_ app: XCUIApplication, _ name: String, pages: Int) {
        for page in 1...pages {
            app.swipeUp()
            shot(app, "\(name)-scroll\(page)")
        }
    }

    /// Closes a sheet with the first of `buttons` that is there, or by dragging it down.
    func close(_ app: XCUIApplication, _ buttons: [String] = []) {
        app.dismissKeyboard()
        for identifier in buttons where app.buttons[identifier].firstMatch.exists {
            app.buttons[identifier].firstMatch.tap()
            RunLoop.current.run(until: Date().addingTimeInterval(0.8))
            return
        }
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12))
        top.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
    }

    /// Opens the client record's ⋯ menu and picks an item; notes it when it is not offered.
    @discardableResult
    func recordMenu(_ app: XCUIApplication, _ item: String) -> Bool {
        tap(app, "clientRecord.menu", scroll: false)
        let entry = app.buttons[item].firstMatch
        for _ in 0..<2 where !entry.waitToExist(timeout: 2) {
            app.collectionViews.firstMatch.swipeUp()
        }
        guard entry.exists else {
            miss("menu item \(item)")
            close(app)
            return false
        }
        entry.tap()
        return true
    }

    /// Swipes a row to the leading side to show its swipe actions.
    func swipeRow(_ element: XCUIElement) {
        guard element.exists else { return }
        element.swipeLeft()
    }
}
