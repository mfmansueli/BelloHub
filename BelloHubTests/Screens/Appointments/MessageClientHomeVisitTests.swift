//
//  MessageClientHomeVisitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D116: the visit's message sheet offers "Ask for the address" first before a home visit.
@Suite("MessageClientViewModel home visits")
@MainActor
struct MessageClientHomeVisitTests {
    private func makeModel(_ store: AppointmentTestStore, visitID: UUID) -> MessageClientViewModel {
        MessageClientViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault, profile: store.profile,
            setup: store.setup, messages: store.messages, links: store.links, now: { [now = store.now] in now }
        )
    }

    @Test("A home visit still ahead offers Ask for the address first, filled in, with no link (D116)")
    func homeVisitAsksForTheAddress() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 48, atClientHome: true)
        let model = makeModel(store, visitID: visit.id)

        await model.loadAsync()

        #expect(model.replies.count == BuiltInQuickReply.allCases.count + 1)
        #expect(model.replies.first?.builtInKey == AddressRequestReply.key)
        #expect(model.selectedReply?.builtInKey == AddressRequestReply.key)
        let text = try #require(model.text)
        #expect(text.contains("Beatriz") && text.contains("Facial") && text.contains("address"))
        #expect(!model.showsLinkLine)
        await model.openAsync()
        #expect(store.sender.opened.count == 1)
        #expect(try await store.visit(visit.id)?.reminderSentAt == nil, "asking for the address is not the reminder")
    }

    @Test("A visit at her place, or a past home visit, has no Ask for the address")
    func noAddressRequestOtherwise() async {
        let store = await AppointmentTestStore()
        let studio = await store.save(hoursFromNow: 48)
        let past = await store.save(hoursFromNow: -30, status: .completed, atClientHome: true)

        for id in [studio.id, past.id] {
            let model = makeModel(store, visitID: id)
            await model.loadAsync()
            #expect(!model.replies.contains { $0.builtInKey == AddressRequestReply.key })
        }
    }
}
