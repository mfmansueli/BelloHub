//
//  PrototypeShotsUITests+Appointments.swift
//  BelloHubUITests
//

import XCTest

/// AD: New appointment and the visit that is booked, with what she can do to it.
extension PrototypeShotsUITests {
    func walkNewAppointment() {
        walk(Self.home) { screen in
            screen.tap("home.quick.newAppointment")
            screen.shot("AD-01", "newAppointment.clientRow")
            screen.tap("newAppointment.clientRow")
            screen.shot("AD-02", "newAppointment.client.newButton")
            screen.tap("newAppointment.client.newButton")
            screen.shot("AD-03", "newClient.nameField")
        }
        walk(Self.home) { screen in
            screen.tap("home.quick.newAppointment")
            screen.tap("newAppointment.serviceRow")
            screen.shot("AD-04", "newAppointment.service.newButton")
            screen.tap("newAppointment.service.newButton")
            screen.shot("AD-05", "serviceEditor.nameField")
        }
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiInbox", "fixtures"]) { screen in
            screen.tab(2)
            screen.waits("calendar.modePicker")
            guard let slot = screen.app.firstTappableSlot() else { return screen.miss("AD-06: no free hour") }
            screen.strayed()
            slot.tap()
            screen.tap("newAppointment.clientRow")
            screen.tap("newAppointment.client.0")
            screen.tap("newAppointment.serviceRow")
            screen.tap("newAppointment.service.0")
            screen.shot("AD-06", "newAppointment.confirmButton")
            screen.tap("newAppointment.confirmButton")
            screen.shot("AD-07", "newAppointment.booked.title")
            screen.scrolled("AD-08")
        }
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiNoActiveServices"]) { screen in
            screen.tab(2)
            screen.tap("calendar.newButton")
            screen.shot("AD-09", bringing: "newAppointment.service.none")
        }
    }

    func walkAppointment() {
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.shot("AD-10", "appointment.clientRecordLink", timeout: 20)
            screen.scrolled("AD-11")
            screen.scrolled("AD-12", times: 2)
        }
        walk(Self.home) { screen in
            screen.tap("home.next.open")
            screen.shot("AD-13", bringing: "appointment.beforeYouStart")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.editButton")
            screen.shot("AD-14", "appointmentEdit.form")
        }
    }

    func walkAppointmentChanges() {
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.cancelButton")
            screen.shot("AD-15", "cancelAppointment.form")
            screen.tap("cancelAppointment.confirmButton")
            screen.shot("AD-16", "cancelAppointment.done")
            screen.tap("cancelAppointment.doneButton")
            screen.shot("AD-17", "appointment.undoCancelButton")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.runningLateButton")
            screen.shot("AD-18", "runningLate.form")
            screen.tap("runningLate.delay.30")
            screen.tap(prefix: "runningLate.reschedule.")
            screen.shot("AD-19", "reschedule.visit")
        }
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"]) { screen in
            guard screen.waits("calendar.modePicker"), screen.app.calendarVisits.firstMatch.waitToExist(timeout: 10)
            else { return }
            screen.tap(screen.app.firstCalendarVisitOnScreen, named: "calendar visit")
            screen.tap("appointment.rescheduleButton")
            screen.waits("reschedule.visit")
            guard let time = screen.app.chips(prefix: "reschedule.slot.").last else {
                return screen.miss("AD-20: no free time")
            }
            screen.tap(time, named: "a free time")
            screen.tap("reschedule.confirmButton")
            screen.shot("AD-20", "reschedule.done")
        }
    }

    func walkMissedAppointment() {
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.missed")
            screen.shot("AD-21", "appointment.clientRecordLink", timeout: 20)
            screen.tap("appointment.noShowButton")
            screen.shot("AD-22", "noShowMark.form")
            screen.tap("noShowMark.confirmButton")
            screen.shot("AD-23", "noShowMark.done")
            screen.tap("noShowMark.done.historyButton")
            screen.shot("AD-24", "noShowHistory.overview")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.missed")
            screen.tap("appointment.completeButton")
            screen.shot("AD-25", "appointment.registerNowButton")
        }
    }

    /// Bianca's booking from the link is today's next visit, unless midnight is near (BookingStatusUITests).
    func walkLinkAppointment() {
        walk(Self.more + ["-uiInbox", "homeVisit"]) { screen in
            guard screen.waits("home.next", timeout: 20) else { return }
            screen.tap("home.next.open")
            screen.shot("AD-26", "appointment.homeVisitChip")
        }
        walk(Self.more + ["-uiInbox", "refusesMove"]) { screen in
            guard screen.waits("home.next", timeout: 20) else { return }
            screen.tap("home.next.open")
            screen.tap("appointment.rescheduleButton")
            screen.waits("reschedule.visit")
            guard let time = screen.app.chips(prefix: "reschedule.slot.").last else {
                return screen.miss("AD-27: no free time")
            }
            screen.tap(time, named: "a free time")
            screen.tap("reschedule.confirmButton")
            screen.waits("reschedule.done")
            screen.tap("reschedule.done.backButton")
            screen.shot("AD-27", "appointment.moveRefused", timeout: 20)
        }
    }
}
