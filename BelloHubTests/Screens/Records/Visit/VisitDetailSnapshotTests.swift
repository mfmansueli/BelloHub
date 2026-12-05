//
//  VisitDetailSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The parts of a visit's details (D163, V1) in every snapshot cell: the round actions, the line read only, the amber
/// row of a visit with no day.
@MainActor
@Suite("Visit details snapshots")
struct VisitDetailSnapshotTests {
    @Test("The round actions keep their words whole, with and without photos")
    func actions() async {
        await ComponentSnapshot("VisitDetailActions")
            .state("with photos") { _ in
                VisitDetailActions(onCompare: {}, onPost: {}, onCare: {}, onReturn: {}).environment(\.isOnMist, true)
            }
            .state("without photos") { _ in
                VisitDetailActions(onCare: {}, onReturn: {}).environment(\.isOnMist, true)
            }
            .sweep()
    }

    @Test("An answer, a private one and a corrected one keep their words whole")
    func answers() async {
        await ComponentSnapshot("VisitAnswerRow")
            .state("plain, private, corrected") { context in
                VStack(alignment: .leading, spacing: 0) {
                    VisitAnswerRow(
                        row: .init(id: "technique", label: "Técnica", value: "Extração leve"),
                        formatters: context.formatters
                    )
                    VisitAnswerRow(
                        row: .init(id: "notes", label: "Observações", value: "Sensível na bochecha", isPrivate: true),
                        formatters: context.formatters
                    )
                    VisitAnswerRow(
                        row: .init(id: "result", label: "Como foi", value: "Reação", isAttention: true),
                        mark: .init(daysAgo: 2, reason: "Esqueci de anotar", oldValue: "Bom"),
                        formatters: context.formatters, isLast: true
                    )
                }
                .environment(\.isOnMist, true)
            }
            .sweep()
    }

    @Test("Set the visit day stays whole")
    func setDay() async {
        await ComponentSnapshot("VisitSetDayRow").state("no day") { _ in VisitSetDayRow {} }.sweep()
    }
}
