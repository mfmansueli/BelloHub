//
//  WindowAnchor.swift
//  BelloHub
//

import UIKit

/// A view with no size that says when it reaches a window: how the cover windows (`LockCoverPresenter`,
/// `PrivacyCoverPresenter`) find the app's window and its scene from inside SwiftUI.
final class WindowAnchor: UIView {
    var windowDidAttach: (@MainActor () -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { windowDidAttach?() }
    }
}
