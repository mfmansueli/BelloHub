//
//  PrototypeShotsUITests+TrackD.swift
//  BelloHubUITests
//

import XCTest

/// The track D gaps closed in W4 finish: the client list under "Recent" and "Everyone" (CV-NA2) and the client row
/// with what is important to know (CV-NA1), for the capture pass against the canvas. Edit appointment with Date and
/// time (CV-NA8) is AD-19 and AD-20 in `testAppointments`.
extension PrototypeShotsUITests {
    func testTrackDGaps() {
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"]) { screen in
            guard screen.waits("calendar.modePicker") else { return }
            screen.tap("calendar.newButton")
            screen.tap("newAppointment.clientRow")
            screen.shot("CV-NA2", "newAppointment.client.list")
            screen.tap("newAppointment.client.0")
            screen.shot("CV-NA1", "newAppointment.clientRow")
        }
        finish("track-d")
    }
}
