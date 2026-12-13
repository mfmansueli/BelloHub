//
//  PrototypeShotsUITests+Visit.swift
//  BelloHubUITests
//

import XCTest

/// RA: Registrar atendimento, from the empty form to the saved step.
extension PrototypeShotsUITests {
    func walkVisitForm() {
        walkVisit { screen in
            screen.shot("RA-01", "treatmentFlow.form")
            screen.tap("treatmentFlow.form.saveButton")
            screen.shot("RA-04", bringing: "treatmentFlow.form.emptyError")
        }
        walkVisit { screen in
            screen.app.typeNotes("Pele um pouco sensível nas bochechas.")
            screen.strayed()
            screen.tap("treatmentFlow.register.cancelButton")
            screen.shot("RA-05", "treatmentFlow.stayButton")
            screen.tap("treatmentFlow.discardButton")
            screen.shot("RA-06", "removalDialog.delete")
        }
        walkVisit { screen in
            screen.tap("visitForm.navClient")
            screen.shot("RA-07", "clientRecordSheet.close")
            screen.tap("clientRecordSheet.close")
            screen.tap("visitForm.servicePicker")
            screen.shot("RA-08", prefix: "visitForm.service.")
        }
        walkVisit { screen in
            screen.app.openVisitRow("esthetician.skinCondition")
            let add = screen.app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.addOption'")).firstMatch
            guard screen.app.scrollUntilExists(add, limit: 8) else { return screen.miss("RA-09: no new option") }
            screen.strayed()
            screen.shot("RA-40", add, named: "the open field")
            screen.tap(add, named: "new option")
            screen.shot("RA-09", "optionAdd.field")
        }
        walkVisit { screen in
            screen.app.openVisitRow("notes")
            screen.strayed()
            screen.shot("RA-39", "visitWriting.closeButton")
        }
        walk(Self.treatmentFlow + ["-uiAskService"]) { screen in
            screen.shot("RA-42", "visitForm.service.0", timeout: 30)
        }
    }

    func walkVisitSaved() {
        walkVisit { screen in
            screen.app.takeScriptedVisitPhoto()
            screen.app.takeScriptedVisitPhoto()
            screen.app.typeNotes("Pele calma.")
            screen.strayed()
            screen.tap("treatmentFlow.form.saveButton")
            screen.shot("RA-10", "treatmentFlow.saved", timeout: 15)
            screen.app.openSavedSummary()
            screen.strayed()
            screen.shot("RA-41", "treatmentFlow.saved.summary.notes")
        }
    }

    func walkVisitReaction() {
        walkVisit { screen in
            screen.app.typeNotes("Vermelhidão na bochecha esquerda.")
            screen.strayed()
            screen.app.openVisitRow("result")
            screen.tap("treatmentFlow.form.result.reaction")
            screen.shot("RA-12", "treatmentFlow.form.result.reaction")
            screen.tap("treatmentFlow.form.saveButton")
            screen.shot("RA-13", "treatmentFlow.saved.logReaction", timeout: 15)
        }
    }

    func walkVisitFromRecord() {
        walkProfile { screen in
            screen.tap("clientRecord.visit.C0FFEE00-0000-4000-8000-00000000A003")
            screen.tap("visitDetail.continueButton")
            screen.shot("RA-17", "treatmentFlow.form", timeout: 15)
        }
        walkProfile { screen in
            screen.tap("clientRecord.pending.fill.C0FFEE00-0000-4000-8000-00000000A004")
            screen.shot("RA-18", "treatmentFlow.form", timeout: 15)
        }
    }
}
