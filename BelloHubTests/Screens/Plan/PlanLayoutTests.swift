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
    private typealias Density = PlanLayout.Density

    @Test("Plan on an iPhone 17 is compact; on an SE it is tight; a tall screen keeps the sizes")
    func planMode() {
        #expect(PlanLayout.density(visibleHeight: 675, mode: .plan) == .compact)
        #expect(PlanLayout.density(visibleHeight: 510, mode: .plan) == .tight)
        #expect(PlanLayout.density(visibleHeight: 760, mode: .plan) == .regular)
    }

    @Test("The paywall sheet is compact on an iPhone 17 and tight on an SE")
    func paywallMode() {
        #expect(PlanLayout.density(visibleHeight: 708, mode: .paywall) == .compact)
        #expect(PlanLayout.density(visibleHeight: 577, mode: .paywall) == .tight)
        #expect(PlanLayout.density(visibleHeight: 900, mode: .paywall) == .regular, "a tall screen keeps the sizes")
    }

    @Test("Before the page is measured it is regular")
    func unmeasured() {
        #expect(PlanLayout.density(visibleHeight: 0, mode: .plan) == .regular)
        #expect(PlanLayout.density(visibleHeight: 0, mode: .paywall) == .regular)
    }

    @Test("Each step has a smaller hero and icon and sits closer")
    func metricsShrinkStepByStep() {
        let steps: [Density] = [.regular, .compact, .tight]
        for (larger, smaller) in zip(steps, steps.dropFirst()) {
            #expect(PlanLayout.heroHeight(smaller) < PlanLayout.heroHeight(larger))
            #expect(PlanLayout.iconSize(smaller) < PlanLayout.iconSize(larger))
            #expect(PlanLayout.sectionSpacing(smaller) < PlanLayout.sectionSpacing(larger))
            #expect(PlanLayout.benefitSpacing(smaller) <= PlanLayout.benefitSpacing(larger))
            #expect(PlanLayout.actionSpacing(smaller) <= PlanLayout.actionSpacing(larger))
            #expect(PlanLayout.rowVerticalPadding(smaller) <= PlanLayout.rowVerticalPadding(larger))
            #expect(PlanLayout.headlineFont(smaller).size <= PlanLayout.headlineFont(larger).size)
        }
    }

    @Test("At the accessibility text sizes the headline takes the smaller serif")
    func accessibilityHeadline() {
        #expect(PlanLayout.headlineFont(.regular, accessibilitySize: true).size
            < PlanLayout.headlineFont(.regular).size)
    }
}
