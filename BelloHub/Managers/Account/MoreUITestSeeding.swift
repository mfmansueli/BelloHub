//
//  MoreUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track E (master build plan): More, its settings and Quick access. A stub from the shared
/// foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared
/// one. DEBUG only.
enum MoreUITestSeeding {
    /// Nothing yet: track E reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
