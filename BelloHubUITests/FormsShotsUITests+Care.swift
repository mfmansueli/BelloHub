//
//  FormsShotsUITests+Care.swift
//  BelloHubUITests
//

import XCTest

/// Care moments (F13, F14, F15a, F18), Alerts (F12, F16, A28), the new client's next step (A30) and the send that
/// fails offline (A29b).
extension FormsShotsUITests {
    private static let visit = [
        "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted",
        "-uiClientMode", "-uiCareMoments", "-uiPlan", "active"
    ]

    /// Register visit: "Before you start" with the service's consent and the health form to update (F13, F15a).
    func walkBeforeVisit() {
        walk(Self.visit) { screen in
            guard screen.waits("treatmentFlow.form", timeout: 30) else { return }
            screen.shot(code("F13"), bringing: "visitForm.care")
            screen.shot(code("F15a"), bringing: "visitForm.care.health.updateHere")
        }
    }

    /// "What now" after the visit: aftercare and follow-up photos (F14).
    func walkAfterVisit() {
        walk(Self.visit) { screen in
            guard screen.waits("treatmentFlow.form", timeout: 30) else { return }
            screen.strayed()
            screen.app.takeScriptedVisitPhoto()
            screen.tap("treatmentFlow.form.saveButton")
            screen.shot(code("F14"), "treatmentFlow.saved", timeout: 15)
            screen.shot(code("F14-steps"), bringing: "treatmentFlow.saved.followUpPhotos")
            screen.tap("treatmentFlow.saved.followUpPhotos")
            screen.shot(code("F14-days"), "treatmentFlow.saved.followUpPhotos.7")
        }
    }

    /// The appointment's "Before you start" (F13, the calendar's side).
    func walkAppointmentCare() {
        walk(["-uiSeed", "onboarded", "-uiBoards", "plain", "-uiClientMode", "-uiCareMoments"]) { screen in
            let visit = screen.app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
            guard visit.waitToExist(timeout: 15) || screen.app.scrollUntilExists(visit) else {
                return screen.miss("F13-appointment: no visit on Home")
            }
            screen.app.bringIntoView(visit)
            screen.tap(visit, named: "visit")
            screen.shot(code("F13-appointment"), bringing: "appointment.care")
        }
    }

    /// A service's "Suggested": one consent and the aftercare (F18).
    func walkSuggested() {
        walk(["-uiSeed", "clientWithHealth", "-uiPlan", "active", "-uiClientMode", "-uiCareMoments"]) { screen in
            guard screen.settings("more.servicesRow"), screen.tap(prefix: "services.row.") else { return }
            screen.shot(code("F18"), bringing: "serviceEditor.suggestedConsentMenu")
        }
    }

    /// Alerts' "Answers to review" (F12) and the review it opens (F16, where the push opens too, A27).
    func walkAnswersToReview() {
        walk(["-uiSeed", "clientWithHealth", "-uiRecords", "-uiFormAnswers", "-uiConsentByLink"]) { screen in
            guard screen.tab(3) else { return }
            screen.shot(code("F12"), bringing: "alerts.answers")
            screen.tap("alerts.answers.\(Self.newAnswerID)")
            screen.shot(code("F16"), "formReview.header", timeout: 15)
        }
    }

    /// F16 with a form that scores nothing: the plain answer page.
    func walkUnscoredReview() {
        walk(["-uiSeed", "clientWithHealth", "-uiRecords", "-uiFormAnswersUnscored", "-uiConsentByLink"]) { screen in
            guard screen.tab(3) else { return }
            screen.tap("alerts.answers.\(Self.newAnswerID)")
            screen.shot(code("F16-unscored"), "formReview.header", timeout: 15)
        }
    }

    /// A form not answered for two days waits in To send (A28).
    func walkReminder() {
        walk(["-uiSeed", "onboarded", "-uiTab", "alerts", "-uiSendQueue", "-uiFormReminder"]) { screen in
            screen.shot(code("A28-alerts"), bringing: "alerts.sendQueue")
            guard screen.tap("alerts.sendQueue.seeAll") else { return }
            screen.shot(code("A28"), bringing: "sendQueue.row.formReminder:5E9D0000-0000-4000-8000-000000000300")
        }
    }

    /// A30: after accepting a new client's request, and after saving a new client.
    func walkNewClient() {
        walk(["-uiSeed", "onboarded", "-uiInbox", "fixtures"]) { screen in
            guard screen.tab(3), screen.tap(prefix: "alerts.request.req-ana", timeout: 15),
                  screen.tap("bookingRequest.acceptButton") else { return }
            screen.shot(code("A30"), bringing: "bookingRequest.healthFormNext.send")
        }
        walk(["-uiSeed", "onboarded"]) { screen in
            guard screen.tab(1), screen.tap("clients.addButton") else { return }
            screen.type("Bia Souza", "newClient.nameField")
            screen.type("11981234410", "newClient.phoneField")
            screen.type("11981234410", "newClient.confirmPhoneField")
            screen.tap("newClient.saveButton")
            screen.shot(code("A30-saved"), bringing: "clientProfile.healthFormNext.send")
        }
    }

    /// Sending with no connection (A29b): nothing is lost.
    func walkSendOffline() {
        let day = ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active", "-uiFormBoards", "-uiInbox", "fixtures"]
        walk(day + ["-uiFormFailure", "offline"]) { screen in
            guard openForms(screen), screen.tap("forms.form.\(XCUIApplication.boardFormID)"),
                  screen.tap("formPage.send") else { return }
            let row = screen.app.button(prefix: "clientPicker.client.", containing: "Marina")
            guard row.waitToExist(timeout: 10) else { return screen.miss("A29b: no Marina to choose") }
            screen.tap(row, named: "Marina")
            if screen.app.buttons["formSend.createLinkButton"].waitToExist(timeout: 5) {
                screen.tap("formSend.createLinkButton")
            }
            shot("A29b", any: ["formSend.error", "formSend.failed", "formSend.chatsFailed"], screen, timeout: 15)
        }
    }
}
