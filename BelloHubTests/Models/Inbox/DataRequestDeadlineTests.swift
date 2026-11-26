//
//  DataRequestDeadlineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D71 / D73 / JOURNEY-01: the answer is due 15 days after the client's request in Brazil, one month in the EU/EEA and
/// the UK, and has no date anywhere else (the card says "answer as soon as you can").
@Suite("DataRequestDeadline")
struct DataRequestDeadlineTests {
    private let received = Date(timeIntervalSince1970: 1_790_000_000)

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
        return calendar
    }

    @Test("In Brazil (LGPD) the answer is due 15 days after the request")
    func brazil() {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: "br", calendar: calendar)
        #expect(due == calendar.date(byAdding: .day, value: 15, to: received))
    }

    @Test("In an EU country (GDPR) it is due one month after the request", arguments: ["PT", "DE", "fr", "IT", "ES"])
    func europeanUnion(region: String) {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar)
        #expect(due == calendar.date(byAdding: .month, value: 1, to: received))
    }

    @Test("In the rest of the EEA and in the UK (UK GDPR) it is due one month after the request",
          arguments: ["NO", "IS", "LI", "GB"])
    func economicAreaAndUK(region: String) {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar)
        #expect(due == calendar.date(byAdding: .month, value: 1, to: received))
    }

    @Test("Where the deadline is not verified there is no date (D73)", arguments: ["TR", "ID", "US", "MX", "SA", "IN"])
    func unverified(region: String) {
        #expect(DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar) == nil)
    }

    @Test("With no business region yet, or an unknown code, there is no date")
    func unknownRegion() {
        for region in [nil, "", "XX", "UK"] as [String?] {
            #expect(DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar) == nil)
        }
    }
}
