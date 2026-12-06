//
//  ConsentGuardian.swift
//  BelloHub
//

import Foundation

/// The adult who signed for a client under 18 (D17, D188 G3): their full name and how they are related to her. Sealed
/// with the consent record.
struct ConsentGuardian: Hashable, Codable, Sendable {
    /// Like `signedName`: a full name, never more than this.
    static let nameLimit = 120

    var name: String
    var relation: ConsentGuardianRelation
}
