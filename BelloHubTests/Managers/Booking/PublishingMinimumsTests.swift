//
//  PublishingMinimumsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PublishingService: what her page still misses")
@MainActor
struct PublishingMinimumsTests {
    @Test("What is missing is read as listening starts, before any vault change (H2)")
    func readAtStart() async {
        let unpriced = Service(id: UUID(), name: "Brow lamination", durationMinutes: 45, position: 0)
        let rig = PublishingRig(inputs: makePublishInputs(services: [unpriced]))
        defer { rig.cleanUp() }

        rig.service.start(userID: PublishingRig.userID)

        // No fireChange(): Home must know at once that only the prices are missing, not offer to publish.
        #expect(await Wait.untilMain { rig.service.missingMinimums.contains(.services) })
        #expect(rig.service.servicesGap == .noValue)
    }
}
