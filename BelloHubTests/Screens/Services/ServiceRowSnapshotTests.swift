//
//  ServiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// A service's row in every snapshot cell (`ComponentSnapshot`): lean since D185 (name, then time or options or
/// sessions, and price), at most three lines since D262: the "No price" chip or a grey "Switched off" line.
@MainActor
@Suite("ServiceRow snapshots")
struct ServiceRowSnapshotTests {
    @Test("The row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("ServiceRow")
            .state("every setting on") { context in
                ServiceRow(service: Self.service(), formatters: context.formatters)
            }
            .state("off") { context in
                ServiceRow(
                    service: Self.service(isActive: false, contraindications: ["pregnancy", "isotretinoin"]),
                    formatters: context.formatters
                )
            }
            .state("no price yet") { context in
                ServiceRow(
                    service: Service(name: "Glow Facial", durationMinutes: 60, priceDisplay: .show),
                    formatters: context.formatters
                )
            }
            .state("only a length") { context in
                ServiceRow(
                    service: Service(name: "Brows", durationMinutes: 30, priceAmount: 25),
                    formatters: context.formatters
                )
            }
            .state("options, from a price") { context in
                ServiceRow(service: Self.withOptions(), formatters: context.formatters)
            }
            .state("a package") { context in
                ServiceRow(service: Self.package(), title: "Glow Facial", formatters: context.formatters)
            }
            .sweep()
    }

    private static func withOptions() -> Service {
        var service = Service(name: "Laser hair removal", durationMinutes: 15, priceAmount: 40)
        service.options = [
            ServiceOption(name: "Underarm", minutes: 15, priceAmount: 60, position: 0),
            ServiceOption(name: "Upper lip", minutes: 10, priceAmount: 40, position: 1),
            ServiceOption(name: "Full legs", minutes: 45, priceAmount: 150, position: 2)
        ]
        return service
    }

    private static func package() -> Service {
        var package = Service(name: "Glow Facial", durationMinutes: 60, priceAmount: 1_000)
        package.kind = .package
        package.package = PackageTerms(serviceID: UUID(), sessions: 10, intervalWeeks: 2)
        return package
    }

    private static func service(isActive: Bool = true, contraindications: [String] = []) -> Service {
        Service(
            name: "Glow Facial", category: "Facial", durationMinutes: 60, priceAmount: 120, followUpWeeks: 4,
            remindBeforeAfterPhotos: true, aftercareTemplate: "Sunscreen", isActive: isActive,
            contraindications: contraindications, requiresPatchTest: true
        )
    }
}
