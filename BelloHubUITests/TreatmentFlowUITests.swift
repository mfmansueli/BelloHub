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
        XCTAssertTrue(app.element("visitForm.autosave").label.isEmpty == false)

        // Then the note, the next visit, and Finalize.
        app.typeNotes("Skin a little sensitive around the cheeks.")
        let sixWeeks = app.buttons["treatmentFlow.next.weeks.6"]
        app.scrollAboveBottomBar(sixWeeks)
        sixWeeks.tap()
        app.tapButton("treatmentFlow.form.saveButton")

        // Visit registered: until when it can be edited, the next steps, the summary with Open, and Done.
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        XCTAssertTrue(app.element("treatmentFlow.saved.lock").exists)
        let summaryNotes = app.element("treatmentFlow.saved.summary.notes")
        app.scrollAboveBottomBar(summaryNotes)
        XCTAssertTrue(summaryNotes.label.contains("sensitive"))
        XCTAssertTrue(app.buttons["treatmentFlow.saved.historyButton"].exists)
        XCTAssertTrue(app.buttons["treatmentFlow.next.bookButton"].exists)
        app.tapButton("treatmentFlow.saved.doneButton")
        XCTAssertTrue(app.element("treatmentFlow.debug.closed").waitToExist(timeout: 10))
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

    /// CLI-09, WORK-11: a photo of the visit opens in the viewer, private, with who can see it and no Share.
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
        app.tapButton("treatmentFlow.saved.historyButton")
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))

        let tile = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'visitDetail.photo.'")).firstMatch
        app.scrollUntilHittable(tile)
        tile.tap()
        XCTAssertTrue(app.element("photoViewer.pages").waitToExist(timeout: 10), "the viewer did not open")
        XCTAssertTrue(app.element("photoViewer.visibility").exists)
        XCTAssertFalse(app.buttons["photoViewer.shareButton"].exists, "a private photo offers no Share")
        app.tapButton("photoViewer.closeButton")
        XCTAssertTrue(app.element("visitDetail.overview").waitToExist(timeout: 10))
    }

    /// RECORDS-TREATMENT-14: after a visit with a reaction, the Saved step offers the reaction note, a check visit and
    /// a reminder; Log a reaction opens the Incident sheet for this visit.
    func testAReactionOffersItsNextSteps() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.typeNotes("Redness on the left cheek.")
        let reaction = app.buttons["treatmentFlow.form.result.reaction"]
        app.scrollAboveBottomBar(reaction)
        reaction.tap()
        app.tapButton("treatmentFlow.form.saveButton")

        let logReaction = app.buttons["treatmentFlow.saved.logReaction"]
        XCTAssertTrue(logReaction.waitToExist(timeout: 15))
        XCTAssertTrue(app.buttons["treatmentFlow.saved.bookCheck"].exists)
        app.bringIntoView(logReaction)
        logReaction.tap()
        XCTAssertTrue(app.element("incident.form").waitToExist(timeout: 10), "the reaction note did not open")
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
}
