//
//  SchedulingUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track D (master build plan): New appointment, reschedule and block time. A stub from the shared
/// foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared
/// one. DEBUG only.
enum SchedulingUITestSeeding {
    /// Nothing yet: track D reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
