//
//  SchedulingWarningsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The overlap card with its ways out (CV-NA4, D317: pick another time, book anyway, block instead) and the quiet
/// lines of a time outside her hours, in every snapshot cell (`ComponentSnapshot`), with a long neighbour name.
@MainActor
@Suite("SchedulingWarnings snapshots")
struct SchedulingWarningsSnapshotTests {
    private static func entries(
        _ warnings: [SchedulingWarning], _ context: SnapshotContext
    ) -> [SchedulingWarningText.Entry] {
        let text = SchedulingWarningText(
            clientName: "Maria Eduarda Albuquerque", serviceName: "Limpeza de pele profunda com extração",
            neighbour: { _ in .init(name: "Beatriz Albuquerque Moura", startsAt: TestClock.now) },
            catalog: makeHealthCatalog(), formatters: context.formatters
        )
        return warnings.map(text.entry(for:))
    }

    @Test("The overlap card and its ways out fit in every language, theme, text size and width")
    func sweep() async {
        let start = TestClock.now
        await ComponentSnapshot("SchedulingWarnings")
            .state("overlap with its ways out") { context in
                SchedulingWarningsView(
                    entries: Self.entries([.overlap(with: UUID())], context), idPrefix: "snapshot",
                    onPickAnother: {}, onBookAnyway: {}, onBlock: {}
                )
            }
            .state("after closing, and a block") { context in
                SchedulingWarningsView(
                    entries: Self.entries([
                        .outsideHours(.afterClosing(start: start, closesAt: start.addingTimeInterval(-3_600))),
                        .blocked(
                            label: "Curso de especialização", interval: DateInterval(start: start, duration: 7_200)
                        )
                    ], context),
                    idPrefix: "snapshot"
                )
            }
            .sweep()
    }
}
