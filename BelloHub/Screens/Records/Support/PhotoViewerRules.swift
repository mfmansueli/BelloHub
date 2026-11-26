//
//  PhotoViewerRules.swift
//  BelloHub
//

import Foundation

/// Rules of the photo viewer (CLI-09, WORK-11). A photo is private by default and sharing it needs the client's signed
/// photo consent (D2): the share sheet is offered only for a photo she already marked as shared with the client or for
/// her portfolio, and only while a consent is in force. The file handed out has a neutral name (no client name, no
/// date) and leaves the phone only through the share sheet, never the camera roll. Pure.
enum PhotoViewerRules {
    /// The photos in the order she saw them, the ones gone since left out.
    static func ordered(_ ids: [UUID], from photos: [Photo]) -> [Photo] {
        let byID = Dictionary(photos.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return ids.compactMap { byID[$0] }
    }

    static func canShare(_ photo: Photo, hasConsent: Bool) -> Bool {
        hasConsent && photo.visibility != .professionalOnly
    }

    /// The shared file's name: the kind only, so nothing about the client travels in it.
    static func shareFileName(_ photo: Photo) -> String {
        "\(photo.kind.rawValue).jpg"
    }

    /// Zoom between 1x and 4x; a double tap goes to 2x and back.
    static func clampedScale(_ scale: CGFloat) -> CGFloat {
        min(max(scale, 1), 4)
    }

    static func toggledScale(_ scale: CGFloat) -> CGFloat {
        scale > 1 ? 1 : 2
    }
}
