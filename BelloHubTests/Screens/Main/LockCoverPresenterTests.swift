//
//  LockCoverPresenterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// SEC-2: while the Locked window covers the open app, nothing of the app can be reached (VoiceOver, Switch Control,
/// touches, Full Keyboard Access, a hardware keyboard), and the app gets all of it back when the lock lifts, even when
/// the app was torn down under the cover first (a sign-out from the Locked screen).
@MainActor
@Suite("LockCoverPresenter", .serialized)
struct LockCoverPresenterTests {
    private typealias Coordinator = LockCoverPresenter<Text>.Coordinator

    /// The host app's key window, given back after each test: the cover and the test window take it.
    private let hostKeyWindow = UIApplication.shared.connectedScenes
        .compactMap { ($0 as? UIWindowScene)?.keyWindow }.first

    private func restoreHostKeyWindow() {
        hostKeyWindow?.makeKey()
    }

    /// A window of its own in the host app's scene, standing in for the app's window, with an anchor in it.
    private func makeAppWindow() throws -> (window: UIWindow, anchor: WindowAnchor) {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let anchor = WindowAnchor()
        window.addSubview(anchor)
        return (window, anchor)
    }

    private func coverWindows(over window: UIWindow) -> [UIWindow] {
        (window.windowScene?.windows ?? []).filter { $0.windowLevel == .alert + 1 && !$0.isHidden }
    }

    @Test("The cover takes the keys, and the app's window is out of reach of VoiceOver, touches and the keyboard")
    func coverClosesTheApp() throws {
        let (window, anchor) = try makeAppWindow()
        let coordinator = Coordinator()
        coordinator.request(isPresented: true, content: Text(verbatim: "Locked"))
        coordinator.apply(anchor: anchor)
        defer {
            coordinator.hide()
            restoreHostKeyWindow()
        }

        #expect(window.accessibilityElementsHidden)
        #expect(!window.isUserInteractionEnabled)
        let cover = try #require(coverWindows(over: window).first)
        #expect(cover.isKeyWindow)
        #expect(cover.rootViewController?.view.accessibilityViewIsModal == true)
    }

    @Test("Unlocking gives the app's window back")
    func unlockGivesTheAppBack() throws {
        let (window, anchor) = try makeAppWindow()
        let coordinator = Coordinator()
        coordinator.request(isPresented: true, content: Text(verbatim: "Locked"))
        coordinator.apply(anchor: anchor)

        coordinator.request(isPresented: false, content: Text(verbatim: "Locked"))
        coordinator.apply(anchor: anchor)
        defer { restoreHostKeyWindow() }

        #expect(!window.accessibilityElementsHidden)
        #expect(window.isUserInteractionEnabled)
        #expect(coverWindows(over: window).isEmpty)
    }

    @Test("A sign-out from the cover, which removes the anchor first, still gives the next screen its window back")
    func teardownGivesTheWindowBack() throws {
        let (window, anchor) = try makeAppWindow()
        let coordinator = Coordinator()
        coordinator.request(isPresented: true, content: Text(verbatim: "Locked"))
        coordinator.apply(anchor: anchor)

        anchor.removeFromSuperview()
        coordinator.hide()
        defer { restoreHostKeyWindow() }

        #expect(!window.accessibilityElementsHidden, "Welcome would be hidden from VoiceOver")
        #expect(window.isUserInteractionEnabled, "Welcome would take no touch")
        #expect(coverWindows(over: window).isEmpty)
    }
}
