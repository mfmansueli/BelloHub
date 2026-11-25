//
//  SyncNoticeBanner.swift
//  BelloHub
//

import SwiftUI

/// The `SyncNotice` line on Home and Calendar, as an `OfflineBanner`: it informs and never blocks. Reads the inbox and
/// the publisher from the environment (both optional, so previews without them show nothing).
struct SyncNoticeBanner: View {
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?

    private var notice: SyncNotice? {
        SyncNotice.make(
            queueWaitingOn: inbox?.queue.waitingOn, pendingCount: inbox?.queue.pending.count ?? 0,
            publish: publishing?.state ?? .notOnline
        )
    }

    var body: some View {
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
    }
    .padding()
}
