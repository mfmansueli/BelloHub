//
//  AvatarFramingUITests.swift
//  BelloHubUITests
//

import XCTest

/// PHOTO-2, Move and scale: her photo and the seeded client's (`-uiAvatarPhoto`: the centre square of a 1600 x 1000
/// photo, the whole photo kept beside it) open in the step from the photo menu's reframe item; a pinch zooms, Choose
/// saves the framed square and the step closes; reopened, the whole photo shows again where she left it, and zooms out
/// past the saved square. Cancel saves nothing. Each test leaves screenshots; with `TEST_RUNNER_BELLO_SHOTS_DIR` set
/// they are also written there as PNG files for review.
@MainActor
final class AvatarFramingUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAdjustFramingOpensTheWholePhotoWhereSheLeftIt() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"])
        let photo = openFraming(app)
        XCTAssertEqual(photo.value as? String, "Zoom 100%")
        keepScreenshot(app, "framing-en-start")

        let chosen = zoomIn(photo)
        keepScreenshot(app, "framing-en-zoomed")
        app.buttons["avatarFraming.choose"].tap()
        XCTAssertTrue(photo.waitToVanish(timeout: 5), "Choose did not close the step")

        // Saved with the whole photo beside it: it reopens where she left it, and zooms out past the saved square.
        let reopened = reopenOnceSaved(app, circle: "more.profileCard.photo", expecting: chosen) {
            openFraming(app)
        }
        XCTAssertEqual(reopened.value as? String, chosen, "the saved framing did not come back")
        keepScreenshot(app, "framing-en-reopened")
        reopened.pinch(withScale: 0.2, velocity: -2)
        XCTAssertTrue(waitUntil { (reopened.value as? String) == "Zoom 100%" }, "could not zoom out to the whole photo")
        keepScreenshot(app, "framing-en-zoomed-out")
        app.buttons["avatarFraming.cancel"].tap()
        XCTAssertTrue(reopened.waitToVanish(timeout: 5), "Cancel did not close the step")
        keepScreenshot(app, "framing-en-more-after")
    }

    /// The same path from a client's record (Ana Costa, `-uiSeed clientWithHealth`): her circle, the reframe item,
    /// a pinch, Choose; the record shows the new square and reopening shows that framing.
    func testAClientsPhotoIsReframedFromHerRecord() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clientWithHealth", "-uiAvatarPhoto"]
        )
        app.openClientsTab()
        XCTAssertTrue(app.waitForClientRow(timeout: 15), "no client row")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no client record")
        keepScreenshot(app, "framing-client-record-before")

        let photo = openClientFraming(app)
        XCTAssertEqual(photo.value as? String, "Zoom 100%")
        keepScreenshot(app, "framing-client-start")
        let chosen = zoomIn(photo)
        app.buttons["avatarFraming.choose"].tap()
        XCTAssertTrue(photo.waitToVanish(timeout: 5), "Choose did not close the step")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5), "not back on the record")

        let reopened = reopenOnceSaved(app, circle: "clientProfile.photoMenu", expecting: chosen) {
            openClientFraming(app)
        }
        XCTAssertEqual(reopened.value as? String, chosen, "the client's new framing was not saved")
        keepScreenshot(app, "framing-client-reopened")
        app.buttons["avatarFraming.cancel"].tap()
        XCTAssertTrue(reopened.waitToVanish(timeout: 5))
        keepScreenshot(app, "framing-client-record-after")
    }

    /// The reframe item stays on one line in every localization (the owner rejects a word broken across lines): its
    /// row is no taller than View photo's. Screenshots of the menu and the step in pt-BR, German and Arabic.
    func testTheReframeItemFitsOneLineInEveryLanguage() {
        let shown: Set = ["pt-BR", "de", "ar"]
        let locales = [
            "pt-BR", "de", "ar", "en", "en-GB", "pt-PT", "es-MX", "es-419", "es", "it", "fr", "tr", "id", "hi"
        ]
        for locale in locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"]
            )
            openMenu(app)
            let adjust = app.buttons["more.profileCard.photo.adjust"]
            let view = app.buttons["more.profileCard.photo.view"]
            XCTAssertTrue(view.exists, "no View photo in \(locale)")
            XCTAssertLessThanOrEqual(
                adjust.frame.height, view.frame.height + 1, "the reframe item wraps in \(locale): \(adjust.label)"
            )
            if shown.contains(locale) {
                keepScreenshot(app, "framing-\(locale)-menu")
                adjust.tap()
                XCTAssertTrue(app.element("avatarFraming.photo").waitToExist(timeout: 8), "no step in \(locale)")
                keepScreenshot(app, "framing-\(locale)-step")
            }
            app.terminate()
        }
    }

    func testChoosingFromTheLibraryOpensTheStep() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        app.tab(4).tap()
        app.tapButton("more.profileCard.photo")
        app.tapButton("more.profileCard.photo.library")
        // The system picker runs out of process: wait for its grid (a photo is an image larger than an icon), else skip
        // on a simulator with an empty library.
        guard let first = waitForPickerPhoto(app) else {
            keepScreenshot(app, "framing-library-picker")
            throw XCTSkip("the simulator's photo library shows no photo to pick")
        }
        first.tap()
        let photo = app.element("avatarFraming.photo")
        if !photo.waitToExist(timeout: 10), let folder = ProcessInfo.processInfo.environment["BELLO_SHOTS_DIR"] {
            let url = URL(fileURLWithPath: folder).appendingPathComponent("library-tree.txt")
            try? app.debugDescription.write(to: url, atomically: true, encoding: .utf8)
        }
        XCTAssertTrue(photo.exists, "a picked photo did not open Move and scale")
        keepScreenshot(app, "framing-library-step")
        app.buttons["avatarFraming.cancel"].tap()
        XCTAssertTrue(photo.waitToVanish(timeout: 5))
    }

    // MARK: - Helpers

    private func openMenu(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "no Home")
        app.tab(4).tap()
        app.tapButton("more.profileCard.photo")
        let adjust = app.buttons["more.profileCard.photo.adjust"]
        XCTAssertTrue(adjust.waitToExist(timeout: 5), "no Adjust framing")
        // The menu grows in from the circle; a screenshot taken before it settles is a blur.
        var frame = CGRect.null
        _ = waitUntil {
            let now = adjust.frame
            defer { frame = now }
            return now == frame
        }
    }

    /// Pinches the photo in until it zooms, and returns the zoom it reads then.
    private func zoomIn(_ photo: XCUIElement) -> String? {
        photo.pinch(withScale: 2.5, velocity: 2)
        XCTAssertTrue(waitUntil { (photo.value as? String) != "Zoom 100%" }, "the pinch did not zoom")
        return photo.value as? String
    }

    /// Choose closes the step at once and saves a moment later; until then the step would still open the old framing,
    /// so it is reopened until it shows `value` (or the time runs out and the caller's check fails).
    /// While it saves, the circle is disabled; the wait for it covers a save already under way.
    private func reopenOnceSaved(
        _ app: XCUIApplication, circle: String, expecting value: String?, open: () -> XCUIElement
    ) -> XCUIElement {
        let button = app.buttons[circle]
        _ = waitUntil { button.exists && button.isEnabled }
        var photo = open()
        let deadline = Date().addingTimeInterval(10)
        while (photo.value as? String) != value && Date() < deadline {
            app.buttons["avatarFraming.cancel"].tap()
            XCTAssertTrue(photo.waitToVanish(timeout: 5))
            _ = waitUntil { button.isEnabled }
            photo = open()
        }
        return photo
    }

    private func openClientFraming(_ app: XCUIApplication) -> XCUIElement {
        app.tapButton("clientProfile.photoMenu")
        app.tapButton("clientProfile.photoMenu.adjust")
        let photo = app.element("avatarFraming.photo")
        XCTAssertTrue(photo.waitToExist(timeout: 8), "the reframe item did not open Move and scale")
        return photo
    }

    private func openFraming(_ app: XCUIApplication) -> XCUIElement {
        if !app.buttons["more.profileCard.photo"].exists { openMenu(app) } else {
            app.tapButton("more.profileCard.photo")
        }
        app.tapButton("more.profileCard.photo.adjust")
        let photo = app.element("avatarFraming.photo")
        XCTAssertTrue(photo.waitToExist(timeout: 8), "Adjust framing did not open Move and scale")
        return photo
    }

    private func waitForPickerPhoto(_ app: XCUIApplication) -> XCUIElement? {
        var found: XCUIElement?
        _ = waitUntil(timeout: 15) {
            found = app.images.allElementsBoundByIndex.first { $0.frame.width > 80 && $0.frame.height > 80 }
            return found != nil
        }
        return found
    }

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let shot = app.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        add(attachment)
        if let folder = ProcessInfo.processInfo.environment["BELLO_SHOTS_DIR"] {
            let url = URL(fileURLWithPath: folder).appendingPathComponent("\(name).png")
            try? shot.pngRepresentation.write(to: url)
        }
    }

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
