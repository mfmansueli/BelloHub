//
//  VisitReactionIncidentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitReactionIncident")
struct VisitReactionIncidentTests {
    private let stamp = VisitReactionIncident.Stamp(id: UUID(), now: TestClock.now)

    private func make(
        result: RecordResult?, severity: IncidentSeverity?, words: String = "", followsUp: Bool = true
    ) -> Incident? {
        var draft = TreatmentDraft()
        draft.result = result
        draft.set(words, for: TreatmentFormField.reactionKey)
        var extras = VisitFormExtras()
        extras.severity = severity
        extras.followsUp = followsUp
        let record = TreatmentRecord(
            clientID: UUID(), serviceName: "Peel", createdAt: TestClock.now, performedAt: TestClock.days(-1)
        )
        return VisitReactionIncident.make(
            extras: extras, draft: draft, fallback: "Reaction", record: record, stamp: stamp
        )
    }

    @Test("A reaction with a severity becomes the visit's incident, on the day of the visit")
    func made() throws {
        let incident = try #require(make(result: .reaction, severity: .mild, words: " Redness ", followsUp: false))
        #expect(incident.severity == .mild)
        #expect(incident.symptoms == "Redness")
        #expect(incident.occurredAt == TestClock.days(-1))
        #expect(!incident.needsFollowUp)
        #expect(incident.recordID != nil)
    }

    @Test("With no words it says only what the result says")
    func fallback() {
        #expect(make(result: .reaction, severity: .severe)?.symptoms == "Reaction")
    }

    @Test("No severity, or another result, makes none")
    func none() {
        #expect(make(result: .reaction, severity: nil) == nil)
        #expect(make(result: .good, severity: .mild) == nil)
    }
}
