//
//  ClientPhotoOffer.swift
//  BelloHub
//

import Foundation

/// A photo a client sent while she already has one (D177): her record asks "Use the new photo?". It lives in memory
/// only, like a check-in, and its item stays sealed on the server until she answers (or its 30 days run out), so
/// nothing new is stored for a photo she may never want.
struct ClientPhotoOffer: Identifiable, Equatable, Sendable {
    /// The mailbox item's id.
    let id: String
    let clientID: UUID
    /// The JPEG the client sent, checked (`AvatarJPEGCheck`); it goes through the avatar pipeline only if she uses it.
    let photo: Data
    let receivedAt: Date
}
