//
//  AvatarPhotoViewer.swift
//  BelloHub
//

import SwiftUI

/// The photo of a client's avatar, full screen (PHOTO-1): opened from the record's header with the system zoom
/// transition, pinched or double-tapped to zoom, closed with Close or a swipe down. It shares nothing and offers no
/// Save: the photo stays in the vault.
struct AvatarPhotoViewer: View {
    let ownerID: UUID
    let name: String

    @State private var image: Image?
    @State private var didLoad = false
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.bg)
                .navigationTitle(Text(verbatim: name))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("avatarPhoto.viewer.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task(id: photos?.version(of: ownerID)) { await load() }
        .accessibilityIdentifier("avatarPhoto.viewer")
    }

    @ViewBuilder
    private var content: some View {
        if let image {
            ZoomableContainer(label: label, identifier: "avatarPhoto.viewer.photo") {
                image.resizable().scaledToFit().accessibilityIgnoresInvertColors()
            }
        } else if didLoad {
            // Removed on her other iPhone while this was open, or not readable now.
            EmptyState(
                icon: .image, title: Text("recordHistory.photo.missing.title"),
                message: Text("recordHistory.photo.missing.message")
            )
            .accessibilityIdentifier("avatarPhoto.viewer.empty")
            .centeredOnScreen()
        } else {
            ProgressView()
                .accessibilityLabel(Text("avatarPhoto.viewer.loading"))
                .accessibilityIdentifier("avatarPhoto.viewer.loading")
        }
    }

    private var label: Text {
        let resource = LocalizedStringResource("avatarPhoto.viewer.label", defaultValue: "Photo of \(name)")
        return Text(spoken: resource, locale: locale)
    }

    private func load() async {
        image = await photos?.image(for: ownerID)
        didLoad = true
    }
}
