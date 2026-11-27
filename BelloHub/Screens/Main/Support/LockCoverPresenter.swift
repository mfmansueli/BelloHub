//
//  LockCoverPresenter.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// Shows `content` in a window of its own, above the app's window, while `isPresented`. A sheet, a dialog or a
/// full-screen cover is presented by UIKit above the root view, so neither a SwiftUI overlay nor a stage switch can
/// cover it; a stage switch also tore the app down, and a sheet she was typing in was gone after Face ID. With this
/// window the Locked screen covers everything and the app under it stays as it was, what she typed included (WCAG
/// 2.2.5, docs/plans/accessibility-excellence.md section 2.5). The vault keys still leave memory at the lock
/// (`AppLockService.lockNow`) and the app's window is hidden from VoiceOver, Switch Control and the keyboard until she
/// unlocks.
struct LockCoverPresenter<Content: View>: UIViewRepresentable {
    let isPresented: Bool
    let content: Content

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> Anchor {
        let anchor = Anchor()
        anchor.isUserInteractionEnabled = false
        let coordinator = context.coordinator
        // Not in a window on the first pass: what was asked for then is applied once it is.
        anchor.windowDidAttach = { [weak coordinator, weak anchor] in
            guard let coordinator, let anchor else { return }
            coordinator.apply(anchor: anchor)
        }
        return anchor
    }

    func updateUIView(_ anchor: Anchor, context: Context) {
        context.coordinator.request(isPresented: isPresented, content: content)
        context.coordinator.apply(anchor: anchor)
    }

    static func dismantleUIView(_ anchor: Anchor, coordinator: Coordinator) {
        coordinator.hide(anchor: anchor)
    }

    /// A view with no size that knows when it reaches the app's window.
    final class Anchor: UIView {
        var windowDidAttach: (@MainActor () -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window != nil { windowDidAttach?() }
        }
    }

    /// Owns the cover window while it is up.
    @MainActor
    final class Coordinator {
        private var cover: UIWindow?
        private var host: UIHostingController<Content>?
        private var wantsCover = false
        private var content: Content?

        func request(isPresented: Bool, content: Content) {
            wantsCover = isPresented
            self.content = content
        }

        func apply(anchor: UIView) {
            guard wantsCover, let content else {
                hide(anchor: anchor)
                return
            }
            guard let appWindow = anchor.window, let scene = appWindow.windowScene else { return }
            if let host {
                host.rootView = content
                return
            }
            // The keyboard of a field in an open sheet would stay above the cover; the field keeps its text.
            appWindow.endEditing(true)
            let host = UIHostingController(rootView: content)
            host.view.accessibilityViewIsModal = true
            let cover = UIWindow(windowScene: scene)
            cover.windowLevel = .alert + 1
            cover.rootViewController = host
            appWindow.accessibilityElementsHidden = true
            cover.makeKeyAndVisible()
            self.host = host
            self.cover = cover
        }

        func hide(anchor: UIView) {
            guard let cover else { return }
            cover.isHidden = true
            self.cover = nil
            host = nil
            anchor.window?.accessibilityElementsHidden = false
            anchor.window?.makeKey()
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }
    }
}

extension View {
    /// The Locked screen over this view and everything it presents, without tearing it down (`LockCoverPresenter`).
    func lockCover(isPresented: Bool, @ViewBuilder content: () -> some View) -> some View {
        background(LockCoverPresenter(isPresented: isPresented, content: content()).frame(width: 0, height: 0))
    }
}
