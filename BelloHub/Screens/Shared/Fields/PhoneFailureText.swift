//
//  PhoneFailureText.swift
//  BelloHub
//

import SwiftUI

/// The two sentences every phone field says for a number that cannot be right (the sign-in screen's), so the setup and
/// "WhatsApp for clients" cannot drift apart.
enum PhoneFailureText {
    static func key(_ failure: PhoneNormalizer.Failure?) -> LocalizedStringKey? {
        switch failure {
        case .none: nil
        case .empty, .tooShort: "onb.signIn.error.phoneShort"
        case .tooLong, .implausibleLength: "onb.signIn.error.phone"
        }
    }
}
