//
//  HomeNoticeLine.swift
//  BelloHub
//

import SwiftUI

/// The one notice under the greeting (D125): the one that weighs most, with "+2" for the rest. Nothing on a quiet day.
struct HomeNoticeLine: View {
    let hoursFailed: Bool
    let formatters: Formatters
    let now: Date
    let onRetry: () -> Void
    let onOpenBookingPage: () -> Void

    @Environment(ProfileService.self) private var profile
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(TimeZoneNoticeService.self) private var timeZone: TimeZoneNoticeService?

    var body: some View {
        let notices = HomeNotices.ordered(
            sync: SyncNotice.current(inbox: inbox, publishing: publishing), hoursFailed: hoursFailed,
            showsTimeZone: timeZone?.mismatch(businessZoneID: profile.profile?.timeZoneID, now: now) != nil
        )
        if !notices.isEmpty {
            NoticeStack(notices: notices, identifier: "home.notices", showsCountAtEnd: true) { notice in
                switch notice {
                case .timeZone:
                    // The iPhone's zone differs from the business zone (tz-mismatch-notice): the row and its menu.
                    TimeZoneNoticeView(placement: .home, formatters: formatters, now: now)
                case .hoursFailed:
                    ActionLine(
                        text: Text("home.hoursError"), tone: .attention, actionTitle: Text("scheduling.tryAgain"),
                        identifier: "home.hoursError", action: onRetry
                    )
                case .sync(let sync):
                    SyncNoticeLine(notice: sync, onOpenBookingPage: onOpenBookingPage)
                }
            }
        }
    }
}
