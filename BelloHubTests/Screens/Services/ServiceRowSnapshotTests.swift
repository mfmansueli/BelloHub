//
//  ServiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// A service's row in every snapshot cell (`ComponentSnapshot`): its settings as words in the quiet line, and chips
/// only for what warns (D166).
@MainActor
@Suite("ServiceRow snapshots")
struct ServiceRowSnapshotTests {
    @Test("The row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("ServiceRow")
            .state("every setting on, nothing warns") { context in
                ServiceRow(service: Self.service(), formatters: context.formatters)
            }
            .state("off, with contraindications") { context in
                ServiceRow(
                    service: Self.service(isActive: false, contraindications: ["pregnancy", "isotretinoin"]),
                    formatters: context.formatters
                )
            }
            .state("only a length") { context in
                ServiceRow(
                    service: Service(name: "Brows", durationMinutes: 30, priceAmount: 25),
                    formatters: context.formatters
                )
            }
            .sweep()
    }

    private static func service(isActive: Bool = true, contraindications: [String] = []) -> Service {
        Service(
            name: "Glow Facial", category: "Facial", durationMinutes: 60, priceAmount: 120, followUpWeeks: 4,
            remindBeforeAfterPhotos: true, aftercareTemplate: "Sunscreen", isActive: isActive,
            contraindications: contraindications, requiresPatchTest: true
        )
    }
}
