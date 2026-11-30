//
//  BookingPageNotices.swift
//  BelloHub
//

import Foundation

/// The priority of the notices at the top of the booking page settings (D125, docs/plans/notice-levels.md "One notice
/// per place", 3): a live page that takes no bookings first, then a failed publish, then a change that did not save,
/// then settings that could not be read. Before NOTICE-1 all four could stack above her link.
enum BookingPageNotices {
    static func ordered(state: PublishState, hasSaveError: Bool, hasLoadError: Bool) -> [BookingPageNotice] {
        var failureLevel = NoticeLevel.blocking
        var isFailed = false
        var isBlocked = false
        switch state {
        case .error(let failure, let wasOnline):
            isFailed = true
            failureLevel = level(of: failure, wasOnline: wasOnline)
        case .blocked:
            isBlocked = true
        case .notOnline, .publishing, .online, .paused, .stopped:
            break
        }
        return NoticePriority.ordered([
            NoticeCandidate(.publishBlocked, .blocking, when: isBlocked),
            NoticeCandidate(.publishFailure, failureLevel, when: isFailed),
            NoticeCandidate(.saveError, .blocking, when: hasSaveError),
            NoticeCandidate(.loadError, .blocking, when: hasLoadError)
        ])
    }

    /// A failed publish blocks (level 3) when there is no page yet or waiting will not fix it; while the page already
    /// online keeps working and the app retries by itself (no connection, a busy server), it only waits for her
    /// (level 2). `PublishFailureNotice` draws the one or the other from this rule.
    static func level(of failure: PublishFailure, wasOnline: Bool) -> NoticeLevel {
        wasOnline && failure.isRetryable ? .action : .blocking
    }
}
