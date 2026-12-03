//
//  PhoneParseFailure.swift
//  BelloHub
//

/// A refused text: why, and the calling code when the engine got that far.
struct PhoneParseFailure: Error, Codable, Hashable, Sendable {
    let reason: PhoneFailureReason
    let callingCode: String?

    init(_ reason: PhoneFailureReason, callingCode: String? = nil) {
        self.reason = reason
        self.callingCode = callingCode
    }
}
