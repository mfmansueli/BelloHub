//
//  MailboxClientPhotoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UIKit

/// A photo the client sent after booking (D177), sealed as an `avatar` item: it becomes her photo when she has none,
/// waits as an offer when she has one, is applied once only, and never rings.
@MainActor
@Suite("MailboxService client photos")
struct MailboxClientPhotoTests {
    private static let firstID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000021"
    private static let secondID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000022"

    /// The rig with the avatar service wired as `AppDependencies` wires it. The service is returned so the test keeps
    /// it alive to the end (`withExtendedLifetime` in each `defer`): the mailbox only holds it weakly.
    private func makeRig(withVisit: Bool = true) async throws -> (MailboxRig, AvatarPhotoService) {
        let rig = try await MailboxRig.make(withVisit: withVisit)
        let photos = AvatarPhotoService(vault: rig.inbox.vault)
        rig.mailbox.avatarPhotos = photos
        return (rig, photos)
    }

    private func makeItem(
        _ rig: MailboxRig, id: String = firstID, photo: Data = TestJPEG.make(), bookingID: String = MailboxRig.bookingID
    ) throws -> MailboxItem {
        let payload: [String: Any] = [
            "schema": 1, "bookingId": bookingID, "photoJpeg": photo.base64EncodedString(),
            "submittedAt": "2026-10-01T14:00:00.000Z", "_pad": "  "
        ]
        return MailboxRig.item(try rig.keys.seal(payload, kind: .avatar, itemId: id), kind: .avatar, id: id)
    }

    private func photoID(_ rig: MailboxRig) async throws -> UUID? {
        try await rig.vaultRepository().allAvatarPhotos().first { $0.ownerID == rig.clientID }?.id
    }

    @Test("A client with no photo: the one she sent becomes her photo at once, acknowledged, with no alert")
    func becomesHerPhoto() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setMailbox([try makeItem(rig)])

        await rig.start()

        #expect(try await photoID(rig) != nil)
        #expect(rig.mailbox.photoOffers.isEmpty)
        #expect(rig.mailbox.undecryptable.isEmpty)
        #expect(rig.notifier.posts.isEmpty, "a photo never rings")
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes == ["acknowledgeMailboxItem:\(Self.firstID)"] })
        let stored = try #require(try await rig.vaultRepository().avatarPhotoData(ownerID: rig.clientID))
        let image = try #require(UIImage(data: stored.image))
        #expect(max(image.size.width, image.size.height) <= 1024, "it went through the avatar pipeline")
    }

    @Test("A client who has a photo keeps it; the new one waits as an offer and stays on the server")
    func offeredWhenSheHasOne() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        try await photos.setPhoto(TestJPEG.make(color: .systemRed), for: rig.clientID)
        let before = try await photoID(rig)
        await rig.repository.setMailbox([try makeItem(rig)])

        await rig.start()

        let offer = try #require(rig.mailbox.photoOffer(for: rig.clientID))
        #expect(offer.id == Self.firstID)
        #expect(try await photoID(rig) == before, "her photo stays until she chooses")
        #expect(await rig.repository.writes.isEmpty, "the offer is not acknowledged before she answers")
        #expect(rig.notifier.posts.isEmpty)
    }

    @Test("Use: the new photo replaces hers and the item leaves the server")
    func useReplaces() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        try await photos.setPhoto(TestJPEG.make(color: .systemRed), for: rig.clientID)
        let before = try await photoID(rig)
        await rig.repository.setMailbox([try makeItem(rig)])
        await rig.start()

        let failure = await rig.mailbox.usePhotoOffer(id: Self.firstID)

        #expect(failure == nil)
        #expect(rig.mailbox.photoOffers.isEmpty)
        #expect(try await photoID(rig) != before)
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes == ["acknowledgeMailboxItem:\(Self.firstID)"] })
    }

    @Test("Not now: her photo stays, the offer leaves and does not come back on the next sync")
    func notNowLetsItGo() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        try await photos.setPhoto(TestJPEG.make(color: .systemRed), for: rig.clientID)
        let before = try await photoID(rig)
        await rig.repository.setWriteFailure(.unreachable)
        await rig.repository.setMailbox([try makeItem(rig)])
        await rig.start()

        rig.mailbox.dismissPhotoOffer(id: Self.firstID)
        await rig.mailbox.syncAsync()

        #expect(rig.mailbox.photoOffers.isEmpty, "the item is still on the server, but she already answered")
        #expect(try await photoID(rig) == before)
    }

    @Test("Seen again on the next sync (the acknowledge was lost), a photo already applied is not offered back")
    func appliedOnce() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setWriteFailure(.unreachable)
        await rig.repository.setMailbox([try makeItem(rig)])
        await rig.start()
        let applied = try await photoID(rig)

        await rig.mailbox.syncAsync()

        #expect(applied != nil)
        #expect(try await photoID(rig) == applied)
        #expect(rig.mailbox.photoOffers.isEmpty)
    }

    @Test("Two photos for one booking: the first becomes her photo, the second is offered")
    func twoPhotos() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setMailbox([
            try makeItem(rig), try makeItem(rig, id: Self.secondID, photo: TestJPEG.make(color: .systemBlue))
        ])

        await rig.start()

        // Under load the sync can outlast the rig's own wait: the first photo is saved and the second not read yet
        // (overnight run 2026-12-06). So the test waits for what it proves, not for a fixed time.
        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { mailbox.photoOffers.map(\.id) == [Self.secondID] })
        #expect(try await photoID(rig) != nil)
    }

    @Test("Bytes that are not a usable JPEG, or a booking other than the item's, leave quietly")
    func dropsWhatIsNotUsable() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setMailbox([
            try makeItem(rig, photo: Data(repeating: 7, count: 500)),
            try makeItem(rig, id: Self.secondID, bookingID: "bk-other")
        ])

        await rig.start()

        #expect(try await photoID(rig) == nil)
        #expect(rig.mailbox.photoOffers.isEmpty)
        #expect(rig.mailbox.undecryptable.isEmpty, "a photo never asks the client to send it again")
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.count == 2 })
    }

    @Test("D206: the photo takes the item's id, so her other iPhone filing the same item makes the same record")
    func sameIDOnEveryDevice() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setMailbox([try makeItem(rig)])

        await rig.start()

        #expect(try await photoID(rig) == MailboxItemUUID.make(itemID: Self.firstID))
    }

    @Test("D206: an offer her other iPhone answered leaves with its item on the next sync")
    func answeredOnTheOtherIPhone() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        try await photos.setPhoto(TestJPEG.make(color: .systemRed), for: rig.clientID)
        await rig.repository.setMailbox([try makeItem(rig)])
        await rig.start()
        #expect(rig.mailbox.photoOffers.map(\.id) == [Self.firstID])

        await rig.repository.setMailbox([])
        await rig.mailbox.syncAsync()

        #expect(rig.mailbox.photoOffers.isEmpty)
    }

    @Test("D206: a photo that only looks like hers waits in Alerts, not on her record; Yes makes it her photo")
    func likelyWaitsForHerYes() async throws {
        let (rig, photos) = try await makeRig(withVisit: false)
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.start()
        rig.mailbox.photoOffers = [ClientPhotoOffer(
            id: Self.firstID, clientID: rig.clientID, photo: TestJPEG.make(), receivedAt: TestClock.now,
            isSure: false, bookingID: "bk-unproven"
        )]
        #expect(rig.mailbox.photoOffer(for: rig.clientID) == nil, "her record asks only about her own photo")
        let alerts = MailboxAlerts.make(
            messages: [], undecryptable: [], imports: [], clientNames: [rig.clientID: "Ana Costa"],
            photoOffers: rig.mailbox.photoOffers
        )
        #expect(alerts.photos.map(\.isSure) == [false])

        await rig.mailbox.confirmPhotoOffer(id: Self.firstID)

        #expect(try await photoID(rig) == MailboxItemUUID.make(itemID: Self.firstID))
        #expect(rig.mailbox.photoOffers.isEmpty)
    }

    @Test("D206: a photo that only looked like hers becomes hers once her visit of its booking is on the phone")
    func likelyBecomesSure() async throws {
        let (rig, photos) = try await makeRig()
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.start()
        await rig.repository.setMailbox([try makeItem(rig)])
        // Waiting, so the sync leaves the item itself alone: only the offer's own new match can file it.
        rig.mailbox.photoOffers = [ClientPhotoOffer(
            id: Self.firstID, clientID: rig.clientID, photo: TestJPEG.make(), receivedAt: TestClock.now,
            isSure: false, bookingID: MailboxRig.bookingID
        )]

        await rig.mailbox.syncAsync()

        #expect(try await photoID(rig) != nil)
        #expect(rig.mailbox.photoOffers.isEmpty)
    }

    @Test("No client for its booking yet: it waits on the server and becomes her photo once her visit is here")
    func waitsForHerVisit() async throws {
        let (rig, photos) = try await makeRig(withVisit: false)
        defer { withExtendedLifetime(photos) { rig.cleanUp() } }
        await rig.repository.setMailbox([try makeItem(rig)])
        await rig.start()
        #expect(try await photoID(rig) == nil)
        #expect(await rig.repository.writes.isEmpty)
        #expect(rig.mailbox.undecryptable.isEmpty)

        try await rig.addVisit()
        await rig.mailbox.syncAsync()

        #expect(try await photoID(rig) != nil)
    }
}
