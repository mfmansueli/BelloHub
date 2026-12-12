//
//  ConstantTime.swift
//  BelloHub
//

import Foundation

/// The one compare for key material on the multi-device path (security checklist 6): the commitment she kept against
/// the one recomputed, an imported seed's fingerprint against the account's, a recovery key against the seed here.
/// It folds XOR over every byte, so the time does not say where two values first differ. Never `==` on `Data`.
enum ConstantTime {
    static func equal(_ lhs: Data, _ rhs: Data) -> Bool {
        guard lhs.count == rhs.count else { return false }
        var difference: UInt8 = 0
        for (left, right) in zip(lhs, rhs) { difference |= left ^ right }
        return difference == 0
    }

    static func equal(_ lhs: String, _ rhs: String) -> Bool {
        equal(Data(lhs.utf8), Data(rhs.utf8))
    }
}
