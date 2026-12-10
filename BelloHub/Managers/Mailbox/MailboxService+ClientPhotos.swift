//
//  MailboxService+ClientPhotos.swift
//  BelloHub
//

import Foundation

/// A photo the client sent from the booking page after booking (D177). The server tied the item to one booking; the
/// phone works out whose it is the way a health form does (`MailboxClientResolver`, `ClientPhotoArrival`). For her
/// client for sure, a client with no photo gets it at once, through the same pipeline as a photo she takes
/// (`AvatarPhotoService`: 1024 px at most, re-encoded, no metadata, sealed in the vault, with the item's id so two
/// iPhones make one record, D206); a client who has one keeps it, and the new one waits as an offer ("Use the new
/// photo?") on her record and in Alerts. A photo that only looks like a client's waits in Alerts as "Is this
/// {client}?" (D206). Offers live in memory, their items stay sealed on the server until she answers, and an offer
/// her other iPhone answered leaves with its item. Nothing rings and no toast names anyone: a photo is not worth a
/// notice (D67). A photo that does not open, does not read or is not a usable picture leaves the server quietly;
/// asking the client to send it again is not worth it either.
extension MailboxService {
    func processClientPhoto(_ plaintext: Data, item: MailboxItem) async {
        // SEC-03: the booking inside the envelope must be the one the server tied the item to.
        guard let payload = try? AvatarPayload.decode(plaintext), payload.bookingId == item.bookingId,
              AvatarJPEGCheck.isUsable(payload.photoJpeg)
        else { return closePhotoItem(item.id) }
        guard vault.repository != nil, avatarPhotos != nil else { return }
        do {
            let finding = try await resolver.find(bookingID: item.bookingId)
            let offer = ClientPhotoOffer(
                id: item.id, clientID: finding.match?.clientID ?? finding.likely?.clientID ?? UUID(),
                photo: payload.photoJpeg, receivedAt: item.createdAt, bookingID: item.bookingId
            )
            await apply(offer, sure: finding.match?.clientID, likely: finding.likely?.clientID)
        } catch {
            report(error)
        }
    }

    /// D206: a photo that only looked like a client's is tried again on every sync (her answer to the booking's own
    /// "Is this {client}?" makes it sure), and an offer whose item left the server (her other iPhone answered it)
    /// leaves this one too.
    func refreshPhotoOffers(onServer itemIDs: Set<String>) async {
        photoOffers = ClientPhotoArrival.stillOnServer(photoOffers, itemIDs: itemIDs)
        for offer in photoOffers where !offer.isSure {
            guard let sure = try? await resolver.find(bookingID: offer.bookingID).match?.clientID else { continue }
            photoOffers.removeAll { $0.id == offer.id }
            await apply(offer, sure: sure, likely: nil)
        }
    }

    // MARK: - Her answers

    /// The newest photo waiting for `clientID`, for her record's "Use the new photo?". One that only looks like hers
    /// is asked in Alerts first.
    func photoOffer(for clientID: UUID) -> ClientPhotoOffer? {
        photoOffers.last { $0.clientID == clientID && $0.isSure }
    }

    /// D206: "It's {client}" in Alerts. The photo is hers from now on: it becomes her photo, or waits as "Use the new
    /// photo?" when she has one.
    func confirmPhotoOffer(id: String) async {
        guard let offer = photoOffers.first(where: { $0.id == id && !$0.isSure }) else { return }
        photoOffers.removeAll { $0.id == id }
        await apply(offer, sure: offer.clientID, likely: nil)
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

    private func apply(_ offer: ClientPhotoOffer, sure: UUID?, likely: UUID?) async {
        guard let repository = vault.repository, let avatarPhotos else { return }
        let owners: Set<UUID>
        do {
            owners = Set(try await repository.allAvatarPhotos().map(\.ownerID))
        } catch {
            return report(error)
        }
        let arrival = ClientPhotoArrival.decide(
            sure: sure, likely: likely, alreadyHandled: handledPhotoItems.contains(offer.id),
            clientHasPhoto: owners.contains
        )
        switch arrival {
        case .alreadyHandled, .wait:
            return
        case .setAsPhoto(let clientID):
            await setPhoto(offer.photo, clientID: clientID, itemID: offer.id, using: avatarPhotos)
        case .offer(let clientID), .ask(let clientID):
            var waiting = ClientPhotoOffer(
                id: offer.id, clientID: clientID, photo: offer.photo, receivedAt: offer.receivedAt,
                bookingID: offer.bookingID
            )
            if case .ask = arrival { waiting.isSure = false }
            let next = ClientPhotoArrival.offers(adding: waiting, to: photoOffers)
            photoOffers = next.kept
            for replaced in next.replaced { closePhotoItem(replaced) }
        }
    }

    private func setPhoto(_ photo: Data, clientID: UUID, itemID: String, using avatarPhotos: AvatarPhotoService) async {
        do throws(AvatarPhotoFailure) {
            try await avatarPhotos.setPhoto(photo, for: clientID, photoID: MailboxItemUUID.make(itemID: itemID))
        } catch {
            // Not saved (the vault is busy or closed): the next sync tries again. Unusable: it leaves.
            if error == .unusable { closePhotoItem(itemID) }
            return
        }
        closePhotoItem(itemID)
    }
}
