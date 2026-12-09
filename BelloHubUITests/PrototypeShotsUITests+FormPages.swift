//
//  PrototypeShotsUITests+FormPages.swift
//  BelloHubUITests
//

import XCTest

/// FO: her own forms (the boards' example ones): drafts, a form's page, its answers and links, points, versions, test.
extension PrototypeShotsUITests {
    func walkFormDrafts() {
        walkForms { screen in
            guard openForms(screen) else { return }
            screen.shot("FO-32", "forms.scroll")
            screen.tap("forms.create.form")
            screen.tap("formTemplate.blank")
            screen.type("Retorno de 30 dias", "formBuilder.titleField")
            screen.app.dismissKeyboard()
            screen.tap("formBuilder.close")
            screen.shot("FO-33", prefix: "forms.draft.")
            guard screen.hold(screen.app.button(withPrefix: "forms.draft."), named: "the draft") else { return }
            screen.shot("FO-34", "forms.draft.discard")
            screen.tap("forms.draft.discard")
            screen.shot("FO-82", "forms.draft.discard.confirm")
        }
        walkForms { screen in
            guard openForms(screen) else { return }
            screen.tap("forms.create.form")
            // The template of the same name is in the list.
            let named = screen.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Acompanhamento da pele'"))
            guard screen.app.element("formTemplate.list").waitToExist(timeout: 5),
                  let template = named.allElementsBoundByIndex.last(where: \.isHittable) else {
                return screen.miss("no template in the list")
            }
            screen.tap(template, named: "the template")
            screen.tap("formTemplate.use")
            screen.waits("formBuilder.titleField")
            guard screen.hold(screen.app.buttons["formBuilder.question.1"], named: "question 1") else { return }
            screen.shot("FO-51", "formBuilder.deleteQuestion")
            // The menu of FO-51 lies over the page's own button.
            screen.closeMenu()
            screen.tap("formBuilder.reorder")
            screen.shot("FO-52", "formOrder.done")
            screen.tap("formOrder.done")
            _ = screen.app.buttons["formOrder.done"].waitToVanish(timeout: 5)
            screen.tap("formBuilder.save")
            screen.shot("FO-53", "formSaved.scroll")
        }
    }

    func walkFormPageMenu() {
        walkFormPage { screen in
            screen.shot("FO-35", "formPage.header")
            screen.tap("formPage.menu")
            screen.shot("FO-36", "forms.action.archive")
            screen.tap("forms.action.archive")
            screen.shot("FO-37", "formPage.restore")
            screen.back()
            screen.tap("forms.archivedLink")
            let restore = "forms.archived.restore.\(XCUIApplication.boardFormID)"
            screen.shot("FO-38", restore)
            screen.tap(restore)
            _ = screen.app.element(restore).waitToVanish(timeout: 8)
            screen.back()
            screen.shot("FO-39", "forms.form.\(XCUIApplication.boardFormID)")
        }
        walkFormPage { screen in
            screen.tap("formPage.menu")
            screen.tap("forms.action.duplicate")
            screen.shot("FO-57", "formBuilder.copy")
        }
    }

    func walkFormAnswersAndLinks() {
        walkFormPage { screen in
            screen.peek("FO-88", "formAnswers.filter")
            screen.filter("formAnswers.filter.toSee", at: 1, in: "formAnswers.filter")
            screen.shot("FO-83", "formPage.line")
        }
        walkFormPage { screen in
            screen.app.showFormLinks()
            screen.shot("FO-41", "formPage.line")
            for (code, name) in [
                ("FO-42", "Carla Souza"), ("FO-43", "Duda Melo"), ("FO-44", "Marina Costa"), ("FO-45", "Eva Prado")
            ] {
                guard openFormLink(of: name, screen) else { continue }
                screen.shot(code, "formLink.status")
                screen.strayed()
                screen.tap("formSend.closeButton")
                _ = screen.app.element("formLink.status").waitToVanish(timeout: 5)
            }
            guard openFormLink(of: "Carla Souza", screen) else { return }
            screen.peek("FO-93", "formLink.menu")
            screen.app.askToTurnOffFormLink()
            screen.shot("FO-46", "formLink.cancelConfirmButton")
            screen.tap("formLink.cancelConfirmButton")
            screen.shot("FO-47", "formLink.sendAnotherButton")
        }
    }

    func walkFormLinkStates() {
        walkFormPage(["-uiFormFailure", "offline"]) { screen in
            screen.app.showFormLinks()
            guard openFormLink(of: "Carla Souza", screen) else { return }
            screen.app.askToTurnOffFormLink()
            screen.tap("formLink.cancelConfirmButton")
            screen.shot("FO-48", "formLink.endingNotice")
        }
        walkFormPage(["-uiFormBoardsState", "raced"]) { screen in
            screen.app.showFormLinks()
            guard openFormLink(of: "Marina Costa", screen) else { return }
            screen.shot("FO-49", "formLink.racedNotice")
        }
        walkForms(["-uiFormFailure", "counts"]) { screen in
            guard openForms(screen) else { return }
            screen.shot("FO-50", "forms.counts.failed")
        }
    }

    func walkFormPoints() {
        walkFormPage { screen in
            screen.tap("formPage.edit")
            screen.waits("formBuilder.titleField")
            let points = screen.app.button(withPrefix: "formBuilder.indicator.")
            guard screen.app.scrollUntilExists(points) else { return screen.miss("FO-54: no points") }
            screen.app.scrollAboveBottomBar(points)
            screen.tap(points, named: "points")
            screen.waits("formIndicator.nameField")
            let later = screen.app.steppers["formIndicator.range.3.start"].buttons.element(boundBy: 1)
            guard screen.app.scrollUntilExists(later, limit: 6) else { return screen.miss("FO-54: no third range") }
            for _ in 0..<3 { screen.tap(later, named: "start of range 3") }
            screen.strayed()
            screen.shot("FO-54", bringing: "formIndicator.range.3.warning")
        }
        walkFormPage { screen in
            screen.tap("formPage.edit")
            screen.waits("formBuilder.titleField")
            // A new title alone keeps the version: a question makes the next one.
            screen.tap("formBuilder.addQuestion")
            screen.type("Como está sua pele hoje?", "formQuestion.textField")
            screen.type("Calma", "formQuestion.answer.1")
            screen.type("Repuxando", "formQuestion.answer.2")
            screen.tap("formQuestion.save")
            _ = screen.app.buttons["formQuestion.save"].waitToVanish(timeout: 5)
            // A long swipe at the top would close the sheet, so it stops as soon as the notice shows.
            let notice = screen.app.element("formBuilder.newVersion")
            for _ in 0..<6 where !(notice.exists && notice.frame.minY > 110) { screen.app.swipeDown(velocity: .slow) }
            screen.strayed()
            screen.shot("FO-55", "formBuilder.newVersion")
            screen.tap("formBuilder.save")
            screen.shot("FO-56", "formPage.header")
        }
    }

    func walkFormTest() {
        walkFormPage { screen in
            screen.tap("formPage.test")
            screen.tap("formTest.start")
            screen.waits("formTest.question")
            screen.tap("formTest.continue")
            screen.shot("FO-58", "formTest.problem")
            for options in [[2], [1, 2], [2], [3]] {
                for option in options { screen.tap("formTest.option.\(option)") }
                screen.tap("formTest.continue")
            }
            screen.tap("formTest.continue")
            screen.shot("FO-90", "formTest.review.title")
            screen.tap("formTest.seeResult")
            screen.shot("FO-59", "formTest.result")
        }
    }
}
