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
    private static let openPhotoID = "C0FFEE00-0000-4000-8000-00000000B004"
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
        let app = XCUIApplication.launchedOnSeededProfile(
            locale: locale, arguments: arguments + ["-uiRecordPhotos"]
        )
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
            if index == 1 { shootPhotos(app, prefix) }
        }
        app.showRecordSection(2)
        let edit = app.buttons["clientProfile.knowledge.allergies"]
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

    /// D143: a tile's long-press menu, the viewer with its "Type" row, and the visit details' photos card.
    private func shootPhotos(_ app: XCUIApplication, _ prefix: String) {
        let locked = XCUIApplication.lockedRecordID
        let create = app.buttons["clientRecord.photos.createPost.\(locked)"]
        if app.scrollUntilExists(create) {
            app.bringIntoView(create)
            save(app, "\(prefix)-5-photos-pair")
        }
        let sessions = app.buttons["clientRecord.photos.createPost.sessions.C0FFEE00-0000-4000-8000-00000000B104"]
        if app.scrollUntilExists(sessions) {
            app.bringIntoView(sessions)
            save(app, "\(prefix)-5-photos-sessions")
        }
        for _ in 0..<8 where !app.buttons["clientRecord.photos.photo.\(Self.openPhotoID)"].isHittable {
            app.swipeDown()
        }
        let tile = app.buttons["clientRecord.photos.photo.\(Self.openPhotoID)"]
        guard tile.exists, tile.isHittable else { return }
        tile.press(forDuration: 1.2)
        // One picture: the page capture scrolls, and scrolling closes the menu.
        saveScreen(app, "\(prefix)-5-photos-menu")
        // A tap away from the menu closes it (one on the status bar did not).
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.3)).tap()
        XCTAssertTrue(tile.waitToBeHittable(timeout: 5), "\(prefix): the menu did not close")
        tile.tap()
        if app.element("photoViewer.pages").waitToExist(timeout: 10) {
            save(app, "\(prefix)-5-photos-viewer")
            app.tapButton("photoViewer.closeButton")
        }
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        app.savePages(name, in: folder)
    }

    private func saveScreen(_ app: XCUIApplication, _ name: String) {
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
