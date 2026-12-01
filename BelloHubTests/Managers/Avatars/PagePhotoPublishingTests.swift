//
//  PagePhotoPublishingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import CryptoKit
import Foundation
import Testing

/// WEB-1 / D109: only HER OWN avatar photo can reach the booking page; a client's photo has no way into the payload.
@Suite("Page photo publishing")
@MainActor
struct PagePhotoPublishingTests {
    private let now = TestClock.now
    private let herBytes = Data("her-own-photo".utf8)
    private let clientBytes = Data("a-client-photo".utf8)

    private final class StubKeys: InboxKeyProviding {
        let key = InboxPublicKey(publicKey: Curve25519.KeyAgreement.PrivateKey().publicKey)
        func currentInboxPublicKey() throws -> InboxPublicKey { key }
    }

    private struct Rig {
        let repository: InMemoryClientRecordRepository
        let source: VaultPublishingSource
        let encoding: FakePagePhotoEncoding
        let profile: ProfessionalProfile
    }

    private func makeRig(showsPhoto: Bool = true) async -> Rig {
        let repository = InMemoryClientRecordRepository()
        let profile = makeProfessionalProfile()
        await repository.save(profile)
        var setup = BookingSetup.starter(now: now)
        setup.slug = "maria"
        setup.page.showsPhoto = showsPhoto
        await repository.save(setup)
        let encoding = FakePagePhotoEncoding()
        let source = VaultPublishingSource(
            vault: VaultService(repository: repository), keys: StubKeys(), catalogs: FakeHealthFormCatalogProvider(),
            pagePhotos: PagePhotoReader(encoding: encoding)
        )
        return Rig(repository: repository, source: source, encoding: encoding, profile: profile)
    }

    private func publishedPhoto(_ rig: Rig) async throws -> String? {
        PublishPayloads.profile(try await rig.source.inputs(now: now), now: now).profile.photo
    }

    private func save(_ bytes: Data, owner: UUID, in repository: InMemoryClientRecordRepository) async {
        await repository.saveAvatarPhoto(ownerID: owner, data: PhotoData(image: bytes, thumbnail: bytes))
    }

    @Test("Client avatar photos never reach the publish payload, even when she has no photo of her own")
    func clientPhotosNeverTravel() async throws {
        let rig = await makeRig()
        for _ in 0..<3 { await save(clientBytes, owner: UUID(), in: rig.repository) }

        let inputs = try await rig.source.inputs(now: now)
        #expect(inputs.ownPhotoJPEG == nil)
        #expect(try await publishedPhoto(rig) == nil)
        #expect(rig.encoding.calls == 0)

        await save(herBytes, owner: rig.profile.id, in: rig.repository)
        let photo = try #require(try await publishedPhoto(rig))
        #expect(photo == PagePhoto.dataURI(herBytes))
        #expect(!photo.contains(clientBytes.base64EncodedString()))
        let body = try JSONEncoder().encode(PublishPayloads.profile(try await rig.source.inputs(now: now), now: now))
        #expect(!(String(bytes: body, encoding: .utf8) ?? "").contains(clientBytes.base64EncodedString()))
    }

    @Test("Adding, changing and removing her photo changes the page; the same photo is encoded once")
    func republishes() async throws {
        let rig = await makeRig()
        #expect(try await publishedPhoto(rig) == nil)

        await save(herBytes, owner: rig.profile.id, in: rig.repository)
        #expect(try await publishedPhoto(rig) == PagePhoto.dataURI(herBytes))
        #expect(try await publishedPhoto(rig) == PagePhoto.dataURI(herBytes))
        #expect(rig.encoding.calls == 1)

        let newer = Data("her-new-photo".utf8)
        await save(newer, owner: rig.profile.id, in: rig.repository)
        #expect(try await publishedPhoto(rig) == PagePhoto.dataURI(newer))
        #expect(rig.encoding.calls == 2)

        await rig.repository.deleteAvatarPhoto(ownerID: rig.profile.id)
        #expect(try await publishedPhoto(rig) == nil)
    }

    @Test("The whole photo kept for reframing (PHOTO-2) never reaches the page: only her square is published")
    func originalNeverTravels() async throws {
        let rig = await makeRig()
        let original = Data("her-whole-original-photo".utf8)
        await rig.repository.saveAvatarPhoto(
            ownerID: rig.profile.id, data: PhotoData(image: herBytes, thumbnail: herBytes),
            original: .replace(AvatarPhotoOriginal(image: original, crop: CGRect(x: 0.2, y: 0, width: 0.6, height: 1)))
        )

        #expect(try await publishedPhoto(rig) == PagePhoto.dataURI(herBytes))
        let body = try JSONEncoder().encode(PublishPayloads.profile(try await rig.source.inputs(now: now), now: now))
        #expect(!(String(bytes: body, encoding: .utf8) ?? "").contains(original.base64EncodedString()))

        await rig.repository.saveAvatarPhoto(
            ownerID: rig.profile.id, data: PhotoData(image: clientBytes, thumbnail: clientBytes),
            original: .keep(crop: CGRect(x: 0, y: 0, width: 0.5, height: 1))
        )
        #expect(try await publishedPhoto(rig) == PagePhoto.dataURI(clientBytes), "a reframe publishes the new square")
    }

    @Test("With 'Show my photo' off her photo is not even read, and the page carries none")
    func offReadsNothing() async throws {
        let rig = await makeRig(showsPhoto: false)
        await save(herBytes, owner: rig.profile.id, in: rig.repository)

        #expect(try await publishedPhoto(rig) == nil)
        #expect(rig.encoding.calls == 0)
    }

    @Test("A photo that cannot be made small enough publishes the page without one")
    func unusablePhoto() async throws {
        let rig = await makeRig()
        rig.encoding.fails = true
        await save(herBytes, owner: rig.profile.id, in: rig.repository)

        #expect(try await publishedPhoto(rig) == nil)
    }
}
