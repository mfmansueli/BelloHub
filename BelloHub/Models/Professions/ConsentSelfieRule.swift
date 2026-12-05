//
//  ConsentSelfieRule.swift
//  BelloHub
//

/// Whether a consent by link asks the client for a selfie taken at that moment (D191), per profession
/// (`consentSelfie` in the profession catalog). No law asks for it: it is our rule, so she has proof of who signed.
/// The raw values are the catalog's.
enum ConsentSelfieRule: String, Codable, Sendable, CaseIterable, Identifiable {
    /// Aesthetic injectables: always asked, and she cannot switch it off.
    case required
    /// Tattoo and PMU: starts on, and she can switch it off.
    case suggested
    /// Every other profession: starts off, and she can switch it on per consent.
    case off

    var id: String { rawValue }

    /// A new consent starts with the selfie switched on.
    var startsOn: Bool { self != .off }

    /// She can switch the selfie off on a consent (locked on for injectables).
    var canSwitchOff: Bool { self != .required }

    /// How much the rule asks, so a professional with several professions gets the strictest.
    private var strictness: Int {
        switch self {
        case .required: 2
        case .suggested: 1
        case .off: 0
        }
    }

    /// The rule for a professional with several professions: the strictest of theirs, off with none. An injector who
    /// is also a nail artist cannot switch the selfie off.
    static func strictest(_ rules: some Sequence<ConsentSelfieRule>) -> ConsentSelfieRule {
        rules.max { $0.strictness < $1.strictness } ?? .off
    }
}
