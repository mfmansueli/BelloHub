//
//  PrivacyCoverPresenterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing
import UIKit

/// SEC-2: the privacy cover is a window of its own above every window of the app (sheets included), shown the moment
/// the scene stops being active. The scene notifications go through a private center, so the app hosting the tests
/// never sees its scene move.
@MainActor
@Suite("PrivacyCoverPresenter")
struct PrivacyCoverPresenterTests {
    private func makeScene() throws -> UIWindowScene {
        try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
    }

    @Test("Only an active scene in front hides the cover")
    func rule() {
        #expect(PrivacyCoverRule.isHidden(.foregroundActive))
        #expect(!PrivacyCoverRule.isHidden(.foregroundInactive))
        #expect(!PrivacyCoverRule.isHidden(.background))
        #expect(!PrivacyCoverRule.isHidden(.unattached))
    }

    @Test("The cover sits above the Locked window and the alerts, takes no touch and is hidden from VoiceOver")
    func coverWindow() throws {
        let scene = try makeScene()
        let coordinator = PrivacyCoverPresenter.Coordinator(center: NotificationCenter())
        coordinator.attach(to: scene)
        defer { coordinator.detach() }

        let cover = try #require(coordinator.cover)
        #expect(cover.windowScene === scene)
        #expect(cover.windowLevel > .alert + 1, "under the Locked window")
        #expect(!cover.isUserInteractionEnabled)
        #expect(cover.accessibilityElementsHidden)
        #expect(!cover.isKeyWindow, "the cover took the keyboard and the focus")
    }

    @Test("Leaving shows the cover at once, the app in front again hides it")
    func followsTheScene() throws {
        let scene = try makeScene()
        let center = NotificationCenter()
        let coordinator = PrivacyCoverPresenter.Coordinator(center: center)
        coordinator.attach(to: scene)
        defer { coordinator.detach() }
        let cover = try #require(coordinator.cover)

        center.post(name: UIScene.didActivateNotification, object: scene)
        #expect(cover.isHidden)
        center.post(name: UIScene.willDeactivateNotification, object: scene)
        #expect(!cover.isHidden, "the app switcher could take the snapshot without the cover")
        center.post(name: UIScene.didActivateNotification, object: scene)
        #expect(cover.isHidden)
        center.post(name: UIScene.didEnterBackgroundNotification, object: scene)
        #expect(!cover.isHidden)
    }

    @Test("Another scene's notifications leave the cover alone, and detaching removes it")
    func detach() throws {
        let scene = try makeScene()
        let center = NotificationCenter()
        let coordinator = PrivacyCoverPresenter.Coordinator(center: center)
        coordinator.attach(to: scene)
        let cover = try #require(coordinator.cover)
        center.post(name: UIScene.didActivateNotification, object: scene)

        center.post(name: UIScene.willDeactivateNotification, object: nil)
        #expect(cover.isHidden)
        coordinator.attach(to: scene)
        #expect(coordinator.cover === cover, "a second attach built a second window")

        coordinator.detach()
        #expect(coordinator.cover == nil)
        #expect(cover.isHidden)
        center.post(name: UIScene.willDeactivateNotification, object: scene)
        #expect(cover.isHidden, "a detached cover still follows the scene")
    }
}
