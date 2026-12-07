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
    /// The client sent it through a form link (D188, C5): the visit shows it marked "From the client". False for every
    /// photo she took and for every photo stored before D188.
    var fromClient: Bool = false

    private enum CodingKeys: String, CodingKey {
        case id, clientID, recordID, takenAt, kind, visibility, captureSettings, fromClient
    }
}

extension Photo {
    /// Reads photos stored before D188, which have no `fromClient`. In an extension, so the memberwise init stays.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        clientID = try container.decode(UUID.self, forKey: .clientID)
        recordID = try container.decodeIfPresent(UUID.self, forKey: .recordID)
        takenAt = try container.decode(Date.self, forKey: .takenAt)
        kind = try container.decode(PhotoKind.self, forKey: .kind)
        visibility = try container.decode(PhotoVisibility.self, forKey: .visibility)
        captureSettings = try container.decodeIfPresent(CaptureSettings.self, forKey: .captureSettings)
        fromClient = try container.decodeIfPresent(Bool.self, forKey: .fromClient) ?? false
    }
}
