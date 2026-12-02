//
//  Photo.swift
//  BelloHub
//

import Foundation

/// A photo's metadata. The image and thumbnail bytes are encrypted and kept apart (`PhotoData`).
struct Photo: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    var recordID: UUID?
    var takenAt: Date
    var kind: PhotoKind
    var visibility: PhotoVisibility
    /// The light and zoom it was taken with, so the After can match it (D143f). Sealed in the vault. Nil for a photo
    /// from the library and for every photo taken before this existed.
    var captureSettings: CaptureSettings?
}
