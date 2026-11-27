//
//  NoSyncEvents.swift
//  BelloHub
//

/// A source with nothing to report: the vault does not sync (it opened on this iPhone only), or a UI-test launch fixes
/// the status with `-uiSync`.
struct NoSyncEvents: SyncEventSource {
    func events() -> AsyncStream<SyncEvent> {
        AsyncStream { $0.finish() }
    }
}
