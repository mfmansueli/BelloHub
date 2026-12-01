//
//  TreatmentFlowPhoneClockTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("TreatmentFlowViewModel phone clock", .serialized)
struct TreatmentFlowPhoneClockTests {
    @Test("\"Draft saved at\" uses the iPhone's time zone, whatever the business zone is")
    func savedLineFollowsThePhone() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let tokyo = TimeZone(identifier: "Asia/Tokyo") ?? .gmt
        let model = TreatmentFlowViewModel(
            request: TreatmentFlowRequest(clientID: client.id), repository: world.repository, profile: world.profile,
            names: .init(serviceFallback: "Treatment", notes: "Observations", recommendation: "Recommendation"),
            autosaveDelay: .zero, now: { TestClock.now }, phoneZone: { tokyo }
        )
        await model.load()
        #expect(model.phoneClock.timeZone == tokyo)
        #expect(model.phoneClock.locale == model.formatters.locale)
    }
}
