//
//  BookingRequestNotices.swift
//  BelloHub
//

/// The one slot under a booking request's header (D125, docs/plans/notice-levels.md "One notice per place" 9): a
/// request made without the code first (she should check the WhatsApp before saying yes), then an answer that
/// failed, then why it waits (the no-show limit and the plan ask something of her; held and new client only
/// explain), then the outcome. The rest fold into the stack's "N notices" line.
enum BookingRequestNotices {
    static func ordered(
        isUnverified: Bool, hasError: Bool, reason: BookingRequestReason?, hasOutcome: Bool
    ) -> [BookingRequestNotice] {
        var candidates: [NoticeCandidate<BookingRequestNotice>] = [
            NoticeCandidate(.unverified, .safety, when: isUnverified),
            NoticeCandidate(.error, .blocking, when: hasError)
        ]
        if let reason { candidates.append(NoticeCandidate(.reason(reason), level(of: reason), when: true)) }
        candidates.append(NoticeCandidate(.outcome, .status, when: hasOutcome))
        return NoticePriority.ordered(candidates)
    }

    /// Her no-show rule and the plan change what she does next; the other reasons only explain.
    static func level(of reason: BookingRequestReason) -> NoticeLevel {
        switch reason {
        case .noShowLimit, .planNeeded: .action
        case .heldForPlan, .newClient: .status
        }
    }
}
