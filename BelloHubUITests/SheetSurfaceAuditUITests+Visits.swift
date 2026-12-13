//
//  SheetSurfaceAuditUITests+Visits.swift
//  BelloHubUITests
//

import XCTest

/// The presentations `SheetSurfaceAuditUITests` opens, one entry each, with the path an existing UI test takes to it.
/// What a UI test cannot open (system share sheets, the document scanner, the Safari page, the restore-key sheet) is
/// held to the same rule by `scripts/check-ui-patterns.sh` (rule 9: every presentation through `belloSheet` /
/// `belloFullScreenCover`).
extension SheetSurfaceAuditUITests {
    static let ana = "C0FFEE00-0000-4000-8000-00000000A001"

    static let sheets: [SheetSurfaceVisit] =
        importSheets + homeSheets + moreSheets + recordSheets + agendaSheets + otherSheets

    static let importSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(name: "import-sources", kind: .sheet, ready: "importClients.sources.intro") { app in
            app.openSettingsRow("more.importRow")
        },
        SheetSurfaceVisit(
            name: "import-mapping", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiSpreadsheet", "clients"],
            ready: "importClients.mapping.file"
        ) { app in
            app.openSettingsRow("more.importRow")
            app.tapButton("importClients.source.spreadsheet")
        },
        SheetSurfaceVisit(
            name: "import-choose", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiSpreadsheet", "clients"],
            ready: "importClients.choose.title"
        ) { app in
            app.openSettingsRow("more.importRow")
            app.tapButton("importClients.source.spreadsheet")
            app.tapButton("importClients.mapping.continueButton")
        },
        SheetSurfaceVisit(
            name: "import-result", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiSpreadsheet", "clients"],
            ready: "importClients.result.title"
        ) { app in
            app.openSettingsRow("more.importRow")
            app.tapButton("importClients.source.spreadsheet")
            app.tapButton("importClients.mapping.continueButton")
            app.tapButton("importClients.importButton")
        },
        // The owner's case: a result with nothing to list under the title (no skipped rows, nothing waiting).
        SheetSurfaceVisit(
            name: "import-result-short", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiContacts", "four"],
            ready: "importClients.result.title"
        ) { app in
            app.openSettingsRow("more.importRow")
            app.tapButton("importClients.source.contacts")
            app.tapButton("importClients.trialMenu")
            app.tapButton("importClients.trial.3")
            app.tapButton("importClients.importButton")
        },
        SheetSurfaceVisit(
            name: "import-paywall", kind: .sheet,
            arguments: ["-uiSeed", "onboarded", "-uiContacts", "four", "-uiRegisteredClients", "8"],
            reachesEdges: true, ready: "plan.headline"
        ) { app in
            app.openSettingsRow("more.importRow")
            app.tapButton("importClients.source.contacts")
            app.tapButton("importClients.importButton")
            app.tapButton("importClients.result.seePlansButton")
        }
    ]

    static let homeSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(name: "new-client", kind: .sheet, ready: "newClient.nameField") { app in
            app.openClientsTab()
            app.tapButton("clients.addButton")
        },
        SheetSurfaceVisit(
            name: "client-picker", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "clientPicker.list"
        ) { app in
            app.tapButton("home.quick.registerVisit")
        },
        SheetSurfaceVisit(
            name: "new-appointment", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            reachesEdges: true, ready: "newAppointment.cancelButton"
        ) { app in
            app.tapButton("home.quick.newAppointment")
        },
        SheetSurfaceVisit(
            name: "quick-access", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "home.quickAccess.services"
        ) { app in
            app.tapButton("home.avatarButton")
        },
        SheetSurfaceVisit(
            name: "plan-paywall", kind: .sheet,
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "8"],
            reachesEdges: true, ready: "plan.status"
        ) { app in
            app.tapButton("home.registrationCard.plansButton")
        },
        SheetSurfaceVisit(
            name: "message-client", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "messageClient.form"
        ) { app in
            app.tapButton("home.today.reminders")
            app.element(withPrefix: "followUps.action.reminder:").tap()
        },
        SheetSurfaceVisit(
            name: "booking-request-paywall", kind: .sheet,
            arguments: [
                "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
            ],
            reachesEdges: true, ready: "plan.headline"
        ) { app in
            app.openAlertsTab()
            app.scrollToAndTap(prefix: "alerts.request.req-lara")
            app.tapButton("bookingRequest.acceptButton")
        },
        SheetSurfaceVisit(
            name: "suggest-time", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"],
            reachesEdges: true, isPartial: true, ready: "bookingRequest.suggest.picker"
        ) { app in
            app.openAlertsTab()
            app.scrollToAndTap(prefix: "alerts.request.req-ana")
            let suggest = app.buttons["bookingRequest.suggestButton"]
            _ = suggest.waitToExist(timeout: 5)
            app.bringIntoView(suggest)
            suggest.tap()
        },
        SheetSurfaceVisit(
            name: "session-expired", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiSessionExpired"],
            isPartial: true, ready: "sessionExpired.title"
        ) { _ in }
    ]

    static let moreSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(name: "service-editor", kind: .sheet, ready: "serviceEditor.nameField") { app in
            app.openSettingsRow("more.servicesRow")
            app.tapButton("services.addButton")
            app.tapButton("services.add.service")
        },
        SheetSurfaceVisit(name: "add-on-editor", kind: .sheet, ready: "addOnEditor.nameField") { app in
            app.openSettingsRow("more.servicesRow")
            app.tapButton("services.addButton")
            app.tapButton("services.add.addOn")
        },
        SheetSurfaceVisit(name: "product-editor", kind: .sheet, ready: "productEditor.nameField") { app in
            // Products live in the products field of What to record (MR-S1, D292).
            app.openSettingsRow("more.recordFieldsRow")
            // Products is a field of the visit, the second of What to record's two moments (D187).
            app.chooseSegment("recordTemplate.tabs", index: 1)
            let field = app.button(prefix: "recordTemplate.field.", containing: "Products")
            _ = app.scrollUntilExists(field)
            field.tap()
            _ = app.scrollUntilExists(app.buttons["fieldEditor.products.addButton"])
            app.tapButton("fieldEditor.products.addButton")
        },
        SheetSurfaceVisit(name: "tag-editor", kind: .sheet, ready: "tagEditor.nameField") { app in
            app.openSettingsRow("more.tagsRow")
            app.tapButton("tags.newButton")
        },
        SheetSurfaceVisit(name: "quick-reply-editor", kind: .sheet, ready: "quickReplyEditor.messageField") { app in
            app.openSettingsRow("more.quickRepliesRow")
            app.element(withPrefix: "quickReplies.row.").tap()
        },
        SheetSurfaceVisit(name: "credential-editor", kind: .sheet, ready: "credentialEditor.titleField") { app in
            // Training is a part of the booking page (MR-BB2).
            app.openSettingsRow("more.bookingPageRow")
            _ = app.scrollUntilExists(app.buttons["bookingSettings.trainingRow"])
            app.tapButton("bookingSettings.trainingRow")
            _ = app.scrollUntilExists(app.buttons["credentials.addButton"])
            app.tapButton("credentials.addButton")
        },
        SheetSurfaceVisit(name: "field-editor", kind: .sheet, ready: "fieldEditor.nameField") { app in
            app.openSettingsRow("more.recordFieldsRow")
            app.tapButton("recordTemplate.addButton")
        },
        // D292: a thing's sheet in What to record (its suggestions inside) replaced Saved answers.
        SheetSurfaceVisit(name: "thing-sheet", kind: .sheet, ready: "fieldEditor.catalogName") { app in
            app.openSettingsRow("more.recordFieldsRow")
            _ = app.scrollUntilExists(app.buttons["recordTemplate.field.allergy"])
            app.tapButton("recordTemplate.field.allergy")
        },
        SheetSurfaceVisit(name: "legal-notice", kind: .sheet, ready: "legalNotice.body") { app in
            app.openSettingsRow("more.privacyRow")
            app.tapButton("privacy.legal.privacy-policy")
        },
        // With no clients the picker's empty state sits on the drifting mist (D166), which reaches every edge.
        SheetSurfaceVisit(
            name: "privacy-client-picker", kind: .sheet, reachesEdges: true, ready: "clientPicker.cancelButton"
        ) { app in
            app.openSettingsRow("more.privacyRow")
            app.tapButton("privacy.perClientRow")
        },
        SheetSurfaceVisit(name: "delete-account", kind: .sheet, ready: "deleteAccount.continueButton") { app in
            app.openSettingsRow("more.profileCard")
            _ = app.scrollUntilExists(app.buttons["account.deleteButton"])
            app.tapButton("account.deleteButton")
        },
        SheetSurfaceVisit(name: "export-all", kind: .sheet, ready: "export.prepareButton") { app in
            app.openSettingsRow("more.profileCard")
            _ = app.scrollUntilExists(app.buttons["account.deleteButton"])
            app.tapButton("account.deleteButton")
            app.tapButton("deleteAccount.exportButton")
        },
        SheetSurfaceVisit(name: "pause-booking", kind: .sheet, ready: "bookingSettings.pauseSheet.dateSwitch") { app in
            app.openSettingsRow("more.bookingPageRow")
            app.flipSwitch(
                "bookingSettings.acceptingSwitch", opens: app.switches["bookingSettings.pauseSheet.dateSwitch"]
            )
        },
        SheetSurfaceVisit(name: "break-editor", kind: .sheet, ready: "availability.breakSheet.nameField") { app in
            app.openSettingsRow("more.availabilityRow")
            _ = app.scrollUntilExists(app.buttons["availability.addBreakButton"])
            app.tapButton("availability.addBreakButton")
        },
        SheetSurfaceVisit(name: "day-off-editor", kind: .sheet, ready: "availability.dayOffSheet.saveButton") { app in
            app.openSettingsRow("more.availabilityRow")
            _ = app.scrollUntilExists(app.buttons["availability.addDayOffButton"])
            app.tapButton("availability.addDayOffButton")
        }
    ]

    static let recordSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(
            name: "patch-test", kind: .sheet, arguments: ["-uiSeed", "clientWithHealth", "-uiRoute", "health"],
            reachesEdges: true, ready: "patch.saveButton"
        ) { app in
            app.addDocument("clientRecord.documents.recordPatchTest")
        },
        SheetSurfaceVisit(
            name: "consent", kind: .sheet, arguments: ["-uiSeed", "clientWithHealth", "-uiRoute", "health"],
            reachesEdges: true, ready: "consent.saveButton"
        ) { app in
            app.addDocument("clientRecord.documents.addConsent")
        },
        SheetSurfaceVisit(
            // On the client's mist (D164) like the paper and patch test sheets: its colors drift to the edges, so on
            // some frames the edge columns read as a strip (dark, overnight 2026-12-06).
            name: "incident", kind: .sheet, arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"],
            reachesEdges: true, ready: "incident.form"
        ) { app in
            openAna(app)
            app.chooseRecordMenuItem("clientRecord.menu.incident", expecting: "incident.form")
        },
        SheetSurfaceVisit(
            name: "export-record", kind: .sheet, arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"],
            ready: "exportRecord.form"
        ) { app in
            openAna(app)
            app.chooseRecordMenuItem("clientRecord.menu.export", expecting: "exportRecord.form")
        },
        SheetSurfaceVisit(
            // On the client's mist (D164), like the incident sheet: its drifting colors reach the edges, and in dark
            // the trailing columns read as a strip (audit 2026-12-06), though the mist is the sheet's own surface.
            name: "form-send", kind: .sheet, arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"],
            reachesEdges: true, ready: "formSend.choose"
        ) { app in
            openAna(app)
            app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        },
        SheetSurfaceVisit(
            name: "record-correction", kind: .sheet,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "lockedVisit"],
            ready: "recordHistory.correction.form"
        ) { app in
            app.tapRow("visitDetail.completeButton", expecting: "recordHistory.correction.form")
        },
        SheetSurfaceVisit(
            name: "client-merge", kind: .sheet, arguments: ["-uiSeed", "onboarded", "-uiHome"],
            ready: "clientMerge.list"
        ) { app in
            app.openClientsTab()
            app.clientRows.firstMatch.tap()
            app.openClientEdit()
            app.swipeUp()
            app.tapButton("clientEdit.mergeRow")
        }
    ]

    static let agendaSheets: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(
            name: "edit-appointment", kind: .sheet, arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"],
            reachesEdges: true, ready: "appointmentEdit.form"
        ) { app in
            app.tapButton("debugAppointments.upcoming")
            app.tapButton("appointment.editButton")
        },
        SheetSurfaceVisit(
            name: "cancel-appointment", kind: .sheet,
            arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"], ready: "cancelAppointment.form"
        ) { app in
            app.tapButton("debugAppointments.upcoming")
            app.scrollToAndTap("appointment.cancelButton")
        },
        SheetSurfaceVisit(
            name: "running-late", kind: .sheet, arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"],
            ready: "runningLate.form"
        ) { app in
            app.tapButton("debugAppointments.upcoming")
            app.tapButton("appointment.runningLateButton")
        },
        SheetSurfaceVisit(
            name: "no-show", kind: .sheet, arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"],
            ready: "noShowMark.form"
        ) { app in
            app.tapButton("debugAppointments.missed")
            app.tapButton("appointment.noShowButton")
        },
        SheetSurfaceVisit(
            name: "block-time", kind: .sheet, arguments: ["-uiSeed", "clients", "-uiCalendar"],
            reachesEdges: true, ready: "blockTime.saveButton"
        ) { app in
            app.openCalendarTab()
            app.chooseMenuItem(
                "calendar.blockTimeButton", englishLabel: "Block time", from: "calendar.moreMenu",
                opens: app.element("blockTime.saveButton")
            )
        },
        SheetSurfaceVisit(
            name: "block-list", kind: .sheet, arguments: ["-uiSeed", "clients", "-uiCalendar"],
            reachesEdges: true, ready: "blockList.empty"
        ) { app in
            app.openCalendarTab()
            app.chooseMenuItem(
                "calendar.blockListButton", englishLabel: "Blocked time", from: "calendar.moreMenu",
                opens: app.element("blockList.empty")
            )
        }
    ]

    static let otherSheets: [SheetSurfaceVisit] = nestedSheets + [
        SheetSurfaceVisit(
            name: "ready-link", kind: .sheet, arguments: [], ready: "onboarding.linkSheet.closeButton"
        ) { app in
            app.createAccount()
            app.completeSetup()
            app.tapButton("onboarding.ready.linkRow")
        }
    ]

    static let covers: [SheetSurfaceVisit] = [
        SheetSurfaceVisit(
            name: "treatment-flow", kind: .cover,
            arguments: [
                "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
            ],
            ready: "treatmentFlow.form"
        ) { _ in },
        SheetSurfaceVisit(
            name: "setup-preview", kind: .cover, reachesEdges: true, ready: "onboarding.about.nameField"
        ) { app in
            app.openSettingsRow("more.profileCard")
            _ = app.scrollUntilExists(app.buttons["account.previewSetupButton"])
            app.tapButton("account.previewSetupButton")
        },
        SheetSurfaceVisit(
            name: "avatar-viewer", kind: .cover, arguments: ["-uiSeed", "onboarded", "-uiAvatarPhoto"],
            reachesEdges: true,
            ready: "avatarPhoto.viewer"
        ) { app in
            app.tab(4).tap()
            app.tapButton("more.profileCard")
            app.tapButton("account.photo")
            app.tapButton("account.photo.view")
        }
    ]
}
