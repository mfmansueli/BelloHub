//
//  RecordUITests.swift
//  BelloHubUITests
//

import XCTest

/// The record screens for the seeded client Ana Costa (`-uiRecords`): her history with a locked record that is only
/// changed through a logged correction with a reason (4.7), an incident reported from her profile (4.9), a client copy
/// exported without the private notes (4.10), and the AI settings where cloud help stays off (7.5).
@MainActor
final class RecordUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testHistoryCorrectsALockedRecordOnlyWithAReason() {
        let app = XCUIApplication.launchedOnRecordHistory()
        let locked = XCUIApplication.lockedRecordID

        XCTAssertTrue(app.element("recordHistory.overview").waitToExist(timeout: 30))
        // The overview's sections come in one after another (StaggeredStack), so each is waited for, not read at once.
        XCTAssertTrue(app.element("recordHistory.lockNotice").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("recordHistory.incidents").waitToExist(timeout: 5))
        // The lazy list builds a row only once it scrolls near the screen.
        XCTAssertTrue(app.scrollUntilExists(app.element("recordHistory.record.\(locked)")))
        // The correction sheet: the original stays; Save waits, and the line under it says what is missing (FC-24):
        // first a change, then, with a new text, the reason.
        app.tapRow("recordHistory.change.\(locked)", expecting: "recordHistory.correction.form")
        XCTAssertTrue(app.element("changeConfirm.reason").exists)
        let save = app.buttons["recordHistory.correction.saveButton"]
        let missing = app.element("recordHistory.correction.problem")
        XCTAssertTrue(missing.waitToExist(timeout: 5), "nothing says why Save is off")
        XCTAssertFalse(save.isEnabled)
        let firstLine = missing.label
        app.typeIntoNote(" Cheeks calmer the next day.", identifier: "recordHistory.correction.newValueField")
        XCTAssertTrue(missing.waitToExist(timeout: 5))
        XCTAssertNotEqual(missing.label, firstLine, "with a new text only the reason is missing")
        XCTAssertFalse(save.isEnabled, "a locked record was savable with no reason")

        // A quick reason fills the reason (the prototype's chips, under the field: scrolled above the Save bar first).
        let quickReason = app.buttons["changeConfirm.reason.1"].firstMatch
        app.scrollAboveBottomBar(quickReason)
        quickReason.tap()
        XCTAssertTrue(quickReason.isSelected, "the quick reason did not fill the reason")
        XCTAssertFalse(missing.exists, "nothing is missing any more")
        app.tapButton("recordHistory.correction.saveButton")
        XCTAssertTrue(app.element("recordHistory.correction.form").waitToVanish(timeout: 10))

        // The trail now has two corrections (the seeded one and hers).
        let corrections = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'recordHistory.trail.correction.'"))
        XCTAssertTrue(corrections.element(boundBy: 1).waitToExist(timeout: 10))
    }

    func testACorrectionTypedAsksBeforeAnotherFieldOrCloseDropsIt() {
        let app = XCUIApplication.launchedOnRecordHistory()
        let locked = XCUIApplication.lockedRecordID
        XCTAssertTrue(app.element("recordHistory.overview").waitToExist(timeout: 30))
        XCTAssertTrue(app.scrollUntilExists(app.element("recordHistory.record.\(locked)")))
        app.tapRow("recordHistory.change.\(locked)", expecting: "recordHistory.correction.form")
        app.typeIntoNote(" Typed and not saved.", identifier: "recordHistory.correction.newValueField")

        let chips = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH 'recordHistory.correction.field.' AND isSelected == false")
        )
        // The list is above the field: it is scrolled off the top once she typed, and this one scrolls both ways.
        app.bringIntoView(chips.firstMatch)
        chips.firstMatch.tap()
        let discardField = app.buttons["recordHistory.correction.discardField"].firstMatch
        XCTAssertTrue(discardField.waitToExist(timeout: 5), "another field dropped the text without asking")
        discardField.tap()
        XCTAssertTrue(discardField.waitToVanish(timeout: 5))

        app.typeIntoNote(" Typed again.", identifier: "recordHistory.correction.newValueField")
        app.tapButton("changeConfirm.close")
        let discard = app.buttons["changeConfirm.discard"].firstMatch
        XCTAssertTrue(discard.waitToExist(timeout: 5), "Close dropped the text without asking")
        discard.tap()
        XCTAssertTrue(app.element("recordHistory.correction.form").waitToVanish(timeout: 10))
    }

    func testIncidentFromTheProfileIsSaved() {
        let app = XCUIApplication.launchedOnSeededProfile()

        app.chooseRecordMenuItem("clientRecord.menu.incident", expecting: "incident.form")
        XCTAssertTrue(app.element("incident.clientName").label.contains("Ana"))
        // Nothing is chosen for her (CLI-05): the save waits for a symptom and a severity.
        XCTAssertFalse(app.buttons["incident.saveButton"].isEnabled, "an incident with nothing chosen was savable")
        app.selectChip("incident.symptom.swelling")
        app.selectChip("incident.severity.moderate")
        app.tapButton("incident.saveButton")

        XCTAssertTrue(app.element("incident.saved").waitToExist(timeout: 10))
        app.tapButton("incident.doneButton")
        XCTAssertTrue(app.element("incident.saved").waitToVanish(timeout: 5))

        // WORK-03: the note is in her history, marked to follow up, and opens; she switches the follow-up off once
        // she has checked in, and the row no longer asks for it.
        let note = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'recordHistory.incident.' AND label CONTAINS 'Swelling'"
        )).firstMatch
        XCTAssertTrue(note.waitToExist(timeout: 15))
        XCTAssertTrue(note.label.contains("To follow up"), note.label)
        app.scrollUntilHittable(note)
        note.tap()
        XCTAssertTrue(app.element("incidentDetail.form").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("incidentDetail.what").label.contains("Swelling"))
        XCTAssertTrue(app.buttons["incidentDetail.messageButton"].exists)
        // D70: the same day the note can still be changed.
        XCTAssertTrue(app.element("incidentDetail.lockLine").waitToExist(timeout: 5))
        app.tapButton("incidentDetail.editButton")
        XCTAssertTrue(app.element("incidentDetail.editForm").waitToExist(timeout: 5))
        app.typeIntoNote(" on the left cheek", identifier: "incidentDetail.edit.whatField")
        app.selectChip("incidentDetail.edit.severity.severe")
        app.tapButton("incidentDetail.edit.saveButton")
        XCTAssertTrue(app.element("incidentDetail.what").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("incidentDetail.what").label.contains("left cheek"))
        let header = app.element("incidentDetail.header")
        XCTAssertTrue(header.label.contains("Severe"), "the new severity was not kept: \(header.label)")
        XCTAssertTrue(app.keyboards.firstMatch.waitToVanish(timeout: 5), "the keyboard stays after Save")
        let toggle = app.switches["incidentDetail.followUpToggle"]
        XCTAssertEqual(toggle.value as? String, "1")
        app.flipSwitch("incidentDetail.followUpToggle")
        XCTAssertEqual(toggle.value as? String, "0", app.debugDescription)
        app.tapButton("incidentDetail.closeButton")
        XCTAssertTrue(app.element("incidentDetail.form").waitToVanish(timeout: 5))
        let followedUp = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'recordHistory.incident.' AND label CONTAINS 'Swelling'"
        )).firstMatch
        XCTAssertTrue(followedUp.waitToExist(timeout: 10))
        XCTAssertFalse(followedUp.label.contains("To follow up"), followedUp.label)
    }

    func testExportBuildsAClientCopyWithoutPrivateNotes() {
        let app = XCUIApplication.launchedOnSeededProfile()

        app.chooseRecordMenuItem("clientRecord.menu.export", expecting: "exportRecord.form")
        // The client's copy is the default: the private-notes switch is off and disabled. The copy for a health
        // professional frees it; back on the client's copy it goes off again.
        let notes = app.switches["exportRecord.notesToggle"]
        XCTAssertTrue(notes.waitToExist(timeout: 5))
        XCTAssertFalse(notes.isEnabled)
        XCTAssertEqual(notes.value as? String, "0")
        app.chooseSegment("exportRecord.audience", index: 1)
        XCTAssertTrue(notes.isEnabled)
        app.chooseSegment("exportRecord.audience", index: 0)
        XCTAssertFalse(notes.isEnabled)
        XCTAssertEqual(notes.value as? String, "0")
        app.selectSegment(1, in: "exportRecord.periodPicker") // the last 12 months

        app.tapButton("exportRecord.exportButton")
        XCTAssertTrue(app.element("exportRecord.ready").waitToExist(timeout: 20))
        XCTAssertTrue((app.element("exportRecord.fileName").value as? String)?.hasSuffix(".pdf") == true)
        app.tapButton("exportRecord.backButton")
        XCTAssertTrue(app.element("exportRecord.ready").waitToVanish(timeout: 5))
    }

    func testAISettingsKeepCloudHelpOffAndReviewLocked() {
        let app = XCUIApplication.launchedOnAISettings()

        XCTAssertTrue(app.element("aiSettings.screen").waitToExist(timeout: 30))
        XCTAssertTrue(app.element("aiSettings.device").exists)
        // The cloud card and the review card are one element each (the toggle inside is disabled), so what a tap
        // leaves behind is the proof: cloud help stays off, the review before saving stays on.
        let cloud = app.switches["aiSettings.cloud"]
        XCTAssertTrue(cloud.waitToExist(timeout: 5))
        XCTAssertEqual(cloud.value as? String, "0")
        cloud.tap()
        XCTAssertEqual(cloud.value as? String, "0")
        let review = app.switches["aiSettings.reviewToggle"]
        XCTAssertTrue(review.exists)
        XCTAssertEqual(review.value as? String, "1")
        review.tap()
        XCTAssertEqual(review.value as? String, "1")

        // D62-11: the switches nothing reads are not offered.
        for hidden in ["aiSettings.voiceToggle", "aiSettings.aiToggle", "aiSettings.deleteToggle"] {
            XCTAssertFalse(app.switches[hidden].exists, hidden)
        }
    }
}
