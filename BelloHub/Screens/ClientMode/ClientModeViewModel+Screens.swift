//
//  ClientModeViewModel+Screens.swift
//  BelloHub
//

import Foundation

extension ClientModeViewModel {
    // MARK: - What the screens show

    var firstName: String { ClientModeRules.firstName(of: request.clientName) }

    var consent: FormConsentText? { request.form.consent }

    var question: PublicForm.Question? {
        guard case .question(let index) = stage, steps.indices.contains(index) else { return nil }
        return steps[index]
    }

    var questionIndex: Int {
        if case .question(let index) = stage { index } else { 0 }
    }

    var isFirstQuestion: Bool { questionIndex == 0 }

    var missing: [ClientModeMissing] {
        consent.map { ClientModeRules.missing(consentState, consent: $0) } ?? []
    }

    var canSign: Bool { missing.isEmpty && saveState != .saving }

    /// Whether the screen on now is the signature's own, the one that turns to landscape.
    var isSigning: Bool {
        if case .signature = stage { true } else { false }
    }
}
