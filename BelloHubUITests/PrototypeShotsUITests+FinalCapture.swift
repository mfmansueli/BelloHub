//
//  PrototypeShotsUITests+FinalCapture.swift
//  BelloHubUITests
//

import XCTest

/// The final canvas check (docs/plans/final-capture-defects-2026-12-13.md): only the walks that reach a board of the
/// approved canvases (More, client and visit, devices and keys; services and forms have their own shot classes), in
/// groups of about the same length so two simulators share them. The track walks (`testTrackBBoards`,
/// `testTrackC1Boards`, `testTrackDGaps`, `testW5Closing`, `testDevicesBoards`) run beside these.
extension PrototypeShotsUITests {
    func testCanvasBookingPage() {
        walkBookingPage()
        walkShareLink()
        walkWorkplaceAndPolicies()
        finish("canvas-booking")
    }

    func testCanvasMoreSettings() {
        walkMoreTab()
        walkPrivacy()
        walkLanguage()
        walkAvailability()
        walkMessages()
        walkTagsAndProducts()
        walkCredentials()
        finish("canvas-more")
    }

    func testCanvasEntryAndAccount() {
        walkEntry()
        walkAccount()
        finish("canvas-entry")
    }

    func testCanvasClients() {
        walkClientList()
        walkNewClient()
        walkEditClient()
        walkImport()
        finish("canvas-clients")
    }

    func testCanvasRecord() {
        walkRecord()
        walkRecordPhotos()
        walkRecordMenu()
        walkVisitDetail()
        walkCorrection()
        walkAbout()
        walkRememberedVisits()
        finish("canvas-record")
    }

    func testCanvasAppointments() {
        walkNewAppointment()
        walkBooking()
        walkAppointment()
        walkAppointmentChanges()
        walkBeforeVisit()
        walkBeforeVisitStates()
        finish("canvas-appointments")
    }

    func testCanvasVisit() {
        walkVisitForm()
        walkVisitSaved()
        walkVisitReaction()
        walkVisitNewField()
        walkVisitStates()
        walkRemember()
        finish("canvas-visit")
    }

    func testCanvasHomeAndAlerts() {
        walkHome()
        walkAlertsList()
        finish("canvas-home")
    }

    /// The boards drawn at a large text size (MR-X5, MR-X4 and BB17, MR-C15, CV-SO6, CV-NA10), at AX3.
    func testCanvasLargeText() {
        let large = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]
        walk(Self.more + large) { screen in
            guard screen.tab(4) else { return }
            screen.shot("AX-MR-X5", "more.profileCard")
        }
        walk(Self.more + large) { screen in
            screen.settings("more.bookingPageRow")
            screen.shot("AX-MR-X4", prefix: "bookingSettings.")
        }
        walk(Self.more + ["-uiRecordSetup", "full"] + large) { screen in
            screen.settings("more.recordFieldsRow")
            screen.shot("AX-MR-C15", "recordTemplate.tabs")
        }
        walkDay("line", large) { screen in
            guard openPerson("Marina", screen) else { return }
            showSection(screen, 2)
            screen.shot("AX-CV-SO6", "clientProfile.knowledge.allergies")
        }
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"] + large) { screen in
            guard screen.waits("calendar.modePicker") else { return }
            screen.tap("calendar.newButton")
            screen.shot("AX-CV-NA10", "newAppointment.clientRow")
        }
        finish("canvas-large")
    }
}
