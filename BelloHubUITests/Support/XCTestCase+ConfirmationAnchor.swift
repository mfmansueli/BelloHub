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
    /// `tolerance` points, and the two must share part of their width. A toolbar button has no arrow: its glass grows
    /// into the popover, which covers the button from the same top edge, and the button leaves the accessibility tree
    /// while it shows; pass the frame read before the tap as `seenAt`. Keeps a screenshot named `name` and the frames.
    @MainActor
    func assertAnchored(
        _ app: XCUIApplication, to trigger: XCUIElement, seenAt frame: CGRect? = nil, named name: String,
        tolerance: CGFloat = 12, file: StaticString = #filePath, line: UInt = #line
    ) {
        let popover = app.popovers.firstMatch
        XCTAssertTrue(popover.waitToExist(timeout: 5), "the question is not a popover", file: file, line: line)
        waitUntilStill(popover)
        if frame == nil { waitUntilStill(trigger) }
        let question = popover.frame
        let source = frame ?? trigger.frame
        let gap = min(abs(question.minY - source.maxY), abs(source.minY - question.maxY))
        let sharesWidth = question.maxX > source.minX && question.minX < source.maxX
        let grewFromIt = question.contains(CGPoint(x: source.midX, y: source.midY))
            && abs(question.minY - source.minY) <= tolerance
        keepScreenshot(app, named: name)
        keepNote("question \(question), trigger \(source), gap \(gap) pt", named: "\(name)-frames")
        XCTAssertTrue(
            (gap <= tolerance && sharesWidth) || grewFromIt,
            "the question \(question) does not open from what asked \(source) (gap \(gap) pt)",
            file: file, line: line
        )
    }
}
