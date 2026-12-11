//
//  ClientRecordUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track C1 (master build plan): the client record, documents and answers. A stub from the shared
/// foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared
/// one. DEBUG only.
enum ClientRecordUITestSeeding {
    /// Nothing yet: track C1 reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
