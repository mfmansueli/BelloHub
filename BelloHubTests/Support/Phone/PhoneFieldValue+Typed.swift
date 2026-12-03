//
//  PhoneFieldValue+Typed.swift
//  BelloHubTests
//

@testable import BelloHub

extension PhoneFieldValue {
    /// A field with this text in it, as the app's engine shows it, in a country she did not pick by hand.
    static func typed(_ text: String, in country: String? = "BR") -> PhoneFieldValue {
        PhoneFieldEditor(phones: JSPhoneEngine.shared).typed(text, country: country, isCountryChosen: false)
    }
}
