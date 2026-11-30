//
//  AvailabilityNotices.swift
//  BelloHub
//

import Foundation

/// The priority of the notices at the top of her hours (D125, docs/plans/notice-levels.md "One notice per place",
/// 13): a change that did not save, then hours that could not be read, then the starter-hours line. The starter line
/// says nothing true while the hours could not be read, so it waits for a successful read.
enum AvailabilityNotices {
    static func ordered(hasSaveError: Bool, hasLoadError: Bool, isStarter: Bool) -> [AvailabilityNotice] {
        NoticePriority.ordered([
            NoticeCandidate(.saveError, .blocking, when: hasSaveError),
            NoticeCandidate(.loadError, .blocking, when: hasLoadError),
            NoticeCandidate(.starter, .status, when: isStarter && !hasLoadError)
        ])
    }
}
