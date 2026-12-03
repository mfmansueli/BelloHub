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

    /// Whether the server and the page's link take the number as it is. The same rule as every other link
    /// (`PhoneShape`): a number the server refuses would stop the whole page, so it is not sent.
    static func canPublish(_ number: String) -> Bool {
        PhoneShape.linkDigits(of: number) != nil
    }

    private static func valid(_ number: String?) -> String? {
        number.flatMap { canPublish($0) ? $0 : nil }
    }
}
