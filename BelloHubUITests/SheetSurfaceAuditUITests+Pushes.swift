//
//  SheetSurfaceAuditUITests+Pushes.swift
//  BelloHubUITests
//

import XCTest

extension SheetSurfaceAuditUITests {
    /// Rows whose screen is on the mist: Plan, the forms, and the lists with nothing in them yet (D166).
    private static let onMist: Set<String> = [
        "more.planRow", "more.formsRow", "more.tagsRow", "more.quickRepliesRow", "more.notificationsRow",
        "more.privacyRow", "more.languageRegionRow", "more.iPhoneCalendarRow", "more.sendQueueRow", "more.profileCard"
    ]

    /// Pushed screens that paint their own background under a scroll view or a bottom bar: the same strips would show
    /// there against the navigation container.
    static let pushes: [SheetSurfaceVisit] = [
        "more.profileCard", "more.availabilityRow", "more.bookingPageRow", "more.formsRow", "more.helpRow",
        "more.iPhoneCalendarRow", "more.languageRegionRow", "more.notificationsRow", "more.planRow", "more.privacyRow",
        "more.quickRepliesRow", "more.recordFieldsRow", "more.sendQueueRow", "more.servicesRow", "more.tagsRow"
    ].map { row in
        SheetSurfaceVisit(
            name: "push-" + row.replacingOccurrences(of: "more.", with: ""), kind: .push,
            reachesEdges: onMist.contains(row), ready: "BackButton"
        ) { app in
            app.openSettingsRow(row)
        }
    } + [
        SheetSurfaceVisit(
            name: "push-client-profile", kind: .push, arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"],
            reachesEdges: true, ready: "clientProfile.name"
        ) { app in
            openAna(app)
        },
        SheetSurfaceVisit(
            name: "push-health-answer", kind: .push,
            arguments: ["-uiSeed", "clientWithHealth", "-uiHealthForms", "-uiRoute", "healthAnswer"],
            reachesEdges: true, ready: "healthAnswer.header"
        ) { _ in },
        SheetSurfaceVisit(
            name: "push-record-history", kind: .push,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "recordHistory"],
            ready: "recordHistory.change.\(ana)"
        ) { _ in },
        SheetSurfaceVisit(
            name: "push-appointment", kind: .push, arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"],
            reachesEdges: true, ready: "appointment.editButton"
        ) { app in
            app.tapButton("debugAppointments.upcoming")
        },
        SheetSurfaceVisit(
            name: "push-booking-request", kind: .push, arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"],
            ready: "bookingRequest.suggestButton"
        ) { app in
            app.openAlertsTab()
            app.scrollToAndTap(prefix: "alerts.request.req-ana")
        },
        SheetSurfaceVisit(
            name: "push-follow-ups", kind: .push, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            reachesEdges: true, ready: "followUps.screen"
        ) { app in
            app.tapButton("home.today.reminders")
        }
    ]

    /// Ana Costa's record, from the Clients tab.
    static func openAna(_ app: XCUIApplication) {
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        _ = row.waitToExist(timeout: 8)
        row.tap()
        _ = app.staticTexts["clientProfile.name"].waitToExist(timeout: 5)
    }
}
