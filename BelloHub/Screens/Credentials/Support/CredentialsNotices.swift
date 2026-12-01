//
//  CredentialsNotices.swift
//  BelloHub
//

import Foundation

/// The priority of the notices at the top of her credentials (D125, docs/plans/notice-levels.md "One notice per place",
/// 18): a change that did not save, then a list that could not be read, then the line about the booking page's limit.
/// Before NOTICE-1 all three could stack above the list.
enum CredentialsNotices {
    static func ordered(hasSaveError: Bool, hasLoadError: Bool, leavesCredentialsOut: Bool) -> [CredentialsNotice] {
        NoticePriority.ordered([
            NoticeCandidate(.saveError, .blocking, when: hasSaveError),
            NoticeCandidate(.loadError, .blocking, when: hasLoadError),
            NoticeCandidate(.pageLimit, .status, when: leavesCredentialsOut)
        ])
    }
}
