//
//  BeforeVisitCareTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BeforeVisitCare (P8, F13, F15a, F15b)")
struct BeforeVisitCareTests {
    private let zone = "Europe/Lisbon"
    private var now: Date { TestClock.date("2026-12-10 10:00", zone: zone) }
    private var calendar: Calendar { TestClock.calendar(zone) }
    private let clientID = makeID(500)

    private func consent(_ id: Int, version: Int = 1, asksAgain: Bool = false, archived: Bool = false) -> CustomForm {
        var form = CustomForm(
            formID: makeID(id), version: version, title: "Consent \(id)", createdAt: formsNow, usedAt: formsNow,
            kind: .consent, consent: FormConsentText(text: "Words \(id) v\(version).", asksSelfie: false)
        )
        form.consent?.asksSignedAgain = asksAgain
        if archived { form.archivedAt = formsNow }
        return form
    }

    private func signed(_ form: CustomForm, version: Int, on day: String = "2026-03-02 15:00") -> ConsentRecord {
        let date = TestClock.date(day, zone: zone)
        return ConsentRecord(
            id: UUID(), clientID: clientID, kind: .treatment, isSigned: true, signedAt: date, createdAt: date,
            label: form.title, source: .link, consentFormID: form.formID, textVersion: version
        )
    }

    private func care(
        suggesting suggested: CustomForm? = nil, versions: [CustomForm], records: [ConsentRecord] = [],
        answered: String? = nil, months: Int = HealthFormTemplateRules.defaultReviewMonths
    ) -> BeforeVisitCare {
        let service = Service(name: "Skin cleansing", durationMinutes: 60, suggestedConsentID: suggested?.formID)
        return BeforeVisitCare.make(
            BeforeVisitCare.Input(
                service: service, versions: versions, records: records,
                healthAnsweredAt: answered.map { TestClock.date($0, zone: zone) }, reviewMonths: months
            ), now: now, calendar: calendar
        )
    }

    @Test("The service's consent comes first, signed or not; others show only while not signed")
    func suggestedFirst() {
        let peel = consent(801)
        let cleansing = consent(802)
        let laser = consent(803)
        let result = care(
            suggesting: cleansing, versions: [peel, cleansing, laser],
            records: [signed(cleansing, version: 1), signed(laser, version: 1)]
        )
        #expect(result.consents.map(\.form.formID) == [cleansing.formID, peel.formID])
        #expect(result.consents.first?.isSuggested == true)
        #expect(result.consents.first?.state == .signed(signedAt: TestClock.date("2026-03-02 15:00", zone: zone)))
        #expect(result.actionable.map(\.form.formID) == [peel.formID])
    }

    @Test("A signed paper tied to her consent (A21b) counts as signed, like a signature by link or here")
    func paperTiedToConsent() {
        let cleansing = consent(802)
        var draft = ConsentRecordDraft(signedAt: TestClock.date("2026-03-02 15:00", zone: zone))
        ConsentRecordRules.choose(cleansing, in: &draft, consents: [cleansing])
        let paper = ConsentRecordRules.record(
            from: draft, clientID: clientID, id: UUID(), createdAt: now, now: now
        )
        #expect(paper.source == .paper && paper.consentFormID == cleansing.formID && paper.textVersion == 1)
        let result = care(suggesting: cleansing, versions: [cleansing], records: [paper])
        #expect(result.consents.first?.state == .signed(signedAt: TestClock.date("2026-03-02 15:00", zone: zone)))
        #expect(result.actionable.isEmpty)
    }

    @Test("A later version that asks again makes New version; one that does not keeps it signed (F15b)")
    func newVersion() {
        let first = consent(802, version: 1)
        let quiet = consent(802, version: 2)
        let asking = consent(802, version: 3, asksAgain: true)
        let record = signed(first, version: 1)
        let date = TestClock.date("2026-03-02 15:00", zone: zone)
        #expect(care(suggesting: quiet, versions: [first, quiet], records: [record]).consents.first?.state
                == .signed(signedAt: date))
        let asked = care(suggesting: asking, versions: [first, quiet, asking], records: [record])
        #expect(asked.consents.first?.state == .newVersion(signedVersion: 1, signedAt: date))
        #expect(asked.consents.first?.form.version == 3)
        #expect(asked.actionable.count == 1)
    }

    @Test("An archived consent is never suggested, nor listed; a signature not marked signed does not count")
    func archivedAndNoted() {
        let archived = consent(804, archived: true)
        #expect(care(suggesting: archived, versions: [archived]).consents.isEmpty)
        let open = consent(805)
        var noted = signed(open, version: 1)
        noted.isSigned = false
        #expect(care(versions: [open], records: [noted]).consents.first?.state == .unsigned)
    }

    @Test("Health form: none, current, then an update past 6 months; her own length wins (D246)")
    func health() {
        #expect(care(versions: []).health == .missing)
        let recent = TestClock.date("2026-08-01 10:00", zone: zone)
        #expect(care(versions: [], answered: "2026-08-01 10:00").health == .current(answeredAt: recent))
        let old = TestClock.date("2026-04-01 10:00", zone: zone)
        #expect(care(versions: [], answered: "2026-04-01 10:00").health == .update(answeredAt: old))
        #expect(care(versions: [], answered: "2026-04-01 10:00", months: 12).health == .current(answeredAt: old))
        #expect(!BeforeVisitCare.Health.current(answeredAt: old).needsAction)
        #expect(BeforeVisitCare.Health.missing.needsAction)
    }

    @Test("The update rule: exactly 6 months later is due, a second before is not (injected now)")
    func updateBoundary() {
        let answered = TestClock.date("2026-06-10 10:00", zone: zone)
        #expect(HealthFormTemplateRules.defaultReviewMonths == 6)
        #expect(HealthFormTemplateRules.suggestsUpdate(signedAt: answered, now: now, calendar: calendar))
        #expect(!HealthFormTemplateRules.suggestsUpdate(
            signedAt: answered, now: now.addingTimeInterval(-1), calendar: calendar
        ))
        #expect(!HealthFormTemplateRules.suggestsUpdate(signedAt: nil, now: now, calendar: calendar))
    }
}
