//
//  ClientFlowsTourUITests+Settings.swift
//  BelloHubUITests
//

import XCTest

/// Area d, continued: personalization (with its saved-option editing), tags (editor and deletion) and contact import.
extension ClientFlowsTourUITests {
    func walkPersonalization() {
        let light = launchMore("more.personalizationRow", light: true)
        _ = light.buttons["personalization.addButton"].waitToExist(timeout: 10)
        shot(light, "personalization", light: true)
        light.terminate()

        let app = launchMore("more.personalizationRow")
        guard wait(app, "personalization.addButton") else { return }
        shot(app, "personalization")
        scrollShots(app, "personalization", pages: 2)
        for _ in 0..<4 { app.swipeDown() }
        if tap(app, "personalization.context", timeout: 3) {
            shot(app, "personalization-context")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        if tap(app, "personalization.addButton") {
            shot(app, "personalization-add-option")
            close(app)
        }
        if tap(app, prefix: "personalization.option.", timeout: 3) {
            shot(app, "saved-option-editing")
            if app.element("personalization.renameField").waitToExist(timeout: 2) { shot(app, "saved-option-rename") }
            close(app)
        }
        let option = app.element(withPrefix: "personalization.option.")
        if option.waitToExist(timeout: 2) {
            swipeRow(option)
            shot(app, "personalization-option-swipe")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        if tap(app, "personalization.edit", timeout: 3, scroll: false) {
            shot(app, "personalization-edit-mode")
            tap(app, "personalization.edit", timeout: 2, scroll: false)
        }
        if tap(app, prefix: "personalization.restore.", timeout: 2) { shot(app, "personalization-restore") }
        app.terminate()
    }

    func walkTags() {
        let light = launchMore("more.tagsRow", light: true)
        _ = light.buttons["tags.newButton"].waitToExist(timeout: 10)
        shot(light, "tags", light: true)
        light.terminate()

        let app = launchMore("more.tagsRow")
        guard wait(app, "tags.newButton") else { return }
        shot(app, "tags")
        if tap(app, "tags.newButton", scroll: false) {
            shot(app, "tag-editor-new")
            app.typeIntoField("VIP", identifier: "tagEditor.nameField")
            app.dismissKeyboard()
            tap(app, prefix: "tagEditor.color.", timeout: 2)
            shot(app, "tag-editor-filled")
            tap(app, "tagEditor.saveButton", scroll: false)
            shot(app, "tags-after-add")
        }
        if tap(app, prefix: "tags.row.", timeout: 3) {
            shot(app, "tag-editor-existing")
            if tap(app, "tagEditor.deleteButton") {
                shot(app, "tag-delete-dialog")
                tap(app, "deletionDialog.cancelButton", timeout: 3, scroll: false)
            }
            close(app, ["tagEditor.cancelButton"])
        }
        let row = app.element(withPrefix: "tags.row.")
        if row.waitToExist(timeout: 2) {
            swipeRow(row)
            shot(app, "tag-row-swipe")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        if tap(app, "tags.editButton", timeout: 3, scroll: false) {
            shot(app, "tags-edit-mode")
            tap(app, "tags.editButton", timeout: 2, scroll: false)
        }
        app.terminate()
    }

    func walkImport() {
        let light = launchMore("more.importRow", light: true)
        _ = light.element("importClients.sources.title").waitToExist(timeout: 10)
        shot(light, "import-sources", light: true)
        light.terminate()

        let contacts = launchMore("more.importRow", extra: ["-uiContacts", "four"])
        if wait(contacts, "importClients.sources.title") {
            shot(contacts, "import-sources")
            if tap(contacts, "importClients.source.contacts"), wait(contacts, "importClients.choose.title") {
                shot(contacts, "import-contacts-choose")
                if tap(contacts, "importClients.trialMenu", timeout: 3, scroll: false) {
                    shot(contacts, "import-trial-menu")
                    contacts.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
                }
                tap(contacts, "importClients.importButton", scroll: false)
                if wait(contacts, "importClients.result.title", timeout: 15) { shot(contacts, "import-result") }
            }
        }
        contacts.terminate()

        let sheet = launchMore("more.importRow", extra: ["-uiSpreadsheet", "clients"])
        if tap(sheet, "importClients.source.spreadsheet"), wait(sheet, "importClients.mapping.title") {
            shot(sheet, "import-spreadsheet-mapping")
            scrollShots(sheet, "import-spreadsheet-mapping", pages: 1)
            tap(sheet, "importClients.mapping.continueButton", scroll: false)
            if wait(sheet, "importClients.choose.title") { shot(sheet, "import-spreadsheet-choose") }
            tap(sheet, "importClients.importButton", scroll: false)
            if wait(sheet, "importClients.result.title", timeout: 15) { shot(sheet, "import-spreadsheet-result") }
        }
        sheet.terminate()
    }
}
