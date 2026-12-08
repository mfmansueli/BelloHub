//
//  BookingSyncService+RefusedAnswers.swift
//  BelloHub
//

import Foundation

extension BookingSyncService {
    /// BOOKING_NOT_ACTIVE on an answer: the request was closed on the server first. A reschedule whose visit changed
    /// says so on 2.11 (JOURNEY-16); a request answered first, on her other device (S5, often while this one was
    /// offline with its answer queued) or by the client, shows the server's answer after the sync, and the screen says
    /// where it came from (`RefusedAnswer`). Not `lastFailure`: its "could not be read" line was wrong for an answer
    /// that came second.
    func didRefuseAnswer(_ kind: OutboundAction.Kind) {
        if case .respondRescheduleRequest(let id, _) = kind {
            refusedAnswers.insert(id)
            closedRequests.insert(id)
            update(request: id) { $0.status = .cancelled }
        } else if case .respondBookingRequest(let id, _) = kind {
            refusedAnswers.insert(id)
        }
        syncNow()
    }
}
