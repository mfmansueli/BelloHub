//
//  PhoneShape.swift
//  BelloHub
//

/// The shape of a stored number: a plus, an assigned calling code and 7 to 15 ASCII digits in all, the first not zero.
/// It says nothing about the country's rules, so an update of the metadata never turns an old contact off. Plain Swift,
/// so links and lists do not need the engine. The web and the server check the same.
enum PhoneShape {
    static let digitCount = 7...15
    /// How many digits a link, her page and the server take. The one place of this floor in the app: it goes from 8 to
    /// 7 together with the booking site and the server (decision C of docs/plans/phone/plan.md).
    static let linkDigitCount = 8...15

    static func isCanonical(_ text: String) -> Bool {
        callingCode(of: text) != nil
    }

    /// The digits a call, a message or her page is built from; nil when the stored text is not exactly a number. It is
    /// checked, never cleaned: taking characters out would reach another person.
    static func linkDigits(of stored: String?) -> String? {
        guard let stored, isCanonical(stored) else { return nil }
        let digits = stored.dropFirst()
        return linkDigitCount.contains(digits.count) ? String(digits) : nil
    }

    /// The calling code of a stored number, digits only; nil when the shape is wrong.
    static func callingCode(of text: String) -> String? {
        // Byte by byte: a character with a joined mark (a digit and a combining accent) is not a digit.
        let bytes = Array(text.utf8)
        guard bytes.first == UInt8(ascii: "+") else { return nil }
        let digits = bytes.dropFirst()
        guard digitCount.contains(digits.count), digits.first != UInt8(ascii: "0"),
              digits.allSatisfy({ (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }) else { return nil }
        // No code is the start of another, so at most one length matches.
        return (1...3).lazy
            .map { String(text.dropFirst().prefix($0)) }
            .first { PhoneCallingCodes.geographic.contains($0) || PhoneCallingCodes.nonGeographic.contains($0) }
    }
}
