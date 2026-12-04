//
//  PrototypeShotsUITests+FormSending.swift
//  BelloHubUITests
//

import XCTest

/// FO: sending one of her forms, from its page and from a record, and the forms without the plan.
extension PrototypeShotsUITests {
    func walkFormSendFromPage() {
        walkFormPage { screen in
            screen.tap("formPage.send")
            screen.shot("FO-60", "clientPicker.list")
            pickClient("Marina Costa", screen)
            screen.shot("FO-61", "formSend.chosenForm")
            screen.app.createFormLink()
            screen.shot("FO-62", "formLink.status", timeout: 15)
            screen.strayed()
            screen.tap("formSend.closeButton")
            _ = screen.app.element("formLink.status").waitToVanish(timeout: 5)
            screen.tap("formPage.send")
            screen.waits("clientPicker.list")
            screen.strayed()
            pickClient("Carla Souza", screen)
            screen.shot("FO-63", "formLink.reusedNotice")
        }
        for (code, failure) in [("FO-85", "offline"), ("FO-64", "notPublished")] {
            walkFormPage(["-uiFormFailure", failure]) { screen in
                screen.tap("formPage.send")
                pickClient("Marina Costa", screen)
                screen.tap("formSend.createLinkButton")
                screen.shot(code, "formSend.error")
            }
        }
    }

    func walkFormSendFromRecord() {
        walkForms { screen in
            guard openPerson("Marina Costa", screen), screen.tap("clientRecord.menu") else { return }
            screen.tap("clientRecord.menu.sendForm")
            screen.shot("FO-86", "formSend.choose")
            screen.tap("formSend.createForm")
            screen.shot("FO-87", "formsNew.blank")
            screen.tap("formsNew.blank")
            screen.type("Preparo da pele", "formBuilder.titleField")
            screen.app.dismissKeyboard()
            screen.tap("formBuilder.addQuestion")
            screen.type("Como está sua pele hoje?", "formQuestion.textField")
            screen.type("Calma", "formQuestion.answer.1")
            screen.type("Repuxando", "formQuestion.answer.2")
            screen.tap("formQuestion.save")
            _ = screen.app.buttons["formQuestion.save"].waitToVanish(timeout: 5)
            screen.app.scrollToTop(limit: 3)
            screen.strayed()
            screen.shot("FO-65", "formBuilder.returns")
            screen.tap("formBuilder.save")
            _ = screen.app.element("formBuilder.titleField").waitToVanish(timeout: 5)
            screen.shot("FO-66", "formSend.createLinkButton")
        }
    }

    func walkFormsWithoutPro() {
        walkForms(plan: "none") { screen in
            guard openForms(screen) else { return }
            screen.shot("FO-75", "forms.ended")
            guard openFormPage(screen) else { return }
            screen.shot("FO-76", "formPage.sendLocked")
        }
        walkForms(plan: "none") { screen in
            guard openPerson("Marina Costa", screen), screen.tap("clientRecord.menu") else { return }
            screen.tap("clientRecord.menu.sendForm")
            screen.shot("FO-77", "formSend.choose")
            screen.tap(prefix: "formSend.choice.B0A2D500")
            screen.tap("plan.buyButton", timeout: 15)
            screen.tap("plan.welcome.continueButton", timeout: 10)
            _ = screen.app.buttons["plan.buyButton"].waitToVanish(timeout: 10)
            screen.shot("FO-78", "formSend.createLinkButton")
        }
    }
}
