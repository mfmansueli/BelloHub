//
//  FormDraftModelAvailability.swift
//  BelloHub
//

/// Whether Apple Intelligence can build the questions on this iPhone now (D189), one case per reason the system gives,
/// so each branch is tested with the fake. Every case but `available` falls back to the layout reading
/// (`FormLayoutParser`): reading the text works on every iPhone either way.
enum FormDraftModelAvailability: Equatable, Sendable {
    case available
    /// Not an iPhone 15 Pro or newer.
    case deviceNotEligible
    /// Apple Intelligence is turned off in Settings.
    case turnedOff
    /// The model is still downloading or getting ready.
    case notReady
    /// The form's language is one the model does not support yet (today hi, ar and id).
    case languageNotSupported

    /// The questions are built by the model, not by the rule.
    var usesModel: Bool { self == .available }
    /// The door to the import shows "Apple Intelligence" and its light: the iPhone has it and it is on, even when
    /// the model is still getting ready or this one language is not supported.
    var showsIntelligence: Bool {
        switch self {
        case .available, .notReady, .languageNotSupported: true
        case .deviceNotEligible, .turnedOff: false
        }
    }
}
