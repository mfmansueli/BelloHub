//
//  ClientFlowsTourUITests+More.swift
//  BelloHubUITests
//

import XCTest

/// Area d: More › Clients: record fields (Screens/RecordTemplate), forms (Health/FormTemplates), personalization,
/// tags and contact import.
extension ClientFlowsTourUITests {
    func launchMore(_ row: String, light: Bool = false, extra: [String] = []) -> XCUIApplication {
        let app = launch(["-uiSeed", "onboarded"] + extra, light: light)
        app.openSettingsRow(row)
        return app
    }

    func walkRecordFields() {
        let more = launch(["-uiSeed", "onboarded"], light: true)
        _ = more.staticTexts["home.greeting"].waitToExist(timeout: 15)
        more.tab(4).tap()
        shot(more, "more-list", light: true)
        more.swipeUp()
        shot(more, "more-list-clients", light: true)
        more.terminate()

        let light = launchMore("more.recordFieldsRow", light: true)
        _ = light.buttons["recordTemplate.addFieldButton"].waitToExist(timeout: 10)
        shot(light, "record-fields", light: true)
        light.terminate()

        let app = launchMore("more.recordFieldsRow")
        guard wait(app, "recordTemplate.addFieldButton") else { return }
        shot(app, "record-fields")
        scrollShots(app, "record-fields", pages: 4)
        for _ in 0..<8 { app.swipeDown() }
        if tap(app, "recordTemplate.editButton", scroll: false) {
            shot(app, "record-fields-edit-mode")
            app.swipeUp()
            shot(app, "record-fields-edit-mode-lower")
            tap(app, "recordTemplate.editButton", scroll: false)
        }
        for _ in 0..<8 { app.swipeDown() }
        if tap(app, "recordTemplate.addFieldButton") {
            shot(app, "field-editor-new")
            softType(app, "fieldEditor.nameField", "Área tratada")
            app.dismissKeyboard()
            if tap(app, "fieldEditor.kindPicker", timeout: 3) {
                shot(app, "field-editor-kind-menu")
                let choice = app.buttons["Escolher entre opções"].firstMatch
                if choice.waitToExist(timeout: 2) {
                    choice.tap()
                } else {
                    app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
                }
            }
            softType(app, "fieldEditor.optionsField", "Rosto\nPescoço")
            app.dismissKeyboard()
            shot(app, "field-editor-filled")
            tap(app, "fieldEditor.saveButton", scroll: false)
            shot(app, "record-fields-after-add")
        }
        walkCustomField(app)
        app.terminate()
    }

    func walkCustomField(_ app: XCUIApplication) {
        guard tap(app, prefix: "recordTemplate.custom.edit.", timeout: 5) else { return }
        shot(app, "field-editor-existing")
        if tap(app, "fieldEditor.deleteButton") {
            shot(app, "field-delete-dialog")
            tap(app, "deletionDialog.cancelButton", timeout: 3, scroll: false)
        }
        close(app, ["fieldEditor.cancelButton"])
        let row = app.element(withPrefix: "recordTemplate.custom.toggle.")
        if row.waitToExist(timeout: 3) {
            swipeRow(row)
            shot(app, "custom-field-swipe")
            if tap(app, prefix: "recordTemplate.deleteAction.", timeout: 2) {
                shot(app, "custom-field-swipe-delete-dialog")
                tap(app, "deletionDialog.cancelButton", timeout: 3, scroll: false)
            }
        }
    }

    func walkRecordFieldSheets() {
        let app = launchMore("more.recordFieldsRow")
        guard wait(app, "recordTemplate.addFieldButton") else { return }
        let rows = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'recordTemplate.field.'"))
        var answers = false
        var services = false
        for index in 0..<min(rows.count, 8) where !(answers && services) {
            let row = rows.element(boundBy: index)
            app.scrollAboveBottomBar(row)
            swipeRow(row)
            if !answers, tap(app, prefix: "recordTemplate.answers.action.", timeout: 1) {
                answers = true
                shot(app, "field-answers-sheet")
                if tap(app, "recordTemplate.answers.editButton", timeout: 2, scroll: false) {
                    shot(app, "field-answers-edit")
                }
                close(app, ["recordTemplate.answers.cancel"])
            } else if !services, tap(app, prefix: "recordTemplate.services.action.", timeout: 1) {
                services = true
                shot(app, "field-services-sheet")
                close(app, ["recordTemplate.services.cancel"])
            } else {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
            }
        }
        if !answers { miss("answers swipe action") }
        if !services { miss("services swipe action") }
        app.terminate()
    }

    func walkFormTemplates() {
        let light = launchMore("more.formsRow", light: true)
        _ = light.element("formTemplates.version").waitToExist(timeout: 20)
        shot(light, "forms", light: true)
        light.terminate()

        let app = launchMore("more.formsRow")
        guard wait(app, "formTemplates.version", timeout: 20) else { return }
        shot(app, "forms")
        scrollShots(app, "forms", pages: 3)
        if tap(app, "formTemplates.monthsMenu", timeout: 3) {
            shot(app, "forms-months-menu")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        let question = app.switches.matching(NSPredicate(format: "identifier BEGINSWITH 'formTemplates.question.'"))
            .firstMatch
        if question.waitToExist(timeout: 3) {
            app.scrollAboveBottomBar(question)
            question.tap()
            shot(app, "forms-changed")
        }
        app.terminate()
    }
}
