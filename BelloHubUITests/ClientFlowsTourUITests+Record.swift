//
//  ClientFlowsTourUITests+Record.swift
//  BelloHubUITests
//

import XCTest

/// Area c: the client record (Screens/Clients/Profile, Clients/Knowledge, Health): its four sections, its cards, the ⋯
/// menu and everything it opens, and Health and consents.
extension ClientFlowsTourUITests {
    func walkRecordSections() {
        let light = launchProfile(light: true)
        shot(light, "hero", light: true)
        light.terminate()

        let app = launchProfile()
        shot(app, "hero")
        scrollShots(app, "history", pages: 3)
        let names = ["history", "photos", "information", "documents"]
        for (index, name) in names.enumerated() {
            for _ in 0..<6 { app.swipeDown() }
            app.showRecordSection(index)
            shot(app, "section-\(name)")
            scrollShots(app, "section-\(name)", pages: 2)
        }
        for _ in 0..<6 { app.swipeDown() }
        app.showRecordSection(1)
        if tap(app, "clientRecord.photos.compare", timeout: 3) {
            shot(app, "photos-compare-mode")
            tap(app, "clientRecord.photos.compareCancel", timeout: 2)
        }
        if tap(app, prefix: "clientRecord.photos.filter.", timeout: 3) { shot(app, "photos-filter") }
        if tap(app, prefix: "clientRecord.photos.photo.", timeout: 3) {
            shot(app, "photos-viewer")
            close(app, ["photoViewer.closeButton"])
        }
        if tap(app, "clientRecord.unlinked.organize", timeout: 2) {
            shot(app, "organize-photos")
            close(app)
        }
        app.terminate()
    }

    func walkRecordCards() {
        let app = launchProfile()
        if tap(app, "clientProfile.important", timeout: 5) {
            shot(app, "important-note")
            close(app, ["clientKnowledge.cancelButton"])
        }
        if tap(app, "clientProfile.knowledge", timeout: 5) {
            shot(app, "knowledge-editor")
            scrollShots(app, "knowledge-editor", pages: 2)
            if tap(app, prefix: "clientKnowledge.addButton.", timeout: 3) { shot(app, "knowledge-add") }
            if tap(app, prefix: "clientKnowledge.pick.", timeout: 3) {
                shot(app, "knowledge-pick")
                close(app)
            }
            close(app, ["clientKnowledge.cancelButton"])
        }
        if tap(app, "clientProfile.habits", timeout: 3) {
            shot(app, "habits")
            close(app)
        }
        if tap(app, prefix: "clientProfile.plan.", timeout: 3) {
            shot(app, "session-plan")
            app.goBack()
        }
        app.showRecordSection(2)
        if tap(app, "clientProfile.knowledgeEditButton", timeout: 3) {
            shot(app, "knowledge-editor-from-info")
            close(app, ["clientKnowledge.cancelButton"])
        }
        app.showRecordSection(3)
        if tap(app, "clientRecord.documents.manage", timeout: 3) {
            shot(app, "documents-manage-health")
            app.goBack()
        }
        app.terminate()
    }

    func walkRecordMenu() {
        // Each item: its identifier, the shot's name, the button that closes what it opens.
        let items = [
            ["clientRecord.menu.edit", "edit-client", "clientEdit.cancelButton"],
            ["clientRecord.menu.book", "book", "newAppointment.cancelButton"],
            ["clientRecord.menu.newPlan", "new-plan", "sessionPlan.cancelButton"],
            ["clientRecord.menu.sendHealthForm", "send-health-form", "clientMessage.closeButton"],
            ["clientRecord.menu.incident", "incident", "incident.cancelButton"],
            ["clientRecord.menu.export", "export-record", "exportRecord.cancelButton"]
        ]
        let menu = launchProfile()
        if tap(menu, "clientRecord.menu", scroll: false) { shot(menu, "menu") }
        menu.terminate()
        for entry in items {
            let (item, name, cancel) = (entry[0], entry[1], [entry[2]])
            let app = launchProfile()
            if recordMenu(app, item) {
                shot(app, name)
                scrollShots(app, name, pages: 1)
                if item == "clientRecord.menu.export" { walkExport(app) }
                close(app, cancel)
            }
            app.terminate()
        }
    }

    func walkExport(_ app: XCUIApplication) {
        app.chooseSegment("exportRecord.audience", index: 1)
        shot(app, "export-record-professional")
        app.chooseSegment("exportRecord.audience", index: 0)
        tap(app, "exportRecord.exportButton", scroll: false)
        if app.element("exportRecord.ready").waitToExist(timeout: 20) { shot(app, "export-record-ready") }
    }

    func walkHealth() {
        let light = launch(["-uiSeed", "clientWithHealth", "-uiRoute", "health"], light: true)
        _ = light.buttons["health.recordPatchTestButton"].waitToExist(timeout: 20)
        shot(light, "health", light: true)
        light.terminate()

        let app = launch(["-uiSeed", "clientWithHealth", "-uiRoute", "health"])
        guard wait(app, "health.recordPatchTestButton", timeout: 20) else { return }
        shot(app, "health")
        scrollShots(app, "health", pages: 2)
        if tap(app, "health.answers.picker", timeout: 2) {
            shot(app, "health-answers-picker")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        if tap(app, "health.recordPatchTestButton") {
            shot(app, "patch-test-sheet")
            if tap(app, prefix: "patch.result.", timeout: 2) { shot(app, "patch-test-result") }
            scrollShots(app, "patch-test-sheet", pages: 1)
            close(app, ["patch.cancelButton"])
        }
        if tap(app, "health.addConsentButton") {
            shot(app, "consent-sheet")
            if tap(app, "consent.kindPicker", timeout: 2) {
                shot(app, "consent-kind")
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
            }
            scrollShots(app, "consent-sheet", pages: 1)
            close(app, ["consent.cancelButton"])
        }
        app.terminate()
    }
}
