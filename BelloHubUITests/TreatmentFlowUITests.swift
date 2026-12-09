//
//  TreatmentFlowUITests.swift
//  BelloHubUITests
//

import XCTest

/// The visit flow for the seeded client Ana Costa: a photo before any field, the note and the next visit on the same
/// form, Finalize and the compact confirmation; closing keeps the draft; and the scripted-voice path through the
/// review (every card starts on Use; nothing goes into the form before "Add to the record"). The flow is opened
/// directly (`-uiRoute treatmentFlow`).
@MainActor
final class TreatmentFlowUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testPhotoFirstThenFieldsThenFinalize() {
        let app = XCUIApplication.launchedOnTreatmentFlow()

        // Voice is not available in v1: the form is the first screen and no dictation is offered.
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        XCTAssertFalse(app.buttons["treatmentFlow.register.voiceButton"].exists)
        // Empty is not finalized.
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.form.emptyError").waitToExist(timeout: 5))

        // A photo first, before any field: the (scripted) camera, then back to the form with the photo in it.
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.camera.captureButton")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
        // D172: the bar says who it is for; a save that worked leaves no fixed line and no Try again.
        XCTAssertTrue(app.buttons["visitForm.navClient"].exists, "the client is not in the bar")
        XCTAssertFalse(app.element("visitForm.autosave").exists, "a save that worked says nothing in the form")

        // Then the note, the next visit, and Finalize.
        app.typeNotes("Skin a little sensitive around the cheeks.")
        app.openVisitRow("return")
        let sixWeeks = app.buttons["treatmentFlow.next.weeks.6"]
        XCTAssertTrue(sixWeeks.waitToExist(timeout: 5), "the return did not open")
        app.scrollAboveBottomBar(sixWeeks)
        sixWeeks.tap()
        app.tapButton("treatmentFlow.form.saveButton")

        // Visit registered: until when it can be edited, the next steps, the summary with Open, and Done.
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        XCTAssertTrue(app.element("treatmentFlow.saved.lock").exists)
        app.openSavedSummary()
        let summaryNotes = app.element("treatmentFlow.saved.summary.notes")
        app.scrollAboveBottomBar(summaryNotes)
        XCTAssertTrue(summaryNotes.label.contains("sensitive"))
        XCTAssertTrue(app.buttons["treatmentFlow.saved.historyButton"].exists)
        XCTAssertTrue(app.buttons["treatmentFlow.next.bookButton"].exists)
        app.tapButton("treatmentFlow.saved.doneButton")
        XCTAssertTrue(app.element("treatmentFlow.debug.closed").waitToExist(timeout: 10))
    }

    /// P4 (D243): her consent Ana has not signed shows in the visit as "Sign here"; it opens client mode on it, and
    /// handing back mid-way keeps nothing and leaves it unsigned.
    func testSignHereOpensClientModeOnHerUnsignedConsent() {
        let app = XCUIApplication.launchedOnTreatmentFlow(extraArguments: ["-uiClientMode", "-uiPlan", "active"])
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let row = app.buttons["visitForm.signHere.C0FFEE00-0000-4000-8000-0000000D0001"]
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "no Sign here for her consent")
        app.scrollAboveBottomBar(row)
        row.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
        app.tapButton("clientMode.handBack")
        app.tapButton("clientMode.handBack.confirm")
        XCTAssertTrue(app.element("clientMode").waitToVanish(timeout: 15), "Hand back did not close client mode")
        XCTAssertTrue(row.waitToExist(timeout: 5), "an unsigned consent left the visit")
    }

    func testClosingKeepsTheDraftForLater() {
        let app = XCUIApplication.launchedOnTreatmentFlow(toastHold: true)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Calm skin.")

        app.tapButton("treatmentFlow.register.cancelButton")
        app.tapButton("treatmentFlow.keepButton")
        XCTAssertTrue(app.element("treatmentFlow.debug.closed").waitToExist(timeout: 10))
        // TS-02 W38: the screen beneath says nothing of the draft, so the toast does.
        XCTAssertTrue(app.element("toast.message.done").waitToExist(timeout: 8), "no Draft kept toast")
    }

    /// VISIT-1: closing a draft asks, and "Keep writing" is drawn and brings her back to the form (the popover the
    /// question opens from left out the cancel-role button).
    func testClosingOffersKeepWriting() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Calm skin.")

        app.tapButton("treatmentFlow.register.cancelButton")
        // The dialog's button and its label carry the identifier: the first is the button.
        let stay = app.buttons["treatmentFlow.stayButton"].firstMatch
        XCTAssertTrue(stay.waitToExist(timeout: 5), "Keep writing is not drawn")
        stay.tap()
        XCTAssertTrue(stay.waitToVanish(timeout: 5))
        XCTAssertTrue(app.element("treatmentFlow.form").exists)

        // Delete draft asks once more, with the kit's removal question, before the draft and its photos go.
        app.tapButton("treatmentFlow.register.cancelButton")
        app.tapButton("treatmentFlow.discardButton")
        let delete = app.buttons["removalDialog.delete"].firstMatch
        XCTAssertTrue(delete.waitToExist(timeout: 5), "deleting a draft did not ask")
        delete.tap()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToVanish(timeout: 10), "the flow did not close")
    }

    /// TS-02 W45: a photo deleted with one tap comes back with the toast's Undo.
    func testADeletedPhotoComesBackWithUndo() {
        let app = XCUIApplication.launchedOnTreatmentFlow(toastHold: true)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.camera.captureButton")
        app.tapButton("treatmentFlow.camera.saveButton")
        let tile = app.element(withPrefix: "treatmentFlow.photos.row.")
        XCTAssertTrue(tile.waitToExist(timeout: 20))

        tile.tap()
        app.tapButton("treatmentFlow.photos.deleteButton")
        XCTAssertTrue(app.element("toast.message.done").waitToExist(timeout: 8), "no Photo deleted toast")
        XCTAssertFalse(tile.exists, "the tile did not leave")

        app.tapButton("toast.action")
        XCTAssertTrue(tile.waitToExist(timeout: 10), "Undo did not bring the photo back")
    }

    func testFinalizedRecordOpensItsDetails() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Calm skin.")
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))

        app.tapButton("treatmentFlow.saved.historyButton")
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("visitDetail.field.notes").label.contains("Calm"))
    }

    /// CLI-09, WORK-11: a photo of the visit opens in the viewer, private, with who can see it, the
    /// permission box (D143l) and Share, which waits for neither (D143m).
    /// VISIT-2 item 42: the photo taken on the form is the one photo of the saved visit, in its summary and details.
    func testAVisitPhotoOpensInTheViewer() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.camera.captureButton")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        app.openSavedSummary()
        let summaryPhotos = app.element("treatmentFlow.saved.summary.photos")
        app.scrollAboveBottomBar(summaryPhotos)
        XCTAssertTrue(summaryPhotos.label.contains("1"), "the summary does not count the photo: \(summaryPhotos.label)")
        app.tapButton("treatmentFlow.saved.historyButton")
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))

        let tiles = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'visitDetail.photo.'"))
        let tile = tiles.firstMatch
        app.scrollUntilHittable(tile)
        XCTAssertEqual(tiles.count, 1, "the saved visit does not hold exactly the photo taken on the form")
        tile.tap()
        XCTAssertTrue(app.element("photoViewer.pages").waitToExist(timeout: 10), "the viewer did not open")
        XCTAssertTrue(app.element("photoViewer.visibility").exists)
        XCTAssertTrue(app.switches["photoViewer.permission"].exists, "the permission box is not there")
        XCTAssertTrue(app.buttons["photoViewer.shareButton"].isEnabled, "a private photo offers Share")
        app.tapButton("photoViewer.closeButton")
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
    }

    /// VISIT-2 items 31 and 43, at AX3: the camera covers the screen, its frame is 3:4 and the shutter is under it
    /// (D143 puts the small controls in its corners); on the review, who can see the photo sits above Save, never
    /// behind it.
    func testTheCameraFrameIsNeverCoveredAtLargeText() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted",
            "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"
        ])
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let take = app.buttons["treatmentFlow.photos.takeButton"]
        XCTAssertTrue(take.waitToExist(timeout: 10))
        app.scrollAboveBottomBar(take)
        take.tap()

        let capture = app.buttons["treatmentFlow.camera.captureButton"]
        XCTAssertTrue(capture.waitToExist(timeout: 15))
        let preview = app.element("treatmentFlow.camera.preview")
        XCTAssertTrue(preview.exists)
        assertPhotoFrame(preview.frame, above: capture.frame, "live")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.closeButton"].exists, "the full-screen camera has no Close")

        capture.tap()
        let save = app.buttons["treatmentFlow.camera.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 10))
        let who = app.element("treatmentFlow.camera.visibilityPicker")
        app.scrollUntilHittable(who)
        XCTAssertTrue(who.isHittable, "who can see the photo is not reachable")
        XCTAssertLessThanOrEqual(who.frame.maxY, save.frame.minY + 1, "who can see the photo is behind Save")

        app.buttons["treatmentFlow.camera.closeButton"].tap()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "Close did not go back to the form")
    }

    /// RECORDS-TREATMENT-14: after a visit with a reaction, the Saved step offers the reaction note and a reminder; Log
    /// a reaction opens the Incident sheet for this visit.
    func testAReactionOffersItsNextSteps() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Redness on the left cheek.")
        app.openVisitRow("result")
        let reaction = app.buttons["treatmentFlow.form.result.reaction"]
        XCTAssertTrue(reaction.waitToExist(timeout: 5), "how it went did not open")
        app.scrollAboveBottomBar(reaction)
        reaction.tap()
        // What happened, how strong it was and the follow up are short rows right there, each opening its own list
        // (D163, R8; board 15).
        let severityRow = app.element("visitForm.reaction.severityRow")
        XCTAssertTrue(severityRow.waitToExist(timeout: 5), "no severity row")
        app.scrollAboveBottomBar(severityRow)
        severityRow.tap()
        let mild = app.buttons["visitForm.reaction.severity.mild"]
        XCTAssertTrue(mild.waitToExist(timeout: 5), "the severity list did not open")
        app.scrollAboveBottomBar(mild)
        mild.tap()
        XCTAssertTrue(app.element("visitForm.reaction.followUpRow").waitToExist(timeout: 5), "no follow up row")
        app.tapButton("treatmentFlow.form.saveButton")

        let logReaction = app.buttons["treatmentFlow.saved.logReaction"]
        XCTAssertTrue(logReaction.waitToExist(timeout: 15))
        XCTAssertTrue(app.buttons["treatmentFlow.next.bookButton"].exists, "booking is offered, once")
        // Choosing how strong it was already logged the reaction, so its step shows as done and is not offered again.
        XCTAssertFalse(logReaction.isEnabled, "the reaction chosen in the form was not logged")
    }

    /// D163, R1, R2 and R5: one field is open at a time, its answer shows on the line, and the count moves.
    func testOneFieldIsOpenAndTheCountMoves() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let next = app.buttons["visitForm.nextField"]
        XCTAssertTrue(next.waitToExist(timeout: 10), "no Next")
        app.openVisitRow("result")
        let good = app.buttons["treatmentFlow.form.result.good"]
        XCTAssertTrue(good.waitToExist(timeout: 5), "how it went did not open")
        app.scrollAboveBottomBar(good)
        let before = next.label
        good.tap()
        XCTAssertTrue(good.isSelected)
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { next.label != before }, "the count did not move")
        app.openVisitRow("return")
        XCTAssertTrue(app.buttons["treatmentFlow.next.weeks.6"].waitToExist(timeout: 5), "the return did not open")
        XCTAssertTrue(good.waitToVanish(timeout: 5), "two fields are open")
    }

    /// D163, R9: with no service chosen the form asks for it first.
    func testTheServiceIsChosenFirst() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiAskService"
        ])
        XCTAssertTrue(app.buttons["visitForm.service.0"].waitToExist(timeout: 30), "the service is not asked")
        XCTAssertFalse(app.buttons["treatmentFlow.form.saveButton"].exists)
        app.tapButton("visitForm.service.0")
        XCTAssertTrue(app.buttons["treatmentFlow.form.saveButton"].waitToExist(timeout: 5), "no fields")
        XCTAssertTrue(app.buttons["visitForm.servicePicker"].exists)
    }

    func testVoicePathUsesWhatSheKeepsAfterTheReview() {
        let app = XCUIApplication.launchedOnTreatmentFlow(voice: true)

        XCTAssertTrue(app.buttons["treatmentFlow.register.voiceButton"].waitToExist(timeout: 30))
        app.tapButton("treatmentFlow.register.voiceButton")
        XCTAssertTrue(app.element("treatmentFlow.listening").waitToExist(timeout: 10))
        app.tapButton("treatmentFlow.listening.finishButton")

        // Check what I understood: every card starts on Use; one is set to Don't use and back.
        XCTAssertTrue(app.element("treatmentFlow.review").waitToExist(timeout: 20))
        let save = app.buttons["treatmentFlow.review.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 10))
        XCTAssertTrue(save.isEnabled)
        let dontUse = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'treatmentFlow.review.card.' AND identifier ENDSWITH '.drop'"
        )).firstMatch
        XCTAssertTrue(dontUse.waitToExist(timeout: 8))
        app.scrollAboveBottomBar(dontUse)
        dontUse.tap()
        XCTAssertTrue(dontUse.isSelected)
        save.tap()

        // The kept answers go back into the form; she reads them and finalizes herself.
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
    }

    /// D172: editing a record already finalized has only Save changes in the bar, and the bar at the top says who it
    /// is for with her allergy (the boards' Marina, allergic to fragrance, with a visit finalized ten minutes ago).
    func testAFinalizedRecordHasOnlySaveChangesAndTheAllergyInTheBar() {
        let app = XCUIApplication.launchedOnBoardClient("Marina", words: "today")
        let visit = app.element("clientRecord.visit.\(XCUIApplication.BoardSeed.todayRecord)")
        XCTAssertTrue(app.scrollUntilExists(visit), "no visit of today on the record")
        app.bringIntoView(visit)
        visit.tap()
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10), "the visit did not open")
        app.scrollToAndTap("visitDetail.completeButton")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 20), "the form did not open")

        XCTAssertTrue(app.buttons["treatmentFlow.form.saveButton"].waitToExist(timeout: 10), "no Save changes")
        XCTAssertFalse(app.buttons["visitForm.nextField"].exists, "a finalized record still has Next")
        XCTAssertFalse(app.element("visitForm.filledCount").exists, "a finalized record still has the count")
        let client = app.buttons["visitForm.navClient"]
        XCTAssertTrue(client.waitToExist(timeout: 5), "the client is not in the bar")
        XCTAssertTrue(client.label.contains("Marina"), "the bar does not name her: \(client.label)")
        XCTAssertTrue(client.label.contains("Fragrância"), "the bar does not say her allergy: \(client.label)")
    }

    /// D172: a save that worked shows "Draft saved at …" for a moment under the bar (held here by -uiToastHold).
    func testASaveShowsThePillUnderTheBar() {
        let app = XCUIApplication.launchedOnTreatmentFlow(toastHold: true)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Calm skin.")
        let pill = app.staticTexts["visitForm.savedPill.message.done"]
        XCTAssertTrue(pill.waitToExist(timeout: 10), "no saved pill")
        XCTAssertTrue(pill.label.contains("Draft saved"), "the pill says: \(pill.label)")
    }

    // MARK: - Helpers

    /// The frame is the photo's shape (3:4, within a point of rounding) and ends above the first control.
    private func assertPhotoFrame(_ frame: CGRect, above control: CGRect, _ tag: String) {
        XCTAssertGreaterThan(frame.height, 0, "\(tag): no frame")
        XCTAssertEqual(frame.width / frame.height, 3.0 / 4.0, accuracy: 0.02, "\(tag): the frame is not 3:4")
        XCTAssertLessThanOrEqual(frame.maxY, control.minY, "\(tag): a control is drawn over the frame")
    }
}
