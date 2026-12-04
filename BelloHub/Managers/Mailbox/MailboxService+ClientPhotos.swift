//
//  MailboxService+ClientPhotos.swift
//  BelloHub
//

import Foundation

/// A photo the client sent from the booking page after booking (D177). The server tied the item to one booking; the
/// phone works out whose it is the way a health form does (`MailboxClientResolver`), and only a sure match is used.
/// A client with no photo gets it at once, through the same pipeline as a photo she takes (`AvatarPhotoService`:
/// 1024 px at most, re-encoded, no metadata, sealed in the vault). A client who has one keeps it; the new one waits on
/// her record as an offer ("Use the new photo?"), in memory, and its item stays sealed on the server until she
/// answers. Nothing rings and no toast names anyone: a photo is not worth a notice (D67). A photo that does not open,
/// does not read or is not a usable picture leaves the server quietly; asking the client to send it again is not
/// worth it either.
extension MailboxService {
    func processClientPhoto(_ plaintext: Data, item: MailboxItem) async {
        // SEC-03: the booking inside the envelope must be the one the server tied the item to.
        guard let payload = try? AvatarPayload.decode(plaintext), payload.bookingId == item.bookingId,
              AvatarJPEGCheck.isUsable(payload.photoJpeg)
        else { return closePhotoItem(item.id) }
        guard let repository = vault.repository, let avatarPhotos else { return }
        do {
            // Nobody sure yet (the booking has not reached this phone): tried again on the next sync.
            guard let clientID = try await resolver.find(bookingID: item.bookingId).match?.clientID else { return }
            let hasPhoto = try await repository.allAvatarPhotos().contains { $0.ownerID == clientID }
            let arrival = ClientPhotoArrival.decide(
                clientHasPhoto: hasPhoto, alreadyHandled: handledPhotoItems.contains(item.id)
            )
            switch arrival {
            case .alreadyHandled:
                return
            case .setAsPhoto:
                await setPhoto(payload.photoJpeg, clientID: clientID, itemID: item.id, using: avatarPhotos)
            case .offer:
                let offer = ClientPhotoOffer(
                    id: item.id, clientID: clientID, photo: payload.photoJpeg, receivedAt: item.createdAt
                )
                let next = ClientPhotoArrival.offers(adding: offer, to: photoOffers)
                photoOffers = next.kept
                for replaced in next.replaced { closePhotoItem(replaced) }
            }
        } catch {
            report(error)
        }
    }

    // MARK: - Her answers

    /// The newest photo waiting for `clientID`, for her record's "Use the new photo?".
    func photoOffer(for clientID: UUID) -> ClientPhotoOffer? {
        photoOffers.last { $0.clientID == clientID }
    }

    /// "Use": the new photo replaces hers. Nil when it worked; the failure otherwise (a photo that cannot be used
    /// leaves with its offer; one that could not be saved stays, so she can try again).
    func usePhotoOffer(id: String) async -> AvatarPhotoFailure? {
        guard let offer = photoOffers.first(where: { $0.id == id }), let avatarPhotos else { return .notSaved }
        do throws(AvatarPhotoFailure) {
            try await avatarPhotos.setPhoto(offer.photo, for: offer.clientID)
        } catch {
            if error == .unusable { dismissPhotoOffer(id: id) }
            return error
        }
        dismissPhotoOffer(id: id)
        return nil
    }

    /// "Not now", or the offer was used: it leaves the record and the server.
    func dismissPhotoOffer(id: String) {
        photoOffers.removeAll { $0.id == id }
        closePhotoItem(id)
    }

    // MARK: - Items

    /// The item waits on her record, or was already applied or answered: the sync leaves it alone.
    func isWaitingOrHandledPhoto(_ itemID: String) -> Bool {
        photoOffers.contains { $0.id == itemID } || handledPhotoItems.contains(itemID)
    }

    /// Done with a photo item (applied, answered or unusable): remembered by id so it is never applied twice, and
    /// deleted from the server.
    func closePhotoItem(_ itemID: String) {
        if !handledPhotoItems.contains(itemID) {
            handledPhotoItems.append(itemID)
            persist()
        }
        queue.enqueue(.acknowledgeMailboxItem(itemId: itemID))
    }

    private func setPhoto(_ photo: Data, clientID: UUID, itemID: String, using avatarPhotos: AvatarPhotoService) async {
        do throws(AvatarPhotoFailure) {
            try await avatarPhotos.setPhoto(photo, for: clientID)
        } catch {
            // Not saved (the vault is busy or closed): the next sync tries again. Unusable: it leaves.
            if error == .unusable { closePhotoItem(itemID) }
            return
        }
        closePhotoItem(itemID)
    }
}
