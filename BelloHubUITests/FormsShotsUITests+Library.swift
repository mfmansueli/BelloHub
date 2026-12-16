//
//  FormsShotsUITests+Library.swift
//  BelloHubUITests
//

import XCTest

/// Forms and consents (M1, F1, F1e, F1s, F1-ia), the gallery (A20a, A20c-filtro, A20b), the editors (F4, F5a, F5b),
/// the details (A19-detalhe, A19a, F6, F6-para, A25, A24a, A24b) and her paper (F3b, F3c, F3c-tipo, F3c-mais, F5c).
extension FormsShotsUITests {
    /// Everything a full library has: her forms and consents (client mode's), a consent signed by link, a consent the
    /// services suggest, an answer to see.
    private static let fullLibrary = [
        "-uiSeed", "clientWithHealth", "-uiPlan", "active", "-uiClientMode", "-uiConsentByLink", "-uiCareMoments",
        "-uiFormAnswers"
    ]

    func walkLibraryEmpty() {
        walk(["-uiSeed", "onboarded", "-uiPlan", "active"]) { screen in
            guard screen.tab(4) else { return }
            screen.shot(code("M1"), bringing: "more.formsRow")
            guard openForms(screen) else { return }
            screen.shot(code("F1e"), "forms.scroll")
        }
    }

    func walkLibrary() {
        walk(Self.fullLibrary) { screen in
            guard openForms(screen) else { return }
            screen.shot(code("F1"), "forms.create.form")
            if screen.tap("forms.new.ownForm") {
                screen.shot(code("F1-ia"), "formImport.menu.files")
                screen.tapAway(dy: 0.08)
            }
            let bar = screen.app.navigationBars.firstMatch
            let search = bar.buttons.matching(NSPredicate(format: "label IN %@", ["Buscar", "Search"])).firstMatch
            if search.waitToExist(timeout: 5) {
                screen.tap(search, named: "search")
                screen.shot(code("F1s"), screen.app.searchFields.firstMatch, named: "search field")
            } else {
                screen.miss("F1s: no search button in the bar")
            }
        }
    }

    func walkGallery() {
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.create.form") else { return }
            screen.shot(code("A20a"), "formTemplate.list")
            if screen.tap("formTemplate.filter") {
                screen.shot(code("A20c-filtro"), prefix: "formTemplate.filter.")
                screen.tapAway(dy: 0.9)
            }
            if screen.tap(prefix: "formTemplate.row.") {
                screen.shot(code("A20a-preview"), "formTemplate.use")
            }
        }
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.create.consent") else { return }
            screen.shot(code("A20b"), "formTemplate.list")
            if screen.tap(prefix: "formTemplate.row.") {
                screen.shot(code("A20b-preview"), "formTemplate.use")
            }
        }
    }

    func walkEditors() {
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.create.form"), screen.tap("formTemplate.blank") else { return }
            shot("F4-empty", any: ["formBuilder.addQuestion", "formBuilder.titleField"], screen)
            screen.app.addFormQuestion()
            if screen.tap("formBuilder.add") {
                screen.shot(code("F4"), "formBuilder.addQuestion")
            }
        }
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.create.consent") else { return }
            if screen.app.buttons["formTemplate.blank"].waitToExist(timeout: 5) { screen.tap("formTemplate.blank") }
            screen.shot(code("F5a"), "consentEditor.titleField")
            if screen.segment("consentEditor.mode", 1) {
                screen.shot(code("F5b"), "consentEditor.document.choose")
            }
        }
    }

    func walkDetails() {
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.healthRow") else { return }
            screen.shot(code("A19-detalhe"), "healthFormDetail.header")
            screen.tap("healthFormDetail.questions")
            screen.shot(code("A19a"), "formTemplates.section.questions", timeout: 15)
        }
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.form.\(Self.inPersonFormID)") else { return }
            screen.shot(code("F6"), "formPage.header")
            if screen.tap("formPage.menu") {
                screen.shot(code("A25"), "forms.action.archive")
                screen.tapAway(dy: 0.9)
            }
            screen.tap("formPage.send")
            shot("F6-para", any: ["clientPicker.list"], screen)
        }
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.form.\(Self.inPersonConsentID)") else { return }
            screen.shot(code("F6-consent"), "formPage.header")
            screen.shot(code("F6-suggestedIn"), bringing: "formPage.suggestedIn")
        }
        walk(Self.fullLibrary) { screen in
            guard openForms(screen), screen.tap("forms.form.\(Self.consentByLinkID)") else { return }
            screen.tap("formPage.versions")
            screen.shot(code("A24b"), "consentVersions.list")
            screen.back()
            guard screen.tap("formPage.edit") else { return }
            screen.type(" Inclui a hidratação.", "consentEditor.textField")
            screen.app.dismissKeyboard()
            screen.tap("consentEditor.save")
            screen.shot(code("A24a"), "consentNewVersion.sheet")
        }
    }

    /// Her paper: reading with progress (F3b), the review that is the editor (F3c, its Type menu and Add menu), and a
    /// paper consent read word for word (F5c). The scanner itself (A21a) is the system's and cannot run here.
    func walkPaper() {
        let forms = ["-uiSeed", "onboarded", "-uiPlan", "active"]
        walk(forms + ["-uiNoAI", "-uiFormImport", "slow"]) { screen in
            guard openPaper(screen) else { return }
            screen.shot(code("F3b"), "formImport.reading.stop")
        }
        walk(forms + ["-uiFormModel", "scripted", "-uiFormImport", "sample"]) { screen in
            guard openPaper(screen) else { return }
            screen.shot(code("F3c"), "formImport.kindMenu", timeout: 20)
            if screen.tap("formImport.kindMenu") {
                screen.shot(code("F3c-tipo"), prefix: "formImport.kind.")
                screen.tapAway(dy: 0.9)
            }
            let add = screen.app.buttons["formImport.add"]
            if screen.app.scrollUntilExists(add, limit: 12), screen.tap(add, named: "formImport.add") {
                screen.shot(code("F3c-mais"), prefix: "formImport.add.")
            } else {
                screen.miss("F3c-mais: no Add")
            }
        }
        walk(forms + ["-uiNoAI", "-uiFormImport", "consent"]) { screen in
            guard openForms(screen), screen.tap("forms.create.consent") else { return }
            if screen.app.buttons["formTemplate.blank"].waitToExist(timeout: 5) { screen.tap("formTemplate.blank") }
            screen.tap("consentEditor.paper.file")
            shot("F5c", any: ["consentEditor.check.0", "consentEditor.paper.check", "consentEditor.textField"], screen,
                 timeout: 20)
        }
    }

    /// The paper door's menu, then Files (a scripted file under `-uiFormImport`).
    private func openPaper(_ screen: PrototypeWalk) -> Bool {
        openForms(screen) && screen.tap("forms.new.ownForm") && screen.tap("formImport.menu.files")
    }
}
