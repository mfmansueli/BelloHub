//
//  RecordSetupUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track B (master build plan): record setup and options (What to record, its things and
/// suggestions). A stub from the shared foundation (W2), called by `UITestSeeding.seedIfRequested`, so the track fills
/// only this file and never the shared one. DEBUG only.
enum RecordSetupUITestSeeding {
    /// Nothing yet: track B reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
