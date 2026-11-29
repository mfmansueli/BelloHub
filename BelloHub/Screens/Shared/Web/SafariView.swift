//
//  SafariView.swift
//  BelloHub
//

import SafariServices
import SwiftUI

/// Her live booking page as clients see it, inside the app (`SFSafariViewController`): she checks it and comes back
/// with Done, without leaving Bello Hub. SwiftUI has no in-app browser of its own on iOS 26 (`openURL` leaves the
/// app), so this is the one UIKit wrapper for it. Presented as a full-screen cover; Done closes it.
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator {
        Coordinator(onDone: { dismiss() })
    }

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .done
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, SFSafariViewControllerDelegate {
        private let onDone: @MainActor () -> Void

        init(onDone: @escaping @MainActor () -> Void) {
            self.onDone = onDone
        }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onDone()
        }
    }
}

extension View {
    /// Shows `url` in the in-app browser while `isPresented` is true.
    func safariCover(isPresented: Binding<Bool>, url: URL?) -> some View {
        systemFullScreenCover(isPresented: isPresented) {
            if let url { SafariView(url: url).ignoresSafeArea() }
        }
    }
}
