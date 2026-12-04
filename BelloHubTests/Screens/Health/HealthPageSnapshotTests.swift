//
//  HealthPageSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The parts of the health form answer page (D172) in the new look (D170), in every snapshot cell.
@MainActor
@Suite("Health page snapshots")
struct HealthPageSnapshotTests {
    @Test("The minor line of the answer page: the info line and its way to the guardian's consent")
    func minorLine() async {
        await ComponentSnapshot("HealthMinorLine")
            .state("under 18") { _ in
                HealthMinorLine(onRecordConsent: {})
                    .environment(\.isOnMist, true)
            }
            .sweep()
    }

    @Test("The answers on their line")
    func answers() async {
        await ComponentSnapshot("HealthAnswerRow")
            .state("answered, then not") { context in
                VStack(spacing: 0) {
                    HealthAnswerRow(
                        name: context.string("health.minor.name"), value: "Maria Fernanda de Albuquerque",
                        identifier: "snapshot.answered"
                    )
                    HealthAnswerRow(
                        name: context.string("health.minor.name"), value: context.string("health.answer.notAnswered"),
                        isAnswered: false, isLast: true, identifier: "snapshot.notAnswered"
                    )
                }
                .environment(\.isOnMist, true)
            }
            .sweep()
    }
}
