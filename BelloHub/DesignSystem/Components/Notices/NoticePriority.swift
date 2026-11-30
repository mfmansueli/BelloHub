//
//  NoticePriority.swift
//  BelloHub
//

import Foundation

/// How much a notice weighs (D125, docs/plans/notice-levels.md "The levels"): a status line (level 1), an action line
/// (level 2), a card for what blocks or failed (level 3), and above it a card about a client's safety.
enum NoticeLevel: Int, Comparable, Sendable {
    case status = 1
    case action = 2
    case blocking = 3
    case safety = 4

    static func < (lhs: NoticeLevel, rhs: NoticeLevel) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// One notice a place could show, with its level and whether it applies now.
struct NoticeCandidate<Notice>: Sendable where Notice: Sendable {
    let notice: Notice
    let level: NoticeLevel
    let isShown: Bool

    init(_ notice: Notice, _ level: NoticeLevel, when isShown: Bool) {
        self.notice = notice
        self.level = level
        self.isShown = isShown
    }
}

/// The one rule every place uses to order its notices (D125): safety, then what blocks or failed, then what waits for
/// her, then the quiet lines; a tie keeps the place's own order. A `NoticeStack` shows the first and folds the rest
/// into its "N notices" line. The booking site's `pickNotice` follows the same order.
enum NoticePriority {
    static func ordered<Notice>(_ candidates: [NoticeCandidate<Notice>]) -> [Notice] {
        candidates.enumerated()
            .filter(\.element.isShown)
            .sorted { lhs, rhs in
                lhs.element.level != rhs.element.level
                    ? lhs.element.level > rhs.element.level
                    : lhs.offset < rhs.offset
            }
            .map(\.element.notice)
    }
}
