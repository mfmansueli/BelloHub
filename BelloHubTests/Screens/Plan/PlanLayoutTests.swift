//
//  PlanLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// The heights are the scroll view's container as measured on the simulators (2026-11-29): iPhone 17 675 pt (Plan)
/// and 708 pt (paywall sheet), iPhone SE 510 pt and 577 pt.
@Suite("PlanLayout")
struct PlanLayoutTests {
    @Test("Plan on an iPhone 17 is regular; on an SE it is compact")
    func planMode() {
        #expect(!PlanLayout.isCompact(visibleHeight: 675, mode: .plan))
        #expect(PlanLayout.isCompact(visibleHeight: 510, mode: .plan))
    }

    @Test("The paywall, which adds a headline and a notice, is compact on an iPhone 17 and on an SE")
    func paywallMode() {
        #expect(PlanLayout.isCompact(visibleHeight: 708, mode: .paywall))
        #expect(PlanLayout.isCompact(visibleHeight: 577, mode: .paywall))
        #expect(!PlanLayout.isCompact(visibleHeight: 900, mode: .paywall), "a tall screen keeps the full sizes")
    }

    @Test("Before the page is measured it is not compact")
    func unmeasured() {
        #expect(!PlanLayout.isCompact(visibleHeight: 0, mode: .plan))
        #expect(!PlanLayout.isCompact(visibleHeight: 0, mode: .paywall))
    }

    @Test("Compact pages sit closer, with smaller titles and included lines and a smaller hero inset")
    func compactMetrics() {
        #expect(PlanLayout.sectionSpacing(isCompact: true) < PlanLayout.sectionSpacing(isCompact: false))
        #expect(PlanLayout.featureSpacing(isCompact: true) < PlanLayout.featureSpacing(isCompact: false))
        #expect(PlanLayout.heroPadding(isCompact: true) < PlanLayout.heroPadding(isCompact: false))
        #expect(PlanLayout.featureFont(isCompact: true).size < PlanLayout.featureFont(isCompact: false).size)
        #expect(PlanLayout.titleFont(isCompact: true).size < PlanLayout.titleFont(isCompact: false).size)
    }
}
