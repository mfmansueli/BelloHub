//
//  PagePublishActionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Go online, Try again and Take page offline (docs/plans/toasts.md S17): said to VoiceOver only once the server
/// answered, never for a publish that failed.
@Suite("PagePublishActions")
@MainActor
struct PagePublishActionsTests {
    @Test("Going online is said once the page is online")
    func goOnline() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let probe = SettingsToastProbe()
        rig.service.start(userID: PublishingRig.userID)
        let actions = PagePublishActions(publishing: rig.service, toasts: probe.service)

        await actions.goOnlineAsync()

        #expect(rig.service.state == .online)
        #expect(probe.spoken == [BookingSettingsToast.pageOnline.message] && probe.current == nil)
    }

    @Test("A publish that failed says nothing: the card's notice says why")
    func failureSaysNothing() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let probe = SettingsToastProbe()
        await rig.repository.script("claimSlug", failures: [.slugTaken])
        rig.service.start(userID: PublishingRig.userID)
        let actions = PagePublishActions(publishing: rig.service, toasts: probe.service)

        await actions.goOnlineAsync()

        #expect(rig.service.state == .error(.addressTaken, wasOnline: false))
        #expect(probe.spoken.isEmpty)
    }

    @Test("Taking the page offline is said once the server took it")
    func stop() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let probe = SettingsToastProbe()
        rig.service.start(userID: PublishingRig.userID)
        let actions = PagePublishActions(publishing: rig.service, toasts: probe.service)
        await actions.goOnlineAsync()

        await actions.stopAsync()

        #expect(rig.service.state == .stopped)
        #expect(probe.spoken.last == BookingSettingsToast.pageOffline.message)
    }
}
