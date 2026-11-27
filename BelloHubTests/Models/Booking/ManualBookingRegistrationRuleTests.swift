//
//  ManualBookingRegistrationRuleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ManualBookingRegistrationRule")
struct ManualBookingRegistrationRuleTests {
    @Test("A manual visit goes to the booking site only while the page is online and the client has a phone")
    func applies() {
        #expect(ManualBookingRegistrationRule.applies(pageIsLive: true, clientPhone: "+5511981234410"))
        #expect(!ManualBookingRegistrationRule.applies(pageIsLive: false, clientPhone: "+5511981234410"))
        #expect(!ManualBookingRegistrationRule.applies(pageIsLive: true, clientPhone: nil))
        #expect(!ManualBookingRegistrationRule.applies(pageIsLive: true, clientPhone: "  "))
    }
}
