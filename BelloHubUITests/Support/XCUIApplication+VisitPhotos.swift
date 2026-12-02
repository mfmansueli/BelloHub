//
//  XCUIApplication+VisitPhotos.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Takes one photo in the visit form with the scripted camera and waits until the camera closes.
    func takeScriptedVisitPhoto(file: StaticString = #filePath, line: UInt = #line) {
        let take = buttons["treatmentFlow.photos.takeButton"]
        XCTAssertTrue(scrollUntilExists(take), "no Take photo", file: file, line: line)
        scrollAboveBottomBar(take)
        take.tap()
        let capture = buttons["treatmentFlow.camera.captureButton"]
        XCTAssertTrue(capture.waitToExist(timeout: 15), "the camera did not open", file: file, line: line)
        tapButton("treatmentFlow.camera.captureButton")
        tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(
            buttons["treatmentFlow.camera.saveButton"].waitToVanish(timeout: 15), "the photo did not save",
            file: file, line: line
        )
    }
}
