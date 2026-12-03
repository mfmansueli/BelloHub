//
//  RecordChange.swift
//  BelloHub
//

import Foundation

/// One row of "What changed in your records" (D128): the same field of her own records at two moments, as she wrote
/// it. A comparison of her words, never a verdict: the app does not say whether it got better or worse.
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

    var id: String { key }
}
