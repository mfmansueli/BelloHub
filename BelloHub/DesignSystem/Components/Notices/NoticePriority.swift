//
//  NoticePriority.swift
//  BelloHub
//

import Foundation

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
