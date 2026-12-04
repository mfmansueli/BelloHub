//
//  PrivacyCoverPresenter.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The privacy cover (`PrivacyCover`) in a window of its own, above every window of the app, from the moment the scene
/// stops being active until it is active again: the app-switcher snapshot, Control Center, a notification pull, the
/// Face ID sheet (docs/06 section 4.4, SEC-2).
///
/// Why a window: the cover used to be drawn in `RootView`'s own tree, and UIKit presents a sheet, a dialog or a
/// full-screen cover above that tree, so the snapshot of an app left with a client's record open in a sheet showed the
/// record. Why the scene's notifications instead of SwiftUI's `scenePhase`: the window is shown inside
/// `willDeactivate` itself, before iOS can take the snapshot, not on SwiftUI's next update.
///
/// It sits above the Locked window (`LockCoverPresenter`) and above the keyboard's window, whose suggestion bar can
/// show the word being typed; it takes no touch and is hidden from VoiceOver, so nothing under it changes.
struct PrivacyCoverPresenter: UIViewRepresentable {
    /// Above `.alert` (where the Locked window is) by the keyboard's distance: UIKit puts the keyboard's window far
    /// above every level an app names (to confirm on a device in H23: a field focused, then the app switcher).
    static let level = UIWindow.Level(rawValue: UIWindow.Level.alert.rawValue + 10_000_000)

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WindowAnchor {
        let anchor = WindowAnchor()
        anchor.isUserInteractionEnabled = false
        let coordinator = context.coordinator
        anchor.windowDidAttach = { [weak coordinator, weak anchor] in
            guard let coordinator, let anchor else { return }
            coordinator.attach(to: anchor.window?.windowScene)
        }
        return anchor
    }

    func updateUIView(_ anchor: WindowAnchor, context: Context) {
        context.coordinator.attach(to: anchor.window?.windowScene)
        context.coordinator.follow(context.environment.colorScheme)
    }

    static func dismantleUIView(_ anchor: WindowAnchor, coordinator: Coordinator) {
        coordinator.detach()
    }

    /// Owns the cover window for one scene and follows that scene's activation.
    @MainActor
    final class Coordinator {
        private(set) var cover: UIWindow?
        private weak var scene: UIWindowScene?
        private var observers: [NSObjectProtocol] = []
        private let center: NotificationCenter
        /// The app window's light or dark, which may be her own choice rather than the iPhone's (D174).
        private var style = UIUserInterfaceStyle.unspecified

        /// `center` is the default one in the app; a test passes its own, to move a scene without moving the app.
        init(center: NotificationCenter = .default) {
            self.center = center
        }

        /// Builds the window once per scene, hidden while the scene is active; calling it again changes nothing.
        func attach(to scene: UIWindowScene?) {
            guard let scene, scene !== self.scene else { return }
            detach()
            let cover = UIWindow(windowScene: scene)
            cover.windowLevel = PrivacyCoverPresenter.level
            cover.isUserInteractionEnabled = false
            cover.accessibilityElementsHidden = true
            cover.overrideUserInterfaceStyle = style
            // Before the app was ever in front there is nothing of hers to hide and the opening is about to play.
            let showsBrand = scene.activationState == .foregroundActive || scene.activationState == .background
            cover.rootViewController = UIHostingController(rootView: PrivacyCover(showsBrand: showsBrand))
            cover.isHidden = PrivacyCoverRule.isHidden(scene.activationState)
            self.cover = cover
            self.scene = scene
            observers = [
                observe(UIScene.willDeactivateNotification, of: scene, hidden: false),
                observe(UIScene.didEnterBackgroundNotification, of: scene, hidden: false),
                observe(UIScene.didActivateNotification, of: scene, hidden: true)
            ]
        }

        /// The cover takes the light or dark of the app's window, so the app switcher shows the page she chose.
        func follow(_ scheme: ColorScheme) {
            style = scheme == .dark ? .dark : .light
            cover?.overrideUserInterfaceStyle = style
        }

        func detach() {
            for observer in observers { center.removeObserver(observer) }
            observers = []
            cover?.isHidden = true
            cover = nil
            scene = nil
        }

        private func showBrandNextTime() {
            let host = cover?.rootViewController as? UIHostingController<PrivacyCover>
            if host?.rootView.showsBrand == false { host?.rootView = PrivacyCover() }
        }

        private func observe(_ name: Notification.Name, of scene: UIWindowScene, hidden: Bool) -> NSObjectProtocol {
            center.addObserver(forName: name, object: scene, queue: .main) { [weak self] _ in
                // Delivered on the main queue (`queue: .main`), so the main actor's state is safe to touch here.
                MainActor.assumeIsolated {
                    self?.cover?.isHidden = hidden
                    if hidden { self?.showBrandNextTime() }
                }
            }
        }
    }
}

extension View {
    /// The privacy cover over this app and everything it presents while the scene is not active
    /// (`PrivacyCoverPresenter`).
    func privacyCover() -> some View {
        background(PrivacyCoverPresenter().frame(width: 0, height: 0))
    }
}
