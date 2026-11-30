//
//  BlockTimeDoneNotices.swift
//  BelloHub
//

/// The order of the Block time done notices, one place with one slot (D125, docs/plans/notice-levels.md "One notice
/// per place" 15): what she still has to do (visits not canceled, then the message waiting for the share sheet) comes
/// before the explanation of the visits she kept; the rest fold into the stack's "N notices" line.
enum BlockTimeDoneNotices {
    static func ordered(failedCancellations: Int, hasShareFallback: Bool, keptCount: Int) -> [BlockTimeDoneNotice] {
        NoticePriority.ordered([
            NoticeCandidate(.failed, .action, when: failedCancellations > 0),
            NoticeCandidate(.shareFallback, .action, when: hasShareFallback),
            NoticeCandidate(.kept, .status, when: keptCount > 0)
        ])
    }
}
