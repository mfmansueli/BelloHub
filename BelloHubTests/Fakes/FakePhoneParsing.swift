//
//  FakePhoneParsing.swift
//  BelloHubTests
//

@testable import BelloHub

/// A telephone engine that answers what a test gave it, and otherwise answers as one that could not be loaded.
struct FakePhoneParsing: PhoneParsing {
    /// By the text given to `parse`.
    var parsed: [String: Result<PhoneNumberValue, PhoneParseFailure>] = [:]
    /// By the stored number given to `format`.
    var displays: [String: PhoneDisplay] = [:]
    var comparison = PhoneComparison.engineUnavailable
    var countryList: [PhoneCountry] = []
    /// By country.
    var examples: [String: String] = [:]
    var engineVersions: PhoneEngineVersions?

    func parse(
        _ text: String, country: String?, purpose: PhonePurpose
    ) -> Result<PhoneNumberValue, PhoneParseFailure> {
        parsed[text] ?? .failure(PhoneParseFailure(.engineUnavailable))
    }

    func same(_ first: PhoneEntry, _ second: PhoneEntry, purpose: PhonePurpose) -> PhoneComparison { comparison }

    func format(_ e164: String) -> PhoneDisplay? { displays[e164] }

    func edit(_ request: PhoneEditRequest) -> PhoneEditResult { PhonePlainEdit.result(of: request) }

    func countries() -> [PhoneCountry] { countryList }

    func example(country: String, line: PhoneLine) -> String? { examples[country] }

    func versions() -> PhoneEngineVersions? { engineVersions }
}
