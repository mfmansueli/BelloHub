//
//  PrototypeShotsUITests+Boards.swift
//  BelloHubUITests
//

import XCTest

/// The example days of the approved boards (`-uiBoards`, `-uiFormBoards`) and the ways into them, for the walks that
/// take the screens of wave 8. The same routes as BoardsRecordsUITests and BoardsFormsUITests, but soft.
extension PrototypeShotsUITests {
    // MARK: - Records and visits

    /// Luana's day: Marina in 25 minutes, Júlia and Renata later.
    func walkDay(_ words: String = "plain", _ more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk(XCUIApplication.boardArguments(words, more), steps)
    }

    /// The form of Marina's visit, opened from the appointment.
    func walkDayForm(_ words: String = "plain", _ more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walkDay(words, more) { screen in
            guard screen.tap("home.next.open", timeout: 20), screen.tap("appointment.registerVisitButton"),
                  screen.waits("treatmentFlow.form", timeout: 20) else { return }
            steps(screen)
        }
    }

    /// Today's draft finalized, with the card of what to remember in view.
    func walkDaySaved(_ more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walkDay("draft", more) { screen in
            guard screen.tap(prefix: "home.records.", timeout: 20), screen.waits("treatmentFlow.form", timeout: 20),
                  screen.tap("treatmentFlow.form.saveButton"),
                  screen.waits("treatmentFlow.saved", timeout: 20) else { return }
            let card = screen.app.element("rememberAlways.card")
            guard screen.app.scrollUntilExists(card) else { return screen.miss("no card of what to remember") }
            screen.app.bringIntoView(card)
            steps(screen)
        }
    }

    /// The Clients tab, then the record of the person with this name.
    func openPerson(_ name: String, _ screen: PrototypeWalk) -> Bool {
        guard screen.tab(1) else { return false }
        let row = screen.app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
        guard row.waitToExist(timeout: 15) || screen.app.scrollUntilExists(row) else {
            screen.miss("no \(name) in the list")
            return false
        }
        screen.app.scrollAboveBottomBar(row)
        return screen.tap(row, named: name) && screen.waits("clientProfile.name")
    }

    func openOldVisit(_ screen: PrototypeWalk) -> Bool {
        guard openPerson("Marina", screen) else { return false }
        let old = screen.app.element("clientRecord.visit.\(XCUIApplication.BoardSeed.oldRecord)")
        guard screen.app.scrollUntilExists(old) else {
            screen.miss("no old visit")
            return false
        }
        screen.app.bringIntoView(old)
        return screen.tap(old, named: "old visit") && screen.waits("visitDetail.overview")
    }

    /// A choice field with two answers, in the open new-field sheet.
    func fillChoice(_ name: String, _ words: [String], _ screen: PrototypeWalk) {
        screen.type(name, "fieldEditor.nameField")
        screen.tap("fieldEditor.kind.choice")
        for (index, word) in words.enumerated() {
            let field = "fieldEditor.answer.\(index)"
            if !screen.app.element(field).waitToExist(timeout: 1) { screen.tap("fieldEditor.answers.addButton") }
            screen.type(word, field)
        }
        screen.app.dismissKeyboard()
        screen.app.scrollToTop(limit: 3)
        screen.strayed()
    }

    // MARK: - Forms

    /// The library with the boards' forms, people, links and answers.
    func walkForms(_ arguments: [String] = [], plan: String = "active", _ steps: (PrototypeWalk) -> Void) {
        let day = Self.home + ["-uiPlan", plan, "-uiFormBoards", "-uiInbox", "fixtures"]
        walk(day + arguments) { screen in
            guard screen.waits("home.greeting", timeout: 20) else { return }
            steps(screen)
        }
    }

    func walkFormPage(
        _ arguments: [String] = [], plan: String = "active", _ steps: (PrototypeWalk) -> Void
    ) {
        walkForms(arguments, plan: plan) { screen in
            guard openForms(screen), openFormPage(screen) else { return }
            steps(screen)
        }
    }

    func openForms(_ screen: PrototypeWalk) -> Bool {
        screen.settings("more.formsRow") && screen.waits("forms.scroll")
    }

    func openFormPage(_ screen: PrototypeWalk) -> Bool {
        screen.tap("forms.form.\(XCUIApplication.boardFormID)") && screen.waits("formPage.header")
    }

    func openFormLink(of name: String, _ screen: PrototypeWalk) -> Bool {
        let row = screen.app.button(prefix: "formLinks.row.", containing: name)
        screen.app.scrollUntilHittable(row)
        return screen.tap(row, named: "the link of \(name)") && screen.waits("formLink.status")
    }

    func pickClient(_ name: String, _ screen: PrototypeWalk) {
        let row = screen.app.button(prefix: "clientPicker.client.", containing: name)
        guard row.waitToExist(timeout: 10) else { return screen.miss("no \(name) to choose") }
        screen.tap(row, named: name)
    }

    /// Marina's new answer, from the form's page.
    func openFormAnswer(_ screen: PrototypeWalk) -> Bool {
        screen.tap("formAnswers.row.\(XCUIApplication.boardAnswerID)") && screen.waits("formReview.header")
    }

    /// "Always remember" of the answer. The pinned Finish button floats over the last rows, so the row is brought
    /// above it first.
    func openFormRemember(_ screen: PrototypeWalk) -> Bool {
        let remember = screen.app.buttons["formReview.remember"].firstMatch
        guard screen.app.scrollUntilExists(remember, limit: 12) else {
            screen.miss("no Always remember")
            return false
        }
        screen.app.bringIntoView(remember, clearOf: screen.app.buttons["formReview.finish"])
        return screen.tap(remember, named: "formReview.remember") && screen.waits("formRemember.scroll")
    }
}
