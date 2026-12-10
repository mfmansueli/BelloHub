//
//  MissingReveal.swift
//  BelloHub
//

import Foundation

/// One request to show what her page is missing on Booking page (D261): a Go online that found something missing
/// (`warns`: with the warning line and the VoiceOver announcement), or "See what's missing" (the rows only).
struct MissingReveal: Equatable {
    let id = UUID()
    let warns: Bool
}
