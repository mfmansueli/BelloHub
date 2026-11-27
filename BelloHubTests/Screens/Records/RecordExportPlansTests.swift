//
//  RecordExportPlansTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her treatment plans in the one-client export (D62-9): with the treatments, ended ones too, and her plan notes only
/// where internal notes are allowed.
@Suite("RecordExport plans")
struct RecordExportPlansTests {
    private let calendar = TestClock.calendar()
    private let english = Locale(identifier: "en")
    private let client = makeClient(name: "Ana Costa")

    private func source() -> (RecordExportSource, SessionPlan) {
        let plan = SessionPlan(
            clientID: client.id, name: "Legs", serviceName: "Laser", totalSessions: 6, intervalWeeks: 4,
            startDate: TestClock.days(-60), remindToRebook: true, notes: "PLAN-NOTE"
        )
        let old = SessionPlan(
            clientID: client.id, name: "", serviceName: "Peel", totalSessions: 3, intervalWeeks: 2,
            startDate: TestClock.days(-400), remindToRebook: false, endedAt: TestClock.days(-300), ending: .finished
        )
        let visit = makeAppointment(clientID: client.id, daysFromNow: -30, sessionPlanID: plan.id)
        var walkIn = makeRecord(clientID: client.id, createdAt: TestClock.days(-2))
        walkIn.sessionPlanID = plan.id
        let source = RecordExportSource(
            client: client, records: [walkIn], corrections: [], incidents: [], photos: [], consents: [],
            plans: [old, plan], appointments: [visit]
        )
        return (source, plan)
    }

    private func content(audience: ExportAudience, notes: Bool, treatments: Bool = true) -> RecordExportContent {
        var options = ExportOptions()
        options.audience = audience
        options.includeInternalNotes = notes
        options.includeTreatments = treatments
        return RecordExportSelector.content(
            from: source().0, options: options, now: TestClock.now, calendar: calendar
        )
    }

    @Test("Every plan is in the copy, newest first, with the visits and records that count in it")
    func plansWithProgress() {
        let result = content(audience: .healthProfessional, notes: true)

        #expect(result.plans.map(\.plan.title) == ["Legs", "Peel"])
        #expect(result.plans.first?.progress.completedSessions == 2)
        #expect(result.plans.first?.plan.notes == "PLAN-NOTE")
    }

    @Test("Her plan notes stay out of the client's copy and out of a copy without internal notes")
    func notesFollowTheInternalNotesRule() {
        #expect(content(audience: .client, notes: true).plans.allSatisfy { $0.plan.notes == nil })
        #expect(content(audience: .healthProfessional, notes: false).plans.allSatisfy { $0.plan.notes == nil })
    }

    @Test("Without the treatments there are no plans either")
    func noTreatmentsNoPlans() {
        #expect(content(audience: .healthProfessional, notes: true, treatments: false).plans.isEmpty)
    }

    @Test("The document has a Treatment plans section with the progress, the rhythm and how a plan ended")
    func documentSection() throws {
        let builder = RecordExportDocumentBuilder(
            resolve: { $0.resolved(in: Locale(identifier: "en")) },
            formatters: Formatters(locale: english, timeZone: TestClock.saoPaulo, currencyCode: "BRL"),
            professionalName: "Maria Silva", now: TestClock.now
        )
        let document = builder.document(for: content(audience: .client, notes: false), photoData: [:])
        let section = try #require(document.sections.first { $0.heading == "Treatment plans" })
        let lines = section.items.compactMap { item -> String? in
            if case let .line(label, value) = item { return "\(label): \(value)" }
            return nil
        }

        #expect(lines.count == 2)
        #expect(lines[0].hasPrefix("Legs · Laser: 2 of 6 sessions done"))
        #expect(lines[1].hasPrefix("Peel: 0 of 3 sessions done") && lines[1].contains("Finished"))
        #expect(!lines.joined().contains("PLAN-NOTE"))
    }
}
