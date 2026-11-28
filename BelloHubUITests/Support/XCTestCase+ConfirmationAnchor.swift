//
//  XCTestCase+ConfirmationAnchor.swift
//  BelloHubUITests
//

import XCTest

extension XCTestCase {
    /// Fails unless the open question sits next to `trigger`, the control or row that asked. On iOS 26 a confirmation
    /// dialog is a popover whose arrow points at the view it is attached to: attached to a screen or a list it opened
    /// over the middle of the screen, far from the Sign out row that asked (owner, 2026-11-28; `anchoredConfirmation`).
    /// The popover's frame includes its arrow, so its top or bottom edge must touch the trigger's other edge within
    /// `tolerance` points, and the two must share part of their width. Keeps a screenshot named `name` and the frames.
    @MainActor
    func assertAnchored(
        _ app: XCUIApplication, to trigger: XCUIElement, named name: String, tolerance: CGFloat = 12,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let popover = app.popovers.firstMatch
        XCTAssertTrue(popover.waitToExist(timeout: 5), "the question is not a popover", file: file, line: line)
        waitUntilStill(popover)
        waitUntilStill(trigger)
        let question = popover.frame
        let source = trigger.frame
        let gap = min(abs(question.minY - source.maxY), abs(source.minY - question.maxY))
        let sharesWidth = question.maxX > source.minX && question.minX < source.maxX
        keepScreenshot(app, named: name)
        keepNote("question \(question), trigger \(source), gap \(gap) pt", named: "\(name)-frames")
        XCTAssertTrue(
            gap <= tolerance && sharesWidth,
            "the question \(question) does not open from what asked \(source) (gap \(gap) pt)",
            file: file, line: line
        )
    }
}
