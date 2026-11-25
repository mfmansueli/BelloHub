//
//  RecordingLinkChanges.swift
//  BelloHubTests
//

@testable import BelloHub

/// Keeps every link-visit change `AppointmentService` reports, so a test can see what the server would hear.
@MainActor
final class RecordingLinkChanges: LinkVisitChangeReporting {
    private(set) var changes: [LinkVisitChange] = []

    func linkVisitChanged(_ change: LinkVisitChange) {
        changes.append(change)
    }
}
