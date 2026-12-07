//
//  BookingConsentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// G7 (D200): the consent her booking page asks for after the health form: which one is published, how the page's
/// signature reads, and the record it becomes.
@Suite("Booking consent (G7)")
struct BookingConsentTests {
    private func template(consentOn: Bool) -> RecordTemplate {
        RecordTemplate(
            fields: [], intake: [IntakeSetting(profession: .esthetician, item: .consentForm, isOn: consentOn)],
            updatedAt: formsNow
        )
    }

    private func consent(_ id: Int, version: Int = 1, updated: TimeInterval, text: String = "I agree.") -> CustomForm {
        CustomForm(
            formID: makeID(id), version: version, title: "Consent \(id)", createdAt: formsNow,
            updatedAt: formsNow.addingTimeInterval(updated), kind: .consent,
            consent: FormConsentText(text: text, asksSelfie: false)
        )
    }

    @Test("Only when her intake asks for a consent: the current version of the one she changed last, not archived")
    func choice() {
        let older = consent(1, updated: 10)
        let newer = consent(2, updated: 20)
        let forms = [older, newer, consent(2, version: 2, updated: 30, text: "I agree, version 2.")]
        let chosen = BookingConsentChoice.consent(
            template: template(consentOn: true), professions: [.esthetician], forms: forms
        )
        #expect(chosen?.consentID == makeID(2) && chosen?.version == 2 && chosen?.text == "I agree, version 2.")
        #expect(BookingConsentChoice.consent(
            template: template(consentOn: false), professions: [.esthetician], forms: forms
        ) == nil)
        #expect(BookingConsentChoice.consent(template: nil, professions: [.esthetician], forms: forms) == nil)
        var archived = consent(3, updated: 99)
        archived.archivedAt = formsNow
        let withArchived = BookingConsentChoice.consent(
            template: template(consentOn: true), professions: [.esthetician], forms: [older, archived]
        )
        #expect(withArchived?.consentID == makeID(1))
        #expect(BookingConsentChoice.consent(
            template: template(consentOn: true), professions: [.esthetician], forms: [consent(4, updated: 1, text: "")]
        ) == nil, "Bello Hub writes no consent text: none with words, none published")
    }

    @Test("The page's signature for a booking reads with the booking id; a bad link id is never read as a booking")
    func payloadOrigin() throws {
        let form = makeConsentForm()
        let booking = try makeSignaturePayload(form: form, changes: ["linkId": NSNull(), "bookingId": "bk-1"])
        #expect(booking.origin == .booking("bk-1") && booking.linkID == nil)
        let link = try makeSignaturePayload(form: form)
        #expect(link.linkID == makeConsentLink(form: form).id)
        var json = makeSignatureJSON(form: form)
        json["linkId"] = "not-a-uuid"
        json["bookingId"] = "bk-1"
        #expect(throws: ConsentSignaturePayload.Failure.badIDs) {
            try ConsentSignaturePayload.decode(JSONSerialization.data(withJSONObject: json))
        }
        json["linkId"] = nil
        json["bookingId"] = "  "
        #expect(throws: ConsentSignaturePayload.Failure.badIDs) {
            try ConsentSignaturePayload.decode(JSONSerialization.data(withJSONObject: json))
        }
    }

    @Test("A booking's signature becomes a signed record of the visit's client, only for the words of that version")
    func filing() throws {
        let form = makeConsentForm()
        var json = makeSignatureJSON(form: form)
        json["linkId"] = nil
        json["bookingId"] = "bk-1"
        let payload = try ConsentSignaturePayload.decode(JSONSerialization.data(withJSONObject: json))
        let record = try ConsentLinkFiling.record(
            fromBooking: payload, id: makeID(900), clientID: makeID(500), form: form, receivedAt: formsNow
        )
        #expect(record.id == makeID(900) && record.clientID == makeID(500) && record.isSigned)
        #expect(record.label == form.title && record.textVersion == form.version && record.signedName == "Marina Costa")
        let changed = makeConsentForm(text: "Other words.")
        #expect(throws: ConsentLinkFiling.Refusal.textChanged) {
            try ConsentLinkFiling.record(
                fromBooking: payload, id: makeID(900), clientID: makeID(500), form: changed, receivedAt: formsNow
            )
        }
    }

    @Test("The page is published with her consent beside the health form, and the server's schema takes it")
    func published() throws {
        var inputs = makePublishInputs()
        let catalog = makeHealthCatalog()
        inputs.healthForm = HealthFormPublication(
            template: HealthFormTemplate(
                version: 2, questionKeys: ["allergies"], reviewEveryMonths: 12, createdAt: formsNow
            ),
            catalogs: [.en: catalog, .ptBR: catalog], noneLabels: [:]
        )
        let form = makeConsentForm()
        inputs.bookingConsent = PublicConsent(form)
        let body = try CallableJSON.encoder.encode(PublishPayloads.profile(inputs, now: formsNow))
        for problem in try ServerContract.violations(of: body, for: "publishProfile") {
            Issue.record(Comment(rawValue: problem))
        }
        let request = PublishPayloads.profile(inputs, now: formsNow)
        #expect(request.profile.intake?.consent == PublicConsent(form))
        inputs.healthForm = nil
        #expect(PublishPayloads.profile(inputs, now: formsNow).profile.intake == nil, "no consent without the form")
    }
}
