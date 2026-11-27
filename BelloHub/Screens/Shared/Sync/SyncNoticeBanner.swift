//
//  SyncNoticeBanner.swift
//  BelloHub
//

import SwiftUI

/// The `SyncNotice` line on Home and Calendar, as an `OfflineBanner`: it informs and never blocks. Reads the inbox and
/// the publisher from the environment (both optional, so previews without them show nothing). On Home it also says
/// when iCloud is full (`ICloudSyncLines`, D102); Calendar's inset keeps to the booking line.
struct SyncNoticeBanner: View {
    /// Home: the iCloud-full line too.
    var showsICloud = false

    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(SyncStatusService.self) private var iCloud: SyncStatusService?

    private var notice: SyncNotice? {
        SyncNotice.make(
            queueWaitingOn: inbox?.queue.waitingOn, pendingCount: inbox?.queue.pending.count ?? 0,
            publish: publishing?.state ?? .notOnline
        )
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            serverLine
            if showsICloud, let status = iCloud?.status, ICloudSyncLines.showsHomeNotice(status) {
                OfflineBanner(message: "syncNotice.iCloudFull", icon: .cloud)
                    .accessibilityIdentifier("syncNotice.iCloudFull")
            }
        }
    }

    @ViewBuilder
    private var serverLine: some View {
        switch notice {
        case .offline?:
            OfflineBanner(message: "syncNotice.offline")
                .accessibilityIdentifier("syncNotice.offline")
        case .waiting?:
            OfflineBanner(message: "syncNotice.waiting", icon: .clock)
                .accessibilityIdentifier("syncNotice.waiting")
        case .pageOutOfDate?:
            OfflineBanner(message: "syncNotice.pageOutOfDate", icon: .alert)
                .accessibilityIdentifier("syncNotice.pageOutOfDate")
        case nil:
            EmptyView()
        }
    }
}

#Preview {
    VStack {
        OfflineBanner(message: "syncNotice.offline")
        OfflineBanner(message: "syncNotice.waiting", icon: .clock)
        OfflineBanner(message: "syncNotice.pageOutOfDate", icon: .alert)
        OfflineBanner(message: "syncNotice.iCloudFull", icon: .cloud)
    }
    .padding()
}
