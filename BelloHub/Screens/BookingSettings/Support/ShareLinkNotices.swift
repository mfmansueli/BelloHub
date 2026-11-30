//
//  ShareLinkNotices.swift
//  BelloHub
//

import Foundation

/// The priority of the page notice on Share your link (D125, docs/plans/notice-levels.md "One notice per place", 4):
/// a page that takes no bookings, then a failed publish, then the status line, which only says what the card above
/// already shows and so waits while something needs her. The screen shows the first.
enum ShareLinkNotices {
    static func ordered(state: PublishState) -> [ShareLinkNotice] {
        var failureLevel = NoticeLevel.blocking
        var isFailed = false
        var isBlocked = false
        switch state {
        case .error(let failure, let wasOnline):
            isFailed = true
            failureLevel = BookingPageNotices.level(of: failure, wasOnline: wasOnline)
        case .blocked:
            isBlocked = true
        case .notOnline, .publishing, .online, .paused, .stopped:
            break
        }
        return NoticePriority.ordered([
            NoticeCandidate(.publishBlocked, .blocking, when: isBlocked),
            NoticeCandidate(.publishFailure, failureLevel, when: isFailed),
            NoticeCandidate(.status, .status, when: true)
        ])
    }
}
