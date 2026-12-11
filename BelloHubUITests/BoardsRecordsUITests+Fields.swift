//
//  BoardsRecordsUITests+Fields.swift
//  BelloHubUITests
//

import XCTest

extension BoardsRecordsUITests {
    // MARK: - What to record (8)

    func shootWhatToRecord() {
        walk("today") { screen in
            guard screen.settings("more.recordFieldsRow") else { return }
            board("8B", screen, "recordTemplate.tabs")
            screen.tap("recordTemplate.addButton")
            screen.type("Durante o atendimento", "fieldEditor.nameField")
            screen.tap("fieldEditor.kind.choice")
            answers(["Prefere conversar", "Prefere silêncio"], screen)
            board("8E", screen, "fieldEditor.saveButton", fromTop: true)
            screen.tap("fieldEditor.saveButton")
            board("8M", screen, bringing: screen.app.button(
                prefix: "recordTemplate.field.", containing: "Durante o atendimento"
            ))
            screen.app.scrollToTop()
            screen.hold(screen.app.element("recordTemplate.field.custom-boards-routine"), named: "a field")
            keep("8H", screen)
        }
        walk { screen in
            guard screen.settings("more.recordFieldsRow"),
                  screen.tap("recordTemplate.field.custom-boards-skin") else { return }
            board("8G", screen, "fieldEditor.inUseToggle")
            screen.app.flipSwitch("fieldEditor.inUseToggle")
            screen.tap("fieldEditor.saveButton")
            if !screen.app.staticTexts["Campo desligado"].firstMatch.waitToExist(timeout: 10) {
                screen.miss("board 8I: no message that the field is off")
            }
            board("8I", screen, "toast.message.done")
        }
        // A field still on: the question offers to turn it off instead.
        walk { screen in
            guard screen.settings("more.recordFieldsRow"),
                  screen.tap("recordTemplate.field.custom-boards-skin") else { return }
            screen.tap("fieldEditor.deleteButton")
            board("8O", screen, "recordTemplate.deleteConfirmButton")
        }
    }

    func shootEachVisit() {
        walk { screen in
            guard screen.settings("more.recordFieldsRow"), screen.segment("recordTemplate.tabs", 1) else { return }
            board("8C", screen, "recordTemplate.tabs")
            screen.tap("recordTemplate.addButton")
            screen.type("Tipo de extração", "fieldEditor.nameField")
            answers(["Manual", "Espátula ultrassônica"], screen)
            board("8F", screen, "fieldEditor.saveButton", fromTop: true)
            screen.tap("fieldEditor.saveButton")
            board("8N", screen, bringing: screen.app.button(
                prefix: "recordTemplate.field.", containing: "Tipo de extração"
            ))
            screen.app.scrollToTop()
            screen.tap(prefix: "recordTemplate.field.")
            screen.tap("fieldEditor.servicesRow")
            board("8Q", screen, "recordTemplate.services.all")
        }
        walk { screen in
            // D292: Saved answers became each thing's sheet in What to record.
            guard screen.settings("more.recordFieldsRow") else { return }
            screen.tap("recordTemplate.field.allergy")
            board("8K", screen, "fieldEditor.preview")
            screen.tap("fieldEditor.suggestions.addButton")
            board("8L", screen, "fieldEditor.suggestions.newField")
        }
        walk("fieldOff") { screen in
            guard openSection(2, of: "Marina", screen) else { return }
            board("8P", screen, bringing: screen.app.buttons[XCUIApplication.BoardSeed.skinField])
        }
    }

    // MARK: - Before the visit (9)

    func shootBeforeTheVisit() {
        walk { screen in
            board("9A", screen, "home.next.summary", timeout: 20)
            screen.tap("home.next.open")
            board("9C", screen, "appointment.beforeVisit.important")
            screen.back()
            screen.tap("home.visit.\(XCUIApplication.BoardSeed.renataVisit)")
            board("9E", screen, "appointment.beforeVisit.firstTime")
            screen.back()
            screen.tap("home.visit.\(XCUIApplication.BoardSeed.juliaVisit)")
            board("9F", screen, "appointment.beforeVisit.noteButton")
        }
        walk("reminder") { screen in
            screen.tab(2)
            board("9B", screen, bringing: screen.app.descendants(matching: .any).matching(
                NSPredicate(format: "label CONTAINS 'Marina Costa'")
            ).firstMatch)
        }
        walk("many") { screen in
            screen.tap("home.next.open", timeout: 20)
            board("9D", screen, "appointment.beforeVisit.important")
        }
        walk(more: ["-uiBiometrics", "fail"]) { screen in
            board("9G", screen, "locked.title", timeout: 20)
        }
    }
}
