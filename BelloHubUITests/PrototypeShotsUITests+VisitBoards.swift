//
//  PrototypeShotsUITests+VisitBoards.swift
//  BelloHubUITests
//

import XCTest

/// RA: Registrar atendimento on the boards' day: a new field, what is missing, what could not be saved, and what to
/// remember after it.
extension PrototypeShotsUITests {
    func walkVisitNewField() {
        // The saved pill shows for a moment (D172); held so its picture can be taken.
        walkDayForm("plain", ["-uiToastHold"]) { screen in
            screen.shot("RA-23", "visitForm.navClient")
            screen.app.typeNotes("Pele mais calma")
            let saved = screen.app.staticTexts.matching(NSPredicate(
                format: "identifier == 'visitForm.savedPill.message.done' AND label BEGINSWITH 'Rascunho salvo'"
            )).firstMatch
            screen.strayed()
            screen.shot("RA-24", saved, named: "the saved pill under the bar")
            screen.tap("visitForm.newField")
            fillChoice("Tipo de extração", ["Manual", "Espátula ultrassônica"], screen)
            screen.shot("RA-25", "fieldEditor.saveButton")
            screen.tap("fieldEditor.saveButton")
            _ = screen.app.buttons["fieldEditor.saveButton"].waitToVanish(timeout: 8)
            let made = screen.app.visitRow(named: "Tipo de extração")
            guard made.waitToExist(timeout: 5) || screen.app.scrollUntilExists(made, limit: 12) else {
                return screen.miss("RA-26: no new field in the form")
            }
            screen.app.bringIntoView(made)
            screen.shot("RA-26", made, named: "the new field")
        }
        walkDayForm { screen in
            screen.tap("treatmentFlow.register.menu")
            screen.shot("RA-38", "treatmentFlow.form.chooseReuseButton")
            screen.tap("treatmentFlow.form.chooseReuseButton")
            screen.shot("RA-27", prefix: "reuseVisit.part.")
        }
    }

    func walkVisitStates() {
        walkDayForm("required") { screen in
            screen.tap("treatmentFlow.form.saveButton")
            screen.shot("RA-28", bringing: "visitForm.missingNotice")
        }
        walkDay("draft") { screen in
            screen.tap(prefix: "home.records.", timeout: 20)
            screen.shot("RA-29", "treatmentFlow.form", timeout: 15)
        }
        walkDayForm("plain", ["-uiVaultWrites", "failRecord"]) { screen in
            screen.app.typeNotes("Pele mais calma")
            screen.strayed()
            screen.shot("RA-30", "visitForm.autosave.action")
        }
    }

    func walkRemember() {
        walkDaySaved(["-uiToastHold"]) { screen in
            screen.shot("RA-31", "rememberAlways.card")
            screen.tap(prefix: "rememberAlways.chip.")
            screen.shot("RA-32", "rememberAlways.undo")
            screen.tap("rememberAlways.undo")
            screen.shot("RA-33", "toast.message.done")
            screen.tap("rememberAlways.all")
            screen.shot("RA-37", "rememberAlways.sheet")
            screen.tap("rememberAlways.write")
            screen.type("Ácido mandélico arde um pouco. Avisar antes.", "rememberWrite.field")
            screen.shot("RA-34", "rememberWrite.saveButton")
        }
        walkDaySaved(["-uiVaultWrites", "failClient"]) { screen in
            screen.tap(prefix: "rememberAlways.chip.")
            screen.shot("RA-35", "rememberAlways.failed")
        }
        walkDaySaved(["-uiDark"]) { screen in
            screen.strayed()
            screen.shot("RA-36", "rememberAlways.card")
        }
    }
}
