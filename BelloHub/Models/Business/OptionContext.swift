//
//  OptionContext.swift
//  BelloHub
//

import Foundation

/// The sealed word lists of the things every record has (D292): the client's allergies, sensitivities, preferences and
/// recurring requests, and the reaction and aftercare of a visit. Each is the one list of suggestions of its thing in
/// "What to record" (`BuiltInThing.list`). A field of her template keeps its own words in the template, products live
/// in her product list (`Product`), and the techniques she saved joined the profession's technique field (item 19).
/// Fixed states (statuses, permissions, severities) are never options she can create.
enum OptionContext: String, PersistedEnum, Identifiable {
    case preference
    case sensitivity
    /// Allergies she noted on clients ("Latex", "Lidocaine").
    case allergy
    case recurringRequest
    /// How a client reacted, in her words, offered on every visit's reaction next to her profession's words.
    case reaction
    /// Aftercare she gives, offered on the aftercare next to her profession's words.
    case aftercare

    static let fallback = OptionContext.preference

    var id: String { rawValue }
}
