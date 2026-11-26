//
//  ClientLinkService+ManualRetry.swift
//  BelloHub
//

import Foundation

extension ClientLinkService {
    /// What came of "Try again" for a visit made by hand that her booking page did not take (toasts.md W19).
    enum ManualRetryResult: Equatable, Sendable {
        /// The booking page has it now.
        case added
        /// The server could not be reached; the queue keeps it and sends it when she is online.
        case waiting
        /// The server refused it.
        case failed
    }

    /// The outcome the queue reported for one action, read by the waiting retry.
    @MainActor
    private final class OutcomeSlot {
        var outcome: OutboundOutcome?
    }

    /// Sends the manual visit again and waits for its answer, so her toast can say what happened (it used to say
    /// nothing). The queue keeps a retry that cannot reach the server; that one answers `waiting` at once.
    func retryManualBookingAndWait(
        id: UUID, timeZoneID: String, locale: String?, timeout: Duration = .seconds(20)
    ) async -> ManualRetryResult {
        guard let queue = outboundQueue else { return .failed }
        let slot = OutcomeSlot()
        let action = queue.enqueue(.registerManualBooking(appointmentID: id, timeZoneID: timeZoneID, locale: locale))
        let token = queue.observe { ended, outcome in
            if ended.id == action.id { slot.outcome = outcome }
        }
        defer { queue.stopObserving(token) }
        let deadline = ContinuousClock.now + timeout
        while ContinuousClock.now < deadline {
            // First give the flush the enqueue started a moment to begin, so an older `waitingOn` is not read as this
            // retry's answer.
            try? await Task.sleep(for: .milliseconds(100))
            if let outcome = slot.outcome { return outcome == .done ? .added : .failed }
            if !queue.pending.contains(where: { $0.id == action.id }) { return .added }
            if queue.waitingOn != nil, !queue.isFlushing { return .waiting }
        }
        return .waiting
    }
}
