//
//  CameraUITests.swift
//  BelloHubUITests
//

import XCTest

/// The camera of "Register visit" (D143) with the scripted camera (`-uiCamera scripted`, its measures from
/// `-uiCameraState`): the kind chosen for her, the After matched to its Before, the earlier photo over the picture,
/// the review, and the states the iPhone measures. Simulators have no camera, so a real one is checked on an iPhone
/// by hand.
@MainActor
final class CameraUITests: XCTestCase {
    private let capture = "treatmentFlow.camera.captureButton"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// Before first, then After: the light held, the earlier photo over the picture, the last photo one tap away.
    func testTheAfterFollowsItsBefore() {
        let app = openCamera()
        XCTAssertTrue(kind(app).hasPrefix("Before"), "the first photo of a visit is a Before")
        XCTAssertFalse(app.element("treatmentFlow.camera.matched").exists)
        XCTAssertFalse(app.buttons["treatmentFlow.camera.referenceToggle"].exists, "no earlier photo to lay over it")
        XCTAssertFalse(app.buttons["treatmentFlow.camera.lastPhoto"].exists)
        XCTAssertFalse(app.buttons["treatmentFlow.camera.zoomToggle"].exists, "this iPhone has no 2x")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.galleryButton"].isHittable)
        takeAndSave(app)

        reopen(app)
        XCTAssertTrue(kind(app).hasPrefix("After"), "once there is a Before, the next is an After")
        XCTAssertTrue(app.element("treatmentFlow.camera.matched").waitToExist(timeout: 5), "the Before's light is held")
        let toggle = app.buttons["treatmentFlow.camera.referenceToggle"]
        XCTAssertTrue(toggle.waitToExist(timeout: 5) && toggle.isSelected, "the Before lies over the picture")

        app.buttons["treatmentFlow.camera.lastPhoto"].tap()
        let close = app.buttons["photoViewer.closeButton"]
        XCTAssertTrue(close.waitToExist(timeout: 10), "the last photo opens")
        close.tap()
        XCTAssertTrue(app.buttons[capture].waitToBeHittable(timeout: 10))

        choose("progress", "Progress", from: "treatmentFlow.camera.kindPicker", in: app)
        XCTAssertTrue(app.element("treatmentFlow.camera.matched").waitToVanish(timeout: 5), "automatic light again")
    }

    /// On the review the kind can be changed, and Retake goes back to the camera.
    func testTheReviewChangesTheKindAndRetakes() {
        let app = openCamera()
        app.tapButton(capture)
        let reviewKind = app.buttons["treatmentFlow.camera.reviewKind"]
        XCTAssertTrue(reviewKind.waitToExist(timeout: 10))
        XCTAssertTrue(reviewKind.label.hasPrefix("Before photo"), reviewKind.label)
        app.tapButton("treatmentFlow.camera.retakeButton")
        XCTAssertTrue(app.buttons[capture].waitToExist(timeout: 10), "Retake opens the camera")

        app.tapButton(capture)
        choose("progress", "Progress", from: "treatmentFlow.camera.reviewKind", in: app)
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { reviewKind.label.hasPrefix("Progress photo") }, reviewKind.label)
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
        reopen(app)
        XCTAssertTrue(kind(app).hasPrefix("Before"), "a Progress photo leaves the Before to be taken")
    }

    /// The notice is there while the room is dark and goes with the flash on.
    func testLowLightComesAndGoes() {
        let app = openCamera(state: "lowLight")
        let notice = app.element("treatmentFlow.camera.lowLight")
        XCTAssertTrue(notice.waitToExist(timeout: 10))
        let flash = app.buttons["treatmentFlow.camera.flashToggle"]
        flash.tap()
        XCTAssertTrue(notice.waitToVanish(timeout: 5), "enough light: no notice")
        XCTAssertTrue(flash.isSelected)
        flash.tap()
        XCTAssertTrue(notice.waitToExist(timeout: 5))
        XCTAssertFalse(flash.isSelected)
    }

    /// A hand that never stops still gets its photo; 2x turns on where the iPhone has it.
    func testAShakyHandStillTakesThePhoto() {
        let app = openCamera(state: "shaky,tilted,zoom")
        let zoom = app.buttons["treatmentFlow.camera.zoomToggle"]
        XCTAssertTrue(zoom.waitToExist(timeout: 5))
        zoom.tap()
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { zoom.isSelected })
        app.tapButton(capture)
        XCTAssertTrue(app.element("treatmentFlow.camera.reviewScreen").waitToExist(timeout: 10))
    }

    /// How to line up is said once, the first time there is a photo to line up with.
    func testTheAlignmentTipShowsOnce() {
        let app = openCamera(state: "tip")
        takeAndSave(app)
        reopen(app)
        let tip = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", Self.tipWords)).firstMatch
        XCTAssertTrue(tip.waitToExist(timeout: 10), "the tip shows the first time")
        // The tip is a popover: a tap outside closes it.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap()
        XCTAssertTrue(tip.waitToVanish(timeout: 5))
        app.tapButton("treatmentFlow.camera.closeButton")
        reopen(app)
        XCTAssertTrue(app.buttons["treatmentFlow.camera.referenceToggle"].waitToExist(timeout: 5))
        XCTAssertFalse(tip.waitToExist(timeout: 3), "once only")
    }

    /// D143b: the picture is the full width at 3:4 at the default size and at AX5, with the shutter under it.
    func testThePictureNeverShrinks() {
        for size in [nil, "UICTContentSizeCategoryAccessibilityXXXL"] {
            let app = openCamera(textSize: size)
            let picture = app.element("treatmentFlow.camera.preview").frame
            XCTAssertEqual(picture.width, app.windows.firstMatch.frame.width, accuracy: 1, size ?? "default")
            XCTAssertEqual(picture.height, picture.width * 4 / 3, accuracy: 1, size ?? "default")
            let shutter = app.buttons[capture]
            XCTAssertTrue(shutter.isHittable, size ?? "default")
            XCTAssertGreaterThanOrEqual(shutter.frame.minY, picture.maxY - 1, size ?? "default")
            XCTAssertTrue(app.buttons["treatmentFlow.camera.kindPicker"].isHittable, size ?? "default")
            app.terminate()
        }
    }

    // MARK: - Shots

    /// Screenshots of every state, at the default size and AX3 (not committed):
    /// TEST_RUNNER_SCREENSHOT_DIR=<folder> scripts/test.sh only BelloHubUITests/CameraUITests
    func testShots() throws {
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] else {
            throw XCTSkip("set SCREENSHOT_DIR to capture the camera")
        }
        continueAfterFailure = true
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for locale in ["pt-BR", "de", "ar"] {
            for size in [nil, "UICTContentSizeCategoryAccessibilityL"] {
                try shootStates(locale: locale, textSize: size) { name in
                    let tag = "\(locale)-\(size == nil ? "default" : "ax3")-\(name).png"
                    try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent(tag))
                }
            }
        }
    }

    private func shootStates(locale: String, textSize: String?, shot: (String) throws -> Void) throws {
        let app = openCamera(state: "tilted,zoom,lowLight", textSize: textSize, locale: locale)
        defer { app.terminate() }
        _ = app.element("treatmentFlow.camera.lowLight").waitToExist(timeout: 5)
        try shot("1-before-low-light")
        app.tapButton("treatmentFlow.camera.flashToggle")
        _ = app.element("treatmentFlow.camera.lowLight").waitToVanish(timeout: 5)
        try shot("2-before-flash")
        app.tapButton(capture)
        XCTAssertTrue(app.element("treatmentFlow.camera.reviewScreen").waitToExist(timeout: 10))
        try shot("3-review")
        app.swipeUp()
        try shot("4-review-bottom")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
        reopen(app)
        _ = app.element("treatmentFlow.camera.matched").waitToExist(timeout: 5)
        try shot("5-after")
        app.tapButton("treatmentFlow.camera.kindPicker")
        _ = app.element("treatmentFlow.camera.kind.progress").waitToExist(timeout: 3)
        try shot("6-kind-menu")
    }

    // MARK: - Helpers

    private static let tipWords = "Line up the outline with the last photo"

    private func openCamera(state: String? = nil, textSize: String? = nil, locale: String? = nil) -> XCUIApplication {
        var arguments = [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
        ]
        if let state { arguments += ["-uiCameraState", state] }
        let app = XCUIApplication.launchedForUITests(locale: locale, textSize: textSize, arguments: arguments)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        reopen(app)
        return app
    }

    private func reopen(_ app: XCUIApplication) {
        let take = app.buttons["treatmentFlow.photos.takeButton"]
        XCTAssertTrue(take.waitToExist(timeout: 10))
        app.scrollAboveBottomBar(take)
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons[capture].waitToExist(timeout: 15))
    }

    private func takeAndSave(_ app: XCUIApplication) {
        app.tapButton(capture)
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
    }

    private func kind(_ app: XCUIApplication) -> String { app.buttons["treatmentFlow.camera.kindPicker"].label }

    /// Chooses a kind in the menu behind `trigger`; a tap while the menu still grows does nothing, so it is tried
    /// again.
    private func choose(_ kind: String, _ englishLabel: String, from trigger: String, in app: XCUIApplication) {
        let button = app.buttons[trigger]
        for _ in 0 ..< 3 {
            let item = app.menuItem("treatmentFlow.camera.kind.\(kind)", englishLabel: englishLabel)
            if !item.exists { button.tap() }
            guard item.waitToBeHittable(timeout: 5) else { continue }
            item.tap()
            if XCUIElement.poll(timeout: 5, { button.label.hasPrefix(englishLabel) }) { return }
        }
        XCTFail("\(englishLabel) was not chosen")
    }
}
