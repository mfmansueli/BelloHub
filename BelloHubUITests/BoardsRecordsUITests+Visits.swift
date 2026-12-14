//
//  BoardsRecordsUITests+Visits.swift
//  BelloHubUITests
//

import XCTest

extension BoardsRecordsUITests {
    // MARK: - The visit form (10A to 10P)

    func shootVisitForm() {
        walkForm { screen in
            board("10B", screen, "visitForm.navClient")
            screen.tap("visitForm.navClient")
            board("10H", screen, "clientRecordSheet.close")
            screen.tap("clientRecordSheet.close")
            screen.app.typeNotes("Pele mais calma")
            // D172: the save shows for a moment as a pill under the bar (held here by -uiToastHold).
            let saved = screen.app.staticTexts.matching(NSPredicate(
                format: "identifier == 'visitForm.savedPill.message.done' AND label BEGINSWITH 'Rascunho salvo'"
            )).firstMatch
            if !saved.waitToExist(timeout: 10) { screen.miss("board 10O: no saved pill under the bar") }
            board("10O", screen, "treatmentFlow.form", fromTop: true)
            board("10C", screen, bringing: screen.app.element("visitForm.line"))
            board("10D", screen, bringing: screen.app.element("visitForm.newField"))
            screen.tap("visitForm.newField")
            screen.type("Tipo de extração", "fieldEditor.nameField")
            screen.tap("fieldEditor.kind.choice")
            answers(["Manual", "Espátula ultrassônica"], screen)
            board("10I", screen, "fieldEditor.saveButton", fromTop: true)
            screen.tap("fieldEditor.saveButton")
            board("10J", screen, bringing: screen.app.visitRow(named: "Tipo de extração"))
            screen.app.scrollToTop()
            screen.tap("treatmentFlow.register.cancelButton")
            board("10L", screen, "treatmentFlow.stayButton")
        }
        walkForm { screen in
            screen.tap("treatmentFlow.register.menu")
            screen.tap("treatmentFlow.form.chooseReuseButton")
            board("10G", screen, prefix: "reuseVisit.part.")
        }
        walkForm("required") { screen in
            screen.tap("treatmentFlow.form.saveButton")
            board("10K", screen, bringing: screen.app.element("visitForm.missingNotice"))
        }
        walk("draft") { screen in
            board("10M", screen, bringing: screen.app.element(withPrefix: "home.records."))
            screen.tap(prefix: "home.records.")
            board("10N", screen, "treatmentFlow.form", timeout: 15)
        }
        walkForm(more: ["-uiVaultWrites", "failRecord"]) { screen in
            screen.app.typeNotes("Pele mais calma")
            board("10P", screen, "visitForm.autosave.action", fromTop: true)
        }
    }

    // MARK: - After the visit (10Q to 10W, 14O to 14R)

    func shootAfterTheVisit() {
        walkSaved { screen in
            board("10Q", screen, bringing: screen.app.buttons["treatmentFlow.saved.completeBooking"])
            screen.tap(prefix: "rememberAlways.chip.")
            board("10R", screen, "rememberAlways.undo")
            screen.tap("rememberAlways.undo")
            board("10T", screen, "toast.message.done")
            screen.tap("rememberAlways.all")
            screen.tap("rememberAlways.write")
            screen.type("Ácido mandélico arde um pouco. Avisar antes.", "rememberWrite.field")
            board("10S", screen, "rememberWrite.saveButton")
        }
        walkSaved(more: ["-uiVaultWrites", "failClient"]) { screen in
            screen.tap(prefix: "rememberAlways.chip.")
            board("10U", screen, "rememberAlways.failed")
        }
    }

    func shootVisitDetails() {
        walk("today") { screen in
            screen.app.openBoardClient("Marina")
            board("14B", screen, bringing: visit(XCUIApplication.BoardSeed.todayRecord, screen))
            screen.tap(visit(XCUIApplication.BoardSeed.todayRecord, screen), named: "today's visit")
            board("10V", screen, "visitDetail.overview")
            screen.tap("visitDetail.menu")
            board("10W", screen, "visitDetail.menu.remember")
            screen.tapAway(dy: 0.8)
        }
        walk { screen in
            guard openOldVisit(screen) else { return }
            board("14O", screen, "visitDetail.overview")
            screen.tap("visitDetail.menu")
            board("14P", screen, "visitDetail.menu.remember")
            screen.tap("visitDetail.menu.remember")
            board("14Q", screen, "rememberAlways.sheet")
        }
        // The toast would cover the back button, so it is not held here.
        walk(holdsToasts: false) { screen in
            guard openOldVisit(screen) else { return }
            screen.tap("visitDetail.menu")
            screen.tap("visitDetail.menu.remember")
            screen.tap(prefix: "rememberAlways.chip.")
            screen.tap("rememberAlways.close")
            _ = screen.app.element("toast.message.done").waitToVanish(timeout: 12)
            screen.back()
            screen.app.showRecordSection(2)
            board("14D", screen, bringing: screen.app.buttons["clientProfile.knowledge.note"])
        }
        walk { screen in
            guard openOldVisit(screen) else { return }
            screen.tap("visitDetail.completeButton")
            board("14R", screen, "recordHistory.correction.form")
        }
    }
}
