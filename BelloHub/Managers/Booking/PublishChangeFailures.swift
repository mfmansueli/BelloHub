//
//  PublishChangeFailures.swift
//  BelloHub
//

import Foundation
import Observation

/// Which failed publishes carried a change she made (docs/plans/toasts.md S69), owned by `PublishingService` and read
/// by `PublishFailureToaster`. A publish carries her change when its payload differs from the page already confirmed
/// this session (so the resume at launch does not count) and that payload's failure was not reported yet (so the
/// automatic retries of it stay quiet). Try again re-arms it: if the same change fails again, she hears it again.
@MainActor
@Observable
final class PublishChangeFailures {
    /// A new id each time a publish that carried her change failed.
    private(set) var latestID: UUID?
    /// How many screens on display show a publish failure in place (Booking page, Share your link), so the toaster
    /// stays quiet there instead of saying it twice.
    @ObservationIgnored private(set) var inPlaceViewers = 0

    /// The two payloads of one publish.
    typealias Payload = (profile: PublishProfileRequest, availability: PublishAvailabilityRequest)

    @ObservationIgnored private var carriesChange = false
    @ObservationIgnored private var running: Payload?
    @ObservationIgnored private var reported: Payload?

    // MARK: - From PublishingService

    /// A publish starts with these payloads; `confirmed` is what the server already has this session (nil at first).
    func begin(
        _ profile: PublishProfileRequest, _ availability: PublishAvailabilityRequest,
        confirmed: (profile: PublishProfileRequest?, availability: PublishAvailabilityRequest?)
    ) {
        running = (profile, availability)
        let changed = confirmed.profile != nil
            && (profile != confirmed.profile || availability != confirmed.availability)
        let wasReported = reported.map { $0.profile == profile && $0.availability == availability } ?? false
        carriesChange = changed && !wasReported
    }

    /// The publish failed: a new `latestID` when it carried her change.
    func failed() {
        guard carriesChange else { return }
        carriesChange = false
        reported = running
        latestID = UUID()
    }

    /// The page took it: the next failure of a new change is reported again.
    func succeeded() {
        carriesChange = false
        reported = nil
    }

    /// She asked to try again: a failure of the same change is said again.
    func rearm() {
        reported = nil
    }

    /// The session ended (lock, sign-out).
    func reset() {
        carriesChange = false
        running = nil
        reported = nil
        latestID = nil
    }

    // MARK: - From the screens

    /// A screen that shows the publish failure in place appeared (`true`) or went (`false`).
    func shownInPlace(_ shown: Bool) {
        inPlaceViewers = max(0, inPlaceViewers + (shown ? 1 : -1))
    }
}
