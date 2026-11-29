//
//  PlanLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("PlanLayout")
struct PlanLayoutTests {
    @Test("An SE (between its bars, and its paywall sheet) is compact; an iPhone 17 and its sheet are not")
    func compactRule() {
        #expect(PlanLayout.isCompact(visibleHeight: 550), "SE between the navigation bar and the tab bar")
        #expect(PlanLayout.isCompact(visibleHeight: 590), "SE paywall sheet")
        #expect(!PlanLayout.isCompact(visibleHeight: 680), "iPhone 17 between its bars")
        #expect(!PlanLayout.isCompact(visibleHeight: 720), "iPhone 17 paywall sheet")
    }

    @Test("Before the page is measured it is not compact, so the eyebrow does not flicker away")
    func unmeasured() {
        #expect(!PlanLayout.isCompact(visibleHeight: 0))
    }

    @Test("Compact pages sit closer and keep the hero's inset smaller")
    func spacing() {
        #expect(PlanLayout.sectionSpacing(isCompact: true) < PlanLayout.sectionSpacing(isCompact: false))
        #expect(PlanLayout.featureSpacing(isCompact: true) < PlanLayout.featureSpacing(isCompact: false))
        #expect(PlanLayout.heroPadding(isCompact: true) < PlanLayout.heroPadding(isCompact: false))
    }
}
