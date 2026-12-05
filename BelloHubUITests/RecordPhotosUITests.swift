//
//  RecordPhotosUITests.swift
//  BelloHubUITests
//

import XCTest

/// D143: a visit's before and after, a treatment's sessions, the visit's details and the saved visit offer "Create
/// post", and a saved photo's kind changes on a long press or in the viewer. Seeded with `-uiRecords -uiRecordPhotos`.
@MainActor
final class RecordPhotosUITests: XCTestCase {
    private let lockedBeforeID = "C0FFEE00-0000-4000-8000-00000000B001"
    private let openBeforeID = "C0FFEE00-0000-4000-8000-00000000B004"
    private let newestSessionID = "C0FFEE00-0000-4000-8000-00000000B104"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// The visit whose pair is the latest result has its post at the top, so it offers none again (D161 P1).
    func testTheLatestPairIsFirstAndItsVisitOffersNoSecondPost() {
        let app = launchOnPhotos()
        XCTAssertTrue(app.element("clientRecord.photos.latest").exists, "no result at the top")
        XCTAssertTrue(app.buttons["clientRecord.photos.latest.\(lockedBeforeID)"].exists, "not the latest pair")
        let visit = app.buttons["clientRecord.photos.openVisit.\(XCUIApplication.lockedRecordID)"]
        XCTAssertTrue(app.scrollUntilExists(visit), "the visit has no title")
        XCTAssertTrue(visit.label.contains("Deep cleansing facial"), visit.label)
        shot("1-pair")
        XCTAssertFalse(app.buttons["clientRecord.photos.createPost.\(XCUIApplication.lockedRecordID)"].exists)
    }

    /// D143q: one tap from Photos to the post of the latest before and after. The seed also has an older pair and a
    /// before taken after the newest after, which must not be in it.
    func testCreatePostBesideCompareOpensTheLatestPair() {
        let app = launchOnPhotos()
        let create = app.buttons["clientRecord.photos.createLatestPost"]
        XCTAssertTrue(create.waitToExist(timeout: 10), "no Create post beside Compare")
        app.bringIntoView(create)
        let compare = app.buttons["clientRecord.photos.compare"]
        XCTAssertEqual(create.frame.midY, compare.frame.midY, accuracy: 1, "not side by side")
        XCTAssertEqual(create.frame.height, compare.frame.height, accuracy: 1)
        XCTAssertGreaterThanOrEqual(create.frame.height, 44)
        XCTAssertTrue(create.label.contains("Before") && create.label.contains("After"), create.label)
        XCTAssertEqual(create.spokenYears, 2, "the day of each photo: \(create.label)")
        shot("7-create-beside-compare")
        create.tap()
        assertPostOpened(app, over: create)

        let preview = app.element("photoPost.preview.1")
        XCTAssertTrue(preview.waitToExist(timeout: 15))
        XCTAssertEqual(preview.frame.width, preview.frame.height, accuracy: 1, "not a square")
        let format = app.segmentedControls["photoPost.format"]
        XCTAssertTrue(format.buttons.element(boundBy: 0).isSelected, "Square is not the one chosen")
        XCTAssertTrue((preview.value as? String)?.contains("Before") == true)
        XCTAssertEqual(preview.spokenYears, 2, "the day of each photo: \(preview.value ?? "")")
        shot("8-latest-post")
        let dates = app.switches["photoPost.dates"]
        app.scrollAboveBottomBar(dates)
        XCTAssertEqual(dates.value as? String, "1")
        shot("9-dates-switch")
    }

    func testATreatmentInSessionsOpensItsPost() {
        let app = launchOnPhotos()
        let create = app.buttons["clientRecord.photos.createPost.sessions.\(newestSessionID)"]
        XCTAssertTrue(app.scrollUntilExists(create), "no sessions row")
        app.bringIntoView(create)
        let photos = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'clientRecord.photos.session.'"
        ))
        XCTAssertEqual(photos.count, 4, "one photo per session")
        XCTAssertFalse(
            app.buttons["clientRecord.photos.openVisit.\(newestSessionID)"].exists,
            "a session's only photo shows again in a card of its own"
        )
        shot("2-sessions")
        create.tap()
        assertPostOpened(app, over: create)
    }

    /// The filter and Compare keep working, and while she picks no post is offered.
    func testFilterAndCompareOnTheCards() {
        let app = launchOnPhotos()
        let create = app.buttons["clientRecord.photos.createLatestPost"]
        app.bringIntoView(app.buttons["clientRecord.photos.compare"])
        app.tapButton("clientRecord.photos.compare")
        // Compare opens with the first and the last photo; other two are one tap away.
        app.scrollToAndTap("photoCompare.chooseOthers")
        XCTAssertTrue(app.buttons["clientRecord.photos.compareCancel"].waitToExist(timeout: 5))
        let before = app.buttons["clientRecord.photos.photo.\(lockedBeforeID)"]
        XCTAssertTrue(app.scrollUntilExists(before))
        app.bringIntoView(before)
        XCTAssertFalse(create.exists, "Create post shows while she picks photos to compare")
        before.tap()
        XCTAssertTrue(before.isSelected, "the picked photo is not marked")
        let after = app.buttons["clientRecord.photos.photo.C0FFEE00-0000-4000-8000-00000000B002"]
        after.tap()
        XCTAssertTrue(app.buttons["photoCompare.done"].waitToExist(timeout: 10), "two picked photos open no comparison")
        app.buttons["photoCompare.done"].tap()
        XCTAssertTrue(app.buttons["photoCompare.done"].waitToVanish(timeout: 10))

        app.chooseFilter("clientRecord.photos.filter.before", at: 1, in: "clientRecord.photos.filters")
        XCTAssertTrue(app.scrollUntilExists(before))
        XCTAssertFalse(after.exists, "the Before filter shows an After")
        for _ in 0..<4 where !create.exists { app.swipeDown() }
        XCTAssertTrue(create.exists, "the filter hid the post of the latest pair")
    }

    /// A long press on a saved photo, on a visit still open and alone: After, then its label says so.
    func testALongPressChangesTheKind() {
        let app = launchOnPhotos()
        let tile = app.buttons["clientRecord.photos.photo.\(openBeforeID)"]
        XCTAssertTrue(app.scrollUntilExists(tile))
        app.bringIntoView(tile)
        XCTAssertTrue(tile.label.contains("Before"), tile.label)
        tile.press(forDuration: 1.2)
        let checked = kindItem(app, "Before")
        XCTAssertTrue(checked.waitToBeHittable(timeout: 6), "a long press opens no menu")
        shot("3-long-press")
        choose(checked)
        XCTAssertTrue(tile.label.contains("Before"), "choosing the kind it has changes it: \(tile.label)")

        tile.press(forDuration: 1.2)
        let after = kindItem(app, "After")
        XCTAssertTrue(after.waitToBeHittable(timeout: 6), "a second long press opens no menu")
        choose(after)

        XCTAssertTrue(
            XCUIElement.poll(timeout: 10) { tile.label.contains("After") }, "the tile still says \(tile.label)"
        )
    }

    /// The same from the viewer's menu, on a visit locked two days ago; the visit's details offer its post.
    func testTheLockedVisitChangesKindInTheViewerAndOffersThePost() {
        let app = XCUIApplication.launchedOnSeededProfile(locale: "en", arguments: ["-uiRecordPhotos"])
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
        let create = app.buttons["visitDetail.createPost"]
        XCTAssertTrue(app.scrollUntilExists(create), "the visit's pair offers no post")

        // The grid is far down the page, and lazy: its tiles exist once it is near.
        let tile = app.buttons["visitDetail.photo.\(lockedBeforeID)"]
        XCTAssertTrue(app.scrollUntilExists(tile), "no photo of the visit in its grid")
        app.bringIntoView(tile)
        tile.tap()
        XCTAssertTrue(app.element("photoViewer.pages").waitToExist(timeout: 10), "the viewer did not open")
        let kind = app.element("photoViewer.kind")
        XCTAssertTrue(kind.waitToExist(timeout: 5))
        XCTAssertTrue(kind.label.contains("Before"), kind.label)
        shot("4-viewer")
        kind.tap()
        let progress = app.menuItem("photoKind.progress", englishLabel: "Progress")
        XCTAssertTrue(progress.waitToBeHittable(timeout: 6))
        progress.tap()
        XCTAssertTrue(
            XCUIElement.poll(timeout: 10) { kind.label.contains("Progress") }, "the viewer still says \(kind.label)"
        )
        app.tapButton("photoViewer.closeButton")

        // Its before became progress, so the visit has no pair and no post any more.
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
        XCTAssertTrue(create.waitToVanish(timeout: 10), "a visit with no pair still offers a post")
    }

    func testTheVisitDetailsOpenThePost() {
        let app = XCUIApplication.launchedOnSeededProfile(locale: "en", arguments: ["-uiRecordPhotos"])
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()
        let create = app.buttons["visitDetail.createPost"]
        XCTAssertTrue(app.scrollUntilExists(create))
        app.bringIntoView(create)
        shot("5-visit-details")
        create.tap()
        assertPostOpened(app, over: create)
    }

    /// The saved visit's Next steps, for a visit whose two photos were taken in the form.
    func testTheSavedVisitOffersThePost() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.takeScriptedVisitPhoto()
        app.takeScriptedVisitPhoto()
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        let create = app.buttons["treatmentFlow.saved.createPost"]
        XCTAssertTrue(create.waitToExist(timeout: 10), "a visit with a before and an after offers no post")
        app.scrollAboveBottomBar(create)
        shot("6-saved")
        create.tap()
        assertPostOpened(app, over: create)
    }

    // MARK: - Helpers

    /// A kind in the long press's menu. Why not `menuItem`: the filter chips behind it carry the same words.
    private func kindItem(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(
            format: "label == %@ AND NOT (identifier BEGINSWITH 'clientRecord.')", label
        )).firstMatch
    }

    /// A tap that lands while the menu still grows does nothing, so an open menu is tapped again (as `chooseMenuItem`).
    private func choose(_ item: XCUIElement) {
        for _ in 0..<3 where item.exists && item.isHittable {
            item.tap()
            if item.waitToVanish(timeout: 3) { return }
        }
        XCTAssertFalse(item.exists, "the menu stays open")
    }

    /// A PNG for a person to look at, only with `TEST_RUNNER_SHOTS_DIR` set.
    private func shot(_ name: String) {
        guard let path = ProcessInfo.processInfo.environment["SHOTS_DIR"], !path.isEmpty else { return }
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? XCUIScreen.main.screenshot().pngRepresentation
            .write(to: folder.appendingPathComponent("photos-\(name).png"))
    }

    private func launchOnPhotos() -> XCUIApplication {
        let app = XCUIApplication.launchedOnSeededProfile(locale: "en", arguments: ["-uiRecordPhotos"])
        app.showRecordSection(1)
        XCTAssertTrue(app.buttons["clientRecord.photos.filters"].waitToExist(timeout: 10), "no Photos")
        return app
    }

    /// The editor covers the screen: its own identifier shows, or what opened it is under a cover.
    private func assertPostOpened(
        _ app: XCUIApplication, over button: XCUIElement, file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertTrue(
            app.element("photoPost").waitToExist(timeout: 10), "the post did not open", file: file, line: line
        )
        XCTAssertFalse(button.isHittable, "the post does not cover the screen", file: file, line: line)
    }
}
