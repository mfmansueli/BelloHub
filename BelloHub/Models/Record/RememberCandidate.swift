//
//  RememberCandidate.swift
//  BelloHub
//

import Foundation

/// One answer of a visit she may want to remember always.
struct RememberCandidate: Identifiable, Hashable, Sendable {
    /// The field's key and the answer, so the same answer of two fields is two candidates.
    let id: String
    /// The answer, on the chip.
    let value: String
    /// What About keeps: "How the skin felt: Mild stinging".
    let line: String
}
