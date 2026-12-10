//
//  VaultDuplicates.swift
//  BelloHub
//

import Foundation

/// Which copy of a record counts when iCloud holds more than one with the same id (two devices wrote it before either
/// had the other's, D205): the newest that this key opens, else the newest. Pure.
///
/// A starter the app writes by itself on a device that has none yet (the six quick replies, the first health form,
/// the record template of a setup) is dated a century back (`starterDate(at:)`), so a copy she made or changed on
/// another device always wins over it once both are in iCloud, and of two starters the later one still wins (D207).
enum VaultDuplicates {
    /// How far back a starter is dated: further than any real change can be.
    static let starterAge: TimeInterval = 100 * 365 * 86_400

    static func starterDate(at now: Date) -> Date {
        now.addingTimeInterval(-starterAge)
    }

    static func newestReadable(_ copies: [VaultItem], opens: (VaultItem) -> Bool) -> VaultItem? {
        let newestFirst = copies.sorted { $0.updatedAt > $1.updatedAt }
        return newestFirst.first(where: opens) ?? newestFirst.first
    }
}
