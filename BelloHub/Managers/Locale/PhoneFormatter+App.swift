//
//  PhoneFormatter+App.swift
//  BelloHub
//

extension PhoneFormatter {
    /// The app's one formatter, so every screen shares its cache.
    static let app = PhoneFormatter(phones: JSPhoneEngine.shared)

    /// A number as every screen shows it to her: `+55 11 91234 5678`, left to right in every language. What is not a
    /// whole stored number (a client can type anything in a request) stays as it was typed.
    static func shown(_ number: String) -> String {
        BidiIsolate.wrapLeftToRight(plain(number))
    }

    /// The same text with no hidden marks, for copying: pasted in a phone field it is the same number.
    static func plain(_ number: String) -> String {
        app.international(number)
    }
}
