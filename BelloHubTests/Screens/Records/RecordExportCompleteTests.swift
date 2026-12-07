//
//  RecordExportCompleteTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D62-3: a client's export holds everything about her, also what she sent: every health form with its answers, her
/// patch-test log and what she likes and asks for (CLIENTS-HEALTH-09, the answer to a copy request).
@Suite("RecordExport complete (D62-3)")
struct RecordExportCompleteTests {
    private let calendar = TestClock.calendar()
    private let english = Locale(identifier: "en")

    private func source() -> RecordExportSource {
        var client = makeClient(name: "Ana Costa")
        client.preferences = ["Quiet room"]
        client.recurringRequests = ["Extra towel"]
        let older = HealthForm(
            id: UUID(), clientID: client.id, formVersion: 1, filledBy: .professional, isForMinor: false,
            signedAt: TestClock.days(-300), importedFromItemID: nil, answers: ["medication": .no], minorName: nil
        )
        let sent = HealthForm(
            id: UUID(), clientID: client.id, formVersion: 1, filledBy: .client, isForMinor: true,
            signedAt: TestClock.days(-3), importedFromItemID: "it-1",
            answers: ["anythingElse": .text("SENT-BY-HER")], minorName: "Bia"
        )
        let patch = PatchTest(
            id: UUID(), clientID: client.id, testedAt: TestClock.days(-5), observedHours: 48, product: "Lash glue",
            area: "Inner arm", result: .mildReaction, notes: nil
        )
        return RecordExportSource(
            client: client, records: [], corrections: [], incidents: [], photos: [], consents: [],
            healthForms: [older, sent], patchTests: [patch]
        )
    }

    private func content(_ options: ExportOptions = ExportOptions()) -> RecordExportContent {
        RecordExportSelector.content(from: source(), options: options, now: TestClock.now, calendar: calendar)
    }

    @Test("With the health history: every form, newest first, and the patch tests; always her preferences")
    func selected() {
        let result = content()
        #expect(result.healthForms.map(\.filledBy) == [.client, .professional])
        #expect(result.patchTests.map(\.product) == ["Lash glue"])
        #expect(result.knowledge == .init(preferences: ["Quiet room"], recurringRequests: ["Extra towel"]))

        var withoutHealth = ExportOptions()
        withoutHealth.includeHealth = false
        let lean = content(withoutHealth)
        #expect(lean.healthForms.isEmpty && lean.patchTests.isEmpty)
        #expect(lean.knowledge != nil, "what she likes is about her, not her health")
    }

    @Test("The PDF lists each form with who filled it in and every answer, the patch tests and her preferences")
    func document() {
        let builder = RecordExportDocumentBuilder(
            resolve: { $0.resolved(in: Locale(identifier: "en")) },
            formatters: Formatters(locale: english, timeZone: TestClock.saoPaulo, currencyCode: "BRL"),
            professionalName: "Maria Silva", now: TestClock.now,
            formRows: { form in
                form.answers.keys.sorted().map {
                    HealthAnswerSummary.Row(key: $0, name: $0, value: "\(form.answers[$0] ?? .no)", isAnswered: true)
                }
            }
        )
        let built = builder.document(for: content(), photoData: [:])
        let lines = built.sections.flatMap { section in
            [section.heading] + section.items.map { item in
                switch item {
                case .line(let label, let value): "\(label): \(value)"
                case .text(let text): text
                case .photo(_, let caption): caption
                }
            }
        }
        let all = lines.joined(separator: "\n")
        #expect(built.sections.filter { $0.heading.hasPrefix("Health form · ") }.count == 2)
        #expect(all.contains("SENT-BY-HER"))
        #expect(all.contains("Sent by the client through their link."))
        #expect(all.contains("Filled in at a visit."))
        #expect(all.contains("For someone under 18: Bia"))
        #expect(all.contains("Lash glue") && all.contains("Mild reaction") && all.contains("Inner arm"))
        #expect(all.contains("Quiet room") && all.contains("Extra towel"))
    }

    @Test("A patch test with no result yet says so in the PDF, not the app's reminder 'Check later'")
    func patchTestWithNoResult() {
        let client = makeClient(name: "Ana Costa")
        let waiting = PatchTest(
            id: UUID(), clientID: client.id, testedAt: TestClock.days(-1), observedHours: 48, product: "Brow tint",
            area: nil, result: nil, notes: nil
        )
        let source = RecordExportSource(
            client: client, records: [], corrections: [], incidents: [], photos: [], consents: [], healthForms: [],
            patchTests: [waiting]
        )
        let builder = RecordExportDocumentBuilder(
            resolve: { $0.resolved(in: Locale(identifier: "en")) },
            formatters: Formatters(locale: english, timeZone: TestClock.saoPaulo, currencyCode: "BRL"),
            professionalName: "Maria Silva", now: TestClock.now, formRows: { _ in [] }
        )
        let content = RecordExportSelector.content(
            from: source, options: ExportOptions(), now: TestClock.now, calendar: calendar
        )
        let values = builder.document(for: content, photoData: [:]).sections.flatMap(\.items).compactMap { item in
            if case .line(let label, let value) = item, label.contains("Brow tint") { value } else { nil }
        }
        #expect(values.count == 1)
        #expect(values.first?.hasPrefix("No result noted") == true, "\(values)")
    }
}
