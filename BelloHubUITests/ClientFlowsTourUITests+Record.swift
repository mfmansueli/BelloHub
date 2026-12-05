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
        if tap(app, "clientRecord.unlinked.organize", timeout: 2) {
            shot(app, "organize-photos")
            close(app)
        }
        app.terminate()
    }

    func walkRecordCards() {
        let app = launchProfile()
        app.showRecordSection(2)
        if tap(app, "clientProfile.summary.important", timeout: 3) {
            shot(app, "important-note")
            close(app, ["clientKnowledge.cancelButton"])
        }
        if tap(app, "clientProfile.knowledge.allergies", timeout: 5) {
            shot(app, "knowledge-editor")
            scrollShots(app, "knowledge-editor", pages: 2)
            if tap(app, prefix: "clientKnowledge.addButton.", timeout: 3) { shot(app, "knowledge-add") }
            if tap(app, prefix: "clientKnowledge.pick.", timeout: 3) {
                shot(app, "knowledge-pick")
                close(app)
            }
            close(app, ["clientKnowledge.cancelButton"])
        }
        if tap(app, "clientProfile.habits.toggle", timeout: 3) {
            shot(app, "habits")
            close(app)
        }
        for _ in 0..<6 { app.swipeDown() }
        app.showRecordSection(3)
        if tap(app, "clientRecord.documents.manage", timeout: 3) {
            shot(app, "documents-manage-health")
            app.goBack()
        }
        app.terminate()
    }

    /// A visit with a before and an after photo registered from the record, so its Photos section has content.
    func walkRecordPhotos() {
        // The scripted camera, as in `launchFlow`: a simulator has none, so without it "Take photo" opened the
        // no-camera screen, which stayed over the form and took the tap meant for the notes field.
        let app = launchProfile(extra: ["-uiCamera", "scripted"])
        guard tap(app, "clientRecord.registerButton"), wait(app, "treatmentFlow.form", timeout: 15) else {
            app.terminate()
            return
        }
        // A client with more than one service is asked which one it was before the form's fields show.
        tap(app, "visitForm.service.0", timeout: 3)
        takePhoto(app)
        takePhoto(app)
        app.typeNotes("Pele calma.")
        tap(app, "treatmentFlow.form.saveButton", scroll: false)
        if wait(app, "treatmentFlow.saved", timeout: 15) { tap(app, "treatmentFlow.saved.doneButton", scroll: false) }
        // The record's name is in the tree under the form while it still closes; the section picker takes taps only
        // once the form is gone.
        _ = app.element("treatmentFlow.form").waitToVanish(timeout: 15)
        _ = app.staticTexts["clientProfile.name"].waitToExist(timeout: 10)
        shot(app, "history-with-photos")
        app.showRecordSection(1)
        shot(app, "photos-with-content")
        tap(app, "clientRecord.photos.filters", timeout: 3)
        let before = app.filterChoice("clientRecord.photos.filter.before", at: 1)
        if tapSafely(app, before, "Before") { shot(app, "photos-filter-before") }
        tap(app, "clientRecord.photos.filters", timeout: 2)
        _ = tapSafely(app, app.filterChoice("clientRecord.photos.filter.all", at: 0), "All")
        tap(app, "clientRecord.photos.compare", timeout: 3)
        if tap(app, "photoCompare.chooseOthers", timeout: 5) {
            shot(app, "photos-compare-mode")
            let tiles = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'clientRecord.photos.photo.'"))
            if tiles.count >= 2 {
                _ = tapSafely(app, tiles.element(boundBy: 0), "tile 1")
                shot(app, "photos-compare-one-picked")
                _ = tapSafely(app, tiles.element(boundBy: 1), "tile 2")
                if wait(app, "photoCompare.done") {
                    shot(app, "photos-compare-sheet")
                    app.chooseSegment("photoCompare.mode", index: 1)
                    shot(app, "photos-compare-slider")
                    close(app, ["photoCompare.done"])
                }
            }
        }
        if tap(app, prefix: "clientRecord.photos.photo.", timeout: 3) {
            if wait(app, "photoViewer.pages") { shot(app, "photos-viewer") }
            if tap(app, "photoViewer.visibility", timeout: 2, scroll: false) {
                shot(app, "photos-viewer-visibility")
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
            }
            close(app, ["photoViewer.closeButton"])
        }
        app.terminate()
    }

    func walkRecordMenu() {
        // Each item: its identifier, the shot's name, the button that closes what it opens.
        let items = [
            ["clientRecord.menu.edit", "edit-client", "clientEdit.cancelButton"],
            ["clientRecord.menu.book", "book", "newAppointment.cancelButton"],
            ["clientRecord.menu.newPlan", "new-plan", "sessionPlan.cancelButton"],
            ["clientRecord.menu.sendForm", "send-form", "formSend.closeButton"],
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

    /// Her papers on Documents (D173: the health folder is gone), a health form's answer page and the two sheets.
    func walkHealth() {
        let arguments = ["-uiSeed", "clientWithHealth", "-uiHealthForms", "-uiRoute", "health"]
        let light = launch(arguments, light: true)
        _ = light.element("clientRecord.documents").waitToExist(timeout: 20)
        shot(light, "health-documents", light: true)
        light.terminate()

        let app = launch(arguments)
        guard wait(app, "clientRecord.documents", timeout: 20) else { return }
        shot(app, "health-documents")
        if tap(app, prefix: "clientRecord.documents.form.") {
            if wait(app, "healthAnswer.header", timeout: 10) {
                shot(app, "health-answer")
                scrollShots(app, "health-answer", pages: 1)
            }
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
        if tap(app, "clientRecord.documents.add"), tap(app, "clientRecord.documents.recordPatchTest") {
            shot(app, "patch-test-sheet")
            if tap(app, prefix: "patch.result.", timeout: 2) { shot(app, "patch-test-result") }
            scrollShots(app, "patch-test-sheet", pages: 1)
            close(app, ["patch.cancelButton"])
        }
        if tap(app, "clientRecord.documents.add"), tap(app, "clientRecord.documents.addConsent") {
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
