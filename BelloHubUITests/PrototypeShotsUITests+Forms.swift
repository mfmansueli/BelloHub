//
//  PrototypeShotsUITests+Forms.swift
//  BelloHubUITests
//

import XCTest

/// FO: the form library, the builder, sending a form and reviewing an answer.
extension PrototypeShotsUITests {
    func walkFormLibrary() {
        walk(Self.home) { screen in
            screen.settings("more.formsRow")
            screen.shot("FO-01", "forms.createButton")
            screen.scrolled("FO-23")
            screen.swipeDown()
            screen.tap("forms.createButton")
            screen.shot("FO-03", "formsPro.seePlans")
        }
        walk(Self.home + ["-uiPlan", "active"]) { screen in
            screen.settings("more.formsRow")
            screen.shot("FO-02", "forms.createButton")
            screen.tap("forms.createButton")
            screen.shot("FO-04", "formsNew.blank")
            screen.tap("formsNew.blank")
            screen.shot("FO-05", "formBuilder.titleField")
        }
        walk(Self.more + ["-uiRoute", "formTemplates"]) { screen in
            screen.shot("FO-11", "formTemplates.version", timeout: 20)
            screen.scrolled("FO-27")
            screen.peek("FO-28", "formTemplates.monthsMenu")
        }
    }

    func walkFormBuilder() {
        walk(Self.home + ["-uiPlan", "active"]) { screen in
            screen.settings("more.formsRow")
            screen.tap(prefix: "forms.template.")
            screen.shot("FO-06", "formBuilder.titleField")
            screen.tap("formBuilder.question.1")
            screen.shot("FO-07", "formQuestion.textField")
            screen.peek("FO-24", "formQuestion.kind")
            screen.strayed()
            screen.scrolled("FO-25")
            screen.tap("formQuestion.close")
            _ = screen.app.buttons["formQuestion.close"].waitToVanish(timeout: 5)
            let indicator = screen.app.button(withPrefix: "formBuilder.indicator.")
            if screen.app.scrollUntilExists(indicator, limit: 10) {
                screen.app.scrollAboveBottomBar(indicator)
                screen.shot("FO-08", indicator, named: "points")
                screen.tap(indicator, named: "points")
                screen.shot("FO-09", "formIndicator.nameField")
                screen.scrolled("FO-26")
                screen.tap("formIndicator.close")
                _ = screen.app.buttons["formIndicator.close"].waitToVanish(timeout: 5)
            } else {
                screen.miss("FO-08 and FO-09: the template has no points")
            }
            screen.tap("formBuilder.preview")
            screen.shot("FO-10", "formPreview.close")
        }
    }

    func walkFormSend() {
        walkProfile(["-uiInbox", "fixtures"]) { screen in
            openSend(screen)
            screen.shot("FO-12", "formSend.choice.health")
            screen.tap("formSend.createLinkButton")
            screen.shot("FO-13", "formLink.status", timeout: 15)
            screen.tap("formLink.copyButton")
            screen.shot("FO-14", "formLink.step.shared")
            screen.tap("formLink.cancelButton")
            screen.shot("FO-15", "formLink.cancelConfirmButton")
            screen.tap("formLink.cancelConfirmButton")
            _ = screen.app.buttons["formLink.cancelConfirmButton"].waitToVanish(timeout: 6)
            screen.shot("FO-29", "formSend.createLinkButton")
        }
        walkProfile { screen in
            openSend(screen)
            screen.tap("formSend.createLinkButton")
            screen.shot("FO-16", "formSend.error")
        }
    }

    func walkFormReview() {
        walkProfile(["-uiFormAnswers"]) { screen in
            screen.shot("FO-17", "clientRecord.news")
            screen.tap("clientRecord.news")
            screen.shot("FO-18", "formReview.header")
            screen.shot("FO-19", bringing: "formReview.compare.previous")
            screen.shot("FO-20", bringing: "formReview.answers")
            screen.tap("formReview.decision.updateField")
            screen.shot("FO-21", "formReview.decision.updateField")
            screen.strayed()
            let choose = screen.app.buttons["formReview.chooseField"].firstMatch
            screen.app.bringIntoView(choose, clearOf: screen.app.buttons["formReview.finish"])
            screen.shot("FO-31", choose, named: "formReview.chooseField")
            screen.tap(choose, named: "formReview.chooseField")
            screen.shot("FO-22", "changeConfirm.close")
        }
        walkProfile(["-uiFormAnswers"]) { screen in
            screen.tap("clientRecord.news")
            screen.waits("formReview.header")
            screen.tap("formReview.finish")
            screen.shot("FO-30", screen.app.navigationBars.element(boundBy: 0), named: "after the review")
        }
    }

    // MARK: - Steps

    private func openSend(_ screen: PrototypeWalk) {
        guard screen.tap("clientRecord.menu") else { return }
        screen.tap("clientRecord.menu.sendForm")
        screen.waits("formSend.choose")
    }
}
