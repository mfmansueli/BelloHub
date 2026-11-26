//
//  DataRequestDeadlineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D71 / JOURNEY-01: the answer is due 15 days after the client's request in Brazil, one month elsewhere.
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

    @Test("Elsewhere, or with no region yet, it is due one month after the request")
    func elsewhere() {
        for region in ["PT", "US", nil] as [String?] {
            let due = DataRequestDeadline.due(receivedAt: received, regionCode: region, calendar: calendar)
            #expect(due == calendar.date(byAdding: .month, value: 1, to: received))
        }
    }
}
