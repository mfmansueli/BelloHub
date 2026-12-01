//
//  PublishingServiceLiveTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A page that is already online never freezes: the go-online requirements gate only the first publish, and taking the
/// page offline works whatever she has switched off (BUSINESS-SETUP-01, 02, 16).
@Suite("PublishingService: a live page keeps publishing")
@MainActor
struct PublishingServiceLiveTests {
    private let userID = PublishingRig.userID

    private func switchEveryServiceOff(_ rig: PublishingRig) {
        rig.source.update { inputs in
            inputs.services = inputs.services.map { service in
                var off = service
                off.isActive = false
                return off
            }
        }
    }

    @Test("Switching every service off on a live page publishes it as not taking bookings, with what it showed")
    func everyServiceOff() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        let shown = await rig.repository.profiles.last?.profile.services.map(\.id)

        switchEveryServiceOff(rig)
        rig.source.fireChange()

        #expect(await Wait.untilMain { rig.service.state == .blocked(.needsService) })
        let last = await rig.repository.profiles.last
        #expect(await rig.repository.profiles.count == 2)
        #expect(last?.profile.booking.acceptingBookings == false)
        #expect(last?.profile.services.map(\.id) == shown)
        #expect(rig.service.state.isLive)
    }

    @Test("Switching a service back on opens bookings again by itself")
    func serviceBackOn() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        switchEveryServiceOff(rig)
        rig.source.fireChange()
        #expect(await Wait.untilMain { rig.service.state == .blocked(.needsService) })

        rig.source.update { $0.services[0].isActive = true }
        rig.source.fireChange()

        #expect(await Wait.untilMain { rig.service.state == .online })
        #expect(await rig.repository.profiles.last?.profile.booking.acceptingBookings == true)
    }

    @Test("After a relaunch a live page with no active service is still published, not held back")
    func relaunchWithNoService() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        switchEveryServiceOff(rig)
        rig.service.start(userID: userID)
        #expect(await Wait.untilMain { rig.source.subscriptions == 1 })
        rig.source.fireChange()

        #expect(await Wait.untilMain { rig.service.state == .blocked(.needsService) })
        let last = await rig.repository.profiles.last
        #expect(last?.profile.booking.acceptingBookings == false)
        // Nothing published yet this session: the page lists her catalog, which the web shows as not bookable.
        #expect(last?.profile.services.isEmpty == false)
    }

    @Test("Taking the page offline works with no active service")
    func stopWithNoService() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        switchEveryServiceOff(rig)

        #expect(await rig.service.stop())

        let last = await rig.repository.profiles.last
        #expect(last?.profile.booking.acceptingBookings == false)
        #expect(last?.profile.services.isEmpty == false)
        #expect(rig.service.state == .stopped)
    }

    @Test("A page she took offline still says offline after a relaunch, until she goes online again")
    func stoppedSurvivesRelaunch() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        #expect(await rig.service.stop())

        rig.service.clear()
        rig.service.start(userID: userID)
        #expect(rig.service.state == .stopped)

        await rig.service.goOnlineAsync()
        #expect(rig.service.state == .online)
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingStoppedUserID) == nil)
    }

    @Test("Signing out forgets the offline page too")
    func signOutForgetsStopped() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        #expect(await rig.service.stop())
        rig.service.clearForSignOut(userID: userID)
        rig.service.start(userID: userID)
        #expect(rig.service.state == .notOnline)
    }

    @Test("Taking the page offline while a change is still publishing leaves it offline, the offline write last")
    func stopDuringPublish() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        await rig.repository.setDelay(.milliseconds(60))
        // A change to the profile and the hours: two writes in flight, so without waiting the publish would end last.
        switchEveryServiceOff(rig)
        rig.source.update { $0.availability.bufferMinutes = 45 }
        rig.source.fireChange()
        #expect(await Wait.untilMain { rig.service.state == .publishing(wasOnline: true) })

        #expect(await rig.service.stop())

        #expect(rig.service.state == .stopped)
        #expect(await rig.repository.profiles.last?.profile.booking.acceptingBookings == false)
        #expect(await rig.repository.calls.last?.hasPrefix("publishProfile") == true)
    }
}
