//
//  BoardsRecordsUITests+Record.swift
//  BelloHubUITests
//

import XCTest

extension BoardsRecordsUITests {
    // MARK: - The record (14A to 14N)

    func shootRecord() {
        walk("line") { screen in
            screen.app.openBoardClient("Marina")
            board("14A", screen, "clientProfile.name")
            screen.app.showRecordSection(2)
            board("14C", screen, bringing: screen.app.element("clientProfile.knowledge.header"))
            screen.tap("clientProfile.knowledge.note")
            board("14E", screen, "clientNote.sheet")
            screen.tap(prefix: "clientNote.remove.B")
            screen.tap("clientNote.cancelButton")
            board("14F", screen, "toast.message.done")
        }
        walk { screen in
            guard openSection(2, of: "Renata", screen) else { return }
            board("14N", screen, bringing: screen.app.element("clientRecord.about.add"))
        }
        walkNewField { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            board("14I", screen, "clientRecord.fillField.saveButton")
            screen.tap("clientRecord.fillField.cancelButton")
            board("14L", screen, "clientRecord.fillField.discardButton")
        }
        walkNewField(shots: false, more: ["-uiVaultWrites", "slowClient"]) { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            screen.tap("clientRecord.fillField.saveButton")
            // Not waited still: the sheet says it is saving, and closes in three seconds.
            keepScreenshot(screen.app, named: "board-14J")
            _ = screen.app.element("clientRecord.fillField.saveButton").waitToVanish(timeout: 10)
            // The toast of the new field is held too: this one is about the value.
            if !screen.app.staticTexts["Salvo em Sobre"].firstMatch.waitToExist(timeout: 10) {
                screen.miss("board 14M: no saved message")
            }
            board("14M", screen, bringing: screen.app.button(
                prefix: "clientProfile.knowledge.field.", containing: "Durante o atendimento"
            ))
        }
        walkNewField(shots: false, more: ["-uiVaultWrites", "failClient"]) { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            screen.tap("clientRecord.fillField.saveButton")
            board("14K", screen, "clientRecord.fillField.error")
        }
    }

    // MARK: - Dark, large text, Arabic (13)

    func shootThemesSizesAndLanguages() {
        walk(more: ["-uiDark"]) { screen in
            screen.tap("home.next.open", timeout: 20)
            board("13D", screen, "appointment.beforeVisit.important")
        }
        walkSaved(more: ["-uiDark"]) { screen in
            board("13E", screen, bringing: screen.app.element("rememberAlways.card"))
        }
        let large = "UICTContentSizeCategoryAccessibilityL"
        walk(textSize: large) { screen in
            guard screen.settings("more.recordFieldsRow") else { return }
            board("13I", screen, "recordTemplate.tabs")
        }
        walk(textSize: large) { screen in
            screen.tap("home.next.open", timeout: 20)
            board("13J", screen, "appointment.beforeVisit.important")
        }
        walk(locale: "ar") { screen in
            guard screen.settings("more.recordFieldsRow") else { return }
            board("13N", screen, "recordTemplate.tabs")
        }
        walk(locale: "ar") { screen in
            screen.tap("home.next.open", timeout: 20)
            board("13O", screen, "appointment.beforeVisit.important")
        }
    }
}
