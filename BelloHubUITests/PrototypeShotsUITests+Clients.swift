//
//  PrototypeShotsUITests+Clients.swift
//  BelloHubUITests
//

import XCTest

/// CL: the client list, a new client, her details and importing clients.
extension PrototypeShotsUITests {
    func walkClientList() {
        walk(Self.home) { screen in
            screen.tab(1)
            screen.shot("CL-01", prefix: "clients.row.")
            screen.peek("CL-40", "clients.filters")
            screen.filter("clients.filter.dueToReturn", at: 2, in: "clients.filters")
            screen.shot("CL-25", "clients.filters")
            screen.filter("clients.filter.cancelsOften", at: 3, in: "clients.filters")
            screen.shot("CL-26", "clients.filters")
            screen.filter("clients.filter.all", at: 0, in: "clients.filters")
            screen.waits("clients.list")
            screen.strayed()
            let row = screen.app.clientRows.firstMatch
            if row.isHittable { row.swipeLeft() }
            screen.strayed()
            screen.shot("CL-06", prefix: "clients.row.book.")
        }
        walk(Self.home) { screen in
            screen.tab(1)
            screen.waits("clients.list")
            guard let search = screen.app.openSearch() else { return screen.miss("CL-03: no search") }
            search.typeText("Ana")
            screen.strayed()
            screen.shot("CL-03", prefix: "clients.row.")
            search.typeText(" xyz")
            screen.shot("CL-04", "clients.noMatches")
        }
        walk(Self.more) { screen in
            screen.tab(1)
            screen.shot("CL-02", "clients.empty")
        }
        walk(Self.home + ["-uiPlan", "none", "-uiRegisteredClients", "3"]) { screen in
            screen.tab(1)
            screen.shot("CL-05", "clients.registrationLine")
        }
    }

    func walkNewClient() {
        walk(Self.more) { screen in
            screen.tab(1)
            screen.tap("clients.addButton")
            screen.shot("CL-07", "newClient.nameField")
            fillClient(screen)
            screen.shot("CL-08", bringing: "newClient.saveAndBookButton")
            screen.tap("newClient.saveButton")
            screen.shot("CL-09", "clientProfile.name")
        }
        walk(Self.more + ["-uiRegisteredClients", "10", "-uiPlan", "none"]) { screen in
            screen.tab(1)
            screen.tap("clients.addButton")
            fillClient(screen)
            screen.tap("newClient.saveButton")
            screen.shot("CL-10", "plan.headline")
        }
    }

    func walkEditClient() {
        walk(Self.home) { screen in
            openEdit(screen)
            screen.shot("CL-11", "clientEdit.nameField")
            screen.shot("CL-11b", bringing: "clientEdit.exportDataRow")
            screen.tap("clientEdit.birthdayRow")
            screen.peek("CL-27", "clientEdit.birthdayDay")
            screen.peek("CL-28", "clientEdit.birthdayYear")
            screen.peek("CL-29", "clientEdit.birthdayMonth")
            screen.strayed()
            // A tap on the row's words does not flip a switch; the helper taps the switch itself.
            let reason = screen.app.element("clientEdit.stopReasonField")
            screen.app.flipSwitch("clientEdit.stopBookingToggle", opens: reason)
            screen.shot("CL-12", bringing: "clientEdit.stopReasonField")
        }
        walk(Self.home) { screen in
            openEdit(screen)
            screen.shot("CL-13", bringing: "clientEdit.deleteDataRow")
            screen.tap("clientEdit.deleteDataRow")
            screen.shot("CL-14", "clientEdit.deleteDataConfirmButton")
        }
        walk(Self.home) { screen in
            openEdit(screen)
            screen.tap("clientEdit.archiveRow")
            screen.shot("CL-15", "clientEdit.archiveConfirmButton")
        }
        walk(Self.home) { screen in
            screen.tab(1)
            let ana = screen.app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa")).firstMatch
            screen.tap(ana, named: "Ana Costa")
            screen.tap("clientRecord.menu")
            screen.tap("clientRecord.menu.edit")
            screen.tap("clientEdit.mergeRow")
            screen.shot("CL-16", "clientMerge.list")
            let beatriz = screen.app.buttons.matching(NSPredicate(
                format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "clientMerge.row.", "Beatriz"
            )).firstMatch
            screen.tap(beatriz, named: "Beatriz")
            screen.shot("CL-17", "clientMerge.conflicts")
            screen.tap("clientMerge.conflicts.mergeButton")
            screen.shot("CL-30", screen.app.navigationBars.firstMatch, named: "after the merge")
        }
    }

    func walkImport() {
        walk(Self.more + ["-uiSpreadsheet", "clients"]) { screen in
            screen.settings("more.importRow")
            screen.shot("CL-18", "importClients.sources.intro")
            screen.tap("importClients.source.spreadsheet")
            screen.shot("CL-19", "importClients.mapping.file")
            screen.peek("CL-31", "importClients.mapping.phonePicker")
            screen.strayed()
            screen.tap("importClients.mapping.continueButton")
            screen.shot("CL-20", "importClients.choose.title")
            screen.tap("importClients.importButton")
            screen.shot("CL-21", "importClients.result.title", timeout: 15)
        }
        walk(Self.more + ["-uiContacts", "four", "-uiRegisteredClients", "8"]) { screen in
            screen.settings("more.importRow")
            screen.tap("importClients.source.contacts")
            screen.shot("CL-22", "importClients.choose.title")
            screen.tap("importClients.trialMenu")
            screen.shot("CL-23", "importClients.trial.3")
            screen.closeMenu()
            screen.tap("importClients.importButton")
            screen.shot("CL-24", "importClients.result.seePlansButton", timeout: 15)
        }
    }

    // MARK: - Steps

    /// Made-up details: the phone and the e-mail are asked twice.
    private func fillClient(_ screen: PrototypeWalk) {
        screen.type("Carla Dias", "newClient.nameField")
        screen.type("11981230011", "newClient.phoneField")
        screen.type("11981230011", "newClient.confirmPhoneField")
    }

    private func openEdit(_ screen: PrototypeWalk) {
        screen.tab(1)
        screen.tap(screen.app.clientRows.firstMatch, named: "client row")
        screen.tap("clientRecord.menu")
        screen.tap("clientRecord.menu.edit")
        screen.waits("clientEdit.nameField")
    }
}
