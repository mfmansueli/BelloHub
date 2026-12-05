//
//  ConsentGuardianRelation.swift
//  BelloHub
//

/// How the adult who signs for a client under 18 is related to her (D17, D188 G3, canvas 12.3: "You are"). Travels in
/// the sealed signature and is stored: never rename a raw value.
enum ConsentGuardianRelation: String, PersistedEnum, Identifiable {
    case mother
    case father
    case otherGuardian

    static let fallback = ConsentGuardianRelation.otherGuardian

    var id: String { rawValue }
}
