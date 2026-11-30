//
//  CalendarNotice.swift
//  BelloHub
//

/// The one line under Calendar's header (D125, docs/plans/notice-levels.md "One notice per place", 2): the time-zone
/// row, or else the sync line. Nothing when the day itself could not be read: that card takes the page.
enum CalendarNotice: Hashable, Identifiable, Sendable {
    case timeZone
    case sync(SyncNotice)

    var id: Self { self }

    static func shown(hasError: Bool, showsTimeZone: Bool, sync: SyncNotice?) -> CalendarNotice? {
        guard !hasError else { return nil }
        var candidates = [NoticeCandidate(CalendarNotice.timeZone, .action, when: showsTimeZone)]
        if let sync { candidates.append(NoticeCandidate(.sync(sync), sync.level, when: true)) }
        return NoticePriority.ordered(candidates).first
    }
}
