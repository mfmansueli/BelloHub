//
//  BookingSetupUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her booking setup, end to end: weekly hours with a break, the booking page paused with a return date, and the share
/// link screen with its address and QR code. Stage S5, screens 6.5, 6.7 and 6.8.
@MainActor
final class BookingSetupUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testHoursWithABreakThenPauseThenShareLink() {
        let app = XCUIApplication.launchedOnBookingSetup()

        // The More rows say where she stands: a page that is not online yet (S8) and the suggested week.
        app.tab(4).tap()
        XCTAssertTrue(app.buttons["more.bookingPageRow"].waitToExist(timeout: 8))
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "Not online yet"))
        XCTAssertTrue(waitForLabel(app.buttons["more.availabilityRow"], containing: "Mon to Fri"))

        // Hours: open Saturday, add a lunch break.
        app.tapButton("more.availabilityRow")
        app.flipSwitch("availability.dayToggle.7")
        XCTAssertTrue(app.buttons["availability.day.7"].label.contains("9:00"), app.buttons["availability.day.7"].label)
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addBreakButton"]))
        app.tapButton("availability.addBreakButton")
        app.type("Lunch", intoField: "availability.breakSheet.nameField")
        app.tapButton("availability.breakSheet.saveButton")
        let lunch = app.buttons["availability.break.0"]
        XCTAssertTrue(lunch.waitToExist(timeout: 5))
        XCTAssertTrue(lunch.label.contains("Lunch") && lunch.label.contains("every day"), lunch.label)

        // The row on More follows her change: Monday to Friday plus Saturday is no longer one run of the same hours.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.availabilityRow"].waitToExist(timeout: 5))
        XCTAssertTrue(waitForLabel(app.buttons["more.availabilityRow"], containing: "Mon to Sat"))

        // Pause the page with a return date.
        app.tapButton("more.bookingPageRow")
        app.flipSwitch("bookingSettings.acceptingSwitch", opens: app.switches["bookingSettings.pauseSheet.dateSwitch"])
        app.flipSwitch("bookingSettings.pauseSheet.dateSwitch")
        XCTAssertTrue(app.element("bookingSettings.pauseSheet.datePicker").waitToExist(timeout: 5))
        app.tapButton("bookingSettings.pauseSheet.confirmButton")
        XCTAssertTrue(app.element("bookingSettings.returnDatePicker").waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["bookingSettings.resumeButton"].exists)

        // The link screen: pick the suggested address, save it, see the link and its QR code.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tab(4).tap()
        // The row keeps saying "not online" while the page is not published; the pause shows once it is
        // (PublishUITests).
        XCTAssertTrue(waitForLabel(app.buttons["more.bookingPageRow"], containing: "Not online yet"))
        app.tapButton("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.shareRow"]))
        app.tapButton("bookingSettings.shareRow")
        app.tapButton("shareLink.suggestion.maria-silva")
        XCTAssertTrue(app.buttons["shareLink.saveAddressButton"].waitToExist(timeout: 5))
        let save = app.buttons["shareLink.saveAddressButton"]
        XCTAssertTrue(waitUntilEnabled(save), "a valid address can be saved before it can be checked")
        save.tap()
        XCTAssertTrue(app.element("shareLink.qr").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("shareLink.linkText").label.hasSuffix("bellohub.app/maria-silva"))
        XCTAssertTrue(app.element("shareLink.notOnline").exists, "the screen says the page is not online yet")
        XCTAssertTrue(app.buttons["shareLink.shareButton"].exists && app.buttons["shareLink.copyButton"].exists)
    }

    /// "Where you work" (owner, 2026-10-11): the seeded address shown on the Booking settings row and removed, then a
    /// new address, who sees it, the live preview with both map links, saved and shown on the row.
    func testWhereYouWork() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.workplaceRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        // The onboarded seed saves an address (UITestSeeding), so she starts with one and removes it.
        XCTAssertTrue(waitForLabel(row, containing: "Rua Augusta 1200"), row.label)
        app.tapButton("bookingSettings.workplaceRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["workplace.removeButton"]))
        app.tapButton("workplace.removeButton")
        app.tapButton("workplace.removeConfirmButton")
        XCTAssertTrue(app.element("workplace.preview.empty").waitToExist(timeout: 5)
                      || app.scrollUntilExists(app.element("workplace.preview.empty")))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(waitForLabel(row, containing: "Not added yet"), row.label)
        app.tapButton("bookingSettings.workplaceRow")

        XCTAssertTrue(app.element("workplace.preview.empty").waitToExist(timeout: 5))
        XCTAssertFalse(app.buttons["workplace.saveButton"].isEnabled, "an empty address cannot be saved")
        XCTAssertTrue(app.buttons["workplace.visibility.confirmedClients"].exists)
        app.type("Rua Oscar Freire 900", intoField: "workplace.streetField")
        app.type("01426-001", intoField: "workplace.postalCodeField")
        app.type("São Paulo", intoField: "workplace.cityField")

        XCTAssertTrue(app.scrollUntilExists(app.element("workplace.preview.address")))
        XCTAssertTrue(app.element("workplace.preview.address").label.contains("Rua Oscar Freire 900"))
        XCTAssertTrue(app.element("workplace.preview.address").label.contains("01426-001"))
        XCTAssertTrue(app.links["workplace.map.apple"].exists || app.buttons["workplace.map.apple"].exists)
        XCTAssertTrue(app.links["workplace.map.google"].exists || app.buttons["workplace.map.google"].exists)

        XCTAssertTrue(app.scrollUntilExists(app.buttons["workplace.saveButton"]))
        let save = app.buttons["workplace.saveButton"]
        XCTAssertTrue(waitUntilEnabled(save))
        save.tap()
        XCTAssertTrue(waitForLabel(app.buttons["workplace.saveButton"], containing: "Saved"))
        XCTAssertTrue(app.buttons["workplace.removeButton"].exists)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(waitForLabel(row, containing: "Rua Oscar Freire 900"), row.label)
    }

    /// SET-18: No-show protection opens Cancellations once; there, the link back to No-show protection goes back
    /// instead of stacking a third screen.
    /// SET-21: a swipe on a day off asks before it deletes; Cancel keeps it.
    func testSwipingADayOffAsksFirst() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.availabilityRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addDayOffButton"]))
        app.tapButton("availability.addDayOffButton")
        app.tapButton("availability.dayOffSheet.saveButton")
        let row = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'availability.dayOff.'")).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 5))

        row.swipeLeft()
        app.buttons.matching(NSPredicate(format: "label == 'Delete'")).firstMatch.tap()
        // A dialog button shows up twice in the tree (the button and its label): take the first.
        let confirm = app.buttons["availability.dayOff.deleteConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "a swipe does not delete without a word")
        XCTAssertTrue(row.exists)
        confirm.tap()
        XCTAssertTrue(app.element("availability.daysOff.empty").waitToExist(timeout: 5))
    }

    func testPolicyScreensDoNotStackInALoop() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.noShowRow"]))
        app.tapButton("bookingSettings.noShowRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["noShowPolicy.freePeriodRow"]))
        app.tapButton("noShowPolicy.freePeriodRow")
        XCTAssertTrue(app.element("cancelPolicy.ruleText").waitToExist(timeout: 5))
        XCTAssertTrue(app.scrollUntilExists(app.buttons["cancelPolicy.noShowRow"]))
        app.tapButton("cancelPolicy.noShowRow")
        XCTAssertTrue(app.waitUntilGone(app.element("cancelPolicy.ruleText")))
        XCTAssertTrue(app.buttons["noShowPolicy.freePeriodRow"].waitToExist(timeout: 5), "back on No-show")

        // One back reaches the booking page: the stack held only the two policy screens.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["bookingSettings.noShowRow"].waitToExist(timeout: 5))
    }

    func testPoliciesAndQuickReplies() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.cancelRow"]))

        // Cancellations: a longer free window changes what clients read.
        app.tapButton("bookingSettings.cancelRow")
        // The free window is a native menu (PICK-1); its items carry the formatted length, not an identifier.
        app.tapButton("cancelPolicy.windowMenu")
        let fortyEight = app.buttons.matching(NSPredicate(format: "label BEGINSWITH '48'")).firstMatch
        XCTAssertTrue(fortyEight.waitToExist(timeout: 5), "the 48-hour option is in the menu")
        fortyEight.tap()
        XCTAssertTrue(app.scrollUntilExists(app.element("cancelPolicy.ruleText")))
        XCTAssertTrue(app.element("cancelPolicy.ruleText").label.contains("48"),
            app.element("cancelPolicy.ruleText").label)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForLabel(app.buttons["bookingSettings.cancelRow"], containing: "48"))

        // No-show protection: switch it off and the sentence goes away.
        app.tapButton("bookingSettings.noShowRow")
        XCTAssertTrue(app.element("noShowPolicy.ruleText").waitToExist(timeout: 5))
        app.flipSwitch("noShowPolicy.masterSwitch")
        XCTAssertTrue(app.element("noShowPolicy.offNote").waitToExist(timeout: 5))
        XCTAssertTrue(app.waitUntilGone(app.element("noShowPolicy.ruleText")))

        // Quick replies: edit the first one and see it saved.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.quickRepliesRow")
        let first = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'quickReplies.row.'")).firstMatch
        XCTAssertTrue(first.waitToExist(timeout: 8))
        first.tap()
        XCTAssertTrue(app.element("quickReplyEditor.messageField").waitToExist(timeout: 5))
        app.tapButton("quickReplyEditor.word.link")
        app.tapButton("quickReplyEditor.saveButton")
        XCTAssertTrue(app.buttons["quickReplyEditor.saveButton"].label.contains("Saved"))
    }

    /// D56: the slot interval menu and "Keep my day compact" sit with the booking rules; switching the compact day
    /// off is kept when she comes back.
    func testSlotIntervalAndCompactDay() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        // Start times and the compact day sit under "More options" (routine item 10).
        let moreOptions = app.buttons["bookingSettings.moreOptions"]
        XCTAssertTrue(app.scrollUntilExists(moreOptions))
        XCTAssertFalse(app.buttons["bookingSettings.slotStepPicker"].exists, "closed while both are at their default")
        moreOptions.tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.slotStepPicker"]))
        XCTAssertTrue(app.buttons["bookingSettings.slotStepPicker"].label.contains("15"),
                      app.buttons["bookingSettings.slotStepPicker"].label)
        let compact = app.switches["bookingSettings.compactToggle"]
        XCTAssertTrue(app.scrollUntilExists(compact))
        XCTAssertEqual(compact.value as? String, "1", "on by default")
        app.flipSwitch("bookingSettings.compactToggle")
        XCTAssertEqual(compact.value as? String, "0")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.bookingPageRow")
        // A changed option opens "More options" by itself.
        let again = app.switches["bookingSettings.compactToggle"]
        XCTAssertTrue(app.scrollUntilExists(again))
        XCTAssertEqual(again.value as? String, "0", "her choice was kept")
    }

    // MARK: - Helpers

    private func waitForLabel(_ element: XCUIElement, containing text: String, timeout: TimeInterval = 8) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.exists && element.label.contains(text) }
    }

    private func waitUntilEnabled(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.exists && element.isEnabled }
    }

    /// D115: "Where you see clients" has the setup's cards; home visits save the area alone, and the address search
    /// fills the fields of her place.
    func testWhereYouSeeClientsHomeVisitsAndSearch() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openMoreRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.workplaceRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        app.tapButton("bookingSettings.workplaceRow")

        app.tapButton("workplace.mode.clientHomes")
        XCTAssertTrue(app.waitUntilGone(app.textFields["workplace.streetField"]), "home visits ask no address")
        app.type("Zona Sul", intoField: "workplace.areaField")
        app.dismissKeyboard()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["workplace.saveButton"]))
        app.tapButton("workplace.saveButton")
        XCTAssertTrue(waitForLabel(app.buttons["workplace.saveButton"], containing: "Saved"))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(waitForLabel(row, containing: "Zona Sul"), row.label)

        app.tapButton("bookingSettings.workplaceRow")
        app.tapButton("workplace.mode.both")
        app.tapButton("workplace.addressSearchButton")
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitToExist(timeout: 5))
        search.tap()
        search.typeText("Rua")
        app.tapButton("addressSearch.result.1")
        let street = app.textFields["workplace.streetField"]
        XCTAssertTrue(street.waitToExist(timeout: 5))
        XCTAssertEqual(street.value as? String, "Avenida Paulista, 900")
    }
}
