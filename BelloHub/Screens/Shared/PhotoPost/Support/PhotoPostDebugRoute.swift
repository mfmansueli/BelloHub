//
//  PhotoPostDebugRoute.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// `-uiRoute photoPost`: opens the post editor full screen over an empty page, as the app does, with the photos
/// `PhotoPostUITestSeeding` puts in the vault. DEBUG only; it never ships.
struct PhotoPostDebugRoute: View {
    @State private var request: PhotoPostRequest?
    @Environment(VaultService.self) private var vault

    var body: some View {
        Palette.bg
            .ignoresSafeArea()
            .overlay {
                // Opens it again, so a test sees what the editor remembers.
                Button { Task { await open() } } label: { Text(verbatim: "Open the post") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("photoPost.debug.open")
            }
            .belloFullScreenCover(item: $request) { PhotoPostView(request: $0) }
            .task {
                await PhotoPostUITestSeeding.seed(vault)
                await open()
            }
    }

    private func open() async {
        let clientID = UITestSeeding.healthClientID
        let photos = (try? await vault.repository?.photos(for: clientID)) ?? []
        request = PhotoPostRequest(clientID: clientID, procedure: PhotoPostUITestSeeding.procedure, photos: photos)
    }
}
#endif
