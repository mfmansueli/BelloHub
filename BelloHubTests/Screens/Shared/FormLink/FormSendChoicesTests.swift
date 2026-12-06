//
//  FormSendChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormSendChoices")
struct FormSendChoicesTests {
    private func form(_ id: Int, title: String, archivedAt: Date? = nil, questions: Int = 1) -> CustomForm {
        var form = CustomForm(
            formID: makeID(id), title: title, questions: (0..<questions).map { makeQuestion(1000 + $0) },
            createdAt: formsNow
        )
        form.archivedAt = archivedAt
        return form
    }

    @Test("Archived forms and forms with no question are not offered; the one just made comes first")
    func list() {
        let forms = [
            form(1, title: "A"), form(2, title: "Empty", questions: 0),
            form(3, title: "Old", archivedAt: formsNow), form(4, title: "New")
        ]
        let choices = FormSendChoices.make(
            health: nil, forms: forms, access: FormsAccess(hasPro: true), newFormID: makeID(4)
        )
        #expect(choices.map(\.title) == ["New", "A"])
        #expect(choices.map(\.isNew) == [true, false])
    }

    @Test("The form she had chosen stays chosen; else her first one she can send")
    func preselected() {
        let forms = [form(1, title: "A"), form(4, title: "B")]
        let choices = FormSendChoices.make(health: nil, forms: forms, access: FormsAccess(hasPro: true))
        #expect(FormSendChoices.preselected(in: choices, preferredID: makeID(4).uuidString)?.title == "B")
        #expect(FormSendChoices.preselected(in: choices, preferredID: nil)?.title == "A")
        #expect(FormSendChoices.preselected(in: [], preferredID: nil) == nil)
    }

    @Test("The last clients she saw: each once, the latest first, five at most, never a visit ahead or missed")
    func recents() {
        let ids = (0..<7).map { makeID(600 + $0) }
        var visits = ids.enumerated().map { makeAppointment(clientID: $1, daysFromNow: -1 - $0) }
        visits.append(makeAppointment(clientID: ids[6], daysFromNow: 2, status: .booked))
        visits.append(makeAppointment(clientID: makeID(700), daysFromNow: -1, status: .noShow))
        visits.append(makeAppointment(clientID: makeID(701), daysFromNow: -1, status: .cancelled))
        visits.append(makeAppointment(clientID: ids[0], daysFromNow: -40))
        let recents = FormSendRecents.entries(visits, now: TestClock.now)
        #expect(recents.map(\.clientID) == Array(ids.prefix(5)))
    }

    @Test("Recently sent: the forms sent most recently first, at most three, the health form included; the rest in order")
    func recent() {
        let forms = (1...5).map { form($0, title: "F\($0)") }
        let day: TimeInterval = 86_400
        let links = [
            makeFormLink(target: .custom(formID: makeID(2), version: 1), createdAt: formsNow - 3 * day),
            makeFormLink(target: .custom(formID: makeID(2), version: 1), createdAt: formsNow - day),
            makeFormLink(target: .custom(formID: makeID(4), version: 1), createdAt: formsNow - 2 * day),
            makeFormLink(target: .health(version: 1), createdAt: formsNow - 4 * day),
            makeFormLink(target: .custom(formID: makeID(5), version: 1), createdAt: formsNow - 5 * day)
        ]
        let lastSent = FormSendChoices.lastSent(links)
        #expect(lastSent[makeID(2).uuidString] == formsNow - day)
        let choices = FormSendChoices.make(
            health: nil, forms: forms, access: FormsAccess(hasPro: true), lastSent: lastSent
        )
        #expect(FormSendChoices.recent(choices).map(\.title) == ["F2", "F4", "F5"])
        #expect(FormSendChoices.others(choices).map(\.title) == ["F1", "F3"])
    }

    @Test("Nothing sent yet, or a link never confirmed, leaves Recently sent empty; the form just made stays first")
    func noRecent() {
        var pending = makeFormLink(target: .custom(formID: makeID(1), version: 1))
        pending.pendingSince = formsNow
        #expect(FormSendChoices.lastSent([pending]).isEmpty)
        let forms = [form(1, title: "A"), form(2, title: "New")]
        let choices = FormSendChoices.make(
            health: nil, forms: forms, access: FormsAccess(hasPro: true), newFormID: makeID(2),
            lastSent: [makeID(2).uuidString: formsNow]
        )
        #expect(FormSendChoices.recent(choices).isEmpty)
        #expect(FormSendChoices.others(choices).map(\.title) == ["New", "A"])
    }
}
