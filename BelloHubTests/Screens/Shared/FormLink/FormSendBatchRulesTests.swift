//
//  FormSendBatchRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormSendBatchRules (F8a, D250)")
struct FormSendBatchRulesTests {
    private let zone = "Europe/Lisbon"
    private var now: Date { TestClock.date("2026-12-10 10:00", zone: zone) }

    private func consentForm(_ id: Int) -> CustomForm {
        CustomForm(
            formID: makeID(id), version: 1, title: "Consent \(id)", createdAt: formsNow, usedAt: formsNow,
            kind: .consent, consent: FormConsentText(text: "Words \(id).", asksSelfie: false)
        )
    }

    private func choice(_ form: CustomForm, needsPro: Bool = false) -> FormSendChoice {
        FormSendChoice(
            target: .custom(formID: form.formID, version: form.version), title: form.title, questionCount: 0,
            needsPro: needsPro, isConsent: true
        )
    }

    private let health = FormSendChoice(target: .health(version: 1), title: nil, questionCount: 8, needsPro: false)

    private func care(
        suggesting form: CustomForm?, versions: [CustomForm], answered: String? = nil
    ) -> BeforeVisitCare {
        BeforeVisitCare.make(
            BeforeVisitCare.Input(
                service: Service(name: "Peel", durationMinutes: 60, suggestedConsentID: form?.formID),
                versions: versions, records: [], healthAnsweredAt: answered.map { TestClock.date($0, zone: zone) },
                reviewMonths: HealthFormTemplateRules.defaultReviewMonths
            ), now: now, calendar: TestClock.calendar(zone)
        )
    }

    private func batch(
        _ context: FormSendContext = .record, _ purpose: FormSendPurpose = .forms, link: UUID? = nil,
        form: UUID? = nil, health: Bool = false
    ) -> Bool {
        FormSendBatchRules.isBatch(context: context, purpose: purpose, linkID: link, formID: form, healthChosen: health)
    }

    @Test("Only the record's own Send or Ask for a signature, with nothing chosen beforehand, sends several")
    func batchOnlyFromRecord() {
        #expect(batch())
        #expect(!batch(.forms))
        #expect(batch(.record, .signature), "Ask for a signature is the same sheet, her consents only (#5)")
        #expect(!batch(link: UUID()))
        #expect(!batch(form: UUID()))
        #expect(!batch(health: true))
    }

    @Test("The health form when due and the service's unsigned consent start ticked; never one that needs Pro")
    func ticks() {
        let peel = consentForm(901)
        let other = consentForm(902)
        let choices = [health, choice(peel), choice(other)]
        let due = care(suggesting: peel, versions: [peel, other])
        #expect(FormSendBatchRules.ticked(choices, care: due) == [health.id, choice(peel).id])
        let current = care(suggesting: peel, versions: [peel, other], answered: "2026-11-01 10:00")
        #expect(FormSendBatchRules.ticked(choices, care: current) == [choice(peel).id])
        #expect(FormSendBatchRules.ticked([health, choice(peel, needsPro: true)], care: current).isEmpty)
        #expect(FormSendBatchRules.isSuggested(choice(peel), care: current))
        #expect(!FormSendBatchRules.isSuggested(choice(other), care: current))
        #expect(!FormSendBatchRules.isSuggested(health, care: current))
    }

    @Test("The ticked ones show first; Other opens the rest; with nothing ticked every choice shows")
    func shownAndOther() {
        let peel = consentForm(901)
        let other = consentForm(902)
        let choices = [health, choice(peel), choice(other)]
        let ticked: Set<String> = [choice(other).id]
        #expect(FormSendBatchRules.shown(choices, ticked: ticked, showsEvery: false).map(\.id) == [choice(other).id])
        #expect(FormSendBatchRules.offersOther(choices, ticked: ticked, showsEvery: false))
        let all = FormSendBatchRules.shown(choices, ticked: ticked, showsEvery: true).map(\.id)
        #expect(all == [choice(other).id, health.id, choice(peel).id])
        #expect(!FormSendBatchRules.offersOther(choices, ticked: ticked, showsEvery: true))
        #expect(FormSendBatchRules.shown(choices, ticked: [], showsEvery: false).count == 3)
        #expect(FormSendBatchRules.sending(choices, ticked: [choice(other).id, health.id]).map(\.id)
                == [health.id, choice(other).id])
    }
}
