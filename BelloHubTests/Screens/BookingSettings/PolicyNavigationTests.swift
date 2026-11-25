//
//  PolicyNavigationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PolicyNavigation")
struct PolicyNavigationTests {
    @Test("From the booking rules each policy screen pushes the other")
    func fromBookingRules() {
        #expect(PolicyNavigation.relatedLink(on: .cancellation, openedFrom: nil) == .push)
        #expect(PolicyNavigation.relatedLink(on: .noShow, openedFrom: nil) == .push)
    }

    @Test("A policy screen opened from the other goes back to it instead of pushing a third screen (SET-18)")
    func openedFromTheOther() {
        #expect(PolicyNavigation.relatedLink(on: .noShow, openedFrom: .cancellation) == .back)
        #expect(PolicyNavigation.relatedLink(on: .cancellation, openedFrom: .noShow) == .back)
        #expect(PolicyNavigation.Screen.cancellation.related == .noShow)
    }
}
