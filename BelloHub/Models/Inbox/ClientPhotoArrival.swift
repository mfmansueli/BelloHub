//
//  ClientPhotoArrival.swift
//  BelloHub
//

import Foundation

/// What happens to a photo a client sent after booking (D177, D206). Pure, so the rule is tested without a vault:
/// - her client for sure (her own visit of the item's booking, `MailboxClientMatcher`): with no photo it becomes her
///   photo at once; with one, the new one waits as an offer, on her record and in Alerts;
/// - a client it only looks like (an unproven phone, D82): it waits in Alerts as "Is this {client}?", and nothing is
///   kept until she says yes;
/// - nobody yet (the booking has not reached this phone): it stays on the server and is tried again on the next sync;
/// - an item already handled (its acknowledgement was lost) is never applied twice.
enum ClientPhotoArrival: Equatable {
    case setAsPhoto(clientID: UUID)
    case offer(clientID: UUID)
    case ask(clientID: UUID)
    case wait
    case alreadyHandled

    static func decide(
        sure: UUID?, likely: UUID?, alreadyHandled: Bool, clientHasPhoto: (UUID) -> Bool
    ) -> ClientPhotoArrival {
        if alreadyHandled { return .alreadyHandled }
        if let sure { return clientHasPhoto(sure) ? .offer(clientID: sure) : .setAsPhoto(clientID: sure) }
        if let likely { return .ask(clientID: likely) }
        return .wait
    }

    /// The offers after `new` arrived: one per client, the newest. Returns the offers to keep and the ids of the
    /// ones it replaced (they leave the server).
    static func offers(adding new: ClientPhotoOffer, to current: [ClientPhotoOffer])
        -> (kept: [ClientPhotoOffer], replaced: [String]) {
        let older = current.filter { $0.clientID == new.clientID && $0.id != new.id }
        let others = current.filter { $0.clientID != new.clientID }
        return (others + [new], older.map(\.id))
    }

    /// D206: the offers whose item is still on the server. Her other iPhone answered the rest (its answer deleted the
    /// item), so they leave this one too and are never asked twice.
    static func stillOnServer(_ offers: [ClientPhotoOffer], itemIDs: Set<String>) -> [ClientPhotoOffer] {
        offers.filter { itemIDs.contains($0.id) }
    }}
