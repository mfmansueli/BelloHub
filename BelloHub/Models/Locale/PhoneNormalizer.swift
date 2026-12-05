//
//  PhoneNormalizer.swift
//  BelloHub
//

/// Turns what a person types into the stored form (`+5511912345678`), or says why it cannot be one. The rules are the
/// engine's (`PhoneParsing`); this keeps only what a form needs.
struct PhoneNormalizer: Sendable {
    let phones: any PhoneParsing

    /// `country` is where a national number is read: her business region, or the country chosen beside the field. A
    /// text that carries its own country code ignores it. Nil accepts only such texts.
    func normalize(
        _ input: String, country: String?, purpose: PhonePurpose = .client
    ) -> Result<String, PhoneFailureReason> {
        phones.parse(input, country: country, purpose: purpose)
            .map(\.e164)
            .mapError(\.reason)
    }
}
