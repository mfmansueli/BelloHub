//
//  ClientModeViewModel+Consent.swift
//  BelloHub
//

import Foundation

extension ClientModeViewModel {
    // MARK: - The consent's fields (F9e)

    func setAgrees(_ value: Bool) {
        consentState.agrees = value
        answered()
    }

    func setAllowsImageUse(_ value: Bool) {
        consentState.allowsImageUse = value
        answered()
    }

    func setName(_ name: String) {
        consentState.name = String(name.prefix(FormSignatureAnswer.maxNameCharacters))
        answered()
    }
}
