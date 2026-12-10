//
//  RecordConflict.swift
//  BelloHub
//

import Foundation

/// A version of a treatment record that a save on another device replaced (D209): two devices edited the same visit
/// before either had the other's change. Kept, sealed like the record, until she keeps one of the two; never shown
/// to anyone else and gone with the record or the client.
struct RecordConflict: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let recordID: UUID
    /// The version that was replaced, as it was.
    let other: TreatmentRecord
    /// When it was replaced.
    let replacedAt: Date
}
