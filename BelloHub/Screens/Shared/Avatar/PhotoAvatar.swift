//
//  PhotoAvatar.swift
//  BelloHub
//

import SwiftUI

/// The avatar of someone in the vault, her or a client: `Avatar` with the photo she set (PHOTO-1), or the initials when
/// there is none. Up to 56 pt it shows the shared small image (lists, agenda, Home rows); larger circles (the next
/// visit, the client record) read the full photo scaled to their size, so they stay sharp. Without
/// `AvatarPhotoService` in the environment (previews) it is the plain avatar.
struct PhotoAvatar: View {
    let name: String
    /// The client's id, or her profile's id; nil before her profile exists.
    let ownerID: UUID?
    var size: CGFloat = 44

    @State private var large: LargeImage?
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(\.displayScale) private var displayScale

    /// The largest circle the shared 160 px thumbnail stays sharp in at 3x.
    private static let thumbnailMaxSize: CGFloat = 56

    private var version: UUID? {
        ownerID.flatMap { photos?.version(of: $0) }
    }

    var body: some View {
        Avatar(name: name, id: ownerID?.uuidString ?? name, size: size, photo: photo)
            .task(id: version) { await load() }
    }

    private var photo: Image? {
        guard let ownerID, let version, let photos else { return nil }
        if size > Self.thumbnailMaxSize, let large, large.version == version { return large.image }
        return photos.thumbnail(for: ownerID)
    }

    private func load() async {
        guard let ownerID, let version, let photos else {
            large = nil
            return
        }
        await photos.loadThumbnail(for: ownerID)
        guard size > Self.thumbnailMaxSize, large?.version != version else { return }
        if let image = await photos.image(for: ownerID, maxPixelSide: size * displayScale) {
            large = LargeImage(version: version, image: image)
        }
    }

    private struct LargeImage {
        let version: UUID
        let image: Image
    }
}

#if DEBUG
#Preview {
    HStack {
        PhotoAvatar(name: "Ana Costa", ownerID: UUID())
        PhotoAvatar(name: "Bia Lima", ownerID: UUID(), size: 100)
    }
    .environment(AvatarPhotoService(vault: VaultService(repository: nil)))
}
#endif
