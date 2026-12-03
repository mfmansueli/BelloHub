//
//  PrototypeShotsUITests+Fields.swift
//  BelloHubUITests
//

import XCTest

/// MA: O que anotar on the boards' day: a new field in each tab, changing, turning off, deleting and ordering fields.
extension PrototypeShotsUITests {
    func walkFieldEditing() {
        walkNewFields()
        walkFieldChanges()
        walkFieldOff()
    }

    private func walkNewFields() {
        walkDay("today") { screen in
            guard screen.settings("more.recordFieldsRow") else { return }
            screen.tap("recordTemplate.addClientFieldButton")
            fillChoice("Durante o atendimento", ["Prefere conversar", "Prefere silêncio"], screen)
            screen.shot("MA-107", "fieldEditor.saveButton")
            screen.tap("fieldEditor.saveButton")
            _ = screen.app.buttons["fieldEditor.saveButton"].waitToVanish(timeout: 8)
            shootNewField("MA-126", "Durante o atendimento", screen)
            screen.app.scrollToTop(limit: 4)
            let field = screen.app.element("recordTemplate.field.custom-boards-routine")
            guard screen.hold(field, named: "a field") else { return }
            screen.peeked("MA-127")
        }
        walkDay { screen in
            guard screen.settings("more.recordFieldsRow"), screen.segment("recordTemplate.tabs", 1) else { return }
            screen.tap("recordTemplate.addFieldButton")
            screen.waits("fieldEditor.nameField")
            fillChoice("Tipo de extração", ["Manual", "Espátula ultrassônica"], screen)
            screen.shot("MA-128", "fieldEditor.saveButton")
            screen.tap("fieldEditor.saveButton")
            _ = screen.app.buttons["fieldEditor.saveButton"].waitToVanish(timeout: 8)
            shootNewField("MA-129", "Tipo de extração", screen)
            screen.app.scrollToTop(limit: 4)
            screen.strayed()
            screen.tap(prefix: "recordTemplate.field.")
            screen.tap("fieldEditor.servicesRow")
            screen.shot("MA-130", "recordTemplate.services.all")
        }
    }

    private func walkFieldChanges() {
        walkDay { screen in
            guard screen.settings("more.recordFieldsRow") else { return }
            screen.tap("recordTemplate.field.custom-boards-skin")
            screen.shot("MA-131", "fieldEditor.inUseToggle")
            screen.tap("fieldEditor.deleteButton")
            screen.shot("MA-133", "recordTemplate.deleteConfirmButton")
        }
    }

    private func walkFieldOff() {
        walkDay("plain", ["-uiToastHold"]) { screen in
            guard screen.settings("more.recordFieldsRow"),
                  screen.tap("recordTemplate.field.custom-boards-skin"),
                  screen.waits("fieldEditor.inUseToggle") else { return }
            let toggle = screen.app.switches["fieldEditor.inUseToggle"].firstMatch
            guard screen.app.scrollUntilExists(toggle, limit: 8) else { return screen.miss("MA-132: no switch") }
            screen.app.flipSwitch("fieldEditor.inUseToggle")
            screen.tap("fieldEditor.saveButton")
            screen.shot("MA-132", "toast.message.done")
        }
    }

    private func shootNewField(_ code: String, _ name: String, _ screen: PrototypeWalk) {
        let row = screen.app.button(prefix: "recordTemplate.field.", containing: name)
        guard row.waitToExist(timeout: 5) || screen.app.scrollUntilExists(row, limit: 12) else {
            return screen.miss("\(code): no \(name) in the list")
        }
        screen.app.bringIntoView(row)
        screen.shot(code, row, named: name)
    }
}
