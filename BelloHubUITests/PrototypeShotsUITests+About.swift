//
//  PrototypeShotsUITests+About.swift
//  BelloHubUITests
//

import XCTest

/// FC: About the client (what is always true), its fields and remembered lines, and "Always remember" on a visit.
extension PrototypeShotsUITests {
    private static let field = "Durante o atendimento"
    private static let choices = ["Prefere conversar", "Prefere silêncio"]

    func walkAbout() {
        walkDay("line", ["-uiToastHold"]) { screen in
            guard openPerson("Marina", screen) else { return }
            screen.shot("FC-75", "clientProfile.name")
            showSection(screen, 2)
            screen.shot("FC-77", bringing: "clientProfile.knowledge.header")
            screen.tap("clientProfile.knowledge.note")
            screen.shot("FC-78", "clientNote.sheet")
            screen.tap(prefix: "clientNote.remove.B")
            screen.strayed()
            screen.tap("clientNote.cancelButton")
            _ = screen.app.element("clientNote.sheet").waitToVanish(timeout: 5)
            screen.shot("FC-79", "clientProfile.knowledge")
        }
        walkDay { screen in
            guard openPerson("Renata", screen) else { return }
            showSection(screen, 2)
            screen.strayed()
            screen.shot("FC-80", bringing: "clientRecord.about.add")
        }
        walkDay("fieldOff") { screen in
            guard openPerson("Marina", screen) else { return }
            showSection(screen, 2)
            screen.strayed()
            screen.shot("FC-92", bringing: XCUIApplication.BoardSeed.skinField)
        }
    }

    func walkNewFieldInRecord() {
        walkNewField { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            screen.strayed()
            screen.shot("FC-83", "clientRecord.fillField.saveButton")
            screen.tap("clientRecord.fillField.cancelButton")
            screen.shot("FC-84", "clientRecord.fillField.discardButton")
        }
    }

    func walkFieldStates() {
        walkNewField(shots: false, ["-uiVaultWrites", "slowClient"]) { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            screen.tap("clientRecord.fillField.saveButton")
            // The sheet says it is saving, and closes in three seconds.
            screen.moment("FC-85")
            _ = screen.app.element("clientRecord.fillField.saveButton").waitToVanish(timeout: 10)
            let row = newFieldRow(screen)
            guard row.waitToExist(timeout: 5) else { return screen.miss("FC-86: no new field") }
            screen.app.bringIntoView(row)
            screen.strayed()
            screen.shot("FC-86", row, named: "the new field")
        }
        walkNewField(shots: false, ["-uiVaultWrites", "failClient"]) { screen in
            screen.tap(prefix: "clientRecord.fillField.field.")
            screen.tap("clientRecord.fillField.saveButton")
            screen.shot("FC-87", "clientRecord.fillField.error")
        }
    }

    func walkRememberedVisits() {
        walkDay("today") { screen in
            guard openPerson("Marina", screen) else { return }
            let today = "clientRecord.visit.\(XCUIApplication.BoardSeed.todayRecord)"
            screen.shot("FC-76", bringing: today)
            screen.tap(today)
            screen.shot("FC-73", "visitDetail.overview")
            screen.tap("visitDetail.menu")
            screen.shot("FC-74", "visitDetail.menu.remember")
        }
        walkDay { screen in
            guard openOldVisit(screen) else { return }
            screen.shot("FC-89", "visitDetail.overview")
            screen.tap("visitDetail.menu")
            screen.shot("FC-90", "visitDetail.menu.remember")
            screen.tap("visitDetail.menu.remember")
            screen.shot("FC-91", "rememberAlways.sheet")
            screen.tap(prefix: "rememberAlways.chip.")
            screen.tap("rememberAlways.close")
            _ = screen.app.element("toast.message.done").waitToVanish(timeout: 12)
            screen.back()
            showSection(screen, 2)
            screen.strayed()
            screen.shot("FC-88", bringing: "clientProfile.knowledge.note")
        }
    }

    // MARK: - Steps

    /// A field made inside the record, then open to fill in.
    private func walkNewField(shots: Bool = true, _ more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walkDay("plain", more) { screen in
            guard openPerson("Marina", screen) else { return }
            showSection(screen, 2)
            screen.tap("clientRecord.about.add")
            if shots { screen.shot("FC-94", "clientRecord.remember.newField") }
            guard screen.tap("clientRecord.remember.newField") else { return }
            fillChoice(Self.field, Self.choices, screen)
            if shots {
                screen.shot("FC-81", "fieldEditor.saveButton")
            }
            screen.tap("fieldEditor.saveButton")
            _ = screen.app.buttons["fieldEditor.saveButton"].waitToVanish(timeout: 8)
            let row = newFieldRow(screen)
            guard row.waitToExist(timeout: 5) || screen.app.scrollUntilExists(row, limit: 12) else {
                return screen.miss("no new field in the record")
            }
            screen.app.bringIntoView(row)
            if shots { screen.shot("FC-82", row, named: "the new field") }
            screen.tap(row, named: "the new field")
            guard screen.waits("clientRecord.fillField.saveButton") else { return }
            steps(screen)
        }
    }

    private func newFieldRow(_ screen: PrototypeWalk) -> XCUIElement {
        screen.app.button(prefix: "clientProfile.knowledge.field.", containing: Self.field)
    }
}
