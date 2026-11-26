//
//  CommonTasksAccessibilityUITests.swift
//  BelloHubUITests
//

import XCTest

/// The common tasks of accessibility-excellence.md section 2.0 (T3 today and a visit, T4 a new appointment, T5
/// reschedule, cancel and no-show, T7 a client, T9 a booking request and a waitlist offer) under each display setting
/// the app reads through a launch hook: Bold Text, Button Shapes, Prefer Cross-Fade, Dim Flashing Lights,
/// Differentiate Without Color, Increase Contrast, Reduce Motion and Dark Mode (`SupportFiles/LaunchOptions.swift`;
/// what each hook changes belongs to the DesignSystem slice, AX-D). Each task uses only what Voice Control, Switch
/// Control and AssistiveTouch with Dwell can do: taps, typing, menus and scrolling, never a swipe action, a drag or a
/// long press. Slow, so it runs in the Full plan (in `en`; `ar` weekly with `TEST_RUNNER_AUDIT_LOCALES=ar`) and is
/// skipped by UISmoke. `TEST_RUNNER_AUDIT_HOOKS=-uiBoldText,-uiDark` narrows the settings while iterating.
@MainActor
final class CommonTasksAccessibilityUITests: XCTestCase {
    /// No setting first (the baseline), then one setting at a time.
    private static let hooks: [String] = {
        if let chosen = ProcessInfo.processInfo.environment["AUDIT_HOOKS"] {
            return chosen.split(separator: ",").map(String.init)
        }
        return [
            "", "-uiBoldText", "-uiButtonShapes", "-uiCrossFade", "-uiDimFlashing", "-uiDifferentiateWithoutColor",
            "-uiIncreaseContrast", "-uiReduceMotion", "-uiDark"
        ]
    }()

    private static let locale = ProcessInfo.processInfo.environment["AUDIT_LOCALES"]?
        .split(separator: ",").first.map(String.init) ?? "en"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// T3: today on Home, a visit opened from it, then the calendar's day and week.
    func testTodayAndAVisit() {
        for hook in Self.hooks {
            let app = launch(["-uiSeed", "onboarded", "-uiHome"], hook: hook)
            XCTAssertTrue(app.element("home.next").waitForExistence(timeout: 15), "\(name(hook)): no next visit")
            app.scrollToAndTap(prefix: "home.visit.")
            XCTAssertTrue(app.element("appointment.detail").waitForExistence(timeout: 8), "\(name(hook)): no visit")
            app.goBack()
            app.openCalendarTab()
            let modes = app.segmentedControls["calendar.modePicker"]
            XCTAssertTrue(modes.waitForExistence(timeout: 5), "\(name(hook)): no day and week")
            modes.buttons.element(boundBy: 1).tap()
            modes.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.calendarSlots.firstMatch.waitForExistence(timeout: 5), "\(name(hook)): no day")
            app.terminate()
        }
    }

    /// T4: a free hour of the calendar, a client, a service, Book, and the visit in the day.
    func testANewAppointment() {
        for hook in Self.hooks {
            let app = launch(["-uiSeed", "clients", "-uiCalendar"], hook: hook)
            XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 15), "\(name(hook)): no Home")
            app.openCalendarTab()
            guard let slot = app.firstTappableSlot() else {
                XCTFail("\(name(hook)): no free hour")
                return
            }
            slot.tap()
            XCTAssertTrue(app.element("newAppointment.confirmButton").waitForExistence(timeout: 5), name(hook))
            app.tapButton("newAppointment.client.0")
            app.tapButton("newAppointment.service.0")
            app.tapButton("newAppointment.confirmButton")
            XCTAssertTrue(app.element("newAppointment.booked.title").waitForExistence(timeout: 8), name(hook))
            app.tapButton("newAppointment.booked.doneButton")
            XCTAssertTrue(app.calendarVisits.firstMatch.waitForExistence(timeout: 8), "\(name(hook)): not booked")
            app.terminate()
        }
    }

    /// T5: a booked visit moved to another time, then cancelled; a missed one marked as a no-show.
    func testRescheduleCancelAndNoShow() {
        for hook in Self.hooks {
            let app = launch(["-uiSeed", "appointments", "-uiRoute", "appointments"], hook: hook)
            app.tapButton("debugAppointments.upcoming")
            XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20), name(hook))
            app.scrollToAndTap("appointment.rescheduleButton")
            XCTAssertTrue(app.element("reschedule.visit").waitForExistence(timeout: 8), "\(name(hook)): no move")
            app.chips(prefix: "reschedule.slot.").last?.tap()
            app.tapButton("reschedule.confirmButton")
            XCTAssertTrue(app.element("reschedule.done").waitForExistence(timeout: 8), "\(name(hook)): not moved")
            app.tapButton("reschedule.done.backButton")

            app.scrollToAndTap("appointment.cancelButton")
            XCTAssertTrue(app.element("cancelAppointment.form").waitForExistence(timeout: 8), name(hook))
            app.tapButton("cancelAppointment.confirmButton")
            XCTAssertTrue(app.element("cancelAppointment.done").waitForExistence(timeout: 10), name(hook))
            app.tapButton("cancelAppointment.doneButton")
            app.goBack()

            app.tapButton("debugAppointments.missed")
            XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20), name(hook))
            app.scrollToAndTap("appointment.noShowButton")
            app.tapButton("noShowMark.confirmButton")
            XCTAssertTrue(app.element("noShowMark.done").waitForExistence(timeout: 10), "\(name(hook)): no-show")
            app.tapButton("noShowMark.doneButton")
            XCTAssertTrue(app.staticTexts["appointment.statusChip"].waitForExistence(timeout: 8), name(hook))
            app.terminate()
        }
    }

    /// T7: a new client, found again in the list, opened and renamed.
    func testAClientAddedFoundAndEdited() {
        for hook in Self.hooks {
            let app = launch(["-uiSeed", "onboarded"], hook: hook)
            XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 15), "\(name(hook)): no Home")
            app.openClientsTab()
            app.tapButton("clients.addButton")
            app.type("Ana Costa", intoField: "newClient.nameField")
            app.type("11981234410", intoField: "newClient.phoneField")
            app.type("11981234410", intoField: "newClient.confirmPhoneField")
            app.tapButton("newClient.saveButton")
            XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 8), name(hook))
            app.goBack()
            let row = app.clientRows.firstMatch
            XCTAssertTrue(row.waitForExistence(timeout: 8), "\(name(hook)): not in the list")
            row.tap()
            app.tapButton("clientProfile.editAction")
            app.replaceText(inField: "clientEdit.nameField", with: "Ana Maria Costa")
            app.tapButton("clientEdit.saveButton")
            XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 8), name(hook))
            XCTAssertEqual(app.staticTexts["clientProfile.name"].label, "Ana Maria Costa", name(hook))
            app.terminate()
        }
    }

    /// T9: a booking request accepted from Alerts, then the open time offered to somebody waiting.
    func testABookingRequestAndAWaitlistOffer() {
        for hook in Self.hooks {
            let app = launch(["-uiSeed", "onboarded", "-uiInbox", "fixtures"], hook: hook)
            app.openAlertsTab()
            XCTAssertTrue(app.element("alerts.request.req-ana").waitForExistence(timeout: 15), name(hook))
            app.scrollToAndTap(prefix: "alerts.request.req-ana.action")
            app.tapButton("bookingRequest.acceptButton")
            XCTAssertTrue(app.element("bookingRequest.outcome").waitForExistence(timeout: 10), "\(name(hook)): answer")
            app.goBack()
            XCTAssertTrue(app.element("alerts.subtitle").waitForExistence(timeout: 5), name(hook))
            app.scrollToAndTap(prefix: "alerts.waitlist.action")
            XCTAssertTrue(app.element("waitlist.openTime").waitForExistence(timeout: 8), "\(name(hook)): no offer")
            app.tapButton("waitlist.offer.wl-paula")
            XCTAssertTrue(app.waitUntilGone(app.buttons["waitlist.offer.wl-paula"], timeout: 8), name(hook))
            app.terminate()
        }
    }

    // MARK: - Helpers

    private func launch(_ arguments: [String], hook: String) -> XCUIApplication {
        XCUIApplication.launchedForUITests(locale: Self.locale, arguments: arguments + (hook.isEmpty ? [] : [hook]))
    }

    private func name(_ hook: String) -> String {
        hook.isEmpty ? "no setting" : hook
    }
}
