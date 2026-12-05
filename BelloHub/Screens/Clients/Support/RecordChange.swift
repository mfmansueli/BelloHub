//
//  RecordChange.swift
//  BelloHub
//

import Foundation

/// One change the History shows (D128, board 7G): the same field of her own records at two moments, as she wrote it.
/// A comparison of her words, never a verdict: the app does not say whether it got better or worse.
struct RecordChange: Identifiable, Hashable, Sendable {
    /// One side of the comparison: what she wrote and when.
    struct Moment: Hashable, Sendable {
        let date: Date
        let entry: RecordFieldEntry
    }

    /// The field's key (stable across renames).
    let key: String
    /// The field's name, as it was in the latest record.
    let name: String
    let from: Moment
    let to: Moment
    /// She kept it from a client's answer, on the later day.
    var isFromAnswer = false
    /// The later of the two visits, for a field she fills in at each one: the line opens it. Nil for a field of About.
    var visitID: UUID?

    /// A field moved from the visits to About keeps its key, so the two changes never share an id.
    var id: String { isFromAnswer ? "answer.\(key)" : key }
}
