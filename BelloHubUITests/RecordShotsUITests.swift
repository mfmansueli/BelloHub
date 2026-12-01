//
//  RecordShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Review shots of the client record (RECORD-1, D128, D136): the record's top with its one-row section switch,
/// History, Information and the "What to remember" editor, per language, text size (default, AX1, AX3) and theme,
/// saved as PNGs for a person to look at. Runs only when `TEST_RUNNER_SHOTS_DIR` is set (it skips otherwise, so no
/// plan pays for it); `TEST_RUNNER_SHOTS_LOCALES=pt-BR,en,de,ar` picks the languages.
@MainActor
final class RecordShotsUITests: XCTestCase {
    private var folder: URL!
    private var locales: [String] = []
    private static let sizes: [String: String?] = [
        "1-default": nil, "2-ax1": "UICTContentSizeCategoryAccessibilityM",
        "3-ax3": "UICTContentSizeCategoryAccessibilityXL"
    ]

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
            for size in Self.sizes.keys.sorted() {
                for theme in ["light", "dark"] {
                    shoot(locale: locale, size: size, theme: theme)
                }
            }
        }
    }

    // MARK: - Helpers

    private func shoot(locale: String, size: String, theme: String) {
        var arguments = theme == "dark" ? ["-uiDark"] : []
        if let category = Self.sizes[size] ?? nil {
            arguments += ["-UIPreferredContentSizeCategoryName", category]
        }
        let app = XCUIApplication.launchedOnSeededProfile(locale: locale, arguments: arguments)
        let prefix = "\(locale)-\(size)-\(theme)"
        save(app, "\(prefix)-1-record")
        app.swipeUp()
        save(app, "\(prefix)-2-history")
        app.swipeDown()
        app.swipeDown()
        // At AX3 the switch sits below the fold: a tap where its cell is would land on the tab bar.
        let sections = app.descendants(matching: .any).matching(identifier: "clientRecord.sections").firstMatch
        if app.scrollUntilExists(sections) { app.bringIntoView(sections) }
        app.showRecordSection(2)
        save(app, "\(prefix)-3-info")
        app.swipeUp()
        save(app, "\(prefix)-3-info-more")
        // Photos and Documents too: the tour could not reach them at AX3 (2026-11-30 capture pass).
        for (index, name) in [(1, "5-photos"), (3, "6-documents")] {
            app.swipeDown()
            app.swipeDown()
            if app.scrollUntilExists(sections) { app.bringIntoView(sections) }
            app.showRecordSection(index)
            save(app, "\(prefix)-\(name)")
        }
        app.showRecordSection(2)
        let edit = app.buttons["clientProfile.knowledgeEditButton"]
        if app.scrollUntilExists(edit) {
            app.bringIntoView(edit)
            edit.tap()
            XCTAssertTrue(app.element("clientKnowledge.lists").waitToExist(timeout: 10), "\(prefix): no editor")
            save(app, "\(prefix)-4-remember")
            app.swipeUp()
            save(app, "\(prefix)-4-remember-more")
        }
        app.terminate()
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        app.savePages(name, in: folder)
    }
}
