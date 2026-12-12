//
//  BeforeVisitCheck.swift
//  BelloHub
//

import Foundation

/// One check of "Before you start" besides the health form and the consents (`BeforeVisitChecks`): what her own
/// records say against what she flagged for the service, and the patch test. Each one asks for her attention; what is
/// fine is not a line (CV-AN3). It informs and never blocks (D16).
struct BeforeVisitCheck: Identifiable, Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// Answers on the health form match what she flagged for the service.
        case contraindications([ContraindicationLine])
        /// The service asks for a patch test and none is on record: its step records one.
        case patchMissing
        case patchObserving(until: Date)
        case patchNotNoted(checkAt: Date)
        case patchReaction(testedAt: Date)
    }

    let kind: Kind

    var id: String {
        switch kind {
        case .contraindications: "contraindications"
        case .patchMissing, .patchObserving, .patchNotNoted, .patchReaction: "patchTest"
        }
    }

    /// The step the check offers for what it misses.
    var recordsStart: ClientHealthStart? {
        if case .patchMissing = kind { .patchTest } else { nil }
    }
}
