//
//  TreatmentFlowCareTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// P8 (F13, F14, F15a, F15b): "Before you start" in Register visit reads the service's consent, her consents and the
/// health form; "What now" plans the follow-up photos.
@Suite("TreatmentFlowViewModel: before and after the visit (P8)")
@MainActor
struct TreatmentFlowCareTests {
    private let consentID = makeID(820)

    private func consent(version: Int = 1, asksAgain: Bool = false) -> CustomForm {
        var form = CustomForm(
            formID: consentID, version: version, title: "Peel consent", createdAt: formsNow, usedAt: formsNow,
            kind: .consent, consent: FormConsentText(text: "I agree, v\(version).", asksSelfie: false)
        )
        form.consent?.asksSignedAgain = asksAgain
        return form
    }

    private var photoForm: CustomForm {
        CustomForm(
            formID: makeID(821), version: 1, title: "Skin check",
            questions: [makeQuestion(1, .photoRequest, text: "Front and profiles")], createdAt: formsNow
        )
    }

    private func world(
        forms: [CustomForm], healthDaysAgo: Int? = nil, signed: Int? = nil
    ) async throws -> TreatmentFlowWorld {
        let service = Service(name: "Peel", durationMinutes: 60, suggestedConsentID: consentID)
        let seed: (any ClientRecordRepository, Client) async throws -> Void = { repository, client in
            try await repository.save(service)
            for form in forms { try await repository.save(form) }
            if let healthDaysAgo {
                try await repository.save(HealthForm(
                    id: makeID(830), clientID: client.id, formVersion: 1, filledBy: .client, isForMinor: false,
                    signedAt: TestClock.days(-healthDaysAgo), importedFromItemID: nil, answers: [:], minorName: nil
                ))
            }
            if let signed {
                try await repository.save(ConsentRecord(
                    id: makeID(831), clientID: client.id, kind: .treatment, isSigned: true,
                    signedAt: TestClock.days(-90), createdAt: TestClock.days(-90), label: "Peel consent",
                    source: .link, consentFormID: consentID, textVersion: signed
                ))
            }
        }
        return try await TreatmentFlowWorld.make(
            request: { TreatmentFlowRequest(clientID: $0, serviceID: service.id) }, seed: seed
        )
    }

    @Test("The service's consent comes first and asks for a signature; signed here, it leaves the card")
    func suggestedConsent() async throws {
        let world = try await world(forms: [consent()])
        let first = try #require(world.model.care.actionable.first)
        #expect(first.isSuggested && first.state == .unsigned && first.form.formID == consentID)

        try await world.repository.save(ConsentRecord(
            id: UUID(), clientID: world.client.id, kind: .treatment, isSigned: true, signedAt: TestClock.now,
            createdAt: TestClock.now, label: "Peel consent", source: .inPerson, consentFormID: consentID,
            textVersion: 1
        ))
        await world.model.reloadConsents()
        #expect(world.model.care.actionable.isEmpty)
        #expect(world.model.care.consents.first?.state == .signed(signedAt: TestClock.now))
    }

    @Test("Signed in an older version that asks again: New version (F15b)")
    func newVersion() async throws {
        let world = try await world(forms: [consent(), consent(version: 2, asksAgain: true)], signed: 1)
        #expect(world.model.care.actionable.first?.state
                == .newVersion(signedVersion: 1, signedAt: TestClock.days(-90)))
        #expect(world.model.care.actionable.first?.form.version == 2)
    }

    @Test("Health form: none, current, then an update after 6 months (F15a)")
    func health() async throws {
        #expect(try await world(forms: []).model.care.health == .missing)
        #expect(try await world(forms: [], healthDaysAgo: 60).model.care.health
                == .current(answeredAt: TestClock.days(-60)))
        #expect(try await world(forms: [], healthDaysAgo: 240).model.care.health
                == .update(answeredAt: TestClock.days(-240)))
    }

    @Test("After the visit: follow-up photos are offered with her photo form and planned for To send (F14)")
    func followUpPhotos() async throws {
        let world = try await world(forms: [photoForm])
        #expect(world.model.photoForm?.formID == photoForm.formID)
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        let steps = world.model.savedSteps(canRemind: false)
        #expect(steps.contains(.followUpPhotos))

        let queue = SendQueueService(vault: VaultService(repository: world.repository), now: { TestClock.now })
        queue.start(userID: "u1")
        world.model.planFollowUpPhotos(days: 7, in: queue)
        let plan = try #require(queue.photoPlans.first)
        #expect(plan.formID == photoForm.formID && plan.clientID == world.client.id)
        #expect(plan.dueDay == world.model.photosDueDay(days: 7))
        #expect(world.model.savedProgress.done.contains(.followUpPhotos))
    }

    @Test("Without a form that asks for photos the step is not offered")
    func noPhotoForm() async throws {
        let world = try await world(forms: [consent()])
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(world.model.photoForm == nil)
        #expect(!world.model.savedSteps(canRemind: false).contains(.followUpPhotos))
    }
}
