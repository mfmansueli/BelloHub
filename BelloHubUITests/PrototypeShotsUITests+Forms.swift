//
//  PrototypeShotsUITests+Forms.swift
//  BelloHubUITests
//

import XCTest

/// FO: the form library, the builder and sending a form. The form's page, its links, the answers and the boards' forms
/// are in +FormPages, +FormSending and +FormAnswers.
extension PrototypeShotsUITests {
    func walkFormLibrary() {
        walk(Self.home) { screen in
            screen.settings("more.formsRow")
            screen.shot("FO-01", "forms.create.form")
            screen.tap("forms.create.form")
            screen.tap("formTemplate.blank")
            screen.shot("FO-03", "paywall.closeButton")
        }
        walk(Self.home + ["-uiPlan", "active"]) { screen in
            screen.settings("more.formsRow")
            screen.shot("FO-02", "forms.create.form")
            screen.tap("forms.create.form")
            screen.shot("FO-04", "formTemplate.list")
            screen.tap("formTemplate.close")
            screen.tap("forms.create.form")
            screen.tap("formTemplate.blank")
            screen.shot("FO-05", "formBuilder.addQuestion")
        }
        walk(Self.more + ["-uiRoute", "formTemplates"]) { screen in
            screen.shot("FO-11", "formTemplates.section.questions", timeout: 20)
            screen.peek("FO-28", "formTemplates.monthsMenu")
        }
    }

    func walkFormBuilder() {
        walk(Self.home + ["-uiPlan", "active"]) { screen in
            screen.settings("more.formsRow")
            screen.tap(prefix: "forms.template.")
            screen.tap("formTemplate.use")
            screen.shot("FO-06", "formBuilder.titleField")
            screen.tap("formBuilder.question.1")
            screen.shot("FO-07", "formQuestion.textField")
            // How it is answered is one row that opens the system menu of the five types.
            screen.peek("FO-24", "formQuestion.kind")
            screen.tap("formQuestion.close")
            _ = screen.app.buttons["formQuestion.close"].waitToVanish(timeout: 5)
            let indicator = screen.app.button(withPrefix: "formBuilder.indicator.")
            if screen.app.scrollUntilExists(indicator, limit: 10) {
                screen.app.scrollAboveBottomBar(indicator)
                screen.shot("FO-08", indicator, named: "points")
                screen.tap(indicator, named: "points")
                screen.shot("FO-09", "formIndicator.nameField")
                screen.tap("formIndicator.close")
                _ = screen.app.buttons["formIndicator.close"].waitToVanish(timeout: 5)
            } else {
                screen.miss("FO-08 and FO-09: the template has no points")
            }
            screen.tap("formBuilder.test")
            screen.shot("FO-89", "formTest.intro.title")
            screen.tap("formTest.start")
            screen.shot("FO-10", "formTest.question")
        }
    }

    func walkFormSend() {
        walkProfile(["-uiInbox", "fixtures"]) { screen in
            openSend(screen)
            screen.shot("FO-12", "formSend.choice.health")
            screen.app.createFormLink()
            screen.shot("FO-13", "formLink.status", timeout: 15)
            screen.tap("formLink.copyButton")
            screen.shot("FO-14", "formLink.step.copied")
            screen.app.askToTurnOffFormLink()
            screen.shot("FO-15", "formLink.cancelConfirmButton")
            screen.tap("formLink.cancelConfirmButton")
            _ = screen.app.buttons["formLink.cancelConfirmButton"].waitToVanish(timeout: 6)
            screen.shot("FO-29", "formLink.sendAnotherButton")
        }
        walkProfile { screen in
            openSend(screen)
            screen.tap("formSend.createLinkButton")
            screen.shot("FO-16", "formSend.error")
        }
    }

    // MARK: - Steps

    private func openSend(_ screen: PrototypeWalk) {
        guard screen.tap("clientRecord.menu") else { return }
        screen.tap("clientRecord.menu.sendForm")
        screen.waits("formSend.choose")
    }
}
