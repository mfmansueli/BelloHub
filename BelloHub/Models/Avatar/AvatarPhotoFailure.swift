//
//  AvatarPhotoFailure.swift
//  BelloHub
//

import Foundation

/// Why a photo could not be set or removed. The toast names what went wrong, never the photo or the person (docs/06:
/// no picture and no client name in a toast).
enum AvatarPhotoFailure: Error, Equatable {
    /// The picked bytes are not an image the iPhone can read, or could not be prepared.
    case unusable
    /// The vault could not save it (locked, full, unavailable).
    case notSaved
    case notRemoved

    var message: String {
        switch self {
        case .unusable:
            String(interface: LocalizedStringResource(
                "toast.avatarPhoto.unusable", defaultValue: "Couldn't use this photo"
            ))
        case .notSaved:
            String(interface: LocalizedStringResource(
                "toast.avatarPhoto.notSaved", defaultValue: "Couldn't save the photo"
            ))
        case .notRemoved:
            String(interface: LocalizedStringResource(
                "toast.avatarPhoto.notRemoved", defaultValue: "Couldn't remove the photo"
            ))
        }
    }
}
