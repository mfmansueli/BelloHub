//
//  ClientPhotoArrival.swift
//  BelloHub
//

/// What happens to a photo a client sent after booking (D177). Pure, so the rule is tested without a vault:
/// a client with no photo gets it as her photo at once; a client who has one keeps it, and the new one waits as an
/// offer on her record; an item already handled (its acknowledgement was lost) is never applied twice.
enum ClientPhotoArrival: Equatable {
    case setAsPhoto
    case offer
    case alreadyHandled

    static func decide(clientHasPhoto: Bool, alreadyHandled: Bool) -> ClientPhotoArrival {
        if alreadyHandled { return .alreadyHandled }
        return clientHasPhoto ? .offer : .setAsPhoto
    }

    /// The offers after `new` arrived: one per client, the newest. Returns the offers to keep and the ids of the
    /// ones it replaced (they leave the server).
    static func offers(adding new: ClientPhotoOffer, to current: [ClientPhotoOffer])
        -> (kept: [ClientPhotoOffer], replaced: [String]) {
        let older = current.filter { $0.clientID == new.clientID && $0.id != new.id }
        let others = current.filter { $0.clientID != new.clientID }
        return (others + [new], older.map(\.id))
    }
}
