//
//  BookingRequestNotice.swift
//  BelloHub
//

/// One notice under the header of a booking request (2.10, D125): "Not verified", the answer that failed, why it
/// waits for her (`BookingRequestReason`), or what became of it once she answered.
enum BookingRequestNotice: Hashable, Identifiable, Sendable {
    case unverified
    case error
    case reason(BookingRequestReason)
    case outcome

    var id: Self { self }
}
