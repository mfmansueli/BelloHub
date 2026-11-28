//
//  AvatarFramingUITests.swift
//  BelloHubUITests
//

import XCTest

/// PHOTO-2, Move and scale: her photo (`-uiAvatarPhoto`, a 1600 x 1000 photo) opens in the step from More's photo
/// menu with Adjust framing; a pinch zooms it, Choose saves the framed square and the step closes; reopened, the saved
/// photo is that square. Cancel saves nothing. Each test leaves a screenshot of the step; with
/// `TEST_RUNNER_BELLO_SHOTS_DIR` set they are also written there as PNG files for review.
@MainActor
final class AvatarFramingUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAdjustFramingZoomsAndSavesTheFramedSquare() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"])
        let photo = openFraming(app)
        XCTAssertEqual(photo.value as? String, "Zoom 100%")
        keepScreenshot(app, "framing-en-start")

        photo.pinch(withScale: 2.5, velocity: 2)
        XCTAssertTrue(waitUntil { (photo.value as? String) != "Zoom 100%" }, "the pinch did not zoom")
        keepScreenshot(app, "framing-en-zoomed")
        app.buttons["avatarFraming.choose"].tap()
        XCTAssertTrue(photo.waitToVanish(timeout: 5), "Choose did not close the step")

        // The saved photo is the framed square: it opens whole, at 100 %.
        let reopened = openFraming(app)
        XCTAssertEqual(reopened.value as? String, "Zoom 100%")
        keepScreenshot(app, "framing-en-reopened")
        app.buttons["avatarFraming.cancel"].tap()
        XCTAssertTrue(reopened.waitToVanish(timeout: 5), "Cancel did not close the step")
        keepScreenshot(app, "framing-en-more-after")
    }

    /// pt-BR, a long language (French) and right to left (Arabic): the menu item and the step's title.
    func testTheStepReadsInOtherLanguages() {
        for locale in ["pt-BR", "fr", "ar"] {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"]
            )
            openMenu(app)
            keepScreenshot(app, "framing-\(locale)-menu")
            app.tapButton("more.profileCard.photo.adjust")
            XCTAssertTrue(app.element("avatarFraming.photo").waitToExist(timeout: 8), "no step in \(locale)")
            keepScreenshot(app, "framing-\(locale)-step")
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
