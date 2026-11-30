//
//  InboxRequestPhase.swift
//  BelloHub
//

import Foundation

/// Where a request she answers stands on screen (2.10 BookingRequest, 2.11 RescheduleRequest). Pure and the one owner
/// of the order of the checks: an answer on its way wins over the server's status, and a known outcome wins over
/// "still open".
enum InboxRequestPhase: Equatable, Sendable {
    /// The first sync has not finished and the request is not known yet.
    case loading
    /// The server no longer has it (answered elsewhere, or purged).
    case missing
    /// Waiting for her answer.
    case open
    /// She answered; the server has not confirmed yet (it may be waiting for the network).
    case sending
    /// The time the client asked for was taken before she accepted (2.11).
    case slotTaken
    case accepted
    case declined
    /// The client cancelled the request.
    case withdrawn
    /// JOURNEY-16: the visit was canceled or moved after the client asked (2.11): nothing is left to answer.
    case visitChanged

    /// Whether the answer buttons show.
    var canAnswer: Bool { self == .open || self == .slotTaken }

    /// Whether `RequestOutcomeNotice` has something to say: the answer on its way, or how the request ended.
    var hasOutcome: Bool { [.sending, .accepted, .declined, .withdrawn].contains(self) }

    static func booking(
        _ booking: IncomingBooking?, isLoading: Bool, isSending: Bool
    ) -> InboxRequestPhase {
        guard let booking else { return isLoading ? .loading : .missing }
        if isSending { return .sending }
        switch booking.status {
        case .pendingApproval: return .open
        case .confirmed, .completed, .noShow: return .accepted
        case .declined: return .declined
        case .cancelledByClient, .cancelledByPro: return .withdrawn
        }
    }

    /// `visitChanged`: the visit was canceled or moved since the client asked, or the server refused the answer
    /// because the request was already closed.
    static func reschedule(
        _ request: RescheduleRequest?, isLoading: Bool, isSending: Bool, slotTaken: Bool, visitChanged: Bool = false
    ) -> InboxRequestPhase {
        guard let request else { return isLoading ? .loading : .missing }
        if isSending { return .sending }
        switch request.status {
        case .pending where visitChanged, .cancelled where visitChanged: return .visitChanged
        case .pending: return slotTaken ? .slotTaken : .open
        case .accepted: return .accepted
        case .declined: return .declined
        case .cancelled: return .withdrawn
        }
    }
}
