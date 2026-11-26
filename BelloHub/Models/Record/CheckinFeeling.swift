//
//  CheckinFeeling.swift
//  BelloHub
//

/// How the client said they feel after a visit, as the check-in page sends it (Great, All normal, A bit irritated,
/// Irritated). Kept as the client chose it, never judged.
enum CheckinFeeling: String, PersistedEnum {
    case good
    case okay
    case irritated
    case reaction

    static let fallback = CheckinFeeling.okay

    /// Something she may want to act on: the card leads to the reaction note and a check visit.
    var needsAttention: Bool { self == .irritated || self == .reaction }
}
