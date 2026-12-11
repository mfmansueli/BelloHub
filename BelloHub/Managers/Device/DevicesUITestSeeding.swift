//
//  DevicesUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track MD (master build plan): devices and keys (multi-device step 6). A stub from the shared
/// foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared
/// one. DEBUG only.
enum DevicesUITestSeeding {
    /// Nothing yet: track MD reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
