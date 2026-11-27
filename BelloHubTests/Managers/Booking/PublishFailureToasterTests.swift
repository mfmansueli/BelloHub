//
//  PublishFailureToasterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// S69: `PublishChangeFailures.latestID`, which the publish-failure toaster reads, is set only when a publish that
/// carried her change failed: never for the resume at launch nor for the automatic retries of the same payload.
@Suite("PublishFailureToaster")
@MainActor
struct PublishFailureToasterTests {
    private let userID = PublishingRig.userID

    /// A service whose automatic retry waits an hour, so a test looks at the error state undisturbed.
    private func makeHeld(_ rig: PublishingRig) -> PublishingService {
        PublishingService(
            repository: rig.repository, source: rig.source, defaults: rig.defaults, now: { TestClock.now },
            debounce: .zero, retryDelays: [.seconds(3_600)],
            sleeper: { _ in try await Task.sleep(for: .seconds(3_600)) }
        )
    }

    @Test("Her change that fails to publish is reported once; the same payload failing again is not")
    func herChangeFails() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let service = makeHeld(rig)
        defer { service.clear() }
        service.start(userID: userID)
        await service.goOnlineAsync()
        #expect(service.state == .online && service.changeFailures.latestID == nil)

        await rig.repository.setFailure(.unreachable)
        rig.source.update { $0.availability.bufferMinutes = 20 }
        await service.syncNow()
        let first = service.changeFailures.latestID
        #expect(first != nil)

        // The same payload again (what the automatic retry sends): quiet.
        await service.syncNow()
        #expect(service.changeFailures.latestID == first)

        // She taps Try again: she hears it again if it still fails.
        await service.retryAsync()
        #expect(service.changeFailures.latestID != first)
    }

    @Test("The first publish of a session (the resume at launch) failing is not her change")
    func resumeIsQuiet() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        rig.service.clear()

        let service = makeHeld(rig)
        defer { service.clear() }
        await rig.repository.setFailure(.unreachable)
        service.start(userID: userID)
        await service.syncNow()
        #expect(service.state == .error(.offline, wasOnline: true))
        #expect(service.changeFailures.latestID == nil)
    }

    @Test("A success after a failure lets the next failure of a new change be reported")
    func successResets() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let service = makeHeld(rig)
        defer { service.clear() }
        service.start(userID: userID)
        await service.goOnlineAsync()
        await rig.repository.setFailure(.unreachable)
        rig.source.update { $0.availability.bufferMinutes = 20 }
        await service.syncNow()
        let first = service.changeFailures.latestID

        await rig.repository.setFailure(nil)
        await service.syncNow()
        #expect(service.state == .online)
        await rig.repository.setFailure(.unreachable)
        rig.source.update { $0.availability.bufferMinutes = 30 }
        await service.syncNow()
        #expect(service.changeFailures.latestID != nil && service.changeFailures.latestID != first)
    }

    @Test("Screens that show the failure in place are counted, never below zero")
    func inPlaceViewers() {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.changeFailures.shownInPlace(true)
        rig.service.changeFailures.shownInPlace(true)
        rig.service.changeFailures.shownInPlace(false)
        #expect(rig.service.changeFailures.inPlaceViewers == 1)
        rig.service.changeFailures.shownInPlace(false)
        rig.service.changeFailures.shownInPlace(false)
        #expect(rig.service.changeFailures.inPlaceViewers == 0)
    }
}
