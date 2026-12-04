//
//  SuggestTimeUITests.swift
//  BelloHubUITests
//

import XCTest

/// "Suggest another time" on a booking request (2.10) against the in-memory inbox server (`-uiInbox fixtures`): the
/// sheet keeps a time for the client and the request is no longer waiting for an answer. Its link then goes straight
/// to the client's WhatsApp chat, with the share sheet under "Another way" (D179).
@MainActor
final class SuggestTimeUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSuggestingAnotherTimeKeepsItAndClosesTheRequest() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"])
        app.openAlertsTab()
        let open = app.buttons["alerts.request.req-ana"]
        XCTAssertTrue(open.waitToExist(timeout: 10), "the inbox did not sync")
        open.tap()

        let suggest = app.buttons["bookingRequest.suggestButton"]
        XCTAssertTrue(suggest.waitToExist(timeout: 5), "no Suggest another time")
        app.bringIntoView(suggest)
        suggest.tap()
        XCTAssertTrue(app.element("bookingRequest.suggest.picker").waitToExist(timeout: 5), "no picker")
        app.tapButton("bookingRequest.suggest.sendButton")

        XCTAssertTrue(app.element("bookingRequest.suggest.held").waitToExist(timeout: 10), "the time was not kept")
        let send = app.buttons["bookingRequest.suggest.shareButton"]
        XCTAssertTrue(send.waitToExist(timeout: 5), "no send button")
        XCTAssertEqual(send.label, "Open in WhatsApp", "the link goes to her chat")
        XCTAssertTrue(app.buttons["bookingRequest.suggest.otherWay"].exists, "the share sheet is another way")
        send.tap()
        XCTAssertFalse(app.otherElements["ActivityListView"].exists, "no share sheet when her chat opens")
        app.tapButton("bookingRequest.suggest.closeButton")
        XCTAssertFalse(app.buttons["bookingRequest.acceptButton"].waitToExist(timeout: 3), "still waiting")
    }
}
