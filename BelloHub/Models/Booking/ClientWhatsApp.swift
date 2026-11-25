//
//  ClientWhatsApp.swift
//  BelloHub
//

import Foundation

/// Which WhatsApp number her booking page offers clients (D62-1): what she chose, or her sign-in phone until she
/// chose, or none when she cleared it. The page turns it into a wa.me link (no WhatsApp API). Pure.
enum ClientWhatsApp {
    /// The number published with her page; nil publishes none.
    static func published(stored: String?, signInPhone: String?) -> String? {
        switch stored {
        case .none: return valid(signInPhone)
        case .some(let chosen): return valid(chosen)
        }
    }

    /// What the field starts with: her choice, else her sign-in phone; empty when she chose to show none.
    static func prefill(stored: String?, signInPhone: String?) -> String {
        stored ?? signInPhone ?? ""
    }

    /// Whether the page shows a WhatsApp number at all.
    static func isShown(stored: String?, signInPhone: String?) -> Bool {
        published(stored: stored, signInPhone: signInPhone) != nil
    }

    /// The server takes E.164 only (`+` and 8 to 15 digits); anything else is not sent rather than refused.
    private static func valid(_ number: String?) -> String? {
        guard let number, number.hasPrefix("+") else { return nil }
        let digits = number.dropFirst()
        guard (8...15).contains(digits.count), digits.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return number
    }
}
