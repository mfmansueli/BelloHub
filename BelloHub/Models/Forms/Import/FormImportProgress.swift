//
//  FormImportProgress.swift
//  BelloHub
//

import Foundation

/// How far a long import is (form import fidelity, C10): pages read, then chunks the on-device model resolved. Drives
/// the determinate bar over the main button ("Reading page 4 of 13 · 31%"). Pure and clamped: never past 100%, never
/// backwards within one stage.
struct FormImportProgress: Hashable, Sendable {
    enum Stage: String, Hashable, Sendable {
        /// Pages of the document read (text layer, fields, or Vision on a picture).
        case reading
        /// Questions put in order, by the rules (fast).
        case building
        /// Chunks of unclear questions resolved by Apple Intelligence, on the iPhone.
        case resolving
    }

    var stage: Stage
    var done: Int
    var total: Int

    init(stage: Stage, done: Int, total: Int) {
        self.stage = stage
        self.total = max(total, 1)
        self.done = min(max(done, 0), self.total)
    }

    /// The share of this stage that is done: reading and resolving happen on two screens, each with its own bar.
    var fraction: Double { Double(done) / Double(total) }

    /// Whole percent, as the bar says it.
    var percent: Int { Int((fraction * 100).rounded(.down)) }

    /// The page being read now (1-based), for "Reading page 4 of 13".
    var currentPage: Int { min(done + 1, total) }
}
