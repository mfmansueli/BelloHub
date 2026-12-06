//
//  ConsentGuardianRelation+Title.swift
//  BelloHub
//

import Foundation

extension ConsentGuardianRelation {
    /// "Mother", "Father", "Other guardian".
    var title: LocalizedStringResource {
        switch self {
        case .mother: "consent.guardian.mother"
        case .father: "consent.guardian.father"
        case .otherGuardian: "consent.guardian.otherGuardian"
        }
    }
}
