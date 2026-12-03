//
//  PhoneFieldValue.swift
//  BelloHub
//

/// What a phone field holds: the text as shown and the country beside it. The caret is the text view's own.
struct PhoneFieldValue: Hashable, Sendable {
    var text = ""
    /// The country a text without its own code is read in. Nil: none chosen, or a shared code that names none.
    var country: String?
    /// She picked the country, or a stored number set it: the text changes it only when it must.
    var isCountryChosen = false
    /// What the country control shows, digits only: the code of the text, else of the country.
    var callingCode: String?
    /// The stored number this field shows, while nothing in it was touched. It is never read again: new rules must not
    /// change or refuse a number that was accepted before. Typing the same text again counts as touched.
    var stored: String?

    var isEmpty: Bool {
        text.allSatisfy(\.isWhitespace)
    }

    var entry: PhoneEntry {
        PhoneEntry(text, country: country)
    }
}
