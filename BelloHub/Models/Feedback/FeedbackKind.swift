//
//  FeedbackKind.swift
//  BelloHub
//

import Foundation

/// The one vocabulary for the result of an action: what she sees (the toast's kind), what she feels (the haptic) and
/// what VoiceOver says (every result is announced). Every result goes through this table, so the same buzz always
/// means the same thing, with gloves on and a hair dryer running (accessibility-excellence.md, "One confirmation
/// vocabulary"). Pure, so the table is tested without a view.
///
/// Why `failed` and `needsAttention` differ: a failure (nothing happened) plays the error haptic; a partial result
/// or a "check this" (some of it happened) plays the softer warning. Both use the `problem` pill.
enum FeedbackKind: String, CaseIterable, Sendable {
    /// Done on this iPhone ("Archived", "Service deleted").
    case saved
    /// Done and it reached the booking page or the client.
    case sent
    /// Saved here; it goes out when she is back online.
    case waiting
    /// An Undo ran: the earlier state is back.
    case undone
    /// Nothing happened.
    case failed
    /// Only part happened, or something needs her eyes.
    case needsAttention

    /// The pill that shows this result.
    var toastKind: ToastKind {
        switch self {
        case .saved, .undone: .done
        case .sent: .sent
        case .waiting: .waiting
        case .failed, .needsAttention: .problem
        }
    }

    /// The haptic it plays when its icon lands.
    var haptic: FeedbackHaptic {
        switch self {
        case .saved, .sent, .waiting, .undone: .success
        case .needsAttention: .warning
        case .failed: .error
        }
    }

    /// The result a toast of `kind` stands for when the caller names only the kind. `working` is not a result: the
    /// result that ends it plays its own haptic.
    static func natural(for kind: ToastKind) -> FeedbackKind? {
        switch kind {
        case .done: .saved
        case .sent: .sent
        case .waiting: .waiting
        case .problem: .failed
        case .working: nil
        }
    }
}
