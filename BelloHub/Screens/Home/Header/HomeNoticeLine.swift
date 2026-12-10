//
//  HomeNoticeLine.swift
//  BelloHub
//

import SwiftUI

/// The one notice under the greeting (D125, D162): the one that weighs most, with "+2" for the rest, which opens them.
/// The page offer is one of them, so Home never shows it beside a time-zone line (IN-10). Nothing on a quiet day.
struct HomeNoticeLine: View {
    let hoursFailed: Bool
    /// The page offer's step while her page is not online yet (`HomeOffer.pageStep`).
    let page: HomePageOffer.Step?
    let formatters: Formatters
    let now: Date
    let onRetry: () -> Void
    let onGoOnline: () -> Void
    let onOpenBookingPage: () -> Void
    let onSetPrices: () -> Void
    let onSeeMissing: () -> Void

    @Environment(ProfileService.self) private var profile
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(TimeZoneNoticeService.self) private var timeZone: TimeZoneNoticeService?

    var body: some View {
        let notices = HomeNotices.ordered(
            sync: SyncNotice.current(inbox: inbox, publishing: publishing), hoursFailed: hoursFailed,
            showsTimeZone: timeZone?.mismatch(businessZoneID: profile.profile?.timeZoneID, now: now) != nil,
            page: page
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
                case .page(let step):
                    HomePageOfflineCard(
                        step: step, onGoOnline: onGoOnline, onOpenBookingPage: onOpenBookingPage,
                        onSetPrices: onSetPrices, onSeeMissing: onSeeMissing
                    )
                case .sync(let sync):
                    SyncNoticeLine(notice: sync, onOpenBookingPage: onOpenBookingPage)
                }
            }
        }
    }
}
