//
//  SheetSurfaceAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// SHEET-1: every sheet, full-screen cover and pushed screen of the app is one surface from edge to edge. The owner saw
/// grey strips down both sides of the import result (2026-11-29): the screen's `Palette.bg` covered only a column in
/// the middle and the sheet's own grey showed on the sides. This sweep opens each presentation in turn and reads the
/// pixels of the two edge columns of the body (below the navigation bar, above the bottom bars): both must be
/// `Palette.bg`. XCUITest reports no colors, so the pixels come from the screenshot (`ScreenPixels`).
///
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder>` also saves `<theme>-<name>.png` and `table.md` (presentation, strips yes or
/// no); `TEST_RUNNER_SHEET_THEMES=dark,light` picks the themes (dark by default), `TEST_RUNNER_SHEET_ONLY` the screens.
/// Long: it is in the Audit plan.
@MainActor
final class SheetSurfaceAuditUITests: XCTestCase {
    private var folder: URL?
    private var table: [String] = []

    override func setUp() async throws {
        continueAfterFailure = true
        if let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            folder = url
        }
    }

    func testEveryPresentationIsOneSurfaceEdgeToEdge() {
        let themes = (ProcessInfo.processInfo.environment["SHEET_THEMES"] ?? "dark")
            .split(separator: ",").map(String.init)
        table = ["| theme | presentation | screen | strips or narrow column |", "|---|---|---|---|"]
        for theme in themes {
            for visit in Self.sheets + Self.covers + Self.pushes where Self.isChosen(visit) {
                look(at: visit, theme: theme)
            }
        }
        let report = table.joined(separator: "\n")
        let attachment = XCTAttachment(string: report)
        attachment.name = "table"
        attachment.lifetime = .keepAlways
        add(attachment)
        if let folder {
            try? report.write(to: folder.appendingPathComponent("table.md"), atomically: true, encoding: .utf8)
        }
    }

    // MARK: - Helpers

    /// `TEST_RUNNER_SHEET_ONLY=import,new-client` narrows a run to the screens whose names start with those words (the
    /// small-iPhone pass); every screen by default.
    private static func isChosen(_ visit: SheetSurfaceVisit) -> Bool {
        guard let only = ProcessInfo.processInfo.environment["SHEET_ONLY"], !only.isEmpty else { return true }
        return only.split(separator: ",").contains { visit.name.hasPrefix($0) }
    }

    private func look(at visit: SheetSurfaceVisit, theme: String) {
        let app = XCUIApplication.launchedForUITests(arguments: visit.arguments + (theme == "dark" ? ["-uiDark"] : []))
        // Home builds its quick actions after the greeting; a tap before that found a button with no frame yet.
        if visit.arguments.contains("-uiHome") { _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10) }
        visit.open(app)
        let reached = app.element(visit.ready).waitToExist(timeout: 10)
        if reached { waitUntilSettled(app.element(visit.ready)) }
        let shot = app.screenshot()
        let name = "\(theme)-\(visit.name)"
        if let folder { try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(name).png")) }
        guard reached else {
            table.append("| \(theme) | \(visit.kind.rawValue) | \(visit.name) | not reached |")
            keep(shot, name)
            XCTFail("\(visit.name): \(visit.ready) did not show")
            app.terminate()
            return
        }
        // A sheet at a partial height floats inside the screen's edges with the screen behind it above, so its own
        // edges are read, from the ready element down; the system draws it narrower than the screen on purpose.
        let top = visit.isPartial ? app.element(visit.ready).frame.minY : 150
        let inset: CGFloat = visit.isPartial ? 14 : 1
        let strips = visit.reachesEdges ? [] : app.stripSides(in: shot, theme: theme, from: top, inset: inset)
        var problems = strips.map { "strip on the \($0) edge" }
        if !visit.isPartial, app.mainScrollViewIsNarrow { problems.append("scroll view narrower than the screen") }
        let verdict = visit.reachesEdges ? "edge content" : problems.isEmpty ? "no" : problems.joined(separator: ", ")
        table.append("| \(theme) | \(visit.kind.rawValue) | \(visit.name) | \(verdict) |")
        if !problems.isEmpty {
            keep(shot, name)
            XCTFail("\(visit.name) (\(theme)): \(problems.joined(separator: ", "))")
        }
        app.terminate()
    }

    /// A sheet's content exists while the sheet still slides up, and a screenshot then caught the screen behind above
    /// it (quick access, a quick reply): the shot waits until the element has kept its place for two looks in a row.
    private func waitUntilSettled(_ element: XCUIElement) {
        var last = CGRect.null
        var steady = 0
        _ = XCUIElement.poll(timeout: 3) {
            let now = element.frame
            steady = now == last ? steady + 1 : 0
            last = now
            return steady >= 2
        }
    }

    private func keep(_ shot: XCUIScreenshot, _ name: String) {
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
    }
}
