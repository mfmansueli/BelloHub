//
//  OrientationLock.swift
//  BelloHub
//

import UIKit

/// Keeps Bello Hub in portrait while a screen needs it: the camera, whose 3:4 frame and saved photo are portrait and
/// whose live preview does not turn with the phone (VISIT-2 item 31). The app delegate reads `mask`; a singleton
/// because the delegate sits outside the view tree.
@MainActor
final class OrientationLock {
    static let shared = OrientationLock()

    /// What the app allows now. The default matches the Info.plist (portrait and both landscapes).
    private(set) var mask: UIInterfaceOrientationMask = .allButUpsideDown

    private init() {}

    /// Turns the app to portrait (when it is not already) and keeps it there until `unlock()`.
    func lockPortrait() { apply(.portrait) }

    func unlock() { apply(.allButUpsideDown) }

    // MARK: - Private

    private func apply(_ newMask: UIInterfaceOrientationMask) {
        guard newMask != mask else { return }
        mask = newMask
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows {
                window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            }
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: newMask))
        }
    }
}
