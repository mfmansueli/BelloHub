//
//  OrientationLock.swift
//  BelloHub
//

import Observation
import UIKit

/// Keeps Bello Hub in one orientation while a screen needs it: portrait for the camera, whose 3:4 frame and saved
/// photo are portrait and whose live preview does not turn with the phone (VISIT-2 item 31), and for client mode
/// (P4); landscape for the client's signature in client mode (F9e-assinar, D241), which turns the screen by itself and
/// back after "Done". The app delegate reads `mask`; a singleton because the delegate sits outside the view tree.
@MainActor
@Observable
final class OrientationLock {
    static let shared = OrientationLock()

    /// What the app allows now. The default matches the Info.plist (portrait and both landscapes).
    private(set) var mask: UIInterfaceOrientationMask = .allButUpsideDown
    /// UI tests (`-uiTesting`, DEBUG) record the orientation asked for without turning the simulator, whose rotation
    /// makes a run slow and flaky; the screen says what it asked for instead (`clientMode.debug.orientation`). A real
    /// iPhone always turns (the owner's device session checks it).
    @ObservationIgnored var simulatesRotation = false

    private init() {
        #if DEBUG
        simulatesRotation = LaunchOptions.current.isUITesting
        #endif
    }

    /// Turns the app to portrait (when it is not already) and keeps it there until `unlock()`.
    func lockPortrait() { apply(.portrait) }

    /// Turns the app to landscape, the side the phone is held on, and keeps it there until another lock or `unlock()`.
    func lockLandscape() { apply(.landscape) }

    func unlock() { apply(.allButUpsideDown) }

    /// Whether landscape is what the app asks for now.
    var isLandscape: Bool { mask == .landscape }

    // MARK: - Private

    private func apply(_ newMask: UIInterfaceOrientationMask) {
        guard newMask != mask else { return }
        mask = newMask
        guard !simulatesRotation else { return }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows {
                window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            }
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: newMask))
        }
    }
}
