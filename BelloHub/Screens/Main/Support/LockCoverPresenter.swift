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
/// (`AppLockService.lockNow`).
///
/// Nothing under the cover can be reached (SEC-2, docs/06 section 4.4): the app's window is hidden from VoiceOver,
/// Switch Control and Speak Screen (`accessibilityElementsHidden`), takes no touch, focus or key press
/// (`isUserInteractionEnabled`, which also keeps Full Keyboard Access and a hardware keyboard's Return off its
/// buttons), and its keyboard is put away. The cover is the key window, so key commands reach only the Locked screen.
struct LockCoverPresenter<Content: View>: UIViewRepresentable {
    let isPresented: Bool
    let content: Content

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WindowAnchor {
        let anchor = WindowAnchor()
        anchor.isUserInteractionEnabled = false
        let coordinator = context.coordinator
        // Not in a window on the first pass: what was asked for then is applied once it is.
        anchor.windowDidAttach = { [weak coordinator, weak anchor] in
            guard let coordinator, let anchor else { return }
            coordinator.apply(anchor: anchor)
        }
        return anchor
    }

    func updateUIView(_ anchor: WindowAnchor, context: Context) {
        context.coordinator.request(isPresented: isPresented, content: content)
        context.coordinator.apply(anchor: anchor)
    }

    static func dismantleUIView(_ anchor: WindowAnchor, coordinator: Coordinator) {
        coordinator.hide()
    }

    /// Owns the cover window while it is up.
    @MainActor
    final class Coordinator {
        private var cover: UIWindow?
        private var host: UIHostingController<Content>?
        /// The app's window it covers, kept so `hide` gives it back even when the anchor has already left it (a
        /// sign-out from the cover tears the app down first; reading `anchor.window` then left the next screen hidden
        /// from VoiceOver).
        private weak var appWindow: UIWindow?
        private var wantsCover = false
        private var content: Content?

        func request(isPresented: Bool, content: Content) {
            wantsCover = isPresented
            self.content = content
        }

        func apply(anchor: UIView) {
            guard wantsCover, let content else {
                hide()
                return
            }
            guard let window = anchor.window, let scene = window.windowScene else { return }
            if let host {
                host.rootView = content
                return
            }
            // The keyboard of a field in an open sheet would stay above the cover; the field keeps its text.
            window.endEditing(true)
            let host = UIHostingController(rootView: content)
            host.view.accessibilityViewIsModal = true
            let cover = UIWindow(windowScene: scene)
            cover.windowLevel = .alert + 1
            cover.rootViewController = host
            window.accessibilityElementsHidden = true
            window.isUserInteractionEnabled = false
            cover.makeKeyAndVisible()
            self.host = host
            self.cover = cover
            appWindow = window
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }

        func hide() {
            guard let cover else { return }
            cover.isHidden = true
            self.cover = nil
            host = nil
            if let appWindow {
                appWindow.accessibilityElementsHidden = false
                appWindow.isUserInteractionEnabled = true
                appWindow.makeKey()
            }
            appWindow = nil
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
