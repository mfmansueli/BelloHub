//
//  RescheduleRequestNotices.swift
//  BelloHub
//

/// The one slot under a reschedule request's header (D125, docs/plans/notice-levels.md "One notice per place" 10):
/// an answer that failed first, then the taken time or the closed request (one phase at a time), then the late
/// request, then the outcome. Before NOTICE-1 the slot taken and the late request were amber boxes, but they only
/// say what happened or remind her of her own rule, so they are status lines now.
enum RescheduleRequestNotices {
    static func ordered(phase: InboxRequestPhase, hasError: Bool, isLate: Bool) -> [RescheduleRequestNotice] {
        NoticePriority.ordered([
            NoticeCandidate(.error, .blocking, when: hasError && phase.canAnswer),
            NoticeCandidate(.slotTaken, .status, when: phase == .slotTaken),
            NoticeCandidate(.closed, .status, when: phase == .visitChanged),
            NoticeCandidate(.late, .status, when: isLate && phase.canAnswer),
            NoticeCandidate(.outcome, .status, when: phase.hasOutcome)
        ])
    }
}
