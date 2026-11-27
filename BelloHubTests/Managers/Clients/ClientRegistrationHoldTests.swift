//
//  ClientRegistrationHoldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D61: the registration gate tells the booking server whether new online clients must wait for her (free
/// registrations used and no plan), and answers whether approving a new client needs the plan.
@MainActor
@Suite("ClientRegistrationService: new online clients")
struct ClientRegistrationHoldTests {
    private struct Rig {
        let service: ClientRegistrationService
        let subscription: FakeSubscriptionStatus
        let hold = FakeNewClientHoldSending()
    }

    private func makeRig(registered count: Int) async throws -> Rig {
        let subscription = FakeSubscriptionStatus()
        let service = ClientRegistrationService(
            vault: VaultService(repository: InMemoryClientRecordRepository()), subscription: subscription
        )
        for index in 0..<count {
            let client = Client(
                name: "Person \(index)", phoneE164: String(format: "+55119%08d", index), source: .manual,
                createdAt: TestClock.now
            )
            _ = try await service.register(client)
        }
        let rig = Rig(service: service, subscription: subscription)
        service.newClientHold = rig.hold
        return rig
    }

    @Test("Under ten, nobody waits")
    func underTen() async throws {
        let rig = try await makeRig(registered: 9)
        await rig.service.refreshUsage()
        #expect(rig.hold.sent == [false])
        #expect(!(await rig.service.needsPlanForNewClient()))
    }

    @Test("The tenth registration holds new online clients, and the plan lifts it")
    func tenthHoldsThenPlanLifts() async throws {
        let rig = try await makeRig(registered: 9)
        _ = try await rig.service.register(Client(name: "Tenth", phoneE164: "+5511999999999", createdAt: TestClock.now))
        #expect(rig.hold.sent.last == true)
        #expect(await rig.service.needsPlanForNewClient())

        rig.subscription.hasActivePlan = true
        await rig.service.refreshUsage()
        #expect(rig.hold.sent.last == false)
        #expect(!(await rig.service.needsPlanForNewClient()))
    }

    @Test("While the plan is not known yet nothing is sent and nobody is sent to the paywall")
    func unknownPlanHoldsNobody() async throws {
        let rig = try await makeRig(registered: 10)
        let before = rig.hold.sent.count
        rig.subscription.knowsPlan = false

        await rig.service.refreshUsage()

        #expect(rig.hold.sent.count == before)
        #expect(!(await rig.service.needsPlanForNewClient()))
        #expect(rig.service.usage.used == 10, "the counter still shows")
    }
}
