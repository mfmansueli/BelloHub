//
//  VaultDuplicates.swift
//  BelloHub
//

import Foundation

/// Which copy of a record counts when iCloud holds more than one with the same id (two devices wrote it before either
/// had the other's, D205): the newest that this key opens, else the newest. Pure.
enum VaultDuplicates {
    static func newestReadable(_ copies: [VaultItem], opens: (VaultItem) -> Bool) -> VaultItem? {
        let newestFirst = copies.sorted { $0.updatedAt > $1.updatedAt }
        return newestFirst.first(where: opens) ?? newestFirst.first
    }
}
