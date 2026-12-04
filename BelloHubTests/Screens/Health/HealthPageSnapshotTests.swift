//
//  HealthPageSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The folders and the answers of Health and consents in the new look (D170), in every snapshot cell.
@MainActor
@Suite("Health page snapshots")
struct HealthPageSnapshotTests {
    private let clientID = UUID()

    @Test("A folder with papers, and one with none")
    func folders() async {
        let papers = [
            makeConsentRecord(clientID: clientID, kind: .photos, label: "Autorização para uso de fotografias"),
            makeConsentRecord(clientID: clientID, isSigned: false)
        ]
        await ComponentSnapshot("ConsentsCard")
            .state("papers") { context in
                ConsentsCard(
                    folder: .consents, consents: papers, formatters: context.formatters, onOpen: { _ in }, onAdd: {}
                )
                .environment(\.isOnMist, true)
            }
            .state("no health form yet") { context in
                ConsentsCard(
                    folder: .healthForms, consents: [], formatters: context.formatters, onOpen: { _ in }, onAdd: {}
                )
                .environment(\.isOnMist, true)
            }
            .sweep()
    }

    @Test("The patch test log, filled and empty")
    func patchTests() async {
        let test = PatchTest(
            id: UUID(), clientID: clientID, testedAt: TestClock.days(-40), observedHours: 24,
            product: "Henna para sobrancelhas", area: "Antebraço", result: .mildReaction, notes: nil
        )
        await ComponentSnapshot("PatchTestCard")
            .state("a test") { context in
                PatchTestCard(patchTests: [test], formatters: context.formatters, onRecord: {}, onOpen: { _ in })
                    .environment(\.isOnMist, true)
            }
            .state("none") { context in
                PatchTestCard(patchTests: [], formatters: context.formatters, onRecord: {}, onOpen: { _ in })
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
