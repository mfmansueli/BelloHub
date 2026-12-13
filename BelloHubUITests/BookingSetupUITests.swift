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
        XCTAssertTrue(app.scrollUntilExists(lunch))
        XCTAssertTrue(lunch.label.contains("Lunch") && lunch.label.contains("every day"), lunch.label)

        // The row on More follows her change: Monday to Friday plus Saturday is no longer one run of the same hours.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.availabilityRow"].waitToExist(timeout: 5))
        XCTAssertTrue(waitForLabel(app.buttons["more.availabilityRow"], containing: "Mon to Sat"))

        // Pause the page with a return date.
        app.tapButton("more.bookingPageRow")
        app.flipSwitch("bookingSettings.acceptingSwitch", opens: app.buttons["bookingSettings.pauseSheet.backOn.date"])
        app.tapButton("bookingSettings.pauseSheet.backOn.date")
        XCTAssertTrue(app.element("bookingSettings.pauseSheet.datePicker").waitToExist(timeout: 5))
        app.tapButton("bookingSettings.pauseSheet.saveButton")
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
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5), "a valid address can be saved before it can be checked")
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
        app.openSettingsRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.requirements.placeRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        // The onboarded seed saves an address (UITestSeeding), so she starts with one and removes it.
        XCTAssertTrue(waitForLabel(row, containing: "Rua Augusta 1200"), row.label)
        app.tapButton("bookingSettings.requirements.placeRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["workplace.removeButton"]))
        app.tapButton("workplace.removeButton")
        app.tapButton("workplace.removeConfirmButton")
        XCTAssertTrue(app.element("workplace.preview.empty").waitToExist(timeout: 5)
                      || app.scrollUntilExists(app.element("workplace.preview.empty")))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { !row.label.contains("Rua Augusta") }, row.label)
        app.tapButton("bookingSettings.requirements.placeRow")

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
        XCTAssertTrue(save.waitToBeEnabled(timeout: 5))
        save.tap()
        XCTAssertTrue(app.buttons["workplace.saveButton"].waitToBeDisabled(timeout: 10), "Save did not dim once saved")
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
        app.openSettingsRow("more.availabilityRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addDayOffButton"]))
        app.tapButton("availability.addDayOffButton")
        app.tapButton("availability.dayOffSheet.saveButton")
        let row = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'availability.dayOff.'")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row))
        app.bringIntoView(row)

        row.swipeLeft()
        app.buttons.matching(NSPredicate(format: "label == 'Delete'")).firstMatch.tap()
        // A dialog button shows up twice in the tree (the button and its label): take the first.
        let confirm = app.buttons["availability.dayOff.deleteConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "a swipe does not delete without a word")
        XCTAssertTrue(row.exists)
        confirm.tap()
        XCTAssertTrue(app.element("availability.daysOff.empty").waitToExist(timeout: 5))
    }

    func testPoliciesAndQuickReplies() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.policyRow"]))

        // Cancellations: a longer free window changes what clients read.
        app.tapButton("bookingSettings.policyRow")
        // The free window is a native menu (PICK-1); its items carry the formatted length, not an identifier.
        app.tapButton("bookingPolicy.windowMenu")
        let fortyEight = app.buttons.matching(NSPredicate(format: "label CONTAINS '48'")).firstMatch
        XCTAssertTrue(fortyEight.waitToExist(timeout: 5), "the 48-hour option is in the menu")
        fortyEight.tap()
        XCTAssertTrue(app.scrollUntilExists(app.element("bookingPolicy.ruleText")))
        XCTAssertTrue(app.element("bookingPolicy.ruleText").label.contains("48"),
            app.element("bookingPolicy.ruleText").label)
        // No-show protection, on the same screen (D285): switch it off and its sentence leaves what clients read.
        XCTAssertTrue(app.scrollUntilExists(app.element("bookingPolicy.protectSwitch")))
        app.flipSwitch("bookingPolicy.protectSwitch")
        XCTAssertTrue(app.element("bookingPolicy.offNote").waitToExist(timeout: 5))
        XCTAssertTrue(app.scrollUntilExists(app.element("bookingPolicy.ruleText")))
        XCTAssertFalse(app.element("bookingPolicy.ruleText").label.contains("missed"))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForLabel(app.buttons["bookingSettings.policyRow"], containing: "48"))

        // Quick replies: edit the first one and see it saved.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.quickRepliesRow")
        let first = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'quickReplies.row.'")).firstMatch
        XCTAssertTrue(first.waitToExist(timeout: 8))
        first.tap()
        XCTAssertTrue(app.element("quickReplyEditor.messageField").waitToExist(timeout: 5))
        app.tapButton("quickReplyEditor.word.link")
        app.tapButton("quickReplyEditor.saveButton")
        XCTAssertTrue(app.buttons["quickReplyEditor.saveButton"].waitToVanish(timeout: 5), "Save closes the editor")
    }

    /// MR-BB2, BB11 (D286, D289): each part of the page's thumbnail opens the screen its row opens, and "See the whole
    /// page" asks for an address first while she has none.
    func testThumbnailPartsOpenTheirScreens() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        let place = app.buttons["bookingSettings.thumbnail.place"]
        XCTAssertTrue(app.scrollUntilExists(place))
        app.scrollUntilHittable(place)
        place.tap()
        XCTAssertTrue(app.textFields["workplace.streetField"].waitToExist(timeout: 5), "the place opens Where you work")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let whole = app.buttons["bookingSettings.thumbnail.seeWhole"]
        XCTAssertTrue(app.scrollUntilExists(whole))
        app.scrollUntilHittable(whole)
        whole.tap()
        // No address yet: Your link comes first (the preview lives under her address).
        XCTAssertTrue(app.buttons["shareLink.suggestion.maria-silva"].waitToExist(timeout: 5), "Your link opens")
        XCTAssertFalse(app.element("pagePreview.banner").exists, "no preview without an address")
        app.tapButton("shareLink.suggestion.maria-silva")
        app.tapButton("shareLink.saveAddressButton")
        XCTAssertTrue(app.element("shareLink.qr").waitToExist(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // With an address the sheet opens: the page in preview, or what kept it from opening, and Close.
        XCTAssertTrue(app.scrollUntilExists(whole))
        app.scrollUntilHittable(whole)
        whole.tap()
        let opened = app.element("pagePreview.banner").waitToExist(timeout: 8)
            || app.element("pagePreview.message").waitToExist(timeout: 2)
        XCTAssertTrue(opened, "the whole-page sheet")
        app.tapButton("pagePreview.closeButton")
        XCTAssertTrue(app.buttons["pagePreview.closeButton"].waitToVanish(timeout: 5))
    }

    /// D56, MR-BB6: the start-times menu and "Keep my day compact" sit in "Your hours", always open; switching the
    /// compact day off says "Updated" under the preview and is kept when she comes back.
    func testSlotIntervalAndCompactDay() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["bookingSettings.slotStepPicker"]))
        XCTAssertTrue(app.buttons["bookingSettings.slotStepPicker"].label.contains("15"),
                      app.buttons["bookingSettings.slotStepPicker"].label)
        let compact = app.switches["bookingSettings.compactToggle"]
        XCTAssertTrue(app.scrollUntilExists(compact))
        XCTAssertEqual(compact.value as? String, "1", "on by default")
        app.flipSwitch("bookingSettings.compactToggle")
        XCTAssertEqual(compact.value as? String, "0")
        XCTAssertTrue(app.element("bookingSettings.preview.updated").waitToExist(timeout: 5), "the Updated line")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.bookingPageRow")
        let again = app.switches["bookingSettings.compactToggle"]
        XCTAssertTrue(app.scrollUntilExists(again))
        XCTAssertEqual(again.value as? String, "0", "her choice was kept")
    }

    // MARK: - Helpers

    private func waitForLabel(_ element: XCUIElement, containing text: String, timeout: TimeInterval = 8) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.exists && element.label.contains(text) }
    }

    /// D115: "Where you see clients" has the setup's cards; home visits save the area alone, and the address search
    /// fills the fields of her place.
    func testWhereYouSeeClientsHomeVisitsAndSearch() {
        let app = XCUIApplication.launchedOnBookingSetup()
        app.openSettingsRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.requirements.placeRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        app.tapButton("bookingSettings.requirements.placeRow")

        app.tapButton("workplace.mode.clientHomes")
        XCTAssertTrue(app.waitUntilGone(app.textFields["workplace.streetField"]), "home visits ask no address")
        app.type("Zona Sul", intoField: "workplace.areaField")
        app.dismissKeyboard()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["workplace.saveButton"]))
        app.tapButton("workplace.saveButton")
        XCTAssertTrue(app.buttons["workplace.saveButton"].waitToBeDisabled(timeout: 10), "Save did not dim once saved")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(waitForLabel(row, containing: "Zona Sul"), row.label)

        app.tapButton("bookingSettings.requirements.placeRow")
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
