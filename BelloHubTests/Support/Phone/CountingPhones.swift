//
//  CountingPhones.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// A telephone engine that counts how many numbers it was asked to show, and can start without an answer.
final class CountingPhones: PhoneParsing {
    private struct State {
        var asked = 0
        var isReady = false
    }

    private let state = OSAllocatedUnfairLock(initialState: State())

    var asked: Int { state.withLock { $0.asked } }

    var isReady: Bool {
        get { state.withLock { $0.isReady } }
        set { state.withLock { $0.isReady = newValue } }
    }

    func parse(
        _ text: String, country: String?, purpose: PhonePurpose
    ) -> Result<PhoneNumberValue, PhoneParseFailure> {
        .failure(PhoneParseFailure(.engineUnavailable))
    }

    func same(_ first: PhoneEntry, _ second: PhoneEntry, purpose: PhonePurpose) -> PhoneComparison {
        .engineUnavailable
    }

    func format(_ e164: String) -> PhoneDisplay? {
        state.withLock { state in
            state.asked += 1
            return state.isReady
                ? PhoneDisplay(country: "BR", callingCode: "55", national: "national", international: "shown") : nil
        }
    }

    func edit(_ request: PhoneEditRequest) -> PhoneEditResult { PhonePlainEdit.result(of: request) }

    func countries() -> [PhoneCountry] { [] }

    func example(country: String, line: PhoneLine) -> String? { nil }

    func versions() -> PhoneEngineVersions? { nil }
}
