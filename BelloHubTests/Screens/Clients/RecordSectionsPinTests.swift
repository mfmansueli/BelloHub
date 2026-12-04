//
//  RecordSectionsPinTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("RecordSectionsPin")
struct RecordSectionsPinTests {
    @Test("The tabs stay in the page while their top is below the bar")
    func belowTheBar() {
        #expect(!RecordSectionsPin.isPinned(sectionsTop: 300, barBottom: 106))
        #expect(!RecordSectionsPin.isPinned(sectionsTop: 106, barBottom: 106))
    }

    @Test("The tabs pin once their top goes under the bar")
    func underTheBar() {
        #expect(RecordSectionsPin.isPinned(sectionsTop: 105, barBottom: 106))
        #expect(RecordSectionsPin.isPinned(sectionsTop: -400, barBottom: 106))
    }

    @Test("Tabs not measured yet never pin")
    func notMeasured() {
        #expect(!RecordSectionsPin.isPinned(sectionsTop: .infinity, barBottom: 106))
    }

    @Test("While pinned the bar's bottom keeps its value, so the copy's own height does not unpin the tabs")
    func keepsTheLine() {
        let pinned = RecordSectionsPin.barBottom(topInset: 158, current: 106, isPinned: true)

        #expect(pinned == 106)
        #expect(RecordSectionsPin.isPinned(sectionsTop: 120, barBottom: pinned))
        #expect(RecordSectionsPin.barBottom(topInset: 106, current: 0, isPinned: false) == 106)
    }
}
