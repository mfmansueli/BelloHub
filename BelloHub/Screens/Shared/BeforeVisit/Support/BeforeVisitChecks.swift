//
//  BeforeVisitChecks.swift
//  BelloHub
//

import Foundation

/// The one owner of which checks "Before you start" adds to the health form and the consents (F13, CV-AN1-AN3): a
/// warning she flagged for the service that the health form matches, and a patch test still to do, watch or note.
/// What is fine leaves the card (D247, CV-AN3): no "nothing matches" or "no reaction" line, and no "no health form to
/// compare with" line, since the health form's own row already says it is missing. It shows no answer of the health
/// form, only whether her own flag applies. Pure.
enum BeforeVisitChecks {
    static func make(contraindications: ContraindicationStatus, patchTest: PatchTestStatus) -> [BeforeVisitCheck] {
        var checks: [BeforeVisitCheck] = []
        if case .warnings(let matches, _) = contraindications, !matches.isEmpty {
            checks.append(BeforeVisitCheck(kind: .contraindications(matches)))
        }
        if let patch = patch(patchTest) { checks.append(BeforeVisitCheck(kind: patch)) }
        return checks
    }

    static func make(_ checklist: PreVisitChecklist) -> [BeforeVisitCheck] {
        make(contraindications: checklist.contraindications, patchTest: checklist.patchTest)
    }

    private static func patch(_ status: PatchTestStatus) -> BeforeVisitCheck.Kind? {
        switch status {
        case .notRequired, .clear: nil
        case .missing: .patchMissing
        case .stillObserving(let until): .patchObserving(until: until)
        case .resultNotNoted(let checkAt): .patchNotNoted(checkAt: checkAt)
        case .reaction(let testedAt, _): .patchReaction(testedAt: testedAt)
        }
    }
}
