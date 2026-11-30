//
//  HomeNotices.swift
//  BelloHub
//

/// Which notices stand under Home's greeting, in order (D125, docs/plans/notice-levels.md "One notice per place", 1):
/// what waits for her choice (the time zone, the hours that could not be read, a page out of date) before the quiet
/// lines (offline, changes waiting). The `NoticeStack` shows the first and folds the rest into "N notices".
enum HomeNotices {
    static func ordered(sync: SyncNotice?, hoursFailed: Bool, showsTimeZone: Bool) -> [HomeNotice] {
        var candidates = [
            NoticeCandidate(HomeNotice.timeZone, .action, when: showsTimeZone),
            NoticeCandidate(HomeNotice.hoursFailed, .action, when: hoursFailed)
        ]
        if let sync { candidates.append(NoticeCandidate(.sync(sync), sync.level, when: true)) }
        return NoticePriority.ordered(candidates)
    }
}
