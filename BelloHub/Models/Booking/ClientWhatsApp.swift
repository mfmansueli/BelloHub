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

    /// What the setup stores from its optional field (D62-1, asked in the setup because Sign in with Apple gives no
    /// phone to start from). `typed` is the field (nil: she never touched it), `normalized` the same text in E.164 when
    /// it is a valid number. Nil leaves the choice open, so her sign-in phone (if any) stands in, exactly as when the
    /// setup did not ask; "" is "no number" (she cleared her sign-in phone out of the field); else her number.
    static func setupChoice(typed: String?, normalized: String?, signInPhone: String?) -> String? {
        guard let typed else { return nil }
        if typed.trimmingCharacters(in: .whitespaces).isEmpty { return signInPhone == nil ? nil : "" }
        guard let normalized, normalized != signInPhone else { return nil }
        return normalized
    }

    /// The server takes E.164 only (`+` and 8 to 15 digits); anything else is not sent rather than refused.
    private static func valid(_ number: String?) -> String? {
        guard let number, number.hasPrefix("+") else { return nil }
        let digits = number.dropFirst()
        guard (8...15).contains(digits.count), digits.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return number
    }
}
