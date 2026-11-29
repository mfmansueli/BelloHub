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

    @Test("Plan on an iPhone 17 is regular; on an SE it is tight")
    func planMode() {
        #expect(PlanLayout.density(visibleHeight: 675, mode: .plan) == .regular)
        #expect(PlanLayout.density(visibleHeight: 510, mode: .plan) == .tight)
    }

    @Test("The paywall, which adds a headline and a notice, is compact on an iPhone 17 and tight on an SE")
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

    @Test("Each step sits closer, with smaller titles, included lines, prices and hero inset")
    func metricsShrinkStepByStep() {
        let steps: [Density] = [.regular, .compact, .tight]
        for (larger, smaller) in zip(steps, steps.dropFirst()) {
            #expect(PlanLayout.sectionSpacing(smaller) < PlanLayout.sectionSpacing(larger))
            #expect(PlanLayout.heroPadding(smaller) < PlanLayout.heroPadding(larger))
            #expect(PlanLayout.actionSpacing(smaller) < PlanLayout.actionSpacing(larger))
            #expect(PlanLayout.featureFont(smaller).size < PlanLayout.featureFont(larger).size)
            #expect(PlanLayout.featureSpacing(smaller) <= PlanLayout.featureSpacing(larger))
            #expect(PlanLayout.titleFont(smaller).size <= PlanLayout.titleFont(larger).size)
            #expect(PlanLayout.priceFont(smaller).size <= PlanLayout.priceFont(larger).size)
        }
        #expect(PlanLayout.priceFont(.tight).size < PlanLayout.priceFont(.regular).size)
    }

    @Test("Only the tight page drops the 'Both include everything' line and the paywall's message")
    func tightDropsRepeats() {
        #expect(PlanLayout.showsSameFeaturesLine(.regular))
        #expect(PlanLayout.showsSameFeaturesLine(.compact))
        #expect(!PlanLayout.showsSameFeaturesLine(.tight))
        #expect(PlanLayout.showsPaywallMessage(.compact))
        #expect(!PlanLayout.showsPaywallMessage(.tight))
        #expect(!PlanLayout.usesCompactNotice(.regular))
        #expect(PlanLayout.usesCompactNotice(.tight))
    }

    @Test("The eyebrow shows at full size, never when the title already is the plan's name")
    func eyebrow() {
        #expect(PlanLayout.showsEyebrow(.regular, state: .none))
        #expect(PlanLayout.showsEyebrow(.regular, state: .paymentIssue))
        #expect(!PlanLayout.showsEyebrow(.tight, state: .none))
        #expect(!PlanLayout.showsEyebrow(.regular, state: .active(period: .yearly, expiresAt: nil, willRenew: true)))
    }
}
