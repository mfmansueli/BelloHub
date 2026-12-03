//
//  PhoneFailureText.swift
//  BelloHub
//

import SwiftUI

/// The two sentences every phone field says for a number that cannot be right (the sign-in screen's), so the setup and
/// "WhatsApp for clients" cannot drift apart.
enum PhoneFailureText {
    static func key(_ failure: PhoneFailureReason?) -> LocalizedStringKey? {
        switch failure {
        case .none: nil
        case .empty, .incomplete, .tooShort: "onb.signIn.error.phoneShort"
        // Until the field says each reason (slice I3 of docs/plans/phone/plan.md), the rest is one sentence.
        case .some: "onb.signIn.error.phone"
        }
    }
}
