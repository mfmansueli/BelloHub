//
//  AppointmentUITests.swift
//  BelloHubUITests
//

import XCTest

/// The visit screens: open a seeded visit, cancel it, and mark another visit as a no-show. The Calendar tab that pushes
/// the visit belongs to another slice, so the test opens it through the debug list (`-uiRoute appointments`).
@MainActor
final class AppointmentUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testOpenAVisitAndCancelIt() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")

        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        let header = app.buttons["appointment.clientRecordLink"].label
        XCTAssertTrue(header.hasPrefix("Ana Costa"), "the header says: \(header)")

        app.scrollToAndTap("appointment.cancelButton")
        XCTAssertTrue(app.element("cancelAppointment.form").waitToExist(timeout: 8))
        app.tapButton("cancelAppointment.confirmButton")

        XCTAssertTrue(app.element("cancelAppointment.done").waitToExist(timeout: 10))
        app.tapButton("cancelAppointment.doneButton")
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].waitToExist(timeout: 8))
    }

    /// D127, 9C: what Before you start showed sits on the appointment: Important to know under the round actions
    /// (`BeforeVisitCareCard`), and the row into the client's Documents (D173), which says a consent is missing.
    func testWhatMattersBeforeTheVisitIsOnTheAppointment() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        let header = app.buttons["appointment.clientRecordLink"]
        XCTAssertTrue(header.waitToExist(timeout: 20))
        let important = app.element("appointment.beforeVisit.important")
        XCTAssertTrue(important.waitToExist(timeout: 5), "no Important to know card under the header")
        XCTAssertTrue(important.label.contains("Fragrance"), "the card leaves out the allergy: \(important.label)")
        XCTAssertFalse(app.element("appointment.allergyNotice").exists, "the allergy shows twice")
        XCTAssertTrue(header.label.contains("Ana Costa"), "the visit's top leaves out the client: \(header.label)")
        // D166: a confirmed visit is the normal one, so no chip says it; the round actions come before the summary.
        XCTAssertFalse(app.staticTexts["appointment.statusChip"].exists, "a chip says the visit is confirmed")
        let message = app.buttons["appointment.messageButton"]
        XCTAssertTrue(message.exists, "no round actions")
        XCTAssertLessThan(message.frame.maxY, important.frame.minY, "the round actions are not above the summary")
        let health = app.buttons["appointment.healthLink"]
        for _ in 0 ..< 4 where !health.exists { app.swipeUp() }
        XCTAssertTrue(health.waitToExist(timeout: 8), "no way into her Documents")
        XCTAssertTrue(health.label.contains("consent on record"), "a missing consent is not said: \(health.label)")
        let patch = app.element("appointment.beforeVisit.check.patchTest")
        XCTAssertFalse(patch.exists, "a patch-test line with nothing to do")
        app.scrollToAndTap("appointment.healthLink")
        XCTAssertTrue(app.element("appointment.detail").waitToVanish(timeout: 8), "her record did not open")
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 10), "the record is not on Documents")
    }

    /// WORK-15: a missing consent is added from the visit's row into her Documents (D173).
    func testAMissingConsentIsAddedFromTheVisit() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))

        app.scrollToAndTap("appointment.healthLink")
        XCTAssertTrue(app.element("clientRecord.documents").waitToExist(timeout: 10), "the record is not on Documents")
        app.addDocument("clientRecord.documents.addConsent")
        XCTAssertTrue(app.buttons["consent.cancelButton"].waitToExist(timeout: 10), "the consent form did not open")
    }

    /// D62-7 (WORK-07): a booked visit is edited from its detail; her private note shows on it.
    func testEditABookedVisitAndWriteHerPrivateNote() {
        let app = XCUIApplication.launchedOnAppointments(toastHold: true)
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))

        app.tapButton("appointment.editButton")
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 8), "Edit did not open")
        let note = app.element("appointmentEdit.noteField")
        // A lazy form: the note's row exists once it is scrolled to, under Date and time (D338).
        XCTAssertTrue(note.waitToExist(timeout: 5) || app.scrollUntilExists(note))
        // The note now sits low on the form, under its Shows in line (D318): bring it up before the tap.
        app.bringIntoView(note)
        // In the form's row the field reads as one element with the title above it: its text view takes the tap.
        let input = note.textViews.firstMatch.exists ? note.textViews.firstMatch : note
        // Date and time above it makes the form long (D338): a tap while the scroll still settles can land on a time.
        _ = input.waitToBeHittable(timeout: 5)
        input.tap()
        if !app.keyboards.firstMatch.waitToExist(timeout: 3) { input.tap() }
        XCTAssertTrue(app.keyboards.firstMatch.waitToExist(timeout: 5), "the note did not take the keyboard")
        app.typeText("Bring the serum")
        app.tapButton("appointmentEdit.saveButton")

        // TS-02 W21: the sheet closed on save, so the toast lands on the visit beneath.
        XCTAssertTrue(app.element("toast.message.done").waitToExist(timeout: 8), "no Saved toast")

        // D310: the note is read in Before you start.
        let shown = app.element("appointment.beforeVisit.note")
        for _ in 0 ..< 6 where !shown.exists { app.swipeUp() }
        XCTAssertTrue(shown.waitToExist(timeout: 8), "the note is not on the visit")
        XCTAssertTrue(shown.label.contains("Bring the serum"), "the visit says: \(shown.label)")
    }

    /// FT-02: Edit appointment shows the plan the visit is a session of, and takes it out of the plan.
    func testEditTakesAVisitOutOfItsPlan() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        let planRow = app.element("appointment.sessionPlanRow")
        for _ in 0 ..< 4 where !planRow.exists { app.swipeUp() }
        XCTAssertTrue(planRow.waitToExist(timeout: 20), "Ana's visit is not in her plan")
        XCTAssertTrue(planRow.label.contains("session 3 of 6"), "the visit says: \(planRow.label)")

        app.swipeDown()
        app.tapButton("appointment.editButton")
        let picker = app.buttons["appointmentEdit.planPicker"].firstMatch
        for _ in 0 ..< 4 where !picker.exists { app.swipeUp() }
        XCTAssertTrue(picker.waitToExist(timeout: 8), "Edit has no plan picker")
        XCTAssertTrue(picker.label.contains("Skin barrier repair"), "the picker says: \(picker.label)")
        picker.tap()
        app.menuItem("appointmentEdit.plan.none", englishLabel: "No plan").tap()
        app.tapButton("appointmentEdit.saveButton")

        for _ in 0 ..< 4 where !planRow.exists { app.swipeUp() }
        XCTAssertTrue(planRow.waitToExist(timeout: 8))
        XCTAssertTrue(
            XCUIElement.poll(timeout: 8) { planRow.exists && planRow.label.contains("next is session") },
            "the visit still counts in the plan: \(planRow.label)"
        )
    }

    /// WORK-07: a guest is added to a booked visit she made herself; the length follows and the name is kept.
    /// WORK-24: a long delay offers Reschedule on each client's row, over the running-late sheet.
    func testRunningLateOffersReschedule() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))

        app.scrollToAndTap("appointment.runningLateButton")
        XCTAssertTrue(app.element("runningLate.form").waitToExist(timeout: 10))
        XCTAssertFalse(app.button(withPrefix: "runningLate.reschedule.").exists, "a short delay only tells")
        app.tapButton("runningLate.delay.30")
        let reschedule = app.button(withPrefix: "runningLate.reschedule.")
        XCTAssertTrue(reschedule.waitToExist(timeout: 5))
        reschedule.tap()
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 10), "Reschedule did not open")
        app.tapButton("appointmentEdit.cancelButton")
        XCTAssertTrue(app.element("runningLate.form").waitToExist(timeout: 5), "back on the running-late sheet")
    }

    func testAddAGuestToABookedVisit() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))

        app.tapButton("appointment.editButton")
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 8), "Edit did not open")
        let length = app.element("appointmentEdit.length")
        XCTAssertTrue(length.waitToExist(timeout: 5))
        let before = length.label
        XCTAssertFalse(app.buttons["appointmentEdit.saveButton"].isEnabled, "nothing changed yet")
        app.scrollUntilHittable(app.buttons["appointmentEdit.addGuestButton"])
        app.tapButton("appointmentEdit.addGuestButton")
        let field = app.textFields["appointmentEdit.guestField.0"]
        XCTAssertTrue(field.waitToExist(timeout: 5))
        field.tap()
        field.typeText("Carla")
        XCTAssertNotEqual(length.label, before, "a guest adds the service's time")
        app.tapButton("appointmentEdit.saveButton")
        XCTAssertTrue(app.element("appointmentEdit.form").waitToVanish(timeout: 8))

        app.tapButton("appointment.editButton")
        let saved = app.textFields["appointmentEdit.guestField.0"]
        app.scrollUntilHittable(saved)
        XCTAssertEqual(saved.value as? String, "Carla", "the guest's name is kept")
    }

    /// D62-8 (WORK-08): the client said yes on WhatsApp; "She confirmed" ends "No answer yet".
    func testSheConfirmedEndsNoAnswerYet() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))

        app.scrollToAndTap("appointment.sheConfirmedButton")

        XCTAssertTrue(app.element("appointment.reminderConfirmed").waitToExist(timeout: 8), "still waiting")
        XCTAssertFalse(app.element("appointment.reminderWaiting").exists)
    }

    func testMarkAMissedVisitAsANoShow() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")

        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        app.scrollToAndTap("appointment.noShowButton")
        XCTAssertTrue(app.element("noShowMark.form").waitToExist(timeout: 8))
        app.tapButton("noShowMark.confirmButton")

        XCTAssertTrue(app.element("noShowMark.done").waitToExist(timeout: 10))
        // WORK-23: the done screen leads on: a new time, or the client's no-show history.
        XCTAssertTrue(app.buttons["noShowMark.done.bookButton"].exists)
        app.tapButton("noShowMark.done.historyButton")
        XCTAssertTrue(app.element("noShowMark.done").waitToVanish(timeout: 8), "the history did not open")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("noShowMark.doneButton")
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].waitToExist(timeout: 8))
    }

    /// WORK-06: a missed visit leads to "Book a new time", and a no-show marked by mistake is undone right after.
    func testANoShowOffersANewTimeAndCanBeUndone() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        app.scrollToAndTap("appointment.noShowButton")
        app.tapButton("noShowMark.confirmButton")
        XCTAssertTrue(app.element("noShowMark.done").waitToExist(timeout: 10))
        app.tapButton("noShowMark.doneButton")

        app.scrollToAndTap("appointment.bookAgainButton")
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitToExist(timeout: 8),
                      "Book a new time did not open New appointment")
        app.tapButton("newAppointment.cancelButton")

        app.scrollToAndTap("appointment.undoNoShowButton")
        app.scrollToAndTap("appointment.completeButton")
        // Completing it again asks to register the visit: it was open again after the undo.
        XCTAssertTrue(app.buttons["appointment.registerNowButton"].waitToExist(timeout: 8),
                      "the visit was not open again after the undo")
    }

    /// CV-AN4 (D333c): a Done that did not save says so on top with Try again, the visit unchanged; Try again saves it.
    func testAFailedDoneSaysSoAndTryAgainSavesIt() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "appointments", "-uiRoute", "appointments", "-uiVaultWrites", "failAppointmentOnce"
        ])
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        app.scrollToAndTap("appointment.completeButton")

        let notice = app.element("appointment.actionFailed")
        XCTAssertTrue(notice.waitToExist(timeout: 8), "no notice for the Done that did not save")
        XCTAssertTrue(app.buttons["appointment.completeButton"].exists, "the visit changed although nothing saved")
        notice.buttons.firstMatch.tap()

        XCTAssertTrue(notice.waitToVanish(timeout: 8), "the notice stayed after Try again saved")
        XCTAssertTrue(app.buttons["appointment.registerNowButton"].waitToExist(timeout: 8), "Try again did not save")
    }

    /// WORK-06: "Mark completed" tapped by mistake is undone from the visit.
    func testAMistakenCompleteIsUndone() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        app.scrollToAndTap("appointment.completeButton")
        // "Register now?" shows as a popover on iOS 26 (its Later button is the tap outside).
        XCTAssertTrue(app.buttons["appointment.registerNowButton"].waitToExist(timeout: 8))
        // Outside the popover and away from the pinned button under it.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap()

        app.scrollToAndTap("appointment.undoCompleteButton")
        XCTAssertTrue(app.buttons["appointment.completeButton"].waitToExist(timeout: 8),
                      "Mark completed is not offered again after the undo")
    }

    /// D127, D169: the main step is pinned with its words, and it is nowhere else; with the top off the screen the bar
    /// holds the client and no second step.
    func testTheMainStepStaysPinnedAndTheBarHoldsTheClient() {
        let app = XCUIApplication.launchedOnAppointments(largestText: true)
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        XCTAssertFalse(app.element("appointment.bar.name").exists, "the bar repeats the client")
        let steps = app.buttons.matching(identifier: "appointment.completeButton")
        XCTAssertEqual(steps.count, 1, "the main step is not once on the screen")
        XCTAssertTrue(steps.firstMatch.isHittable, "the main step is not in sight at the top")
        XCTAssertEqual(steps.firstMatch.label, "Mark as completed")

        app.swipeUp()
        app.swipeUp()

        XCTAssertTrue(app.element("appointment.bar.name").waitToExist(timeout: 5), "no client in the bar")
        XCTAssertTrue(steps.firstMatch.isHittable, "the main step left the screen")
        XCTAssertFalse(app.buttons["appointment.bar.actionButton"].exists, "the bar repeats the main step")
    }

    /// "Register the visit now?" is asked once: Later leaves it closed, with Register visit still pinned.
    func testRegisterNowIsAskedOnce() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.buttons["appointment.clientRecordLink"].waitToExist(timeout: 20))
        app.tapButton("appointment.completeButton")
        let now = app.buttons["appointment.registerNowButton"]
        XCTAssertTrue(now.waitToExist(timeout: 8), "it does not ask to register")
        // The system's popover reports each of its buttons twice, in the same place (seen: two at one frame); one
        // question means Register now in one place.
        let places = Set(app.buttons.matching(identifier: "appointment.registerNowButton").allElementsBoundByIndex
            .map { "\($0.frame)" })
        XCTAssertEqual(places.count, 1, "it asks more than once: \(places)")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap()

        XCTAssertTrue(now.waitToVanish(timeout: 5), "the question stayed")
        app.swipeUp()
        XCTAssertFalse(now.waitToExist(timeout: 2), "it asks again")
        XCTAssertTrue(app.buttons["appointment.registerVisitButton"].isHittable, "Register visit is not pinned")
    }
}
