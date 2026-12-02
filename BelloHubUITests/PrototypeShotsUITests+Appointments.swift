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
            screen.scrolled("AD-28")
            screen.swipeDown()
            screen.tap("newAppointment.clientRow")
            screen.shot("AD-02", "newAppointment.client.newButton")
            screen.tap("newAppointment.client.newButton")
            screen.shot("AD-03", "newClient.nameField")
            screen.scrolled("AD-34")
            screen.tap("newClient.tagsRow")
            screen.shot("AD-35", screen.app.navigationBars.element(boundBy: 0), named: "tags")
        }
        walk(Self.home) { screen in
            screen.tap("home.quick.newAppointment")
            screen.tap("newAppointment.serviceRow")
            screen.shot("AD-04", "newAppointment.service.newButton")
            screen.tap("newAppointment.service.newButton")
            screen.shot("AD-05", "serviceEditor.nameField")
            screen.peek("AD-36", "serviceEditor.durationMenu")
            screen.strayed()
            screen.tap("serviceEditor.timingDisclosure")
            screen.shot("AD-37", bringing: "serviceEditor.timingDisclosure")
            screen.strayed()
            screen.scrolled("AD-38")
            screen.peek("AD-40", "serviceEditor.priceModeMenu")
            screen.peek("AD-41", "serviceEditor.followUpMenu")
        }
    }

    func walkNewAppointmentOptions() {
        walk(Self.home) { screen in
            screen.tap("home.quick.newAppointment")
            screen.tap("newAppointment.serviceRow")
            screen.tap("newAppointment.service.newButton")
            screen.waits("serviceEditor.nameField")
            screen.tap("serviceEditor.categoryRow")
            screen.shot("AD-42", screen.app.navigationBars.element(boundBy: 0), named: "categories")
            screen.tap("serviceEditor.category.newButton")
            screen.shot("AD-56", screen.app.alerts.firstMatch, named: "the new category")
        }
        walk(Self.home) { screen in
            screen.tap("home.quick.newAppointment")
            screen.waits("newAppointment.clientRow")
            screen.peek("AD-29", "newAppointment.visitTypePicker")
            screen.strayed()
            screen.tap("newAppointment.guests.addButton")
            screen.shot("AD-30", bringing: "newAppointment.guests.nameField.0")
            screen.tap("newAppointment.clientRow")
            screen.tap("newAppointment.client.0")
            screen.tap("newAppointment.serviceRow")
            screen.tap("newAppointment.service.0")
            screen.waits("newAppointment.clientRow")
            let nextDay = screen.app.buttons["newAppointment.nextDayButton"]
            if screen.app.scrollUntilExists(nextDay, limit: 4) { screen.tap(nextDay, named: "next day") }
            screen.tap("newAppointment.showAllTimesButton")
            screen.shot("AD-32", screen.app.chips(prefix: "newAppointment.slot.").first ?? screen.app, named: "times")
            screen.tap("newAppointment.anotherTimeButton")
            screen.shot("AD-33", bringing: "newAppointment.anotherTimeButton")
        }
    }

    func walkBooking() {
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiInbox", "fixtures"]) { screen in
            screen.tab(2)
            screen.waits("calendar.modePicker")
            // Today's free hours may be behind us: a working day to come.
            for _ in 0..<SeedWorkingDays.next(working: true).offset { screen.app.swipeCalendar(forward: true) }
            guard let slot = screen.app.firstTappableSlot() else { return screen.miss("AD-06: no free hour") }
            screen.strayed()
            slot.tap()
            screen.tap("newAppointment.clientRow")
            screen.tap("newAppointment.client.0")
            screen.tap("newAppointment.serviceRow")
            screen.tap("newAppointment.service.0")
            screen.shot("AD-06", "newAppointment.confirmButton")
            screen.peek("AD-31", "newAppointment.planPicker")
            screen.strayed()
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
            screen.tap("appointment.sheConfirmedButton")
            screen.shot("AD-43", screen.app.navigationBars.firstMatch, named: "confirmed")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.waits("appointment.clientRecordLink", timeout: 20)
            screen.tap("appointment.reminderSentButton")
            screen.shot("AD-44", screen.app.navigationBars.firstMatch, named: "reminder sent")
        }
        walk(Self.home) { screen in
            screen.tap("home.next.open")
            screen.shot("AD-13", bringing: "appointment.beforeYouStart")
        }
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.editButton")
            screen.shot("AD-14", "appointmentEdit.form")
            screen.peek("AD-46", "appointmentEdit.planPicker")
            screen.strayed()
            screen.scrolled("AD-47")
            screen.swipeDown()
            screen.tap("appointmentEdit.addGuestButton")
            screen.shot("AD-48", "appointmentEdit.form")
            screen.tap("appointmentEdit.servicePicker")
            screen.shot("AD-45", screen.app.navigationBars.firstMatch, named: "services")
        }
    }

    func walkAppointmentChanges() {
        walk(Self.appointments) { screen in
            screen.tap("debugAppointments.upcoming")
            screen.tap("appointment.cancelButton")
            screen.shot("AD-15", "cancelAppointment.form")
            screen.tap("cancelAppointment.who.client")
            screen.shot("AD-49", "cancelAppointment.form")
            screen.tap("cancelAppointment.who.professional")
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
            screen.tap("reschedule.showAllTimesButton")
            screen.shot("AD-51", "reschedule.visit")
            screen.tap("reschedule.anotherTimeButton")
            screen.shot("AD-52", "reschedule.anotherTimeButton")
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
            screen.scrolled("AD-53")
            screen.tap("appointment.noShowButton")
            screen.shot("AD-22", "noShowMark.form")
            screen.tap("noShowMark.kind.excused")
            screen.shot("AD-54", "noShowMark.form")
            screen.tap("noShowMark.kind.counts")
            screen.tap("noShowMark.confirmButton")
            screen.shot("AD-23", "noShowMark.done")
            screen.tap("noShowMark.done.historyButton")
            screen.shot("AD-24", "noShowHistory.overview")
            screen.tap(prefix: "noShowHistory.forgive.")
            screen.shot("AD-55", "noShowHistory.overview")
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
