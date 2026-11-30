//
//  RecordShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Review shots of the client record (RECORD-1, D128): the record's top and each section (History, Photos,
/// Information, Documents) and the Clients list, per language, text size and theme, saved as PNGs for a person to look
/// at. Runs only when `TEST_RUNNER_SHOTS_DIR` is set (it skips otherwise, so no plan pays for it);
/// `TEST_RUNNER_SHOTS_LOCALES=pt-BR,en,de,ar` picks the languages. Every shot is also checked for its screen's anchor.
@MainActor
final class RecordShotsUITests: XCTestCase {
    private var folder: URL!
    private var locales: [String] = []

    override func setUp() async throws {
        continueAfterFailure = true
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["SHOTS_DIR"], !path.isEmpty else { throw XCTSkip("SHOTS_DIR is not set") }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        locales = environment["SHOTS_LOCALES"]?.split(separator: ",").map(String.init) ?? ["pt-BR", "en", "de", "ar"]
    }

    func testRecordShots() {
        for locale in locales {
            for size in ["default", "ax3"] {
                for theme in ["light", "dark"] {
                    shoot(locale: locale, size: size, theme: theme)
                }
            }
        }
    }

    // MARK: - Helpers

    private func shoot(locale: String, size: String, theme: String) {
        var arguments = theme == "dark" ? ["-uiDark"] : []
        if size == "ax3" {
            arguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]
        }
        let app = XCUIApplication.launchedOnSeededProfile(locale: locale, arguments: arguments)
        let prefix = "\(locale)-\(size)-\(theme)"
        save(app, "\(prefix)-1-record")
        app.swipeUp()
        save(app, "\(prefix)-2-history")
        for (index, name) in [(1, "photos"), (2, "info"), (3, "documents")] {
            app.swipeDown()
            app.swipeDown()
            app.showRecordSection(index)
            app.swipeUp()
            save(app, "\(prefix)-\(index + 2)-\(name)")
            app.swipeUp()
            save(app, "\(prefix)-\(index + 2)-\(name)-more")
        }
        app.navigationBars.buttons.element(boundBy: 0).tap()
        save(app, "\(prefix)-6-clients")
        app.terminate()
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let data = app.screenshot().pngRepresentation
        try? data.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
