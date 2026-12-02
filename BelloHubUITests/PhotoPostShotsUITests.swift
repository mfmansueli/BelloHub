//
//  PhotoPostShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Review shots of the post editor (D143j-l): every template, the rows under the preview, Hide face and the page
/// without photos, per language, text size (default, AX3) and theme, saved as PNGs for a person to compare with the
/// canvas. Runs only when `TEST_RUNNER_SHOTS_DIR` is set; `TEST_RUNNER_SHOTS_LOCALES=pt-BR,en` picks the languages.
@MainActor
final class PhotoPostShotsUITests: XCTestCase {
    private var folder: URL!
    private var locales: [String] = []
    private static let sizes: [String: String?] = ["1-default": nil, "2-ax3": "UICTContentSizeCategoryAccessibilityXL"]
    private static let templates = ["sideBySide", "split", "carousel", "progress", "dark", "story"]
    /// Eyes, Face, Brush: the segments after None.
    private static let hiding = [(1, "eyes"), (2, "face"), (3, "brush")]

    override func setUp() async throws {
        continueAfterFailure = true
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["SHOTS_DIR"], !path.isEmpty else { throw XCTSkip("SHOTS_DIR is not set") }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        locales = environment["SHOTS_LOCALES"]?.split(separator: ",").map(String.init) ?? ["pt-BR", "en"]
    }

    func testPostShots() {
        for locale in locales {
            for size in Self.sizes.keys.sorted() {
                for theme in ["light", "dark"] {
                    shootEditor(locale: locale, size: size, theme: theme)
                }
            }
        }
    }

    func testPostShotsWithoutAFaceOrPhotos() {
        for locale in locales {
            var app = launch(locale: locale, size: "1-default", theme: "light", photos: 2, faces: "none")
            if app.buttons["photoPost.shareButton"].waitToExist(timeout: 30) {
                chooseHiding(1, in: app)
                _ = app.element("photoPost.hide.notFound").waitToExist(timeout: 10)
                shot("\(locale)-no-face")
            }
            app.terminate()
            app = launch(locale: locale, size: "1-default", theme: "light", photos: 0, faces: "none")
            _ = app.element("photoPost.empty").waitToExist(timeout: 30)
            shot("\(locale)-no-photos")
            app.terminate()
        }
    }

    // MARK: - Helpers

    private func shootEditor(locale: String, size: String, theme: String) {
        let prefix = "\(locale)-\(size)-\(theme)"
        let app = launch(locale: locale, size: size, theme: theme, photos: 4, faces: "found")
        defer { app.terminate() }
        guard app.buttons["photoPost.shareButton"].waitToExist(timeout: 30) else {
            XCTFail("\(prefix): the editor did not open")
            return
        }
        app.savePages("\(prefix)-1-editor", in: folder)
        for template in Self.templates {
            let button = app.buttons["photoPost.template.\(template)"]
            guard app.scrollUntilExists(button) else { continue }
            app.bringIntoView(button)
            // The row scrolls sideways: at AX3 the next template starts past the screen's edge.
            let strip = app.descendants(matching: .any).matching(identifier: "photoPost.templates").firstMatch
            for _ in 0..<4 where !button.isHittable { strip.swipeLeft() }
            button.tap()
            shot("\(prefix)-2-\(template)")
        }
        for (index, name) in Self.hiding {
            chooseHiding(index, in: app)
            shot("\(prefix)-3-\(name)-row")
            app.swipeDown()
            app.swipeDown()
            shot("\(prefix)-3-\(name)")
        }
    }

    private func chooseHiding(_ index: Int, in app: XCUIApplication) {
        app.scrollAboveBottomBar(app.descendants(matching: .any).matching(identifier: "photoPost.hide").firstMatch)
        app.chooseSegment("photoPost.hide", index: index)
    }

    private func launch(
        locale: String, size: String, theme: String, photos: Int, faces: String
    ) -> XCUIApplication {
        XCUIApplication.launchedForUITests(locale: locale, textSize: Self.sizes[size] ?? nil, arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "photoPost", "-uiPostPhotos", "\(photos)", "-uiFaces", faces
        ] + (theme == "dark" ? ["-uiDark"] : []))
    }

    private func shot(_ name: String) {
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
