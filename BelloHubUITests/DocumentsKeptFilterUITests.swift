//
//  DocumentsKeptFilterUITests.swift
//  BelloHubUITests
//

import XCTest

/// D188 H2: Kept's filter shows with more than five documents of more than one kind, and offers only those kinds.
final class DocumentsKeptFilterUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testFilterShowsOnlyTheKindsSheKeeps() {
        let app = XCUIApplication.launchedOnHealth(extraArguments: ["-uiDocuments"])
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 20))
        let filter = app.buttons["clientRecord.documents.filter"].firstMatch
        XCTAssertTrue(filter.waitToExist(timeout: 15) || app.scrollUntilExists(filter), "no Kept filter")
        app.scrollUntilHittable(filter)
        filter.tap()
        // All, then only the kinds she keeps: consents, files, patch tests (no health form). The system may draw the
        // choices without their identifiers, so they are counted and picked by place too.
        let files = app.filterChoice("clientRecord.documents.filter.file", at: 2)
        XCTAssertTrue(files.waitToBeHittable(timeout: 5), "no Files in the filter")
        if !app.buttons["clientRecord.documents.filter.file"].exists {
            XCTAssertEqual(app.collectionViews.buttons.count, 4, "All and the three kinds she keeps")
        }
        XCTAssertFalse(app.buttons["clientRecord.documents.filter.healthForm"].exists, "no health form kept")
        files.tap()

        let kept = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH 'clientRecord.documents.consent.'")
        )
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { !kept.firstMatch.exists }, "papers still shown under Files")
        XCTAssertTrue(app.element("clientRecord.documents.file.\(DocumentsSeed.keptFileID)").exists)
    }
}

/// The ids `DocumentsUITestSeeding` gives (C0FFEE00-0000-4000-8000-0000000D….).
enum DocumentsSeed {
    static let waitingTestID = "C0FFEE00-0000-4000-8000-0000000D0001"
    static let keptFileID = "C0FFEE00-0000-4000-8000-0000000D0003"
    static let sentFileID = "C0FFEE00-0000-4000-8000-0000000D0004"
    static let sentPhotoID = "C0FFEE00-0000-4000-8000-0000000D0005"
}
