//
//  PhotoPostUITests.swift
//  BelloHubUITests
//

import XCTest

/// The post editor (D143j-l), opened directly (`-uiRoute photoPost`) over drawn photos until its entry points are
/// merged. The faces are scripted (`-uiFaces`): a drawn face is not one Vision has to find.
@MainActor
final class PhotoPostUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTemplatesFormatsAndTheRememberedTick() {
        let app = launch(photos: 2)
        XCTAssertFalse(app.buttons["photoPost.template.progress"].exists, "Progress needs three photos")
        let preview = app.element("photoPost.preview.1")
        XCTAssertTrue(preview.waitToExist(timeout: 10))
        let feed = preview.frame

        app.tapButton("photoPost.template.story")
        XCTAssertTrue(app.buttons["photoPost.template.story"].isSelected)
        XCTAssertTrue(XCUIElement.poll(timeout: 5) {
            preview.frame.height / preview.frame.width > feed.height / feed.width + 0.3
        }, "the story is taller than the feed")

        app.tapButton("photoPost.template.carousel")
        XCTAssertTrue(app.element("photoPost.preview.2").waitToExist(timeout: 5), "a carousel is two pictures")

        app.flipSwitch("photoPost.mark")
        let tick = app.switches["photoPost.permission"]
        app.scrollAboveBottomBar(tick)
        XCTAssertEqual(tick.value as? String, "0")
        XCTAssertTrue(app.buttons["photoPost.shareButton"].isEnabled, "sharing never waits for the tick")
        tick.tap()
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { tick.value as? String == "1" })

        app.tapButton("photoPost.closeButton")
        app.tapButton("photoPost.debug.open")
        XCTAssertTrue(tick.waitToExist(timeout: 20), "the editor opened again")
        XCTAssertEqual(tick.value as? String, "1", "ticked once, remembered")
    }

    func testProgressIsOfferedWithThreePhotos() {
        let app = launch(photos: 4)
        XCTAssertTrue(app.buttons["photoPost.template.progress"].waitToExist(timeout: 10))
        app.tapButton("photoPost.template.progress")
        XCTAssertTrue(app.buttons["photoPost.template.progress"].isSelected)
    }

    func testEyesFoundAndNotFound() {
        var app = launch(photos: 2, extra: ["-uiFaces", "found"])
        chooseHiding(1, in: app)
        XCTAssertFalse(app.element("photoPost.hide.notFound").waitToExist(timeout: 2))
        app.terminate()

        app = launch(photos: 2, extra: ["-uiFaces", "none"])
        chooseHiding(1, in: app)
        XCTAssertTrue(app.element("photoPost.hide.notFound").waitToExist(timeout: 10), "she is told, plainly")
    }

    func testBrushDrawsUndoesAndClears() {
        let app = launch(photos: 2)
        chooseHiding(3, in: app)
        let undo = app.buttons["photoPost.brush.undo"]
        XCTAssertTrue(undo.waitToExist(timeout: 10))
        XCTAssertFalse(undo.isEnabled, "nothing to undo yet")
        app.swipeDown()
        let preview = app.element("photoPost.preview.1")
        let before = preview.frame
        preview.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.4))
            .press(forDuration: 0.1, thenDragTo: preview.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.7)))
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { undo.isEnabled }, "the stroke is there to undo")
        XCTAssertEqual(preview.frame.minY, before.minY, accuracy: 1, "drawing does not scroll the page")
        undo.tap()
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { !undo.isEnabled })
        preview.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5)).tap()
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { undo.isEnabled }, "a tap is a dot")
        app.tapButton("photoPost.brush.clear")
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { !undo.isEnabled })
    }

    func testShareOpensTheSystemSheet() {
        let app = launch(photos: 2)
        app.tapButton("photoPost.shareButton")
        let sheet = app.otherElements["ActivityListView"]
        let close = app.buttons["header.closeButton"]
        XCTAssertTrue(XCUIElement.poll(timeout: 20) { sheet.exists || close.exists }, "the system share sheet")
        // The system's rows have no identifiers of ours; UI tests run in English.
        let copy = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Copy'")).firstMatch
        let save = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Save Image'")).firstMatch
        XCTAssertTrue(copy.waitToExist(timeout: 20), "the sheet's actions are there, so the next line means something")
        XCTAssertFalse(save.exists, "a client's photo never goes to the camera roll")
    }

    func testShareStaysInReachAtTheLargestSize() {
        let app = launch(photos: 4, extra: [], largestText: true)
        XCTAssertTrue(app.buttons["photoPost.shareButton"].isHittable, "pinned")
        let tick = app.switches["photoPost.permission"]
        app.scrollAboveBottomBar(tick)
        XCTAssertTrue(tick.isHittable, "the page scrolls to its end")
    }

    func testNoPhotosSaysSo() {
        let app = launch(photos: 0)
        XCTAssertTrue(app.element("photoPost.empty").waitToExist(timeout: 30))
        XCTAssertFalse(app.buttons["photoPost.shareButton"].exists)
    }

    // MARK: - Helpers

    private func launch(photos: Int, extra: [String] = [], largestText: Bool = false) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(largestText: largestText, arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "photoPost", "-uiPostPhotos", "\(photos)"
        ] + extra)
        if photos > 0 {
            XCTAssertTrue(app.buttons["photoPost.shareButton"].waitToExist(timeout: 30), "the editor opened")
        }
        return app
    }

    /// None, Eyes, Face, Brush, in that order.
    private func chooseHiding(_ index: Int, in app: XCUIApplication) {
        app.scrollAboveBottomBar(app.descendants(matching: .any).matching(identifier: "photoPost.hide").firstMatch)
        app.chooseSegment("photoPost.hide", index: index)
    }
}
