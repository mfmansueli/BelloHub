//
//  PublishingPagePreviewTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PublishingService: full-page preview")
@MainActor
struct PublishingPagePreviewTests {
    @Test("The preview sends the same profile and hours a publish would, and returns the preview address")
    func sendsTheDraft() async throws {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        rig.service.start(userID: PublishingRig.userID)
        let url = try await rig.service.createPagePreview()
        #expect(url.path.hasPrefix("/v/"))
        let request = try #require(await rig.repository.previews.first)
        let inputs = makePublishInputs()
        let published = PublishPayloads.profile(inputs, now: TestClock.now, previousServices: [])
        #expect(request.profile == published.profile)
        #expect(request.availability == PublishPayloads.availability(inputs, now: TestClock.now))
    }

    @Test("Offline: the error reaches the screen as it is")
    func offline() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.script("createPagePreview", failures: [.unreachable])
        rig.service.start(userID: PublishingRig.userID)
        await #expect(throws: BookingRepositoryError.unreachable) { try await rig.service.createPagePreview() }
    }
}
