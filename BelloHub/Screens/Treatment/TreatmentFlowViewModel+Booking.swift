//
//  TreatmentFlowViewModel+Booking.swift
//  BelloHub
//

import Foundation

/// Booking and record are separate (`AppointmentActionRules`): finalizing the record never closes the booking by
/// itself. When the visit's booking is still open and its time has come, the Saved step offers to mark it completed,
/// so the visit does not stay "booked" in the past and its follow-ups and plan progress move.
extension TreatmentFlowViewModel {
    /// True on the Saved step while the linked booking can still be closed.
    var offersToCompleteBooking: Bool {
        guard isFinalized, !bookingCompleted, appointments != nil, let appointment else { return false }
        return AppointmentActionRules.offersCompletionAfterRecord(appointment, now: now())
    }

    /// Fire-and-forget entry point for the button.
    func completeBooking() {
        Task { await completeBookingAsync() }
    }

    func completeBookingAsync() async {
        guard offersToCompleteBooking, !isCompletingBooking, let appointments, let appointment else { return }
        isCompletingBooking = true
        defer { isCompletingBooking = false }
        do {
            self.appointment = try await appointments.complete(id: appointment.id, now: now())
            bookingCompleted = true
            bookingCompletionFailed = false
        } catch {
            bookingCompletionFailed = true
        }
    }
}
