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
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts
    @Environment(\.photoPostTools) private var tools

    var body: some View {
        PhotoPostContentView(
            request: request, vault: vault, name: profile.profile?.publicName ?? "",
            tools: tools ?? .make(defaults: .standard), toasts: toasts
        )
        // A full-screen cover draws its own toasts: the screens beneath are hidden.
        .toastHost(inPresentation: true)
    }
}
