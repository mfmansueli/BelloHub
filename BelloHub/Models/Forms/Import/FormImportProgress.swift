//
//  FormImportProgress.swift
//  BelloHub
//

import Foundation

/// How far a long import is (form import fidelity, C10): pages read, then the questions put in order, then chunks the
/// on-device model resolved. Drives the determinate bar over the main button ("Reading page 4 of 13 · 18%"). Pure and
/// clamped.
///
/// The bar is one import, not three: each stage fills its own band of one overall fraction (`Stage.band`), so the
/// percent and the bar only go up from the first page to the last chunk. On 2026-12-09 the bar was a third full while
/// its label read "0%": each stage counted from zero again, the label jumped down and the bar slid back
/// (`FormImportProgressTests`). `held(after:)` keeps a step from showing less than the one before it.
struct FormImportProgress: Hashable, Sendable {
    enum Stage: String, Hashable, Sendable {
        /// Pages of the document read (text layer, fields, or Vision on a picture).
        case reading
        /// Questions put in order, by the rules (fast).
        case building
        /// Chunks of unclear questions resolved by Apple Intelligence, on the iPhone.
        case resolving

        /// The part of the whole bar this stage fills. Reading a page with Vision is the long part; the rules take a
        /// moment; Apple Intelligence's check takes the rest. Without that check the review opens at the end of
        /// building.
        var band: ClosedRange<Double> {
            switch self {
            case .reading: 0...0.6
            case .building: 0.6...0.7
            case .resolving: 0.7...1
            }
        }
    }

    var stage: Stage
    var done: Int
    var total: Int
    /// The overall fraction the step before showed: this one never shows less.
    private var floor: Double = 0

    init(stage: Stage, done: Int, total: Int) {
        self.stage = stage
        self.total = max(total, 1)
        self.done = min(max(done, 0), self.total)
    }

    /// The share of this stage that is done.
    var stageFraction: Double { Double(done) / Double(total) }

    /// The share of the whole import that is done (0...1), for the bar and its percent: this stage's band filled by
    /// its share, never below the step before. 100% only once the last chunk is resolved.
    var fraction: Double {
        let band = stage.band
        return max(floor, band.lowerBound + stageFraction * (band.upperBound - band.lowerBound))
    }

    /// Whole percent, as the bar says it.
    var percent: Int { Int((fraction * 100).rounded(.down)) }

    /// The page being read now (1-based), for "Reading page 4 of 13".
    var currentPage: Int { min(done + 1, total) }

    /// This step as the bar shows it after `previous`: its own words, and never less than `previous` showed (a Word
    /// file drawn as a PDF is read again from its first page; a new stage starts at its own band).
    func held(after previous: FormImportProgress?) -> FormImportProgress {
        var step = self
        step.floor = max(floor, previous?.fraction ?? 0)
        return step
    }
}
