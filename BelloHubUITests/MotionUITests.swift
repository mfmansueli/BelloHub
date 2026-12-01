//
//  MotionUITests.swift
//  BelloHubUITests
//

import XCTest

/// The screens that gained motion on 2026-10-12 (docs/09-MOTION.md section 8) still work while it plays
/// (`-uiAnimate` keeps the animations on in a UI test) and with Reduce Motion (`-uiReduceMotion`): the day slides,
/// a request answered leaves its card, a queue row set aside leaves the list, the treatment flow shows its seal and
/// flashes on a shot and never blocks the next tap. Every assertion is on the final state, found by waiting on a
/// condition, so a slow simulator never fails a test that only has to settle. The default launch (`-uiTesting`) keeps
/// every other suite instant.
@MainActor
final class MotionUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    // MARK: - Calendar: the day and the week page under the finger, a chosen day crossfades (D118)

    func testTheCalendarChangesDayAndWeekWhileItAnimates() {
        walkCalendar(extra: ["-uiAnimate"])
    }

    func testTheCalendarChangesDayAndWeekWithReduceMotion() {
        walkCalendar(extra: ["-uiReduceMotion"])
    }

    private func walkCalendar(extra: [String]) {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiCalendar"] + extra)
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()
        let first = selectedDayLabel(app)
        XCTAssertNotNil(first, "no day is selected")

        // Next day by a swipe: the strip's selection moves and the day's content is the new one.
        app.swipeCalendar(forward: true)
        XCTAssertTrue(waitUntil { self.selectedDayLabel(app) != first }, "the selected day did not change")
        let second = selectedDayLabel(app)
        XCTAssertTrue(app.element("calendar.slot.9").waitToExist(timeout: 5), "the new day shows no hours")

        // Back again, then a tap on a day of the strip (a jump: it crossfades).
        app.swipeCalendar(forward: false)
        XCTAssertTrue(waitUntil { self.selectedDayLabel(app) == first }, "the previous day did not come back")
        // A day other than the selected one: on the strip's last day (a Saturday, with Sunday first) the last day
        // of the strip is the selected one, and tapping it changes nothing.
        let screen = app.windows.firstMatch.frame
        let strip = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.stripDay.' AND selected == false"))
            .allElementsBoundByIndex.last { screen.contains($0.frame) }
        strip?.tap()
        XCTAssertTrue(waitUntil { self.selectedDayLabel(app) != first }, "a day of the strip was not selected")
        XCTAssertNotEqual(second, nil)

        // Week and back: the week grid is the final state (its day-view button), and the day returns.
        app.chooseSegment("calendar.modePicker", index: 1)
        XCTAssertTrue(app.element("calendar.week.dayViewButton").waitToExist(timeout: 8), "no week grid")
        app.swipeCalendar(forward: true)
        XCTAssertTrue(app.element("calendar.week.dayViewButton").waitToExist(timeout: 8), "the next week is empty")
        app.chooseSegment("calendar.modePicker", index: 0)
        let stripDay = app.elements(prefix: "calendar.stripDay.").firstMatch
        XCTAssertTrue(stripDay.waitToExist(timeout: 8), "no day strip")
    }

    private func selectedDayLabel(_ app: XCUIApplication) -> String? {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.stripDay.' AND selected == true"))
            .allElementsBoundByIndex.first?.label
    }

    // MARK: - Alerts: an answered request leaves its card

    func testAnAnsweredRequestLeavesItsCardWhileItAnimates() {
        walkRequest(extra: ["-uiAnimate"])
    }

    func testAnAnsweredRequestLeavesItsCardWithReduceMotion() {
        walkRequest(extra: ["-uiReduceMotion"])
    }

    private func walkRequest(extra: [String]) {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"] + extra
        )
        app.openAlertsTab()
        XCTAssertTrue(app.element("alerts.request.req-ana").waitToExist(timeout: 15), "the inbox did not sync")
        app.scrollToAndTap(prefix: "alerts.request.req-ana.action")
        XCTAssertTrue(app.element("bookingRequest.client").waitToExist(timeout: 8))
        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(app.element("bookingRequest.outcome").waitToExist(timeout: 10), "no outcome")
        // The brief seal never takes the touch: the way back is tappable at once.
        app.goBack()
        XCTAssertTrue(app.element("alerts.screen").waitToExist(timeout: 8))
        XCTAssertTrue(
            app.waitUntilGone(app.element("alerts.request.req-ana"), timeout: 10),
            "the answered request is still listed"
        )
        XCTAssertTrue(app.element("alerts.reschedule.rr-camila").exists, "the other request left too")
    }

    // MARK: - Follow-up queue: a row set aside leaves the list

    func testARowSetAsideLeavesTheQueueWhileItAnimates() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiAnimate"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        XCTAssertTrue(app.element("home.next").waitToExist(timeout: 10), "the next visit is not on Home")
        app.scrollToAndTap(prefix: "home.reachOut.open")
        XCTAssertTrue(app.element("followUps.screen").waitToExist(timeout: 8), "the queue did not open")
        app.tapButton("followUps.filter.birthdays")
        let reasons = app.elements(prefix: "followUps.reason.birthday:")
        XCTAssertTrue(reasons.firstMatch.waitToExist(timeout: 8), "no birthday in the queue")
        let before = reasons.count

        let menu = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'followUps.menu.birthday:'"))
        XCTAssertTrue(menu.firstMatch.waitToExist(timeout: 5), "no menu on the birthday row")
        menu.firstMatch.tap()
        app.buttons["Dismiss"].tap()
        XCTAssertTrue(waitUntil { reasons.count < before }, "the dismissed row is still in the queue")
    }

    // MARK: - Treatment flow: the seal, the flash and the next tap

    func testTheTreatmentFlowSavesAndTakesAPhotoWhileItAnimates() {
        walkTreatmentFlow(extra: ["-uiAnimate"])
    }

    func testTheTreatmentFlowSavesAndTakesAPhotoWithReduceMotion() {
        walkTreatmentFlow(extra: ["-uiReduceMotion"])
    }

    private func walkTreatmentFlow(extra: [String]) {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
        ] + extra)
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))

        // A photo first: the capture flashes, the review opens, saving returns to the form with its tile.
        app.tapButton("treatmentFlow.photos.takeButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.captureButton"].waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.camera.captureButton")
        XCTAssertTrue(app.buttons["treatmentFlow.camera.saveButton"].waitToExist(timeout: 10), "no review")
        app.tapButton("treatmentFlow.camera.saveButton")
        XCTAssertTrue(app.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20))

        // Finalized: the seal plays and the buttons below are tappable at once.
        app.typeNotes("Calm skin, no reaction.")
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.saved.doneButton")
        XCTAssertTrue(app.element("treatmentFlow.debug.closed").waitToExist(timeout: 10))
    }

    // MARK: - Helpers

    private func waitUntil(timeout: TimeInterval = 8, _ condition: @escaping () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
