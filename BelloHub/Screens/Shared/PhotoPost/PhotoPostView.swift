//
//  PhotoPostView.swift
//  BelloHub
//

import SwiftUI

/// The post editor (D143j-l), shown with `.belloFullScreenCover(item:)` from the client's photos, the visit's details
/// and the saved visit's next steps. It reads the services from the environment and hands them to
/// `PhotoPostContentView`, which owns the ViewModel.
struct PhotoPostView: View {
    let request: PhotoPostRequest
    /// The post was put in Photos.
    var onSaved: () -> Void = {}
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts
    @Environment(\.photoPostTools) private var tools

    var body: some View {
        PhotoPostContentView(
            request: request, vault: vault, profile: profile, tools: tools ?? .make(defaults: .standard),
            toasts: toasts, onSaved: onSaved
        )
        // A full-screen cover draws its own toasts: the screens beneath are hidden.
        .toastHost(inPresentation: true)
    }
}
