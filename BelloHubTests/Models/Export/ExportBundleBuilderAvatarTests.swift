//
//  ExportBundleBuilderAvatarTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// PHOTO-1: Export all data carries the avatar photos with the other photos, and only when she asks for photos.
@Suite("ExportBundleBuilder: avatar photos")
struct ExportBundleBuilderAvatarTests {
    private let builder = ExportBundleBuilder(
        formatters: Formatters(locale: Locale(identifier: "en_US"), timeZone: .gmt, currencyCode: "EUR"),
        locale: Locale(identifier: "en"), now: TestClock.now
    )

    private func makeSnapshot() -> ExportSnapshot {
        let ana = Client(name: "Ana Costa", createdAt: TestClock.days(-3))
        let profile = ProfessionalProfile(
            displayName: "Maria Silva", businessName: "Glow Studio", regionCode: "BR",
            timeZoneID: "America/Sao_Paulo", currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now
        )
        var snapshot = ExportSnapshot()
        snapshot.profile = profile
        snapshot.clients = [ana]
        let bytes = PhotoData(image: Data([0xFF, 0xD8, 1]), thumbnail: Data([0xFF, 0xD8, 2]))
        snapshot.avatarPhotos = [
            (AvatarPhoto(id: UUID(), ownerID: ana.id, updatedAt: TestClock.now), bytes),
            (AvatarPhoto(id: UUID(), ownerID: profile.id, updatedAt: TestClock.now), bytes)
        ]
        return snapshot
    }

    @Test("A client's photo sits in her folder and hers at the top of photos/, full size")
    func entries() {
        let entries = builder.entries(makeSnapshot(), pdf: Data(), contents: ExportContents(includesPhotos: true))
        let photos = entries.filter { $0.name.hasPrefix("photos/") }

        #expect(photos.map(\.name) == ["photos/Ana Costa/profile-photo.jpg", "photos/profile-photo.jpg"])
        #expect(photos.allSatisfy { $0.data == Data([0xFF, 0xD8, 1]) })
    }

    @Test("The whole photo kept for reframing goes next to its square")
    func originals() {
        var snapshot = makeSnapshot()
        let ana = snapshot.avatarPhotos[0].photo.ownerID
        snapshot.avatarOriginals = [ana: Data([0xFF, 0xD8, 9])]

        let entries = builder.entries(snapshot, pdf: Data(), contents: ExportContents(includesPhotos: true))
        let photos = entries.filter { $0.name.hasPrefix("photos/") }

        #expect(photos.map(\.name) == [
            "photos/Ana Costa/profile-photo.jpg", "photos/Ana Costa/profile-photo-original.jpg",
            "photos/profile-photo.jpg"
        ])
        #expect(photos[1].data == Data([0xFF, 0xD8, 9]))
    }

    @Test("Without photos the archive has no avatar photo either")
    func withoutPhotos() {
        let entries = builder.entries(makeSnapshot(), pdf: Data(), contents: ExportContents(includesPhotos: false))

        #expect(!entries.contains { $0.name.hasPrefix("photos/") })
    }
}
