//
//  SheetSurfaceAuditUITests+Nested.swift
//  BelloHubUITests
//

import XCTest

extension SheetSurfaceAuditUITests {
    /// Sheets opened from inside another sheet or a pushed screen.
    static let nestedSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(
            name: "reschedule", kind: .sheet, arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"],
            reachesEdges: true, ready: "appointmentEdit.form"
        ) { app in
            app.tapButton("debugAppointments.upcoming")
            app.tapButton("appointment.runningLateButton")
            app.tapButton("runningLate.delay.30")
            app.element(withPrefix: "runningLate.reschedule.").tap()
        },
        SheetSurfaceVisit(
            name: "new-service-in-appointment", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "serviceEditor.nameField"
        ) { app in
            app.tapButton("home.quick.newAppointment")
            app.tapButton("newAppointment.serviceRow")
            app.tapButton("newAppointment.service.newButton")
        },
        SheetSurfaceVisit(
            name: "new-client-in-appointment", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "newClient.nameField"
        ) { app in
            app.tapButton("home.quick.newAppointment")
            app.tapButton("newAppointment.clientRow")
            app.tapButton("newAppointment.client.newButton")
        },
        SheetSurfaceVisit(
            name: "quick-reply-in-message", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "quickReplyEditor.nameField"
        ) { app in
            app.tapButton("home.today.reminders")
            app.element(withPrefix: "followUps.action.reminder:").tap()
            app.tapButton("messageClient.replyRow")
            app.tapButton("messageClient.reply.newButton")
        },
        SheetSurfaceVisit(name: "import-in-new-client", kind: .sheet, ready: "importClients.sources.intro") { app in
            app.openClientsTab()
            app.tapButton("clients.addButton")
            app.tapButton("newClient.importRow")
        },
        SheetSurfaceVisit(name: "import-in-integrations", kind: .sheet, ready: "importClients.sources.intro") { app in
            app.openSettingsRow("more.integrationsRow")
            app.tapButton("integrations.importButton")
        },
        SheetSurfaceVisit(
            name: "avatar-framing", kind: .cover, arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"],
            reachesEdges: true, ready: "avatarFraming.photo"
        ) { app in
            app.tab(4).tap()
            app.tapButton("more.profileCard.photo")
            app.tapButton("more.profileCard.photo.adjust")
        }
    ]
}
