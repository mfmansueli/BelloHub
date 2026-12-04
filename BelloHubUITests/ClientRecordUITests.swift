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
        let add = app.buttons["clientRecord.documents.add"]
        XCTAssertTrue(app.scrollUntilExists(add))
        app.scrollUntilHittable(add)
        add.tap()
        app.tapButton("clientRecord.documents.recordPatchTest")
        XCTAssertTrue(app.buttons["patch.saveButton"].waitToExist(timeout: 15))
        app.typeIntoField("Calming serum", identifier: "patch.productField")
        app.dismissKeyboard()
        // The result is the shared segmented choice (SEG-1): option 1 is "Mild reaction" in every language.
        app.chooseSegment("patch.resultPicker", index: 1)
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

    /// D171, canvas FC-08: once the record scrolls, the four tabs stay in the thin bar, under her name.
    @MainActor
    func testTheTabsStayInTheThinBarWhenTheRecordScrolls() {
        let app = XCUIApplication.launchedOnSeededProfile()
        XCTAssertTrue(app.element("clientRecord.history").waitToExist(timeout: 10))
        let overview = app.element("clientProfile.overview")
        overview.swipeUp()
        overview.swipeUp()
        let name = app.element("clientRecord.bar.name")
        XCTAssertTrue(name.waitToExist(timeout: 5), "the thin bar has no name")
        let sections = app.descendants(matching: .any).matching(identifier: "clientRecord.sections").firstMatch
        XCTAssertTrue(sections.waitToExist(timeout: 5), "the tabs are gone")
        XCTAssertGreaterThanOrEqual(sections.frame.minY, name.frame.minY, "the tabs went under the bar")
        XCTAssertLessThan(sections.frame.minY, name.frame.maxY + 60, "the tabs did not stay under her name")
        XCTAssertTrue(sections.isHittable, "the tabs in the bar cannot be touched")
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
        app.tapButton("changeConfirm.close")
    }
}
