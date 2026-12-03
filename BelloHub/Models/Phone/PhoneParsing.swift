//
//  PhoneParsing.swift
//  BelloHub
//

/// Reads, writes and edits telephone numbers of any country. One engine answers for the iPhone and the booking site
/// (D154), so both give the same answer; the implementation is `JSPhoneEngine` in `Managers/Phone/`.
///
/// Every call answers at once, from any thread, and never throws. Text positions are UTF-16 units of the text given.
/// `country` is a two-letter code in capitals; anything else counts as no country. Never log the text or the answer.
protocol PhoneParsing: Sendable {
    /// Reads the whole text as one number. Nothing is repaired or guessed (D155).
    func parse(
        _ text: String, country: String?, purpose: PhonePurpose
    ) -> Result<PhoneNumberValue, PhoneParseFailure>

    /// Whether two texts are the same number, each read in its own country.
    func same(_ first: PhoneEntry, _ second: PhoneEntry, purpose: PhonePurpose) -> PhoneComparison

    /// A stored number as people read it, with no hidden marks. Nil when the shape is wrong or there is no engine.
    func format(_ e164: String) -> PhoneDisplay?

    /// One edit in a phone field: what the field shows next, and where the caret goes.
    func edit(_ request: PhoneEditRequest) -> PhoneEditResult

    /// Every country a number can be of, sorted by country code. Empty when there is no engine.
    func countries() -> [PhoneCountry]

    /// An example number of the country, in its national form.
    func example(country: String, line: PhoneLine) -> String?

    /// Which engine, metadata and rules answer. Nil when there is no engine.
    func versions() -> PhoneEngineVersions?
}
