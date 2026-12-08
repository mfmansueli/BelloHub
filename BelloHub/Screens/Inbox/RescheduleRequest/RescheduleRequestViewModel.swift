//
//  RescheduleRequestViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of 2.11 RescheduleRequest: a client asks to move a confirmed visit. The current time stays
/// booked until she accepts; the answer goes through `BookingSyncService`'s queue. When the asked time is taken she
/// can choose another time for the visit (HOME-06); when the visit was canceled or moved first, nothing is left to
/// answer (JOURNEY-16).
@MainActor
@Observable
final class RescheduleRequestViewModel {
    let requestID: String
    /// What her calendar holds at the asked time, once read (HOME-06).
    private(set) var requestedTime: RequestedTimeCheck?
    /// Whose visit it is, once her calendar is read; nil for a visit that is not there.
    private(set) var clientID: UUID?

    @ObservationIgnored private let sync: BookingSyncService
    @ObservationIgnored private let appointments: AppointmentService?
    @ObservationIgnored private let timeBlocks: TimeBlockService?
    /// The app's toast (TS-04); nil in tests that do not read it.
    @ObservationIgnored private let toasts: ToastService?

    init(
        requestID: String, sync: BookingSyncService, appointments: AppointmentService? = nil,
        timeBlocks: TimeBlockService? = nil, toasts: ToastService? = nil
    ) {
        self.toasts = toasts
        self.requestID = requestID
        self.sync = sync
        self.appointments = appointments
        self.timeBlocks = timeBlocks
    }

    // MARK: - Reading

    var request: RescheduleRequest? { sync.snapshot.rescheduleRequest(id: requestID) }

    var phase: InboxRequestPhase {
        .reschedule(
            request, isLoading: sync.isLoading, isSending: sync.answering.contains(requestID),
            slotTaken: sync.slotTaken.contains(requestID),
            visitChanged: sync.closedRequests.contains(requestID) || (request?.isOutlived(by: booking) ?? false)
        )
    }

    /// The booking it moves, for her rules and the service length.
    var booking: IncomingBooking? { request.flatMap { sync.snapshot.booking(id: $0.bookingId) } }

    /// Her calendar visit of the booking, for "Choose another time" (3.4 Reschedule).
    var visitID: UUID? { request.flatMap { sync.visitIDs[$0.bookingId] } }

    var timing: RescheduleTiming? {
        request.map { RescheduleTiming.make(request: $0, policy: booking?.policy) }
    }

    var isWaitingForNetwork: Bool { sync.queue.waitingOn != nil }

    var errorMessage: String? {
        RefusedAnswer.failure(
            phase: phase, refused: sync.refusedAnswers.contains(requestID), lastFailure: sync.lastFailure
        ).map { BookingSyncService.text(for: $0) }
    }

    /// S5: her answer came second; the outcome is her other device's.
    var answeredElsewhere: Bool {
        RefusedAnswer.answeredElsewhere(phase: phase, refused: sync.refusedAnswers.contains(requestID))
    }

    // MARK: - Loading

    /// Reads her calendar around the asked time. Without the calendar (a preview, a locked vault) the line stays out.
    func loadAsync() async {
        guard let request, let appointments else { return }
        if let visitID { clientID = (try? await appointments.appointment(id: visitID))?.clientID }
        let range = DateInterval(
            start: request.requestedStart.addingTimeInterval(-86_400),
            end: max(request.requestedEnd, request.requestedStart).addingTimeInterval(86_400)
        )
        guard let visits = try? await appointments.appointments(in: range) else { return }
        let blocks = (try? await timeBlocks?.blocks(in: range)) ?? []
        requestedTime = RequestedTimeCheck.make(request: request, visits: visits, blocks: blocks)
    }

    // MARK: - Actions

    /// Accepting a time that was taken in the meantime is not offered again: she chooses another time or declines.
    func accept() {
        guard phase == .open else { return }
        sync.respond(toReschedule: requestID, accept: true)
    }

    func decline() {
        guard phase.canAnswer else { return }
        sync.respond(toReschedule: requestID, accept: false)
    }

    func refreshAsync() async {
        await sync.syncAsync()
        await loadAsync()
    }

    /// Her answer reached the server: the notice shows it; VoiceOver hears it with the success haptic (I08, I09).
    func phaseChanged(from old: InboxRequestPhase, to new: InboxRequestPhase) {
        guard let line = RequestOutcomeAnnouncement.line(
            from: old, to: new, request: .reschedule, clientHasEmail: booking?.client.email?.isEmpty == false
        ) else { return }
        toasts?.announce(line.text, haptic: true)
    }
}
