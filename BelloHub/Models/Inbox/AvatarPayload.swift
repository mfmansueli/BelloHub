//
//  AvatarPayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of an `avatar` envelope (D177, docs/06-PRIVACY-SECURITY.md section 3.4): a photo the client took or
/// chose on the booking page after her booking was made, already a 400 x 400 px JPEG with no EXIF. Only the JSON shape
/// and the size are checked here; whether the bytes are a picture is `AvatarJPEGCheck`'s job (it needs ImageIO).
struct AvatarPayload: Equatable, Sendable {
    /// The most the page sends (the contract says 120 KB); anything larger is not one of ours.
    static let maxPhotoBytes = 120 * 1024

    let bookingId: String
    let photoJpeg: Data
    let submittedAt: Date?

    enum Failure: Error, Equatable {
        case notAnObject
        case wrongSchema
        case noBooking
        case noPhoto
        case tooBig
    }

    /// Reads schema 1. Throws `Failure` when the JSON is not an avatar payload or the photo is too big.
    static func decode(_ data: Data) throws(Failure) -> AvatarPayload {
        guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            throw .notAnObject
        }
        guard let schema = object["schema"] as? Int, schema == 1 else { throw .wrongSchema }
        guard let bookingId = object["bookingId"] as? String, !bookingId.isEmpty else { throw .noBooking }
        guard let encoded = object["photoJpeg"] as? String, let photo = Data(base64Encoded: encoded), !photo.isEmpty
        else { throw .noPhoto }
        guard photo.count <= maxPhotoBytes else { throw .tooBig }
        return AvatarPayload(
            bookingId: bookingId, photoJpeg: photo,
            submittedAt: (object["submittedAt"] as? String).flatMap(PayloadInstant.parse)
        )
    }
}
