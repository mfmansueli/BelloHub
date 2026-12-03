//
//  PhoneMatcher.swift
//  BelloHub
//

/// Whether two written phones are one number, with no country to help (D157): each must be a whole international
/// number. A text with no plus, or with other words, is no number here, so it agrees with nothing. Never an ending
/// (D82). For what a client typed against what is on file; a form with a country asks `PhoneParsing.same`.
struct PhoneMatcher: Sendable {
    let phones: any PhoneParsing

    /// The stored form of a whole international number; nil for anything else.
    func canonical(_ text: String?) -> String? {
        guard let text else { return nil }
        // A stored number stands as it is, so an old contact still agrees when its country's rules change.
        if PhoneShape.isCanonical(text) { return text }
        // The wider purpose: this recognizes a number, it does not judge whether it can be a contact.
        guard case .success(let number) = phones.parse(text, country: nil, purpose: .business) else { return nil }
        return number.e164
    }

    func isSame(_ first: String?, _ second: String?) -> Bool {
        guard let wanted = canonical(first) else { return false }
        return wanted == canonical(second)
    }
}
