//
//  GoOnlineMinimumsWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Home and a live page name what is missing with the real reason (D261, B6).
@Suite("GoOnlineMinimums words")
struct GoOnlineMinimumsWordsTests {
    private let english = Locale(identifier: "en")

    @Test("The place is named by her mode, the services by the reason")
    func nouns() {
        let item = GoOnlineMinimums.Item.place
        #expect(item.noun(mode: .studio, servicesGap: nil).resolved(in: english) == "your address")
        #expect(item.noun(mode: .clientHomes, servicesGap: nil).resolved(in: english) == "the area you cover")
        let services = GoOnlineMinimums.Item.services
        #expect(services.noun(mode: nil, servicesGap: .noValue).resolved(in: english) == "your services' prices")
        #expect(services.noun(mode: nil, servicesGap: .allOff).resolved(in: english) == "a service")
    }

    @Test("A live page gives the real reason for its services")
    func liveReasons() {
        let services = GoOnlineMinimums.Item.services
        #expect(services.liveReason(mode: nil, servicesGap: .noValue).key == "bookingSettings.live.noValue")
        #expect(services.liveReason(mode: nil, servicesGap: .allOff).key == "bookingSettings.live.allOff")
        #expect(services.liveReason(mode: nil, servicesGap: .noServices).key == "bookingSettings.live.noServices")
        #expect(GoOnlineMinimums.Item.hours.liveReason(mode: nil, servicesGap: nil).key == "bookingSettings.live.needs")
    }

    @Test("Every item finds its row in the readiness list")
    func rows() {
        for item in GoOnlineMinimums.Item.allCases {
            #expect(item.readinessItem != nil, "\(item) has no row")
        }
    }
}
