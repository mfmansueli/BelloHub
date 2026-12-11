//
//  ClientFlowsTourUITests+Settings.swift
//  BelloHubUITests
//

import XCTest

/// Area d, continued: a thing's suggestions in What to record (D292, which replaced Personalization), tags (editor
/// and deletion) and contact import.
extension ClientFlowsTourUITests {
    func walkPersonalization() {
        let light = launchMore("more.recordFieldsRow", light: true)
        if tap(light, "recordTemplate.field.allergy") { shot(light, "personalization", light: true) }
        light.terminate()

        let app = launchMore("more.recordFieldsRow")
        guard tap(app, "recordTemplate.field.allergy") else { return }
        guard wait(app, "fieldEditor.preview") else { return }
        shot(app, "personalization")
        scrollShots(app, "personalization", pages: 2)
        if tap(app, "fieldEditor.suggestions.addButton") {
            shot(app, "personalization-add-option")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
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
            softType(app, "tagEditor.nameField", "VIP")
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
