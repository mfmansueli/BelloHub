//
//  PlanToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Plan (toasts.md S43, S44): a restore is announced over its notice; a purchase has its welcome instead (D178), so
/// nothing else speaks; a "Manage" sheet that could not open, which used to do nothing, is a problem toast.
@MainActor
@Suite("PlanViewModel toasts")
struct PlanToastTests {
    private func makeViewModel(
        provider: FakeSubscriptionProvider, probe: SettingsToastProbe
    ) async -> PlanViewModel {
        let service = makeSubscriptionService(provider: provider)
        await service.refreshState()
        let viewModel = PlanViewModel(subscription: service, door: .plan, toasts: probe.service)
        await viewModel.load()
        return viewModel
    }

    @Test("A purchase opens the welcome and nothing else: no announcement, no pill")
    func purchaseIsWelcomed() async {
        let probe = SettingsToastProbe()
        let viewModel = await makeViewModel(provider: FakeSubscriptionProvider(), probe: probe)

        await viewModel.buyAsync()

        #expect(viewModel.showsWelcome)
        #expect(probe.spoken.isEmpty)
        #expect(probe.current == nil)
    }

    @Test("A restore that brings the plan back is announced; nothing to restore is not")
    func restoreIsAnnounced() async {
        let found = SettingsToastProbe()
        let restored = await makeViewModel(provider: FakeSubscriptionProvider(restoreOutcome: .purchased), probe: found)
        await restored.restoreAsync()
        #expect(found.spoken == [PlanViewModel.restoredText])

        let none = SettingsToastProbe()
        let nothing = await makeViewModel(provider: FakeSubscriptionProvider(), probe: none)
        await nothing.restoreAsync()
        #expect(nothing.notice == .nothingToRestore)
        #expect(none.spoken.isEmpty)
    }

    @Test("Manage that cannot open is a problem toast; when it opens there is none")
    func manageFailure() async {
        let provider = FakeSubscriptionProvider(state: .active(period: .monthly, expiresAt: nil, willRenew: true))
        let probe = SettingsToastProbe()
        let viewModel = await makeViewModel(provider: provider, probe: probe)

        await viewModel.manageAsync()
        #expect(provider.manageCount == 1)
        #expect(probe.current == nil)

        provider.manageError = FakeStoreError()
        await viewModel.manageAsync()

        #expect(probe.kind == .problem)
        #expect(probe.message == SettingsToastText.manageSubscriptionsFailed)
        #expect(probe.actionTitle == nil)
    }
}
