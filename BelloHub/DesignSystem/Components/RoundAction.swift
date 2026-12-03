//
//  RoundAction.swift
//  BelloHub
//

import SwiftUI

/// One button of a `RoundActionRow`: a round icon with its word under it.
struct RoundAction: Identifiable {
    let id: String
    let icon: Icon
    let title: Text
    /// The next step: the orange one. At most one of a row.
    var isMain = false
    /// What VoiceOver adds (the phone number, what the message is about).
    var hint: Text?
    var isDisabled = false
    let perform: () -> Void
}
