//
//  BeforeVisitUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track C2 (master build plan): the appointment, Before you start, Home and Alerts. A stub from the
/// shared foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the
/// shared one. DEBUG only.
enum BeforeVisitUITestSeeding {
    /// Nothing yet: track C2 reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
