//
//  NoticeStackRules.swift
//  BelloHub
//

import Foundation

/// What a `NoticeStack` shows: the first notice, or all of them once opened; the count line only when there is more
/// than one.
enum NoticeStackRules {
    static func shown<Notice>(_ notices: [Notice], isExpanded: Bool) -> [Notice] {
        isExpanded ? notices : Array(notices.prefix(1))
    }

    static func offersToggle(count: Int) -> Bool {
        count > 1
    }
}
