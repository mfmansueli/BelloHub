//
//  BookingSyncService+Freshness.swift
//  BelloHub
//

import Foundation

/// The agenda stays current without notifications (D202): a booking, a move or an answer made on the web or on her
/// other iPhone shows when she opens the Agenda tab, while it stays on screen, when the app comes back to the
/// foreground (`RootView`) and on pull-to-refresh. Pushes and the 90-second poll stay as they were; they only make
/// it sooner.
extension BookingSyncService {
    /// A read newer than this is current enough for a tab switch: going back and forth does not call the server each
    /// time.
    static let freshFor: Duration = .seconds(15)
    /// How often the agenda reads the server while it is on screen and the app is in front.
    static let watchInterval: Duration = .seconds(30)

    /// True when the last read is missing or at least `maxAge` old.
    nonisolated static func isStale(syncedAt: Date?, now: Date, maxAge: Duration) -> Bool {
        guard let syncedAt else { return true }
        let seconds = Double(maxAge.components.seconds) + Double(maxAge.components.attoseconds) / 1e18
        return now.timeIntervalSince(syncedAt) >= seconds
    }

    /// One sync unless the last read is newer than `maxAge` (the Agenda tab chosen, or shown again).
    func syncIfStale(maxAge: Duration = freshFor) {
        guard isListening, Self.isStale(syncedAt: snapshot.syncedAt, now: now(), maxAge: maxAge) else { return }
        syncNow()
    }

    /// While the agenda is on screen: a sync now if the last read is older than `freshFor`, then one every
    /// `interval`, until the calling task ends (the view's `.task`, cancelled when the agenda leaves the screen or the
    /// app leaves the foreground).
    func keepFresh(every interval: Duration = watchInterval) async {
        syncIfStale()
        while !Task.isCancelled {
            do {
                try await sleeper(interval)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            syncIfStale(maxAge: interval)
        }
    }
}
