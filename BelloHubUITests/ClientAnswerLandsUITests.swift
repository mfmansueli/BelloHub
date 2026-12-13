//
//  ClientAnswerLandsUITests.swift
//  BelloHubUITests
//

import XCTest

/// D188 C5, H6: what the client sends with a form lands in her record: a file under To see, a test seen later under
/// Waiting, and History says what she sent.
final class ClientAnswerLandsUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testWhatTheClientSentLandsInDocumentsAndHistory() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiDocuments"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        let sent = app.element("clientRecord.documents.file.\(DocumentsSeed.sentFileID)")
        XCTAssertTrue(sent.waitToExist(timeout: 15) || app.scrollUntilExists(sent), "the client's file is not there")
        let waiting = app.element("clientRecord.documents.patchTest.\(DocumentsSeed.waitingTestID)")
        XCTAssertTrue(waiting.exists || app.scrollUntilExists(waiting), "the test seen later does not wait")

        // Opened, the file is no longer new: it moves to Kept.
        app.scrollUntilHittable(sent)
        sent.tap()
        // A kept file opens read-only (D305): its detail, closed from the corner.
        XCTAssertTrue(app.buttons["documentDetail.close"].waitToExist(timeout: 15), "the file does not open")
        app.tapButton("documentDetail.close")
        XCTAssertTrue(app.buttons["documentDetail.close"].waitToVanish(timeout: 10))

        app.showRecordSection(0)
        let line = app.element(withPrefix: "clientRecord.timeline.clientSent.")
        XCTAssertTrue(line.waitToExist(timeout: 15) || app.scrollUntilExists(line), "History says nothing sent")
    }
}
