//
//  HomeNotices.swift
//  BelloHub
//

/// Which notices stand under Home's greeting, in order (D125, docs/plans/notice-levels.md "One notice per place", 1):
/// what waits for her choice (the time zone, the hours that could not be read, the page not online yet, a page out of
/// date) before the quiet lines (offline, changes waiting); a page that failed to go online blocks, so it leads. The
/// `NoticeStack` shows the first with "+N" for the rest (D162, canvas inicio-2026-12 "Dois avisos").
enum HomeNotices {
    static func ordered(
        sync: SyncNotice?, hoursFailed: Bool, showsTimeZone: Bool, page: HomePageOffer.Step? = nil
    ) -> [HomeNotice] {
        var candidates = [
            NoticeCandidate(HomeNotice.timeZone, .action, when: showsTimeZone),
            NoticeCandidate(HomeNotice.hoursFailed, .action, when: hoursFailed)
        ]
        if let page {
            candidates.append(NoticeCandidate(.page(page), page == .failed ? .blocking : .action, when: true))
        }
        if let sync { candidates.append(NoticeCandidate(.sync(sync), sync.level, when: true)) }
        return NoticePriority.ordered(candidates)
    }
}
