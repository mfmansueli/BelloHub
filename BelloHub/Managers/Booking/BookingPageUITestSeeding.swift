//
//  BookingPageUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of track A (master build plan): booking page, policy and readiness (Booking page proposal B,
/// Cancellations and no-shows, Availability). A stub from the shared foundation (W2), called by
/// `UITestSeeding.seedIfRequested`, so the track fills only this file and never the shared one. DEBUG only.
enum BookingPageUITestSeeding {
    /// Nothing yet: track A reads its launch arguments from `options` and seeds through `dependencies`.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {}
}
#endif
