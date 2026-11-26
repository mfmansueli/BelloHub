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
        guard isFinalized, bookingCompletion != .done, appointments != nil, let appointment else { return false }
        return AppointmentActionRules.offersCompletionAfterRecord(appointment, now: now())
    }

    /// Fire-and-forget entry point for the button.
    func completeBooking() {
        Task { await completeBookingAsync() }
    }

    func completeBookingAsync() async {
        guard offersToCompleteBooking, bookingCompletion != .working, let appointments, let appointment else { return }
        bookingCompletion = .working
        do {
            self.appointment = try await appointments.complete(id: appointment.id, now: now())
            bookingCompletion = .done
            // W48: the step says it in place; VoiceOver hears it.
            toasts.announce(AgendaToast.markedCompleted, haptic: true)
        } catch {
            bookingCompletion = .failed
        }
    }
}
