//
//  BookingCompletion.swift
//  BelloHub
//

/// Where "Mark completed" on the Saved step stands (`TreatmentFlowViewModel+Booking`).
enum BookingCompletion: Equatable, Sendable {
    case idle
    case working
    case done
    case failed
}
