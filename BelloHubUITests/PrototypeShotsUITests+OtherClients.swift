//
//  PrototypeShotsUITests+OtherClients.swift
//  BelloHubUITests
//

import XCTest

/// The pages of the clients besides Ana, so a tap on a name opens that person.
extension PrototypeShotsUITests {
    func walkOtherClients() {
        walkProfile { screen in
            screen.tap(Self.messageButton(screen.app), named: "Message")
            screen.shot("FC-67", "clientMessage.form")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.messageButton")
            screen.shot("AD-59", "messageClient.form")
        }
        openClient(4, page: "CL-32", message: "CL-35")
        openClient(2, page: "CL-33", message: "CL-37")
        openClient(1, page: "CL-34", message: "CL-36")
    }

    /// A visit of the agenda that has passed, Camila's, and moving it to another day.
    func walkCalendarVisit() {
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"]) { screen in
            guard screen.waits("calendar.modePicker"), screen.app.calendarVisits.firstMatch.waitToExist(timeout: 10)
            else { return }
            screen.tap(screen.app.firstCalendarVisitOnScreen, named: "calendar visit")
            screen.shot("AD-57", "appointment.clientRecordLink")
            screen.tap("appointment.rescheduleButton")
            screen.shot("AD-58", "appointmentEdit.form")
        }
    }

    /// The record's Message: its own button, or the one beside her next visit when she has one.
    private static func messageButton(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(
            format: "identifier IN %@", ["clientProfile.messageButton", "clientRecord.next.messageButton"]
        )).firstMatch
    }

    private func openClient(_ number: Int, page: String, message: String) {
        walk(Self.home) { screen in
            screen.tab(1)
            screen.tap("clients.row.A9902200-0000-4000-8000-00000000000\(number)")
            screen.shot(page, "clientProfile.name")
            screen.tap(Self.messageButton(screen.app), named: "Message")
            screen.shot(message, "clientMessage.form")
        }
    }
}
