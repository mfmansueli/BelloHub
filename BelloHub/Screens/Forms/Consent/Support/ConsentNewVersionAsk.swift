//
//  ConsentNewVersionAsk.swift
//  BelloHub
//

import Foundation

/// A24a: what the question before saving a new version of a signed consent says: the version it saves and how many
/// clients signed an earlier one.
struct ConsentNewVersionAsk: Identifiable, Hashable, Sendable {
    let version: Int
    let signedEarlier: Int

    var id: Int { version }
}
