//
//  IncidentRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("IncidentRules")
struct IncidentRulesTests {
    private let clientID = UUID()
    private let resolve: (LocalizedStringResource) -> String = { String(describing: $0.key) }

    @Test("Nothing about what happened is chosen for her, so an untouched sheet cannot be saved")
    func nothingPrefilled() {
        let draft = IncidentDraft()
        #expect(draft.symptoms.isEmpty && draft.severity == nil && draft.area == nil && draft.actions.isEmpty)
        #expect(IncidentRules.canSave(draft) == false)
    }

    @Test("A symptom and the severity she chose make a note that can be saved")
    func needsASymptomAndASeverity() {
        var draft = IncidentDraft()
        draft.severity = .mild
        #expect(IncidentRules.canSave(draft) == false)
        draft.symptoms = [.redness]
        #expect(IncidentRules.canSave(draft))
        draft.severity = nil
        #expect(IncidentRules.canSave(draft) == false)
    }

    @Test("The next thing to choose is what happened, then how strong it was, then nothing")
    func next() {
        var draft = IncidentDraft()
        #expect(IncidentRules.next(draft) == .symptoms)
        draft.severity = .mild
        #expect(IncidentRules.next(draft) == .symptoms)
        draft.symptoms = [.redness]
        #expect(IncidentRules.next(draft) == nil)
        draft.severity = nil
        #expect(IncidentRules.next(draft) == .severity)
    }

    @Test("The incident carries the choices in a fixed order, locks 24 hours later and keeps the visit")
    func incidentContent() {
        let visit = UUID()
        var draft = IncidentDraft()
        draft.recordID = visit
        draft.symptoms = [.swelling, .redness]
        draft.severity = .moderate
        draft.area = .neck
        draft.actions = [.referredToDoctor, .coldCompress]
        draft.followUp = false
        let id = UUID()
        let incident = IncidentRules.incident(
            from: draft, clientID: clientID, id: id, now: TestClock.now, resolve: resolve
        )
        #expect(incident.id == id)
        #expect(incident.clientID == clientID)
        #expect(incident.recordID == visit)
        #expect(incident.occurredAt == TestClock.now)
        #expect(incident.lockedAt == TestClock.now.addingTimeInterval(24 * 3600))
        #expect(incident.severity == .moderate)
        #expect(incident.needsFollowUp == false)
        #expect(incident.symptoms == "incident.symptom.redness, incident.symptom.swelling")
        #expect(incident.area == "incident.area.neck")
        #expect(incident.actionTaken == "incident.action.coldCompress, incident.action.referredToDoctor")
    }

    @Test("Notes follow the symptoms in the same field, trimmed; blank notes add nothing")
    func notes() {
        var draft = IncidentDraft()
        draft.symptoms = [.redness]
        draft.severity = .mild
        draft.notes = "  Appeared an hour later  "
        let withNotes = IncidentRules.incident(
            from: draft, clientID: clientID, id: UUID(), now: TestClock.now, resolve: resolve
        )
        #expect(withNotes.symptoms == "incident.symptom.redness. Appeared an hour later")
        draft.notes = "   "
        let blank = IncidentRules.incident(
            from: draft, clientID: clientID, id: UUID(), now: TestClock.now, resolve: resolve
        )
        #expect(blank.symptoms == "incident.symptom.redness")
    }

    @Test("No area and no action are stored as nothing")
    func optionalParts() {
        var draft = IncidentDraft()
        draft.symptoms = [.redness]
        draft.severity = .mild
        let incident = IncidentRules.incident(
            from: draft, clientID: clientID, id: UUID(), now: TestClock.now, resolve: resolve
        )
        #expect(incident.area == nil)
        #expect(incident.actionTaken == nil)
    }
}
