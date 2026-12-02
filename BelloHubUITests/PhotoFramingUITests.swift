//
//  PhotoFramingUITests.swift
//  BelloHubUITests
//

import XCTest

/// The camera's framing reference (routine item 11) for the seeded client Ana Costa: the first photo of the visit has
/// no reference; once a "before" is saved, the next photo's camera offers "Show previous photo" with its slider, and
/// turning it off hides the slider. The camera is scripted (`-uiCamera scripted`), so this runs on the simulator.
@MainActor
final class PhotoFramingUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testThePreviousPhotoIsOfferedAsAFramingReference() {
        walkFramingReference(XCUIApplication.launchedOnTreatmentFlow())
    }

    /// At AX3 the picture keeps its size; the button and the slider over it must be on screen and work.
    func testTheFramingReferenceIsReachableAtLargeText() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"
        ])
        walkFramingReference(app)
    }

    // MARK: - Helpers

    private func walkFramingReference(_ app: XCUIApplication) {
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))

        // First photo, before anything is written: nothing to line up with yet.
        takePhoto(app)
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        XCTAssertFalse(app.buttons["treatmentFlow.camera.referenceToggle"].exists, "no earlier photo, no reference")
        app.tapButton("treatmentFlow.camera.captureButton")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))

        // Second photo: the first one is the reference, adjustable and switchable.
        takePhoto(app)
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        let toggle = app.buttons["treatmentFlow.camera.referenceToggle"]
        XCTAssertTrue(toggle.waitToExist(timeout: 10), "the visit's first photo is offered")
        // Over the bottom of the picture: reachable without scrolling, at every size, once the camera has slid in.
        XCTAssertTrue(toggle.waitToBeHittable(timeout: 5), "the button is on screen without scrolling")
        XCTAssertTrue(toggle.isSelected, "shown by default")
        let slider = app.sliders["treatmentFlow.camera.referenceOpacity"]
        XCTAssertTrue(slider.exists && slider.isHittable)
        slider.adjust(toNormalizedSliderPosition: 0.9)

        app.tapButton("treatmentFlow.camera.referenceToggle")
        let off = XCUIElement.poll(timeout: 5) { !toggle.isSelected }
        XCTAssertTrue(off, "the reference can be turned off")
        XCTAssertTrue(app.waitUntilGone(slider), "the slider goes away with the reference")

        app.tapButton("treatmentFlow.camera.captureButton")
        XCTAssertTrue(app.element("treatmentFlow.camera.reviewScreen").waitToExist(timeout: 10),
                      "taking the photo works as before")
    }

    /// Opens the camera from the form. At AX3 the pinned Finalize bar is tall enough to cover "Take photo" where the
    /// form first shows it, and a tap there lands on the bar, so the button is scrolled above the bar first.
    private func takePhoto(_ app: XCUIApplication) {
        let take = app.buttons["treatmentFlow.photos.takeButton"]
        XCTAssertTrue(take.waitToExist(timeout: 10))
        app.scrollAboveBottomBar(take)
        app.tapButton("treatmentFlow.photos.takeButton")
    }
}
