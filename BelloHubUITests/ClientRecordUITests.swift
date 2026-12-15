//
//  ClientRecordUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client record as the center of following a client: History opens first with the last visit on top, a
/// completed booking with no record says so, a visit opens its full details with the change history folded away, and
/// "Use as the base" never offers what belongs to the old visit. Seeded with `-uiRecords`.
final class ClientRecordUITests: XCTestCase {
    private let draftRecordID = "C0FFEE00-0000-4000-8000-00000000A003"
    private let pendingAppointmentID = "C0FFEE00-0000-4000-8000-00000000A004"

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testHistoryOpensFirstWithPendingRecordAndDraft() {
        let app = XCUIApplication.launchedOnSeededProfile()

        XCTAssertTrue(app.element("clientRecord.history").waitToExist(timeout: 10))
        XCTAssertTrue(app.buttons["clientRecord.registerButton"].exists)
        XCTAssertTrue(app.element("clientRecord.visit.\(draftRecordID)").waitToExist(timeout: 10))
        let pending = app.element("clientRecord.booking.\(pendingAppointmentID)")
        // The next-step buttons sit above History (CLI-20), so the row can start below the lazily built part.
        XCTAssertTrue(app.scrollUntilExists(pending))
        app.scrollAboveBottomBar(pending)
        XCTAssertTrue(pending.waitToExist(timeout: 10), "a completed booking with no record is listed as pending")
        XCTAssertTrue(app.buttons["clientRecord.pending.fill.\(pendingAppointmentID)"].exists)
    }

    /// A short History keeps its lines together (owner, 2026-12-05): the tab's minimum height stays as space below the
    /// last line. It used to stretch the timeline's rail, and a long empty line stood between the next booking and the
    /// line under it.
    @MainActor
    func testAShortHistoryKeepsItsLinesTogether() {
        // Camila of the demo clients has two past bookings and nothing else: a History shorter than the tab.
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients"])
        app.openClientsTab()
        let row = app.clientRows.matching(NSPredicate(format: "label CONTAINS 'Camila Rocha'")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row), "no Camila Rocha")
        row.tap()
        XCTAssertTrue(app.element("clientRecord.history").waitToExist(timeout: 10))
        let lines = app.descendants(matching: .any).matching(NSPredicate(format: """
            (identifier BEGINSWITH 'clientRecord.timeline.' OR identifier BEGINSWITH 'clientRecord.visit.' \
            OR identifier BEGINSWITH 'clientRecord.booking.' OR identifier == 'clientProfile.next') \
            AND NOT (identifier CONTAINS 'filter') AND NOT (identifier CONTAINS 'noneOfKind')
            """))
        XCTAssertTrue(lines.firstMatch.waitToExist(timeout: 10), "a short History still has a line")
        let frames = lines.allElementsBoundByIndex.map(\.frame).filter { !$0.isEmpty }.sorted { $0.minY < $1.minY }
        for frame in frames {
            XCTAssertLessThan(frame.height, 300, "a History line stretched to \(frame.height) pt")
        }
        for (upper, lower) in zip(frames, frames.dropFirst()) where lower.minY >= upper.maxY {
            let gap = lower.minY - upper.maxY
            XCTAssertLessThan(gap, 60, "\(gap) pt of empty line between two lines")
        }
    }

    /// Each History line is as tall as what it says (FD-69, CV-HI1): the draft's short line (its service, one detail and
    /// "Continue") used to take the same 146 pt as a visit with photos, and the lines with more ran under the next.
    @MainActor
    func testEachHistoryLineIsAsTallAsItsWords() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let draft = app.element("clientRecord.visit.\(draftRecordID)")
        XCTAssertTrue(app.scrollUntilExists(draft), "no draft line")
        let continueWord = app.element("clientRecord.visit.continue.\(draftRecordID)")
        XCTAssertTrue(continueWord.waitToExist(timeout: 5), "no Continue on the draft line")
        XCTAssertLessThan(draft.frame.height, 130, "the draft's short line is \(draft.frame.height) pt tall")
        // Its last words end the line: no empty band under "Continue".
        XCTAssertLessThan(draft.frame.maxY - continueWord.frame.maxY, 40, "an empty band under Continue")
    }

    /// The "last time" line of the cover opens that visit (here the one finished an hour ago).
    @MainActor
    func testTheLastTimeLineOpensTheVisit() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let line = app.buttons["clientProfile.line"]
        XCTAssertTrue(line.waitToExist(timeout: 10), "the last time is not a button")
        XCTAssertGreaterThanOrEqual(line.frame.height, 44)
        line.tap()
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10), "the visit did not open")
    }

    /// D128: Documents holds Health and consents. A patch test is recorded right on the record and lands in its list;
    /// About opens on what she has noted, with one Add for the rest.
    @MainActor
    func testDocumentsRecordAPatchTestAndAboutOffersWhatIsEmpty() {
        let app = XCUIApplication.launchedOnSeededProfile()
        XCTAssertTrue(app.element("clientRecord.history").waitToExist(timeout: 10))

        app.showRecordSection(3)
        // Add is a native menu (F7, D272): iOS does not pass its items' identifiers on, so the item is found by its
        // identifier or its words, as every Documents walk does (the Full run of 2026-12-13 stopped on the
        // identifier alone with Patch test on screen).
        app.addDocument("clientRecord.documents.recordPatchTest")
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        app.typeIntoField("Calming serum", identifier: "patch.productField")
        app.dismissKeyboard()
        // The result is the shared segmented choice (SEG-1): "See later" first (D188), so option 2 is "Mild reaction".
        app.chooseSegment("patch.resultPicker", index: 2)
        app.tapButton("patch.saveButton")
        XCTAssertTrue(app.element("patch.saveButton").waitToVanish(timeout: 10))
        let saved = app.element(withPrefix: "clientRecord.documents.patchTest.")
        XCTAssertTrue(app.scrollUntilExists(saved), "the patch test is not on the record")

        app.showRecordSection(2)
        XCTAssertTrue(app.element("clientProfile.knowledge").waitToExist(timeout: 10))
        app.scrollToAndTap("clientRecord.about.add")
        XCTAssertTrue(app.buttons["clientRecord.remember.newField"].waitToExist(timeout: 5))
    }

    @MainActor
    func testVisitDetailsShowEveryFieldAndTheChangeHistory() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        // Two days old, it sits below the screen in the lazy timeline, which builds a card only once it scrolls near.
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()

        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("visitDetail.field.technique").exists)
        XCTAssertTrue(app.element("visitDetail.field.products").exists)
        // The aftercare reads with its correction applied.
        XCTAssertTrue(app.element("visitDetail.field.aftercare").label.contains("72"))
        let history = app.element("visitDetail.history")
        app.scrollAboveBottomBar(history)
        history.tap()
        let corrections = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'recordHistory.trail.correction.'"))
        XCTAssertTrue(corrections.firstMatch.waitToExist(timeout: 10))
    }

    /// D163, V1: Care and the return are one touch away; a visit with no booking opens a message.
    @MainActor
    func testCareAndReturnOpenFromTheVisit() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
        XCTAssertTrue(app.buttons["visitDetail.careButton"].exists)
        app.tapButton("visitDetail.returnButton")
        XCTAssertTrue(app.element("newAppointment.serviceRow").waitToExist(timeout: 10), "no new appointment")
    }

    @MainActor
    func testReuseOffersOnlyDescriptiveParts() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        // Two days old, it sits below the screen in the lazy timeline, which builds a card only once it scrolls near.
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()
        app.tapRow("visitDetail.reuseButton", expecting: "reuseVisit.part.technique")

        XCTAssertTrue(app.element("reuseVisit.part.products").exists)
        XCTAssertFalse(app.element("reuseVisit.part.result").exists)
        XCTAssertFalse(app.element("reuseVisit.part.photos").exists)
        app.tapButton("reuseVisit.cancel")
    }

    @MainActor
    func testLockedVisitIsCorrectedNotEdited() {
        let app = XCUIApplication.launchedOnSeededProfile()
        let card = app.element("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
        // Two days old, it sits below the screen in the lazy timeline, which builds a card only once it scrolls near.
        XCTAssertTrue(app.scrollUntilExists(card))
        app.scrollAboveBottomBar(card)
        card.tap()
        app.tapRow("visitDetail.completeButton", expecting: "recordHistory.correction.form")

        XCTAssertTrue(app.element("changeConfirm.reason").exists, "a locked record asks why")
        app.tapButton("recordHistory.correction.cancelButton")
    }
}
