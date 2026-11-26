//
//  ToastKind.swift
//  BelloHub
//

import Foundation

/// What a toast says happened, so a glance at its round icon tells it before the words are read
/// (docs/plans/toasts.md section 1.3, D76). Green means done or sent, amber means waiting, red means attention.
enum ToastKind: String, CaseIterable, Sendable {
    /// What she did is done, here on her iPhone.
    case done
    /// Done, and it left the iPhone: the booking page or the client was told.
    case sent
    /// Saved here; it goes to the booking server when she is back online (the outbound queue).
    case waiting
    /// Nothing happened, or only part of it, and why.
    case problem
    /// Work under way; its result takes its place in the same pill.
    case working
}
