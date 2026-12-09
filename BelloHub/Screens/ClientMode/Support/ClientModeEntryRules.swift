//
//  ClientModeEntryRules.swift
//  BelloHub
//

import Foundation

/// Which of her forms client mode offers (F7, F13), with no IO: the current version of each form of that kind, not
/// archived, and for a consent only one with words or a document to sign.
enum ClientModeEntryRules {
    static func offered(_ forms: [CustomForm], kind: CustomFormKind) -> [CustomForm] {
        forms.filter { form in
            guard form.kind == kind, !form.isArchived else { return false }
            return kind != .consent || form.consent.map { !$0.isEmpty } == true
        }
    }

    /// F13's "Sign here": her consents this client has not signed yet, any version, in person or by link. A suggestion
    /// only: nothing here stops the visit.
    static func unsigned(_ consents: [CustomForm], records: [ConsentRecord]) -> [CustomForm] {
        let signed = Set(records.filter(\.isSigned).compactMap(\.consentFormID))
        return offered(consents, kind: .consent).filter { !signed.contains($0.formID) }
    }
}
