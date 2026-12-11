//
//  HomeUITests.swift
//  BelloHubUITests
//

import XCTest

/// The Home flow (routine-a item 4): the seeded visits are on Home, one of them opens the visit detail, today's
/// reminders open the follow-up queue and its message sheet (nothing is sent by the app itself), and the two starts
/// (Book, Register) are two of the round actions right under the next visit (D162).
@MainActor
final class HomeUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTodaysVisitsOpenAndAReminderOpensTheMessageSheet() {
        let app = XCUIApplication.launchedOnHome()
        XCTAssertTrue(app.element("home.next").waitToExist(timeout: 10), "the next visit is not on Home")
        XCTAssertTrue(app.elements(prefix: "home.visit.").firstMatch.waitToExist(timeout: 5),
                      "the rest of today is empty")

        // A visit of "The rest of today" opens the visit detail.
        app.scrollToAndTap(prefix: "home.visit.")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 5), "the visit did not open")
        app.goBack()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))

        // "To sort out" lists the reminder that is ready; the queue opens on its reminders, and "Send reminder" opens
        // the message sheet. She presses send in WhatsApp herself; the row then says the chat was opened, not sent.
        app.scrollToAndTap(prefix: "home.today.reminders")
        XCTAssertTrue(app.element("followUps.screen").waitToExist(timeout: 5), "the queue did not open")
        XCTAssertTrue(app.elements(prefix: "followUps.reason.reminder:").firstMatch.waitToExist(timeout: 5))
        app.scrollToAndTap(prefix: "followUps.action.reminder:")
        XCTAssertTrue(app.element("messageClient.form").waitToExist(timeout: 5),
                      "the message sheet did not open")
        app.tapButton("messageClient.closeButton")
        XCTAssertTrue(app.element("followUps.screen").waitToExist(timeout: 5))
    }

    /// HOME-01, D115: on a first day with no link the Home card says so and opens the booking page settings; once her
    /// link is saved, the card puts the page online in one tap and goes away.
    func testPageNotOnlineCardOpensTheBookingPageAndLeavesOnceLive() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiOnline", "fake"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        XCTAssertTrue(app.element("home.pageOffline").waitToExist(timeout: 5), "no card while the page is offline")
        XCTAssertTrue(app.element("home.pageOffline.message").label.contains("link"), "the missing link is not said")
        app.tapButton("home.pageOffline.openButton")
        XCTAssertTrue(app.element("bookingSettings.notOnline").waitToExist(timeout: 8), "no booking page")

        // Choose the suggested link and save it, without going online there.
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        // Save stays disabled while the suggestion is being checked (a 400 ms pause, then the server): a tap before
        // the answer does nothing, which is what failed on a busy run.
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 8), "the suggested link never became saveable")
        save.tap()
        XCTAssertTrue(app.element("shareLink.qr").waitToExist(timeout: 5), "the link was not saved")

        app.tab(0).tap()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tapButton("home.pageOffline.button")
        XCTAssertTrue(app.waitUntilGone(app.element("home.pageOffline"), timeout: 10),
                      "the card stayed after going online")
    }

    /// HOME-01 (D315): once her page is online, a clear day offers "Share your link" under the empty state.
    func testAClearDayOffersToShareTheLinkOnceThePageIsLive() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        XCTAssertTrue(app.element("home.empty").waitToExist(timeout: 10), "the day is not clear")
        XCTAssertFalse(app.buttons["home.empty.shareLink"].exists, "Share your link before the page is online")
        app.tapButton("home.pageOffline.openButton")
        app.tapButton("bookingSettings.chooseAddressButton")
        app.tapButton("shareLink.suggestion.maria-silva")
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(save.waitToBeEnabled(timeout: 8), "the suggested link never became saveable")
        save.tap()
        XCTAssertTrue(app.element("shareLink.qr").waitToExist(timeout: 5), "the link was not saved")
        app.tab(0).tap()
        app.tapButton("home.pageOffline.button")
        XCTAssertTrue(app.buttons["home.empty.shareLink"].waitToExist(timeout: 10), "no Share your link once live")
    }

    func testTheStartsSitUnderTheNextVisitAndTheQueueGroupsAClient() {
        let app = XCUIApplication.launchedOnHome()
        let next = app.element("home.next")
        let newAppointment = app.buttons["home.quick.newAppointment"]
        let registerVisit = app.buttons["home.quick.registerVisit"]
        XCTAssertTrue(next.waitToExist(timeout: 10), "the next visit is not on Home")
        XCTAssertTrue(newAppointment.waitToExist(timeout: 5))
        let open = app.buttons["home.next.open"]
        // D162: four round actions on one line right under the card, always in this order, then the rest of the day.
        let late = app.buttons["home.next.runningLate"]
        XCTAssertTrue(late.waitToExist(timeout: 5), "no Late for a visit of today")
        XCTAssertGreaterThanOrEqual(open.frame.minY, next.frame.maxY - 1, "the actions are not under the card")
        XCTAssertEqual(open.frame.midY, late.frame.midY, accuracy: 24, "the actions are not on one line")
        let order = [open, newAppointment, registerVisit, late].map(\.frame.midX)
        XCTAssertEqual(order, order.sorted(), "the actions are not in their order")
        let left = app.buttons["home.rest.left"]
        XCTAssertTrue(left.waitToExist(timeout: 5), "no rest of the day")
        XCTAssertGreaterThan(left.frame.minY, newAppointment.frame.maxY, "the rest of the day is above the actions")
        app.scrollToAndTap(prefix: "home.reachOut.open")
        XCTAssertTrue(app.element("followUps.screen").waitToExist(timeout: 5))
        XCTAssertTrue(app.elements(prefix: "followUps.reason.").firstMatch.waitToExist(timeout: 5),
                      "every suggestion says why it is there")
        app.chooseFollowUps(.birthdays)
        XCTAssertTrue(app.elements(prefix: "followUps.reason.birthday:").firstMatch.waitToExist(timeout: 5))
        app.goBack()
        app.scrollToTop()
        if !newAppointment.isHittable { app.swipeUp() }
        app.tapButton("home.quick.newAppointment")
        XCTAssertTrue(app.buttons["newAppointment.cancelButton"].waitToExist(timeout: 5))
    }

    func testRecordsToFollowUpAndRegisterVisitOpenTheVisitForm() {
        let app = XCUIApplication.launchedOnHome()
        // Julia's visit earlier today is completed with nothing written: it waits under "To sort out".
        app.scrollToAndTap(prefix: "home.records.unwritten:")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "the visit form did not open")
        // Nothing written: the form closes at once and leaves no draft.
        app.tapButton("treatmentFlow.register.cancelButton")

        app.scrollToTop()
        if !app.buttons["home.quick.registerVisit"].isHittable { app.swipeUp() }
        app.tapButton("home.quick.registerVisit")
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 5), "no client picker")
        app.tapButton("clientPicker.client.\(Self.julia)")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "no visit form for Julia")
    }

    func testAPastVisitStillBookedIsClosedFromHome() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiVisitToClose"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        // One of several lines: a tap opens it in place.
        let card = app.buttons["toClose.visit.\(Self.larissaOpenVisit)"]
        app.scrollToAndTap("toClose.visit.\(Self.larissaOpenVisit)")
        app.scrollToAndTap("toClose.visit.\(Self.larissaOpenVisit).complete")
        let gone = NSPredicate(format: "exists == false")
        expectation(for: gone, evaluatedWith: card)
        waitForExpectations(timeout: 10)
    }

    func testTheRecordStartsFromTheAppointmentAheadOfTheBookedTime() {
        let app = XCUIApplication.launchedOnHome()
        // Camila's visit starts in half an hour: the appointment's round action already opens her record (D127, D166).
        app.tapButton("home.next.open")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "no appointment")
        XCTAssertTrue(app.element("appointment.beforeYouStart").waitToExist(timeout: 10), "no summary before the visit")
        XCTAssertTrue(app.buttons["appointment.registerVisitButton"].waitToExist(timeout: 10), "no Register visit")
        app.tapButton("appointment.registerVisitButton")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "the visit form did not open")
    }

    func testBookReturnFromTheSavedStepOpensNewAppointment() {
        let app = XCUIApplication.launchedOnHome()
        app.scrollToAndTap(prefix: "home.records.unwritten:")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "the visit form did not open")
        app.typeNotes("Calm skin.")
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.next.bookButton")
        XCTAssertTrue(app.buttons["newAppointment.cancelButton"].waitToExist(timeout: 10), "no New appointment")
        let serviceRow = app.buttons["newAppointment.serviceRow"]
        XCTAssertTrue(serviceRow.waitToExist(timeout: 5), "no service row")
        // The row reads "Service, Choose" until one is chosen.
        XCTAssertFalse(serviceRow.label.contains("Choose"), "no service chosen: \(serviceRow.label)")
    }

    // MARK: - Helpers

    /// Julia Mendes in `HomeUITestSeeding`.
    private static let julia = "A9902200-0000-4000-8000-000000000001"
    /// Larissa's visit of yesterday, still booked, with `-uiVisitToClose`.
    private static let larissaOpenVisit = "A9902200-0000-4000-8000-000000000105"

    func testTheAvatarOpensQuickAccessAndARowOpensItsScreenInMore() {
        let app = XCUIApplication.launchedOnHome()
        XCTAssertTrue(app.buttons["home.avatarButton"].waitToExist(timeout: 10), "the avatar is not a button")
        app.tapButton("home.avatarButton")

        // The sheet holds her profile, her link and the settings she uses most.
        let services = app.buttons["home.quickAccess.services"]
        XCTAssertTrue(services.waitToExist(timeout: 5), "quick access did not open")
        XCTAssertTrue(app.buttons["home.quickAccess.profile"].exists)
        XCTAssertTrue(app.element("bookingSettings.linkText").exists, "the booking link card is missing")
        XCTAssertTrue(app.buttons["home.quickAccess.allSettings"].exists, "All settings is missing")

        // A row closes the sheet and opens the same screen as in More.
        app.tapButton("home.quickAccess.services")
        XCTAssertTrue(app.addButton(of: "services").waitToExist(timeout: 5), "Services did not open in More")
        XCTAssertFalse(app.buttons["home.quickAccess.services"].exists, "the sheet stayed open")
    }
}
