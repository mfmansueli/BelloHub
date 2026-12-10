//
//  ClientPhotoOffer.swift
//  BelloHub
//

import Foundation

/// A photo a client sent that waits for her (D177, D206): "Use the new photo?" when she already has one, or "Is this
/// {client}?" in Alerts when the photo only looks like that client's (`isSure` false). It lives in memory only, like a
/// check-in, and its item stays sealed on the server until she answers (or its 30 days run out), so nothing new is
/// stored for a photo she may never want.
struct ClientPhotoOffer: Identifiable, Equatable, Sendable {
    /// The mailbox item's id.
    let id: String
    let clientID: UUID
    /// The JPEG the client sent, checked (`AvatarJPEGCheck`); it goes through the avatar pipeline only if she uses it.
    let photo: Data
    let receivedAt: Date
    /// Her own visit of the booking names the client; false while it only looks like her (D82).
    var isSure = true
    /// The booking the server tied the item to: a photo that only looked like hers is matched again through it.
    var bookingID = ""
}
