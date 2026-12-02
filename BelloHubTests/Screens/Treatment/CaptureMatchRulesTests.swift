//
//  CaptureMatchRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CaptureMatchRules")
struct CaptureMatchRulesTests {
    private func makeSettings(zoom: Double = 1, flash: Bool = false) -> CaptureSettings {
        CaptureSettings(
            exposureSeconds: 0.02, iso: 125, redGain: 1.8, greenGain: 1, blueGain: 2.1, zoomFactor: zoom,
            usedFlash: flash
        )
    }

    private func makePhoto(_ kind: PhotoKind, minute: Double, settings: CaptureSettings?) -> Photo {
        Photo(
            id: UUID(), clientID: UUID(), recordID: UUID(), takenAt: TestClock.now.addingTimeInterval(minute * 60),
            kind: kind, visibility: .professionalOnly, captureSettings: settings
        )
    }

    @Test("An After copies the latest Before of the visit that knows its light")
    func latestBefore() {
        let visit = [
            makePhoto(.before, minute: 0, settings: makeSettings(zoom: 1)),
            makePhoto(.before, minute: 1, settings: makeSettings(zoom: 2)),
            // From the library, later: it knows no light.
            makePhoto(.before, minute: 2, settings: nil),
            makePhoto(.after, minute: 3, settings: makeSettings(zoom: 3))
        ]
        #expect(CaptureMatchRules.settings(for: .after, thisVisit: visit) == makeSettings(zoom: 2))
    }

    @Test("A Before and a Progress are taken with automatic light")
    func automatic() {
        let visit = [makePhoto(.before, minute: 0, settings: makeSettings())]
        #expect(CaptureMatchRules.settings(for: .before, thisVisit: visit) == nil)
        #expect(CaptureMatchRules.settings(for: .progress, thisVisit: visit) == nil)
        #expect(CaptureMatchRules.settings(for: .after, thisVisit: []) == nil)
    }
}
