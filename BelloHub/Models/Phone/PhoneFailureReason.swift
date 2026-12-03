//
//  PhoneFailureReason.swift
//  BelloHub
//

/// Why a text is not a number that can be kept. The words for a person are in `PhoneFailureText`.
enum PhoneFailureReason: String, Error, Codable, CaseIterable, Sendable {
    case empty
    /// Right so far, but more digits must come.
    case incomplete
    case tooShort
    case tooLong
    /// More text than any number has.
    case inputTooLong
    /// Letters, a link or other text beside the number.
    case unsupportedText
    case `extension`
    case multiplePlus
    case multipleNumbers
    case unknownCallingCode
    /// Satellite and other numbers of no country.
    case nonGeographic
    /// A national number with no country to read it in.
    case noCountry
    /// Two readings are possible: the person must type + and the country code.
    case ambiguousPrefix
    case invalidForCountry
    /// Premium, pager, emergency and other numbers that cannot be a contact.
    case notAContactType
    /// The booking site only: the data of this country is not there yet.
    case needsData
    /// The engine could not be loaded: nothing can be said about the number.
    case engineUnavailable
}
