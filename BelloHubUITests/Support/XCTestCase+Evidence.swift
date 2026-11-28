//
//  XCTestCase+Evidence.swift
//  BelloHubUITests
//

import XCTest

extension XCTestCase {
    /// Takes a screenshot and keeps it in the result bundle even when the test passes (the plans keep attachments only
    /// for failures): the evidence a reader looks at for a color or layout check. Returns it, to be measured.
    @MainActor
    @discardableResult
    func keepScreenshot(_ app: XCUIApplication, named name: String) -> XCUIScreenshot {
        let shot = app.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        return shot
    }

    /// Keeps a screenshot of one element (a swipe button, a row), cropped by XCUITest to its frame.
    @MainActor
    func keepScreenshot(of element: XCUIElement, named name: String) {
        guard element.exists else { return }
        let attachment = XCTAttachment(screenshot: element.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Keeps a line of measurements (what was read, where, which colors) next to the screenshots.
    @MainActor
    func keepNote(_ text: String, named name: String) {
        let attachment = XCTAttachment(string: text)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Waits until `element` stops moving (a swipe or a push still animating), for at most `timeout` seconds.
    @MainActor
    @discardableResult
    func waitUntilStill(_ element: XCUIElement, timeout: TimeInterval = 3) -> Bool {
        var last = CGRect.null
        var stillPolls = 0
        return XCUIElement.poll(timeout: timeout) {
            let frame = element.frame
            stillPolls = frame == last ? stillPolls + 1 : 0
            last = frame
            return stillPolls >= 2
        }
    }
}
