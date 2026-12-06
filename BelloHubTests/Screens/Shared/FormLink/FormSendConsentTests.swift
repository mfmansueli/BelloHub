//
//  FormSendConsentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 G and H2.2: "Ask for a signature" lists her consents, and a link goes to the client's next visit.
@Suite("FormSend consents and visits")
struct FormSendConsentTests {
    @Test("Ask for a signature lists only her consents with words; Send form never lists a consent")
    func choices() {
        let consent = makeConsentForm()
        let empty = ConsentEditorRules.blank(now: formsNow, rule: .off)
        let forms = [makeSkinForm(), consent, empty]
        let signature = FormSendChoices.make(
            health: nil, forms: forms, access: FormsAccess(hasPro: true), purpose: .signature
        )
        #expect(signature.map(\.target) == [FormLinkTarget(consent)])
        #expect(signature.first?.isConsent == true && signature.first?.asksSelfie == true)
        let send = FormSendChoices.make(health: nil, forms: forms, access: FormsAccess(hasPro: true))
        #expect(!send.contains { $0.isConsent || $0.target.formID == consent.formID })
        let withoutPro = FormSendChoices.make(
            health: nil, forms: forms, access: FormsAccess(hasPro: false), purpose: .signature
        )
        #expect(withoutPro.first?.needsPro == true, "consents by link are Pro, like her forms (Q5)")
    }

    @Test("The next visit still to come is chosen; past, cancelled and done visits are not offered")
    func visits() {
        let client = makeID(500)
        let next = makeAppointment(clientID: client, daysFromNow: 2, status: .confirmed)
        let later = makeAppointment(clientID: client, daysFromNow: 9, status: .booked)
        let past = makeAppointment(clientID: client, daysFromNow: -3, status: .completed)
        let cancelled = makeAppointment(clientID: client, daysFromNow: 1, status: .cancelled)
        let upcoming = FormSendVisits.upcoming([later, past, cancelled, next], now: TestClock.now)
        #expect(upcoming.map(\.id) == [next.id, later.id])
        #expect(FormSendVisits.preselected(upcoming)?.id == next.id)
        let visit = FormSendVisits.visit(next, timeZoneID: "America/Sao_Paulo")
        #expect(visit?.appointmentID == next.id && visit?.startsAt == next.startsAt)
        #expect(visit?.timeZoneID == "America/Sao_Paulo")
        #expect(FormSendVisits.visit(nil, timeZoneID: "UTC") == nil)
    }

    @Test("A consent link still open waits for Before you start; answered or ended ones do not")
    func waitingLinks() {
        let open = makeConsentLink()
        var answered = makeConsentLink()
        answered.answeredAt = formsNow
        let form = makeFormLink(clientID: makeID(500))
        let waiting = FormLinkRules.consentLinksWaiting(for: makeID(500), among: [open, answered, form], now: formsNow)
        #expect(waiting == [open.createdAt])
    }

    @Test("A photo the client sent lands in the visit's record when it has one")
    func photoVisit() {
        let appointment = makeAppointment(clientID: makeID(500), daysFromNow: 0, status: .confirmed)
        let visit = FormLinkVisit(appointment, timeZoneID: "UTC")
        let record = TreatmentRecord(
            clientID: makeID(500), appointmentID: appointment.id, serviceName: "Glow Facial", createdAt: TestClock.now
        )
        #expect(visit.recordID(among: [record]) == record.id)
        #expect(visit.recordID(among: []) == nil)
    }

    @Test("A link keeps its visit and kind, and a link stored before them still reads")
    func linkCoding() throws {
        var link = makeConsentLink()
        link.visit = FormLinkVisit(appointmentID: makeID(9), startsAt: formsNow, timeZoneID: "Europe/Lisbon")
        let back = try JSONDecoder().decode(FormLink.self, from: JSONEncoder().encode(link))
        #expect(back == link && back.isConsent)
        var object = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(makeFormLink())) as? [String: Any]
        )
        object.removeValue(forKey: "visit")
        object.removeValue(forKey: "formKind")
        let old = try JSONDecoder().decode(FormLink.self, from: JSONSerialization.data(withJSONObject: object))
        #expect(old.visit == nil && !old.isConsent)
    }
}
