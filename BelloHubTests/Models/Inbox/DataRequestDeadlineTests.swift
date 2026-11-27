//
//  DataRequestDeadlineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D71 / D73 / D99 / JOURNEY-01: the answer is due 15 days after the client's request in Brazil, one month in the
/// EU/EEA and the UK, 30 days in Turkey, Saudi Arabia, Switzerland, India and the US, 20 business days in Mexico and
/// 3 days in Indonesia, and has no date anywhere else (the card says "answer as soon as you can").
@Suite("DataRequestDeadline")
struct DataRequestDeadlineTests {
    /// Monday 2026-09-21 at 14:13 UTC (11:13 in São Paulo).
    private let received = Date(timeIntervalSince1970: 1_790_000_000)

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
        return calendar
    }

    private func days(_ count: Int, after date: Date) -> Date? {
        calendar.date(byAdding: .day, value: count, to: date)
    }

    @Test("In Brazil (LGPD) the answer is due 15 days after the request")
    func brazil() {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: "br", calendar: calendar)
        #expect(due == days(15, after: received))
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

    @Test("Turkey, Saudi Arabia, Switzerland, India and the US: 30 days after the request",
          arguments: ["TR", "SA", "CH", "IN", "us"])
    func thirtyDays(region: String) {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar)
        #expect(due == days(30, after: received))
    }

    @Test("Indonesia (UU PDP, 3 x 24 hours): 3 days after the request")
    func indonesia() {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: "ID", calendar: calendar)
        #expect(due == days(3, after: received))
    }

    @Test("Mexico (LFPDPPP): 20 business days, so four weeks from a Monday")
    func mexicoFromAWeekday() {
        let due = DataRequestDeadline.due(receivedAt: received, regionCode: "MX", calendar: calendar)
        #expect(due == days(28, after: received))
    }

    @Test("Mexico: a request sent on a Saturday counts from Monday and ends on a Friday")
    func mexicoFromASaturday() throws {
        let saturday = try #require(days(5, after: received))
        #expect(calendar.component(.weekday, from: saturday) == 7)
        let due = try #require(DataRequestDeadline.due(receivedAt: saturday, regionCode: "MX", calendar: calendar))
        #expect(due == days(27, after: saturday))
        #expect(calendar.component(.weekday, from: due) == 6)
    }

    @Test("Where no deadline is set there is no date (D73)", arguments: ["AE", "AR", "CO", "AU", "NZ", "ZA"])
    func unset(region: String) {
        #expect(DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar) == nil)
    }

    @Test("With no business region yet, or an unknown code, there is no date")
    func unknownRegion() {
        for region in [nil, "", "XX", "UK"] as [String?] {
            #expect(DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar) == nil)
        }
    }

    @Test("Each market has one period: no region is in both tables")
    func oneOwnerPerRegion() {
        #expect(DataRequestDeadline.oneMonthRegions.isDisjoint(with: DataRequestDeadline.otherRegions.keys))
    }
}
