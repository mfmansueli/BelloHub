//
//  SchedulingWarningNotices.swift
//  BelloHub
//

/// How much each scheduling warning weighs and where it shows (D125, docs/plans/notice-levels.md "One notice per
/// place" 8). Before NOTICE-1 every warning was its own box and four could stack under the time. Now the client's
/// safety (patch test, reaction, contraindication) is a coral card and an overlap an amber card, each shown, because
/// they matter before she books; everything else only informs (her hours, breaks, a past time, habits) and folds into
/// one stack of status lines, the first shown and the rest behind "N notices". The one owner of that choice.
enum SchedulingWarningNotices {
    static func level(of warning: SchedulingWarning) -> NoticeLevel {
        switch warning {
        case .missingPatchTest, .patchTestReaction, .contraindicated: .safety
        case .overlap: .blocking
        default: .status
        }
    }

    /// The warnings shown as cards, safety first, then the overlap; each keeps its order within its level.
    static func cards(_ warnings: [SchedulingWarning]) -> [SchedulingWarning] {
        NoticePriority.ordered(warnings.map { warning in
            NoticeCandidate(warning, level(of: warning), when: isCard(warning))
        })
    }

    /// The status lines, in the warnings' own order, and "Some checks are missing" last.
    static func lines(_ warnings: [SchedulingWarning], isIncomplete: Bool = false) -> [SchedulingNotice] {
        NoticePriority.ordered(
            warnings.map { warning in
                NoticeCandidate(SchedulingNotice.warning(warning), level(of: warning), when: !isCard(warning))
            } + [NoticeCandidate(SchedulingNotice.incomplete, .status, when: isIncomplete)]
        )
    }

    private static func isCard(_ warning: SchedulingWarning) -> Bool {
        level(of: warning) >= .blocking
    }
}
