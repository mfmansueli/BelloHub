//
//  AvatarPhotoRules.swift
//  BelloHub
//

import Foundation

/// The rules both vaults follow for avatar photos, in one place.
enum AvatarPhotoRules {
    /// One photo per owner, the newest; the id breaks a tie so every iPhone picks the same one.
    static func newestPerOwner(_ photos: [AvatarPhoto]) -> [AvatarPhoto] {
        var newest: [UUID: AvatarPhoto] = [:]
        for photo in photos {
            guard let current = newest[photo.ownerID] else {
                newest[photo.ownerID] = photo
                continue
            }
            if isNewer(photo, than: current) { newest[photo.ownerID] = photo }
        }
        return newest.values.sorted { $0.ownerID.uuidString < $1.ownerID.uuidString }
    }

    static func isNewer(_ photo: AvatarPhoto, than other: AvatarPhoto) -> Bool {
        (photo.updatedAt, photo.id.uuidString) > (other.updatedAt, other.id.uuidString)
    }}
